/* Chooses the computer's move. */
USING ProGriddle.Games.Draughts.*.

INTERFACE ProGriddle.Games.Draughts.IDraughtsOpponent:

    /* One of the legal moves of piSide in pcPosition, in the notation of DraughtsRules. Throws
       GridException when the side has no legal move. */
    METHOD PUBLIC CHARACTER ChooseMove(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER).

END INTERFACE.
