/* The generated art of Dominion: every sprite has the size the design gave it, its packed cells unpack to exactly that many, every fixed colour a sprite uses is in its palette, and a few known pixels are where the design put them. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionArtTests:

    @Test.
    METHOD PUBLIC VOID TheDesignHasTwoHundredAndSixtyTwoSprites():
        Assert:Equals(262, DominionArt:Count()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSizesOfTheCardFramesAndPicturesAreThoseOfTheDesign():
        Assert:Equals(56, DominionArt:Width(DominionSprite:FrameTreasureTable)).
        Assert:Equals(80, DominionArt:Height(DominionSprite:FrameTreasureTable)).
        Assert:Equals(128, DominionArt:Width(DominionSprite:FrameActionZoom)).
        Assert:Equals(176, DominionArt:Height(DominionSprite:FrameActionZoom)).
        Assert:Equals(48, DominionArt:Width(DominionSprite:PicSmithyTable)).
        Assert:Equals(28, DominionArt:Height(DominionSprite:PicSmithyTable)).
        Assert:Equals(112, DominionArt:Width(DominionSprite:PicSmithyZoom)).
        Assert:Equals(72, DominionArt:Height(DominionSprite:PicSmithyZoom)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheCursorsOriginIsTheFingerTip():
        Assert:Equals(2, DominionArt:OriginX(DominionSprite:Cursor1)).
        Assert:Equals(0, DominionArt:OriginY(DominionSprite:Cursor1)).
        Assert:Equals(2, DominionArt:OriginY(DominionSprite:Cursor2) + 1).
        Assert:Equals(0, DominionArt:OriginX(DominionSprite:FrameCurseTable)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EverySpriteUnpacksToExactlyItsWidthTimesHeightCells():
        VAR INTEGER i.
        VAR INTEGER firstRow.
        VAR INTEGER cellTotal.
        VAR DominionSprite sprite.
        /* a hundred rows at a time: the biggest sprites do not fit one CHARACTER */
        DO i = 0 TO DominionArt:Count() - 1:
            sprite = DominionSprite:GetEnum(i).
            cellTotal = 0.
            DO firstRow = 0 TO DominionArt:Height(sprite) - 1 BY 100:
                cellTotal = cellTotal + LENGTH(DominionArt:CellRows(sprite, firstRow, MINIMUM(DominionArt:Height(sprite) - firstRow, 100))).
            END.
            Assert:Equals(DominionArt:Width(sprite) * DominionArt:Height(sprite), cellTotal).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryFixedColourASpriteUsesIsInItsPalette():
        VAR INTEGER i.
        VAR INTEGER k.
        VAR INTEGER firstRow.
        VAR CHARACTER cells.
        VAR CHARACTER cell.
        VAR CHARACTER palette.
        VAR DominionSprite sprite.
        DO i = 0 TO DominionArt:Count() - 1:
            sprite = DominionSprite:GetEnum(i).
            palette = DominionArt:Palette(sprite).
            DO firstRow = 0 TO DominionArt:Height(sprite) - 1 BY 100:
                cells = DominionArt:CellRows(sprite, firstRow, MINIMUM(DominionArt:Height(sprite) - firstRow, 100)).
                DO k = 1 TO LENGTH(cells):
                    cell = SUBSTRING(cells, k, 1).
                    IF cell <> "." AND INDEX("12345", cell) = 0 THEN
                        IF INDEX(palette, cell + "=") = 0 THEN UNDO, THROW NEW GridException(STRING(sprite) + " uses " + cell + " with no colour").
                END.
            END.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheBiggestSpritesAreReadAndBuiltABandAtATime():
        VAR PixelBuffer made = SpriteBuffer:Build(DominionSprite:FrameEventLandZoom, DominionRow:Event).
        VAR CHARACTER top = DominionArt:CellRows(DominionSprite:FrameEventLandZoom, 0, 2).
        Assert:Equals(256, made:Width).
        Assert:Equals(136, made:Height).
        Assert:Equals(top, DominionArt:CellRows(DominionSprite:FrameEventLandZoom, 0, 1) + DominionArt:CellRows(DominionSprite:FrameEventLandZoom, 1, 1)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), made:ColourAt(128, 135)).
        made:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APictureNamesItsColoursFromThePicturePalette():
        Assert:IsTrue(INDEX(DominionArt:Palette(DominionSprite:PicCopperZoom), "A=2A1A1C") > 0).
        Assert:IsTrue(DominionArt:IsPicture(DominionSprite:PicCopperZoom)).
        Assert:IsFalse(DominionArt:IsPicture(DominionSprite:FrameTreasureZoom)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTreasureTableFrameHasItsRoundCornersAndTonesWhereTheDesignDrawsThem():
        VAR CHARACTER cells = DominionArt:Cells(DominionSprite:FrameTreasureTable).
        Assert:Equals(".", SUBSTRING(cells, 1, 1)).
        Assert:Equals(FILL("A", 54), SUBSTRING(cells, 2, 54)).
        Assert:Equals(".", SUBSTRING(cells, 56, 1)).
        Assert:Equals("A", SUBSTRING(cells, 57, 1)).
        Assert:Equals("2", SUBSTRING(cells, 58, 1)).
        Assert:Equals("4", SUBSTRING(cells, 111, 1)).
        Assert:Equals("A", SUBSTRING(cells, 112, 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnIconNamesItsThreeFixedColours():
        Assert:Equals("A=2A1A1C;B=F4E8CB;C=D9C9A3", DominionArt:Palette(DominionSprite:IconCoin)).
    END METHOD.

END CLASS.
