/* Draws the landscape cards of Rising Sun (section 14 of docs/design/dominion-art.md): the zoomed Prophecy, 256 x 136, with its picture on
   the left, its rules on the right and under the picture the Sun tokens still on it. A Prophecy that has come true is drawn in the Omen
   row. The card comes back as a PixelBuffer that the caller turns into a stamp and disposes of. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.LandscapeCard FINAL:

    /* The width and height of a zoomed landscape card. */
    METHOD PUBLIC STATIC INTEGER ZoomWidth():
        RETURN 256.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER ZoomHeight():
        RETURN 136.
    END METHOD.

    /* Wraps rules text (its parts separated by a vertical bar are run together) into lines of at most piLetters letters, in capitals, the
       lines separated by a vertical bar. */
    METHOD PUBLIC STATIC CHARACTER Wrapped(INPUT pcRules AS CHARACTER, INPUT piLetters AS INTEGER):
        VAR CHARACTER words.
        VAR CHARACTER oneWord.
        VAR CHARACTER made = "".
        VAR CHARACTER partial = "".
        VAR INTEGER w.
        words = CAPS(REPLACE(pcRules, "|", " ")).
        DO w = 1 TO NUM-ENTRIES(words, " "):
            oneWord = ENTRY(w, words, " ").
            IF LENGTH(partial) = 0 THEN partial = oneWord.
            ELSE IF LENGTH(partial) + 1 + LENGTH(oneWord) <= piLetters THEN partial = partial + " " + oneWord.
            ELSE
            DO:
                made = made + (IF LENGTH(made) = 0 THEN "" ELSE "|") + partial.
                partial = oneWord.
            END.
        END.
        IF LENGTH(partial) > 0 THEN made = made + (IF LENGTH(made) = 0 THEN "" ELSE "|") + partial.
        RETURN made.
    END METHOD.

    /* The Prophecy at table size, 108 x 60: its picture on the left, on the right the Sun pip with SUNS and ASLEEP (or IN FORCE when no Sun is
       left) and in the band the eye and PROPHECY. */
    METHOD PUBLIC STATIC PixelBuffer ProphecyTable(INPUT poProphecy AS ProphecyKind, INPUT piSuns AS INTEGER):
        VAR DominionRow frameRow = (IF piSuns = 0 THEN DominionRow:Omen ELSE DominionRow:Prophecy).
        VAR PixelBuffer card = SpriteBuffer:Build(DominionSprite:FrameProphecyLandTable, frameRow).
        VAR INTEGER ink = DominionLook:Colour(DominionTint:Ink).
        VAR CHARACTER cardTitle = CAPS(ProphecyInfo:Title(poProphecy)).
        SpriteBuffer:Put(card, DominionSprite:GetEnum("Pic" + STRING(poProphecy) + "Table"), ?, 4, 14).
        CardText:SmallCentred(card, cardTitle, 3, 102, 6, ink, 1).
        SpriteBuffer:Put(card, (IF piSuns = 0 THEN DominionSprite:Sun1 ELSE DominionSprite:Sun0), DominionRow:Omen, 57, 16).
        CardText:Small(card, "SUNS", 70, 18, ink, 1).
        CardText:SmallCentred(card, (IF piSuns = 0 THEN "IN FORCE" ELSE "ASLEEP"), 55, 50, 32, ink, 1).
        SpriteBuffer:Put(card, DominionSprite:IconEye, ?, 6, 47).
        CardText:Small(card, "PROPHECY", 22, 49, ink, 1).
        RETURN card.
    END METHOD.

    /* The cost badge of an Event: the coin and its number, or for Debt the diamond. */
    METHOD PRIVATE STATIC VOID EventCost(INPUT poCard AS PixelBuffer, INPUT poEvent AS EventKind, INPUT plZoom AS LOGICAL, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR LOGICAL owed = (EventInfo:Debt(poEvent) > 0 AND EventInfo:Cost(poEvent) = 0).
        VAR CHARACTER digits = STRING((IF owed THEN EventInfo:Debt(poEvent) ELSE EventInfo:Cost(poEvent))).
        VAR INTEGER ink = DominionLook:Colour((IF owed THEN DominionTint:DebtText ELSE DominionTint:Ink)).
        IF plZoom THEN
        DO:
            IF owed THEN SpriteBuffer:Put(poCard, DominionSprite:Debt16, ?, piX, piY).
            ELSE SpriteBuffer:Put(poCard, DominionSprite:Cost16, DominionRow:Treasure, piX, piY).
            CardText:Big(poCard, digits, piX + 5, piY + 5, ink, 1).
        END.
        ELSE
        DO:
            IF owed THEN SpriteBuffer:Put(poCard, DominionSprite:Debt13, ?, piX, piY).
            ELSE SpriteBuffer:Put(poCard, DominionSprite:Cost13, DominionRow:Treasure, piX, piY).
            CardText:Small(poCard, digits, piX + 5, piY + 4, ink, 1).
        END.
    END METHOD.

    /* The Event at table size, 108 x 60: its picture on the left, on the right its cost and in two short lines what it does, and in the band
       the ticket and EVENT. */
    METHOD PUBLIC STATIC PixelBuffer EventTable(INPUT poEvent AS EventKind):
        VAR PixelBuffer card = SpriteBuffer:Build(DominionSprite:FrameEventLandTable, DominionRow:Event).
        VAR INTEGER ink = DominionLook:Colour(DominionTint:Ink).
        VAR CHARACTER glance = EventInfo:Glance(poEvent).
        VAR INTEGER i.
        SpriteBuffer:Put(card, DominionSprite:GetEnum("Pic" + STRING(poEvent) + "Table"), ?, 4, 14).
        CardText:SmallCentred(card, CAPS(EventInfo:Title(poEvent)), 3, 102, 6, ink, 1).
        EventCost(card, poEvent, FALSE, 57, 16).
        DO i = 1 TO NUM-ENTRIES(glance, "|"):
            CardText:SmallCentred(card, ENTRY(i, glance, "|"), 55, 50, 30 + 6 * (i - 1), ink, 1).
        END.
        SpriteBuffer:Put(card, DominionSprite:IconTicket, ?, 6, 47).
        CardText:Small(card, "EVENT", 22, 49, ink, 1).
        RETURN card.
    END METHOD.

    /* The zoomed Event, 256 x 136: the cost badge at the left of the title, the picture, the whole rule, and under the picture what buying
       it uses. */
    METHOD PUBLIC STATIC PixelBuffer EventZoom(INPUT poEvent AS EventKind):
        VAR PixelBuffer card = SpriteBuffer:Build(DominionSprite:FrameEventLandZoom, DominionRow:Event).
        VAR INTEGER ink = DominionLook:Colour(DominionTint:Ink).
        VAR CHARACTER cardTitle = CAPS(EventInfo:Title(poEvent)).
        VAR CHARACTER ruleLines = Wrapped(EventInfo:RulesText(poEvent), 20).
        VAR INTEGER titleWide.
        VAR INTEGER wordWide = CardText:BigWidth("EVENT", 1).
        VAR INTEGER i.
        SpriteBuffer:Put(card, DominionSprite:GetEnum("Pic" + STRING(poEvent) + "Zoom"), ?, 8, 26).
        EventCost(card, poEvent, TRUE, 7, 6).
        titleWide = CardText:SmallWidth(cardTitle, 2).
        CardText:Small(card, cardTitle, 25 + INTEGER(TRUNCATE((224 - titleWide) / 2, 0)), 9, ink, 2).
        DO i = 1 TO MINIMUM(NUM-ENTRIES(ruleLines, "|"), 9):
            CardText:BigCentred(card, ENTRY(i, ruleLines, "|"), 123, 128, 29 + 9 * (i - 1), ink, 1).
        END.
        CardText:BigCentred(card, "BUY: USES 1 BUY", 8, 112, 105, ink, 1).
        SpriteBuffer:Put(card, DominionSprite:IconTicket, ?, 128 - INTEGER(TRUNCATE((11 + wordWide) / 2, 0)), 121).
        CardText:Big(card, "EVENT", 128 - INTEGER(TRUNCATE((11 + wordWide) / 2, 0)) + 11, 122, ink, 1).
        RETURN card.
    END METHOD.

    /* The zoomed Prophecy, with piSuns of piTotal Sun tokens still on it (none: it is in force). */
    METHOD PUBLIC STATIC PixelBuffer ProphecyZoom(INPUT poProphecy AS ProphecyKind, INPUT piSuns AS INTEGER, INPUT piTotal AS INTEGER):
        VAR DominionRow frameRow = (IF piSuns = 0 THEN DominionRow:Omen ELSE DominionRow:Prophecy).
        VAR PixelBuffer card = SpriteBuffer:Build(DominionSprite:FrameProphecyLandZoom, frameRow).
        VAR INTEGER ink = DominionLook:Colour(DominionTint:Ink).
        VAR INTEGER paper = DominionLook:Colour(DominionTint:Paper).
        VAR CHARACTER cardTitle = CAPS(ProphecyInfo:Title(poProphecy)).
        VAR CHARACTER ruleLines = Wrapped(ProphecyInfo:RulesText(poProphecy), 20).
        VAR INTEGER titleWide.
        VAR INTEGER pitch.
        VAR INTEGER startX.
        VAR INTEGER i.
        SpriteBuffer:Put(card, DominionSprite:GetEnum("Pic" + STRING(poProphecy) + "Zoom"), ?, 8, 26).
        titleWide = CardText:SmallWidth(cardTitle, 2).
        CardText:Small(card, cardTitle, 9 + INTEGER(TRUNCATE((238 - titleWide) / 2, 0)), 9, ink, 2).
        DO i = 1 TO NUM-ENTRIES(ruleLines, "|"):
            CardText:BigCentred(card, ENTRY(i, ruleLines, "|"), 123, 128, 28 + 9 * (i - 1), ink, 1).
        END.
        IF piSuns = 0 THEN CardText:BigCentred(card, "IN FORCE", 8, 112, 105, ink, 1).
        ELSE
        DO:
            pitch = (IF piTotal <= 10 THEN 11 ELSE 9).
            startX = 8 + INTEGER(TRUNCATE((112 - (piTotal * pitch - 2)) / 2, 0)).
            DO i = 1 TO piTotal:
                SpriteBuffer:Put(card, (IF i <= piSuns THEN DominionSprite:Sun1 ELSE DominionSprite:Sun0), DominionRow:Omen, startX + (i - 1) * pitch, 104).
            END.
        END.
        SpriteBuffer:Put(card, DominionSprite:IconEye, ?, 128 - 29, 121).
        IF piSuns = 0 THEN CardText:Big(card, "PROPHECY", 128 - 20, 122, ink, 1).
        ELSE CardText:Big(card, "PROPHECY", 128 - 20, 122, paper, 1).
        RETURN card.
    END METHOD.

END CLASS.
