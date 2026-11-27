/* Text drawn into a PixelBuffer in one of the two fonts of the Dominion design: Small (3 x 5, advance 4) and Big (5 x 7, advance 6, the
   house font with the six extra glyphs), at any whole number scale, in one colour, with the left edge, or centred in a span. Every
   piece of text on a card (the title, the cost, the type word, the rules text) is drawn with these. Characters outside the buffer
   are skipped, so text that is a pixel too wide is cut rather than refused. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardText FINAL:

    /* The width in pixels of small text at a scale: 4 cells a letter less the last gap, times the scale. */
    METHOD PUBLIC STATIC INTEGER SmallWidth(INPUT pcText AS CHARACTER, INPUT piScale AS INTEGER):
        RETURN DominionGlyphs:SmallTextWidth(pcText) * piScale.
    END METHOD.

    /* The width in pixels of big text at a scale: 6 cells a letter less the last gap, times the scale. */
    METHOD PUBLIC STATIC INTEGER BigWidth(INPUT pcText AS CHARACTER, INPUT piScale AS INTEGER):
        RETURN PixelFont:WidthOf(pcText) * piScale.
    END METHOD.

    /* Draws small text with its top left at (piX, piY). */
    METHOD PUBLIC STATIC VOID Small(INPUT poBuffer AS PixelBuffer, INPUT pcText AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        VAR INTEGER i.
        IF pcText = ? THEN RETURN.
        DO i = 1 TO LENGTH(pcText):
            poBuffer:DrawGlyph(DominionGlyphs:Small(SUBSTRING(pcText, i, 1)), piX + (i - 1) * DominionGlyphs:SmallAdvance() * piScale, piY, piColour, piScale).
        END.
    END METHOD.

    /* Draws big text with its top left at (piX, piY). */
    METHOD PUBLIC STATIC VOID Big(INPUT poBuffer AS PixelBuffer, INPUT pcText AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        VAR INTEGER i.
        IF pcText = ? THEN RETURN.
        DO i = 1 TO LENGTH(pcText):
            poBuffer:DrawGlyph(DominionGlyphs:Big(SUBSTRING(pcText, i, 1)), piX + (i - 1) * (PixelFont:GlyphWidth() + PixelFont:Gap()) * piScale, piY, piColour, piScale).
        END.
    END METHOD.

    /* Draws small text centred in the span from piLeft, piSpan pixels wide (a text wider than the span is centred and cut at both ends). */
    METHOD PUBLIC STATIC VOID SmallCentred(INPUT poBuffer AS PixelBuffer, INPUT pcText AS CHARACTER, INPUT piLeft AS INTEGER, INPUT piSpan AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        Small(poBuffer, pcText, piLeft + INTEGER(TRUNCATE((piSpan - SmallWidth(pcText, piScale)) / 2, 0)), piY, piColour, piScale).
    END METHOD.

    /* Draws big text centred in the span from piLeft, piSpan pixels wide. */
    METHOD PUBLIC STATIC VOID BigCentred(INPUT poBuffer AS PixelBuffer, INPUT pcText AS CHARACTER, INPUT piLeft AS INTEGER, INPUT piSpan AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        Big(poBuffer, pcText, piLeft + INTEGER(TRUNCATE((piSpan - BigWidth(pcText, piScale)) / 2, 0)), piY, piColour, piScale).
    END METHOD.

END CLASS.
