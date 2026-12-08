/* Where the buttons and chips of the screens that are not the table are (section 8.5 of the design), so the painter and the input use the same
   numbers. Unknown means that the screen has no such button. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionPages FINAL:

    METHOD PUBLIC STATIC DominionBox ButtonBox(INPUT poMode AS DominionMode, INPUT poButton AS DominionButton):
        VAR DominionBox found.
        CASE poMode:
            WHEN DominionMode:Setup THEN
                CASE poButton:
                    WHEN DominionButton:Back THEN found = NEW DominionBox(16, 420, 120, 28).
                    WHEN DominionButton:StartGame THEN found = NEW DominionBox(584, 412, 200, 40).
                    WHEN DominionButton:Details THEN found = NEW DominionBox(414, 306, 160, 24).
                    WHEN DominionButton:Shuffle THEN found = NEW DominionBox(610, 306, 160, 24).
                END CASE.
            WHEN DominionMode:Details THEN
                CASE poButton:
                    WHEN DominionButton:Basics THEN found = NEW DominionBox(48, 424, 160, 24).
                    WHEN DominionButton:Back THEN found = NEW DominionBox(632, 424, 120, 24).
                END CASE.
            WHEN DominionMode:Help THEN
                IF poButton = DominionButton:Back THEN found = NEW DominionBox(340, 446, 120, 24).
            WHEN DominionMode:Paused THEN
                CASE poButton:
                    WHEN DominionButton:Resume THEN found = NEW DominionBox(304, 160, 192, 24).
                    WHEN DominionButton:Help THEN found = NEW DominionBox(304, 194, 192, 24).
                    WHEN DominionButton:Details THEN found = NEW DominionBox(304, 228, 192, 24).
                    WHEN DominionButton:NewGame THEN found = NEW DominionBox(304, 262, 192, 24).
                    WHEN DominionButton:MainMenu THEN found = NEW DominionBox(304, 296, 192, 24).
                    WHEN DominionButton:Sound THEN found = NEW DominionBox(304, 330, 192, 24).
                END CASE.
            WHEN DominionMode:Viewer THEN
                CASE poButton:
                    WHEN DominionButton:Close THEN found = NEW DominionBox(588, 398, 112, 24).
                    WHEN DominionButton:PageUp THEN found = NEW DominionBox(698, 74, 16, 16).
                    WHEN DominionButton:PageDown THEN found = NEW DominionBox(698, 370, 16, 16).
                END CASE.
            WHEN DominionMode:End THEN
                CASE poButton:
                    WHEN DominionButton:SeeDecks THEN found = NEW DominionBox(160, 404, 140, 24).
                    WHEN DominionButton:PlayAgain THEN found = NEW DominionBox(330, 404, 140, 24).
                    WHEN DominionButton:MainMenu THEN found = NEW DominionBox(500, 404, 140, 24).
                END CASE.
        END CASE.
        RETURN found.
    END METHOD.

    /* The chip for a number of opponents (1 to 3) on the setup screen. */
    METHOD PUBLIC STATIC DominionBox OpponentChip(INPUT piOpponents AS INTEGER):
        RETURN NEW DominionBox(110 + 44 * (piOpponents - 1), 56, 40, 18).
    END METHOD.

    /* The human's row on the setup screen, which is clicked to type a name. */
    METHOD PUBLIC STATIC DominionBox NameBox():
        RETURN NEW DominionBox(24, 84, 356, 54).
    END METHOD.

    /* The chip for a level (1 to 3) of the opponent in a seat (2 to 4). */
    METHOD PUBLIC STATIC DominionBox LevelChip(INPUT piSeat AS INTEGER, INPUT piLevel AS INTEGER):
        RETURN NEW DominionBox(74 + 62 * (piLevel - 1), 84 + 62 * (piSeat - 1) + 30, 58, 18).
    END METHOD.

    /* The chip for a set of kingdom cards of the chosen variant (1 onwards). */
    METHOD PUBLIC STATIC DominionBox KingdomChip(INPUT piKingdom AS INTEGER):
        RETURN NEW DominionBox(412 + 91 * (piKingdom - 1), 58, 87, 18).
    END METHOD.

    /* The chip for a variant (1 classic, 2 Rising Sun). */
    METHOD PUBLIC STATIC DominionBox VariantChip(INPUT piVariant AS INTEGER):
        RETURN NEW DominionBox(592 + 98 * (piVariant - 1), 12, 94, 18).
    END METHOD.

    /* The chip for a pace (1 to 4). */
    METHOD PUBLIC STATIC DominionBox PaceChip(INPUT piPace AS INTEGER):
        RETURN NEW DominionBox(160 + 84 * (piPace - 1), 362, 80, 20).
    END METHOD.

    /* The switch that makes the opponents adapt to the human. */
    METHOD PUBLIC STATIC DominionBox AdaptChip():
        RETURN NEW DominionBox(266, 56, 110, 18).
    END METHOD.

    /* The chip for how much to animate (1 to 3). */
    METHOD PUBLIC STATIC DominionBox AnimationChip(INPUT piAnimation AS INTEGER):
        RETURN NEW DominionBox(590 + 62 * (piAnimation - 1), 362, 58, 20).
    END METHOD.

END CLASS.
