/* The first Rising Sun cards: the ones about Debt, and those that count what is in play. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingDebtCardTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mWho.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        VAR INTEGER card.
        mWorld = DominionScene:Table(2).
        DO card = INTEGER(CardKind:Litter) TO INTEGER(CardKind:Aristocrat):
            mWorld:AddPile(card, 10).
        END.
        mWho = mWorld:PlayerAt(1).
        DominionScene:Fill(mWho:Deck, "Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper").
    END METHOD.

    /* Puts the cards in hand and plays the first as an action. */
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
    METHOD PUBLIC VOID LitterGivesTwoCardsAndTwoActionsForOneDebt():
        PlayFirst("Litter,Estate").
        Assert:Equals(3, mWho:Hand:Total).
        Assert:Equals(2, mWorld:Actions).
        Assert:Equals(1, mWho:Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RootCellarGivesThreeCardsAndAnActionForThreeDebt():
        PlayFirst("RootCellar,Estate").
        Assert:Equals(4, mWho:Hand:Total).
        Assert:Equals(1, mWorld:Actions).
        Assert:Equals(3, mWho:Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ImperialEnvoyGivesFiveCardsAndABuyForTwoDebt():
        PlayFirst("ImperialEnvoy,Village").
        Assert:Equals(6, mWho:Hand:Total).
        Assert:Equals(2, mWorld:Buys).
        Assert:Equals(2, mWho:Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CraftsmanTakesTwoDebtAndGainsACardUpToFiveButNeverOneThatCostsDebt():
        PlayFirst("Craftsman").
        Assert:Equals(2, mWho:Debt).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Artist)))).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Gold)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Duchy))).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Duchy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GoldMineGivesAGoldForFourDebtOnlyWhenAsked():
        PlayFirst("GoldMine,Estate").
        Assert:Equals(2, mWho:Hand:Total).
        Assert:Equals(2, mWorld:Buys).
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Gold))).
        Assert:Equals(4, mWho:Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GoldMineDeclinedGivesNothing():
        PlayFirst("GoldMine").
        Turn:Choose(mWorld, "2").
        Assert:Equals(0, mWho:Discard:Total).
        Assert:Equals(0, mWho:Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChangeInDebtGivesThreeCoinsAndAsksNothing():
        mWho:Debt = 1.
        PlayFirst("Change,Estate").
        Assert:Equals(3, mWorld:Coins).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(1, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChangeTradesACardForADearerOneAndOwesTheDifference():
        PlayFirst("Change,Estate").
        Turn:Choose(mWorld, "1").
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Estate)))).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Artist)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Province))).
        Assert:Equals(1, mWorld:TrashPile:CountOf(INTEGER(CardKind:Estate))).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Province))).
        Assert:Equals(6, mWho:Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChangeOnTheDearestCardOnlyTrashesIt():
        PlayFirst("Change,Province").
        Turn:Choose(mWorld, "1").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(1, mWorld:TrashPile:Total).
    END METHOD.

    /* "Up to 2 more than it" carries the trashed card's Debt with it. */
    @Test.
    METHOD PUBLIC VOID RemodellingACardThatCostsDebtMayGainOneThatCostsAsMuchDebt():
        PlayFirst("Remodel,Artist").
        Turn:Choose(mWorld, "1").
        Assert:Equals(8, mWorld:Pending:MaxDebt).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Province)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Artist))).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Artist))).
        Assert:Equals(0, mWho:Debt).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ArtistDrawsForEveryCardThatIsAloneInPlay():
        DominionScene:Fill(mWho:Played, "Village,Smithy,Smithy").
        PlayFirst("Artist").
        Assert:Equals(2, mWho:Hand:Total).
        Assert:Equals(1, mWorld:Actions).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RiceIsWorthACoinForEachTypeInPlayAndGivesABuy():
        DominionScene:Fill(mWho:Played, "Militia,Copper").
        DominionScene:Fill(mWho:Hand, "Rice").
        Turn:PlayTreasure(mWorld, 1).
        Assert:Equals(3, mWorld:Coins).
        Assert:Equals(2, mWorld:Buys).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RiceBrokerDrawsTwoForATreasureAndFiveForAnAction():
        PlayFirst("RiceBroker,Copper").
        Turn:Choose(mWorld, "1").
        Assert:Equals(2, mWho:Hand:Total).
        mWorld:Actions = 1.
        mWorld:Phase = TurnPhase:Acting.
        DominionScene:Fill(mWho:Deck, "Copper,Copper,Copper,Copper,Copper,Copper").
        PlayFirst("RiceBroker,Village").
        Turn:Choose(mWorld, "1").
        Assert:Equals(5, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RiceBrokerDrawsNothingForAVictoryCard():
        PlayFirst("RiceBroker,Estate").
        Turn:Choose(mWorld, "1").
        Assert:Equals(0, mWho:Hand:Total).
        Assert:Equals(1, mWorld:TrashPile:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EachAristocratInPlayGivesSomethingElse():
        PlayFirst("Aristocrat,Aristocrat,Aristocrat,Aristocrat").
        Assert:Equals(3, mWorld:Actions).
        Turn:PlayAction(mWorld, 1).
        Assert:Equals(5, mWho:Hand:Total).
        Turn:PlayAction(mWorld, mWho:Hand:FindCard(INTEGER(CardKind:Aristocrat))).
        Assert:Equals(3, mWorld:Coins).
        Turn:PlayAction(mWorld, mWho:Hand:FindCard(INTEGER(CardKind:Aristocrat))).
        Assert:Equals(4, mWorld:Buys).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BuyingACardThatCostsDebtNeedsNoCoinsAndLeavesTheDebt():
        mWorld:Phase = TurnPhase:Buying.
        Assert:IsTrue(Turn:CanBuy(mWorld, INTEGER(CardKind:Artist))).
        Turn:Buy(mWorld, INTEGER(CardKind:Artist)).
        Assert:Equals(8, mWho:Debt).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Artist))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheNewCardsAreInTheRisingSunSetAndHaveTheirPictures():
        Assert:IsTrue(CardInfo:SetOf(INTEGER(CardKind:Copper)) = CardSet:BasicSet).
        Assert:IsTrue(CardInfo:SetOf(INTEGER(CardKind:Adventurer)) = CardSet:ClassicSet).
        Assert:IsTrue(CardInfo:SetOf(INTEGER(CardKind:Litter)) = CardSet:RisingSunSet).
        Assert:IsTrue(CardPainter:PictureSprite(INTEGER(CardKind:Litter), FALSE) = DominionSprite:PicLitterTable).
        Assert:IsTrue(CardInfo:HasInstructions(INTEGER(CardKind:Rice))).
        Assert:Equals("Imp. Envoy", CardInfo:ShortTitle(INTEGER(CardKind:ImperialEnvoy))).
        Assert:Equals(99, DominionRules:AnyCost()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ComputerPlayersAnswerEveryNewQuestion():
        VAR BigMoneyBrain brain = NEW BigMoneyBrain("").
        PlayFirst("GoldMine").
        Assert:Equals("1", brain:Answer(mWorld)).
        Turn:Choose(mWorld, "2").
        mWorld:Phase = TurnPhase:Acting.
        mWorld:Actions = 1.
        PlayFirst("Change,Estate").
        Turn:Choose(mWorld, brain:Answer(mWorld)).
        Turn:Choose(mWorld, brain:Answer(mWorld)).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Gold))).
        mWho:Debt = 0.
        mWorld:Phase = TurnPhase:Acting.
        mWorld:Actions = 1.
        PlayFirst("RiceBroker,Estate,Copper").
        Assert:Equals("2", brain:Answer(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheComputersPlayAWholeGameWithTheNewCards():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(7)).
        VAR INTEGER moves.
        game:AddPlayer("P1", NEW SkilledBrain(90, game:World:Dice)).
        game:AddPlayer("P2", NEW SkilledBrain(55, game:World:Dice)).
        game:Begin("Litter,RootCellar,ImperialEnvoy,Craftsman,GoldMine,Change,Artist,Rice,RiceBroker,Aristocrat").
        DO WHILE game:Step() AND moves < 6000:
            moves = moves + 1.
        END.
        Assert:IsTrue(game:IsOver).
        game:Dispose().
    END METHOD.

END CLASS.
