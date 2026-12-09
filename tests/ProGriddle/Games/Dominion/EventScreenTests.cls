/* The Events on the table: their landscape cards (table and zoom size), their places under the Prophecy strip, the pointer finding them,
   and how each is shown (lit when it can be bought, dear, grey under a question). */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.EventScreenTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionInput mClicks.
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
        mGame:World:AddEvent(EventKind:Amass).
        mGame:World:AddEvent(EventKind:Continue).
        mUi = NEW DominionUi().
        mUi:Choices:Animation = DominionAnimation:Off.
        mClicks = NEW DominionInput(mGame, mUi).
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

    @Test.
    METHOD PUBLIC VOID AnEventAtTableSizeIsALandscapeCardOf108By60():
        VAR PixelBuffer card = LandscapeCard:EventTable(EventKind:Gather).
        Assert:Equals(108, card:Width).
        Assert:Equals(60, card:Height).
        Assert:IsTrue(mBank:EventTableStamp(EventKind:Gather) = mBank:EventTableStamp(EventKind:Gather)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheZoomedEventIsTheSizeOfAZoomedLandscapeCardForAllTen():
        VAR PixelBuffer card.
        VAR INTEGER i.
        DO i = 1 TO 10:
            card = LandscapeCard:EventZoom(EventKind:GetEnum(i)).
            Assert:Equals(LandscapeCard:ZoomWidth(), card:Width).
            Assert:Equals(LandscapeCard:ZoomHeight(), card:Height).
            Assert:Equals(LandscapeCard:ZoomWidth(), mBank:EventZoomStamp(EventKind:GetEnum(i)):Width).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryGlanceIsTwoShortLines():
        VAR INTEGER i.
        VAR CHARACTER glance.
        DO i = 1 TO 10:
            glance = EventInfo:Glance(EventKind:GetEnum(i)).
            Assert:Equals(2, NUM-ENTRIES(glance, "|")).
            Assert:IsTrue(LENGTH(ENTRY(1, glance, "|")) <= 12).
            Assert:IsTrue(LENGTH(ENTRY(2, glance, "|")) <= 12).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheEventsSitUnderTheProphecyStripOrAtTheTopWithoutOne():
        VAR DominionBox under = DominionLayout:EventBox(2, TRUE).
        VAR DominionBox alone = DominionLayout:EventBox(1, FALSE).
        Assert:Equals(682, under:X).
        Assert:Equals(290, under:Y).
        Assert:Equals(570, alone:X).
        Assert:Equals(256, alone:Y).
        Assert:Equals(108, alone:Wide).
        Assert:Equals(60, alone:High).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HoveringAnEventTargetsItBySlot():
        mClicks:HoverAction(600, 270).
        Assert:IsTrue(mUi:HoverTarget = DominionTarget:Event).
        Assert:Equals(1, mUi:HoverIndex).
        mClicks:HoverAction(700, 270).
        Assert:Equals(2, mUi:HoverIndex).
        mClicks:HoverAction(10, 10).
        Assert:IsFalse(mUi:HoverTarget = DominionTarget:Event).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEventIsLitWhenItCanBeBoughtAndDearWhenItCannot():
        mGame:World:Phase = TurnPhase:Buying.
        mGame:World:Buys = 1.
        mGame:World:Coins = 2.
        Assert:Equals("afford", mTable:EventState(1)).
        Assert:Equals("afford", mTable:EventState(2)).
        mGame:World:Coins = 1.
        Assert:Equals("dear", mTable:EventState(1)).
        Assert:Equals("afford", mTable:EventState(2)).
        mGame:World:PlayerAt(1):Debt = 3.
        Assert:Equals("dear", mTable:EventState(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEventIsPlainInTheActionPhaseAndGreyUnderAQuestion():
        mGame:World:Phase = TurnPhase:Acting.
        Assert:Equals("normal", mTable:EventState(1)).
        mGame:World:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:EventAsk), 1, 1, 1, 2, "x").
        Assert:Equals("grey", mTable:EventState(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingAnAffordableEventBuysItAndAsksItsQuestion():
        mGame:World:Phase = TurnPhase:Buying.
        mGame:World:Buys = 1.
        mGame:World:Coins = 3.
        mClicks:PrimaryAction(600, 270).
        Assert:Equals(0, mGame:World:Buys).
        Assert:Equals(1, mGame:World:Coins).
        Assert:IsTrue(mGame:World:EventBought).
        Assert:IsTrue(VALID-OBJECT(mGame:World:Pending)).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingAnEventInTheActionPhaseIsRefused():
        mGame:World:Phase = TurnPhase:Acting.
        mGame:World:Buys = 1.
        mGame:World:Coins = 5.
        mClicks:PrimaryAction(600, 270).
        Assert:Equals(1, mGame:World:Buys).
        Assert:IsTrue(mUi:HintText BEGINS "END ACTIONS").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingAnEventYouCannotPayForSaysWhatItCosts():
        mGame:World:Phase = TurnPhase:Buying.
        mGame:World:Buys = 1.
        mGame:World:Coins = 1.
        mClicks:PrimaryAction(600, 270).
        Assert:Equals(1, mGame:World:Buys).
        Assert:Equals("AMASS COSTS 2, YOU HAVE 1", mUi:HintText).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingAnEventWithDebtOrNoBuyIsRefused():
        mGame:World:Phase = TurnPhase:Buying.
        mGame:World:Buys = 0.
        mGame:World:Coins = 5.
        mClicks:PrimaryAction(600, 270).
        Assert:Equals("YOU HAVE NO BUYS LEFT", mUi:HintText).
        mGame:World:Buys = 1.
        mGame:World:PlayerAt(1):Debt = 2.
        mClicks:PrimaryAction(600, 270).
        Assert:Equals("PAY OFF YOUR DEBT FIRST", mUi:HintText).
        Assert:Equals(1, mGame:World:Buys).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ContinueCannotBeBoughtTwiceInATurn():
        mGame:World:Phase = TurnPhase:Buying.
        mGame:World:Buys = 1.
        mGame:World:Coins = 0.
        mGame:World:ContinueUsed = TRUE.
        mGame:World:PlayerAt(1):Debt = 0.
        mClicks:PrimaryAction(700, 270).
        Assert:Equals("CONTINUE IS USED ONCE A TURN", mUi:HintText).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheButtonOfAnEventsHandQuestionSaysWhatItDoes():
        mGame:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:EventAsk), INTEGER(EventKind:Asceticism) * 10 + 1, 0, 2, 0, "x").
        mUi:Picks = "1,2".
        Assert:Equals("TRASH 2", DominionAsk:ConfirmLabel(mGame, mUi)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePracticeQuestionButtonNamesTheCardToPlayTwice():
        mGame:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:EventAsk), INTEGER(EventKind:Practice) * 10 + 1, 0, 1, 0, "x").
        mUi:Picks = "".
        Assert:Equals("PLAY IT TWICE", DominionAsk:ConfirmLabel(mGame, mUi)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTableDrawsWithEventsAndTheirZoom():
        mGame:World:Phase = TurnPhase:Buying.
        mGame:World:UseProphecy(ProphecyKind:GreatLeader, 3).
        mTable:DrawUpper().
        mUi:Hover(DominionTarget:Event, 1).
        mUi:ZoomNow().
        mTable:DrawZoom().
        Assert:IsTrue(mUi:ZoomShows()).
    END METHOD.

END CLASS.
