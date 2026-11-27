/* What the computer knows about the human player, and how it learns more. The game tells the
   model about every move the player makes and how each game ended. The opponent reads Level to
   decide how well to play. */
USING ProGriddle.Games.Draughts.*.

INTERFACE ProGriddle.Games.Draughts.IPlayerModel:

    /* How strong the computer should play, 0 (random legal moves) to 100 (as well as it can).
       It moves towards the point where the player wins about half the games. */
    DEFINE PUBLIC PROPERTY Level AS INTEGER NO-UNDO
        GET.

    /* How sure the model is of its picture of the player's style, 0 to 100. */
    DEFINE PUBLIC PROPERTY Confidence AS INTEGER NO-UNDO
        GET.

    /* How strongly the player shows a style trait, -1 to +1: trait 1 advances pieces, 2 fights for the
       centre, 3 guards the back row, 4 hugs the edges, 5 plays safe, 6 chases kings. 0 when unknown. */
    METHOD PUBLIC DECIMAL TraitValue(INPUT piTrait AS INTEGER).

    /* A new game is starting. */
    METHOD PUBLIC VOID BeginGame().

    /* The player chose pcMove in pcPosition, playing piSide. Forced moves (only one legal move)
       say nothing about the player and are ignored. */
    METHOD PUBLIC VOID Observe(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER, INPUT pcMove AS CHARACTER).

    /* The game is over. */
    METHOD PUBLIC VOID RecordGame(INPUT poResult AS DraughtsResult).

END INTERFACE.
