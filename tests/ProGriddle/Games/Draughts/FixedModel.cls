/* Test double: a player model with a level the test chooses and a record of what it was told. Not a
   test class itself (the name does not end in Tests). */
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.FixedModel IMPLEMENTS IPlayerModel:

    VAR PRIVATE DECIMAL[6] mTrait.

    DEFINE PUBLIC PROPERTY Level AS INTEGER NO-UNDO
        GET.
        SET.

    DEFINE PUBLIC PROPERTY Confidence AS INTEGER NO-UNDO
        GET.
        SET.

    DEFINE PUBLIC PROPERTY GamesBegun AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY MovesObserved AS CHARACTER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY LastResult AS DraughtsResult NO-UNDO
        GET.
        PRIVATE SET.

    CONSTRUCTOR PUBLIC FixedModel(INPUT piLevel AS INTEGER):
        Level = piLevel.
    END CONSTRUCTOR.

    /* Sets what the model says about a trait (1 to 6). */
    METHOD PUBLIC VOID SetTrait(INPUT piTrait AS INTEGER, INPUT pdValue AS DECIMAL):
        mTrait[piTrait] = pdValue.
    END METHOD.

    METHOD PUBLIC DECIMAL TraitValue(INPUT piTrait AS INTEGER):
        RETURN mTrait[piTrait].
    END METHOD.

    METHOD PUBLIC VOID BeginGame():
        GamesBegun = GamesBegun + 1.
    END METHOD.

    METHOD PUBLIC VOID Observe(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER, INPUT pcMove AS CHARACTER):
        MovesObserved = MovesObserved + (IF MovesObserved <> "" THEN "," ELSE "") + pcMove.
    END METHOD.

    METHOD PUBLIC VOID RecordGame(INPUT poResult AS DraughtsResult):
        LastResult = poResult.
    END METHOD.

END CLASS.
