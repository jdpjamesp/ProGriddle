USING OpenEdge.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsStyleTests:

    VAR PRIVATE FixedModel mModel.

    @Setup.
    METHOD PUBLIC VOID BuildModel():
        mModel = NEW FixedModel(50).
        mModel:Confidence = 100.
    END METHOD.

    METHOD PRIVATE INTEGER ShiftFor(INPUT pcMove AS CHARACTER):
        VAR CHARACTER start = DraughtsRules:StartPosition().
        RETURN DraughtsStyle:Shift(start, DraughtsRules:Play(start, pcMove), 1, mModel).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMostAMoveIsPushedIsFifteen():
        Assert:Equals(15, DraughtsStyle:MaxShift()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithNoHabitsKnownThereIsNoPush():
        Assert:Equals(0, ShiftFor("9-14")).
        Assert:Equals(0, ShiftFor("9-13")).
        Assert:Equals(0, DraughtsStyle:Liking(DraughtsRules:StartPosition(), 1, mModel)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithNoConfidenceThereIsNoPush():
        mModel:SetTrait(2, -1).
        mModel:Confidence = 0.
        Assert:Equals(0, ShiftFor("9-14")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlayerWhoIgnoresTheCentreIsMetByAComputerThatTakesIt():
        mModel:SetTrait(2, -1).
        Assert:Equals(6, ShiftFor("9-14")).
        Assert:Equals(0, ShiftFor("12-16")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlayerWhoHugsTheEdgesIsMetByAComputerThatTakesTheCentre():
        mModel:SetTrait(4, 1).
        Assert:Equals(6, ShiftFor("9-14")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlayerWhoDoesNotGuardTheBackRowIsMetByAnAdvance():
        mModel:SetTrait(3, -1).
        Assert:Equals(3, ShiftFor("9-13")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlayerWhoRushesForwardIsMetByAHomeGuard():
        VAR CHARACTER before = DraughtsBoards:Build("2:1,6:1,30:3").
        mModel:SetTrait(1, 1).
        Assert:Equals(-8, DraughtsStyle:Shift(before, DraughtsRules:Play(before, "2-7"), 1, mModel)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlayerWhoChasesKingsIsMetByAHomeGuardToo():
        VAR CHARACTER before = DraughtsBoards:Build("2:1,6:1,30:3").
        mModel:SetTrait(6, 1).
        Assert:Equals(-8, DraughtsStyle:Shift(before, DraughtsRules:Play(before, "2-7"), 1, mModel)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HalfTheConfidenceIsHalfThePush():
        mModel:SetTrait(2, -1).
        mModel:Confidence = 50.
        Assert:Equals(3, ShiftFor("9-14")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePushIsNeverMoreThanFifteenEitherWay():
        VAR CHARACTER few = DraughtsBoards:Build("1:1").
        VAR CHARACTER many = DraughtsBoards:Build("10:1,11:1,14:1").
        mModel:SetTrait(2, -1).
        mModel:SetTrait(4, 1).
        Assert:Equals(15, DraughtsStyle:Shift(few, many, 1, mModel)).
        Assert:Equals(-15, DraughtsStyle:Shift(many, few, 1, mModel)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhiteIsJudgedFromItsOwnEnd():
        VAR CHARACTER before = DraughtsBoards:Build("23:3,3:1").
        mModel:SetTrait(3, -1).
        /* a white man moving up the board advances: 23 to 19 is one more row for White */
        Assert:Equals(3, DraughtsStyle:Shift(before, DraughtsRules:Play(before, "23-19"), 2, mModel)).
    END METHOD.

END CLASS.
