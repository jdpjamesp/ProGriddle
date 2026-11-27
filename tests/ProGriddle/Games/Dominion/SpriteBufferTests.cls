/* Sprites of the design as buffers of real colours: tones from a row, fixed colours from the palette, and nothing for a dot. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SpriteBufferTests:

    @Test.
    METHOD PUBLIC VOID HexValueReadsSixHexDigitsAsOneNumber():
        Assert:Equals(INTEGER(0x2A1A1C), SpriteBuffer:HexValue("2A1A1C")).
        Assert:Equals(INTEGER(0xFFFFFF), SpriteBuffer:HexValue("ffffff")).
        Assert:Equals(0, SpriteBuffer:HexValue("000000")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HexValueRefusesAnythingElse():
        VAR LOGICAL shortText.
        VAR LOGICAL notHex.
        DO ON ERROR UNDO, THROW:
            SpriteBuffer:HexValue("2A1A1").
            CATCH e AS GridException:
                shortText = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            SpriteBuffer:HexValue("2A1A1G").
            CATCH e AS GridException:
                notHex = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(shortText).
        Assert:IsTrue(notHex).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASpriteWithOnlyFixedColoursNeedsNoRow():
        VAR PixelBuffer made = SpriteBuffer:Build(DominionSprite:IconCoin, ?).
        Assert:Equals(7, made:Width).
        Assert:Equals(7, made:Height).
        Assert:Equals(-1, made:ColourAt(0, 0)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), made:ColourAt(2, 0)).
        Assert:Equals(DominionLook:Colour(DominionTint:Paper), made:ColourAt(2, 1)).
        made:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TonesTakeTheColoursOfTheRowGiven():
        VAR PixelBuffer treasure = SpriteBuffer:Build(DominionSprite:FrameTreasureTable, DominionRow:Treasure).
        VAR PixelBuffer curse = SpriteBuffer:Build(DominionSprite:FrameTreasureTable, DominionRow:Curse).
        Assert:Equals(DominionLook:Tone(DominionRow:Treasure, 2), treasure:ColourAt(28, 1)).
        Assert:Equals(DominionLook:Tone(DominionRow:Curse, 2), curse:ColourAt(28, 1)).
        treasure:Dispose().
        curse:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASpriteWithTonesAndNoRowIsRefused():
        VAR LOGICAL refused.
        VAR PixelBuffer made.
        DO ON ERROR UNDO, THROW:
            made = SpriteBuffer:Build(DominionSprite:FrameTreasureTable, ?).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PutDrawsASpriteOntoABufferAndLeavesTheEmptyCellsAlone():
        VAR PixelBuffer target = NEW PixelBuffer(20, 20).
        target:Fill(77).
        SpriteBuffer:Put(target, DominionSprite:IconCoin, ?, 5, 6).
        Assert:Equals(77, target:ColourAt(5, 6)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), target:ColourAt(7, 6)).
        Assert:Equals(77, target:ColourAt(0, 0)).
        target:Dispose().
    END METHOD.

END CLASS.
