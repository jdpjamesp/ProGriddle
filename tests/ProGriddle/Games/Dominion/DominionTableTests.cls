/* The table screen: how piles and hand cards are shown in each situation, the words of the hint line, the log lines, the zoom card, and that the
   whole screen draws where the design puts it. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionTableTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE Grid mGrid.
    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionTable mTable.

    @Setup.
    METHOD PUBLIC VOID BuildTable():
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mGame:AddPlayer("You", ?).
        mGame:AddPlayer("Bot", NEW BigMoneyBrain("")).
        mGame:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
        mGame:World:ActiveSeat = 1.
        mGame:World:Phase = TurnPhase:Acting.
        mGame:World:Actions = 1.
        mGame:World:Buys = 1.
        mGame:World:Coins = 0.
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Smithy,Copper,Estate").
        mUi = NEW DominionUi().
        mGrid = NEW Grid(NEW ArrayStore(800, 480, "view,kind,back")).
        mCanvas = NEW PixelCanvas(mGrid).
        mBank = NEW StampBank().
        mWidgets = NEW DominionWidgets(mCanvas, mBank).
        mTable = NEW DominionTable(mCanvas, mBank, mWidgets, mGame, mUi).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseTable():
        IF VALID-OBJECT(mBank) THEN mBank:Dispose().
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
    END METHOD.

    METHOD PRIVATE INTEGER Smithy():
        RETURN INTEGER(CardKind:Smithy).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHumanIsSeatOneTheSeatRowsFollowTheSeatsAndTheHumansCardsAreOnShow():
        Assert:Equals(1, mTable:HumanSeat()).
        Assert:IsTrue(mTable:SeatRow(2) = DominionRow:Seat2).
        Assert:IsTrue(mTable:SeatRow(4) = DominionRow:Seat4).
        Assert:IsTrue(mTable:ViewingHuman()).
        mUi:ViewedSeat = 2.
        Assert:IsFalse(mTable:ViewingHuman()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHumanPlaysOnlyOnTheirTurnWithNoQuestionWaiting():
        Assert:IsTrue(mTable:HumanPlays()).
        mGame:World:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:IsFalse(mTable:HumanPlays()).
        mGame:World:ClearAsk().
        mGame:World:ActiveSeat = 2.
        Assert:IsFalse(mTable:HumanPlays()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMainButtonEndsThePhaseItIsIn():
        Assert:Equals("END ACTIONS", mTable:MainLabel()).
        mGame:World:Phase = TurnPhase:Buying.
        Assert:Equals("END BUYS", mTable:MainLabel()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APileIsNormalInTheActionPhaseAndHoverWhenThePointerIsOnIt():
        Assert:Equals("normal", mTable:PileState(Smithy())).
        mUi:Hover(DominionTarget:SupplyPile, Smithy()).
        Assert:Equals("hover", mTable:PileState(Smithy())).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID InTheBuyPhaseAPileIsLitWhenAffordableAndPadlockedWhenTooDear():
        mGame:World:Phase = TurnPhase:Buying.
        mGame:World:Coins = 4.
        Assert:Equals("afford", mTable:PileState(Smithy())).
        Assert:Equals("dear", mTable:PileState(INTEGER(CardKind:Market))).
        mGame:World:Buys = 0.
        Assert:Equals("dear", mTable:PileState(Smithy())).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEmptyPileIsEmptyWhateverElseIsGoingOn():
        VAR INTEGER i.
        DO i = 1 TO 10:
            mGame:World:GainCard(2, Smithy()).
        END.
        Assert:Equals("empty", mTable:PileState(Smithy())).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenAskedToGainACardThePilesThatQualifyAreLitAndTheRestAreGrey():
        mGame:World:Ask(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:Workshop), 1, 1, 1, 4, "x").
        Assert:Equals("afford", mTable:PileState(Smithy())).
        Assert:Equals("grey", mTable:PileState(INTEGER(CardKind:Market))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhileGainingTheMainButtonNamesThePileUnderThePointer():
        mGame:World:Ask(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:Workshop), 1, 1, 1, 4, "x").
        Assert:Equals("GAIN A CARD", mTable:MainLabel()).
        Assert:IsTrue(mTable:HoveredGain() = ?).
        mUi:Hover(DominionTarget:SupplyPile, Smithy()).
        Assert:Equals("GAIN SMITHY", mTable:MainLabel()).
        Assert:Equals(Smithy(), mTable:HoveredGain()).
        mUi:Hover(DominionTarget:SupplyPile, INTEGER(CardKind:Market)).
        Assert:Equals("GAIN A CARD", mTable:MainLabel()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheUpperTableAndYourAreaAndTheZoomCardCanBeDrawnOnTheirOwn():
        mCanvas:BeginBatch().
        mTable:DrawUpper().
        mCanvas:EndBatch().
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mCanvas:ColourAt(148, 196)).
        Assert:IsFalse(mCanvas:ColourAt(148 + 28, 392 - 4 + 1) = DominionLook:Tone(DominionRow:Action, 2)).
        mCanvas:BeginBatch().
        mTable:DrawYourArea().
        mTable:DrawZoom().
        mCanvas:EndBatch().
        Assert:Equals(DominionLook:Tone(DominionRow:Action, 2), mCanvas:ColourAt(148 + 28, 392 - 4 + 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheDialogsDrawTheirPanelAndTheirButtons():
        VAR DominionDialogs dialogs = NEW DominionDialogs(mCanvas, mBank, mWidgets, mGame, mUi).
        mGame:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Cellar), 1, 0, 3, 0, "x").
        mCanvas:BeginBatch().
        dialogs:Draw().
        mCanvas:EndBatch().
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mCanvas:ColourAt(148, 188)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mCanvas:ColourAt(296, 336)).
        mGame:World:ClearAsk().
        mGame:World:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Village), 1, 1, 1, 2, "x").
        mCanvas:BeginBatch().
        dialogs:Draw().
        mCanvas:EndBatch().
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mCanvas:ColourAt(200, 150)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mCanvas:ColourAt(220, 220)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID InTheActionPhaseActionCardsAreLitAndTheOthersDimmed():
        Assert:Equals("playable", mTable:HandState(1)).
        Assert:Equals("unplayable", mTable:HandState(2)).
        Assert:Equals("unplayable", mTable:HandState(3)).
        mGame:World:Actions = 0.
        Assert:Equals("unplayable", mTable:HandState(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID InTheBuyPhaseTreasuresAreLitAndTheOthersDimmed():
        mGame:World:Phase = TurnPhase:Buying.
        Assert:Equals("unplayable", mTable:HandState(1)).
        Assert:Equals("playable", mTable:HandState(2)).
        Assert:Equals("unplayable", mTable:HandState(3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OnAComputersTurnTheHumansCardsStayDownWithNoRingAndAPointerRaisesOneALittle():
        mGame:World:ActiveSeat = 2.
        Assert:Equals("normal", mTable:HandState(1)).
        mUi:Hover(DominionTarget:HandCard, 2).
        Assert:Equals("hover", mTable:HandState(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenAskedToPickCardsPickedOnesAreSelectedAndOnceTheLimitIsReachedTheRestAreGrey():
        mGame:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Remodel), 1, 1, 1, 0, "x").
        Assert:Equals("normal", mTable:HandState(1)).
        mUi:Picks = "2".
        Assert:Equals("selected", mTable:HandState(2)).
        Assert:Equals("grey", mTable:HandState(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHintLineSaysWhatTheHumanMayDoAtEachStage():
        Assert:Equals("PLAY AN ACTION CARD, OR END ACTIONS", mTable:HintLine()).
        mGame:World:Phase = TurnPhase:Buying.
        Assert:Equals("YOU MAY BUY CARDS", mTable:HintLine()).
        mGame:World:Buys = 0.
        Assert:IsTrue(INDEX(mTable:HintLine(), "NO BUYS") > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHintLineSaysWhatAComputerPlayerIsDoingAndWhoIsDeciding():
        mGame:World:ActiveSeat = 2.
        Assert:Equals("BOT IS PLAYING...", mTable:HintLine()).
        mGame:World:Phase = TurnPhase:Buying.
        Assert:Equals("BOT IS BUYING...", mTable:HintLine()).
        mGame:World:Ask(ChoiceKind:PickOption, 2, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:Equals("BOT IS DECIDING...", mTable:HintLine()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHintLineShowsAQuestionForTheHumanARefusalAndTheEndOfTheGame():
        mGame:World:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "REVEAL MOAT?").
        Assert:Equals("REVEAL MOAT?", mTable:HintLine()).
        mGame:World:ClearAsk().
        mUi:Say("WAIT", 1000).
        Assert:Equals("WAIT", mTable:HintLine()).
        mGame:World:GameOver = TRUE.
        Assert:Equals("THE GAME IS OVER", mTable:HintLine()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID LogLinesAreToldApartByWhatTheySayAndByWhoSaidThem():
        Assert:Equals("turn", mTable:LogKind("Bot starts turn 3")).
        Assert:Equals("gain", mTable:LogKind("Bot buys Gold")).
        Assert:Equals("gain", mTable:LogKind("Bot gains Silver")).
        Assert:Equals("attack", mTable:LogKind("Bot plays Militia")).
        Assert:Equals("plain", mTable:LogKind("Bot plays Smithy")).
        Assert:Equals(2, mTable:LogSeat("Bot buys Gold")).
        Assert:Equals(1, mTable:LogSeat("You start")).
        Assert:Equals(0, mTable:LogSeat("The game is over")).
        Assert:Equals("gain", mTable:LogKind("You buy Gold")).
        mGame:World:Say("You trashes Estate").
        Assert:Equals("You trash Estate", mGame:World:GameLog:LineAt(1)).
        mGame:World:Say("You starts turn 2").
        Assert:Equals("You start turn 2", mGame:World:GameLog:LineAt(1)).
        Assert:Equals("turn", mTable:LogKind(mGame:World:GameLog:LineAt(1))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheZoomCardIsOfTheCardUnderThePointerAfterAQuarterSecond():
        mUi:Hover(DominionTarget:SupplyPile, Smithy()).
        Assert:IsTrue(mTable:ZoomedCard() = ?).
        mUi:NowMs = 300.
        Assert:Equals(Smithy(), mTable:ZoomedCard()).
        mUi:Hover(DominionTarget:HandCard, 2).
        mUi:NowMs = 700.
        Assert:Equals(INTEGER(CardKind:Copper), mTable:ZoomedCard()).
        mUi:Hover(DominionTarget:Button, INTEGER(DominionButton:Main)).
        mUi:NowMs = 1500.
        Assert:IsTrue(mTable:ZoomedCard() = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheZoomCardOfAnEmptyTrashOrAnEmptyPlaceIsNothing():
        mUi:Hover(DominionTarget:Trash, 0).
        mUi:NowMs = 300.
        Assert:IsTrue(mTable:ZoomedCard() = ?).
        mUi:Hover(DominionTarget:HandCard, 9).
        mUi:NowMs = 700.
        Assert:IsTrue(mTable:ZoomedCard() = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheWholeScreenDrawsWithTheSupplyPlatesAndStatusBarWhereTheDesignPutsThem():
        mCanvas:BeginBatch().
        mTable:Draw().
        mCanvas:EndBatch().
        /* the Copper pile's top bevel, the plates' borders, the status bar's border and the first hand card (the Smithy, raised 4) */
        Assert:Equals(DominionLook:Tone(DominionRow:Treasure, 2), mCanvas:ColourAt(8 + 28, 16 + 1)).
        /* seat 2's plate has its Ink border, and seat 1's turn has put the lit ring over its own */
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mCanvas:ColourAt(476, 52)).
        Assert:Equals(DominionLook:Tone(DominionRow:Lit, 3), mCanvas:ColourAt(476, 8)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mCanvas:ColourAt(148, 196)).
        Assert:Equals(DominionLook:Tone(DominionRow:Action, 2), mCanvas:ColourAt(148 + 28, 392 - 4 + 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenViewingAnotherPlayerTheirHandIsFaceDownAndYourOwnIsNotShown():
        mUi:ViewedSeat = 2.
        mCanvas:BeginBatch().
        mTable:Draw().
        mCanvas:EndBatch().
        Assert:IsFalse(mCanvas:ColourAt(148 + 28, 392 - 4 + 1) = DominionLook:Tone(DominionRow:Action, 2)).
    END METHOD.

END CLASS.
