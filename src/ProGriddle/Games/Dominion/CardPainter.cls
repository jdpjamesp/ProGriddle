/* Draws a card as the design lays it out: the frame in the tone row of the card's type, the picture in its window, then the title, the
   cost coin and cost, and the rest of the face as text and small sprites. Two sizes: the TABLE card (56 x 80: the title, the picture, the
   cost and a short glance line, no rules text) and the ZOOM card (128 x 176: the rules text and the full type line). Every position and
   every colour is the design's (section 4 of docs/design/dominion-art.md). A painter keeps the frames it has built, so make one and keep it,
   and call Dispose when done. A card comes back as a PixelBuffer that the caller turns into a stamp (ToStamp) and disposes of. The states of a card (raised, ringed, dimmed, padlocked) are drawn over it by the screen, not here. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardPainter FINAL:

    /* the frame of each type's row at each size, built the first time it is wanted and copied for every card after that: a table frame's
       slot is its row's number plus one, a zoom frame's is 19 more */
    VAR PRIVATE PixelBuffer[38] mFrame.

    /* Frees the frames kept for copying. Safe to call more than once. */
    METHOD PUBLIC VOID Dispose():
        VAR INTEGER i.
        DO i = 1 TO 38:
            IF VALID-OBJECT(mFrame[i]) THEN mFrame[i]:Dispose().
            mFrame[i] = ?.
        END.
    END METHOD.

    DESTRUCTOR PUBLIC CardPainter():
        Dispose().
    END DESTRUCTOR.

    /* A fresh copy of the frame of a tone row at a size, ready to draw a card on. */
    METHOD PRIVATE PixelBuffer FrameCopy(INPUT poRow AS DominionRow, INPUT plZoom AS LOGICAL):
        VAR INTEGER slot = INTEGER(poRow) + (IF plZoom THEN 19 ELSE 0) + 1.
        IF INTEGER(poRow) > INTEGER(DominionRow:Curse) AND (INTEGER(poRow) < INTEGER(DominionRow:Duration) OR INTEGER(poRow) > INTEGER(DominionRow:Command)) THEN
            UNDO, THROW NEW GridException(STRING(poRow) + " is not the row of a card type").
        IF NOT VALID-OBJECT(mFrame[slot]) THEN mFrame[slot] = SpriteBuffer:Build(FrameSprite(poRow, plZoom), poRow).
        RETURN mFrame[slot]:Duplicate().
    END METHOD.

     /* The width in cells of the table card. */
    METHOD PUBLIC STATIC INTEGER TableWidth():
        RETURN 56.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER TableHeight():
        RETURN 80.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER ZoomWidth():
        RETURN 128.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER ZoomHeight():
        RETURN 176.
    END METHOD.

     /* The sprite of a card's frame: the frame type's row and the size. */
    METHOD PUBLIC STATIC DominionSprite FrameSprite(INPUT poRow AS DominionRow, INPUT plZoom AS LOGICAL):
        RETURN DominionSprite:GetEnum("Frame" + STRING(poRow) + (IF plZoom THEN "Zoom" ELSE "Table")).
    END METHOD.

    /* The cost badge: the coin, or for a card that costs only Debt the Debt diamond, with its number. */
    METHOD PRIVATE STATIC VOID DrawCost(INPUT poCard AS PixelBuffer, INPUT piCard AS INTEGER, INPUT plZoom AS LOGICAL):
        VAR LOGICAL owed = (CardInfo:Debt(piCard) > 0 AND CardInfo:Cost(piCard) = 0).
        VAR CHARACTER digits = STRING((IF owed THEN CardInfo:Debt(piCard) ELSE CardInfo:Cost(piCard))).
        VAR INTEGER ink = DominionLook:Colour((IF owed THEN DominionTint:DebtText ELSE DominionTint:Ink)).
        IF plZoom THEN
        DO:
            IF owed THEN SpriteBuffer:Put(poCard, DominionSprite:Debt16, ?, 7, 6).
            ELSE SpriteBuffer:Put(poCard, DominionSprite:Cost16, DominionRow:Treasure, 7, 6).
            CardText:Big(poCard, digits, 12, 11, ink, 1).
        END.
        ELSE
        DO:
            IF owed THEN SpriteBuffer:Put(poCard, DominionSprite:Debt13, ?, 5, 47).
            ELSE SpriteBuffer:Put(poCard, DominionSprite:Cost13, DominionRow:Treasure, 5, 47).
            CardText:Small(poCard, digits, 10, 51, ink, 1).
        END.
    END METHOD.

     /* The sprite of a card's picture at one of the two sizes. */
    METHOD PUBLIC STATIC DominionSprite PictureSprite(INPUT piCard AS INTEGER, INPUT plZoom AS LOGICAL):
        RETURN DominionSprite:GetEnum("Pic" + STRING(CardKind:GetEnum(piCard)) + (IF plZoom THEN "Zoom" ELSE "Table")).
    END METHOD.

     /* The 7 x 7 icon of one type name (TREASURE, VICTORY, ACTION, ATTACK, REACTION, CURSE, DURATION, SHADOW, OMEN, COMMAND, EVENT or PROPHECY). */
    METHOD PUBLIC STATIC DominionSprite TypeIcon(INPUT pcType AS CHARACTER):
        CASE pcType:
            WHEN "TREASURE" THEN RETURN DominionSprite:IconCoin.
            WHEN "VICTORY" THEN RETURN DominionSprite:IconBanner.
            WHEN "ACTION" THEN RETURN DominionSprite:IconScroll.
            WHEN "ATTACK" THEN RETURN DominionSprite:IconSword.
            WHEN "REACTION" THEN RETURN DominionSprite:IconShield.
            WHEN "CURSE" THEN RETURN DominionSprite:IconSkull.
            WHEN "DURATION" THEN RETURN DominionSprite:IconHourglass.
            WHEN "SHADOW" THEN RETURN DominionSprite:IconMoon.
            WHEN "OMEN" THEN RETURN DominionSprite:IconSun.
            WHEN "COMMAND" THEN RETURN DominionSprite:IconFan.
            WHEN "EVENT" THEN RETURN DominionSprite:IconTicket.
            WHEN "PROPHECY" THEN RETURN DominionSprite:IconEye.
            OTHERWISE UNDO, THROW NEW GridException("No icon for the type " + pcType).
        END CASE.
    END METHOD.

     /* A card back in the tone row of the supply (Back) or of a seat (Seat1 to Seat4), table or zoom size. */
    METHOD PUBLIC STATIC PixelBuffer BackCard(INPUT poRow AS DominionRow, INPUT plZoom AS LOGICAL):
        RETURN SpriteBuffer:Build((IF plZoom THEN DominionSprite:BackZoom ELSE DominionSprite:BackTable), poRow).
    END METHOD.

     /* The table card of a card (piCard is INTEGER(CardKind:Name)). */
    METHOD PUBLIC PixelBuffer TableCard(INPUT piCard AS INTEGER):
        VAR DominionRow frameRow = CardInfo:FrameRow(piCard).
        VAR PixelBuffer card = FrameCopy(frameRow, FALSE).
        VAR INTEGER ink = DominionLook:Colour(DominionTint:Ink).
        SpriteBuffer:Put(card, PictureSprite(piCard, FALSE), ?, 4, 14).
        CardText:SmallCentred(card, CAPS(CardInfo:ShortTitle(piCard)), 3, 50, 6, ink, 1).
        DrawCost(card, piCard, FALSE).
        DrawGlance(card, piCard, 20, 45).
        DrawTableBand(card, piCard, frameRow).
        RETURN card.
    END METHOD.

     /* The zoom card of a card. */
    METHOD PUBLIC PixelBuffer ZoomCard(INPUT piCard AS INTEGER):
        VAR DominionRow frameRow = CardInfo:FrameRow(piCard).
        VAR PixelBuffer card = FrameCopy(frameRow, TRUE).
        VAR INTEGER ink = DominionLook:Colour(DominionTint:Ink).
        VAR CHARACTER cardTitle = CAPS(CardInfo:Title(piCard)).
        VAR INTEGER i.
        VAR INTEGER total.
        VAR INTEGER startX.
        VAR CHARACTER types = CardInfo:TypeNames(piCard).
        VAR CHARACTER typeLine.
        VAR LOGICAL roomy.
        SpriteBuffer:Put(card, PictureSprite(piCard, TRUE), ?, 8, 26).
        DrawCost(card, piCard, TRUE).
         /* the title: the small font at twice the size, centred in x 26 to 120 */
        IF CardText:SmallWidth(cardTitle, 2) <= 95 THEN
            CardText:Small(card, cardTitle, 26 + INTEGER(TRUNCATE((95 - CardText:SmallWidth(cardTitle, 2)) / 2, 0)), 9, ink, 2).
        /* too long for the small font at twice the size: the big font */
        ELSE CardText:Big(card, cardTitle, 26 + INTEGER(TRUNCATE((95 - CardText:BigWidth(cardTitle, 1)) / 2, 0)), 11, ink, 1).
        DrawZoomBody(card, piCard, ink).
         /* the type band: an icon for each type, then the whole type line. Three types have no room for the icons. */
        typeLine = REPLACE(types, ",", "-").
        total = NUM-ENTRIES(types) * 9 + 2 + CardText:BigWidth(typeLine, 1).
        /* a Rising Sun card with no room leaves out ACTION and its scroll: every such card is an action */
        IF CardInfo:SetOf(piCard) = CardSet:RisingSunSet AND total > 104 AND NUM-ENTRIES(types) > 1 AND ENTRY(1, types) = "ACTION" THEN
        DO:
            types = SUBSTRING(types, INDEX(types, ",") + 1).
            typeLine = REPLACE(types, ",", "-").
            total = NUM-ENTRIES(types) * 9 + 2 + CardText:BigWidth(typeLine, 1).
        END.
        IF total <= 118 THEN
        DO:
            startX = 64 - INTEGER(TRUNCATE(total / 2, 0)).
            DO i = 1 TO NUM-ENTRIES(types):
                SpriteBuffer:Put(card, TypeIcon(ENTRY(i, types)), ?, startX, 161).
                startX = startX + 9.
            END.
            DrawBandWord(card, typeLine, frameRow, startX + 2, 162, TRUE).
        END.
        ELSE
        DO:
            roomy = CardText:BigWidth(typeLine, 1) <= 116.
            total = (IF roomy THEN CardText:BigWidth(typeLine, 1) ELSE CardText:SmallWidth(typeLine, 1)).
            DrawBandWord(card, typeLine, frameRow, 64 - INTEGER(TRUNCATE(total / 2, 0)), (IF roomy THEN 162 ELSE 163), roomy).
        END.
        RETURN card.
    END METHOD.

    /* The rules of the card as lines for the zoom card: a short plus line (+1 Card) stays one line, any other paragraph is wrapped at 19 letters,
       and one empty line separates the plus lines from the rest. The lines are separated by a vertical bar and are in capitals. */
    METHOD PUBLIC STATIC CHARACTER RulesLines(INPUT pcRules AS CHARACTER):
        VAR INTEGER p.
        VAR INTEGER w.
        VAR INTEGER used.
        VAR CHARACTER para.
        VAR CHARACTER oneWord.
        VAR CHARACTER ruleLines = "".
        VAR CHARACTER partial.
        VAR LOGICAL sawPlus.
        VAR LOGICAL gapDone.
        DO p = 1 TO NUM-ENTRIES(pcRules, "|"):
            para = CAPS(ENTRY(p, pcRules, "|")).
            IF para BEGINS "+" AND LENGTH(para) <= 19 THEN
            DO:
                ruleLines = ruleLines + (IF ruleLines = "" THEN "" ELSE "|") + para.
                sawPlus = TRUE.
                NEXT.
            END.
            IF sawPlus AND NOT gapDone THEN
            DO:
                ruleLines = ruleLines + "|".
                gapDone = TRUE.
            END.
            partial = "".
            DO w = 1 TO NUM-ENTRIES(para, " "):
                oneWord = ENTRY(w, para, " ").
                used = LENGTH(partial).
                IF used = 0 THEN partial = oneWord.
                ELSE IF used + 1 + LENGTH(oneWord) <= 19 THEN partial = partial + " " + oneWord.
                ELSE
                DO:
                    ruleLines = ruleLines + (IF ruleLines = "" THEN "" ELSE "|") + partial.
                    partial = oneWord.
                END.
            END.
            ruleLines = ruleLines + (IF ruleLines = "" THEN "" ELSE "|") + partial.
        END.
        RETURN ruleLines.
    END METHOD.

     /* The width in cells of one glance token ("+1:card"): its text in the small font and its 5 x 5 icon with a gap, if it has one. */
    METHOD PRIVATE STATIC INTEGER TokenWidth(INPUT pcToken AS CHARACTER):
        RETURN LENGTH(ENTRY(1, pcToken, ":")) * 4 - 1 + (IF ENTRY(2, pcToken, ":") > "" THEN 6 ELSE 0).
    END METHOD.

    METHOD PRIVATE STATIC DominionSprite TokenSprite(INPUT pcIcon AS CHARACTER):
        CASE pcIcon:
            WHEN "coin" THEN RETURN DominionSprite:TokCoin.
            WHEN "vp" THEN RETURN DominionSprite:TokVp.
            WHEN "card" THEN RETURN DominionSprite:TokCard.
            WHEN "action" THEN RETURN DominionSprite:TokAction.
            WHEN "buy" THEN RETURN DominionSprite:TokBuy.
            WHEN "debt" THEN RETURN DominionSprite:TokDebt.
            OTHERWISE UNDO, THROW NEW GridException("No glance icon " + pcIcon).
        END CASE.
    END METHOD.

    /* The glance line in the price strip, in the 32 cells from piLeft: one token drawn big (a 5 x 7 number and an 8 x 8 coin or shield), two
       tokens in one row, or two rows of at most two. */
    METHOD PRIVATE STATIC VOID DrawGlance(INPUT poCard AS PixelBuffer, INPUT piCard AS INTEGER, INPUT piLeft AS INTEGER, INPUT piTop AS INTEGER):
        VAR CHARACTER glance = CardInfo:Glance(piCard).
        VAR INTEGER n = NUM-ENTRIES(glance).
        VAR INTEGER ink = DominionLook:Colour(DominionTint:Ink).
        VAR INTEGER i.
        VAR INTEGER rowStart.
        VAR INTEGER rowEnd.
        VAR INTEGER rowNumber.
        VAR INTEGER rowCount.
        VAR INTEGER rowTotal.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER wide.
        VAR INTEGER allTotal.
        VAR CHARACTER token.
        VAR CHARACTER words.
        VAR CHARACTER iconName.
        DO i = 1 TO n:
            allTotal = allTotal + TokenWidth(ENTRY(i, glance)).
        END.
        allTotal = allTotal + 3 * (n - 1).
        IF n = 1 THEN
        DO:
            words = ENTRY(1, ENTRY(1, glance), ":").
            iconName = ENTRY(2, ENTRY(1, glance), ":").
            wide = LENGTH(words) * 6 - 1 + (IF iconName > "" THEN 2 + 8 ELSE 0).
            x = piLeft + INTEGER(TRUNCATE((32 - wide) / 2, 0)).
            CardText:Big(poCard, words, x, piTop + 4, ink, 1).
            IF iconName = "coin" THEN SpriteBuffer:Put(poCard, DominionSprite:Coin1, DominionRow:Treasure, x + LENGTH(words) * 6 + 1, piTop + 4).
            ELSE IF iconName = "vp" THEN SpriteBuffer:Put(poCard, DominionSprite:VictoryPoint, ?, x + LENGTH(words) * 6 + 1, piTop + 4).
            ELSE IF iconName > "" THEN SpriteBuffer:Put(poCard, TokenSprite(iconName), ?, x + LENGTH(words) * 6 + 1, piTop + 4).
            RETURN.
        END.
         /* one row when it is two tokens that fit, else rows of two tokens (or two rows of one when two do not fit) */
        rowCount = (IF n <= 2 AND allTotal <= 31 THEN 1 ELSE 2).
        DO rowNumber = 1 TO rowCount:
            IF rowCount = 1 THEN ASSIGN rowStart = 1 rowEnd = n.
            ELSE IF n = 2 THEN ASSIGN rowStart = rowNumber rowEnd = rowNumber.
            ELSE IF rowNumber = 1 THEN ASSIGN rowStart = 1 rowEnd = 2.
            ELSE ASSIGN rowStart = 3 rowEnd = n.
            y = (IF rowCount = 1 THEN piTop + 5 ELSE (IF rowNumber = 1 THEN piTop + 2 ELSE piTop + 9)).
            rowTotal = 3 * (rowEnd - rowStart).
            DO i = rowStart TO rowEnd:
                rowTotal = rowTotal + TokenWidth(ENTRY(i, glance)).
            END.
            x = piLeft + INTEGER(TRUNCATE((32 - rowTotal) / 2, 0)).
            DO i = rowStart TO rowEnd:
                token = ENTRY(i, glance).
                words = ENTRY(1, token, ":").
                iconName = ENTRY(2, token, ":").
                CardText:Small(poCard, words, x, y, ink, 1).
                x = x + LENGTH(words) * 4.
                IF iconName > "" THEN
                DO:
                    SpriteBuffer:Put(poCard, TokenSprite(iconName), ?, x, y).
                    x = x + 6.
                END.
                x = x + 2.
            END.
        END.
    END METHOD.

    /* The type word on the band: Ink on the light bands, Paper with a tone 5 shadow one cell down and right on the dark ones (Victory,
       Attack, Shadow). The small font on a table card, the big one on a zoom card. */
    METHOD PRIVATE STATIC VOID DrawBandWord(INPUT poCard AS PixelBuffer, INPUT pcWord AS CHARACTER, INPUT poRow AS DominionRow, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT plBig AS LOGICAL):
        VAR LOGICAL dark = (poRow = DominionRow:Victory OR poRow = DominionRow:Attack OR poRow = DominionRow:Shadow).
        VAR INTEGER shade = DominionLook:Tone(poRow, 5).
        VAR INTEGER paper = DominionLook:Colour(DominionTint:Paper).
        VAR INTEGER ink = DominionLook:Colour(DominionTint:Ink).
        IF NOT dark THEN
        DO:
            IF plBig THEN CardText:Big(poCard, pcWord, piX, piY, ink, 1).
            ELSE CardText:Small(poCard, pcWord, piX, piY, ink, 1).
            RETURN.
        END.
        IF plBig THEN
        DO:
            CardText:Big(poCard, pcWord, piX + 1, piY + 1, shade, 1).
            CardText:Big(poCard, pcWord, piX, piY, paper, 1).
        END.
        ELSE
        DO:
            CardText:Small(poCard, pcWord, piX + 1, piY + 1, shade, 1).
            CardText:Small(poCard, pcWord, piX, piY, paper, 1).
        END.
    END METHOD.

    /* The type band of a table card: the icon of the frame's type and its word. A Rising Sun card adds an icon for each other type (but
       not for ACTION), and leaves the word out when there is no room for it. */
    METHOD PRIVATE STATIC VOID DrawTableBand(INPUT poCard AS PixelBuffer, INPUT piCard AS INTEGER, INPUT poRow AS DominionRow):
        VAR CHARACTER typeWord = CardInfo:FrameWord(piCard).
        VAR CHARACTER types = CardInfo:TypeNames(piCard).
        VAR CHARACTER icons.
        VAR LOGICAL worded.
        VAR INTEGER total.
        VAR INTEGER startX.
        VAR INTEGER i.
        icons = typeWord.
        IF CardInfo:SetOf(piCard) = CardSet:RisingSunSet THEN
            DO i = 1 TO NUM-ENTRIES(types):
                IF ENTRY(i, types) <> typeWord AND ENTRY(i, types) <> "ACTION" THEN icons = icons + "," + ENTRY(i, types).
            END.
        total = NUM-ENTRIES(icons) * 8 + 1 + CardText:SmallWidth(typeWord, 1).
        worded = (NUM-ENTRIES(icons) = 1 OR total <= 44).
        IF NOT worded THEN total = NUM-ENTRIES(icons) * 8 - 1.
        startX = 28 - INTEGER(TRUNCATE(total / 2, 0)).
        DO i = 1 TO NUM-ENTRIES(icons):
            SpriteBuffer:Put(poCard, TypeIcon(ENTRY(i, icons)), ?, startX, 64).
            startX = startX + 8.
        END.
        IF worded THEN DrawBandWord(poCard, typeWord, poRow, startX + 1, 66, FALSE).
    END METHOD.

     /* The middle of a zoom card: for a treasure, its value; for a victory card or a curse, its points; for an action (and Gardens), its rules text. */
    METHOD PRIVATE STATIC VOID DrawZoomBody(INPUT poCard AS PixelBuffer, INPUT piCard AS INTEGER, INPUT piInk AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER x.
        VAR INTEGER gapAt = -1.
        VAR INTEGER victoryPoints.
        VAR CHARACTER ruleLines.
        VAR CHARACTER digits.
        VAR CHARACTER oneLine.
        /* Gardens and Rice have no fixed worth, so they say what they do like an action */
        CASE (IF piCard = INTEGER(CardKind:Gardens) OR CardInfo:HasInstructions(piCard) THEN CardType:ActionCard ELSE CardInfo:TypeOf(piCard)):
            WHEN CardType:TreasureCard THEN
            DO:
                digits = STRING(CardInfo:Coins(piCard)).
                x = 64 - INTEGER(TRUNCATE((16 + 4 + CardText:BigWidth(digits, 3)) / 2, 0)).
                SpriteBuffer:Put(poCard, DominionSprite:Cost16, DominionRow:Treasure, x, 109).
                CardText:Big(poCard, digits, x + 20, 106, piInk, 3).
                oneLine = "WORTH " + digits + (IF CardInfo:Coins(piCard) = 1 THEN " COIN." ELSE " COINS.").
                CardText:BigCentred(poCard, oneLine, 0, 128, 138, piInk, 1).
            END.
            WHEN CardType:VictoryCard OR WHEN CardType:CurseCard THEN
            DO:
                victoryPoints = CardInfo:Points(piCard).
                digits = STRING(victoryPoints).
                x = 64 - INTEGER(TRUNCATE((CardText:BigWidth(digits, 3) + 4 + 16) / 2, 0)).
                CardText:Big(poCard, digits, x, 108, piInk, 3).
                SpriteBuffer:Put(poCard, DominionSprite:VictoryPoint, ?, x + CardText:BigWidth(digits, 3) + 4, 111).
                oneLine = (IF victoryPoints < 0 THEN "MINUS 1 POINT." ELSE digits + " VICTORY POINT" + (IF victoryPoints = 1 THEN "." ELSE "S.")).
                CardText:BigCentred(poCard, oneLine, 0, 128, 138, piInk, 1).
            END.
            OTHERWISE
            DO:
                ruleLines = RulesLines(CardInfo:RulesText(piCard)).
                DO i = 1 TO NUM-ENTRIES(ruleLines, "|"):
                    oneLine = ENTRY(i, ruleLines, "|").
                    IF oneLine = "" THEN gapAt = i - 1.
                    ELSE CardText:BigCentred(poCard, oneLine, 0, 128, 104 + 9 * (i - 1), piInk, 1).
                END.
                 /* the hairline of the rule colour between the plus lines and the rest */
                IF gapAt >= 0 THEN
                    DO x = 40 TO 87:
                        poCard:SetPixel(x, 104 + 9 * gapAt + 3, DominionLook:Colour(DominionTint:Rule)).
                    END.
            END.
        END CASE.
    END METHOD.

END CLASS.
