/* The screens for Rising Sun: choosing the variant and its kingdom on the setup screen, and paying Debt off at the table. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingScreenTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionInput mClicks.
    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID SetUp():
        mGame = NEW DominionGame(NEW SeededRandom(3)).
        mUi = NEW DominionUi().
        mUi:Choices:Animation = DominionAnimation:Off.
        mClicks = NEW DominionInput(mGame, mUi).
        mUi:Mode = DominionMode:Setup.
    END METHOD.

    METHOD PRIVATE VOID Click(INPUT poBox AS DominionBox):
        mClicks:PrimaryAction(poBox:X + 3, poBox:Y + 3).
    END METHOD.

    /* Deals a Rising Sun game with the human to buy, owing pcDebt and holding the coins given. */
    METHOD PRIVATE VOID Owing(INPUT piDebt AS INTEGER, INPUT piCoins AS INTEGER):
        mUi:Choices:ChooseVariant(DominionVariant:RisingSun, mGame:World:Dice).
        mUi:Choices:Apply(mGame, mUi, "").
        mWorld = mGame:World.
        mWorld:ActiveSeat = 1.
        mWorld:Phase = TurnPhase:Buying.
        mWorld:Buys = 1.
        mWorld:Coins = piCoins.
        mWorld:PlayerAt(1):Debt = piDebt.
        mUi:Follow(mGame).
    END METHOD.

    METHOD PRIVATE LOGICAL IsRisingSun(INPUT pcCards AS CHARACTER):
        VAR INTEGER i.
        DO i = 1 TO NUM-ENTRIES(pcCards):
            IF CardInfo:SetOf(INTEGER(CardKind:GetEnum(ENTRY(i, pcCards)))) <> CardSet:RisingSunSet THEN RETURN FALSE.
        END.
        RETURN TRUE.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGameStartsAsTheClassicOneWithItsFourKingdoms():
        Assert:IsTrue(mUi:Choices:Variant() = DominionVariant:Classic).
        Assert:Equals(4, mUi:Choices:KingdomChips()).
        Assert:IsTrue(mUi:Choices:KingdomOfChip(3) = DominionKingdom:HardTimes).
        Assert:IsFalse(mUi:Choices:IsDrawn()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChoosingRisingSunDealsOnlyItsCardsByDefault():
        Click(DominionPages:VariantChip(2)).
        Assert:IsTrue(mUi:Choices:Variant() = DominionVariant:RisingSun).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:RisingRandom).
        Assert:Equals(6, mUi:Choices:KingdomChips()).
        Assert:IsTrue(mUi:Choices:IsDrawn()).
        Assert:Equals(10, NUM-ENTRIES(mUi:Choices:KingdomList())).
        Assert:IsTrue(IsRisingSun(mUi:Choices:KingdomList())).
        Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:StartGame)).
        Assert:IsFalse(mGame:World:InSupply(INTEGER(CardKind:Smithy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMixedKingdomDrawsFromBothSets():
        VAR INTEGER tries.
        VAR LOGICAL classicSeen.
        VAR LOGICAL risingSeen.
        VAR INTEGER place.
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:KingdomChip(6, mUi:Choices:Variant())).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:RisingMixed).
        DO tries = 1 TO 5:
            DO place = 1 TO 10:
                IF CardInfo:SetOf(mUi:Choices:KingdomCard(place)) = CardSet:ClassicSet THEN classicSeen = TRUE.
                ELSE risingSeen = TRUE.
            END.
            Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Shuffle, DominionVariant:RisingSun)).
        END.
        Assert:IsTrue(classicSeen).
        Assert:IsTrue(risingSeen).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheCardsPageOfRisingSunHasTwoTabsThatSwitchAndAClassicOneHasNone():
        VAR DominionInfoScreens info = NEW DominionInfoScreens(NEW PixelCanvas(NEW Grid(NEW ArrayStore(800, 480, "view,kind,back"))), NEW StampBank(), ?, mGame, mUi).
        VAR INTEGER found.
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 300, 29, OUTPUT found) <> DominionTarget:DetailsTab).
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Details, DominionVariant:RisingSun)).
        Assert:IsTrue(mUi:Mode = DominionMode:Details).
        Assert:Equals(1, mUi:DetailsTab).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 400, 29, OUTPUT found) = DominionTarget:DetailsTab).
        Assert:Equals(2, found).
        Click(DominionPages:DetailsTabBox(2)).
        Assert:Equals(2, mUi:DetailsTab).
        Click(DominionPages:DetailsTabBox(1)).
        Assert:Equals(1, mUi:DetailsTab).
        Assert:Equals(2, info:LandscapeTotal()).
        Assert:Equals(10, info:KingdomCount()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HeadingEastShowsItsProphecyOnTheEventsAndProphecyTab():
        VAR DominionInfoScreens info = NEW DominionInfoScreens(NEW PixelCanvas(NEW Grid(NEW ArrayStore(800, 480, "view,kind,back"))), NEW StampBank(), ?, mGame, mUi).
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:KingdomChip(1, DominionVariant:RisingSun)).
        Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Details, DominionVariant:RisingSun)).
        Assert:Equals(1, info:LandscapeTotal()).
        Assert:Equals(INTEGER(ProphecyKind:Progress), info:DetailsProphecy()).
        Assert:Equals("", info:DetailsEvents()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EachVariantRemembersItsOwnKingdom():
        Click(DominionPages:KingdomChip(2, mUi:Choices:Variant())).
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:KingdomChip(6, mUi:Choices:Variant())).
        Click(DominionPages:VariantChip(1)).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:MarketDay).
        Click(DominionPages:VariantChip(2)).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:RisingMixed).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheVariantIsStillChosenNextTime():
        VAR MemorySettings kept = NEW MemorySettings().
        VAR DominionChoices later = NEW DominionChoices().
        mUi:Choices:UseSettings(kept).
        mUi:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(2)).
        later:UseSettings(kept).
        Assert:IsTrue(later:Variant() = DominionVariant:RisingSun).
        Assert:Equals(mUi:Choices:KingdomList(), later:KingdomList()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACardThatCostsOnlyDebtSitsWithTheDearOnes():
        VAR INTEGER tries.
        VAR INTEGER place.
        VAR LOGICAL seen.
        VAR INTEGER card.
        DO tries = 1 TO 30:
            mUi:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(tries)).
            mUi:Choices:ChooseKingdom(DominionKingdom:RisingRandom, NEW SeededRandom(tries)).
            DO place = 1 TO 10:
                card = mUi:Choices:KingdomCard(place).
                IF card = INTEGER(CardKind:Artist) THEN
                DO:
                    seen = TRUE.
                    /* 8 Debt: nothing here is dearer */
                    Assert:IsTrue(place >= 8).
                END.
            END.
            IF seen THEN LEAVE.
        END.
        Assert:IsTrue(seen).
    END METHOD.

    /* Deals a Rising Sun game with the human to act and pcCard played from an otherwise chosen hand. */
    METHOD PRIVATE VOID Playing(INPUT pcHand AS CHARACTER):
        Owing(0, 0).
        mWorld:Phase = TurnPhase:Acting.
        mWorld:Actions = 1.
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, pcHand).
        Turn:PlayAction(mWorld, 1).
        mUi:Follow(mGame).
    END METHOD.

    METHOD PRIVATE VOID Press(INPUT poButton AS DominionButton):
        Click(DominionAsk:ButtonBoxFor(mGame, poButton)).
    END METHOD.

    /* Draws the screen as it stands, so that a picture that cannot be drawn fails here. */
    METHOD PRIVATE VOID Draws():
        VAR DominionRecordingRenderer renderer = NEW DominionRecordingRenderer().
        VAR DominionPainter painter = NEW DominionPainter(renderer, mGame, mUi).
        painter:Render(renderer:LastGrid, mGame).
        Assert:IsTrue(painter:FramesDrawn > 0).
        FINALLY:
            IF VALID-OBJECT(painter) THEN painter:Dispose().
        END FINALLY.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KitsuneAsksForTwoOfFourAndConfirmTakesThem():
        Playing("Kitsune").
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:Several).
        Draws().
        Press(DominionButton:Option2).
        Assert:IsFalse(DominionAsk:ConfirmEnabled(mGame, mUi)).
        Assert:Equals("PICK 1 MORE", DominionAsk:MoreWanted(mGame, mUi)).
        Assert:IsTrue(mClicks:HandleKey("D4")).
        Press(DominionButton:Option1).
        Assert:Equals("2,4", mUi:Picks).
        Assert:Equals("+2 COINS", DominionAsk:OptionLabel(2)).
        Press(DominionButton:Confirm).
        Assert:Equals(2, mWorld:Coins).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SicknessOffersItsTwoAnswersAndDrawsItsOwnWords():
        Owing(0, 0).
        mWorld:UseProphecy(ProphecyKind:Sickness, 0).
        SicknessEffect:Offer(mWorld).
        mUi:Follow(mGame).
        Assert:Equals("TAKE A CURSE", DominionAsk:ConfirmLabel(mGame, mUi)).
        Assert:Equals("DISCARD 3", DominionAsk:SkipLabel(mGame)).
        Draws().
        Press(DominionButton:Skip).
        mUi:Follow(mGame).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:FromHand).
        Draws().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KitsuneHasFourTilesInTwoColumnsAndAClearButtonAndSicknessHasTwoBigButtons():
        VAR DominionBox tile = DominionAsk:ButtonBox(DominionDialog:Several, DominionButton:Option4).
        VAR DominionBox big.
        Assert:Equals(184, tile:Wide).
        Assert:Equals(44, tile:High).
        Assert:Equals(472, tile:X).
        Assert:Equals(152, tile:Y).
        Assert:IsTrue(VALID-OBJECT(DominionAsk:ButtonBox(DominionDialog:Several, DominionButton:Undo))).
        Owing(0, 0).
        mWorld:UseProphecy(ProphecyKind:Sickness, 0).
        SicknessEffect:Offer(mWorld).
        mUi:Follow(mGame).
        big = DominionAsk:ButtonBoxFor(mGame, DominionButton:Skip).
        Assert:Equals(180, big:Wide).
        Assert:Equals(56, big:High).
        Assert:IsTrue(DominionAsk:ButtonBoxFor(mGame, DominionButton:Undo) = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTitleAndTheEndScreenDrawTheSealOfARisingSunGame():
        Owing(2, 0).
        mUi:Mode = DominionMode:Title.
        Draws().
        mWorld:UseProphecy(ProphecyKind:HarshWinter, 1).
        mWorld:PlayerAt(1):Turns = 4.
        mWorld:RemoveSun().
        Assert:Equals(4, mWorld:SunRoseOn).
        mWorld:GameOver = TRUE.
        mUi:Follow(mGame).
        Draws().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HarbingerShowsOneOfEachDiscardAndAClickedCardGoesOntoTheDeck():
        VAR DominionPlayer who.
        VAR INTEGER found.
        Owing(0, 0).
        who = mWorld:PlayerAt(1).
        DominionScene:Fill(who:Discard, "Estate,Gold,Gold,Copper").
        mWorld:Phase = TurnPhase:Acting.
        mWorld:Actions = 1.
        DominionScene:Fill(who:Hand, "Harbinger").
        Turn:PlayAction(mWorld, 1).
        mUi:Follow(mGame).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:FromDiscard).
        Assert:Equals(3, DominionAsk:DiscardKinds(mGame)).
        Assert:Equals(INTEGER(CardKind:Gold), DominionAsk:DiscardKindAt(mGame, 2)).
        Assert:IsFalse(DominionAsk:ConfirmEnabled(mGame, mUi)).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, DominionLayout:DiscardChoiceBox(2):X + 3, DominionLayout:DiscardChoiceBox(2):Y + 3, OUTPUT found) = DominionTarget:DiscardChoice).
        Assert:Equals(INTEGER(CardKind:Gold), found).
        Click(DominionLayout:DiscardChoiceBox(2)).
        Assert:Equals(STRING(INTEGER(CardKind:Gold)), mUi:Picks).
        Assert:IsTrue(DominionAsk:ConfirmEnabled(mGame, mUi)).
        Draws().
        Click(DominionLayout:DiscardChoiceBox(2)).
        Assert:Equals("", mUi:Picks).
        Click(DominionLayout:DiscardChoiceBox(2)).
        Press(DominionButton:Confirm).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(INTEGER(CardKind:Gold), who:Deck:CardAt(who:Deck:Total)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SpringForwardComesWithRapidExpansionAndAMarketOnItsRiverboat():
        VAR INTEGER i.
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:KingdomChip(3, mUi:Choices:Variant())).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:SpringForward).
        Assert:Equals(INTEGER(ProphecyKind:RapidExpansion), mUi:Choices:FixedProphecy()).
        Assert:Equals(INTEGER(CardKind:Market), mUi:Choices:FixedBoat()).
        Assert:IsFalse(mUi:Choices:IsDrawn()).
        mUi:Choices:Apply(mGame, mUi, "").
        Assert:Equals(INTEGER(ProphecyKind:RapidExpansion), mGame:World:Prophecy).
        Assert:Equals(INTEGER(CardKind:Market), mGame:World:BoatCard).
        Assert:IsTrue(mGame:World:InSupply(INTEGER(CardKind:Artisan))).
        Assert:IsTrue(mGame:World:InSupply(INTEGER(CardKind:Harbinger))).
        Assert:IsTrue(mGame:World:InSupply(INTEGER(CardKind:Riverboat))).
        Assert:IsFalse(mGame:World:InSupply(INTEGER(CardKind:Merchant))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DawnOfAnEraComesWithKindEmperorAndPractice():
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:KingdomChip(2, mUi:Choices:Variant())).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:DawnOfAnEra).
        Assert:Equals(INTEGER(ProphecyKind:KindEmperor), mUi:Choices:FixedProphecy()).
        Assert:Equals("Practice", mUi:Choices:FixedEvents()).
        Assert:IsFalse(mUi:Choices:IsDrawn()).
        mUi:Choices:Apply(mGame, mUi, "").
        Assert:Equals(INTEGER(ProphecyKind:KindEmperor), mGame:World:Prophecy).
        Assert:Equals(1, mGame:World:EventTotal).
        Assert:IsTrue(mGame:World:HasEvent(EventKind:Practice)).
        Assert:IsTrue(mGame:World:InSupply(INTEGER(CardKind:Kitsune))).
        Assert:IsTrue(mGame:World:InSupply(INTEGER(CardKind:Ronin))).
        Assert:IsFalse(mGame:World:InSupply(INTEGER(CardKind:Smithy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARandomRisingSunKingdomDrawsTwoDifferentEventsAndDealsThem():
        VAR CHARACTER drawn.
        Click(DominionPages:VariantChip(2)).
        drawn = mUi:Choices:FixedEvents().
        Assert:Equals(2, NUM-ENTRIES(drawn)).
        Assert:IsTrue(ENTRY(1, drawn) <> ENTRY(2, drawn)).
        Assert:IsTrue(LOOKUP(ENTRY(1, drawn), EventInfo:Built()) > 0).
        Assert:IsTrue(LOOKUP(ENTRY(2, drawn), EventInfo:Built()) > 0).
        mUi:Choices:Apply(mGame, mUi, "").
        Assert:Equals(2, mGame:World:EventTotal).
        Assert:IsTrue(mGame:World:HasEvent(EventKind:GetEnum(ENTRY(1, drawn)))).
        Assert:IsTrue(mGame:World:HasEvent(EventKind:GetEnum(ENTRY(2, drawn)))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ShufflingDrawsTheEventsAgainAndTheClassicGameHasNone():
        VAR INTEGER tries.
        VAR CHARACTER startEvents.
        VAR LOGICAL changed.
        Click(DominionPages:VariantChip(2)).
        startEvents = mUi:Choices:FixedEvents().
        DO tries = 1 TO 8:
            Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Shuffle, DominionVariant:RisingSun)).
            IF mUi:Choices:FixedEvents() <> startEvents THEN changed = TRUE.
        END.
        Assert:IsTrue(changed).
        Click(DominionPages:VariantChip(1)).
        Assert:Equals("", mUi:Choices:FixedEvents()).
        mUi:Choices:Apply(mGame, mUi, "").
        Assert:Equals(0, mGame:World:EventTotal).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheDrawnEventsAreRememberedWithTheSettings():
        VAR MemorySettings kept = NEW MemorySettings().
        VAR DominionChoices later = NEW DominionChoices().
        VAR DominionChoices earlier = NEW DominionChoices().
        earlier:UseSettings(kept).
        earlier:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(9)).
        later:UseSettings(kept).
        Assert:Equals(earlier:FixedEvents(), later:FixedEvents()).
        Assert:Equals(2, NUM-ENTRIES(later:FixedEvents())).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANamedKingdomGameIsDealtNoEventsAndAnUnknownEventIsRefused():
        mGame:AddPlayer("You", ?).
        mGame:AddPlayer("Bot", NEW BigMoneyBrain("")).
        mGame:WantedEvents = "Practice,Gather".
        mGame:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
        Assert:Equals(2, mGame:World:EventTotal).
        Assert:Equals(INTEGER(EventKind:Gather), INTEGER(mGame:World:EventAt(2))).
        mGame:ClearSeats().
        mGame:AddPlayer("You", ?).
        mGame:AddPlayer("Bot", NEW BigMoneyBrain("")).
        mGame:WantedEvents = "Smithy".
        DO ON ERROR UNDO, THROW:
            mGame:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
            Assert:IsTrue(FALSE, "Smithy is not an Event").
            CATCH e AS GridException:
                Assert:IsTrue(e:GetMessage(1) BEGINS "Smithy").
            END CATCH.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheEventsAndProphecyTabListsTheEventsOfTheGame():
        VAR PixelCanvas canvas = NEW PixelCanvas(NEW Grid(NEW ArrayStore(800, 480, "view,kind,back"))).
        VAR StampBank bank = NEW StampBank().
        VAR DominionInfoScreens info = NEW DominionInfoScreens(canvas, bank, NEW DominionWidgets(canvas, bank), mGame, mUi).
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:KingdomChip(2, mUi:Choices:Variant())).
        Assert:Equals("Practice", info:DetailsEvents()).
        Assert:Equals(2, info:LandscapeTotal()).
        mUi:Choices:Apply(mGame, mUi, "").
        mUi:ReturnMode = DominionMode:Table.
        Assert:Equals("Practice", info:DetailsEvents()).
        mUi:Mode = DominionMode:Details.
        mUi:DetailsTab = 2.
        info:Draw().
        bank:Dispose().
        canvas:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RusticVillageWantsTwoCardsOrNone():
        Playing("RusticVillage,Estate,Estate").
        Click(NEW DominionBox(DominionLayout:HandCardX(1, mWorld:PlayerAt(1):Hand:Total), DominionLayout:HandY(), 8, 8)).
        Assert:IsFalse(DominionAsk:ConfirmEnabled(mGame, mUi)).
        Assert:Equals("PICK 1 MORE", DominionAsk:MoreWanted(mGame, mUi)).
        Assert:Equals("NONE", DominionAsk:SkipLabel(mGame)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheKindEmperorsQuestionAndTheProphecyPanelAreDrawn():
        Owing(0, 0).
        mWorld:UseProphecy(ProphecyKind:KindEmperor, 3).
        Draws().
        mWorld:UseProphecy(ProphecyKind:KindEmperor, 0).
        KindEmperorEffect:Offer(mWorld).
        mUi:Follow(mGame).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply).
        Draws().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheArmysPileHasAPlaceOfItsOwnAndShowsWithTheOthers():
        VAR INTEGER army.
        VAR INTEGER curse = INTEGER(CardKind:Curse).
        Owing(0, 0).
        Assert:Equals(DominionLayout:FixedX(curse), DominionLayout:PileX(mWorld, curse)).
        DominionSetup:ArmyArrives(mWorld).
        army = mWorld:KingdomCardAt(11).
        Assert:Equals(72, DominionLayout:PileX(mWorld, army)).
        Assert:Equals(292, DominionLayout:PileY(mWorld, army)).
        Assert:Equals(8, DominionLayout:PileX(mWorld, curse)).
        Assert:Equals(292, DominionLayout:PileY(mWorld, curse)).
        Draws().
        mUi:Mode = DominionMode:Details.
        mUi:ReturnMode = DominionMode:Table.
        Draws().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePayButtonPaysWhatTheCoinsAllow():
        Owing(5, 3).
        Click(DominionLayout:PayDebtBox()).
        Assert:Equals(2, mWorld:PlayerAt(1):Debt).
        Assert:Equals(0, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DebtCanBePaidWhileStillActing():
        Owing(2, 2).
        mWorld:Phase = TurnPhase:Acting.
        Assert:IsTrue(mClicks:HandleKey("B")).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Acting).
        Assert:Equals(0, mWorld:PlayerAt(1):Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PayingWithNoCoinsSaysSo():
        Owing(2, 0).
        Click(DominionLayout:PayDebtBox()).
        Assert:Equals("YOU HAVE NO COINS TO PAY WITH", mUi:HintText).
        Assert:Equals(2, mWorld:PlayerAt(1):Debt).
    END METHOD.

END CLASS.
