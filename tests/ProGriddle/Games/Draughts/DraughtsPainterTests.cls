USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

/* The painter draws on a canvas of its own, so these read pixels of that canvas. The player is Black, so the
   board is drawn with Black at the bottom. */
CLASS ProGriddle.Games.Draughts.DraughtsPainterTests:

    VAR PRIVATE DraughtsGame mGame.
    VAR PRIVATE FixedModel mModel.
    VAR PRIVATE DraughtsPainter mPainter.
    VAR PRIVATE CountingRenderer mSink.

    @Setup.
    METHOD PUBLIC VOID BuildPainter():
        mModel = NEW FixedModel(50).
        mGame = DraughtsFactory:Create(NEW ScriptedDraughtsOpponent("22-18"), mModel).
        mSink = NEW CountingRenderer().
        mPainter = NEW DraughtsPainter(mSink, mGame, mModel).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID DisposeAll():
        mPainter:Dispose().
        mGame:Dispose().
    END METHOD.

    /* the colour of the pixel offset from the top left of a board cell */
    METHOD PRIVATE INTEGER PixelOf(INPUT piCellX AS INTEGER, INPUT piCellY AS INTEGER, INPUT piDx AS INTEGER, INPUT piDy AS INTEGER):
        RETURN mPainter:Canvas:ColourAt(DraughtsLayout:BoardLeft() + piCellX * 36 + piDx, DraughtsLayout:BoardTop() + piCellY * 36 + piDy).
    END METHOD.

    METHOD PRIVATE INTEGER CellX(INPUT piSquare AS INTEGER):
        RETURN mGame:Grid:XOf(mGame:CellOfSquare(piSquare)).
    END METHOD.

    METHOD PRIVATE INTEGER CellY(INPUT piSquare AS INTEGER):
        RETURN mGame:Grid:YOf(mGame:CellOfSquare(piSquare)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheCanvasIsTheSizeOfTheLayout():
        Assert:Equals(DraughtsLayout:CanvasWidth(), mPainter:Canvas:Width).
        Assert:Equals(DraughtsLayout:CanvasHeight(), mPainter:Canvas:Height).
        Assert:Equals(DraughtsLayout:CanvasWidth(), mPainter:CanvasGrid:Width).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RenderHandsTheCanvasToTheWindowsRenderer():
        mPainter:Render(mGame:Grid, mGame).
        Assert:Equals(1, mSink:RenderCount).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheBoardHasLightAndDarkSquaresAndAPage():
        mPainter:Render(mGame:Grid, mGame).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:Page), mPainter:Canvas:ColourAt(2, 2)).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:LightSquare), PixelOf(0, 0, 30, 30)).
        /* cell 0, 4 is a light square too, and cell 1, 4 an empty dark one with its number in a corner */
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:DarkSquare), PixelOf(1, 4, 30, 30)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APieceIsDrawnOnItsSquareInItsOwnColour():
        mPainter:Render(mGame:Grid, mGame).
        /* black is at the bottom: square 11 is a black man, square 22 a white man */
        Assert:IsTrue(ColourMath:Red(PixelOf(CellX(11), CellY(11), 18, 18)) < 100).
        Assert:IsTrue(ColourMath:Red(PixelOf(CellX(22), CellY(22), 18, 18)) > 200).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:DarkSquare), PixelOf(CellX(11), CellY(11), 1, 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APickedPieceSitsOnGoldAndItsTargetsGetADot():
        mGame:ClickCell(CellX(11), CellY(11)).
        mPainter:Render(mGame:Grid, mGame).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:PickedSquare), PixelOf(CellX(11), CellY(11), 1, 1)).
        Assert:IsTrue(ColourMath:Red(PixelOf(CellX(15), CellY(15), 18, 18)) > ColourMath:Red(DraughtsLook:Colour(DraughtsTint:DarkSquare)) + 60).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:DarkSquare), PixelOf(CellX(15), CellY(15), 1, 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSquaresOfTheLastMoveAreTinted():
        mGame:PlayMove("11-15").
        mPainter:Render(mGame:Grid, mGame).
        /* the computer's 22-18 left square 22 empty and landed on 18 */
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:LastSquare), PixelOf(CellX(22), CellY(22), 30, 30)).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:LastSquare), PixelOf(CellX(18), CellY(18), 1, 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheFooterShowsTheComputersLevelAsABar():
        VAR INTEGER barY = DraughtsLayout:FooterTop() + 14 + 2.
        mPainter:Render(mGame:Grid, mGame).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:BarFill), mPainter:Canvas:ColourAt(DraughtsLayout:BoardLeft() + 10, barY)).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:BarTrack), mPainter:Canvas:ColourAt(DraughtsLayout:BoardLeft() + 200, barY)).
        mModel:Level = 100.
        mPainter:Render(mGame:Grid, mGame).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:BarFill), mPainter:Canvas:ColourAt(DraughtsLayout:BoardLeft() + 280, barY)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenTheGameIsOverTheBoardIsDimmedAndTheResultShown():
        VAR INTEGER before.
        mPainter:Render(mGame:Grid, mGame).
        before = PixelOf(0, 0, 30, 30).
        mGame:LoadPosition(DraughtsBoards:Build("30:3"), 1).
        mPainter:Render(mGame:Grid, mGame).
        Assert:IsTrue(PixelOf(0, 0, 3, 3) <> before).
        Assert:IsTrue(ColourMath:Red(PixelOf(0, 0, 3, 3)) < ColourMath:Red(before)).
        /* the plate in the middle of the board is not the board */
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:Plate), mPainter:Canvas:ColourAt(DraughtsLayout:BoardLeft() + 144, DraughtsLayout:BoardTop() + 144 - 20)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePainterOnlyDrawsADraughtsGame():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            mPainter:Render(mGame:Grid, ?).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSquareColoursAreNamed():
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:DarkSquare), DraughtsPainter:BackdropColour(0)).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:LastSquare), DraughtsPainter:BackdropColour(1)).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:PickedSquare), DraughtsPainter:BackdropColour(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThereIsNoSuchSquareColour():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            DraughtsPainter:BackdropColour(3).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DisposingTwiceIsSafe():
        mPainter:Dispose().
        mPainter:Dispose().
        mPainter = NEW DraughtsPainter(mSink, mGame, mModel).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePainterNeedsARendererAGameAndAModel():
        VAR INTEGER caught.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsPainter(?, mGame, mModel).
            CATCH e1 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsPainter(mSink, ?, mModel).
            CATCH e2 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsPainter(mSink, mGame, ?).
            CATCH e3 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        Assert:Equals(3, caught).
    END METHOD.

END CLASS.
