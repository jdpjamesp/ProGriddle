/* The Omen cards, the Sun tokens they take off the Prophecy, and what each Prophecy does once the last Sun has gone. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingOmenTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mWho.
    VAR PRIVATE DominionPlayer mOther.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        VAR INTEGER card.
        mWorld = DominionScene:Table(2).
        DO card = INTEGER(CardKind:TeaHouse) TO INTEGER(CardKind:Kitsune):
            mWorld:AddPile(card, 10).
        END.
        mWho = mWorld:PlayerAt(1).
        mOther = mWorld:PlayerAt(2).
        DominionScene:Fill(mWho:Deck, "Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper").
    END METHOD.

    METHOD PRIVATE VOID PlayFirst(INPUT pcHand AS CHARACTER):
        DominionScene:Fill(mWho:Hand, pcHand).
        Turn:PlayAction(mWorld, 1).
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
    METHOD PUBLIC VOID TheSunTokensGoByTheNumberOfPlayers():
        Assert:Equals(5, DominionRules:SunsFor(2)).
        Assert:Equals(8, DominionRules:SunsFor(3)).
        Assert:Equals(10, DominionRules:SunsFor(4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTurnTheLastSunWasTakenIsKept():
        mWorld:UseProphecy(ProphecyKind:GreatLeader, 2).
        mWho:Turns = 7.
        Assert:IsTrue(mWorld:SunRoseOn = ?).
        mWorld:RemoveSun().
        Assert:IsTrue(mWorld:SunRoseOn = ?).
        mWorld:RemoveSun().
        Assert:Equals(7, mWorld:SunRoseOn).
        mWho:Turns = 9.
        mWorld:RemoveSun().
        Assert:Equals(7, mWorld:SunRoseOn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnOmenTakesASunAndTheLastOneWakesTheProphecy():
        mWorld:UseProphecy(ProphecyKind:GreatLeader, 2).
        Assert:IsFalse(mWorld:ProphecyActive(ProphecyKind:GreatLeader)).
        PlayFirst("TeaHouse").
        Assert:Equals(1, mWorld:Suns).
        Assert:Equals(1, mWorld:Actions).
        Assert:Equals(2, mWorld:Coins).
        Assert:Equals(1, mWho:Hand:Total).
        mWorld:Actions = 1.
        mWorld:Phase = TurnPhase:Acting.
        PlayFirst("TeaHouse").
        Assert:Equals(0, mWorld:Suns).
        Assert:IsTrue(mWorld:ProphecyActive(ProphecyKind:GreatLeader)).
        Assert:IsFalse(mWorld:ProphecyActive(ProphecyKind:Progress)).
        Assert:Equals(2, mWorld:Actions).
        mWorld:RemoveSun().
        Assert:Equals(0, mWorld:Suns).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AGameWithoutAProphecyIgnoresTheSun():
        PlayFirst("TeaHouse").
        Assert:IsTrue(mWorld:Prophecy = ?).
        Assert:Equals(1, mWorld:Actions).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RusticVillageMayDiscardTwoCardsForOneButNeverJustOne():
        PlayFirst("RusticVillage,Estate,Estate").
        Assert:Equals(2, mWorld:Actions).
        Assert:IsTrue(mWorld:Pending:AllOrNone).
        Assert:IsTrue(Refuses("1")).
        Turn:Choose(mWorld, "1,2").
        Assert:Equals(2, mWho:Hand:Total).
        Assert:Equals(2, mWho:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PoetTakesACheapTopCardIntoTheHand():
        DominionScene:Fill(mWho:Deck, "Silver,Copper").
        PlayFirst("Poet").
        Assert:Equals(2, mWho:Hand:Total).
        Assert:Equals(0, mWho:Deck:Total).
        mWorld:Actions = 1.
        mWorld:Phase = TurnPhase:Acting.
        DominionScene:Fill(mWho:Deck, "Gold,Copper").
        PlayFirst("Poet").
        Assert:Equals(1, mWho:Hand:Total).
        Assert:Equals(1, mWho:Deck:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RiverShrineTrashesAndThenGainsAtCleanUpWhenNothingWasBought():
        PlayFirst("RiverShrine,Estate,Copper").
        Turn:Choose(mWorld, "1,2").
        Assert:Equals(2, mWorld:TrashPile:Total).
        Turn:EndTurn(mWorld).
        Assert:Equals(INTEGER(CardKind:RiverShrine), mWorld:Pending:Source).
        Assert:Equals(1, mWorld:ActiveSeat).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Silver))).
        Assert:Equals(2, mWorld:ActiveSeat).
        Assert:Equals(1, mWho:OwnedCount(INTEGER(CardKind:Silver))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RiverShrineGainsNothingAfterABuy():
        PlayFirst("RiverShrine").
        mWorld:Coins = 3.
        Turn:Buy(mWorld, INTEGER(CardKind:Silver)).
        Turn:EndTurn(mWorld).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(2, mWorld:ActiveSeat).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MountainShrineDrawsWhenAnActionIsInTheTrash():
        PlayFirst("MountainShrine,Village,Estate").
        Assert:Equals(2, mWorld:Coins).
        Turn:Choose(mWorld, "1").
        Assert:Equals(3, mWho:Hand:Total).
        Assert:Equals(5, mWorld:DebtOf(INTEGER(CardKind:MountainShrine))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MountainShrineDrawsNothingWithNoActionInTheTrash():
        PlayFirst("MountainShrine,Estate").
        Turn:Choose(mWorld, "").
        Assert:Equals(1, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KitsuneTakesTwoDifferentChoices():
        PlayFirst("Kitsune").
        Assert:Equals(4, mWorld:Pending:Allowance).
        Assert:IsTrue(Refuses("2,2")).
        Assert:IsTrue(Refuses("2")).
        Turn:Choose(mWorld, "2,3").
        Assert:Equals(2, mWorld:Coins).
        Assert:Equals(1, mOther:Discard:CountOf(INTEGER(CardKind:Curse))).
        Assert:IsTrue(CardInfo:IsAttack(INTEGER(CardKind:Kitsune))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KitsunesActionsAndSilverComeFromTheOtherTwoChoices():
        PlayFirst("Kitsune").
        Turn:Choose(mWorld, "1,4").
        Assert:Equals(2, mWorld:Actions).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Silver))).
        Assert:Equals(0, mOther:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GoodHarvestPaysForTheFirstOfEachTreasure():
        mWorld:UseProphecy(ProphecyKind:GoodHarvest, 0).
        DominionScene:Fill(mWho:Hand, "Copper,Copper,Silver").
        Turn:PlayAllTreasures(mWorld).
        Assert:Equals(6, mWorld:Coins).
        Assert:Equals(3, mWorld:Buys).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BureaucracyAddsACopperToEveryGainThatCostsSomething():
        mWorld:UseProphecy(ProphecyKind:Bureaucracy, 0).
        mWorld:GainCard(1, INTEGER(CardKind:Silver)).
        mWorld:GainCard(1, INTEGER(CardKind:Curse)).
        mWorld:GainCard(1, INTEGER(CardKind:MountainShrine)).
        Assert:Equals(2, mWho:Discard:CountOf(INTEGER(CardKind:Copper))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ProgressPutsEveryGainOnTheDeck():
        mWorld:UseProphecy(ProphecyKind:Progress, 0).
        mWorld:GainCard(1, INTEGER(CardKind:Silver)).
        Assert:Equals(INTEGER(CardKind:Silver), mWho:Deck:CardAt(mWho:Deck:Total)).
        mWorld:GainToHand(1, INTEGER(CardKind:Gold)).
        Assert:Equals(INTEGER(CardKind:Gold), mWho:Deck:CardAt(mWho:Deck:Total)).
        Assert:Equals(0, mWho:Hand:Total).
        Assert:Equals(0, mWho:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ApproachingArmyPaysACoinForEveryAttack():
        mWorld:UseProphecy(ProphecyKind:ApproachingArmy, 0).
        PlayFirst("Militia").
        Assert:Equals(3, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KindEmperorGivesAnActionWhenTheLastSunGoesAndThenTheOmenCarriesOn():
        mWorld:UseProphecy(ProphecyKind:KindEmperor, 1).
        PlayFirst("TeaHouse").
        Assert:Equals(INTEGER(CardKind:KindEmperorAsk), mWorld:Pending:Source).
        Assert:Equals(0, mWorld:Coins).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:MountainShrine))).
        Assert:Equals(2, mWorld:Coins).
        Assert:Equals(1, mWho:Hand:CountOf(INTEGER(CardKind:MountainShrine))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KindEmperorAsksAtTheStartOfEveryTurn():
        mWorld:UseProphecy(ProphecyKind:KindEmperor, 0).
        Turn:EndTurn(mWorld).
        Assert:Equals(2, mWorld:Pending:Seat).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Village))).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Acting).
        Assert:Equals("Kind Emperor", CardInfo:Title(INTEGER(CardKind:KindEmperorAsk))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SicknessAsksForACurseOrThreeCards():
        mWorld:UseProphecy(ProphecyKind:Sickness, 0).
        DominionScene:Fill(mOther:Deck, "Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper").
        Turn:EndTurn(mWorld).
        Assert:Equals(INTEGER(CardKind:SicknessAsk), mWorld:Pending:Source).
        Turn:Choose(mWorld, "1").
        Assert:Equals(INTEGER(CardKind:Curse), mOther:Deck:CardAt(mOther:Deck:Total)).
        Turn:EndTurn(mWorld).
        Turn:Choose(mWorld, "2").
        Assert:Equals(3, mWorld:Pending:MinPicks).
        Turn:Choose(mWorld, "1,2,3").
        Assert:Equals(2, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EachHookDoesNothingUntilItsProphecyIsAwake():
        mWorld:UseProphecy(ProphecyKind:GoodHarvest, 1).
        Prophecies:BeforeTreasure(mWorld, INTEGER(CardKind:Copper)).
        Prophecies:AfterPlay(mWorld, INTEGER(CardKind:TeaHouse)).
        Prophecies:TurnBegins(mWorld).
        Assert:Equals(0, mWorld:Coins).
        Prophecies:TakeSun(mWorld).
        Assert:Equals(0, mWorld:Suns).
        DominionScene:Fill(mWho:Played, "Copper").
        Prophecies:BeforeTreasure(mWorld, INTEGER(CardKind:Copper)).
        Assert:Equals(1, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTurnKeepsWhatCleanUpAndTheProphecyNeed():
        PlayFirst("RiverShrine").
        Assert:Equals(1, mWorld:ShrinePlays).
        Assert:IsFalse(mWorld:GainedInBuy).
        Assert:IsFalse(mWorld:Cleaning).
        Assert:Equals(0, mWorld:Deferred:Total).
        Assert:Equals(3, DominionRules:SicknessDiscard()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheOmensSayWhatTheyAre():
        Assert:IsTrue(CardInfo:IsOmen(INTEGER(CardKind:Poet))).
        Assert:IsFalse(CardInfo:IsOmen(INTEGER(CardKind:Village))).
        Assert:Equals("ACTION,ATTACK,OMEN", CardInfo:TypeNames(INTEGER(CardKind:Kitsune))).
        Assert:Equals("OMEN", CardInfo:FrameWord(INTEGER(CardKind:TeaHouse))).
        Assert:Equals("Great Leader", ProphecyInfo:Title(ProphecyKind:GreatLeader)).
        Assert:IsTrue(LENGTH(ProphecyInfo:RulesText(ProphecyKind:Sickness)) > 0).
        Assert:IsTrue(NUM-ENTRIES(ProphecyInfo:Built()) >= 7).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AKingdomWithAnOmenIsDealtAProphecy():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(5)).
        game:AddPlayer("P1", NEW SkilledBrain(90, game:World:Dice)).
        game:AddPlayer("P2", NEW SkilledBrain(55, game:World:Dice)).
        game:Begin("TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Litter,Rice,Artist,Change").
        Assert:IsTrue(game:World:Prophecy <> ?).
        Assert:Equals(5, game:World:Suns).
        game:Dispose().
        game = NEW DominionGame(NEW SeededRandom(5)).
        game:AddPlayer("P1", ?).
        game:AddPlayer("P2", ?).
        game:Begin("Litter,RootCellar,ImperialEnvoy,Craftsman,GoldMine,Change,Artist,Rice,RiceBroker,Aristocrat").
        Assert:IsTrue(game:World:Prophecy = ?).
        game:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ApproachingArmyAddsAnAttackPile():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(5)).
        VAR INTEGER extra.
        game:AddPlayer("P1", ?).
        game:AddPlayer("P2", ?).
        game:Begin("Litter,RootCellar,ImperialEnvoy,Craftsman,GoldMine,Change,Artist,Rice,RiceBroker,Aristocrat").
        DominionSetup:ArmyArrives(game:World).
        Assert:Equals(11, game:World:KingdomTotal()).
        extra = game:World:KingdomCardAt(11).
        Assert:IsTrue(CardInfo:IsAttack(extra)).
        game:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheComputersPlayWholeGamesWithOmensAndEveryProphecy():
        VAR INTEGER which.
        VAR INTEGER moves.
        VAR DominionGame game.
        DO which = 1 TO NUM-ENTRIES(ProphecyInfo:Built()):
            game = NEW DominionGame(NEW SeededRandom(20 + which)).
            game:AddPlayer("P1", NEW SkilledBrain(90, game:World:Dice)).
            game:AddPlayer("P2", NEW SkilledBrain(55, game:World:Dice)).
            game:Begin("TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Litter,Rice,Ninja,Change").
            game:World:UseProphecy(ProphecyKind:GetEnum(ENTRY(which, ProphecyInfo:Built())), 3).
            moves = 0.
            DO WHILE game:Step() AND moves < 9000:
                moves = moves + 1.
            END.
            Assert:IsTrue(game:IsOver).
            game:Dispose().
        END.
    END METHOD.

END CLASS.
