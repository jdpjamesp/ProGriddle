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
        Assert:Equals(2, mUi:Choices:KingdomChips()).
        Assert:IsTrue(mUi:Choices:IsDrawn()).
        Assert:Equals(10, NUM-ENTRIES(mUi:Choices:KingdomList())).
        Assert:IsTrue(IsRisingSun(mUi:Choices:KingdomList())).
        Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:StartGame)).
        Assert:IsTrue(mGame:World:InSupply(INTEGER(CardKind:Artist))).
        Assert:IsFalse(mGame:World:InSupply(INTEGER(CardKind:Smithy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMixedKingdomDrawsFromBothSets():
        VAR INTEGER tries.
        VAR LOGICAL classicSeen.
        VAR LOGICAL risingSeen.
        VAR INTEGER place.
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:KingdomChip(2)).
        Assert:IsTrue(mUi:Choices:Kingdom = DominionKingdom:RisingMixed).
        DO tries = 1 TO 5:
            DO place = 1 TO 10:
                IF CardInfo:SetOf(mUi:Choices:KingdomCard(place)) = CardSet:ClassicSet THEN classicSeen = TRUE.
                ELSE risingSeen = TRUE.
            END.
            Click(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Shuffle)).
        END.
        Assert:IsTrue(classicSeen).
        Assert:IsTrue(risingSeen).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EachVariantRemembersItsOwnKingdom():
        Click(DominionPages:KingdomChip(2)).
        Click(DominionPages:VariantChip(2)).
        Click(DominionPages:KingdomChip(2)).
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
        mUi:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(2)).
        Assert:Equals(INTEGER(CardKind:Artist), mUi:Choices:KingdomCard(10)).
        mUi:Choices:Apply(mGame, mUi, "").
        Assert:Equals(INTEGER(CardKind:Artist), mGame:World:KingdomCardAt(10)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePayButtonPaysWhatTheCoinsAllow():
        Owing(5, 3).
        Click(DominionLayout:PayDebtBox()).
        Assert:Equals(2, mWorld:PlayerAt(1):Debt).
        Assert:Equals(0, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PayingWhileStillActingEndsTheActionsFirst():
        Owing(2, 2).
        mWorld:Phase = TurnPhase:Acting.
        Assert:IsTrue(mClicks:HandleKey("B")).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Buying).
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
