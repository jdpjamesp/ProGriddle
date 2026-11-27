/* Text in a buffer: the widths of both fonts, drawing at a place, at a scale, and centred in a span. */
USING OpenEdge.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardTextTests:

    VAR PRIVATE PixelBuffer mBuffer.

    @Setup.
    METHOD PUBLIC VOID BuildBuffer():
        mBuffer = NEW PixelBuffer(60, 20).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseBuffer():
        IF VALID-OBJECT(mBuffer) THEN mBuffer:Dispose().
        mBuffer = ?.
    END METHOD.

    METHOD PRIVATE INTEGER Lit():
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER found.
        DO y = 0 TO mBuffer:Height - 1:
            DO x = 0 TO mBuffer:Width - 1:
                IF mBuffer:ColourAt(x, y) >= 0 THEN found = found + 1.
            END.
        END.
        RETURN found.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SmallTextIsFourCellsALetterLessTheLastGapTimesTheScale():
        Assert:Equals(39, CardText:SmallWidth("WOODCUTTER", 1)).
        Assert:Equals(78, CardText:SmallWidth("WOODCUTTER", 2)).
        Assert:Equals(0, CardText:SmallWidth("", 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BigTextIsSixCellsALetterLessTheLastGapTimesTheScale():
        Assert:Equals(35, CardText:BigWidth("ACTION", 1)).
        Assert:Equals(70, CardText:BigWidth("ACTION", 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SmallDrawsEachGlyphAtItsAdvance():
        CardText:Small(mBuffer, "II", 2, 3, 7, 1).
        /* the glyph of I is ### / .#. / .#. / .#. / ### */
        Assert:Equals(7, mBuffer:ColourAt(2, 3)).
        Assert:Equals(7, mBuffer:ColourAt(3, 4)).
        Assert:Equals(-1, mBuffer:ColourAt(2, 4)).
        Assert:Equals(7, mBuffer:ColourAt(6, 3)).
        Assert:Equals(-1, mBuffer:ColourAt(5, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SmallAtScaleTwoDrawsEachCellAsASquareAndAdvancesEight():
        CardText:Small(mBuffer, "II", 0, 0, 7, 2).
        Assert:Equals(7, mBuffer:ColourAt(1, 1)).
        Assert:Equals(7, mBuffer:ColourAt(8, 0)).
        Assert:Equals(-1, mBuffer:ColourAt(7, 0)).
        Assert:Equals(-1, mBuffer:ColourAt(0, 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BigDrawsTheHouseFontAndTheExtraGlyphs():
        CardText:Big(mBuffer, "/", 0, 0, 9, 1).
        Assert:Equals(9, mBuffer:ColourAt(4, 0)).
        Assert:Equals(9, mBuffer:ColourAt(0, 6)).
        Assert:Equals(-1, mBuffer:ColourAt(0, 0)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SmallCentredPutsTheMiddleOfTheTextInTheMiddleOfTheSpan():
        VAR INTEGER x.
        VAR INTEGER leftmost = -1.
        VAR INTEGER rightmost = -1.
        CardText:SmallCentred(mBuffer, "I", 10, 21, 0, 5, 1).
        DO x = 0 TO 59:
            IF mBuffer:ColourAt(x, 0) >= 0 THEN
            DO:
                IF leftmost < 0 THEN leftmost = x.
                rightmost = x.
            END.
        END.
        Assert:Equals(19, leftmost).
        Assert:Equals(21, rightmost).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BigCentredCentresInTheSpan():
        VAR INTEGER x.
        VAR INTEGER leftmost = -1.
        CardText:BigCentred(mBuffer, "I", 0, 60, 0, 5, 1).
        DO x = 0 TO 59:
            IF mBuffer:ColourAt(x, 0) >= 0 AND leftmost < 0 THEN leftmost = x.
        END.
        Assert:IsTrue(leftmost >= 27 AND leftmost <= 29).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TextThatRunsOffTheBufferIsCutAndNothingIsDrawnForUnknownText():
        CardText:Small(mBuffer, "WOODCUTTER", 40, 0, 3, 1).
        Assert:IsTrue(Lit() > 0).
        mBuffer:Fill(-1).
        CardText:Small(mBuffer, ?, 0, 0, 3, 1).
        CardText:Big(mBuffer, ?, 0, 0, 3, 1).
        Assert:Equals(0, Lit()).
    END METHOD.

END CLASS.
