/* Workshop and Remodel: gaining a card up to a cost, and Remodel's trash first. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.GainEffectTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(2).
    END METHOD.

    METHOD PRIVATE LOGICAL Refused(INPUT pcPicks AS CHARACTER):
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            Turn:Choose(mWorld, pcPicks).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        RETURN refused.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WorkshopAsksForAPileCostingUpToFour():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Workshop").
        Turn:PlayAction(mWorld, 1).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromSupply).
        Assert:Equals(4, mWorld:Pending:Allowance).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WorkshopGainsTheChosenCardToTheDiscardPile():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Workshop").
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Smithy))).
        Assert:Equals(INTEGER(CardKind:Smithy), mWorld:PlayerAt(1):Discard:CardAt(1)).
        Assert:Equals(9, mWorld:PileCount(INTEGER(CardKind:Smithy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WorkshopRefusesACardThatCostsMoreThanFour():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Workshop").
        Turn:PlayAction(mWorld, 1).
        Assert:IsTrue(Refused(STRING(INTEGER(CardKind:Market)))).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RemodelAsksWhichCardToTrashAndNothingIsAskedWithAnEmptyHand():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Remodel,Estate").
        Turn:PlayAction(mWorld, 1).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
        Assert:Equals(1, mWorld:Pending:MinPicks).
        mWorld:ClearAsk().
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Remodel").
        mWorld:Actions = 1.
        mWorld:Phase = TurnPhase:Acting.
        Turn:PlayAction(mWorld, 1).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RemodelTrashesTheCardThenAsksForACardCostingTwoMore():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Remodel,Estate").
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mWorld:TrashPile:Total).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromSupply).
        Assert:Equals(4, mWorld:Pending:Allowance).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RemodelGainsTheChosenCard():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Remodel,Gold").
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, "1").
        Assert:Equals(8, mWorld:Pending:Allowance).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Province))).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(INTEGER(CardKind:Province), mWorld:PlayerAt(1):Discard:CardAt(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RemodelSkipsTheGainWhenNoPileIsCheapEnough():
        VAR DominionWorld small = NEW DominionWorld(NEW ScriptedRandom("0")).
        small:AddPlayer("A").
        small:AddPlayer("B").
        small:AddPile(INTEGER(CardKind:Gold), 3).
        small:ActiveSeat = 1.
        small:Phase = TurnPhase:Acting.
        small:Actions = 1.
        DominionScene:Fill(small:PlayerAt(1):Hand, "Remodel,Copper").
        Turn:PlayAction(small, 1).
        Turn:Choose(small, "1").
        Assert:IsFalse(VALID-OBJECT(small:Pending)).
        Assert:Equals(1, small:TrashPile:Total).
    END METHOD.

END CLASS.
