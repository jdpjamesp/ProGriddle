/* AttackFlow: taking the other players in turn order, pausing for a question, and finishing. */
USING OpenEdge.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.AttackFlowTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(3).
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Copper,Copper,Estate,Silver,Gold").
        DominionScene:Fill(mWorld:PlayerAt(3):Hand, "Copper,Copper,Estate").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID StartPausesAtTheFirstPlayerWhoMustAnswer():
        AttackFlow:Start(mWorld, INTEGER(CardKind:Militia)).
        Assert:Equals(INTEGER(CardKind:Militia), mWorld:AttackCard).
        Assert:Equals(1, mWorld:AttackCursor).
        Assert:Equals(2, mWorld:Pending:Seat).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID StartFinishesAtOnceWhenNobodyHasToAnswer():
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Copper").
        AttackFlow:Start(mWorld, INTEGER(CardKind:Militia)).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:IsTrue(mWorld:AttackCard = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheOrderIsTheTurnOrderAfterTheAttacker():
        mWorld:ActiveSeat = 2.
        DominionScene:Fill(mWorld:PlayerAt(3):Hand, "Copper,Copper,Estate,Silver,Gold").
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Copper,Estate,Silver,Gold").
        AttackFlow:Start(mWorld, INTEGER(CardKind:Militia)).
        Assert:Equals(3, mWorld:Pending:Seat).
        Turn:Choose(mWorld, "1,2").
        Assert:Equals(1, mWorld:Pending:Seat).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ProceedCarriesOnFromWhereTheFlowGotTo():
        AttackFlow:Start(mWorld, INTEGER(CardKind:Militia)).
        mWorld:ClearAsk().
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Copper").
        AttackFlow:Proceed(mWorld).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:IsTrue(mWorld:AttackCard = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ReactedCalledDirectlyWithOptionOneSkipsThatPlayerAndMovesOn():
        VAR PendingChoice asked.
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Moat,Copper,Estate,Silver,Gold").
        DominionScene:Fill(mWorld:PlayerAt(3):Hand, "Copper,Copper,Estate,Silver,Gold").
        AttackFlow:Start(mWorld, INTEGER(CardKind:Militia)).
        asked = mWorld:Pending.
        mWorld:ClearAsk().
        AttackFlow:Reacted(mWorld, asked, "1").
        Assert:Equals(3, mWorld:Pending:Seat).
        Assert:Equals(5, mWorld:PlayerAt(2):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ReactedWithOptionOneSkipsThePlayerAndWithOptionTwoHitsThem():
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Moat,Copper,Estate,Silver,Gold").
        AttackFlow:Start(mWorld, INTEGER(CardKind:Militia)).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickOption).
        Turn:Choose(mWorld, "2").
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
        Assert:Equals(2, mWorld:Pending:Seat).
    END METHOD.

END CLASS.
