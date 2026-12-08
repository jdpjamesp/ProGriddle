/* The world: seats, the supply piles and what their cards cost, gaining and drawing and trashing, the question slot and the log. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionWorldTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(2).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayersAreAddedInSeatsAndFoundBySeat():
        Assert:Equals(2, mWorld:PlayerCount).
        Assert:Equals("P1", mWorld:PlayerAt(1):PlayerName).
        Assert:Equals("P2", mWorld:PlayerAt(2):PlayerName).
        Assert:IsTrue(VALID-OBJECT(mWorld:Dice)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AddPlayerReturnsTheSeatAndAllowsAtMostFour():
        VAR LOGICAL refused.
        Assert:Equals(3, mWorld:AddPlayer("P3")).
        Assert:Equals(4, mWorld:AddPlayer("P4")).
        DO ON ERROR UNDO, THROW:
            mWorld:AddPlayer("P5").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASeatThatIsNotThereThrows():
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            mWorld:PlayerAt(3).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ActorSeatIsTheActivePlayerUnlessAQuestionIsWaiting():
        Assert:Equals(1, mWorld:ActorSeat()).
        mWorld:Ask(ChoiceKind:PickOption, 2, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:Equals(2, mWorld:ActorSeat()).
        mWorld:ClearAsk().
        Assert:Equals(1, mWorld:ActorSeat()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PilesKeepTheOrderTheyWereAddedIn():
        Assert:Equals(17, mWorld:SupplyTotal).
        Assert:Equals(INTEGER(CardKind:Copper), mWorld:SupplyCardAt(1)).
        Assert:Equals(INTEGER(CardKind:CouncilRoom), mWorld:SupplyCardAt(17)).
        Assert:Equals(46, mWorld:PileCount(INTEGER(CardKind:Copper))).
        Assert:IsTrue(mWorld:InSupply(INTEGER(CardKind:Smithy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APileAddedTwiceOrOutOfRangeIsRefused():
        VAR LOGICAL twice.
        VAR LOGICAL range.
        DO ON ERROR UNDO, THROW:
            mWorld:AddPile(INTEGER(CardKind:Copper), 5).
            CATCH e AS GridException:
                twice = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mWorld:SupplyCardAt(18).
            CATCH e AS GridException:
                range = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(twice).
        Assert:IsTrue(range).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACardThatIsNotInTheGameHasNoPile():
        VAR DominionWorld small = NEW DominionWorld(NEW ScriptedRandom("0")).
        small:AddPlayer("A").
        small:AddPile(INTEGER(CardKind:Copper), 3).
        Assert:IsFalse(small:InSupply(INTEGER(CardKind:Gold))).
        Assert:Equals(0, small:PileCount(INTEGER(CardKind:Gold))).
        Assert:Equals(3, small:PileCount(INTEGER(CardKind:Copper))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EmptyPilesCountsThePilesWithNoCardsLeft():
        VAR INTEGER i.
        Assert:Equals(0, mWorld:EmptyPiles()).
        DO i = 1 TO 8:
            mWorld:GainCard(1, INTEGER(CardKind:Estate)).
        END.
        Assert:Equals(1, mWorld:EmptyPiles()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnyGainableLooksForAPileCheapEnough():
        VAR DominionWorld small = NEW DominionWorld(NEW ScriptedRandom("0")).
        Assert:IsTrue(mWorld:AnyGainable(0)).
        small:AddPlayer("A").
        small:AddPile(INTEGER(CardKind:Gold), 3).
        Assert:IsFalse(small:AnyGainable(5)).
        Assert:IsTrue(small:AnyGainable(6)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HasInHandLooksOnlyAtTheHand():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Moat").
        DominionScene:Fill(mWorld:PlayerAt(2):Discard, "Moat").
        Assert:IsTrue(mWorld:HasInHand(1, INTEGER(CardKind:Moat))).
        Assert:IsFalse(mWorld:HasInHand(2, INTEGER(CardKind:Moat))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GainCardMovesACardFromThePileToTheDiscardPile():
        Assert:IsTrue(mWorld:GainCard(2, INTEGER(CardKind:Smithy))).
        Assert:Equals(9, mWorld:PileCount(INTEGER(CardKind:Smithy))).
        Assert:Equals(1, mWorld:PlayerAt(2):Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GainCardFromAnEmptyPileChangesNothingAndSaysFalse():
        VAR INTEGER i.
        DO i = 1 TO 8:
            mWorld:GainCard(1, INTEGER(CardKind:Province)).
        END.
        Assert:IsFalse(mWorld:GainCard(1, INTEGER(CardKind:Province))).
        Assert:Equals(8, mWorld:PlayerAt(1):Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GainToHandPutsTheCardInTheHand():
        Assert:IsTrue(mWorld:GainToHand(1, INTEGER(CardKind:Gold))).
        Assert:Equals(1, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(29, mWorld:PileCount(INTEGER(CardKind:Gold))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawCardsTakesFromTheTopOfTheDeck():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Copper,Silver,Gold").
        Assert:Equals(2, mWorld:DrawCards(1, 2)).
        Assert:Equals(INTEGER(CardKind:Gold), mWorld:PlayerAt(1):Hand:CardAt(1)).
        Assert:Equals(INTEGER(CardKind:Silver), mWorld:PlayerAt(1):Hand:CardAt(2)).
        Assert:Equals(1, mWorld:PlayerAt(1):Deck:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawCardsShufflesTheDiscardPileIntoANewDeckWhenTheDeckRunsOut():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold").
        DominionScene:Fill(mWorld:PlayerAt(1):Discard, "Copper,Copper,Silver").
        Assert:Equals(3, mWorld:DrawCards(1, 3)).
        Assert:Equals(3, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(1, mWorld:PlayerAt(1):Deck:Total).
        Assert:Equals(0, mWorld:PlayerAt(1):Discard:Total).
        Assert:Equals(INTEGER(CardKind:Gold), mWorld:PlayerAt(1):Hand:CardAt(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawCardsStopsWhenThereAreNoCardsAtAll():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold").
        Assert:Equals(1, mWorld:DrawCards(1, 5)).
        Assert:Equals(1, mWorld:PlayerAt(1):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DiscardFromHandMovesTheCardToTheDiscardPile():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Estate").
        Assert:Equals(INTEGER(CardKind:Estate), mWorld:DiscardFromHand(1, 2)).
        Assert:Equals(1, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(INTEGER(CardKind:Estate), mWorld:PlayerAt(1):Discard:CardAt(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TrashFromHandMovesTheCardToTheTrash():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Estate").
        Assert:Equals(INTEGER(CardKind:Copper), mWorld:TrashFromHand(1, 1)).
        Assert:Equals(1, mWorld:TrashPile:Total).
        Assert:Equals(1, mWorld:PlayerAt(1):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SayAddsALineToTheLog():
        mWorld:Say("hello").
        Assert:Equals("hello", mWorld:GameLog:LineAt(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OnlyOneQuestionCanWaitAtATime():
        VAR LOGICAL refused.
        mWorld:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        DO ON ERROR UNDO, THROW:
            mWorld:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "y").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        mWorld:ClearAsk().
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTurnStateIsPlainProperties():
        mWorld:Actions = 3.
        mWorld:Buys = 2.
        mWorld:Coins = 7.
        mWorld:GameOver = TRUE.
        mWorld:AttackCard = INTEGER(CardKind:Militia).
        mWorld:AttackCursor = 1.
        Assert:Equals(3, mWorld:Actions).
        Assert:Equals(2, mWorld:Buys).
        Assert:Equals(7, mWorld:Coins).
        Assert:IsTrue(mWorld:GameOver).
        Assert:Equals(INTEGER(CardKind:Militia), mWorld:AttackCard).
        Assert:Equals(1, mWorld:AttackCursor).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Acting).
        Assert:Equals(1, mWorld:ActiveSeat).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CostOfIsThePrintedCostAndNoCardSoFarCostsDebt():
        Assert:Equals(6, mWorld:CostOf(INTEGER(CardKind:Gold))).
        Assert:Equals(0, mWorld:DebtOf(INTEGER(CardKind:Gold))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CostsUpToAllowsACardAtOrUnderTheCoins():
        Assert:IsTrue(mWorld:CostsUpTo(INTEGER(CardKind:Smithy), 4)).
        Assert:IsTrue(mWorld:CostsUpTo(INTEGER(CardKind:Smithy), 5)).
        Assert:IsFalse(mWorld:CostsUpTo(INTEGER(CardKind:Smithy), 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThereIsRoomForCardNumbersUpToNinetyNine():
        mWorld:AddPile(99, 10).
        Assert:Equals(10, mWorld:PileCount(99)).
        Assert:IsTrue(mWorld:InSupply(99)).
        Assert:IsFalse(mWorld:InSupply(100)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KingdomPlacesCountOnlyTheKingdomPiles():
        Assert:Equals(10, mWorld:KingdomTotal()).
        Assert:Equals(INTEGER(CardKind:CouncilRoom), mWorld:KingdomCardAt(10)).
        Assert:Equals(10, mWorld:KingdomPlaceOf(INTEGER(CardKind:CouncilRoom))).
        Assert:Equals(0, mWorld:KingdomPlaceOf(INTEGER(CardKind:Copper))).
        Assert:Equals(0, mWorld:KingdomPlaceOf(INTEGER(CardKind:Witch))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEleventhKingdomPileTakesTheEleventhPlace():
        mWorld:AddPile(INTEGER(CardKind:Witch), 10).
        Assert:Equals(11, mWorld:KingdomTotal()).
        Assert:Equals(11, mWorld:KingdomPlaceOf(INTEGER(CardKind:Witch))).
        Assert:Equals(INTEGER(CardKind:Witch), mWorld:KingdomCardAt(11)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AKingdomPlaceWithNoPileThrows():
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            mWorld:KingdomCardAt(11).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TakeDebtAddsToWhatThePlayerOwesAndNothingForNothing():
        mWorld:TakeDebt(2, 3).
        mWorld:TakeDebt(2, 0).
        mWorld:TakeDebt(2, 1).
        Assert:Equals(4, mWorld:PlayerAt(2):Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnyBetweenLooksForAPileInThePriceRange():
        Assert:IsTrue(mWorld:AnyBetween(7, 99)).
        Assert:IsFalse(mWorld:AnyBetween(9, 99)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChoosableHoldsACardToTheQuestionsPriceRange():
        mWorld:Ask(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:Remodel), 1, 1, 1, 5, "x").
        mWorld:Pending:MinCost = 4.
        Assert:IsTrue(mWorld:Choosable(mWorld:Pending, INTEGER(CardKind:Smithy))).
        Assert:IsFalse(mWorld:Choosable(mWorld:Pending, INTEGER(CardKind:Village))).
        Assert:IsFalse(mWorld:Choosable(mWorld:Pending, INTEGER(CardKind:Gold))).
    END METHOD.

END CLASS.
