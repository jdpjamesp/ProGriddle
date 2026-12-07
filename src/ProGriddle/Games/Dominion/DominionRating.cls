/* How strong the human is, on the same 0 to 100 as SkilledBrain, kept in the settings with whether the opponents are to adapt to it.

   After a game each opponent is compared with the human: finishing ahead counts 1, level a half and behind 0, and each result is set against
   the share expected from the two strengths (measured with tools/brain-arena.p: 20 points of skill win about 78 games in 100). The rating moves
   by the average difference, in big steps for the first games and smaller ones once it has settled.

   Settings keys: dominion.rating.level, dominion.rating.games and dominion.adapt. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionRating FINAL:

    VAR PRIVATE ISettings mSettings.

    /* The human's strength, 40 before any game has been rated. */
    DEFINE PUBLIC PROPERTY Level AS INTEGER NO-UNDO
        GET():
            RETURN MAXIMUM(MINIMUM(mSettings:GetInteger("dominion.rating.level", 40), 100), 0).
        END GET.

    /* The games rated so far. */
    DEFINE PUBLIC PROPERTY Games AS INTEGER NO-UNDO
        GET():
            RETURN mSettings:GetInteger("dominion.rating.games", 0).
        END GET.

    /* What the last rated game did to the level. */
    DEFINE PUBLIC PROPERTY LastChange AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* True when the opponents are to play at a strength set from the level. */
    DEFINE PUBLIC PROPERTY Adaptive AS LOGICAL NO-UNDO
        GET():
            RETURN mSettings:GetLogical("dominion.adapt", FALSE).
        END GET.
        SET(INPUT plAdaptive AS LOGICAL):
            mSettings:SetLogical("dominion.adapt", plAdaptive).
            mSettings:Save().
        END SET.

    CONSTRUCTOR PUBLIC DominionRating(INPUT poSettings AS ISettings):
        IF NOT VALID-OBJECT(poSettings) THEN UNDO, THROW NEW GridException("A rating needs settings to be kept in").
        mSettings = poSettings.
    END CONSTRUCTOR.

    /* The share of games the human is expected to win from an opponent of a strength. */
    METHOD PUBLIC DECIMAL Expected(INPUT piOpponent AS INTEGER):
        RETURN 1 / (1 + EXP(10, DECIMAL(piOpponent - Level) / 37)).
    END METHOD.

    /* Rates a finished game in which the human sat in piSeat. pcSkills is the strength of every seat in order, as a comma list (the human's own entry is not read). */
    METHOD PUBLIC VOID Record(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER, INPUT pcSkills AS CHARACTER):
        VAR INTEGER seat.
        VAR INTEGER mine.
        VAR INTEGER theirs.
        VAR DECIMAL difference.
        VAR INTEGER step.
        VAR INTEGER before.
        IF NOT poWorld:GameOver THEN UNDO, THROW NEW GridException("Only a finished game is rated").
        IF NUM-ENTRIES(pcSkills) <> poWorld:PlayerCount OR poWorld:PlayerCount < 2 THEN UNDO, THROW NEW GridException("A rating needs the strength of every seat").
        before = Level.
        mine = Scoring:RankOf(poWorld, piSeat).
        DO seat = 1 TO poWorld:PlayerCount:
            IF seat <> piSeat THEN
            DO:
                theirs = Scoring:RankOf(poWorld, seat).
                difference = difference + (IF mine < theirs THEN 1.0 ELSE IF mine = theirs THEN 0.5 ELSE 0.0) - Expected(INTEGER(ENTRY(seat, pcSkills))).
            END.
        END.
        step = MAXIMUM(34 - 4 * Games, 12).
        LastChange = INTEGER(ROUND(step * difference / (poWorld:PlayerCount - 1), 0)).
        LastChange = MAXIMUM(MINIMUM(before + LastChange, 100), 0) - before.
        mSettings:SetInteger("dominion.rating.level", before + LastChange).
        mSettings:SetInteger("dominion.rating.games", Games + 1).
        mSettings:Save().
    END METHOD.

END CLASS.
