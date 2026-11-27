/* The computer player that matches the human. It asks the player model how strong to be (Level, 0 to
   100) and plays at that strength:

   - the level sets how far ahead it looks: 1 move at level 0 up to 6 at level 100
   - every legal move is scored by the search, and the choice is weighted by the scores, so a high
     level nearly always plays the best move and a low level often plays a worse one, the way a
     person does. The weight of a move is e to the power of minus (its score behind the best) divided
     by a temperature that falls as the level rises
   - the choice comes from an injected random source, so a seeded one plays the same game every time

   - the score of each move is nudged by up to 15 hundredths of a man for the player's style (DraughtsStyle), so
     among moves that are about as good it prefers the ones that suit the player least (a player who ignores the
     centre meets a computer that holds it)

   A forced move (only one legal move) is just played. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.AdaptiveOpponent FINAL IMPLEMENTS IDraughtsOpponent:

    VAR PRIVATE IPlayerModel mModel.
    VAR PRIVATE IRandom mRandom.
    VAR PRIVATE DraughtsSearch mSearch.

    CONSTRUCTOR PUBLIC AdaptiveOpponent(INPUT poModel AS IPlayerModel, INPUT poRandom AS IRandom, INPUT poSearch AS DraughtsSearch):
        IF NOT VALID-OBJECT(poModel) THEN UNDO, THROW NEW GridException("The opponent needs a player model").
        IF NOT VALID-OBJECT(poRandom) THEN UNDO, THROW NEW GridException("The opponent needs a random source").
        IF NOT VALID-OBJECT(poSearch) THEN UNDO, THROW NEW GridException("The opponent needs a search").
        mModel = poModel.
        mRandom = poRandom.
        mSearch = poSearch.
    END CONSTRUCTOR.

    /* How many moves ahead to look at a level. */
    METHOD PUBLIC STATIC INTEGER DepthFor(INPUT piLevel AS INTEGER):
        RETURN 1 + INTEGER(TRUNCATE(MAXIMUM(0, MINIMUM(100, piLevel)) / 20, 0)).
    END METHOD.

    /* How forgiving the choice is at a level: the score gap, in hundredths of a man, at which a worse
       move is still about a third as likely as the best. Large at a low level, small at a high one. */
    METHOD PUBLIC STATIC INTEGER TemperatureFor(INPUT piLevel AS INTEGER):
        VAR INTEGER gap = 100 - MAXIMUM(0, MINIMUM(100, piLevel)).
        RETURN 2 + INTEGER(TRUNCATE(gap * gap / 60, 0)).
    END METHOD.

    METHOD PUBLIC CHARACTER ChooseMove(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER):
        VAR CHARACTER moves = DraughtsRules:Moves(pcPosition, piSide).
        VAR CHARACTER scores.
        VAR INTEGER skill = mModel:Level.
        VAR INTEGER n.
        VAR INTEGER i.
        VAR INTEGER topScore = -99999.
        VAR INTEGER temperature = TemperatureFor(skill).
        VAR DECIMAL weightSum.
        VAR DECIMAL pick.
        VAR DECIMAL running.
        VAR DECIMAL weight.
        VAR INTEGER[] adjusted.
        IF moves = "" THEN UNDO, THROW NEW GridException("There is no legal move to choose").
        n = NUM-ENTRIES(moves).
        IF n = 1 THEN RETURN moves.
        EXTENT(adjusted) = n.
        scores = mSearch:ScoreMoves(pcPosition, piSide, DepthFor(skill)).
        /* the search's score for each move, nudged a little by what is known of the player's style */
        DO i = 1 TO n:
            adjusted[i] = INTEGER(ENTRY(i, scores)) + DraughtsStyle:Shift(pcPosition, DraughtsRules:Play(pcPosition, ENTRY(i, moves)), piSide, mModel).
            IF adjusted[i] > topScore THEN topScore = adjusted[i].
        END.
        DO i = 1 TO n:
            weightSum = weightSum + WeightOf(topScore - adjusted[i], temperature).
        END.
        pick = mRandom:NextDecimal() * weightSum.
        DO i = 1 TO n:
            weight = WeightOf(topScore - adjusted[i], temperature).
            running = running + weight.
            IF pick < running THEN RETURN ENTRY(i, moves).
        END.
        /* rounding can leave pick at the very end: take the last move that is as good as any */
        RETURN ENTRY(n, moves).
    END METHOD.

    /* The chance weight of a move that is piBehind behind the best. */
    METHOD PUBLIC STATIC DECIMAL WeightOf(INPUT piBehind AS INTEGER, INPUT piTemperature AS INTEGER):
        IF piBehind <= 0 THEN RETURN 1.
        IF piBehind > piTemperature * 30 THEN RETURN 0.
        RETURN EXP(2.718281828, - DECIMAL(piBehind) / piTemperature).
    END METHOD.

END CLASS.
