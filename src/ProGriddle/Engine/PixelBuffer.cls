/* A full colour picture being put together: a width, a height and one colour for every pixel, row by row (-1 for a pixel with
   nothing in it, so what is under it shows through). It is the work table for a picture that is built from layers (a card:
   its frame, its picture, its text) and then turned into a PixelStamp once with ToStamp. The colours live in a MEMPTR, so a
   buffer can be as big as the picture needs (an array of whole numbers cannot hold more than about 8000 of them).

   A buffer owns memory: the owner calls Dispose when it has done with it (a destructor does it as a safety net). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.PixelBuffer FINAL:

    /* four bytes a pixel: the colour, or -1 for none */
    VAR PRIVATE MEMPTR mColour.

    DEFINE PUBLIC PROPERTY Width AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Height AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* An empty buffer (every pixel -1). Throws GridException for a size under 1. */
    CONSTRUCTOR PUBLIC PixelBuffer(INPUT piWidth AS INTEGER, INPUT piHeight AS INTEGER):
        IF piWidth = ? OR piWidth < 1 OR piHeight = ? OR piHeight < 1 THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("A pixel buffer is 1 x 1 or more, not &1 x &2", piWidth, piHeight)).
        Width = piWidth.
        Height = piHeight.
        SET-SIZE(mColour) = piWidth * piHeight * 4.
        Fill(-1).
    END CONSTRUCTOR.

    DESTRUCTOR PUBLIC PixelBuffer():
        Dispose().
    END DESTRUCTOR.

    /* Frees the colours. Safe to call more than once. */
    METHOD PUBLIC VOID Dispose():
        SET-SIZE(mColour) = 0.
    END METHOD.

    /* The colour of the pixel at (piX, piY), or -1 where it has none. Throws GridException outside the buffer or after Dispose. */
    METHOD PUBLIC INTEGER ColourAt(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        CheckPixel(piX, piY).
        RETURN GET-LONG(mColour, (piY * Width + piX) * 4 + 1).
    END METHOD.

    /* Sets one pixel (-1 takes its colour away). Throws GridException outside the buffer or after Dispose. */
    METHOD PUBLIC VOID SetPixel(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER):
        CheckPixel(piX, piY).
        PUT-LONG(mColour, (piY * Width + piX) * 4 + 1) = piColour.
    END METHOD.

    /* Gives every pixel one colour (-1 empties the buffer). */
    METHOD PUBLIC VOID Fill(INPUT piColour AS INTEGER):
        VAR INTEGER i.
        IF GET-SIZE(mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel buffer has been disposed of").
        DO i = 0 TO Width * Height - 1:
            PUT-LONG(mColour, i * 4 + 1) = piColour.
        END.
    END METHOD.

    /* Gives every pixel of a rectangle one colour. The rectangle must lie inside the buffer. */
    METHOD PUBLIC VOID FillRect(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piWidth AS INTEGER, INPUT piHeight AS INTEGER, INPUT piColour AS INTEGER):
        VAR INTEGER x.
        VAR INTEGER y.
        IF piWidth < 1 OR piHeight < 1 THEN RETURN.
        CheckPixel(piX, piY).
        CheckPixel(piX + piWidth - 1, piY + piHeight - 1).
        DO y = piY TO piY + piHeight - 1:
            DO x = piX TO piX + piWidth - 1:
                PUT-LONG(mColour, (y * Width + x) * 4 + 1) = piColour.
            END.
        END.
    END METHOD.

    /* Copies the pixels of another buffer that have a colour onto this one with its top left at (piX, piY). Pixels that fall outside
       this buffer are skipped. */
    METHOD PUBLIC VOID DrawBuffer(INPUT poOther AS PixelBuffer, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER colour.
        IF NOT VALID-OBJECT(poOther) THEN UNDO, THROW NEW GridException("There is no buffer to draw").
        IF GET-SIZE(mColour) = 0 OR GET-SIZE(poOther:mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel buffer has been disposed of").
        DO y = 0 TO poOther:Height - 1:
            IF piY + y < 0 OR piY + y >= Height THEN NEXT.
            DO x = 0 TO poOther:Width - 1:
                IF piX + x < 0 OR piX + x >= Width THEN NEXT.
                colour = GET-LONG(poOther:mColour, (y * poOther:Width + x) * 4 + 1).
                IF colour >= 0 THEN PUT-LONG(mColour, ((piY + y) * Width + piX + x) * 4 + 1) = colour.
            END.
        END.
    END METHOD.

    /* Gives every pixel its colour from a string of one character a pixel, row by row (so Width times Height characters). piColours is
       indexed by the code of a character (an array of 128 whole numbers): the colour that character stands for, -1 for no colour, or -2
       for a character that must not appear (it throws GridException). This is the quick way to load a picture that was drawn in
       characters, one call instead of one a pixel. */
    METHOD PUBLIC VOID FillFromCells(INPUT pcCells AS CHARACTER, INPUT piColours AS INTEGER EXTENT):
        VAR INTEGER i.
        VAR INTEGER code.
        VAR INTEGER colour.
        IF GET-SIZE(mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel buffer has been disposed of").
        IF EXTENT(piColours) < 128 THEN UNDO, THROW NEW GridException("The colours of the characters are 128 whole numbers, not " + STRING(EXTENT(piColours))).
        IF LENGTH(pcCells) <> Width * Height THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("A buffer of &1 x &2 needs &3 cells, not &4", Width, Height, Width * Height, LENGTH(pcCells))).
        DO i = 1 TO Width * Height:
            code = ASC(SUBSTRING(pcCells, i, 1)).
            colour = (IF code >= 0 AND code < 128 THEN piColours[code + 1] ELSE -2).
            IF colour = -2 THEN UNDO, THROW NEW GridException("No colour for the character " + SUBSTRING(pcCells, i, 1)).
            PUT-LONG(mColour, (i - 1) * 4 + 1) = colour.
        END.
    END METHOD.

    /* A new buffer with the same size and the same colours (a copy that can be drawn on without changing this one). */
    METHOD PUBLIC PixelBuffer Duplicate():
        VAR PixelBuffer made = NEW PixelBuffer(Width, Height).
        IF GET-SIZE(mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel buffer has been disposed of").
        COPY-LOB FROM mColour FOR Width * Height * 4 TO made:mColour OVERLAY AT 1.
        RETURN made.
    END METHOD.

    /* Copies the colours of every pixel, four bytes each, row by row, into a MEMPTR of at least Width times Height times 4 bytes that the
       caller has sized. */
    METHOD PUBLIC VOID CopyColoursInto(INPUT pmTarget AS MEMPTR):
        IF GET-SIZE(mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel buffer has been disposed of").
        IF GET-SIZE(pmTarget) < Width * Height * 4 THEN UNDO, THROW NEW GridException("The target is too small for the colours of this buffer").
        COPY-LOB FROM mColour FOR Width * Height * 4 TO pmTarget OVERLAY AT 1.
    END METHOD.

    /* Draws a glyph with its top left at (piX, piY) in one colour, each cell of the glyph a piScale by piScale square. A glyph is rows of
       cells separated by "/", "#" for a cell and anything else for none (the form PixelFont:Glyph gives). Cells that fall outside the
       buffer are skipped. Throws GridException for a scale under 1. */
    METHOD PUBLIC VOID DrawGlyph(INPUT pcGlyph AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        VAR INTEGER r.
        VAR INTEGER c.
        VAR INTEGER dx.
        VAR INTEGER dy.
        VAR INTEGER px.
        VAR INTEGER py.
        VAR CHARACTER glyphRow.
        IF piScale = ? OR piScale < 1 THEN UNDO, THROW NEW GridException("A glyph scale is 1 or more, not " + STRING(piScale)).
        IF GET-SIZE(mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel buffer has been disposed of").
        DO r = 1 TO NUM-ENTRIES(pcGlyph, "/"):
            glyphRow = ENTRY(r, pcGlyph, "/").
            DO c = 1 TO LENGTH(glyphRow):
                IF SUBSTRING(glyphRow, c, 1) <> "#" THEN NEXT.
                DO dy = 0 TO piScale - 1:
                    DO dx = 0 TO piScale - 1:
                        px = piX + (c - 1) * piScale + dx.
                        py = piY + (r - 1) * piScale + dy.
                        IF px >= 0 AND px < Width AND py >= 0 AND py < Height THEN PUT-LONG(mColour, (py * Width + px) * 4 + 1) = piColour.
                    END.
                END.
            END.
        END.
    END METHOD.

    /* The finished picture as a PixelStamp to draw on a canvas (the stamp is a copy: this buffer can go on being used or be disposed of). */
    METHOD PUBLIC PixelStamp ToStamp():
        RETURN NEW PixelStamp(THIS-OBJECT).
    END METHOD.

    METHOD PRIVATE VOID CheckPixel(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF GET-SIZE(mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel buffer has been disposed of").
        IF piX = ? OR piX < 0 OR piX >= Width OR piY = ? OR piY < 0 OR piY >= Height THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("Pixel (&1,&2) is outside a buffer of &3 x &4", piX, piY, Width, Height)).
    END METHOD.

END CLASS.
