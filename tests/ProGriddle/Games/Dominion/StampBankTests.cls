/* The stamp bank: pictures made once and kept, the card and words stamps with the sizes of the design, drawing onto a canvas, the idle
   warm up of the zoom cards, and freeing everything. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.StampBankTests:

    VAR PRIVATE StampBank mBank.
    VAR PRIVATE Grid mGrid.
    VAR PRIVATE PixelCanvas mCanvas.

    @Setup.
    METHOD PUBLIC VOID BuildBank():
        mBank = NEW StampBank().
        mGrid = NEW Grid(NEW ArrayStore(60, 30, "view,kind,back")).
        mCanvas = NEW PixelCanvas(mGrid).
        mGrid:Store:FillLayer(mGrid:Store:LayerIndex("back"), 100).
        mCanvas:Restore().
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseBank():
        IF VALID-OBJECT(mBank) THEN mBank:Dispose().
        mBank = ?.
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        mCanvas = ?.
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
        mGrid = ?.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASpriteStampIsMadeOnceAndKept():
        VAR PixelStamp one = mBank:SpriteStamp(DominionSprite:IconCoin, ?).
        VAR PixelStamp two = mBank:SpriteStamp(DominionSprite:IconCoin, ?).
        Assert:IsTrue(one = two).
        Assert:Equals(7, one:Width).
        Assert:Equals(1, mBank:Kept).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSameSpriteInAnotherToneRowIsAnotherStamp():
        VAR PixelStamp treasure = mBank:SpriteStamp(DominionSprite:Cost13, DominionRow:Treasure).
        VAR PixelStamp curse = mBank:SpriteStamp(DominionSprite:Cost13, DominionRow:Curse).
        Assert:IsFalse(treasure = curse).
        Assert:IsFalse(treasure:ColourAt(6, 6) = curse:ColourAt(6, 6)).
        Assert:Equals(2, mBank:Kept).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTableAndZoomStampsOfACardHaveTheSizesOfTheDesign():
        VAR PixelStamp tableCard = mBank:TableStamp(INTEGER(CardKind:Smithy)).
        VAR PixelStamp zoomCard = mBank:ZoomStamp(INTEGER(CardKind:Smithy)).
        Assert:Equals(56, tableCard:Width).
        Assert:Equals(80, tableCard:Height).
        Assert:Equals(128, zoomCard:Width).
        Assert:Equals(176, zoomCard:Height).
        Assert:IsTrue(tableCard = mBank:TableStamp(INTEGER(CardKind:Smithy))).
        Assert:IsTrue(zoomCard = mBank:ZoomStamp(INTEGER(CardKind:Smithy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABackStampComesInBothSizes():
        Assert:Equals(56, mBank:BackStamp(DominionRow:Seat1, FALSE):Width).
        Assert:Equals(176, mBank:BackStamp(DominionRow:Seat1, TRUE):Height).
        Assert:IsTrue(mBank:BackStamp(DominionRow:Seat1, FALSE) = mBank:BackStamp(DominionRow:Seat1, FALSE)).
        Assert:IsFalse(mBank:BackStamp(DominionRow:Seat1, FALSE) = mBank:BackStamp(DominionRow:Seat2, FALSE)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WarmMakesTheNextZoomCardThatIsNotMadeYet():
        Assert:IsFalse(mBank:HasZoom(0)).
        Assert:IsTrue(mBank:Warm()).
        Assert:IsTrue(mBank:HasZoom(0)).
        Assert:IsFalse(mBank:HasZoom(1)).
        mBank:ZoomStamp(1).
        Assert:IsTrue(mBank:Warm()).
        Assert:IsTrue(mBank:HasZoom(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASmallTextStampHasTheWidthOfTheTextAtItsScale():
        VAR PixelStamp words = mBank:TextStamp(FALSE, "HI", 5, 2).
        Assert:Equals(14, words:Width).
        Assert:Equals(10, words:Height).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABigTextStampHasTheWidthOfTheTextAtItsScale():
        VAR PixelStamp words = mBank:TextStamp(TRUE, "HI", 5, 1).
        Assert:Equals(11, words:Width).
        Assert:Equals(7, words:Height).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TextIsKeptByItsWordsFontScaleAndColourAndEmptyTextHasNoStamp():
        VAR PixelStamp one = mBank:TextStamp(TRUE, "HI", 5, 1).
        Assert:IsTrue(one = mBank:TextStamp(TRUE, "HI", 5, 1)).
        Assert:IsFalse(one = mBank:TextStamp(TRUE, "HI", 6, 1)).
        Assert:IsFalse(one = mBank:TextStamp(FALSE, "HI", 5, 1)).
        Assert:IsFalse(one = mBank:TextStamp(TRUE, "HI", 5, 2)).
        Assert:IsFalse(VALID-OBJECT(mBank:TextStamp(TRUE, "", 5, 1))).
        Assert:IsFalse(VALID-OBJECT(mBank:TextStamp(TRUE, ?, 5, 1))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawTextPutsTheTextOnTheCanvasInABatch():
        mCanvas:BeginBatch().
        mBank:DrawText(mCanvas, FALSE, "I", 2, 3, 5, 1).
        mBank:DrawText(mCanvas, TRUE, "", 0, 0, 5, 1).
        mCanvas:EndBatch().
        /* the small I is ### on its top row */
        Assert:Equals(5, mCanvas:ColourAt(2, 3)).
        Assert:Equals(5, mCanvas:ColourAt(4, 3)).
        Assert:Equals(100, mCanvas:ColourAt(1, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawTextCentredAndRightPlaceTheTextInTheSpanAndAgainstTheEdge():
        mCanvas:BeginBatch().
        mBank:DrawTextCentred(mCanvas, FALSE, "I", 10, 21, 0, 5, 1).
        mBank:DrawTextRight(mCanvas, FALSE, "I", 50, 10, 6, 1).
        mCanvas:EndBatch().
        Assert:Equals(5, mCanvas:ColourAt(19, 0)).
        Assert:Equals(5, mCanvas:ColourAt(21, 0)).
        Assert:Equals(100, mCanvas:ColourAt(18, 0)).
        Assert:Equals(6, mCanvas:ColourAt(47, 10)).
        Assert:Equals(6, mCanvas:ColourAt(49, 10)).
        Assert:Equals(100, mCanvas:ColourAt(50, 10)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawSpritePutsTheSpriteOnTheCanvasInABatch():
        mCanvas:BeginBatch().
        mBank:DrawSprite(mCanvas, DominionSprite:IconCoin, ?, 10, 10).
        mCanvas:EndBatch().
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), mCanvas:ColourAt(12, 10)).
        Assert:Equals(100, mCanvas:ColourAt(10, 10)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenTooManyStampsAreKeptTheTextOnesAreThrownAway():
        VAR INTEGER i.
        DO i = 1 TO 1520:
            mBank:TextStamp(FALSE, "T" + STRING(i), 5, 1).
        END.
        mBank:SpriteStamp(DominionSprite:IconCoin, ?).
        mBank:TextStamp(FALSE, "AGAIN", 5, 1).
        Assert:IsTrue(mBank:Kept < 1520).
        Assert:IsTrue(mBank:Kept >= 2).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DisposeFreesEverythingAndMayBeCalledTwice():
        mBank:SpriteStamp(DominionSprite:IconCoin, ?).
        mBank:TableStamp(INTEGER(CardKind:Gold)).
        mBank:Dispose().
        Assert:Equals(0, mBank:Kept).
        mBank:Dispose().
    END METHOD.

END CLASS.
