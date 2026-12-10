/* The animations over the table (sections 9 and 10 of the design). Collect reads what the rules have recorded since it last looked (and any
   refusal the screen state has) and makes a timed move of each, in the game's own clock, so an animation is a function of the time and a test
   can ask for any moment of it. While a card is on its way it is named in the screen state's hidden cards, so the table does not show it where
   it is going until it gets there. Draw puts the moves of this moment on a canvas that is in a batch, over the table.

   Two moves come from comparing with the last look instead of from what the rules recorded: a counter of the status bar that has changed rolls
   to its new number, and cards of the viewed human's hand that are now somewhere else slide there.

   Rising Sun's own moments are drawn by RisingAnimations. The Divine Wind needs the piles as they were, so the kingdom is remembered from
   one look to the next.

   When a human ends the turn and draws a new hand, the view stays on them while the cards arrive before it moves to the next player. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionEffects FINAL:

    DEFINE PRIVATE TEMP-TABLE ttMove NO-UNDO
        FIELD moveNumber AS INTEGER
        FIELD moveKind   AS INTEGER
        FIELD seatNumber AS INTEGER
        FIELD cardNumber AS INTEGER
        FIELD fromX      AS INTEGER
        FIELD fromY      AS INTEGER
        FIELD toX        AS INTEGER
        FIELD toY        AS INTEGER
        FIELD startMs    AS INTEGER
        FIELD lengthMs   AS INTEGER
        FIELD hideTag    AS CHARACTER
        INDEX ixNumber IS PRIMARY UNIQUE moveNumber.

    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionTable mTable.
    VAR PRIVATE RisingAnimations mRising.
    /* the kingdom piles at the last look, "card:x:y" for each, and the version of the supply they are from */
    VAR PRIVATE CHARACTER mKingdom.
    VAR PRIVATE INTEGER mSupplyVersion.
    /* the hand and the counters at the last look, and whose they were */
    VAR PRIVATE CHARACTER mHand.
    VAR PRIVATE INTEGER mHandSeat.
    VAR PRIVATE INTEGER[3] mCounted.
    VAR PRIVATE INTEGER mCountedSeat.
    /* what has been seen */
    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE INTEGER mSeen.
    VAR PRIVATE INTEGER mRefusals.
    VAR PRIVATE INTEGER mViewed.
    VAR PRIVATE INTEGER mMoves.

    CONSTRUCTOR PUBLIC DominionEffects(INPUT poCanvas AS PixelCanvas, INPUT poBank AS StampBank, INPUT poWidgets AS DominionWidgets, INPUT poTable AS DominionTable, INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        mCanvas = poCanvas.
        mBank = poBank.
        mWidgets = poWidgets.
        mTable = poTable.
        mGame = poGame.
        mUi = poUi.
        mViewed = 1.
        mRising = NEW RisingAnimations(poCanvas, poBank, poWidgets).
    END CONSTRUCTOR.

    /* Turns what has happened since the last call into moves, drops the moves that are over, and tells the screen state which cards are still on their way. Called once before every frame. */
    METHOD PUBLIC VOID Collect():
        VAR DominionWorld world = mGame:World.
        VAR INTEGER number.
        VAR INTEGER drawn.
        VAR INTEGER played.
        VAR INTEGER holder.
        VAR CHARACTER dealtTo.
        IF world <> mWorld THEN
        DO:
            mWorld = world.
            mSeen = 0.
            mHandSeat = 0.
            mCountedSeat = 0.
            mViewed = mUi:ViewedSeat.
            EMPTY TEMP-TABLE ttMove.
            RememberKingdom().
        END.
        IF mUi:Choices:Animation = DominionAnimation:Off THEN
        DO:
            mSeen = world:Events:Latest.
            mRefusals = mUi:Refusals.
            EMPTY TEMP-TABLE ttMove.
        END.
        DO number = MAXIMUM(mSeen + 1, world:Events:Oldest) TO world:Events:Latest:
            CASE world:Events:DeedOf(number):
                WHEN DominionDeed:TurnBegan THEN AddBanner(world:Events:SeatOf(number), world:Events:CardOf(number)).
                WHEN DominionDeed:Drew THEN
                DO:
                    /* a card that is drawn comes from the deck, so it does not slide along the hand */
                    IF world:Events:SeatOf(number) = mUi:ViewedSeat THEN
                        dealtTo = dealtTo + (IF LENGTH(dealtTo) = 0 THEN "" ELSE ",") + STRING(world:Events:PlaceOf(number)).
                    IF Watched(world:Events:SeatOf(number)) AND mGame:IsHuman(world:Events:SeatOf(number)) THEN
                    DO:
                        holder = world:Events:SeatOf(number).
                        AddDraw(holder, world:Events:CardOf(number), world:Events:PlaceOf(number), drawn).
                        drawn = drawn + 1.
                    END.
                END.
                WHEN DominionDeed:Played THEN
                DO:
                    IF world:Events:SeatOf(number) = mUi:ViewedSeat THEN
                    DO:
                        AddSlide(mUi:ViewedSeat, world:Events:CardOf(number), world:Events:PlaceOf(number), played).
                        played = played + 1.
                    END.
                END.
                WHEN DominionDeed:Gained THEN
                    IF world:Events:CardOf(number) = INTEGER(CardKind:Curse) THEN AddPuff(world:Events:SeatOf(number)).
                    ELSE AddGain(world:Events:SeatOf(number), world:Events:CardOf(number)).
                WHEN DominionDeed:Trashed THEN AddCrumble(world:Events:CardOf(number), world:Events:PlaceOf(number)).
                WHEN DominionDeed:Shuffled THEN
                    IF Watched(world:Events:SeatOf(number)) THEN
                        AddMove(DominionEffect:Riffle, world:Events:SeatOf(number), 0, DominionLayout:DeckX(), DominionLayout:HandY(), DominionLayout:DeckX(), DominionLayout:HandY(), 0, 480, "").
                WHEN DominionDeed:PileRanOut THEN
                    AddMove(DominionEffect:PileOut, 0, world:Events:CardOf(number), PileX(world:Events:CardOf(number)), PileY(world:Events:CardOf(number)), 0, 0, 200, 480, "").
                WHEN DominionDeed:SunTaken THEN AddSun(world:Events:SeatOf(number), world:Events:PlaceOf(number)).
                WHEN DominionDeed:ProphecyWoke THEN AddMove(DominionEffect:ProphecyWakes, 0, 0, 0, 0, 0, 0, 0, 1960, "").
                /* the amount of Debt is kept in cardNumber */
                WHEN DominionDeed:DebtTaken THEN AddMove(DominionEffect:DebtLands, world:Events:SeatOf(number), world:Events:PlaceOf(number), 0, 0, 0, 0, 0, 400, "").
                WHEN DominionDeed:DebtPaid THEN
                    AddMove(DominionEffect:DebtPaid, world:Events:SeatOf(number), world:Events:PlaceOf(number), 0, 0, 0, 0, 0, RisingAnimations:PayingTime(world:Events:PlaceOf(number)), "").
                WHEN DominionDeed:EventBought THEN AddMove(DominionEffect:EventBought, world:Events:SeatOf(number), world:Events:CardOf(number), 0, 0, 0, 0, 0, 240, "").
                WHEN DominionDeed:KingdomSwept THEN AddWind().
            END CASE.
        END.
        mSeen = world:Events:Latest.
        IF world:SupplyVersion <> mSupplyVersion THEN RememberKingdom().
        CloseUpHand(dealtTo).
        RollCounters().
        IF mUi:Refusals <> mRefusals THEN
        DO:
            mRefusals = mUi:Refusals.
            AddShake().
        END.
        /* the new hand of a human who has just ended their turn is dealt before the view moves on */
        IF drawn > 0 AND holder > 0 AND world:ActiveSeat <> holder THEN mUi:HoldView(holder, mUi:NowMs + Scaled(700)).
        FOR EACH ttMove WHERE ttMove.startMs + ttMove.lengthMs <= mUi:NowMs:
            DELETE ttMove.
        END.
        mViewed = mUi:ViewedSeat.
        mUi:HiddenCards = HiddenNow().
    END METHOD.

    /* True for the seat on show, or the one that was at the last frame: ending a turn moves the view on before the cards it drew are seen. */
    METHOD PRIVATE LOGICAL Watched(INPUT piSeat AS INTEGER):
        RETURN piSeat = mViewed OR piSeat = mUi:ViewedSeat.
    END METHOD.

    /* True while any move is still to finish. */
    METHOD PUBLIC LOGICAL Busy():
        RETURN CAN-FIND(FIRST ttMove).
    END METHOD.

    /* How many moves of a kind are waiting or playing. */
    METHOD PUBLIC INTEGER Playing(INPUT poEffect AS DominionEffect):
        VAR INTEGER total.
        FOR EACH ttMove WHERE ttMove.moveKind = INTEGER(poEffect):
            total = total + 1.
        END.
        RETURN total.
    END METHOD.

    /* Draws every move at this moment. */
    METHOD PUBLIC VOID Draw():
        VAR INTEGER elapsed.
        FOR EACH ttMove BY ttMove.moveNumber:
            elapsed = mUi:NowMs - ttMove.startMs.
            IF elapsed < 0 OR elapsed >= ttMove.lengthMs THEN NEXT.
            CASE DominionEffect:GetEnum(ttMove.moveKind):
                WHEN DominionEffect:Banner THEN DrawBanner(elapsed).
                WHEN DominionEffect:Slide THEN DrawSlide(elapsed).
                WHEN DominionEffect:DrawFlight THEN DrawDrawn(elapsed).
                WHEN DominionEffect:GainFlight THEN DrawGain(elapsed).
                WHEN DominionEffect:Riffle THEN DrawRiffle(elapsed).
                WHEN DominionEffect:Crumble THEN DrawCrumble(elapsed).
                WHEN DominionEffect:PileOut THEN DrawPileOut(elapsed).
                WHEN DominionEffect:Shake THEN DrawShake(elapsed).
                WHEN DominionEffect:CursePuff THEN DrawPuff(elapsed).
                WHEN DominionEffect:CounterRoll THEN DrawRoll(elapsed).
                WHEN DominionEffect:CloseUp THEN DrawCloseUp(elapsed).
                WHEN DominionEffect:SunLeaves THEN
                    mRising:SunLeaves(elapsed, ttMove.lengthMs, ttMove.fromX, ttMove.fromY, ttMove.toX, ttMove.toY).
                WHEN DominionEffect:ProphecyWakes THEN
                    mRising:ProphecyWakes(elapsed, ttMove.lengthMs, DominionLayout:ProphecyBox(), CAPS(ProphecyInfo:Title(ProphecyKind:GetEnum(mGame:World:Prophecy)))).
                WHEN DominionEffect:DebtLands THEN DrawDebtLands(elapsed).
                WHEN DominionEffect:DebtPaid THEN DrawDebtPaid(elapsed).
                WHEN DominionEffect:ShadowLeap THEN
                    mRising:ShadowLeaps(elapsed, ttMove.lengthMs, ttMove.cardNumber, mTable:SeatRow(ttMove.seatNumber), ttMove.fromX, ttMove.toX, ttMove.toY).
                /* the wind waits 900 ms for the banner of the Prophecy, and its times are those of the design */
                WHEN DominionEffect:WindPile THEN
                    mRising:WindPile(Unscaled(elapsed), 900, ttMove.seatNumber, ttMove.cardNumber, (IF ttMove.toX = 0 THEN ? ELSE ttMove.toX), ttMove.fromX, ttMove.fromY, ttMove.toY).
                WHEN DominionEffect:WindBand THEN
                    mRising:WindBand(Unscaled(elapsed), 900, ttMove.fromX, ttMove.fromY, ttMove.toX, ttMove.toY).
                WHEN DominionEffect:EventBought THEN DrawEventBought(elapsed).
            END CASE.
        END.
    END METHOD.

    /* ---------------------------------------------------------------- making the moves */

    /* A time of the design at the speed chosen. */
    METHOD PRIVATE INTEGER Scaled(INPUT piMs AS INTEGER):
        RETURN (IF mUi:Choices:Animation = DominionAnimation:Short THEN INTEGER(TRUNCATE(piMs / 2, 0)) ELSE piMs).
    END METHOD.

    METHOD PRIVATE VOID AddMove(INPUT poEffect AS DominionEffect, INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER, INPUT piFromX AS INTEGER, INPUT piFromY AS INTEGER, INPUT piToX AS INTEGER, INPUT piToY AS INTEGER, INPUT piDelayMs AS INTEGER, INPUT piLengthMs AS INTEGER, INPUT pcHide AS CHARACTER):
        IF mUi:Choices:Animation = DominionAnimation:Off THEN RETURN.
        mMoves = mMoves + 1.
        CREATE ttMove.
        ASSIGN ttMove.moveNumber = mMoves
               ttMove.moveKind   = INTEGER(poEffect)
               ttMove.seatNumber = piSeat
               ttMove.cardNumber = piCard
               ttMove.fromX      = piFromX
               ttMove.fromY      = piFromY
               ttMove.toX        = piToX
               ttMove.toY        = piToY
               ttMove.startMs    = mUi:NowMs + Scaled(piDelayMs)
               ttMove.lengthMs   = Scaled(piLengthMs)
               ttMove.hideTag    = pcHide.
    END METHOD.

    /* Only the newest turn has a banner. */
    METHOD PRIVATE VOID AddBanner(INPUT piSeat AS INTEGER, INPUT piTurns AS INTEGER):
        FOR EACH ttMove WHERE ttMove.moveKind = INTEGER(DominionEffect:Banner):
            DELETE ttMove.
        END.
        AddMove(DominionEffect:Banner, piSeat, piTurns, 0, 0, 0, 0, 0, 740, "").
    END METHOD.

    METHOD PRIVATE VOID AddDraw(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER, INPUT piPlace AS INTEGER, INPUT piBefore AS INTEGER):
        VAR INTEGER total = mGame:World:ReachTotal(piSeat).
        IF piPlace > total THEN RETURN.
        AddMove(DominionEffect:DrawFlight, piSeat, piCard, DominionLayout:DeckX(), DominionLayout:HandY(),
                DominionLayout:HandCardX(piPlace, total), DominionLayout:HandY(), 60 * piBefore, 160, "h" + STRING(piPlace)).
    END METHOD.

    METHOD PRIVATE VOID AddSlide(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER, INPUT piPlace AS INTEGER, INPUT piBefore AS INTEGER):
        VAR INTEGER total = mGame:World:PlayerAt(piSeat):Played:Total.
        VAR INTEGER fromX.
        IF piPlace > total THEN RETURN.
        fromX = DominionLayout:HandCardX(MINIMUM(piPlace, 10), 10).
        AddMove(DominionEffect:Slide, piSeat, piCard, fromX, DominionLayout:HandY(),
                DominionLayout:InPlayCardX(piPlace, total), DominionLayout:InPlayCardY(), 40 * piBefore, 150, "p" + STRING(piPlace)).
    END METHOD.

    /* The Curse appears on its pile in a puff, then flies like any gained card. */
    METHOD PRIVATE VOID AddPuff(INPUT piSeat AS INTEGER):
        VAR LOGICAL viewed = (piSeat = mUi:ViewedSeat).
        VAR INTEGER card = INTEGER(CardKind:Curse).
        AddMove(DominionEffect:CursePuff, piSeat, card, PileX(card), PileY(card),
                (IF viewed THEN DominionLayout:DiscardX() ELSE DominionLayout:PlateX() + 40),
                (IF viewed THEN DominionLayout:HandY() ELSE DominionLayout:PlateY(piSeat)), 0, 440, "").
    END METHOD.

    /* Moves the cards of the viewed human's hand that are somewhere else than at the last look. The cards are matched in order, so those after
       one that has left each take a step to the left. pcDealt is the places filled by drawing, which are left to the draw. */
    METHOD PRIVATE VOID CloseUpHand(INPUT pcDealt AS CHARACTER):
        VAR INTEGER seat = mUi:ViewedSeat.
        VAR CHARACTER held.
        VAR INTEGER total.
        VAR INTEGER before.
        VAR INTEGER place.
        VAR INTEGER earlier.
        VAR INTEGER fromPlace.
        VAR LOGICAL found.
        IF seat > mGame:World:PlayerCount OR NOT mGame:IsHuman(seat) THEN
        DO:
            mHandSeat = 0.
            RETURN.
        END.
        total = mGame:World:ReachTotal(seat).
        DO place = 1 TO total:
            held = held + (IF place = 1 THEN "" ELSE ",") + STRING(mGame:World:CardInReach(seat, place)).
        END.
        IF seat = mHandSeat AND held <> mHand THEN
        DO:
            FOR EACH ttMove WHERE ttMove.moveKind = INTEGER(DominionEffect:CloseUp):
                DELETE ttMove.
            END.
            before = (IF LENGTH(mHand) = 0 THEN 0 ELSE NUM-ENTRIES(mHand)).
            fromPlace = 1.
            DO place = 1 TO total:
                IF LOOKUP(STRING(place), pcDealt) > 0 THEN NEXT.
                found = FALSE.
                DO earlier = fromPlace TO before:
                    IF ENTRY(earlier, mHand) <> ENTRY(place, held) THEN NEXT.
                    fromPlace = earlier + 1.
                    found = TRUE.
                    IF DominionLayout:HandCardX(earlier, before) <> DominionLayout:HandCardX(place, total) THEN
                        AddMove(DominionEffect:CloseUp, seat, mGame:World:CardInReach(seat, place), DominionLayout:HandCardX(earlier, before), DominionLayout:HandY(),
                                DominionLayout:HandCardX(place, total), DominionLayout:HandY(), 0, 120, "h" + STRING(place)).
                    LEAVE.
                END.
                /* a Shadow card that was not there before has come up out of the deck */
                IF NOT found AND place > mGame:World:PlayerAt(seat):Hand:Total THEN
                    AddMove(DominionEffect:ShadowLeap, seat, mGame:World:CardInReach(seat, place), DominionLayout:DeckX(), DominionLayout:HandY(),
                            DominionLayout:HandCardX(place, total), DominionLayout:HandY(), 0, 400, "h" + STRING(place)).
            END.
        END.
        mHandSeat = seat.
        mHand = held.
    END METHOD.

    /* Starts a roll for every counter that has changed during the same turn. While a card is being gained the status bar shows the question
       instead, so there is nothing to roll. */
    METHOD PRIVATE VOID RollCounters():
        VAR DominionWorld world = mGame:World.
        VAR INTEGER counter.
        VAR INTEGER amount.
        VAR LOGICAL shown = (DominionAsk:DialogOf(mGame) <> DominionDialog:FromSupply AND mCountedSeat = world:ActiveSeat).
        DO counter = 1 TO 3:
            amount = (IF counter = 1 THEN world:Actions ELSE (IF counter = 2 THEN world:Buys ELSE world:Coins)).
            IF shown AND amount <> mCounted[counter] THEN
            DO:
                FOR EACH ttMove WHERE ttMove.moveKind = INTEGER(DominionEffect:CounterRoll) AND ttMove.cardNumber = counter:
                    DELETE ttMove.
                END.
                /* a roll keeps the counter in cardNumber and the old and new numbers in fromX and toX */
                AddMove(DominionEffect:CounterRoll, world:ActiveSeat, counter, mCounted[counter], 0, amount, 0, 0, 400, "").
            END.
            mCounted[counter] = amount.
        END.
        mCountedSeat = world:ActiveSeat.
    END METHOD.

    /* A gained card sparkles on its pile and flies to the discard pile of the viewed seat, or to the plate of another. */
    METHOD PRIVATE VOID AddGain(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        VAR LOGICAL viewed = (piSeat = mUi:ViewedSeat).
        AddMove(DominionEffect:GainFlight, piSeat, piCard, PileX(piCard), PileY(piCard),
                (IF viewed THEN DominionLayout:DiscardX() ELSE DominionLayout:PlateX() + 40),
                (IF viewed THEN DominionLayout:HandY() ELSE DominionLayout:PlateY(piSeat)), 0, 410, "").
    END METHOD.

    METHOD PRIVATE VOID AddCrumble(INPUT piCard AS INTEGER, INPUT piPlace AS INTEGER):
        VAR INTEGER x = DominionLayout:HandCardX(MAXIMUM(1, MINIMUM(piPlace, 10)), 10).
        AddMove(DominionEffect:Crumble, 0, piCard, x, DominionLayout:HandY() - 96, 0, 0, 0, 320, "").
    END METHOD.

    /* The thing that was refused shakes: a card of the hand (hidden where it lies while it does) or a pile. */
    METHOD PRIVATE VOID AddShake():
        VAR INTEGER total.
        VAR INTEGER card.
        CASE mUi:RefusedTarget:
            WHEN DominionTarget:HandCard THEN
            DO:
                total = mGame:World:ReachTotal(mUi:ViewedSeat).
                IF mUi:RefusedIndex < 1 OR mUi:RefusedIndex > total THEN RETURN.
                card = mGame:World:CardInReach(mUi:ViewedSeat, mUi:RefusedIndex).
                AddMove(DominionEffect:Shake, 0, card, DominionLayout:HandCardX(mUi:RefusedIndex, total), DominionLayout:HandY(), 0, 0, 0, 300, "h" + STRING(mUi:RefusedIndex)).
            END.
            WHEN DominionTarget:SupplyPile THEN
                AddMove(DominionEffect:Shake, 0, mUi:RefusedIndex, PileX(mUi:RefusedIndex), PileY(mUi:RefusedIndex), 0, 0, 0, 300, "").
        END CASE.
    END METHOD.

    METHOD PRIVATE CHARACTER HiddenNow():
        VAR CHARACTER made.
        FOR EACH ttMove WHERE ttMove.hideTag > "" BY ttMove.moveNumber:
            made = made + (IF LENGTH(made) = 0 THEN "" ELSE ",") + ttMove.hideTag.
        END.
        RETURN made.
    END METHOD.

    /* The kingdom place of a card in the supply, 1 for a card that has no pile (so that a move still has somewhere to start). */
    METHOD PRIVATE INTEGER PileX(INPUT piCard AS INTEGER):
        RETURN DominionLayout:PileX(mGame:World, piCard).
    END METHOD.

    METHOD PRIVATE INTEGER PileY(INPUT piCard AS INTEGER):
        RETURN DominionLayout:PileY(mGame:World, piCard).
    END METHOD.

    /* The tile that left was the one after the piLeft still there. The last Sun has no tile to lift: the Prophecy waking takes over. */
    METHOD PRIVATE VOID AddSun(INPUT piSeat AS INTEGER, INPUT piLeft AS INTEGER):
        VAR DominionBox box = DominionLayout:ProphecyBox().
        VAR INTEGER total = MAXIMUM(DominionRules:SunsFor(mGame:World:PlayerCount), piLeft + 1).
        IF piLeft < 1 THEN RETURN.
        AddMove(DominionEffect:SunLeaves, piSeat, 0, box:X + 6 + (IF total <= 10 THEN 11 ELSE 9) * piLeft, box:Y + 16,
                DominionLayout:PlateX() + 40, DominionLayout:PlateY(piSeat) + 20, 0, 440, "").
    END METHOD.

    METHOD PRIVATE VOID RememberKingdom():
        VAR DominionWorld world = mGame:World.
        VAR INTEGER place.
        VAR INTEGER card.
        mKingdom = "".
        mSupplyVersion = world:SupplyVersion.
        DO place = 1 TO world:SupplyTotal:
            card = world:SupplyCardAt(place).
            IF NOT CardInfo:IsKingdomCard(card) THEN NEXT.
            mKingdom = mKingdom + (IF LENGTH(mKingdom) = 0 THEN "" ELSE ",") + SUBSTITUTE("&1:&2:&3", card, PileX(card), PileY(card)).
        END.
    END METHOD.

    /* A move for every pile there was, then one for the wind over them all. A pile's move keeps when the wind reaches it in seatNumber, the
       new card of its place in toX (0 for none) and its turn to be dealt in toY. */
    METHOD PRIVATE VOID AddWind():
        VAR DominionWorld world = mGame:World.
        VAR INTEGER i.
        VAR INTEGER place.
        VAR INTEGER card.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER newCard.
        VAR INTEGER leftEdge = 800.
        VAR INTEGER topEdge = 480.
        VAR INTEGER rightEdge.
        VAR INTEGER bottomEdge.
        IF LENGTH(mKingdom) = 0 THEN RETURN.
        DO i = 1 TO NUM-ENTRIES(mKingdom):
            x = INTEGER(ENTRY(2, ENTRY(i, mKingdom), ":")).
            y = INTEGER(ENTRY(3, ENTRY(i, mKingdom), ":")).
            ASSIGN leftEdge = MINIMUM(x, leftEdge)
                   topEdge = MINIMUM(y, topEdge)
                   rightEdge = MAXIMUM(x + 56, rightEdge)
                   bottomEdge = MAXIMUM(y + 80, bottomEdge).
        END.
        DO i = 1 TO NUM-ENTRIES(mKingdom):
            x = INTEGER(ENTRY(2, ENTRY(i, mKingdom), ":")).
            y = INTEGER(ENTRY(3, ENTRY(i, mKingdom), ":")).
            newCard = 0.
            DO place = 1 TO world:SupplyTotal:
                card = world:SupplyCardAt(place).
                IF CardInfo:IsKingdomCard(card) AND PileX(card) = x AND PileY(card) = y THEN newCard = card.
            END.
            AddMove(DominionEffect:WindPile, INTEGER(TRUNCATE(480 * (x - leftEdge) / MAXIMUM(rightEdge - leftEdge, 1), 0)),
                    INTEGER(ENTRY(1, ENTRY(i, mKingdom), ":")), x, y, newCard, INTEGER(TRUNCATE((x - leftEdge) / 64, 0)), 0, 1800, "").
        END.
        AddMove(DominionEffect:WindBand, 0, 0, leftEdge, topEdge, rightEdge - leftEdge, bottomEdge - topEdge, 0, 1380, "").
    END METHOD.

    /* The time of the design that a time at the chosen speed stands for. */
    METHOD PRIVATE INTEGER Unscaled(INPUT piMs AS INTEGER):
        RETURN (IF mUi:Choices:Animation = DominionAnimation:Short THEN piMs * 2 ELSE piMs).
    END METHOD.

    /* ---------------------------------------------------------------- drawing them */

    /* On the status bar for the player whose turn it is, and on the plate of anyone else. */
    METHOD PRIVATE VOID DrawDebtLands(INPUT piElapsed AS INTEGER):
        VAR INTEGER owed = mGame:World:PlayerAt(ttMove.seatNumber):Debt.
        VAR LOGICAL onBar = (ttMove.seatNumber = mGame:World:ActiveSeat AND DominionAsk:DialogOf(mGame) <> DominionDialog:FromSupply).
        IF onBar AND owed > 0 THEN
            mRising:DebtLands(piElapsed, ttMove.lengthMs, mTable:DebtX(), DominionLayout:StatusY() + 5, MAXIMUM(owed - ttMove.cardNumber, 0), owed, TRUE).
        ELSE IF NOT onBar THEN
            mRising:DebtLands(piElapsed, ttMove.lengthMs, DominionLayout:PlateX() + 150, DominionLayout:PlateY(ttMove.seatNumber) + 23, 0, owed, FALSE).
    END METHOD.

    METHOD PRIVATE VOID DrawDebtPaid(INPUT piElapsed AS INTEGER):
        IF ttMove.seatNumber <> mGame:World:ActiveSeat OR DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply THEN RETURN.
        mRising:DebtPaid(piElapsed, ttMove.lengthMs, mTable:CounterX(3) - 16, mTable:DebtX(), DominionLayout:StatusY() + 5,
                         ttMove.cardNumber, mGame:World:PlayerAt(ttMove.seatNumber):Debt).
    END METHOD.

    METHOD PRIVATE VOID DrawEventBought(INPUT piElapsed AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR INTEGER slot.
        DO slot = 1 TO world:EventTotal:
            IF INTEGER(world:EventAt(slot)) = ttMove.cardNumber THEN
                mRising:EventBought(piElapsed, ttMove.lengthMs, world:EventAt(slot), DominionLayout:EventBox(slot, world:Prophecy <> ?)).
        END.
    END METHOD.

    /* Fast start and soft landing: from 0 to 1000 for a time from 0 to the length. */
    METHOD PRIVATE INTEGER Eased(INPUT piElapsed AS INTEGER, INPUT piLength AS INTEGER):
        VAR INTEGER rest.
        IF piLength <= 0 OR piElapsed >= piLength THEN RETURN 1000.
        rest = 1000 - INTEGER(TRUNCATE(MAXIMUM(piElapsed, 0) * 1000 / piLength, 0)).
        RETURN 1000 - INTEGER(TRUNCATE(rest * rest / 1000, 0)).
    END METHOD.

    METHOD PRIVATE INTEGER Along(INPUT piFrom AS INTEGER, INPUT piTo AS INTEGER, INPUT piThousandths AS INTEGER):
        RETURN piFrom + INTEGER(TRUNCATE((piTo - piFrom) * piThousandths / 1000, 0)).
    END METHOD.

    METHOD PRIVATE VOID DrawCard(INPUT piCard AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        mWidgets:Shadow(piX, piY, 56, 80).
        mBank:TableStamp(piCard):DrawFastTo(mCanvas, piX, piY).
    END METHOD.

    /* A band in the seat's colour swipes in from the left, holds with the name and leaves to the right. */
    METHOD PRIVATE VOID DrawBanner(INPUT piElapsed AS INTEGER):
        VAR DominionRow seatRow = DominionRow:GetEnum("Seat" + STRING(ttMove.seatNumber)).
        VAR INTEGER swipe = INTEGER(TRUNCATE(ttMove.lengthMs * 120 / 740, 0)).
        VAR INTEGER x = 220.
        VAR CHARACTER words = (IF mGame:IsHuman(ttMove.seatNumber) THEN "YOUR TURN"
                               ELSE CAPS(mGame:World:PlayerAt(ttMove.seatNumber):PlayerName) + ", TURN " + STRING(ttMove.cardNumber)).
        IF piElapsed < swipe THEN x = Along(-360, 220, Eased(piElapsed, swipe)).
        ELSE IF piElapsed > ttMove.lengthMs - swipe THEN x = Along(220, 800, Eased(piElapsed - (ttMove.lengthMs - swipe), swipe)).
        mWidgets:Box(x, 290, 360, 20, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(x + 1, 291, 358, 18, mWidgets:Shade(seatRow, 3)).
        mWidgets:Box(x + 1, 291, 358, 2, mWidgets:Shade(seatRow, 2)).
        mBank:DrawTextCentred(mCanvas, TRUE, words, x, 360, 293, mWidgets:Hue((IF seatRow = DominionRow:Seat3 THEN DominionTint:Ink ELSE DominionTint:Paper)), 2).
    END METHOD.

    /* From the hand into play, with two trail marks behind it for the middle of the way, and a dip of one pixel as it lands. */
    METHOD PRIVATE VOID DrawSlide(INPUT piElapsed AS INTEGER):
        VAR INTEGER e = Eased(piElapsed, ttMove.lengthMs).
        VAR INTEGER x = Along(ttMove.fromX, ttMove.toX, e).
        VAR INTEGER y = Along(ttMove.fromY, ttMove.toY, e).
        IF e > 200 AND e < 900 THEN
        DO:
            mWidgets:Box(Along(ttMove.fromX, ttMove.toX, e - 100) + 27, Along(ttMove.fromY, ttMove.toY, e - 100) + 40, 2, 24, mWidgets:Hue(DominionTint:GlowDim)).
            mWidgets:Box(Along(ttMove.fromX, ttMove.toX, e - 200) + 27, Along(ttMove.fromY, ttMove.toY, e - 200) + 52, 2, 16, mWidgets:Hue(DominionTint:MatLight)).
        END.
        DrawCard(ttMove.cardNumber, x, y + (IF e >= 990 THEN 1 ELSE 0)).
    END METHOD.

    /* From the deck to the hand, turning over on the way: the back, an edge, then the face. */
    METHOD PRIVATE VOID DrawDrawn(INPUT piElapsed AS INTEGER):
        VAR INTEGER e = Eased(piElapsed, ttMove.lengthMs).
        VAR INTEGER x = Along(ttMove.fromX, ttMove.toX, e).
        VAR INTEGER y = Along(ttMove.fromY, ttMove.toY, e).
        VAR INTEGER turned = INTEGER(TRUNCATE(piElapsed * 5 / ttMove.lengthMs, 0)).
        CASE turned:
            WHEN 0 OR WHEN 1 THEN
            DO:
                mWidgets:Shadow(x, y, 56, 80).
                mBank:BackStamp(DominionRow:GetEnum("Seat" + STRING(ttMove.seatNumber)), FALSE):DrawFastTo(mCanvas, x, y).
            END.
            WHEN 2 THEN mWidgets:Box(x + 27, y, 2, 80, mWidgets:Hue(DominionTint:Ink)).
            OTHERWISE DrawCard(ttMove.cardNumber, x, y).
        END CASE.
    END METHOD.

    /* A four point star on the pile for the first half, then a copy of the card flies off. */
    METHOD PRIVATE VOID DrawGain(INPUT piElapsed AS INTEGER):
        VAR INTEGER sparkle = INTEGER(TRUNCATE(ttMove.lengthMs * 210 / 410, 0)).
        VAR INTEGER arm.
        VAR INTEGER cx = ttMove.fromX + 28.
        VAR INTEGER cy = ttMove.fromY + 28.
        VAR INTEGER e.
        VAR INTEGER k.
        IF piElapsed < sparkle THEN
        DO:
            arm = 3 * (1 + INTEGER(TRUNCATE(piElapsed * 3 / sparkle, 0))).
            mWidgets:Box(cx - arm, cy, 2 * arm + 1, 1, mWidgets:Shade(DominionRow:Lit, 1)).
            mWidgets:Box(cx, cy - arm, 1, 2 * arm + 1, mWidgets:Shade(DominionRow:Lit, 1)).
            DO k = 1 TO INTEGER(TRUNCATE(arm / 2, 0)):
                mWidgets:Box(cx - k, cy - k, 1, 1, mWidgets:Shade(DominionRow:Lit, 1)).
                mWidgets:Box(cx + k, cy - k, 1, 1, mWidgets:Shade(DominionRow:Lit, 1)).
                mWidgets:Box(cx - k, cy + k, 1, 1, mWidgets:Shade(DominionRow:Lit, 1)).
                mWidgets:Box(cx + k, cy + k, 1, 1, mWidgets:Shade(DominionRow:Lit, 1)).
            END.
            mWidgets:Box(cx - arm - 1, cy - 1, 2, 3, mWidgets:Shade(DominionRow:Lit, 3)).
            mWidgets:Box(cx + arm, cy - 1, 2, 3, mWidgets:Shade(DominionRow:Lit, 3)).
            mWidgets:Box(cx - 1, cy - arm - 1, 3, 2, mWidgets:Shade(DominionRow:Lit, 3)).
            mWidgets:Box(cx - 1, cy + arm, 3, 2, mWidgets:Shade(DominionRow:Lit, 3)).
            RETURN.
        END.
        e = Eased(piElapsed - sparkle, ttMove.lengthMs - sparkle).
        DrawCard(ttMove.cardNumber, Along(ttMove.fromX, ttMove.toX, e), Along(ttMove.fromY, ttMove.toY, e)).
    END METHOD.

    /* The cosine of a whole number of tens of degrees, in thousandths. */
    METHOD PRIVATE INTEGER Cosine(INPUT piDegrees AS INTEGER):
        VAR CHARACTER quarter = "1000,985,940,866,766,643,500,342,174,0".
        VAR INTEGER turn = piDegrees MODULO 360.
        IF turn > 180 THEN turn = 360 - turn.
        IF turn <= 90 THEN RETURN INTEGER(ENTRY(INTEGER(TRUNCATE(turn / 10, 0)) + 1, quarter)).
        RETURN - INTEGER(ENTRY(INTEGER(TRUNCATE((180 - turn) / 10, 0)) + 1, quarter)).
    END METHOD.

    /* A ring of 12 grey puffs widens round the pile in three steps, turning as it goes, with the Curse inside it at the last. Then the card
       flies off. */
    METHOD PRIVATE VOID DrawPuff(INPUT piElapsed AS INTEGER):
        VAR INTEGER puffing = INTEGER(TRUNCATE(ttMove.lengthMs * 240 / 440, 0)).
        VAR INTEGER pose.
        VAR INTEGER reach.
        VAR INTEGER i.
        VAR INTEGER angle.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER colour.
        VAR INTEGER e.
        IF piElapsed >= puffing THEN
        DO:
            e = Eased(piElapsed - puffing, ttMove.lengthMs - puffing).
            DrawCard(ttMove.cardNumber, Along(ttMove.fromX, ttMove.toX, e), Along(ttMove.fromY, ttMove.toY, e)).
            RETURN.
        END.
        pose = INTEGER(TRUNCATE(piElapsed * 3 / puffing, 0)).
        reach = (IF pose = 0 THEN 8 ELSE (IF pose = 1 THEN 18 ELSE 26)).
        IF pose = 2 THEN DrawCard(ttMove.cardNumber, ttMove.fromX, ttMove.fromY).
        DO i = 0 TO 11:
            angle = 30 * i + 10 * pose.
            x = ttMove.fromX + 28 + INTEGER(TRUNCATE(reach * Cosine(angle) / 1000, 0)).
            y = ttMove.fromY + 28 + INTEGER(TRUNCATE(reach * Cosine(angle + 270) / 1000, 0)).
            colour = mWidgets:Hue((IF i MODULO 2 = 0 THEN DominionTint:PicStone ELSE DominionTint:PicStoneLight)).
            mWidgets:Box(x - 2, y - 1, 5, 3, colour).
            mWidgets:Box(x - 1, y - 2, 3, 5, colour).
        END.
    END METHOD.

    /* A stamp of which only the rows from piTop rowAt to 14 below it are shown. */
    METHOD PRIVATE VOID DrawClipped(INPUT poStamp AS PixelStamp, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piTop AS INTEGER, INPUT piColour AS INTEGER):
        VAR INTEGER cellAt.
        VAR INTEGER rowAt.
        DO rowAt = MAXIMUM(piTop - piY, 0) TO MINIMUM(poStamp:Height, piTop + 14 - piY) - 1:
            DO cellAt = 0 TO poStamp:Width - 1:
                IF poStamp:ColourAt(cellAt, rowAt) >= 0 THEN mCanvas:Plot(piX + cellAt, piY + rowAt, 0, piColour).
            END.
        END.
    END METHOD.

    /* The counter's icon is lit for the whole move. In its first 120 ms the old number slides up out of its place and the new one in from
       below, in three steps. */
    METHOD PRIVATE VOID DrawRoll(INPUT piElapsed AS INTEGER):
        VAR INTEGER counter = ttMove.cardNumber.
        VAR INTEGER x = mTable:CounterX(counter).
        VAR INTEGER y = DominionLayout:StatusY() + 4.
        VAR INTEGER rolling = INTEGER(TRUNCATE(ttMove.lengthMs * 120 / 400, 0)).
        VAR INTEGER shift.
        VAR INTEGER colour = mWidgets:Hue((IF counter = 3 THEN DominionTint:TextHi ELSE DominionTint:Text)).
        VAR CHARACTER oldDigits = STRING(ttMove.fromX).
        VAR CHARACTER newDigits = STRING(ttMove.toX).
        VAR DominionSprite lit = (IF counter = 1 THEN DominionSprite:CntAction2 ELSE (IF counter = 2 THEN DominionSprite:CntBuy2 ELSE DominionSprite:CntCoin2)).
        IF DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply THEN RETURN.
        mBank:SpriteStamp(lit, DominionRow:Treasure):DrawFastTo(mCanvas, x - 16, y + 1).
        IF piElapsed >= rolling THEN RETURN.
        shift = INTEGER(TRUNCATE(14 * (1 + INTEGER(TRUNCATE(piElapsed * 3 / rolling, 0))) / 4, 0)).
        mWidgets:Box(x, y, CardText:BigWidth(newDigits, 2), 14, mWidgets:Shade(DominionRow:Panel, 3)).
        DrawClipped(mBank:TextStamp(TRUE, oldDigits, colour, 2), x, y - shift, y, colour).
        DrawClipped(mBank:TextStamp(TRUE, newDigits, colour, 2), x, y + 14 - shift, y, colour).
    END METHOD.

    /* A card of the hand on its way to its new place. */
    METHOD PRIVATE VOID DrawCloseUp(INPUT piElapsed AS INTEGER):
        VAR INTEGER place = INTEGER(SUBSTRING(ttMove.hideTag, 2)).
        IF ttMove.seatNumber <> mUi:ViewedSeat OR place > mGame:World:ReachTotal(mUi:ViewedSeat) THEN RETURN.
        mTable:DrawHandCard(place, Along(ttMove.fromX, ttMove.toX, Eased(piElapsed, ttMove.lengthMs))).
    END METHOD.

    /* Four backs split into two halves and square up again, twice. */
    METHOD PRIVATE VOID DrawRiffle(INPUT piElapsed AS INTEGER):
        VAR INTEGER pose = INTEGER(TRUNCATE(piElapsed * 8 / ttMove.lengthMs, 0)) MODULO 4.
        VAR INTEGER apart.
        VAR INTEGER i.
        VAR PixelStamp cardBack = mBank:BackStamp(DominionRow:GetEnum("Seat" + STRING(ttMove.seatNumber)), FALSE).
        CASE pose:
            WHEN 0 THEN apart = 8.
            WHEN 1 THEN apart = 12.
            WHEN 2 THEN apart = 4.
            OTHERWISE apart = 0.
        END CASE.
        DO i = 3 TO 0 BY -1:
            cardBack:DrawFastTo(mCanvas, ttMove.fromX + (IF i MODULO 2 = 0 THEN - apart ELSE apart) + 2 * i, ttMove.fromY - 6 + 2 * i).
        END.
    END METHOD.

    /* The trashed card cracks, breaks into blocks and falls: more of it gone each quarter of the time. */
    METHOD PRIVATE VOID DrawCrumble(INPUT piElapsed AS INTEGER):
        VAR INTEGER quarter = INTEGER(TRUNCATE(piElapsed * 4 / ttMove.lengthMs, 0)).
        VAR INTEGER gone.
        VAR INTEGER i.
        VAR INTEGER block.
        VAR INTEGER blockX.
        VAR INTEGER blockY.
        VAR DominionRow tones = CardInfo:FrameRow(ttMove.cardNumber).
        CASE quarter:
            WHEN 0 THEN gone = 0.
            WHEN 1 THEN gone = 40.
            WHEN 2 THEN gone = 140.
            OTHERWISE gone = 280.
        END CASE.
        mBank:TableStamp(ttMove.cardNumber):DrawFastTo(mCanvas, ttMove.fromX, ttMove.fromY).
        IF quarter = 0 THEN
            DO i = 0 TO 9:
                mWidgets:Box(ttMove.fromX + 12 + (i * 17) MODULO 32, ttMove.fromY + 8 + 6 * i, 6, 1, mWidgets:Hue(DominionTint:Danger)).
            END.
        /* the blocks go in an order scattered by a step that shares nothing with their number, 14 across and 20 down */
        DO i = 0 TO gone - 1:
            block = (i * 97) MODULO 280.
            blockX = ttMove.fromX + 4 * (block MODULO 14).
            blockY = ttMove.fromY + 4 * INTEGER(TRUNCATE(block / 14, 0)).
            mWidgets:Box(blockX, blockY, 4, 4, mWidgets:Hue(DominionTint:Mat)).
        END.
        DO i = 0 TO MINIMUM(gone, 40) - 1:
            block = (i * 97) MODULO 280.
            mWidgets:Box(ttMove.fromX + 4 * (block MODULO 14), ttMove.fromY + 4 * INTEGER(TRUNCATE(block / 14, 0)) + 4 * quarter * quarter, 2, 2,
                         mWidgets:Shade(tones, 2 + (i MODULO 3))).
        END.
    END METHOD.

    /* The slot of a pile that has run out flashes, then wears a red ring. */
    METHOD PRIVATE VOID DrawPileOut(INPUT piElapsed AS INTEGER):
        IF piElapsed < INTEGER(TRUNCATE(ttMove.lengthMs / 6, 0)) THEN mWidgets:Box(ttMove.fromX, ttMove.fromY, 56, 80, mWidgets:Hue(DominionTint:PaperLight)).
        ELSE
        DO:
            mWidgets:Ring(ttMove.fromX, ttMove.fromY, 56, 80, mWidgets:Hue(DominionTint:Danger), 1, FALSE).
            mWidgets:Ring(ttMove.fromX, ttMove.fromY, 56, 80, mWidgets:Hue(DominionTint:Danger), 2, FALSE).
        END.
    END METHOD.

    /* Across 2, back 2, across 1, back 1 and still, with a red ring and the no mark. */
    METHOD PRIVATE VOID DrawShake(INPUT piElapsed AS INTEGER):
        VAR INTEGER beat = INTEGER(TRUNCATE(piElapsed * 15 / ttMove.lengthMs, 0)).
        VAR INTEGER nudge.
        VAR INTEGER x.
        CASE beat:
            WHEN 0 THEN nudge = 2.
            WHEN 1 THEN nudge = -2.
            WHEN 2 THEN nudge = 1.
            WHEN 3 THEN nudge = -1.
            OTHERWISE nudge = 0.
        END CASE.
        x = ttMove.fromX + nudge.
        DrawCard(ttMove.cardNumber, x, ttMove.fromY).
        mWidgets:Ring(x, ttMove.fromY, 56, 80, mWidgets:Hue(DominionTint:Danger), 1, FALSE).
        mBank:SpriteStamp(DominionSprite:Nope, ?):DrawFastTo(mCanvas, x + 22, ttMove.fromY + 30).
    END METHOD.

END CLASS.
