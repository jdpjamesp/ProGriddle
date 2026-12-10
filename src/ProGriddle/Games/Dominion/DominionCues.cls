/* When Dominion makes a sound, for the SoundRenderer. It reads what the rules have recorded since it last looked (DominionEvents), the clicks and refusals of the
   screen state, and the end of the game. A sound is queued for a time on the game's clock, so that the cards of a new hand and the coins of
   several treasures are heard one after another, as they are seen to move. With the animations short the gaps are halved.

   A Rising Sun game is heard from its own set of sounds: the numbers returned are the cue plus DominionSounds:RisingOffset.

   Of the other players' doings the quiet ones are left out: only the human's draws, shuffles (and those of the seat on show) and turns are
   heard. Variations of a sound are taken in turn. Every cue is a group of its own, since the queue has already thinned out what comes at once. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionCues FINAL IMPLEMENTS ICueSource:

    &SCOPED-DEFINE WAITING 32

    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE INTEGER mSeen.
    VAR PRIVATE INTEGER mHints.
    VAR PRIVATE INTEGER mClicks.
    VAR PRIVATE LOGICAL mEnded.
    /* the sounds still to come: the cue (0 for a free place) and the clock time it is due */
    VAR PRIVATE INTEGER[{&WAITING}] mCue.
    VAR PRIVATE INTEGER[{&WAITING}] mDue.
    /* how many of each kind with variations there have been */
    VAR PRIVATE INTEGER mPlays.
    VAR PRIVATE INTEGER mDraws.
    VAR PRIVATE INTEGER mCoins.

    CONSTRUCTOR PUBLIC DominionCues(INPUT poUi AS DominionUi):
        IF NOT VALID-OBJECT(poUi) THEN UNDO, THROW NEW GridException("The Dominion sounds need the screen state").
        mUi = poUi.
        mHints = poUi:Hints.
        mClicks = poUi:Clicks.
    END CONSTRUCTOR.

    METHOD PUBLIC INTEGER GroupOf(INPUT piCue AS INTEGER):
        RETURN piCue.
    END METHOD.

    METHOD PUBLIC CHARACTER Poll(INPUT poGame AS IGame):
        VAR DominionGame game.
        IF NOT VALID-OBJECT(poGame) OR NOT TYPE-OF(poGame, DominionGame) THEN UNDO, THROW NEW GridException("The Dominion sounds are of a Dominion game").
        game = CAST(poGame, DominionGame).
        IF game:World <> mWorld THEN Meet(game:World).
        ReadEvents(game).
        IF mUi:Hints <> mHints THEN
        DO:
            mHints = mUi:Hints.
            Queue(DominionCue:Refused, game:ClockMs).
        END.
        IF mUi:Clicks <> mClicks THEN
        DO:
            mClicks = mUi:Clicks.
            Queue(DominionCue:Click, game:ClockMs).
        END.
        IF game:World:GameOver AND NOT mEnded THEN
        DO:
            mEnded = TRUE.
            IF game:World:PlayerCount > 1 AND game:IsHuman(1) THEN
                Queue((IF Scoring:RankOf(game:World, 1) = 1 THEN DominionCue:Win ELSE DominionCue:Lose), game:ClockMs + 500).
        END.
        RETURN Due(game:ClockMs).
    END METHOD.

    /* A game not seen before. A fresh one has only its deal behind it, which is heard; anything longer is old news. */
    METHOD PRIVATE VOID Meet(INPUT poWorld AS DominionWorld):
        VAR INTEGER place.
        mWorld = poWorld.
        mSeen = (IF poWorld:Events:Latest <= 40 THEN 0 ELSE poWorld:Events:Latest).
        mEnded = poWorld:GameOver.
        DO place = 1 TO {&WAITING}:
            mCue[place] = 0.
        END.
    END METHOD.

    METHOD PRIVATE VOID ReadEvents(INPUT poGame AS DominionGame):
        VAR DominionEvents events = poGame:World:Events.
        VAR INTEGER number.
        VAR INTEGER seat.
        VAR INTEGER card.
        VAR INTEGER drawn.
        VAR INTEGER coins.
        VAR INTEGER dealFrom = poGame:ClockMs.
        DO number = MAXIMUM(mSeen + 1, events:Oldest) TO events:Latest:
            seat = events:SeatOf(number).
            card = events:CardOf(number).
            CASE events:DeedOf(number):
                WHEN DominionDeed:TurnBegan THEN
                    IF poGame:IsHuman(seat) THEN Queue(DominionCue:YourTurn, poGame:ClockMs).
                WHEN DominionDeed:Drew THEN
                    IF poGame:IsHuman(seat) AND drawn < 5 AND (drawn = 0 OR mUi:Choices:Animation <> DominionAnimation:Off) THEN
                    DO:
                        Queue(DominionCue:GetEnum(INTEGER(DominionCue:DrawA) + mDraws MODULO 3), dealFrom + Gap(60) * drawn).
                        mDraws = mDraws + 1.
                        drawn = drawn + 1.
                    END.
                WHEN DominionDeed:Played THEN
                DO:
                    IF CardInfo:IsTreasure(card) THEN
                    DO:
                        IF coins < 4 THEN
                        DO:
                            Queue(DominionCue:GetEnum(INTEGER(DominionCue:CoinA) + mCoins MODULO 2), poGame:ClockMs + Gap(80) * coins).
                            mCoins = mCoins + 1.
                            coins = coins + 1.
                        END.
                    END.
                    ELSE IF CardInfo:IsAttack(card) THEN Queue(DominionCue:Attack, poGame:ClockMs).
                    ELSE IF CardInfo:IsShadow(card) THEN Queue(DominionCue:ShadowPlay, poGame:ClockMs).
                    ELSE
                    DO:
                        Queue(DominionCue:GetEnum(INTEGER(DominionCue:CardPlayA) + mPlays MODULO 3), poGame:ClockMs).
                        mPlays = mPlays + 1.
                    END.
                END.
                WHEN DominionDeed:Gained THEN
                DO:
                    IF card = INTEGER(CardKind:Curse) THEN Queue(DominionCue:Curse, poGame:ClockMs).
                    ELSE IF NOT WasBought(events, number) THEN Queue(DominionCue:Gain, poGame:ClockMs).
                END.
                WHEN DominionDeed:Bought THEN
                    IF card <> INTEGER(CardKind:Curse) THEN Queue(DominionCue:Buy, poGame:ClockMs).
                WHEN DominionDeed:Trashed THEN Queue(DominionCue:Trash, poGame:ClockMs).
                WHEN DominionDeed:Shuffled THEN
                    IF poGame:IsHuman(seat) OR seat = mUi:ViewedSeat THEN Queue(DominionCue:Shuffle, poGame:ClockMs).
                WHEN DominionDeed:PileRanOut THEN Queue(DominionCue:PileOut, poGame:ClockMs + Gap(300)).
                WHEN DominionDeed:Discarded THEN
                DO:
                    Queue(DominionCue:Discard, poGame:ClockMs).
                    /* a hand dealt after it waits for it */
                    dealFrom = poGame:ClockMs + Gap(160).
                END.
                WHEN DominionDeed:Blocked THEN Queue(DominionCue:Blocked, poGame:ClockMs).
                /* the last Sun is heard as the Prophecy waking, not as a Sun */
                WHEN DominionDeed:SunTaken THEN
                    IF events:PlaceOf(number) > 0 THEN Queue(DominionCue:SunTaken, poGame:ClockMs + Gap(120)).
                WHEN DominionDeed:ProphecyWoke THEN Queue(DominionCue:ProphecyWakes, poGame:ClockMs + Gap(120)).
                WHEN DominionDeed:DebtTaken THEN Queue(DominionCue:DebtTaken, poGame:ClockMs + Gap(160)).
                WHEN DominionDeed:DebtPaid THEN Queue(DominionCue:DebtPaid, poGame:ClockMs).
                WHEN DominionDeed:EventBought THEN Queue(DominionCue:EventBought, poGame:ClockMs).
                WHEN DominionDeed:KingdomSwept THEN Queue(DominionCue:DivineWind, poGame:ClockMs + Gap(900)).
            END CASE.
        END.
        mSeen = events:Latest.
    END METHOD.

    /* True when the gain at piNumber was a buy: the buy is recorded after it. */
    METHOD PRIVATE LOGICAL WasBought(INPUT poEvents AS DominionEvents, INPUT piNumber AS INTEGER):
        VAR INTEGER number.
        DO number = piNumber + 1 TO MINIMUM(piNumber + 2, poEvents:Latest):
            IF poEvents:DeedOf(number) = DominionDeed:Bought AND poEvents:CardOf(number) = poEvents:CardOf(piNumber) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* A gap between sounds at the speed of the animations. */
    METHOD PRIVATE INTEGER Gap(INPUT piMs AS INTEGER):
        RETURN (IF mUi:Choices:Animation = DominionAnimation:Short THEN INTEGER(TRUNCATE(piMs / 2, 0)) ELSE piMs).
    END METHOD.

    /* Queues a sound, unless the same one is already due within 40 ms or every place is taken. */
    METHOD PRIVATE VOID Queue(INPUT poCue AS DominionCue, INPUT piDueMs AS INTEGER):
        VAR INTEGER place.
        VAR INTEGER vacant.
        VAR INTEGER number = INTEGER(poCue).
        IF mUi:Choices:Variant() = DominionVariant:RisingSun OR number > INTEGER(DominionCue:Lose) THEN number = number + DominionSounds:RisingOffset().
        DO place = 1 TO {&WAITING}:
            IF mCue[place] = 0 THEN
            DO:
                IF vacant = 0 THEN vacant = place.
            END.
            ELSE IF mCue[place] = number AND ABSOLUTE(mDue[place] - piDueMs) < 40 THEN RETURN.
        END.
        IF vacant = 0 THEN RETURN.
        mCue[vacant] = number.
        mDue[vacant] = piDueMs.
    END METHOD.

    /* Takes the sounds whose time has come, the earliest first, as a comma list. */
    METHOD PRIVATE CHARACTER Due(INPUT piNowMs AS INTEGER):
        VAR INTEGER place.
        VAR INTEGER soonest.
        VAR CHARACTER ready.
        DO WHILE TRUE:
            soonest = 0.
            DO place = 1 TO {&WAITING}:
                IF mCue[place] = 0 OR mDue[place] > piNowMs THEN NEXT.
                IF soonest = 0 THEN soonest = place.
                ELSE IF mDue[place] < mDue[soonest] THEN soonest = place.
            END.
            IF soonest = 0 THEN LEAVE.
            ready = ready + (IF LENGTH(ready) = 0 THEN "" ELSE ",") + STRING(mCue[soonest]).
            mCue[soonest] = 0.
        END.
        RETURN ready.
    END METHOD.

END CLASS.
