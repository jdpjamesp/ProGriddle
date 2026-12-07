/* The small parts every screen of Dominion is built from, drawn as the design says (section 7 and the style guide): panels, buttons in their
   four states, the count badge, the card shadow, the rings round a card, the phase chips and the dim of a card that cannot be chosen. All of
   them draw into a canvas that is in a batch (BeginBatch), and the text in them comes from the stamp bank. Positions are the top left corner. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionWidgets FINAL:

    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.

    CONSTRUCTOR PUBLIC DominionWidgets(INPUT poCanvas AS PixelCanvas, INPUT poBank AS StampBank):
        IF NOT VALID-OBJECT(poCanvas) THEN UNDO, THROW NEW GridException("The widgets need a canvas").
        IF NOT VALID-OBJECT(poBank) THEN UNDO, THROW NEW GridException("The widgets need a stamp bank").
        mCanvas = poCanvas.
        mBank = poBank.
    END CONSTRUCTOR.

    /* The colour of a single colour of the design. */
    METHOD PUBLIC INTEGER Hue(INPUT poTint AS DominionTint):
        RETURN DominionLook:Colour(poTint).
    END METHOD.

    /* The colour of tone piTone (1 to 5) of a tone row. */
    METHOD PUBLIC INTEGER Shade(INPUT poRow AS DominionRow, INPUT piTone AS INTEGER):
        RETURN DominionLook:Tone(poRow, piTone).
    END METHOD.

    /* A filled rectangle. */
    METHOD PUBLIC VOID Box(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER, INPUT piColour AS INTEGER):
        mCanvas:FillColour(piX, piY, piW, piH, piColour).
    END METHOD.

    /* A panel: an Ink outline, a lit edge inside on the top and left and a dark one on the bottom and right, filled with tone piFillTone of the Panel row, and a title strip when it has a title. */
    METHOD PUBLIC VOID Panel(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER, INPUT pcTitle AS CHARACTER, INPUT piFillTone AS INTEGER):
        Box(piX, piY, piW, piH, Shade(DominionRow:Panel, piFillTone)).
        Box(piX, piY, piW, 1, Hue(DominionTint:Ink)).
        Box(piX, piY + piH - 1, piW, 1, Hue(DominionTint:Ink)).
        Box(piX, piY + 1, piW, 1, Shade(DominionRow:Panel, 1)).
        Box(piX, piY + piH - 2, piW, 1, Shade(DominionRow:Panel, 5)).
        Box(piX, piY, 1, piH, Hue(DominionTint:Ink)).
        Box(piX + piW - 1, piY, 1, piH, Hue(DominionTint:Ink)).
        Box(piX + 1, piY + 1, 1, piH - 2, Shade(DominionRow:Panel, 1)).
        Box(piX + piW - 2, piY + 1, 1, piH - 2, Shade(DominionRow:Panel, 5)).
        IF LENGTH(pcTitle) > 0 THEN
        DO:
            Box(piX + 2, piY + 2, piW - 4, 11, Shade(DominionRow:Panel, 2)).
            Box(piX + 2, piY + 13, piW - 4, 1, Shade(DominionRow:Panel, 5)).
            mBank:DrawText(mCanvas, FALSE, pcTitle, piX + 6, piY + 5, Shade(DominionRow:Brass, 2), 1).
        END.
    END METHOD.

    /* A button in a state: "normal", "hover", "pressed" or "disabled". The primary button (the one that goes on) is in the Lit row, the others in the Button row. The label is centred, in the big font at piScale. */
    METHOD PUBLIC VOID Button(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER, INPUT pcLabel AS CHARACTER, INPUT pcState AS CHARACTER, INPUT plPrimary AS LOGICAL, INPUT piScale AS INTEGER):
        VAR DominionRow tones = (IF plPrimary THEN DominionRow:Lit ELSE DominionRow:Button).
        VAR INTEGER faceColour.
        VAR INTEGER lightColour.
        VAR INTEGER darkColour.
        VAR INTEGER ink = Hue(DominionTint:Ink).
        VAR INTEGER textColour = ink.
        VAR INTEGER outlineColour = ink.
        VAR INTEGER nudge = 0.
        VAR INTEGER labelWide = CardText:BigWidth(pcLabel, piScale).
        CASE pcState:
            WHEN "disabled" THEN
                ASSIGN faceColour = Shade(DominionRow:Panel, 2)
                       lightColour = Shade(DominionRow:Panel, 1)
                       darkColour = Shade(DominionRow:Panel, 4)
                       textColour = Hue(DominionTint:TextDim).
            WHEN "hover" THEN
                ASSIGN faceColour = Shade(tones, (IF plPrimary THEN 2 ELSE 1))
                       lightColour = Shade(tones, 1)
                       darkColour = Shade(tones, 3)
                       outlineColour = Shade(DominionRow:Lit, 3).
            WHEN "pressed" THEN
                ASSIGN faceColour = Shade(tones, 3)
                       lightColour = Shade(tones, 3)
                       darkColour = Shade(tones, 3)
                       nudge = 1.
            OTHERWISE
                ASSIGN faceColour = Shade(tones, (IF plPrimary THEN 3 ELSE 2))
                       lightColour = Shade(tones, 1)
                       darkColour = Shade(tones, 4).
        END CASE.
        Box(piX, piY, piW, piH, outlineColour).
        Box(piX + 1, piY + 1, piW - 2, piH - 2, faceColour).
        IF pcState = "pressed" THEN
        DO:
            Box(piX + 1, piY + 1, piW - 2, 1, Shade(tones, 4)).
            Box(piX + 1, piY + 1, 1, piH - 2, Shade(tones, 4)).
        END.
        ELSE
        DO:
            Box(piX + 1, piY + 1, piW - 2, 1, lightColour).
            Box(piX + 1, piY + 1, 1, piH - 2, lightColour).
            Box(piX + 1, piY + piH - 2, piW - 2, 1, darkColour).
            Box(piX + piW - 2, piY + 1, 1, piH - 2, darkColour).
        END.
        IF pcState <> "disabled" AND pcState <> "pressed" THEN Box(piX + 1, piY + piH, piW - 1, 1, Hue(DominionTint:DeskDark)).
        mBank:DrawText(mCanvas, TRUE, pcLabel, piX + INTEGER(TRUNCATE((piW - labelWide) / 2, 0)) + nudge, piY + INTEGER(TRUNCATE((piH - 7 * piScale) / 2, 0)) + nudge, textColour, piScale).
    END METHOD.

    /* The count badge of a pile whose top right corner is at (piX, piY): 11 wide for one digit, 17 for two, with Ink, a brass rim and the number (dim at 0, warning red at piLow or fewer). Returns the left edge it was drawn at. */
    METHOD PUBLIC INTEGER Badge(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piCount AS INTEGER, INPUT piLow AS INTEGER):
        VAR CHARACTER digits = STRING(piCount).
        VAR INTEGER wide = (IF LENGTH(digits) = 1 THEN 11 ELSE 17).
        VAR INTEGER edgeX = piX - wide + 1.
        VAR INTEGER colour = (IF piCount = 0 THEN Hue(DominionTint:TextDim) ELSE (IF piCount <= piLow THEN Hue(DominionTint:TextWarn) ELSE Hue(DominionTint:Text))).
        Box(edgeX, piY, wide, 13, Hue(DominionTint:Ink)).
        Box(edgeX + 1, piY + 1, wide - 2, 11, Hue(DominionTint:BadgeRim)).
        Box(edgeX + 2, piY + 2, wide - 4, 9, Hue(DominionTint:Badge)).
        mBank:DrawText(mCanvas, TRUE, digits, edgeX + 3, piY + 3, colour, 1).
        RETURN edgeX.
    END METHOD.

    /* The shadow of a card: one row under it and one column at its right, starting 2 cells in. */
    METHOD PUBLIC VOID Shadow(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER):
        Box(piX + 2, piY + piH, piW - 1, 1, Hue(DominionTint:DimShadow)).
        Box(piX + piW, piY + 2, 1, piH - 1, Hue(DominionTint:DimShadow)).
    END METHOD.

    /* A ring round a rectangle, piD cells outside it: whole, or dotted (every other cell). */
    METHOD PUBLIC VOID Ring(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER, INPUT piColour AS INTEGER, INPUT piD AS INTEGER, INPUT plDotted AS LOGICAL):
        VAR INTEGER i.
        IF NOT plDotted THEN
        DO:
            Box(piX - piD, piY - piD, piW + 2 * piD, 1, piColour).
            Box(piX - piD, piY + piH - 1 + piD, piW + 2 * piD, 1, piColour).
            Box(piX - piD, piY - piD, 1, piH + 2 * piD, piColour).
            Box(piX + piW - 1 + piD, piY - piD, 1, piH + 2 * piD, piColour).
            RETURN.
        END.
        DO i = piX - piD TO piX + piW - 1 + piD:
            IF (i + piY - piD) MODULO 2 = 0 THEN mCanvas:Plot(i, piY - piD, 0, piColour).
            IF (i + piY + piH - 1 + piD) MODULO 2 = 0 THEN mCanvas:Plot(i, piY + piH - 1 + piD, 0, piColour).
        END.
        DO i = piY - piD TO piY + piH - 1 + piD:
            IF (piX - piD + i) MODULO 2 = 0 THEN mCanvas:Plot(piX - piD, i, 0, piColour).
            IF (piX + piW - 1 + piD + i) MODULO 2 = 0 THEN mCanvas:Plot(piX + piW - 1 + piD, i, 0, piColour).
        END.
    END METHOD.

    /* The lit ring of a card that may be used: a whole one at the edge and a dotted dimmer one outside it. */
    METHOD PUBLIC VOID GlowRing(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER):
        Ring(piX, piY, piW, piH, Hue(DominionTint:Glow), 1, FALSE).
        Ring(piX, piY, piW, piH, Hue(DominionTint:GlowDim), 2, TRUE).
    END METHOD.

    /* The dim of a card that cannot be chosen: a half of its cells in Desk Dark, in a chessboard. */
    METHOD PUBLIC VOID Dim(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER):
        mCanvas:CheckerRect(piX, piY, piW, piH, Hue(DominionTint:DeskDark), 0).
    END METHOD.

    /* A phase chip (60 x 13): "lit" (the phase now), "done" (struck through) or "unlit". */
    METHOD PUBLIC VOID Chip(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER, INPUT pcName AS CHARACTER, INPUT pcState AS CHARACTER):
        VAR INTEGER wide = CardText:BigWidth(pcName, 1).
        VAR INTEGER edgeX = piX + INTEGER(TRUNCATE((piW - wide) / 2, 0)).
        Box(piX, piY, piW, piH, Hue(DominionTint:Ink)).
        IF pcState = "lit" THEN
        DO:
            Box(piX + 1, piY + 1, piW - 2, piH - 2, Shade(DominionRow:Lit, 3)).
            Box(piX + 1, piY + 1, piW - 2, 1, Shade(DominionRow:Lit, 1)).
            Box(piX + 1, piY + piH - 2, piW - 2, 1, Shade(DominionRow:Lit, 4)).
            Box(edgeX - 6, piY + 5, 3, 3, Hue(DominionTint:Ink)).
            mBank:DrawText(mCanvas, TRUE, pcName, edgeX + 1, piY + 3, Hue(DominionTint:Ink), 1).
            RETURN.
        END.
        Box(piX + 1, piY + 1, piW - 2, piH - 2, (IF pcState = "done" THEN Shade(DominionRow:Panel, 4) ELSE Shade(DominionRow:Panel, 2))).
        mBank:DrawText(mCanvas, TRUE, pcName, edgeX + 1, piY + 3, Hue(DominionTint:TextDim), 1).
        IF pcState = "done" THEN Box(edgeX, piY + 6, wide + 2, 1, Hue(DominionTint:TextDim)).
    END METHOD.

END CLASS.
