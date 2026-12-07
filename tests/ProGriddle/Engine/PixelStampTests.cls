/* A pixel stamp: a picture worked out once as a list of coloured cells and copied onto a canvas when it is wanted. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.PixelStampTests:

    VAR PRIVATE Grid mGrid.
    VAR PRIVATE PixelCanvas mCanvas.

    @Setup.
    METHOD PUBLIC VOID BuildCanvas():
        mGrid = NEW Grid(NEW ArrayStore(20, 12, "view,kind,back")).
        mCanvas = NEW PixelCanvas(mGrid).
        mGrid:Store:FillLayer(mGrid:Store:LayerIndex("back"), 100).
        mCanvas:Restore().
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseCanvas():
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        mCanvas = ?.
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
        mGrid = ?.
    END METHOD.

    METHOD PRIVATE PixelStamp Stamp():
        VAR INTEGER[6] colours.
        /* 3 wide, 2 high: red, nothing, blue / nothing, green, white */
        colours[1] = 10. colours[2] = -1. colours[3] = 20.
        colours[4] = -1. colours[5] = 30. colours[6] = 40.
        RETURN NEW PixelStamp(3, 2, colours).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AStampOfABufferHoldsMoreThanAnArrayOfColoursCanAndDrawsLikeAnyOther():
        VAR PixelBuffer picture = NEW PixelBuffer(128, 176).
        VAR PixelStamp s.
        picture:SetPixel(0, 0, 11).
        picture:SetPixel(127, 175, 22).
        s = NEW PixelStamp(picture).
        picture:Dispose().
        Assert:Equals(128, s:Width).
        Assert:Equals(176, s:Height).
        Assert:Equals(2, s:Count).
        Assert:Equals(11, s:ColourAt(0, 0)).
        Assert:Equals(22, s:ColourAt(127, 175)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARunIsAStretchOfColouredPixelsAlongOneRow():
        VAR PixelStamp s = Stamp().
        /* red, nothing, blue / nothing, green, white: three runs */
        Assert:Equals(3, s:RunCount).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawRunsToGivesTheSameResultAsDrawToInABatch():
        VAR PixelStamp s = Stamp().
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER expected.
        VAR INTEGER[12] viaCells.
        s:DrawTo(mCanvas, 5, 4).
        DO y = 0 TO 11:
            viaCells[y + 1] = mCanvas:ColourAt(5 + y MODULO 3, 4 + INTEGER(TRUNCATE(y / 3, 0))).
        END.
        mCanvas:Restore().
        mCanvas:BeginBatch().
        s:DrawRunsTo(mCanvas, 5, 4).
        mCanvas:EndBatch().
        DO y = 0 TO 11:
            expected = mCanvas:ColourAt(5 + y MODULO 3, 4 + INTEGER(TRUNCATE(y / 3, 0))).
            Assert:Equals(viaCells[y + 1], expected).
        END.
        Assert:Equals(10, mCanvas:ColourAt(5, 4)).
        Assert:Equals(100, mCanvas:ColourAt(6, 4)).
        Assert:Equals(40, mCanvas:ColourAt(7, 5)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawFastToGivesTheSameResultAsDrawToForLongRunsAndForShortOnes():
        VAR PixelBuffer longRuns = NEW PixelBuffer(20, 3).
        VAR PixelBuffer shortRuns = NEW PixelBuffer(6, 2).
        VAR PixelStamp solid.
        VAR PixelStamp checker.
        VAR INTEGER x.
        VAR INTEGER y.
        longRuns:Fill(9).
        longRuns:SetPixel(3, 1, -1).
        shortRuns:SetPixel(0, 0, 5).
        shortRuns:SetPixel(2, 0, 5).
        shortRuns:SetPixel(1, 1, 6).
        solid = longRuns:ToStamp().
        checker = shortRuns:ToStamp().
        longRuns:Dispose().
        shortRuns:Dispose().
        mCanvas:BeginBatch().
        solid:DrawFastTo(mCanvas, 0, 0).
        checker:DrawFastTo(mCanvas, 0, 6).
        mCanvas:EndBatch().
        DO x = 0 TO 19:
            DO y = 0 TO 2:
                IF x < 20 AND x < mCanvas:Width THEN
                    Assert:Equals((IF solid:ColourAt(x, y) >= 0 THEN solid:ColourAt(x, y) ELSE 100), mCanvas:ColourAt(x, y)).
            END.
        END.
        Assert:Equals(5, mCanvas:ColourAt(0, 6)).
        Assert:Equals(100, mCanvas:ColourAt(1, 6)).
        Assert:Equals(6, mCanvas:ColourAt(1, 7)).
        solid:Dispose().
        checker:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AStampOfNoBufferIsRefused():
        VAR LOGICAL refused.
        VAR PixelBuffer noPicture.
        VAR PixelStamp made.
        DO ON ERROR UNDO, THROW:
            made = NEW PixelStamp(noPicture).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AStampOfABufferDrawsItsColouredPixelsOntoACanvas():
        VAR PixelBuffer picture = NEW PixelBuffer(3, 2).
        VAR PixelStamp s.
        picture:SetPixel(0, 0, 10).
        picture:SetPixel(2, 1, 40).
        s = picture:ToStamp().
        picture:Dispose().
        s:DrawTo(mCanvas, 5, 4).
        Assert:Equals(10, mCanvas:ColourAt(5, 4)).
        Assert:Equals(100, mCanvas:ColourAt(6, 4)).
        Assert:Equals(40, mCanvas:ColourAt(7, 5)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AStampKnowsItsSizeItsCountAndEachPixel():
        VAR PixelStamp s.
        s = Stamp().
        Assert:Equals(3, s:Width).
        Assert:Equals(2, s:Height).
        Assert:Equals(4, s:Count).
        Assert:Equals(10, s:ColourAt(0, 0)).
        Assert:Equals(-1, s:ColourAt(1, 0)).
        Assert:Equals(40, s:ColourAt(2, 1)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawToCopiesTheColouredPixelsAndLeavesTheRestAlone():
        VAR PixelStamp s.
        s = Stamp().
        s:DrawTo(mCanvas, 5, 4).
        Assert:Equals(10, mCanvas:ColourAt(5, 4)).
        Assert:Equals(100, mCanvas:ColourAt(6, 4)).
        Assert:Equals(20, mCanvas:ColourAt(7, 4)).
        Assert:Equals(100, mCanvas:ColourAt(5, 5)).
        Assert:Equals(30, mCanvas:ColourAt(6, 5)).
        Assert:Equals(40, mCanvas:ColourAt(7, 5)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawToWorksInABatchAndClipsAtTheEdges():
        VAR PixelStamp s.
        s = Stamp().
        mCanvas:BeginBatch().
        s:DrawTo(mCanvas, 0, 0).
        s:DrawTo(mCanvas, 18, 11).
        mCanvas:EndBatch().
        Assert:Equals(10, mCanvas:ColourAt(0, 0)).
        Assert:Equals(10, mCanvas:ColourAt(18, 11)).
        /* the stamp at the corner has a gap at its second pixel, and the rest is off the canvas */
        Assert:Equals(100, mCanvas:ColourAt(19, 11)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ADisposedStampCannotBeDrawnAndDisposeCanBeRepeated():
        VAR PixelStamp s.
        VAR INTEGER thrown.
        s = Stamp().
        s:Dispose().
        s:Dispose().
        DO ON ERROR UNDO, THROW:
            s:DrawTo(mCanvas, 0, 0).
            CATCH e1 AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        Assert:Equals(1, thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AStampRefusesASizeThatDoesNotMatchItsColours():
        VAR INTEGER[3] colours.
        VAR INTEGER thrown.
        DO ON ERROR UNDO, THROW:
            NEW PixelStamp(2, 2, colours).
            CATCH e1 AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW PixelStamp(0, 1, colours).
            CATCH e2 AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        Assert:Equals(2, thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawBackToPutsTheStampIntoTheBackgroundWhereItStaysAfterARestore():
        VAR PixelStamp s.
        s = Stamp().
        s:DrawBackTo(mCanvas, 4, 3).
        Assert:Equals(100, mCanvas:ColourAt(4, 3)).
        mCanvas:Restore().
        Assert:Equals(10, mCanvas:ColourAt(4, 3)).
        Assert:Equals(100, mCanvas:ColourAt(5, 3)).
        Assert:Equals(30, mCanvas:ColourAt(5, 4)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TintToMovesTheCellsUnderTheStampTowardsAColourAndLeavesTheRest():
        VAR PixelStamp s.
        s = Stamp().
        mCanvas:FillRect(0, 0, 20, 12, 0, 0xC8C8C8).
        s:TintTo(mCanvas, 2, 2, 0x000000, 50).
        Assert:Equals(0x646464, mCanvas:ColourAt(2, 2)).
        Assert:Equals(0xC8C8C8, mCanvas:ColourAt(3, 2)).
        Assert:Equals(0x646464, mCanvas:ColourAt(4, 2)).
        Assert:Equals(0x646464, mCanvas:ColourAt(3, 3)).
        Assert:Equals(0xC8C8C8, mCanvas:ColourAt(10, 10)).
        s:Dispose().
    END METHOD.

END CLASS.