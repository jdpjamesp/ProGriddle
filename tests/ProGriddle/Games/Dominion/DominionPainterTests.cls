/* The painter: it needs a renderer, a game and a screen state, draws the desk and the table into a canvas of its own, hands it to the renderer, and frees what it owns. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionPainterTests:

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
        /* these tests are of the still picture; DominionEffectsTests has the moving one */
        mUi:Choices:Animation = DominionAnimation:Off.
        mRenderer = NEW DominionRecordingRenderer().
        mPainter = NEW DominionPainter(mRenderer, mGame, mUi).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleasePainter():
        IF VALID-OBJECT(mPainter) THEN mPainter:Dispose().
        mPainter = ?.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APainterNeedsARendererAGameAndAScreenState():
        VAR LOGICAL noRenderer.
        VAR LOGICAL noGame.
        VAR LOGICAL noUi.
        VAR DominionPainter made.
        VAR DominionGame absent.
        VAR DominionUi noScreen.
        VAR IGridRenderer noInner.
        DO ON ERROR UNDO, THROW:
            made = NEW DominionPainter(noInner, mGame, mUi).
            CATCH e AS GridException:
                noRenderer = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            made = NEW DominionPainter(mRenderer, absent, mUi).
            CATCH e AS GridException:
                noGame = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            made = NEW DominionPainter(mRenderer, mGame, noScreen).
            CATCH e AS GridException:
                noUi = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(noRenderer).
        Assert:IsTrue(noGame).
        Assert:IsTrue(noUi).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheCanvasIsTheSizeOfTheDesign():
        Assert:Equals(800, mPainter:Canvas:Width).
        Assert:Equals(480, mPainter:Canvas:Height).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PrepareCardsMakesEveryPileAndBackStampBeforeTheFirstFrame():
        /* 17 table cards and the backs of the supply and of two seats */
        Assert:Equals(20, mPainter:Bank:Kept).
        mPainter:PrepareCards().
        Assert:Equals(20, mPainter:Bank:Kept).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RenderDrawsTheDeskAndTheTableAndHandsTheGridToTheRenderer():
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(1, mRenderer:RenderCount).
        Assert:IsTrue(VALID-OBJECT(mRenderer:LastGrid)).
        Assert:Equals(DominionLook:Colour(DominionTint:DeskDark), mPainter:Canvas:ColourAt(300, 0)).
        /* seat 2's plate has its Ink border, and seat 1's turn has put the lit ring over its own */
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mPainter:Canvas:ColourAt(476, 52)).
        Assert:Equals(DominionLook:Tone(DominionRow:Lit, 3), mPainter:Canvas:ColourAt(476, 8)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryFrameStartsFromTheDeskSoNothingOfTheLastFrameIsLeftBehind():
        mUi:Hover(DominionTarget:SupplyPile, INTEGER(CardKind:Smithy)).
        mPainter:Render(mRenderer:LastGrid, mGame).
        mUi:Hover(DominionTarget:Nothing, 0).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(2, mRenderer:RenderCount).
        Assert:IsFalse(mPainter:Canvas:ColourAt(DominionLayout:KingdomX(6) - 1, DominionLayout:KingdomY(6) + 40) = DominionLook:Colour(DominionTint:Hover)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnUnchangedTableIsNeitherDrawnNorHandedOnAgain():
        mPainter:Render(mRenderer:LastGrid, mGame).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(1, mPainter:FramesDrawn).
        Assert:Equals(1, mRenderer:RenderCount).
        mUi:Hover(DominionTarget:SupplyPile, INTEGER(CardKind:Smithy)).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(2, mPainter:FramesDrawn).
        mGame:World:Coins = mGame:World:Coins + 1.
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(3, mPainter:FramesDrawn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheClockAloneRedrawsOnlyWhenTheLampTheZoomCardOrAMessageChanges():
        mUi:Hover(DominionTarget:SupplyPile, INTEGER(CardKind:Smithy)).
        mPainter:Render(mRenderer:LastGrid, mGame).
        mGame:Tick(100).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(1, mPainter:FramesDrawn).
        /* the zoom card comes after 250 ms */
        mGame:Tick(200).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(2, mPainter:FramesDrawn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AQuestionDimsTheTableBehindItsPanelAndTheDeskComesBackAfterwards():
        VAR INTEGER before.
        mPainter:Render(mRenderer:LastGrid, mGame).
        before = mPainter:Canvas:ColourAt(476, 52).
        mGame:World:Ask(ChoiceKind:PickFromHand, mGame:World:ActiveSeat, INTEGER(CardKind:Cellar), 1, 0, 5, 0, "x").
        mPainter:Render(mRenderer:LastGrid, mGame).
        /* an even pixel of the plate's border is under the checker, and the panel is there */
        Assert:Equals(DominionLook:Colour(DominionTint:DeskDark), mPainter:Canvas:ColourAt(476, 52)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mPainter:Canvas:ColourAt(148, 188)).
        mGame:World:ClearAsk().
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(before, mPainter:Canvas:ColourAt(476, 52)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheClockOfTheGameIsTheClockOfTheScreen():
        mGame:Tick(400).
        mPainter:Render(mRenderer:LastGrid, mGame).
        Assert:Equals(400, mUi:NowMs).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APainterOnlyDrawsADominionGameAndDisposeMayBeCalledTwice():
        VAR LOGICAL refused.
        VAR IGame other.
        DO ON ERROR UNDO, THROW:
            mPainter:Render(mRenderer:LastGrid, other).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        mPainter:Dispose().
        mPainter:Dispose().
    END METHOD.

END CLASS.
