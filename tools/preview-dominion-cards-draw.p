/* The drawing half of preview-dominion-cards.p: paints the 17 cards at table size and at zoom size with CardPainter and writes the two
   sheets as 24 bit BMP files. */
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

VAR INTEGER scale.
VAR CHARACTER prefix.

PROCEDURE WriteSheet:
    DEFINE INPUT PARAMETER pcFile AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER poSheet AS PixelBuffer NO-UNDO.
    VAR MEMPTR bmp.
    VAR INTEGER wide.
    VAR INTEGER high.
    VAR INTEGER x.
    VAR INTEGER y.
    VAR INTEGER pos.
    VAR INTEGER colour.
    wide = poSheet:Width * scale.
    high = poSheet:Height * scale.
    SET-SIZE(bmp) = 54 + wide * 3 * high.
    PUT-STRING(bmp, 1, 2) = "BM".
    PUT-LONG(bmp, 3) = 54 + wide * 3 * high.
    PUT-LONG(bmp, 11) = 54.
    PUT-LONG(bmp, 15) = 40.
    PUT-LONG(bmp, 19) = wide.
    PUT-LONG(bmp, 23) = high.
    PUT-SHORT(bmp, 27) = 1.
    PUT-SHORT(bmp, 29) = 24.
    pos = 55.
    /* a BMP is written from the bottom row up, each pixel as blue, green, red */
    DO y = high - 1 TO 0 BY -1:
        DO x = 0 TO wide - 1:
            colour = poSheet:ColourAt(INTEGER(TRUNCATE(x / scale, 0)), INTEGER(TRUNCATE(y / scale, 0))).
            PUT-BYTE(bmp, pos) = colour MODULO 256.
            PUT-BYTE(bmp, pos + 1) = INTEGER(TRUNCATE(colour / 256, 0)) MODULO 256.
            PUT-BYTE(bmp, pos + 2) = INTEGER(TRUNCATE(colour / 65536, 0)).
            pos = pos + 3.
        END.
    END.
    COPY-LOB FROM bmp TO FILE pcFile.
    MESSAGE "Wrote" pcFile "(" wide "x" high ")".
    FINALLY:
        SET-SIZE(bmp) = 0.
    END FINALLY.
END PROCEDURE.

PROCEDURE PaintSheet:
    DEFINE INPUT PARAMETER pcFile AS CHARACTER NO-UNDO.
    DEFINE INPUT PARAMETER plZoom AS LOGICAL NO-UNDO.
    VAR INTEGER cardWide.
    VAR INTEGER cardHigh.
    VAR INTEGER perRow.
    VAR INTEGER rowCount.
    VAR INTEGER card.
    VAR PixelBuffer sheet.
    VAR PixelBuffer made.
    VAR CardPainter painter = NEW CardPainter().
    cardWide = (IF plZoom THEN CardPainter:ZoomWidth() ELSE CardPainter:TableWidth()).
    cardHigh = (IF plZoom THEN CardPainter:ZoomHeight() ELSE CardPainter:TableHeight()).
    perRow = (IF plZoom THEN 5 ELSE 9).
    rowCount = INTEGER(TRUNCATE((CardInfo:LastKingdom() + perRow) / perRow, 0)).
    ETIME(TRUE).
    sheet = NEW PixelBuffer(8 + perRow * (cardWide + 8), 8 + rowCount * (cardHigh + 8)).
    sheet:Fill(DominionLook:Colour(DominionTint:Desk)).
    DO card = 0 TO CardInfo:LastKingdom():
        made = (IF plZoom THEN painter:ZoomCard(card) ELSE painter:TableCard(card)).
        sheet:DrawBuffer(made, 8 + (card MODULO perRow) * (cardWide + 8), 8 + INTEGER(TRUNCATE(card / perRow, 0)) * (cardHigh + 8)).
        made:Dispose().
    END.
    MESSAGE "Painted the cards in" ETIME "ms".
    ETIME(TRUE).
    RUN WriteSheet(pcFile, sheet).
    MESSAGE "Wrote the file in" ETIME "ms".
    sheet:Dispose().
    painter:Dispose().
END PROCEDURE.

scale = (IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 1 AND ENTRY(1, SESSION:PARAMETER, "|") > "" THEN INTEGER(ENTRY(1, SESSION:PARAMETER, "|")) ELSE 2).
prefix = (IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 2 THEN ENTRY(2, SESSION:PARAMETER, "|") ELSE "build/dominion-cards").
ETIME(TRUE).
RUN PaintSheet(prefix + "-table.bmp", FALSE).
RUN PaintSheet(prefix + "-zoom.bmp", TRUE).
MESSAGE "Painting took" ETIME "ms".

CATCH eAny AS Progress.Lang.Error:
    MESSAGE "Preview failed:" eAny:GetMessage(1).
END CATCH.
