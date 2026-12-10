/* The six Prophecies that change the rules of the game: Flourishing Trade, Panic, Growth, Harsh Winter, Enlightenment and Divine Wind,
   and the Money to Burn kingdom that Panic made possible. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingLateProphecyTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mWho.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(2).
        mWho = mWorld:PlayerAt(1).
        DominionScene:Fill(mWho:Deck, "Estate,Estate,Estate,Estate,Estate,Estate,Estate,Estate").
    END METHOD.

    METHOD PRIVATE INTEGER Card(INPUT pcName AS CHARACTER):
        RETURN DominionScene:Card(pcName).
    END METHOD.

    METHOD PRIVATE VOID Buying(INPUT piCoins AS INTEGER):
        mWorld:Phase = TurnPhase:Buying.
        mWorld:Coins = piCoins.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FlourishingTradeMakesCardsOneCheaperButNeverBelowNothing():
        mWorld:UseProphecy(ProphecyKind:FlourishingTrade, 1).
        Assert:Equals(4, mWorld:CostOf(Card("Smithy"))).
        mWorld:UseProphecy(ProphecyKind:FlourishingTrade, 0).
        Assert:Equals(3, mWorld:CostOf(Card("Smithy"))).
        Assert:Equals(0, mWorld:CostOf(Card("Copper"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID UnderFlourishingTradeAnActionPlayNotUsedIsAnotherBuy():
        mWorld:UseProphecy(ProphecyKind:FlourishingTrade, 0).
        Buying(10).
        Assert:Equals(2, mWorld:BuysLeft()).
        Turn:Buy(mWorld, Card("Silver")).
        Assert:Equals(0, mWorld:Buys).
        Assert:Equals(1, mWorld:Actions).
        Turn:Buy(mWorld, Card("Silver")).
        Assert:Equals(0, mWorld:Actions).
        Assert:Equals(0, mWorld:BuysLeft()).
        Assert:IsFalse(Turn:CanBuy(mWorld, Card("Silver"))).
        Assert:Equals(6, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithoutFlourishingTradeAnActionIsNotABuy():
        Buying(10).
        Assert:Equals(1, mWorld:BuysLeft()).
        mWorld:SpendBuy().
        Assert:Equals(0, mWorld:BuysLeft()).
        Assert:Equals(1, mWorld:Actions).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PanicGivesTwoBuysForATreasureAndSendsItBackToItsPile():
        VAR INTEGER held.
        mWorld:UseProphecy(ProphecyKind:Panic, 0).
        DominionScene:Fill(mWho:Hand, "Copper,Silver").
        held = mWorld:PileCount(Card("Silver")).
        Buying(0).
        Turn:PlayTreasure(mWorld, 2).
        Assert:Equals(3, mWorld:Buys).
        Assert:Equals(2, mWorld:Coins).
        Turn:EndTurn(mWorld).
        Assert:Equals(held + 1, mWorld:PileCount(Card("Silver"))).
        Assert:Equals(0, mWho:OwnedCount(Card("Silver"))).
        Assert:Equals(1, mWho:OwnedCount(Card("Copper"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GrowthAsksForACheaperCardAndItChains():
        mWorld:UseProphecy(ProphecyKind:Growth, 0).
        Buying(6).
        Turn:Buy(mWorld, Card("Gold")).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(5, mWorld:Pending:Allowance).
        Turn:Choose(mWorld, STRING(Card("Silver"))).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(2, mWorld:Pending:Allowance).
        Turn:Choose(mWorld, STRING(Card("Estate"))).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(1, mWho:Discard:CountOf(Card("Silver"))).
        Assert:Equals(1, mWho:Discard:CountOf(Card("Estate"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GrowthAsksNothingForAVictoryCardOrWhenNothingIsCheaper():
        mWorld:UseProphecy(ProphecyKind:Growth, 0).
        Buying(2).
        Turn:Buy(mWorld, Card("Estate")).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        mWorld:Buys = 1.
        Turn:Buy(mWorld, Card("Copper")).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HarshWinterPutsDebtOnAPileAndTheNextGainTakesIt():
        mWorld:UseProphecy(ProphecyKind:HarshWinter, 0).
        Buying(10).
        mWorld:Buys = 3.
        Turn:Buy(mWorld, Card("Silver")).
        Assert:Equals(2, mWorld:PileDebt(Card("Silver"))).
        Assert:Equals(0, mWho:Debt).
        Turn:Buy(mWorld, Card("Silver")).
        Assert:Equals(0, mWorld:PileDebt(Card("Silver"))).
        Assert:Equals(2, mWho:Debt).
        Assert:IsFalse(Turn:CanBuy(mWorld, Card("Copper"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HarshWinterLeavesAGainOutOfTurnAlone():
        mWorld:UseProphecy(ProphecyKind:HarshWinter, 0).
        mWorld:GainCard(2, Card("Curse")).
        Assert:Equals(0, mWorld:PileDebt(Card("Curse"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EnlightenmentPlaysATreasureAsAnActionForACardAndAnAction():
        mWorld:UseProphecy(ProphecyKind:Enlightenment, 0).
        DominionScene:Fill(mWho:Hand, "Gold,Estate").
        Turn:PlayAction(mWorld, 1).
        Assert:Equals(0, mWorld:Coins).
        Assert:Equals(1, mWorld:Actions).
        Assert:Equals(2, mWho:Hand:Total).
        Assert:Equals(1, mWho:Played:CountOf(Card("Gold"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EnlightenmentLeavesATreasureInTheBuyPhaseAsItIs():
        mWorld:UseProphecy(ProphecyKind:Enlightenment, 0).
        DominionScene:Fill(mWho:Hand, "Gold").
        Buying(0).
        Turn:PlayTreasure(mWorld, 1).
        Assert:Equals(3, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID UnderEnlightenmentATreasureCountsAsAnActionEverywhere():
        Assert:IsFalse(mWorld:IsAction(Card("Copper"))).
        Assert:IsFalse(mWorld:Fits(Card("Copper"), CardFilter:ActionCards)).
        mWorld:UseProphecy(ProphecyKind:Enlightenment, 0).
        Assert:IsTrue(mWorld:IsAction(Card("Copper"))).
        Assert:IsTrue(mWorld:Fits(Card("Copper"), CardFilter:ActionCards)).
        Assert:IsFalse(mWorld:IsAction(Card("Estate"))).
        mWorld:Ask(ChoiceKind:PickFromHand, 1, Card("ThroneRoom"), 1, 0, 1, 0, "x").
        mWorld:Pending:Filter = CardFilter:ActionCards.
        Assert:IsTrue(mWorld:Pending:Allows(Card("Copper"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheLastSunOfDivineWindDealsTenNewKingdomPiles():
        VAR INTEGER i.
        VAR CHARACTER dealtBefore = "".
        VAR INTEGER fixedBefore.
        VAR INTEGER seen.
        DO i = 1 TO mWorld:KingdomTotal():
            dealtBefore = dealtBefore + (IF i = 1 THEN "" ELSE ",") + STRING(mWorld:KingdomCardAt(i)).
        END.
        fixedBefore = mWorld:SupplyTotal - mWorld:KingdomTotal().
        mWorld:UseProphecy(ProphecyKind:DivineWind, 1).
        Prophecies:TakeSun(mWorld).
        Assert:Equals(10, mWorld:KingdomTotal()).
        Assert:Equals(fixedBefore + 10, mWorld:SupplyTotal).
        DO i = 1 TO mWorld:KingdomTotal():
            IF LOOKUP(STRING(mWorld:KingdomCardAt(i)), dealtBefore) > 0 THEN seen = seen + 1.
        END.
        Assert:Equals(0, seen).
        Assert:Equals(0, mWorld:PileCount(Card("Smithy"))).
        Assert:IsFalse(mWorld:InSupply(Card("Smithy"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANewKingdomChangesWhatTheScreenWatches():
        VAR INTEGER seenBefore = mWorld:SupplyVersion.
        DominionSetup:NewKingdom(mWorld).
        Assert:IsTrue(mWorld:SupplyVersion > seenBefore).
        Assert:Equals(10, mWorld:KingdomTotal()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GrowthRemembersWhoGainedAndAQuestionRemembersThatTreasuresAreActions():
        mWorld:UseProphecy(ProphecyKind:Growth, 0).
        mWorld:GainCard(2, Card("Silver")).
        Assert:Equals(1, mWorld:Growing:Total).
        Assert:Equals(2, mWorld:GrowingSeats:CardAt(1)).
        mWorld:UseProphecy(ProphecyKind:Enlightenment, 0).
        mWorld:Ask(ChoiceKind:PickFromHand, 1, Card("ThroneRoom"), 1, 0, 1, 0, "x").
        Assert:IsTrue(mWorld:Pending:TreasuresAreActions).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACardWhosePileHasGoneIsNotReturnedToIt():
        mWorld:RemoveKingdom().
        mWorld:ReturnToPile(Card("Smithy")).
        Assert:IsFalse(mWorld:InSupply(Card("Smithy"))).
        Assert:Equals(0, mWorld:EmptyPiles()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryProphecyIsBuiltAndSaysWhatItDoes():
        VAR INTEGER i.
        Assert:Equals(15, NUM-ENTRIES(ProphecyInfo:Built())).
        DO i = 1 TO 15:
            Assert:IsTrue(LENGTH(ProphecyInfo:RulesText(ProphecyKind:GetEnum(ENTRY(i, ProphecyInfo:Built())))) > 0).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MoneyToBurnComesWithPanicAndGather():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(7)).
        VAR DominionUi ui = NEW DominionUi().
        ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(2)).
        ui:Choices:ChooseKingdom(ui:Choices:KingdomOfChip(4), NEW SeededRandom(2)).
        Assert:IsTrue(ui:Choices:Kingdom = DominionKingdom:MoneyToBurn).
        ui:Choices:Apply(game, ui, "").
        Assert:Equals(INTEGER(ProphecyKind:Panic), game:World:Prophecy).
        Assert:IsTrue(game:World:HasEvent(EventKind:Gather)).
        Assert:IsTrue(game:World:InSupply(Card("Poacher"))).
        Assert:IsTrue(game:World:InSupply(Card("SnakeWitch"))).
        Assert:Equals(10, game:World:KingdomTotal()).
        game:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AComputerDoesNotEatTheLastOfItsDeckWithARiceBroker():
        VAR BigMoneyBrain brain = NEW BigMoneyBrain("").
        DominionScene:Fill(mWho:Deck, "").
        DominionScene:Fill(mWho:Hand, "RiceBroker,Copper").
        Assert:IsTrue(brain:WouldWaste(mWorld, Card("RiceBroker"))).
        Assert:Equals(0, brain:ChooseAction(mWorld)).
        DominionScene:Fill(mWho:Deck, "Estate,Estate,Estate,Copper,Copper,Copper").
        Assert:Equals(1, brain:ChooseAction(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheComputersFinishGamesWithEveryProphecyAlreadyAwake():
        VAR INTEGER which.
        VAR INTEGER moves.
        VAR INTEGER seed.
        VAR DominionGame game.
        DO which = 1 TO NUM-ENTRIES(ProphecyInfo:Built()):
            DO seed = 1 TO 3:
                game = NEW DominionGame(NEW SeededRandom(100 * seed + which)).
                game:AddPlayer("P1", NEW SkilledBrain(90, game:World:Dice)).
                game:AddPlayer("P2", NEW SkilledBrain(30, game:World:Dice)).
                game:Begin("RiceBroker,Daimyo,Rice,Kitsune,SnakeWitch,MountainShrine,Litter,ThroneRoom,Ronin,Change").
                game:World:UseProphecy(ProphecyKind:GetEnum(ENTRY(which, ProphecyInfo:Built())), 0).
                moves = 0.
                DO WHILE moves < 9000 AND game:Step():
                    moves = moves + 1.
                END.
                Assert:IsTrue(game:IsOver, ENTRY(which, ProphecyInfo:Built())).
                game:Dispose().
            END.
        END.
    END METHOD.

END CLASS.
