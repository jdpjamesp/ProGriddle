/* Turns a sprite of the design into a PixelBuffer of real colours. The tones 1 to 5 take the colours of the tone row given (a card frame in
   its type's row, a back in a seat's row), every other letter takes the fixed colour in the sprite's own palette, and '.' stays empty.
   The buffer is the caller's to dispose of. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SpriteBuffer FINAL:

    /* The number of a colour written as six hex digits, such as "2A1A1C". Throws GridException for anything else. */
    METHOD PUBLIC STATIC INTEGER HexValue(INPUT pcHex AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER digit.
        VAR INTEGER total.
        IF pcHex = ? OR LENGTH(pcHex) <> 6 THEN UNDO, THROW NEW GridException("A colour is six hex digits, not " + STRING(pcHex)).
        DO i = 1 TO 6:
            digit = INDEX("0123456789ABCDEF", CAPS(SUBSTRING(pcHex, i, 1))) - 1.
            IF digit < 0 THEN UNDO, THROW NEW GridException("Not a hex digit: " + SUBSTRING(pcHex, i, 1)).
            total = total * 16 + digit.
        END.
        RETURN total.
    END METHOD.

    /* The sprite as a buffer. poRow is needed only when the sprite has tones (a frame or a back) and may be unknown for one that has not. */
    METHOD PUBLIC STATIC PixelBuffer Build(INPUT poSprite AS DominionSprite, INPUT poRow AS DominionRow):
        VAR INTEGER i.
        VAR INTEGER[128] colourOfCode.
        VAR CHARACTER pair.
        VAR CHARACTER cells = DominionArt:Cells(poSprite).
        VAR CHARACTER palette = DominionArt:Palette(poSprite).
        VAR PixelBuffer made = NEW PixelBuffer(DominionArt:Width(poSprite), DominionArt:Height(poSprite)).
        /* every character is a colour that must not appear, until the sprite says what it is */
        DO i = 1 TO 128:
            colourOfCode[i] = -2.
        END.
        colourOfCode[ASC(".") + 1] = -1.
        IF INDEX(cells, "1") > 0 OR INDEX(cells, "2") > 0 OR INDEX(cells, "3") > 0 OR INDEX(cells, "4") > 0 OR INDEX(cells, "5") > 0 THEN
        DO:
            IF NOT VALID-OBJECT(poRow) THEN UNDO, THROW NEW GridException(STRING(poSprite) + " has tones and needs a tone row").
            DO i = 1 TO 5:
                colourOfCode[ASC(STRING(i)) + 1] = DominionLook:Tone(poRow, i).
            END.
        END.
        IF LENGTH(palette) > 0 THEN
        DO i = 1 TO NUM-ENTRIES(palette, ";"):
            pair = ENTRY(i, palette, ";").
            colourOfCode[ASC(SUBSTRING(pair, 1, 1)) + 1] = HexValue(SUBSTRING(pair, 3, 6)).
        END.
        made:FillFromCells(cells, colourOfCode).
        RETURN made.
    END METHOD.

    /* Draws a sprite onto a buffer with its top left at (piX, piY), and frees the temporary buffer it made. */
    METHOD PUBLIC STATIC VOID Put(INPUT poTarget AS PixelBuffer, INPUT poSprite AS DominionSprite, INPUT poRow AS DominionRow, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR PixelBuffer made = Build(poSprite, poRow).
        poTarget:DrawBuffer(made, piX, piY).
        made:Dispose().
    END METHOD.

END CLASS.
