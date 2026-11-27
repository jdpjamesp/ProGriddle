/* The walnut desk of the Dominion table, 800 x 480, with its grain and (for the table, not the title) the tooled leather mats of the supply
   and of the player's area. It is unpacked from the generated DominionBackdropData into a PixelBuffer, which the owner turns into a stamp
   and draws first on every frame, or into the background of the canvas. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionBackdrop FINAL:

    /* The desk as a new buffer (the caller disposes of it), with the mats or without them. */
    METHOD PUBLIC STATIC PixelBuffer Build(INPUT plMats AS LOGICAL):
        VAR CHARACTER packed = DominionBackdropData:Packed(plMats).
        VAR CHARACTER symbol.
        VAR INTEGER total = LENGTH(packed).
        VAR INTEGER pos = 1.
        VAR INTEGER cell = 0.
        VAR INTEGER repeats.
        VAR INTEGER code.
        VAR INTEGER across.
        VAR INTEGER piece.
        VAR INTEGER colour.
        VAR PixelBuffer made = NEW PixelBuffer(DominionLook:Width(), DominionLook:Height()).
        DO WHILE pos <= total:
            symbol = SUBSTRING(packed, pos, 1).
            pos = pos + 1.
            repeats = 0.
            DO WHILE pos <= total:
                code = ASC(SUBSTRING(packed, pos, 1)).
                IF code < 48 OR code > 57 THEN LEAVE.
                repeats = repeats * 10 + code - 48.
                pos = pos + 1.
            END.
            IF repeats = 0 THEN repeats = 1.
            colour = ColourOf(symbol).
            DO WHILE repeats > 0:
                across = cell MODULO made:Width.
                piece = MINIMUM(repeats, made:Width - across).
                made:FillRect(across, INTEGER(TRUNCATE(cell / made:Width, 0)), piece, 1, colour).
                cell = cell + piece.
                repeats = repeats - piece.
            END.
        END.
        RETURN made.
    END METHOD.

    /* The colour a letter of the packed desk stands for. */
    METHOD PUBLIC STATIC INTEGER ColourOf(INPUT pcSymbol AS CHARACTER):
        CASE pcSymbol:
            WHEN "A" THEN RETURN DominionLook:Colour(DominionTint:Desk).
            WHEN "B" THEN RETURN DominionLook:Colour(DominionTint:DeskGrain).
            WHEN "C" THEN RETURN DominionLook:Colour(DominionTint:DeskDark).
            WHEN "D" THEN RETURN DominionLook:Colour(DominionTint:Mat).
            WHEN "E" THEN RETURN DominionLook:Colour(DominionTint:MatLight).
            WHEN "F" THEN RETURN DominionLook:Colour(DominionTint:MatStud).
            OTHERWISE UNDO, THROW NEW GridException("No colour for the desk letter " + pcSymbol).
        END CASE.
    END METHOD.

END CLASS.
