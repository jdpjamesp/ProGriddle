/* The Events of Rising Sun: buying one (coins, a buy, Debt, no Treasures afterwards) and what each of the ten does. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.EventTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mWho.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(2).
        mWho = mWorld:PlayerAt(1).
        DominionScene:Fill(mWho:Deck, "Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper").
        DominionScene:Fill(mWho:Hand, "Copper,Copper,Estate,Estate,Silver").
        mWorld:Phase = TurnPhase:Buying.
        mWorld:Buys = 1.
    END METHOD.

    METHOD PRIVATE VOID Buy(INPUT poEvent AS EventKind, INPUT piCoins AS INTEGER):
        mWorld:AddEvent(poEvent).
        mWorld:Coins = piCoins.
        Turn:BuyEvent(mWorld, poEvent).
    END METHOD.

    METHOD PRIVATE LOGICAL Refuses(INPUT pcPicks AS CHARACTER):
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
    METHOD PUBLIC VOID TheTenEventsHaveCostsAndText():
        VAR INTEGER i.
        DO i = 1 TO 10:
            Assert:IsTrue(LENGTH(EventInfo:RulesText(EventKind:GetEnum(i))) > 0).
            Assert:IsTrue(LENGTH(EventInfo:Title(EventKind:GetEnum(i))) > 0).
        END.
        Assert:Equals(2, EventInfo:Cost(EventKind:Amass)).
        Assert:Equals(7, EventInfo:Cost(EventKind:Gather)).
        Assert:Equals(5, EventInfo:Cost(EventKind:ReceiveTribute)).
        Assert:Equals(0, EventInfo:Cost(EventKind:Continue)).
        Assert:Equals(8, EventInfo:Debt(EventKind:Continue)).
        Assert:Equals(0, EventInfo:Debt(EventKind:Credit)).
        Assert:Equals("Sea Trade", EventInfo:Title(EventKind:SeaTrade)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AGameHoldsTwoEventsNoMore():
        VAR LOGICAL refused.
        mWorld:AddEvent(EventKind:Amass).
        mWorld:AddEvent(EventKind:Practice).
        Assert:Equals(2, mWorld:EventTotal).
        Assert:IsTrue(mWorld:EventAt(2) = EventKind:Practice).
        Assert:IsTrue(mWorld:HasEvent(EventKind:Amass)).
        Assert:IsFalse(mWorld:HasEvent(EventKind:Credit)).
        DO ON ERROR UNDO, THROW:
            mWorld:AddEvent(EventKind:Credit).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        Assert:IsFalse(mWorld:HasEvent(EventKind:Credit)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BuyingAnEventSpendsCoinsAndABuyAndStopsTreasures():
        VAR LOGICAL refused.
        Buy(EventKind:Foresight, 3).
        Assert:Equals(1, mWorld:Coins).
        Assert:Equals(0, mWorld:Buys).
        Assert:IsTrue(mWorld:EventBought).
        DO ON ERROR UNDO, THROW:
            Turn:PlayTreasure(mWorld, 1).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        Assert:Equals(0, Turn:PlayAllTreasures(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEventNeedsTheCoinsABuyAndNoDebt():
        VAR LOGICAL refused.
        mWorld:AddEvent(EventKind:Gather).
        mWorld:Coins = 6.
        Assert:IsFalse(EventEffect:CanBuy(mWorld, EventKind:Gather)).
        DO ON ERROR UNDO, THROW:
            Turn:BuyEvent(mWorld, EventKind:Gather).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        mWorld:Coins = 7.
        Assert:IsTrue(EventEffect:CanBuy(mWorld, EventKind:Gather)).
        mWho:Debt = 1.
        Assert:IsFalse(EventEffect:CanBuy(mWorld, EventKind:Gather)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEventNotInTheGameCannotBeBought():
        VAR LOGICAL refused.
        mWorld:Coins = 9.
        DO ON ERROR UNDO, THROW:
            Turn:BuyEvent(mWorld, EventKind:Amass).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AmassGainsAnActionWhenNoneIsInPlay():
        Buy(EventKind:Amass, 2).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Gold)))).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Estate)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Market))).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Market))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AmassDoesNothingWithAnActionInPlay():
        mWho:Played:AddCard(INTEGER(CardKind:Village)).
        Buy(EventKind:Amass, 2).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AsceticismTrashesAsManyCardsAsCoinsPaid():
        Buy(EventKind:Asceticism, 4).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Assert:IsTrue(Refuses("1,2,3,4")).
        Turn:Choose(mWorld, "3,4").
        Assert:Equals(3, mWho:Hand:Total).
        Assert:Equals(0, mWorld:Coins).
        Assert:Equals(2, mWorld:TrashPile:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AsceticismMayPayNothing():
        Buy(EventKind:Asceticism, 4).
        Turn:Choose(mWorld, "").
        Assert:Equals(5, mWho:Hand:Total).
        Assert:Equals(2, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ContinueGainsAPeacefulActionAndPlaysItWithAnActionAndABuy():
        mWorld:AddEvent(EventKind:Continue).
        mWorld:Coins = 3.
        Turn:BuyEvent(mWorld, EventKind:Continue).
        Assert:Equals(8, mWho:Debt).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Acting).
        Assert:Equals(1, mWorld:Buys).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Militia)))).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Gold)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Village))).
        Assert:Equals(1, mWho:Played:CountOf(INTEGER(CardKind:Village))).
        Assert:Equals(0, mWho:Discard:CountOf(INTEGER(CardKind:Village))).
        Assert:IsTrue(mWorld:ContinueUsed).
        Assert:IsFalse(EventEffect:CanBuy(mWorld, EventKind:Continue)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CreditGainsAnActionOrTreasureAndTakesItsCostAsDebt():
        Buy(EventKind:Credit, 2).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Estate)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Gold))).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Gold))).
        Assert:Equals(6, mWho:Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ForesightSetsAsideTheFirstActionAndItComesToHandAtTheEnd():
        DominionScene:Fill(mWho:Deck, "Copper,Estate,Village,Copper,Copper,Copper,Copper,Copper,Copper,Copper").
        Buy(EventKind:Foresight, 2).
        Assert:Equals(1, mWho:Foreseen:Total).
        Assert:Equals(1, mWho:Foreseen:CountOf(INTEGER(CardKind:Village))).
        Assert:Equals(9, mWho:Discard:Total + mWho:Deck:Total).
        Turn:EndTurn(mWorld).
        Assert:Equals(6, mWho:Hand:Total).
        Assert:Equals(1, mWho:Hand:CountOf(INTEGER(CardKind:Village))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GatherGainsACardOfEachCostThreeFourAndFive():
        Buy(EventKind:Gather, 7).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Gold)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Village))).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Village)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Smithy))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Market))).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(3, mWho:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KintsugiTrashesACardAndGainsOneDearerOnlyAfterGold():
        Buy(EventKind:Kintsugi, 3).
        Turn:Choose(mWorld, "5").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(4, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KintsugiAfterAGoldGainsACardCostingTwoMore():
        mWorld:GainCard(1, INTEGER(CardKind:Gold)).
        Buy(EventKind:Kintsugi, 3).
        Turn:Choose(mWorld, "5").
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Gold)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Smithy))).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Smithy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PracticePlaysAnActionFromHandTwice():
        DominionScene:Fill(mWho:Hand, "Village,Copper,Copper,Estate,Estate").
        mWorld:Phase = TurnPhase:Acting.
        Buy(EventKind:Practice, 3).
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mWho:Played:CountOf(INTEGER(CardKind:Village))).
        Assert:Equals(0, mWorld:Replays:Total).
        Assert:Equals(1, mWho:Played:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ReceiveTributeNeedsThreeGainsThisTurn():
        Buy(EventKind:ReceiveTribute, 5).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ReceiveTributeGainsThreeDifferentActionsNotInPlay():
        mWorld:GainsThisTurn = 3.
        mWho:Played:AddCard(INTEGER(CardKind:Village)).
        Buy(EventKind:ReceiveTribute, 5).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Village)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Smithy))).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Smithy)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Market))).
        Turn:Choose(mWorld, "").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Smithy))).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Market))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SeaTradeDrawsAndTrashesPerActionInPlay():
        mWho:Played:AddCard(INTEGER(CardKind:Village)).
        mWho:Played:AddCard(INTEGER(CardKind:Smithy)).
        Buy(EventKind:SeaTrade, 4).
        Assert:Equals(7, mWho:Hand:Total).
        Assert:IsTrue(Refuses("1,2,3")).
        Turn:Choose(mWorld, "3,4").
        Assert:Equals(5, mWho:Hand:Total).
        Assert:Equals(2, mWorld:TrashPile:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SeaTradeWithNoActionsInPlayDoesNothing():
        Buy(EventKind:SeaTrade, 4).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(5, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GainingAGoldIsRememberedForKintsugi():
        Assert:IsFalse(mWho:GainedGold).
        mWorld:GainCard(1, INTEGER(CardKind:Gold)).
        Assert:IsTrue(mWho:GainedGold).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AQuestionCanExcludeCards():
        VAR PendingChoice asked = NEW PendingChoice(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:EventAsk), 1, 1, 1, 9, "x").
        asked:Excluded = STRING(INTEGER(CardKind:Village)) + "," + STRING(INTEGER(CardKind:Smithy)).
        Assert:IsFalse(asked:Allows(INTEGER(CardKind:Smithy))).
        Assert:IsTrue(asked:Allows(INTEGER(CardKind:Market))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANewTurnResetsContinueAndTheTreasureLock():
        mWorld:ContinueUsed = TRUE.
        mWorld:EventBought = TRUE.
        mWorld:GainsThisTurn = 4.
        Turn:Begin(mWorld).
        Assert:IsFalse(mWorld:ContinueUsed).
        Assert:IsFalse(mWorld:EventBought).
        Assert:Equals(0, mWorld:GainsThisTurn).
    END METHOD.

END CLASS.
