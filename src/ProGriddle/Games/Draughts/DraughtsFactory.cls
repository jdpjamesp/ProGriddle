/* Builds the pieces of a draughts game. The store is an ArrayStore with the layers piece and view
   on a bounded 8 x 8 grid. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsFactory FINAL:

    /* The layers of a draughts grid, in order. */
    METHOD PUBLIC STATIC CHARACTER Layers():
        RETURN "piece,view".
    END METHOD.

    /* An empty 8 x 8 grid. */
    METHOD PUBLIC STATIC Grid CreateGrid():
        RETURN NEW Grid(NEW ArrayStore(8, 8, Layers()), NEW BoundedTopology(), NEW MooreNeighbourhood()).
    END METHOD.

    /* A new game, with the player as Black. poOpponent chooses the computer's moves and poModel
       learns about the player and says how strong the computer should be. */
    METHOD PUBLIC STATIC DraughtsGame Create(INPUT poOpponent AS IDraughtsOpponent, INPUT poModel AS IPlayerModel):
        RETURN NEW DraughtsGame(CreateGrid(), poOpponent, poModel).
    END METHOD.

END CLASS.
