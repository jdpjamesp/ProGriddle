/* The animations: what the rules did becomes timed moves over the table, cards on their way are not shown where they are going, a new hand is
   dealt before the view moves on, a refused click shakes, the title deals and the end screen rains confetti. All of it runs on the game's
   clock, so a test moves time with Tick and draws with Render. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionEffectsTests:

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

    /* Draws, lets everything arrive, and draws again. */
    METHOD PRIVATE VOID Settle():
        mPainter:Render(mRenderer:LastGrid, mGame).
        After(2000).
    END METHOD.

    METHOD PRIVATE INTEGER Playing(INPUT poEffect AS DominionEffect):
        RETURN mPainter:Effects:Playing(poEffect).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANewGameDealsTheHandAndSaysWhoseTurnItIs():
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:IsTrue(mPainter:Effects:Busy()).
        Assert:Equals(5, Playing(DominionEffect:DrawFlight)).
        Assert:Equals(1, Playing(DominionEffect:Banner)).
        Assert:Equals("h1,h2,h3,h4,h5", mUi:HiddenCards).
        After(2000).
        Assert:IsFalse(mPainter:Effects:Busy()).
        Assert:Equals("", mUi:HiddenCards).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlayedCardSlidesAndTheCardsItDrawsFly():
        Settle().
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Smithy,Copper").
        mGame:World:Phase = TurnPhase:Acting.
        Turn:PlayAction(mGame:World, 1).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(1, Playing(DominionEffect:Slide)).
        Assert:Equals(3, Playing(DominionEffect:DrawFlight)).
        Assert:IsTrue(LOOKUP("p1", mUi:HiddenCards) > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GainingTrashingShufflingAndAnEmptiedPileEachMove():
        VAR INTEGER i.
        VAR INTEGER estates.
        Settle().
        estates = mGame:World:PileCount(DominionScene:Card("Estate")).
        DO i = 1 TO estates:
            mGame:World:GainCard(1, DominionScene:Card("Estate")).
        END.
        mGame:World:TrashFromHand(1, 1).
        DominionScene:Fill(mGame:World:PlayerAt(1):Deck, "").
        mGame:World:DrawCards(1, 1).
        mPainter:Effects:Collect().
        Assert:Equals(estates, Playing(DominionEffect:GainFlight)).
        Assert:Equals(1, Playing(DominionEffect:PileOut)).
        Assert:Equals(1, Playing(DominionEffect:Crumble)).
        Assert:Equals(1, Playing(DominionEffect:Riffle)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARefusedThingShakes():
        VAR DominionInput clicks = NEW DominionInput(mGame, mUi).
        Settle().
        mUi:Cannot(DominionTarget:SupplyPile, DominionScene:Card("Province")).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(1, Playing(DominionEffect:Shake)).
        After(1000).
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Estate,Copper").
        mGame:World:Phase = TurnPhase:Buying.
        /* the hand just put there slides into place first */
        Settle().
        clicks:PrimaryAction(DominionLayout:HandCardX(1, 2) + 20, DominionLayout:HandY() + 40).
        Assert:Equals(2, mUi:Refusals).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals("h1", mUi:HiddenCards).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryMoveDrawsAtEveryMomentAndEndsOnAStillPicture():
        VAR INTEGER i.
        VAR INTEGER frames.
        Settle().
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Smithy,Copper,Estate").
        DominionScene:Fill(mGame:World:PlayerAt(1):Deck, "").
        DominionScene:Fill(mGame:World:PlayerAt(1):Discard, "Copper,Copper,Copper,Copper").
        mGame:World:Phase = TurnPhase:Acting.
        Turn:PlayAction(mGame:World, 1).
        mGame:World:GainCard(1, DominionScene:Card("Gold")).
        mGame:World:TrashFromHand(1, 1).
        mUi:Cannot(DominionTarget:HandCard, 1).
        mPainter:Render(mRenderer:LastGrid, mGame).
        frames = mPainter:FramesDrawn.
        DO i = 1 TO 10:
            After(40).
        END.
        Assert:Equals(frames + 10, mPainter:FramesDrawn).
        After(1000).
        Assert:IsFalse(mPainter:Effects:Busy()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ShortRunsTwiceAsFastAndOffNotAtAll():
        mUi:Choices:Animation = DominionAnimation:Short.
        mPainter:Render(mRenderer:LastGrid, mGame).
        After(450).
        Assert:IsFalse(mPainter:Effects:Busy()).
        mUi:Choices:Animation = DominionAnimation:Off.
        mGame:World:GainCard(1, DominionScene:Card("Silver")).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:IsFalse(mPainter:Effects:Busy()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheViewStaysWhileYourNewHandIsDealt():
        Settle().
        Turn:EndTurn(mGame:World).
        mUi:Follow(mGame).
        Assert:Equals(2, mUi:ViewedSeat).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(1, mUi:ViewedSeat).
        Assert:IsTrue(mGame:Held).
        After(800).
        Assert:Equals(2, mUi:ViewedSeat).
        Assert:IsFalse(mGame:Held).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTitleDealsAndTheEndScreenCelebratesForAWhile():
        VAR DominionFrontScreens front = NEW DominionFrontScreens(mPainter:Canvas, mPainter:Bank, NEW DominionWidgets(mPainter:Canvas, mPainter:Bank), mGame, mUi).
        mUi:NowMs = 1000.
        mUi:Mode = DominionMode:Title.
        Assert:Equals(1000, mUi:ModeSince).
        Assert:IsTrue(front:Animating()).
        mUi:NowMs = 1700.
        Assert:IsFalse(front:Animating()).
        mUi:Mode = DominionMode:End.
        mUi:NowMs = 4000.
        Assert:IsTrue(front:Animating()).
        mUi:NowMs = 4800.
        Assert:IsFalse(front:Animating()).
        mUi:Mode = DominionMode:Title.
        mUi:Choices:Animation = DominionAnimation:Off.
        Assert:IsFalse(front:Animating()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheScreenStateKeepsWhatWasRefusedAndWhatIsOnItsWay():
        VAR INTEGER before = mUi:Version.
        mUi:HiddenCards = "h2".
        Assert:Equals(before + 1, mUi:Version).
        mUi:Cannot(DominionTarget:SupplyPile, 3).
        Assert:Equals(1, mUi:Refusals).
        Assert:IsTrue(mUi:RefusedTarget = DominionTarget:SupplyPile).
        Assert:Equals(3, mUi:RefusedIndex).
        mUi:HoldView(2, 500).
        Assert:Equals(2, mUi:ViewedSeat).
        mUi:ForgetGame().
        Assert:Equals("", mUi:HiddenCards).
        Assert:Equals(1, mUi:ViewedSeat).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSetupScreenChoosesHowMuchToAnimate():
        VAR DominionInput clicks = NEW DominionInput(mGame, mUi).
        VAR DominionBox box = DominionPages:AnimationChip(3).
        Assert:IsTrue(mUi:Choices:Animation = DominionAnimation:Full).
        mUi:Mode = DominionMode:Setup.
        clicks:PrimaryAction(box:X + 5, box:Y + 5).
        Assert:IsTrue(mUi:Choices:Animation = DominionAnimation:Off).
    END METHOD.

END CLASS.
