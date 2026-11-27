/* Where the active player is in the turn: Acting (may play action cards), Buying (may play treasure and buy) or Finished (the game is over). The cleanup happens at once when the turn ends, so it is not a phase. */
ENUM ProGriddle.Games.Dominion.TurnPhase:

    DEFINE ENUM Acting = 0
                Buying
                Finished.

END ENUM.
