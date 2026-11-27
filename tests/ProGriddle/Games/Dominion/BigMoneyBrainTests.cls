/* The Big Money brain (BigMoneyBrain): what it buys with each amount of coins, which action it plays first, and how it answers each kind of question. */
USING OpenEdge.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.BigMoneyBrainTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE BigMoneyBrain mPlain.

    @Setup.
    METHOD PUBLIC VOID BuildBrain():
        mWorld = DominionScene:Table(2).
        mPlain = NEW BigMoneyBrain("").
    END METHOD.

    METHOD PRIVATE VOID TakeProvinces(INPUT piHowMany AS INTEGER):
        VAR INTEGER i.
        DO i = 1 TO piHowMany:
            mWorld:GainCard(2, INTEGER(CardKind:Province)).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithEightCoinsAndAGoldItBuysAProvince():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold").
        mWorld:Coins = 8.
        Assert:Equals(INTEGER(CardKind:Province), mPlain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithEightCoinsAndNoGoldItBuysGoldFirst():
        mWorld:Coins = 8.
        Assert:Equals(INTEGER(CardKind:Gold), mPlain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithSixOrSevenCoinsItBuysGoldOrDuchyLate():
        mWorld:Coins = 7.
        Assert:Equals(INTEGER(CardKind:Gold), mPlain:ChooseBuy(mWorld)).
        TakeProvinces(5).
        Assert:Equals(INTEGER(CardKind:Duchy), mPlain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithFiveCoinsItBuysSilverOrDuchyInTheLateGame():
        mWorld:Coins = 5.
        Assert:Equals(INTEGER(CardKind:Silver), mPlain:ChooseBuy(mWorld)).
        TakeProvinces(3).
        Assert:Equals(INTEGER(CardKind:Duchy), mPlain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithThreeOrFourCoinsItBuysSilverOrAnEstateAtTheVeryEnd():
        mWorld:Coins = 4.
        Assert:Equals(INTEGER(CardKind:Silver), mPlain:ChooseBuy(mWorld)).
        TakeProvinces(6).
        Assert:Equals(INTEGER(CardKind:Estate), mPlain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithTwoCoinsItBuysNothingUntilTheEndGame():
        mWorld:Coins = 2.
        Assert:IsTrue(mPlain:ChooseBuy(mWorld) = ?).
        TakeProvinces(5).
        Assert:Equals(INTEGER(CardKind:Estate), mPlain:ChooseBuy(mWorld)).
        mWorld:Coins = 1.
        Assert:IsTrue(mPlain:ChooseBuy(mWorld) = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AWantedActionIsBoughtOnceWithThreeToFiveCoins():
        VAR BigMoneyBrain smithy = NEW BigMoneyBrain("Smithy").
        mWorld:Coins = 4.
        Assert:Equals(INTEGER(CardKind:Smithy), smithy:ChooseBuy(mWorld)).
        DominionScene:Fill(mWorld:PlayerAt(1):Discard, "Smithy").
        Assert:Equals(INTEGER(CardKind:Silver), smithy:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AWantedActionThatCostsMoreThanTheCoinsIsNotBought():
        VAR BigMoneyBrain market = NEW BigMoneyBrain("Market").
        mWorld:Coins = 4.
        Assert:Equals(INTEGER(CardKind:Silver), market:ChooseBuy(mWorld)).
        mWorld:Coins = 5.
        Assert:Equals(INTEGER(CardKind:Market), market:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WantedActionsAreIgnoredWithSixCoinsAndInTheLateGame():
        VAR BigMoneyBrain smithy = NEW BigMoneyBrain("Smithy").
        mWorld:Coins = 6.
        Assert:Equals(INTEGER(CardKind:Gold), smithy:ChooseBuy(mWorld)).
        mWorld:Coins = 4.
        TakeProvinces(5).
        Assert:Equals(INTEGER(CardKind:Silver), smithy:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ItPlaysTheActionsThatGiveActionsFirst():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Smithy,Copper,Village,Market").
        Assert:Equals(3, mPlain:ChooseAction(mWorld)).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Smithy,Cellar,Market").
        Assert:Equals(3, mPlain:ChooseAction(mWorld)).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Militia").
        Assert:Equals(2, mPlain:ChooseAction(mWorld)).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Estate").
        Assert:Equals(0, mPlain:ChooseAction(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ItRevealsAMoat():
        mWorld:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:Equals("1", mPlain:Answer(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ItGainsTheBestCardItCanAfford():
        mWorld:Ask(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:Workshop), 1, 1, 1, 4, "x").
        Assert:Equals(STRING(INTEGER(CardKind:Silver)), mPlain:Answer(mWorld)).
        mWorld:ClearAsk().
        mWorld:Ask(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:Remodel), 2, 1, 1, 8, "x").
        Assert:Equals(STRING(INTEGER(CardKind:Province)), mPlain:Answer(mWorld)).
        mWorld:ClearAsk().
        mWorld:Ask(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:Remodel), 2, 1, 1, 6, "x").
        Assert:Equals(STRING(INTEGER(CardKind:Gold)), mPlain:Answer(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenItMustDiscardItGivesUpItsWorstCardsFirst():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Gold,Estate,Copper,Curse").
        mWorld:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Militia), 2, 2, 2, 0, "x").
        Assert:Equals("4,2", mPlain:Answer(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenItMayDiscardAnyNumberItGivesUpOnlyTheDeadCards():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Gold,Estate,Copper,Province").
        mWorld:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Cellar), 1, 0, 4, 0, "x").
        Assert:Equals("2,4", mPlain:Answer(mWorld)).
    END METHOD.

END CLASS.
