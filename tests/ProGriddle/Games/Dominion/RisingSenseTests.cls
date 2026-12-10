/* The computer players in Rising Sun: when they buy an Event and what they give it, the Debt they refuse, and that their games come to an
   end. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingSenseTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mWho.
    VAR PRIVATE SkilledBrain mBrain.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(2).
        mWho = mWorld:PlayerAt(1).
        DominionScene:Fill(mWho:Deck, "Copper,Copper,Copper,Copper,Copper,Silver,Silver,Gold").
        mWorld:Phase = TurnPhase:Buying.
        mBrain = NEW SkilledBrain(100, NEW ScriptedRandom("0")).
    END METHOD.

    METHOD PRIVATE INTEGER Wants(INPUT poEvent AS EventKind, INPUT piCoins AS INTEGER):
        mWorld:AddEvent(poEvent).
        mWorld:Coins = piCoins.
        RETURN mBrain:ChooseEvent(mWorld).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GatherIsBoughtWithSeven():
        Assert:Equals(INTEGER(EventKind:Gather), Wants(EventKind:Gather, 7)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CreditIsBoughtEarlyForAFirstGoldButNotUnderPanic():
        mWho:Deck:RemoveAll().
        DominionScene:Fill(mWho:Deck, "Copper,Copper,Copper,Silver").
        Assert:Equals(INTEGER(EventKind:Credit), Wants(EventKind:Credit, 4)).
        mWorld:UseProphecy(ProphecyKind:Panic, 3).
        Assert:IsTrue(mBrain:ChooseEvent(mWorld) = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ForesightTakesCoinsThatBuyNothingElse():
        mWho:Discard:AddCard(DominionScene:Card("Smithy")).
        Assert:Equals(INTEGER(EventKind:Foresight), Wants(EventKind:Foresight, 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithNoEventsOrNoRisingSenseNothingIsBought():
        VAR BigMoneyBrain plain = NEW BigMoneyBrain("").
        mWorld:Coins = 7.
        Assert:IsTrue(mBrain:ChooseEvent(mWorld) = ?).
        Assert:IsTrue(mBrain:RisingWise).
        mBrain:RisingWise = FALSE.
        Assert:IsTrue(Wants(EventKind:Gather, 7) = ?).
        Assert:IsTrue(plain:ChooseEvent(mWorld) = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChooseEventLeavesAGoodBuyAlone():
        mWorld:AddEvent(EventKind:Asceticism).
        DominionScene:Fill(mWho:Hand, "Estate").
        mWorld:Coins = 6.
        Assert:IsTrue(RisingSense:ChooseEvent(mWorld, DominionScene:Card("Gold")) = ?).
        Assert:Equals(INTEGER(EventKind:Asceticism), RisingSense:ChooseEvent(mWorld, ?)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KintsugiGivesUpTheWorstCardAndKeepsAProvince():
        DominionScene:Fill(mWho:Hand, "Province,Copper,Estate").
        Assert:Equals("3", RisingSense:KintsugiPick(mWorld, 1)).
        mWho:Hand:RemoveAll().
        DominionScene:Fill(mWho:Hand, "Province,Gold,Silver").
        Assert:Equals("3", RisingSense:KintsugiPick(mWorld, 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PracticeDoublesTheLeftOverWitch():
        mWorld:AddPile(DominionScene:Card("Witch"), 10).
        DominionScene:Fill(mWho:Hand, "Estate,Witch").
        mWorld:AddEvent(EventKind:Practice).
        mWorld:Coins = 3.
        Turn:BuyEvent(mWorld, EventKind:Practice).
        Assert:Equals("2", mBrain:Answer(mWorld)).
    END METHOD.

    /* the cards of the Prophecies that were measured to be worth knowing */
    @Test.
    METHOD PUBLIC VOID FlourishingTradeMakesSevenCoinsBuyAProvince():
        mWorld:UseProphecy(ProphecyKind:FlourishingTrade, 0).
        mWho:Deck:AddCard(DominionScene:Card("Gold")).
        mWorld:Coins = 7.
        Assert:Equals(DominionScene:Card("Province"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DebtIsNotTakenWhenItCouldNotBePaid():
        VAR BigMoneyBrain plain = NEW BigMoneyBrain("").
        VAR INTEGER cellar = DominionScene:Card("RootCellar").
        Assert:Equals(8, plain:Treasures(mWorld, 1)).
        Assert:IsFalse(plain:NoDebtNow(mWorld, 1)).
        Assert:IsFalse(plain:WouldWaste(mWorld, cellar)).
        mWho:Debt = 2.
        Assert:IsTrue(plain:WouldWaste(mWorld, cellar)).
        mWho:Debt = 0.
        mWorld:UseProphecy(ProphecyKind:Panic, 3).
        Assert:IsTrue(plain:NoDebtNow(mWorld, 1)).
        Assert:IsTrue(plain:WouldWaste(mWorld, cellar)).
        Assert:IsTrue(plain:NoDebtNow(mWorld, 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID UnderPanicACopperIsTakenBackAndALongGameIsEnded():
        mWho:Deck:RemoveAll().
        mWorld:UseProphecy(ProphecyKind:Panic, 0).
        mWorld:Coins = 0.
        Assert:Equals(DominionScene:Card("Copper"), mBrain:ChooseBuy(mWorld)).
        mWho:Turns = 41.
        mWorld:Coins = 8.
        Assert:Equals(DominionScene:Card("Province"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    /* Sea Trade draws after it is bought, and a computer once tried for ever to play a Treasure it drew */
    @Test.
    METHOD PUBLIC VOID ATreasureDrawnAfterAnEventDoesNotStickTheTurn():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        VAR INTEGER seat.
        game:AddPlayer("Ann", NEW SkilledBrain(100, NEW ScriptedRandom("0"))).
        game:AddPlayer("Ben", NEW SkilledBrain(100, NEW ScriptedRandom("0"))).
        game:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
        game:World:EventBought = TRUE.
        game:World:Phase = TurnPhase:Buying.
        game:World:Buys = 0.
        game:World:PlayerAt(game:World:ActiveSeat):Hand:AddCard(DominionScene:Card("Copper")).
        seat = game:World:ActiveSeat.
        Assert:IsTrue(game:Step()).
        Assert:IsTrue(game:World:ActiveSeat <> seat).
        FINALLY:
            game:Dispose().
        END FINALLY.
    END METHOD.

    /* Panic once left two computer players with no money and no way to end the game */
    @Test.
    METHOD PUBLIC VOID ComputersFinishAPanicGameWithTheirEvents():
        VAR SeededRandom dice = NEW SeededRandom(38 * 7919).
        VAR DominionGame game = NEW DominionGame(dice).
        VAR INTEGER seed.
        game:AddPlayer("Ann", NEW SkilledBrain(100, dice)).
        game:AddPlayer("Ben", NEW SkilledBrain(100, dice)).
        game:WantedEvents = "Amass,ReceiveTribute".
        game:Begin("RootCellar,Craftsman,Riverboat,Change,Alley,RusticVillage,Litter,GoldMine,Ronin,Tanuki").
        game:World:UseProphecy(ProphecyKind:Panic, 0).
        game:StepUntilHuman(20000).
        Assert:IsTrue(game:World:GameOver).
        FINALLY:
            game:Dispose().
        END FINALLY.
    END METHOD.

END CLASS.
