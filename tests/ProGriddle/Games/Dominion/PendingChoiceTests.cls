/* A question holds exactly what it was made with. */
USING OpenEdge.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.PendingChoiceTests:

    @Test.
    METHOD PUBLIC VOID AQuestionKeepsItsKindSeatSourceStagePicksAllowanceAndHint():
        VAR PendingChoice q = NEW PendingChoice(ChoiceKind:PickFromSupply, 3, INTEGER(CardKind:Remodel), 2, 1, 2, 6, "GAIN A CARD").
        Assert:IsTrue(q:Kind = ChoiceKind:PickFromSupply).
        Assert:Equals(3, q:Seat).
        Assert:Equals(INTEGER(CardKind:Remodel), q:Source).
        Assert:Equals(2, q:Stage).
        Assert:Equals(1, q:MinPicks).
        Assert:Equals(2, q:MaxPicks).
        Assert:Equals(6, q:Allowance).
        Assert:Equals("GAIN A CARD", q:HintText).
    END METHOD.

END CLASS.
