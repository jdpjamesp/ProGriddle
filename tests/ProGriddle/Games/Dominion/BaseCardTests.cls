/* The four cards of the base game that the Rising Sun kingdoms use: Artisan, Harbinger, Merchant and Poacher, their numbers, what they do, the
   Harbinger question (a card of the discard pile) and how the computer players answer it. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.BaseCardTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mWho.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        VAR INTEGER card.
        mWorld = DominionScene:Table(2).
        DO card = INTEGER(CardKind:Artisan) TO INTEGER(CardKind:Poacher):
            mWorld:AddPile(card, 10).
        END.
        mWho = mWorld:PlayerAt(1).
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
    METHOD PUBLIC VOID TheFourCardsAreKingdomCardsOfTheirOwnSetWithTheirCosts():
        Assert:IsTrue(CardInfo:IsKingdomCard(INTEGER(CardKind:Artisan))).
        Assert:IsTrue(CardInfo:IsKingdomCard(INTEGER(CardKind:Poacher))).
        Assert:IsTrue(CardInfo:SetOf(INTEGER(CardKind:Merchant)) = CardSet:BaseExtraSet).
        Assert:IsTrue(CardInfo:SetOf(INTEGER(CardKind:Daimyo)) = CardSet:RisingSunSet).
        Assert:Equals(6, CardInfo:Cost(INTEGER(CardKind:Artisan))).
        Assert:Equals(3, CardInfo:Cost(INTEGER(CardKind:Harbinger))).
        Assert:Equals(3, CardInfo:Cost(INTEGER(CardKind:Merchant))).
        Assert:Equals(4, CardInfo:Cost(INTEGER(CardKind:Poacher))).
        Assert:IsTrue(CardInfo:IsAction(INTEGER(CardKind:Harbinger))).
        Assert:IsTrue(LENGTH(CardInfo:RulesText(INTEGER(CardKind:Artisan))) > 0).
        Assert:IsTrue(LENGTH(CardInfo:Glance(INTEGER(CardKind:Poacher))) > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheClassicRandomKingdomNeverDealsThem():
        VAR DominionChoices choices = NEW DominionChoices().
        VAR INTEGER tries.
        VAR INTEGER place.
        VAR INTEGER card.
        DO tries = 1 TO 20:
            choices:ChooseKingdom(DominionKingdom:RandomTen, NEW SeededRandom(tries)).
            DO place = 1 TO 10:
                card = choices:KingdomCard(place).
                Assert:IsTrue(CardInfo:SetOf(card) = CardSet:ClassicSet).
            END.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ArtisanGainsToTheHandThenPutsACardOntoTheDeck():
        PlayFirst("Artisan,Estate,Copper").
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromSupply).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Gold)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Silver))).
        Assert:Equals(3, mWho:Hand:Total).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
        Turn:Choose(mWorld, "1").
        Assert:Equals(2, mWho:Hand:Total).
        Assert:Equals(INTEGER(CardKind:Estate), mWho:Deck:CardAt(mWho:Deck:Total)).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ArtisanWithAnEmptyHandAsksNothingMore():
        PlayFirst("Artisan").
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Silver))).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
        Assert:Equals(1, mWho:Hand:Total).
        Turn:Choose(mWorld, "1").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(0, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HarbingerDrawsGivesAnActionAndOffersTheDiscardPile():
        DominionScene:Fill(mWho:Discard, "Estate,Gold,Gold").
        PlayFirst("Harbinger").
        Assert:Equals(1, mWorld:Actions).
        Assert:Equals(1, mWho:Hand:Total).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromDiscard).
        Assert:IsTrue(Refuses(STRING(INTEGER(CardKind:Silver)))).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Gold))).
        Assert:Equals(INTEGER(CardKind:Gold), mWho:Deck:CardAt(mWho:Deck:Total)).
        Assert:Equals(2, mWho:Discard:Total).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Gold))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HarbingerMayPickNothingAndAsksNothingOfAnEmptyDiscardPile():
        DominionScene:Fill(mWho:Discard, "Estate").
        PlayFirst("Harbinger").
        Turn:Choose(mWorld, "").
        Assert:Equals(1, mWho:Discard:Total).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        mWorld:Actions = 1.
        mWorld:Phase = TurnPhase:Acting.
        DominionScene:Fill(mWho:Discard, "").
        PlayFirst("Harbinger").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    METHOD PRIVATE VOID PlaySilvers(INPUT pcHand AS CHARACTER):
        VAR INTEGER i.
        DominionScene:Fill(mWho:Hand, pcHand).
        DO i = mWho:Hand:Total TO 1 BY -1:
            IF CardInfo:IsTreasure(mWho:Hand:CardAt(i)) THEN Turn:PlayTreasure(mWorld, i).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheFirstSilverAfterAMerchantGivesACoinAndOnlyTheFirst():
        PlayFirst("Merchant").
        Assert:Equals(1, mWho:Hand:Total).
        Assert:Equals(1, mWorld:Actions).
        PlaySilvers("Silver,Silver").
        Assert:Equals(5, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryMerchantAddsACoinToTheFirstSilver():
        mWorld:Actions = 3.
        PlayFirst("Merchant").
        DominionScene:Fill(mWho:Hand, "Merchant").
        mWorld:Phase = TurnPhase:Acting.
        Turn:PlayAction(mWorld, 1).
        PlaySilvers("Silver").
        Assert:Equals(4, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMerchantPlayedAfterTheSilverGivesNothing():
        mWorld:Phase = TurnPhase:Acting.
        mWorld:Actions = 1.
        mWorld:SilversPlayed = 1.
        PlayFirst("Merchant").
        Assert:Equals(0, mWorld:MerchantBonus).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMerchantCountsStartAgainEachTurn():
        mWorld:SilversPlayed = 2.
        mWorld:MerchantBonus = 3.
        mWorld:ActiveSeat = 1.
        Turn:Begin(mWorld).
        Assert:Equals(0, mWorld:SilversPlayed).
        Assert:Equals(0, mWorld:MerchantBonus).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PoacherGivesCardActionAndCoinAndDiscardsNothingWithNoEmptyPile():
        PlayFirst("Poacher,Estate,Estate").
        Assert:Equals(1, mWorld:Actions).
        Assert:Equals(1, mWorld:Coins).
        Assert:Equals(3, mWho:Hand:Total).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PoacherDiscardsOneCardForEachEmptyPileOfTheChosenOnes():
        mWorld:AddPile(INTEGER(CardKind:Chapel), 0).
        PlayFirst("Poacher,Estate,Duchy,Copper").
        Assert:Equals(1, mWorld:EmptyPiles()).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
        Assert:Equals(1, mWorld:Pending:MaxPicks).
        Assert:IsTrue(Refuses("1,2")).
        Turn:Choose(mWorld, "1").
        Assert:Equals(3, mWho:Hand:Total).
        Assert:Equals(1, mWho:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PoacherDiscardsTheWholeHandWhenItHoldsNoMoreThanTheEmptyPiles():
        mWorld:AddPile(INTEGER(CardKind:Chapel), 0).
        mWorld:AddPile(INTEGER(CardKind:Library), 0).
        DominionScene:Fill(mWho:Deck, "").
        PlayFirst("Poacher,Estate").
        Assert:Equals(0, mWho:Hand:Total).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(1, mWho:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheComputerPutsTheBestDiscardOnItsDeckAndNothingWhenAllIsJunk():
        VAR BigMoneyBrain brain = NEW BigMoneyBrain("").
        DominionScene:Fill(mWho:Discard, "Estate,Copper,Gold,Curse").
        PlayFirst("Harbinger").
        Assert:Equals(STRING(INTEGER(CardKind:Gold)), brain:Answer(mWorld)).
        Turn:Choose(mWorld, brain:Answer(mWorld)).
        mWorld:Actions = 1.
        mWorld:Phase = TurnPhase:Acting.
        DominionScene:Fill(mWho:Discard, "Estate,Curse").
        PlayFirst("Harbinger").
        Assert:Equals("", brain:Answer(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheComputerPutsADeadActionBackWithAnArtisan():
        VAR BigMoneyBrain brain = NEW BigMoneyBrain("").
        PlayFirst("Artisan,Smithy,Gold").
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Silver))).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
        Assert:Equals("1", brain:Answer(mWorld)).
    END METHOD.

END CLASS.
