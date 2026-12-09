/* Every picture the Dominion screens draw, made once and kept as a stamp: sprites in a tone row, the table and zoom card of every card, the
   card backs, and pieces of text in either font at any scale and colour. Asking for one twice gives the same stamp, and the draw methods
   put a stamp on a canvas a run at a time (so the canvas must be in a batch to be quick). The bank owns the stamps, and Dispose frees them
   and the card painter's frames, so the owner of the bank calls it. Text is cheap to make but there is a lot of it, so when more than 1500
   stamps are kept the text ones are thrown away and made again as they are wanted. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.StampBank FINAL:

    DEFINE PRIVATE TEMP-TABLE ttStamp NO-UNDO
        FIELD stampName AS CHARACTER
        FIELD stampObject AS Progress.Lang.Object
        INDEX ixName IS UNIQUE PRIMARY stampName.

    VAR PRIVATE CardPainter mCards.
    VAR PRIVATE INTEGER mNextZoom.

    /* How many stamps are being kept. */
    DEFINE PUBLIC PROPERTY Kept AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    CONSTRUCTOR PUBLIC StampBank():
        mCards = NEW CardPainter().
    END CONSTRUCTOR.

    DESTRUCTOR PUBLIC StampBank():
        Dispose().
    END DESTRUCTOR.

    /* Frees every stamp and the card painter's frames. Safe to call more than once. */
    METHOD PUBLIC VOID Dispose():
        FOR EACH ttStamp:
            CAST(ttStamp.stampObject, PixelStamp):Dispose().
            DELETE ttStamp.
        END.
        Kept = 0.
        IF VALID-OBJECT(mCards) THEN mCards:Dispose().
    END METHOD.

    /* The stamp of a sprite, in the tone row given (unknown for a sprite with no tones). */
    METHOD PUBLIC PixelStamp SpriteStamp(INPUT poSprite AS DominionSprite, INPUT poRow AS DominionRow):
        VAR CHARACTER stampTag = "S|" + STRING(poSprite) + "|" + (IF VALID-OBJECT(poRow) THEN STRING(poRow) ELSE "-").
        VAR PixelBuffer made.
        IF NOT Has(stampTag) THEN
        DO:
            made = SpriteBuffer:Build(poSprite, poRow).
            Keep(stampTag, made).
        END.
        RETURN Found(stampTag).
    END METHOD.

    /* The table card of a card (piCard is INTEGER(CardKind:Name)). */
    METHOD PUBLIC PixelStamp TableStamp(INPUT piCard AS INTEGER):
        VAR CHARACTER stampTag = "T|" + STRING(piCard).
        IF NOT Has(stampTag) THEN Keep(stampTag, mCards:TableCard(piCard)).
        RETURN Found(stampTag).
    END METHOD.

    /* The zoom card of a card. The first time it is asked for it takes about a sixth of a second, which is what Warm is for. */
    METHOD PUBLIC PixelStamp ZoomStamp(INPUT piCard AS INTEGER):
        VAR CHARACTER stampTag = "Z|" + STRING(piCard).
        IF NOT Has(stampTag) THEN Keep(stampTag, mCards:ZoomCard(piCard)).
        RETURN Found(stampTag).
    END METHOD.

    /* The back of a card in a tone row (Back for the supply, Seat1 to Seat4), table or zoom size. */
    METHOD PUBLIC PixelStamp BackStamp(INPUT poRow AS DominionRow, INPUT plZoom AS LOGICAL):
        VAR CHARACTER stampTag = "B|" + STRING(poRow) + "|" + (IF plZoom THEN "Z" ELSE "T").
        IF NOT Has(stampTag) THEN Keep(stampTag, CardPainter:BackCard(poRow, plZoom)).
        RETURN Found(stampTag).
    END METHOD.

    /* The zoomed Prophecy with piSuns of piTotal Sun tokens still on it. */
    METHOD PUBLIC PixelStamp ProphecyStamp(INPUT poProphecy AS ProphecyKind, INPUT piSuns AS INTEGER, INPUT piTotal AS INTEGER):
        VAR CHARACTER stampTag = SUBSTITUTE("P|&1|&2|&3", poProphecy, piSuns, piTotal).
        IF NOT Has(stampTag) THEN Keep(stampTag, LandscapeCard:ProphecyZoom(poProphecy, piSuns, piTotal)).
        RETURN Found(stampTag).
    END METHOD.

    /* The Prophecy as a table size landscape card (asleep with Suns left, or in force with none). */
    METHOD PUBLIC PixelStamp ProphecyTableStamp(INPUT poProphecy AS ProphecyKind, INPUT piSuns AS INTEGER):
        VAR CHARACTER stampTag = SUBSTITUTE("T|&1|&2", poProphecy, MINIMUM(piSuns, 1)).
        IF NOT Has(stampTag) THEN Keep(stampTag, LandscapeCard:ProphecyTable(poProphecy, piSuns)).
        RETURN Found(stampTag).
    END METHOD.

    /* An Event as a table size landscape card. */
    METHOD PUBLIC PixelStamp EventTableStamp(INPUT poEvent AS EventKind):
        VAR CHARACTER stampTag = "E|" + STRING(poEvent).
        IF NOT Has(stampTag) THEN Keep(stampTag, LandscapeCard:EventTable(poEvent)).
        RETURN Found(stampTag).
    END METHOD.

    /* The zoomed Event. */
    METHOD PUBLIC PixelStamp EventZoomStamp(INPUT poEvent AS EventKind):
        VAR CHARACTER stampTag = "EZ|" + STRING(poEvent).
        IF NOT Has(stampTag) THEN Keep(stampTag, LandscapeCard:EventZoom(poEvent)).
        RETURN Found(stampTag).
    END METHOD.

    /* True when the zoom card of a card is already made. */
    METHOD PUBLIC LOGICAL HasZoom(INPUT piCard AS INTEGER):
        RETURN Has("Z|" + STRING(piCard)).
    END METHOD.

    /* Makes the next zoom card that is not made yet (in card order) so that it is ready before it is hovered. Call it once from an idle
       moment. Returns true while there are more to make, false once every card has its zoom card. */
    METHOD PUBLIC LOGICAL Warm():
        DO WHILE mNextZoom <= CardInfo:LastKingdom():
            mNextZoom = mNextZoom + 1.
            IF NOT HasZoom(mNextZoom - 1) THEN
            DO:
                ZoomStamp(mNextZoom - 1).
                RETURN mNextZoom <= CardInfo:LastKingdom().
            END.
        END.
        RETURN FALSE.
    END METHOD.

    /* The stamp of a piece of text in the big font (5 x 7, with the extra glyphs) or the small one (3 x 5), at a whole number scale, in one
       colour. Unknown for empty text. */
    METHOD PUBLIC PixelStamp TextStamp(INPUT plBig AS LOGICAL, INPUT pcText AS CHARACTER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        VAR CHARACTER stampTag.
        VAR PixelBuffer made.
        IF pcText = ? OR LENGTH(pcText) = 0 THEN RETURN ?.
        stampTag = "X|" + (IF plBig THEN "B" ELSE "S") + "|" + STRING(piScale) + "|" + STRING(piColour) + "|" + pcText.
        IF NOT Has(stampTag) THEN
        DO:
            IF Kept > 1500 THEN ForgetText().
            IF plBig THEN
            DO:
                made = NEW PixelBuffer(CardText:BigWidth(pcText, piScale), 7 * piScale).
                CardText:Big(made, pcText, 0, 0, piColour, piScale).
            END.
            ELSE
            DO:
                made = NEW PixelBuffer(CardText:SmallWidth(pcText, piScale), 5 * piScale).
                CardText:Small(made, pcText, 0, 0, piColour, piScale).
            END.
            Keep(stampTag, made).
        END.
        RETURN Found(stampTag).
    END METHOD.

    /* Draws a sprite with its top left at (piX, piY). */
    METHOD PUBLIC VOID DrawSprite(INPUT poCanvas AS PixelCanvas, INPUT poSprite AS DominionSprite, INPUT poRow AS DominionRow, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        SpriteStamp(poSprite, poRow):DrawFastTo(poCanvas, piX, piY).
    END METHOD.

    /* Draws text with its top left at (piX, piY). */
    METHOD PUBLIC VOID DrawText(INPUT poCanvas AS PixelCanvas, INPUT plBig AS LOGICAL, INPUT pcText AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        VAR PixelStamp made = TextStamp(plBig, pcText, piColour, piScale).
        IF VALID-OBJECT(made) THEN made:DrawFastTo(poCanvas, piX, piY).
    END METHOD.

    /* Draws text centred in the span from piLeft, piSpan pixels wide, with its top at piY. */
    METHOD PUBLIC VOID DrawTextCentred(INPUT poCanvas AS PixelCanvas, INPUT plBig AS LOGICAL, INPUT pcText AS CHARACTER, INPUT piLeft AS INTEGER, INPUT piSpan AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        VAR PixelStamp made = TextStamp(plBig, pcText, piColour, piScale).
        IF VALID-OBJECT(made) THEN made:DrawFastTo(poCanvas, piLeft + INTEGER(TRUNCATE((piSpan - made:Width) / 2, 0)), piY).
    END METHOD.

    /* Draws text with its right edge at piRight. */
    METHOD PUBLIC VOID DrawTextRight(INPUT poCanvas AS PixelCanvas, INPUT plBig AS LOGICAL, INPUT pcText AS CHARACTER, INPUT piRight AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER, INPUT piScale AS INTEGER):
        VAR PixelStamp made = TextStamp(plBig, pcText, piColour, piScale).
        IF VALID-OBJECT(made) THEN made:DrawFastTo(poCanvas, piRight - made:Width, piY).
    END METHOD.

    METHOD PRIVATE LOGICAL Has(INPUT pcName AS CHARACTER):
        RETURN CAN-FIND(ttStamp WHERE ttStamp.stampName = pcName).
    END METHOD.

    METHOD PRIVATE PixelStamp Found(INPUT pcName AS CHARACTER):
        FIND ttStamp WHERE ttStamp.stampName = pcName.
        RETURN CAST(ttStamp.stampObject, PixelStamp).
    END METHOD.

    /* Keeps the stamp of a finished buffer under a name and disposes of the buffer. */
    METHOD PRIVATE VOID Keep(INPUT pcName AS CHARACTER, INPUT poBuffer AS PixelBuffer):
        CREATE ttStamp.
        ttStamp.stampName = pcName.
        ttStamp.stampObject = poBuffer:ToStamp().
        poBuffer:Dispose().
        Kept = Kept + 1.
    END METHOD.

    METHOD PRIVATE VOID ForgetText():
        FOR EACH ttStamp WHERE ttStamp.stampName BEGINS "X|":
            CAST(ttStamp.stampObject, PixelStamp):Dispose().
            DELETE ttStamp.
            Kept = Kept - 1.
        END.
    END METHOD.

END CLASS.
