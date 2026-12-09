/* Where everything goes on the 800 x 480 table screen, from section 8.2 of the design (docs/design/dominion-art.md), as functions, so
   the painter that draws it and the mouse code that reads clicks agree. Every position is the top left corner of the thing. The table card
   is 56 x 80. Piles are found by card number (the fixed seven by name, the ten kingdom piles by their place from 1 to 10, cheapest
   first); the hand and the cards in play spread out as the design says when there are many of them. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionLayout FINAL:

    /* The width and height of a table card. */
    METHOD PUBLIC STATIC INTEGER CardWide():
        RETURN 56.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER CardHigh():
        RETURN 80.
    END METHOD.

    /* The place of a kingdom pile from 1 to 10 (cheapest first, left to right, top row first): 5 across, 2 down. */
    METHOD PUBLIC STATIC INTEGER KingdomX(INPUT piPlace AS INTEGER):
        CheckPlace(piPlace).
        IF piPlace = 11 THEN RETURN 72.
        RETURN 148 + 64 * ((piPlace - 1) MODULO 5).
    END METHOD.

    METHOD PUBLIC STATIC INTEGER KingdomY(INPUT piPlace AS INTEGER):
        CheckPlace(piPlace).
        IF piPlace = 11 THEN RETURN 292.
        RETURN 16 + 92 * INTEGER(TRUNCATE((piPlace - 1) / 5, 0)).
    END METHOD.

    /* The place of one of the seven fixed piles (Copper, Silver, Gold, Estate, Duchy, Province, Curse): two narrow columns, with the Curse alone at the bottom. */
    METHOD PUBLIC STATIC INTEGER FixedX(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper OR WHEN CardKind:Silver OR WHEN CardKind:Gold THEN RETURN 8.
            WHEN CardKind:Estate OR WHEN CardKind:Duchy OR WHEN CardKind:Province THEN RETURN 72.
            WHEN CardKind:Curse THEN RETURN 40.
            OTHERWISE UNDO, THROW NEW GridException(CardInfo:Title(piCard) + " is not one of the seven fixed piles").
        END CASE.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER FixedY(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper OR WHEN CardKind:Estate THEN RETURN 16.
            WHEN CardKind:Silver OR WHEN CardKind:Duchy THEN RETURN 108.
            WHEN CardKind:Gold OR WHEN CardKind:Province THEN RETURN 200.
            WHEN CardKind:Curse THEN RETURN 292.
            OTHERWISE UNDO, THROW NEW GridException(CardInfo:Title(piCard) + " is not one of the seven fixed piles").
        END CASE.
    END METHOD.

    /* Where the pile of a card is in this game. With an eleventh kingdom pile (the Approaching Army) the Curse moves left to make room for it. */
    METHOD PUBLIC STATIC INTEGER PileX(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        IF CardInfo:IsKingdomCard(piCard) THEN RETURN KingdomX(MAXIMUM(poWorld:KingdomPlaceOf(piCard), 1)).
        IF piCard = INTEGER(CardKind:Curse) AND poWorld:KingdomTotal() > 10 THEN RETURN 8.
        RETURN FixedX(piCard).
    END METHOD.

    METHOD PUBLIC STATIC INTEGER PileY(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        IF CardInfo:IsKingdomCard(piCard) THEN RETURN KingdomY(MAXIMUM(poWorld:KingdomPlaceOf(piCard), 1)).
        RETURN FixedY(piCard).
    END METHOD.

    /* The left edge of a pile's count badge: its top right corner is at the card's (58, -4), 2 cells past the card's right edge, so a badge of 11 cells (one digit) or 17 (two) starts that much to the left of it. */
    METHOD PUBLIC STATIC INTEGER BadgeX(INPUT piPileX AS INTEGER, INPUT piDigits AS INTEGER):
        RETURN piPileX + 58 - (IF piDigits > 1 THEN 17 ELSE 11).
    END METHOD.

    METHOD PUBLIC STATIC INTEGER BadgeY(INPUT piPileY AS INTEGER):
        RETURN piPileY - 4.
    END METHOD.

    /* The player plate of a seat (1 to 4): 196 x 40, one under the other. */
    METHOD PUBLIC STATIC INTEGER PlateX():
        RETURN 476.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER PlateY(INPUT piSeat AS INTEGER):
        IF piSeat < 1 OR piSeat > 4 THEN UNDO, THROW NEW GridException("No plate for seat " + STRING(piSeat)).
        RETURN 8 + 44 * (piSeat - 1).
    END METHOD.

    METHOD PUBLIC STATIC INTEGER PlateWide():
        RETURN 196.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER PlateHigh():
        RETURN 40.
    END METHOD.

    /* The trash pile slot (a table card), and the two buttons under the plates (112 x 20 each). */
    METHOD PUBLIC STATIC INTEGER TrashX():
        RETURN 728.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER TrashY():
        RETURN 16.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER SupplyButtonY():
        RETURN 120.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER HelpButtonY():
        RETURN 146.
    END METHOD.

    /* The sound switch under the two buttons, there only when there is sound to switch. */
    METHOD PUBLIC STATIC INTEGER SoundButtonY():
        RETURN 172.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER SideButtonX():
        RETURN 680.
    END METHOD.

    /* The status bar (a panel 644 x 48), the autoplay button above the main button, and the main button (124 wide). */
    METHOD PUBLIC STATIC INTEGER StatusX():
        RETURN 148.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER StatusY():
        RETURN 196.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER StatusWide():
        RETURN 644.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER StatusHigh():
        RETURN 48.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER ButtonX():
        RETURN 664.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER AutoPlayY():
        RETURN 200.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER MainButtonY():
        RETURN 221.
    END METHOD.

    /* The button that pays off Debt, left of the main button on the same row. */
    METHOD PUBLIC STATIC DominionBox PayDebtBox():
        RETURN NEW DominionBox(544, 221, 112, 19).
    END METHOD.

    /* The Prophecy across the top of the log panel, and where its zoomed card goes (over the cards in play). */
    METHOD PUBLIC STATIC DominionBox ProphecyBox():
        RETURN NEW DominionBox(572, 256, 216, 30).
    END METHOD.

    METHOD PUBLIC STATIC DominionBox ProphecyZoomBox():
        RETURN NEW DominionBox(300, 236, 256, 136).
    END METHOD.

    /* Where an Event (slot 1 or 2) is: under the Prophecy strip, or at the top of the panel when the game has no Prophecy. */
    METHOD PUBLIC STATIC DominionBox EventBox(INPUT piSlot AS INTEGER, INPUT plProphecy AS LOGICAL):
        RETURN NEW DominionBox(570 + 112 * (piSlot - 1), (IF plProphecy THEN 290 ELSE 256), 108, 60).
    END METHOD.

    /* Where the piPlace'th card (1 up) of the discard pile question is, nine to a row in two rows. */
    METHOD PUBLIC STATIC DominionBox DiscardChoiceBox(INPUT piPlace AS INTEGER):
        RETURN NEW DominionBox(130 + 60 * ((piPlace - 1) MODULO 9), 108 + 90 * INTEGER(TRUNCATE((piPlace - 1) / 9, 0)), 56, 80).
    END METHOD.

    /* The panel of the cards in play (412 x 120) and the log (224 x 120) below the status bar. */
    METHOD PUBLIC STATIC INTEGER InPlayX():
        RETURN 148.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER InPlayY():
        RETURN 252.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER LogX():
        RETURN 568.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER LogY():
        RETURN 252.
    END METHOD.

    /* The left edge of card i (1 up) of n cards in play: 60 apart from x 156, and more than 6 overlap evenly so the last is at x 496. */
    METHOD PUBLIC STATIC INTEGER InPlayCardX(INPUT piIndex AS INTEGER, INPUT piCount AS INTEGER):
        CheckIndex(piIndex, piCount).
        IF piCount <= 6 THEN RETURN 156 + 60 * (piIndex - 1).
        RETURN 156 + INTEGER(TRUNCATE((496 - 156) * (piIndex - 1) / (piCount - 1), 0)).
    END METHOD.

    METHOD PUBLIC STATIC INTEGER InPlayCardY():
        RETURN 270.
    END METHOD.

    /* The deck and the discard pile of the viewed player, and the row of the hand. */
    METHOD PUBLIC STATIC INTEGER DeckX():
        RETURN 8.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER DiscardX():
        RETURN 72.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER HandY():
        RETURN 392.
    END METHOD.

    /* The left edge of card i (1 up) of n in the hand: 64 apart from x 148 up to 10 cards, then spread evenly across the 644 cells so that the last card ends 4 cells from the edge (pitch (644 - 4 - 56) / (n - 1)). */
    METHOD PUBLIC STATIC INTEGER HandCardX(INPUT piIndex AS INTEGER, INPUT piCount AS INTEGER):
        CheckIndex(piIndex, piCount).
        IF piCount <= 10 THEN RETURN 148 + 64 * (piIndex - 1).
        RETURN 148 + INTEGER(TRUNCATE((644 - 4 - 56) * (piIndex - 1) / (piCount - 1), 0)).
    END METHOD.

    /* Where the zoom card of a hovered card goes, whichever card it is: at the right, over the log, clear of the buttons that end the phase
       and play the treasures. */
    METHOD PUBLIC STATIC INTEGER ZoomX():
        RETURN 660.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER ZoomY():
        RETURN 246.
    END METHOD.

    METHOD PRIVATE STATIC VOID CheckPlace(INPUT piPlace AS INTEGER):
        IF piPlace < 1 OR piPlace > 11 THEN UNDO, THROW NEW GridException("A kingdom pile is 1 to 11, not " + STRING(piPlace)).
    END METHOD.

    METHOD PRIVATE STATIC VOID CheckIndex(INPUT piIndex AS INTEGER, INPUT piCount AS INTEGER):
        IF piCount < 1 OR piIndex < 1 OR piIndex > piCount THEN UNDO, THROW NEW GridException("Card " + STRING(piIndex) + " of " + STRING(piCount) + " does not exist").
    END METHOD.

END CLASS.
