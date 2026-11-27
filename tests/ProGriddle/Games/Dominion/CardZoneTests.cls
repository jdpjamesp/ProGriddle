/* A zone of cards: adding, taking, finding, counting, moving, shuffling, and the limits. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardZoneTests:

    VAR PRIVATE CardZone mZone.

    @Setup.
    METHOD PUBLIC VOID BuildZone():
        mZone = NEW CardZone().
        DominionScene:Fill(mZone, "Copper,Silver,Gold").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CardsAreHeldInOrderFromTheBottom():
        Assert:Equals(3, mZone:Total).
        Assert:Equals(INTEGER(CardKind:Copper), mZone:CardAt(1)).
        Assert:Equals(INTEGER(CardKind:Gold), mZone:CardAt(3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AddCardPutsACardOnTheTop():
        mZone:AddCard(INTEGER(CardKind:Estate)).
        Assert:Equals(4, mZone:Total).
        Assert:Equals(INTEGER(CardKind:Estate), mZone:CardAt(4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TakeTopRemovesAndReturnsTheTopCard():
        Assert:Equals(INTEGER(CardKind:Gold), mZone:TakeTop()).
        Assert:Equals(2, mZone:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TakeAtRemovesACardAndTheOthersCloseUp():
        Assert:Equals(INTEGER(CardKind:Silver), mZone:TakeAt(2)).
        Assert:Equals(2, mZone:Total).
        Assert:Equals(INTEGER(CardKind:Gold), mZone:CardAt(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FindCardGivesTheLowestPositionOrZero():
        mZone:AddCard(INTEGER(CardKind:Copper)).
        Assert:Equals(1, mZone:FindCard(INTEGER(CardKind:Copper))).
        Assert:Equals(3, mZone:FindCard(INTEGER(CardKind:Gold))).
        Assert:Equals(0, mZone:FindCard(INTEGER(CardKind:Curse))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CountOfCountsOneKindOfCard():
        mZone:AddCard(INTEGER(CardKind:Copper)).
        Assert:Equals(2, mZone:CountOf(INTEGER(CardKind:Copper))).
        Assert:Equals(0, mZone:CountOf(INTEGER(CardKind:Duchy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MoveAllToPutsEveryCardOnTheOtherZoneAndEmptiesThisOne():
        VAR CardZone other = NEW CardZone().
        DominionScene:Fill(other, "Estate").
        mZone:MoveAllTo(other).
        Assert:Equals(0, mZone:Total).
        Assert:Equals(4, other:Total).
        Assert:Equals(INTEGER(CardKind:Estate), other:CardAt(1)).
        Assert:Equals(INTEGER(CardKind:Gold), other:CardAt(4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RemoveAllEmptiesTheZone():
        mZone:RemoveAll().
        Assert:Equals(0, mZone:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ShuffleWithKeepsTheSameCardsAndSameSeedGivesSameOrder():
        VAR CardZone a = NEW CardZone().
        VAR CardZone b = NEW CardZone().
        VAR INTEGER i.
        DO i = 1 TO 10:
            a:AddCard(i MODULO 4).
            b:AddCard(i MODULO 4).
        END.
        a:ShuffleWith(NEW SeededRandom(7)).
        b:ShuffleWith(NEW SeededRandom(7)).
        Assert:Equals(10, a:Total).
        Assert:Equals(a:CountOf(1), 3).
        DO i = 1 TO 10:
            Assert:Equals(a:CardAt(i), b:CardAt(i)).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APositionThatIsNotThereThrows():
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            mZone:CardAt(4).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AZoneHoldsAtMostThreeHundredCards():
        VAR INTEGER i.
        VAR LOGICAL refused.
        mZone:RemoveAll().
        DO i = 1 TO 300:
            mZone:AddCard(0).
        END.
        DO ON ERROR UNDO, THROW:
            mZone:AddCard(0).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

END CLASS.
