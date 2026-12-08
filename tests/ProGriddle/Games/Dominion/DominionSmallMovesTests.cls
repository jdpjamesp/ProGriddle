/* The small animations: a Curse arrives in a puff, a counter that changes rolls to its new number, the hand closes up after a card leaves it,
   the zoom card comes in over two frames and a glint crosses the title now and then. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionSmallMovesTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionRecordingRenderer mRenderer.
    VAR PRIVATE DominionPainter mPainter.

    @Setup.
    METHOD PUBLIC VOID BuildPainter():
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mGame:AddPlayer("You", ?).
        mGame:AddPlayer("Bot", NEW BigMoneyBrain("")).
        mGame:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
        mUi = NEW DominionUi().
        mRenderer = NEW DominionRecordingRenderer().
        mPainter = NEW DominionPainter(mRenderer, mGame, mUi).
        mPainter:Render(mRenderer:LastGrid, mGame).
        After(2000).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleasePainter():
        IF VALID-OBJECT(mPainter) THEN mPainter:Dispose().
        mPainter = ?.
    END METHOD.

    METHOD PRIVATE VOID After(INPUT piMs AS INTEGER):
        mGame:Tick(piMs).
        mPainter:Render(mRenderer:LastGrid, mGame).
    END METHOD.

    METHOD PRIVATE VOID Draw():
        mPainter:Render(mRenderer:LastGrid, mGame).
    END METHOD.

    METHOD PRIVATE INTEGER Playing(INPUT poEffect AS DominionEffect):
        RETURN mPainter:Effects:Playing(poEffect).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACurseArrivesInAPuffAndAnythingElseSparkles():
        mGame:World:GainCard(1, DominionScene:Card("Curse")).
        mGame:World:GainCard(1, DominionScene:Card("Silver")).
        Draw().
        Assert:Equals(1, Playing(DominionEffect:CursePuff)).
        Assert:Equals(1, Playing(DominionEffect:GainFlight)).
        After(100).
        After(100).
        After(100).
        After(500).
        Assert:IsFalse(mPainter:Effects:Busy()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACounterThatChangesRolls():
        Assert:Equals(0, Playing(DominionEffect:CounterRoll)).
        mGame:World:Coins = mGame:World:Coins + 3.
        Draw().
        Assert:Equals(1, Playing(DominionEffect:CounterRoll)).
        After(40).
        After(40).
        mGame:World:Actions = 2.
        mGame:World:Buys = 2.
        Draw().
        Assert:Equals(3, Playing(DominionEffect:CounterRoll)).
        After(500).
        Assert:Equals(0, Playing(DominionEffect:CounterRoll)).
    END METHOD.

    /* a number that changes again while rolling takes the roll over */
    @Test.
    METHOD PUBLIC VOID ACounterHasOneRollAtATime():
        mGame:World:Coins = 1.
        Draw().
        mGame:World:Coins = 2.
        Draw().
        Assert:Equals(1, Playing(DominionEffect:CounterRoll)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHandClosesUpAfterACardLeavesIt():
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Estate,Copper,Silver").
        Draw().
        After(500).
        mGame:World:TrashFromHand(1, 1).
        Draw().
        Assert:Equals(2, Playing(DominionEffect:CloseUp)).
        Assert:IsTrue(LOOKUP("h1", mUi:HiddenCards) > 0).
        Assert:IsTrue(LOOKUP("h2", mUi:HiddenCards) > 0).
        After(60).
        After(200).
        Assert:Equals(0, Playing(DominionEffect:CloseUp)).
        Assert:Equals("", mUi:HiddenCards).
    END METHOD.

    /* a new hand is dealt from the deck, not slid across from the old one */
    @Test.
    METHOD PUBLIC VOID ANewHandDoesNotSlide():
        Turn:EndTurn(mGame:World).
        Draw().
        Assert:Equals(0, Playing(DominionEffect:CloseUp)).
        Assert:Equals(5, Playing(DominionEffect:DrawFlight)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithTheAnimationsOffNothingMoves():
        mUi:Choices:Animation = DominionAnimation:Off.
        mGame:World:Coins = 4.
        mGame:World:TrashFromHand(1, 1).
        mGame:World:GainCard(1, DominionScene:Card("Curse")).
        Draw().
        Assert:IsFalse(mPainter:Effects:Busy()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheZoomCardComesInOverTwoFrames():
        VAR INTEGER frames.
        mUi:Hover(DominionTarget:SupplyPile, DominionScene:Card("Smithy")).
        After(250).
        Assert:IsTrue(mUi:ZoomShows()).
        Assert:IsTrue(mUi:ZoomFading()).
        frames = mPainter:FramesDrawn.
        After(60).
        Assert:IsFalse(mUi:ZoomFading()).
        Assert:Equals(frames + 1, mPainter:FramesDrawn).
        mUi:Choices:Animation = DominionAnimation:Off.
        mUi:Hover(DominionTarget:SupplyPile, DominionScene:Card("Market")).
        After(250).
        Assert:IsFalse(mUi:ZoomFading()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTableSaysWhereACounterIsAndDrawsOneCardOfTheHandAnywhere():
        VAR DominionTable board = NEW DominionTable(mPainter:Canvas, mPainter:Bank, NEW DominionWidgets(mPainter:Canvas, mPainter:Bank), mGame, mUi).
        VAR INTEGER before.
        Assert:Equals(DominionLayout:StatusX() + 24, board:CounterX(1)).
        Assert:IsTrue(board:CounterX(2) > board:CounterX(1)).
        Assert:IsTrue(board:CounterX(3) > board:CounterX(2)).
        before = mPainter:Canvas:ColourAt(728, DominionLayout:HandY() + 40).
        board:DrawHandCard(1, 700).
        Assert:IsTrue(mPainter:Canvas:ColourAt(728, DominionLayout:HandY() + 40) <> before).
    END METHOD.

    /* once the cards are dealt, a glint of 400 ms crosses the title every 4 seconds */
    @Test.
    METHOD PUBLIC VOID TheTitleGlints():
        VAR DominionFrontScreens front = NEW DominionFrontScreens(mPainter:Canvas, mPainter:Bank, NEW DominionWidgets(mPainter:Canvas, mPainter:Bank), mGame, mUi).
        mUi:NowMs = 1000.
        mUi:Mode = DominionMode:Title.
        mUi:NowMs = 1700.
        Assert:Equals(-1, front:GlintAt()).
        mUi:NowMs = 5000.
        Assert:Equals(0, front:GlintAt()).
        mUi:NowMs = 5200.
        Assert:Equals(200, front:GlintAt()).
        Assert:IsTrue(front:Animating()).
        mUi:NowMs = 5400.
        Assert:Equals(-1, front:GlintAt()).
        Assert:IsFalse(front:Animating()).
        mUi:NowMs = 9100.
        Assert:Equals(100, front:GlintAt()).
        mUi:Choices:Animation = DominionAnimation:Off.
        Assert:Equals(-1, front:GlintAt()).
    END METHOD.

END CLASS.
