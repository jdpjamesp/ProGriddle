/* Reading an answer, putting its positions in the right order, and refusing a bad answer. */
USING OpenEdge.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.PicksTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(2).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Silver,Gold,Estate").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EntriesCountsTheNumbersAndAnEmptyAnswerHasNone():
        Assert:Equals(0, Picks:Entries("")).
        Assert:Equals(0, Picks:Entries(?)).
        Assert:Equals(1, Picks:Entries("4")).
        Assert:Equals(3, Picks:Entries("1,2,3")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PickAtReadsTheNthNumber():
        Assert:Equals(2, Picks:PickAt("5,2,9", 2)).
        Assert:Equals(9, Picks:PickAt("5, 2, 9", 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HighestFirstPutsTheBiggestPositionFirst():
        Assert:Equals("4,3,1", Picks:HighestFirst("3,1,4")).
        Assert:Equals("2", Picks:HighestFirst("2")).
        Assert:Equals("", Picks:HighestFirst("")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AHandAnswerNeedsTheRightNumberOfPositionsThatAreInTheHandAndDifferent():
        VAR PendingChoice q = NEW PendingChoice(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Cellar), 1, 1, 2, 0, "x").
        Assert:Equals("", Picks:Problem(mWorld, q, "1")).
        Assert:Equals("", Picks:Problem(mWorld, q, "4,2")).
        Assert:IsTrue(Picks:Problem(mWorld, q, "") > "").
        Assert:IsTrue(Picks:Problem(mWorld, q, "1,2,3") > "").
        Assert:IsTrue(Picks:Problem(mWorld, q, "5") > "").
        Assert:IsTrue(Picks:Problem(mWorld, q, "0") > "").
        Assert:IsTrue(Picks:Problem(mWorld, q, "2,2") > "").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASupplyAnswerNeedsAPileWithCardsThatCostsNoMoreThanTheAllowance():
        VAR PendingChoice q = NEW PendingChoice(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:Workshop), 1, 1, 1, 4, "x").
        Assert:Equals("", Picks:Problem(mWorld, q, STRING(INTEGER(CardKind:Smithy)))).
        Assert:IsTrue(Picks:Problem(mWorld, q, STRING(INTEGER(CardKind:Market))) > "").
        Assert:IsTrue(Picks:Problem(mWorld, q, "30") > "").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnOptionAnswerMustBeOneOfTheOptions():
        VAR PendingChoice q = NEW PendingChoice(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:Equals("", Picks:Problem(mWorld, q, "1")).
        Assert:Equals("", Picks:Problem(mWorld, q, "2")).
        Assert:IsTrue(Picks:Problem(mWorld, q, "3") > "").
        Assert:IsTrue(Picks:Problem(mWorld, q, "0") > "").
    END METHOD.

END CLASS.
