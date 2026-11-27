/* A pixel buffer: a full colour picture put together from layers, held in a MEMPTR so it can be as big as a card. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.PixelBufferTests:

    VAR PRIVATE PixelBuffer mBuffer.

    @Setup.
    METHOD PUBLIC VOID BuildBuffer():
        mBuffer = NEW PixelBuffer(6, 4).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseBuffer():
        IF VALID-OBJECT(mBuffer) THEN mBuffer:Dispose().
        mBuffer = ?.
    END METHOD.

    METHOD PRIVATE LOGICAL Refused(INPUT pcWhat AS CHARACTER):
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            CASE pcWhat:
                WHEN "size" THEN NEW PixelBuffer(0, 3).
                WHEN "read" THEN mBuffer:ColourAt(6, 0).
                WHEN "write" THEN mBuffer:SetPixel(0, 4, 1).
                WHEN "rect" THEN mBuffer:FillRect(4, 3, 3, 1, 1).
                WHEN "nobuffer" THEN mBuffer:DrawBuffer(?, 0, 0).
                WHEN "disposed" THEN DO:
                    mBuffer:Dispose().
                    mBuffer:ColourAt(0, 0).
                END.
            END CASE.
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        RETURN refused.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANewBufferHasItsSizeAndNoColourAnywhere():
        Assert:Equals(6, mBuffer:Width).
        Assert:Equals(4, mBuffer:Height).
        Assert:Equals(-1, mBuffer:ColourAt(0, 0)).
        Assert:Equals(-1, mBuffer:ColourAt(5, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SetPixelAndColourAtRoundTrip():
        mBuffer:SetPixel(2, 3, 12345).
        Assert:Equals(12345, mBuffer:ColourAt(2, 3)).
        Assert:Equals(-1, mBuffer:ColourAt(3, 3)).
        mBuffer:SetPixel(2, 3, -1).
        Assert:Equals(-1, mBuffer:ColourAt(2, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FillGivesEveryPixelOneColour():
        mBuffer:Fill(77).
        Assert:Equals(77, mBuffer:ColourAt(0, 0)).
        Assert:Equals(77, mBuffer:ColourAt(5, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FillRectColoursOnlyTheRectangle():
        mBuffer:FillRect(1, 1, 3, 2, 9).
        Assert:Equals(9, mBuffer:ColourAt(1, 1)).
        Assert:Equals(9, mBuffer:ColourAt(3, 2)).
        Assert:Equals(-1, mBuffer:ColourAt(4, 2)).
        Assert:Equals(-1, mBuffer:ColourAt(0, 1)).
        Assert:Equals(-1, mBuffer:ColourAt(1, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawBufferCopiesOnlyThePixelsThatHaveAColour():
        VAR PixelBuffer cover = NEW PixelBuffer(2, 2).
        mBuffer:Fill(5).
        cover:SetPixel(0, 0, 10).
        cover:SetPixel(1, 1, 20).
        mBuffer:DrawBuffer(cover, 2, 1).
        Assert:Equals(10, mBuffer:ColourAt(2, 1)).
        Assert:Equals(5, mBuffer:ColourAt(3, 1)).
        Assert:Equals(5, mBuffer:ColourAt(2, 2)).
        Assert:Equals(20, mBuffer:ColourAt(3, 2)).
        cover:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawBufferSkipsPixelsOutsideTheBuffer():
        VAR PixelBuffer cover = NEW PixelBuffer(3, 3).
        cover:Fill(8).
        mBuffer:DrawBuffer(cover, 4, 2).
        mBuffer:DrawBuffer(cover, -2, -2).
        Assert:Equals(8, mBuffer:ColourAt(5, 3)).
        Assert:Equals(8, mBuffer:ColourAt(0, 0)).
        Assert:Equals(-1, mBuffer:ColourAt(1, 1)).
        cover:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawGlyphPutsTheCellsOfAGlyphInOneColour():
        mBuffer:DrawGlyph("#.#/.#.", 1, 1, 5, 1).
        Assert:Equals(5, mBuffer:ColourAt(1, 1)).
        Assert:Equals(-1, mBuffer:ColourAt(2, 1)).
        Assert:Equals(5, mBuffer:ColourAt(3, 1)).
        Assert:Equals(5, mBuffer:ColourAt(2, 2)).
        Assert:Equals(-1, mBuffer:ColourAt(1, 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawGlyphScalesEachCellToASquare():
        mBuffer:DrawGlyph("#.", 0, 0, 7, 2).
        Assert:Equals(7, mBuffer:ColourAt(0, 0)).
        Assert:Equals(7, mBuffer:ColourAt(1, 1)).
        Assert:Equals(-1, mBuffer:ColourAt(2, 0)).
        Assert:Equals(-1, mBuffer:ColourAt(0, 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DrawGlyphSkipsCellsOutsideTheBufferAndRefusesAScaleUnderOne():
        VAR LOGICAL refused.
        mBuffer:DrawGlyph("###/###", 4, 3, 9, 1).
        Assert:Equals(9, mBuffer:ColourAt(5, 3)).
        mBuffer:DrawGlyph("###", -2, 0, 3, 1).
        Assert:Equals(3, mBuffer:ColourAt(0, 0)).
        DO ON ERROR UNDO, THROW:
            mBuffer:DrawGlyph("#", 0, 0, 1, 0).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    METHOD PRIVATE VOID Lookup(INPUT-OUTPUT piColours AS INTEGER EXTENT):
        VAR INTEGER i.
        DO i = 1 TO 128:
            piColours[i] = -2.
        END.
        piColours[ASC(".") + 1] = -1.
        piColours[ASC("A") + 1] = 111.
        piColours[ASC("B") + 1] = 222.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FillFromCellsGivesEveryPixelTheColourOfItsCharacter():
        VAR INTEGER[128] colours.
        Lookup(colours).
        mBuffer:FillFromCells("A.B.A.B.A.B.A.B.A.B.A.B.", colours).
        Assert:Equals(111, mBuffer:ColourAt(0, 0)).
        Assert:Equals(-1, mBuffer:ColourAt(1, 0)).
        Assert:Equals(222, mBuffer:ColourAt(2, 0)).
        Assert:Equals(222, mBuffer:ColourAt(4, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FillFromCellsRefusesACharacterWithNoColourAndTheWrongNumberOfCells():
        VAR INTEGER[128] colours.
        VAR LOGICAL unknown.
        VAR LOGICAL wrongLength.
        Lookup(colours).
        DO ON ERROR UNDO, THROW:
            mBuffer:FillFromCells("A.B.A.B.A.B.A.B.A.B.A.BZ", colours).
            CATCH e AS GridException:
                unknown = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mBuffer:FillFromCells("A.B.", colours).
            CATCH e AS GridException:
                wrongLength = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(unknown).
        Assert:IsTrue(wrongLength).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CopyColoursIntoFillsTheTargetInPlaceAndRefusesOneThatIsTooSmall():
        VAR MEMPTR target.
        VAR MEMPTR small.
        VAR LOGICAL refused.
        mBuffer:SetPixel(1, 0, 555).
        mBuffer:SetPixel(5, 3, 666).
        SET-SIZE(target) = 6 * 4 * 4.
        mBuffer:CopyColoursInto(target).
        Assert:Equals(-1, GET-LONG(target, 1)).
        Assert:Equals(555, GET-LONG(target, 5)).
        Assert:Equals(666, GET-LONG(target, (3 * 6 + 5) * 4 + 1)).
        SET-SIZE(small) = 8.
        DO ON ERROR UNDO, THROW:
            mBuffer:CopyColoursInto(small).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        SET-SIZE(target) = 0.
        SET-SIZE(small) = 0.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DuplicateMakesABufferWithTheSameColoursThatCanBeChangedOnItsOwn():
        VAR PixelBuffer twin.
        mBuffer:SetPixel(2, 2, 321).
        twin = mBuffer:Duplicate().
        Assert:Equals(6, twin:Width).
        Assert:Equals(4, twin:Height).
        Assert:Equals(321, twin:ColourAt(2, 2)).
        Assert:Equals(-1, twin:ColourAt(0, 0)).
        twin:SetPixel(2, 2, 999).
        Assert:Equals(321, mBuffer:ColourAt(2, 2)).
        twin:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ToStampMakesACopyWithTheSameColoursAndCount():
        VAR PixelStamp stamp.
        mBuffer:SetPixel(0, 0, 1).
        mBuffer:SetPixel(5, 3, 2).
        stamp = mBuffer:ToStamp().
        mBuffer:SetPixel(0, 0, 99).
        Assert:Equals(6, stamp:Width).
        Assert:Equals(4, stamp:Height).
        Assert:Equals(2, stamp:Count).
        Assert:Equals(1, stamp:ColourAt(0, 0)).
        Assert:Equals(2, stamp:ColourAt(5, 3)).
        stamp:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABufferCanBeBiggerThanAnArrayOfWholeNumbersCanBe():
        VAR PixelBuffer big = NEW PixelBuffer(128, 176).
        big:SetPixel(127, 175, 4242).
        big:SetPixel(100, 150, 7).
        Assert:Equals(4242, big:ColourAt(127, 175)).
        Assert:Equals(7, big:ColourAt(100, 150)).
        Assert:Equals(-1, big:ColourAt(0, 0)).
        big:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABadSizeOrPixelOrUseAfterDisposeIsRefused():
        Assert:IsTrue(Refused("size")).
        Assert:IsTrue(Refused("read")).
        Assert:IsTrue(Refused("write")).
        Assert:IsTrue(Refused("rect")).
        Assert:IsTrue(Refused("nobuffer")).
        Assert:IsTrue(Refused("disposed")).
    END METHOD.

END CLASS.
