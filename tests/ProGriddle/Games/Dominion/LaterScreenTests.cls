/* The screens for the later cards: choosing a set of kingdom cards, the dialog that shows revealed cards, and questions that only some cards
   or piles can answer. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.LaterScreenTests:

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
    END METHOD.

    /* Deals a game in the Market Day kingdom with the human to act, holding the cards named. */
    METHOD PRIVATE VOID Deal(INPUT pcHand AS CHARACTER):
        mUi:Choices:ChooseKingdom(DominionKingdom:MarketDay, ?).
        mUi:Choices:Apply(mGame, mUi, "").
        mWorld = mGame:World.
        mWorld:ActiveSeat = 1.
        mWorld:Phase = TurnPhase:Acting.
        mWorld:Actions = 1.
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, pcHand).
        mUi:Follow(mGame).
    END METHOD.

    METHOD PRIVATE VOID Click(INPUT poBox AS DominionBox):
        mClicks:PrimaryAction(poBox:X + 3, poBox:Y + 3).
    END METHOD.

    METHOD PRIVATE VOID ClickHand(INPUT piPlace AS INTEGER):
        mClicks:PrimaryAction(DominionLayout:HandCardX(piPlace, mWorld:PlayerAt(1):Hand:Total) + 3, DominionLayout:HandY() + 20).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryPresetIsTenDifferentKingdomCardsCheapestFirst():
        VAR INTEGER kingdom.
        VAR INTEGER place.
        VAR INTEGER card.
        VAR INTEGER before.
        DO kingdom = 1 TO 4:
            mUi:Choices:ChooseKingdom(DominionKingdom:GetEnum(kingdom), NEW SeededRandom(5)).
            Assert:Equals(10, NUM-ENTRIES(mUi:Choices:KingdomList())).
            before = 0.
            DO place = 1 TO 10:
                card = mUi:Choices:KingdomCard(place).
                Assert:IsTrue(CardInfo:IsKingdomCard(card)).
                Assert:IsTrue(CardInfo:Cost(card) >= before).
                IF place > 1 THEN Assert:IsTrue(card <> mUi:Choices:KingdomCard(place - 1)).
                before = CardInfo:Cost(card).
            END.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSetupChipsChooseAKingdomAndShuffleDrawsAnother():
        VAR CHARACTER drawn.
        mUi:Mode = DominionMode:Setup.
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:FirstGame).
        Click(DominionPages:KingdomChip(3, mUi:Choices:Variant())).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:HardTimes).
        Click(DominionPages:KingdomChip(4, mUi:Choices:Variant())).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:RandomTen).
        drawn = mUi:Choices:KingdomList().
        Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Shuffle)).
        Assert:IsTrue(drawn <> mUi:Choices:KingdomList()).
        Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:StartGame)).
        Assert:IsTrue(mGame:World:InSupply(mUi:Choices:KingdomCard(1))).
        Assert:IsTrue(mGame:World:InSupply(mUi:Choices:KingdomCard(10))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARevealedCardGetsItsOwnDialogAndWords():
        Deal("Spy").
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Estate,Copper").
        Turn:PlayAction(mWorld, 1).
        mUi:Follow(mGame).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:Reveal).
        Assert:Equals("DISCARD IT", DominionAsk:ConfirmLabel(mGame, mUi)).
        Assert:Equals("PUT IT BACK", DominionAsk:SkipLabel(mGame)).
        Click(DominionAsk:ButtonBox(DominionDialog:Reveal, DominionButton:Confirm)).
        Assert:Equals(1, mWorld:PlayerAt(1):Discard:CountOf(DominionScene:Card("Estate"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OnlyAnAllowedCardCanBePickedAndNothingIsTheNoneButton():
        Deal("ThroneRoom,Estate,Laboratory").
        Turn:PlayAction(mWorld, 1).
        mUi:Follow(mGame).
        Assert:IsFalse(DominionAsk:ConfirmEnabled(mGame, mUi)).
        ClickHand(1).
        Assert:Equals("", mUi:Picks).
        ClickHand(2).
        Assert:Equals("2", mUi:Picks).
        Assert:Equals("LABORATORY TWICE", DominionAsk:ConfirmLabel(mGame, mUi)).
        Assert:IsTrue(DominionAsk:ConfirmEnabled(mGame, mUi)).
        Assert:Equals("NONE", DominionAsk:SkipLabel(mGame)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMineOffersOnlyTreasurePiles():
        Deal("Mine,Silver").
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, "1").
        mUi:Follow(mGame).
        mClicks:PrimaryAction(DominionLayout:FixedX(DominionScene:Card("Duchy")) + 3, DominionLayout:FixedY(DominionScene:Card("Duchy")) + 3).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        mClicks:PrimaryAction(DominionLayout:FixedX(DominionScene:Card("Gold")) + 3, DominionLayout:FixedY(DominionScene:Card("Gold")) + 3).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(1, mWorld:PlayerAt(1):Hand:CountOf(DominionScene:Card("Gold"))).
    END METHOD.

END CLASS.
