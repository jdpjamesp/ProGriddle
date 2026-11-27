/* Test double: a computer player that plays the moves it was given, in order, and starts again at
   the first when it runs out. Not a test class itself (the name does not end in Tests). */
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.ScriptedDraughtsOpponent IMPLEMENTS IDraughtsOpponent:

    VAR PRIVATE CHARACTER mMoves.
    VAR PRIVATE INTEGER mNext = 1.

    /* How many times it has been asked for a move. */
    DEFINE PUBLIC PROPERTY Calls AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* pcMoves is a comma separated list of moves such as "22-18,18-14". */
    CONSTRUCTOR PUBLIC ScriptedDraughtsOpponent(INPUT pcMoves AS CHARACTER):
        mMoves = pcMoves.
    END CONSTRUCTOR.

    METHOD PUBLIC CHARACTER ChooseMove(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER):
        VAR CHARACTER chosen.
        IF mMoves = "" THEN UNDO, THROW NEW GridException("The script has no moves").
        chosen = ENTRY(mNext, mMoves).
        mNext = (IF mNext >= NUM-ENTRIES(mMoves) THEN 1 ELSE mNext + 1).
        Calls = Calls + 1.
        RETURN chosen.
    END METHOD.

END CLASS.
