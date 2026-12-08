/* The turn: phases, playing actions and treasure, what a played card does, buying, the cleanup, the end of the game, and answering a question. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.TurnTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(2).
    END METHOD.

    METHOD PRIVATE LOGICAL Refused(INPUT pcWhat AS CHARACTER):
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            CASE pcWhat:
                WHEN "playestate" THEN Turn:PlayAction(mWorld, 1).
                WHEN "playsmithy" THEN Turn:PlayAction(mWorld, 1).
                WHEN "treasure" THEN Turn:PlayTreasure(mWorld, 1).
                WHEN "buy" THEN Turn:Buy(mWorld, INTEGER(CardKind:Gold)).
                WHEN "endturn" THEN Turn:EndTurn(mWorld).
                WHEN "endactions" THEN Turn:EndActions(mWorld).
                WHEN "choose" THEN Turn:Choose(mWorld, "1").
                WHEN "badchoose" THEN Turn:Choose(mWorld, "9").
            END CASE.
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        RETURN refused.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BeginGivesOneActionOneBuyAndNoCoinsAndCountsTheTurn():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Smithy,Copper").
        mWorld:Coins = 9.
        Turn:Begin(mWorld).
        Assert:Equals(1, mWorld:Actions).
        Assert:Equals(1, mWorld:Buys).
        Assert:Equals(0, mWorld:Coins).
        Assert:Equals(1, mWorld:PlayerAt(1):Turns).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Acting).
        Assert:IsTrue(INDEX(mWorld:GameLog:LineAt(1), "P1") > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HasActionToPlayLooksForAnActionCard():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Estate").
        Assert:IsFalse(Turn:HasActionToPlay(mWorld)).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Village").
        Assert:IsTrue(Turn:HasActionToPlay(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithNoActionCardInHandTheTurnGoesStraightToBuying():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Estate").
        Turn:Begin(mWorld).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Buying).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SettleMovesOnToBuyingWhenNoActionsAreLeftButNotWhileAQuestionWaits():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Smithy").
        mWorld:Actions = 0.
        mWorld:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Turn:Settle(mWorld).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Acting).
        mWorld:ClearAsk().
        Turn:Settle(mWorld).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Buying).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayActionSpendsAnActionMovesTheCardToPlayedAndDoesWhatItSays():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Smithy").
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Copper,Copper,Silver,Gold").
        Turn:PlayAction(mWorld, 1).
        Assert:Equals(0, mWorld:Actions).
        Assert:Equals(1, mWorld:PlayerAt(1):Played:Total).
        Assert:Equals(3, mWorld:PlayerAt(1):Hand:Total).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Buying).
        Assert:IsTrue(INDEX(mWorld:GameLog:LineAt(1), "Smithy") > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayActionRefusesANonActionCardAndNoActionsAndTheBuyPhase():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Estate").
        Assert:IsTrue(Refused("playestate")).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Smithy").
        mWorld:Actions = 0.
        Assert:IsTrue(Refused("playsmithy")).
        mWorld:Actions = 1.
        mWorld:Phase = TurnPhase:Buying.
        Assert:IsTrue(Refused("playsmithy")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EndActionsMovesToTheBuyPhase():
        Turn:EndActions(mWorld).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Buying).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayTreasureAddsItsCoinsAndEndsTheActionPhase():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Gold,Smithy").
        Turn:PlayTreasure(mWorld, 1).
        Assert:Equals(3, mWorld:Coins).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Buying).
        Assert:Equals(1, mWorld:PlayerAt(1):Played:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayTreasureRefusesAnythingThatIsNotATreasure():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Estate").
        Assert:IsTrue(Refused("treasure")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayAllTreasuresPlaysEveryTreasureAndReturnsTheCoins():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Estate,Silver,Gold,Copper").
        Assert:Equals(7, Turn:PlayAllTreasures(mWorld)).
        Assert:Equals(7, mWorld:Coins).
        Assert:Equals(1, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(4, mWorld:PlayerAt(1):Played:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CanBuyNeedsABuyAPileAndTheCoins():
        mWorld:Coins = 3.
        Assert:IsTrue(Turn:CanBuy(mWorld, INTEGER(CardKind:Silver))).
        Assert:IsFalse(Turn:CanBuy(mWorld, INTEGER(CardKind:Smithy))).
        mWorld:Buys = 0.
        Assert:IsFalse(Turn:CanBuy(mWorld, INTEGER(CardKind:Silver))).
        mWorld:Buys = 1.
        mWorld:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:IsFalse(Turn:CanBuy(mWorld, INTEGER(CardKind:Silver))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BuySpendsTheCoinsAndABuyAndGivesTheCardToTheDiscardPile():
        mWorld:Coins = 7.
        Turn:Buy(mWorld, INTEGER(CardKind:Silver)).
        Assert:Equals(4, mWorld:Coins).
        Assert:Equals(0, mWorld:Buys).
        Assert:Equals(39, mWorld:PileCount(INTEGER(CardKind:Silver))).
        Assert:Equals(INTEGER(CardKind:Silver), mWorld:PlayerAt(1):Discard:CardAt(1)).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Buying).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BuyRefusesTooFewCoinsNoBuysAndAnEmptyPile():
        mWorld:Coins = 5.
        Assert:IsTrue(Refused("buy")).
        mWorld:Coins = 9.
        mWorld:Buys = 0.
        Assert:IsTrue(Refused("buy")).
        mWorld:Buys = 1.
        mWorld:Coins = 20.
        DO WHILE mWorld:PileCount(INTEGER(CardKind:Gold)) > 0:
            mWorld:GainCard(1, INTEGER(CardKind:Gold)).
        END.
        Assert:IsTrue(Refused("buy")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGameEndsWhenTheProvincePileIsEmpty():
        Assert:IsFalse(Turn:GameEnded(mWorld)).
        DO WHILE mWorld:PileCount(INTEGER(CardKind:Province)) > 0:
            mWorld:GainCard(1, INTEGER(CardKind:Province)).
        END.
        Assert:IsTrue(Turn:GameEnded(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGameEndsWhenThreePilesAreEmpty():
        VAR INTEGER i.
        DO i = 1 TO 10:
            mWorld:GainCard(1, INTEGER(CardKind:Cellar)).
            mWorld:GainCard(1, INTEGER(CardKind:Moat)).
        END.
        Assert:IsFalse(Turn:GameEnded(mWorld)).
        DO i = 1 TO 10:
            mWorld:GainCard(1, INTEGER(CardKind:Village)).
        END.
        Assert:IsTrue(Turn:GameEnded(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EndTurnDiscardsEverythingDrawsFiveAndPassesToTheNextPlayer():
        VAR INTEGER i.
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper,Copper").
        DominionScene:Fill(mWorld:PlayerAt(1):Played, "Gold").
        DO i = 1 TO 7:
            mWorld:PlayerAt(1):Deck:AddCard(INTEGER(CardKind:Copper)).
        END.
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Estate").
        Turn:EndTurn(mWorld).
        Assert:Equals(5, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(3, mWorld:PlayerAt(1):Discard:Total).
        Assert:Equals(0, mWorld:PlayerAt(1):Played:Total).
        Assert:Equals(2, mWorld:ActiveSeat).
        Assert:Equals(1, mWorld:PlayerAt(2):Turns).
        Assert:Equals(1, mWorld:Actions).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EndTurnWrapsFromTheLastSeatToTheFirst():
        mWorld:ActiveSeat = 2.
        Turn:EndTurn(mWorld).
        Assert:Equals(1, mWorld:ActiveSeat).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EndTurnEndsTheGameWhenTheEndConditionHolds():
        DO WHILE mWorld:PileCount(INTEGER(CardKind:Province)) > 0:
            mWorld:GainCard(1, INTEGER(CardKind:Province)).
        END.
        Turn:EndTurn(mWorld).
        Assert:IsTrue(mWorld:GameOver).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Finished).
        Assert:IsTrue(Refused("endturn")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NoMoveIsAllowedWhileAQuestionWaits():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Copper").
        mWorld:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:IsTrue(Refused("endturn")).
        Assert:IsTrue(Refused("treasure")).
        Assert:IsTrue(Refused("endactions")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChooseNeedsAQuestionAndRefusesABadAnswerAndKeepsTheQuestion():
        Assert:IsTrue(Refused("choose")).
        mWorld:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:IsTrue(Refused("badchoose")).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChooseHandsTheAnswerToTheCardThatAskedAndClearsTheQuestion():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Cellar,Estate,Copper").
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold").
        Turn:PlayAction(mWorld, 1).
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Turn:Choose(mWorld, "1").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(1, mWorld:PlayerAt(1):Discard:Total).
        Assert:Equals(INTEGER(CardKind:Gold), mWorld:PlayerAt(1):Hand:CardAt(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PerformRunsAnActionsInstructionsWithoutSpendingAnAction():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Copper,Copper,Copper").
        mWorld:Actions = 1.
        Turn:Perform(mWorld, INTEGER(CardKind:Smithy)).
        Assert:Equals(3, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(1, mWorld:Actions).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PerformGivesATreasuresCoins():
        mWorld:Coins = 1.
        Turn:Perform(mWorld, INTEGER(CardKind:Silver)).
        Assert:Equals(3, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NothingCanBeBoughtWhileInDebt():
        mWorld:Phase = TurnPhase:Buying.
        mWorld:Coins = 8.
        mWorld:PlayerAt(1):Debt = 1.
        Assert:IsFalse(Turn:CanBuy(mWorld, INTEGER(CardKind:Gold))).
        Assert:IsTrue(Refused("buy")).
        Assert:Equals(8, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PayingDebtSpendsACoinForEachAsFarAsTheCoinsGo():
        mWorld:Coins = 3.
        mWorld:PlayerAt(1):Debt = 5.
        Assert:Equals(3, Turn:PayDebt(mWorld)).
        Assert:Equals(0, mWorld:Coins).
        Assert:Equals(2, mWorld:PlayerAt(1):Debt).
        Assert:Equals(1, mWorld:Buys).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PayingDebtLeavesTheCoinsThatAreNotOwedAndTheActionPhase():
        mWorld:Coins = 6.
        mWorld:PlayerAt(1):Debt = 2.
        Assert:Equals(2, Turn:PayDebt(mWorld)).
        Assert:Equals(4, mWorld:Coins).
        Assert:Equals(0, mWorld:PlayerAt(1):Debt).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Acting).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PayingWithNoDebtDoesNothing():
        mWorld:Coins = 4.
        Assert:Equals(0, Turn:PayDebt(mWorld)).
        Assert:Equals(4, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DebtStaysAfterTheTurnEnds():
        mWorld:PlayerAt(1):Debt = 4.
        Turn:EndTurn(mWorld).
        Assert:Equals(4, mWorld:PlayerAt(1):Debt).
    END METHOD.

END CLASS.
