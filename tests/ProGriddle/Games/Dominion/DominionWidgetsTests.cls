/* The small parts of the screens: the colours of the design, the count badge, the card shadow, the lit ring and the dim. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionWidgetsTests:

    VAR PRIVATE Grid mGrid.
    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.

    @Setup.
    METHOD PUBLIC VOID BuildWidgets():
        mGrid = NEW Grid(NEW ArrayStore(100, 120, "view,kind,back")).
        mCanvas = NEW PixelCanvas(mGrid).
        mBank = NEW StampBank().
        mWidgets = NEW DominionWidgets(mCanvas, mBank).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseWidgets():
        IF VALID-OBJECT(mBank) THEN mBank:Dispose().
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheWidgetsNeedACanvasAndABank():
        VAR LOGICAL noCanvas.
        VAR LOGICAL noBank.
        VAR DominionWidgets made.
        VAR PixelCanvas absentCanvas.
        VAR StampBank absentBank.
        DO ON ERROR UNDO, THROW:
            made = NEW DominionWidgets(absentCanvas, mBank).
            CATCH e AS GridException:
                noCanvas = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            made = NEW DominionWidgets(mCanvas, absentBank).
            CATCH e AS GridException:
                noBank = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(noCanvas).
        Assert:IsTrue(noBank).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HueAndShadeAreTheColoursOfTheDesign():
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mWidgets:Hue(DominionTint:Ink)).
        Assert:Equals(DominionLook:Tone(DominionRow:Lit, 3), mWidgets:Shade(DominionRow:Lit, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABadgeEndsAtItsRightEdgeAndIsWiderForTwoDigits():
        mCanvas:BeginBatch().
        Assert:Equals(50, mWidgets:Badge(60, 10, 8, 2)).
        Assert:Equals(44, mWidgets:Badge(60, 40, 12, 2)).
        mCanvas:EndBatch().
        Assert:Equals(mWidgets:Hue(DominionTint:Ink), mCanvas:ColourAt(60, 10)).
        Assert:Equals(mWidgets:Hue(DominionTint:BadgeRim), mCanvas:ColourAt(51, 11)).
        Assert:Equals(mWidgets:Hue(DominionTint:Ink), mCanvas:ColourAt(44, 40)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheShadowLiesUnderAndRightOfTheCard():
        mCanvas:BeginBatch().
        mWidgets:Shadow(10, 10, 20, 30).
        mCanvas:EndBatch().
        Assert:Equals(mWidgets:Hue(DominionTint:DimShadow), mCanvas:ColourAt(12, 40)).
        Assert:Equals(mWidgets:Hue(DominionTint:DimShadow), mCanvas:ColourAt(30, 12)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGlowRingIsAWholeRingAndADottedOneOutsideIt():
        mCanvas:BeginBatch().
        mWidgets:GlowRing(10, 10, 20, 30).
        mCanvas:EndBatch().
        Assert:Equals(mWidgets:Hue(DominionTint:Glow), mCanvas:ColourAt(9, 20)).
        Assert:Equals(mWidgets:Hue(DominionTint:Glow), mCanvas:ColourAt(10, 9)).
        Assert:Equals(mWidgets:Hue(DominionTint:GlowDim), mCanvas:ColourAt(8, 20)).
        Assert:IsFalse(mCanvas:ColourAt(8, 21) = mWidgets:Hue(DominionTint:GlowDim)).
    END METHOD.

END CLASS.
