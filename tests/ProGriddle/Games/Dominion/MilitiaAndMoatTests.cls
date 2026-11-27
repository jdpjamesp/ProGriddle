/* Militia (an attack: +2 coins, the others discard down to 3) and Moat's reaction, which go through AttackFlow and a question for each player in turn. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.MilitiaAndMoatTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(3).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Militia,Copper").
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Copper,Copper,Estate,Silver,Gold").
        DominionScene:Fill(mWorld:PlayerAt(3):Hand, "Copper,Copper,Estate").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MilitiaGivesTwoCoinsAndAsksTheNextPlayerWithMoreThanThreeCards():
        Turn:PlayAction(mWorld, 1).
        Assert:Equals(2, mWorld:Coins).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(2, mWorld:Pending:Seat).
        Assert:Equals(2, mWorld:Pending:MinPicks).
        Assert:Equals(2, mWorld:Pending:MaxPicks).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePlayerDiscardsTheChosenCardsAndAPlayerWithThreeOrFewerIsNotAsked():
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, "3,1").
        Assert:Equals(3, mWorld:PlayerAt(2):Hand:Total).
        Assert:Equals(2, mWorld:PlayerAt(2):Discard:Total).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:IsTrue(mWorld:AttackCard = ?).
        Assert:Equals(3, mWorld:PlayerAt(3):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMoatInHandIsOfferedFirstAndRevealingItBlocksTheAttack():
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Moat,Copper,Estate,Silver,Gold").
        Turn:PlayAction(mWorld, 1).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickOption).
        Assert:Equals(2, mWorld:Pending:Seat).
        Turn:Choose(mWorld, "1").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(5, mWorld:PlayerAt(2):Hand:Total).
        Assert:IsTrue(INDEX(mWorld:GameLog:LineAt(1), "reveals Moat") > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NotRevealingTheMoatMeansTheAttackHits():
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Moat,Copper,Estate,Silver,Gold").
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, "2").
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
        Assert:Equals(2, mWorld:Pending:Seat).
        Turn:Choose(mWorld, "2,3").
        Assert:Equals(3, mWorld:PlayerAt(2):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheAttackGoesOnToTheNextPlayerAfterAMoatBlocksIt():
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Moat,Copper,Estate,Silver,Gold").
        DominionScene:Fill(mWorld:PlayerAt(3):Hand, "Copper,Copper,Estate,Silver,Gold").
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, "1").
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(3, mWorld:Pending:Seat).
        Turn:Choose(mWorld, "1,2").
        Assert:Equals(3, mWorld:PlayerAt(3):Hand:Total).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlayerCannotDiscardTheWrongNumberOfCards():
        VAR LOGICAL refused.
        Turn:PlayAction(mWorld, 1).
        DO ON ERROR UNDO, THROW:
            Turn:Choose(mWorld, "1").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MoatPlayedByItsOwnerJustDrawsTwoCards():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Moat").
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold,Silver").
        Turn:PlayAction(mWorld, 1).
        Assert:Equals(2, mWorld:PlayerAt(1):Hand:Total).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

END CLASS.
