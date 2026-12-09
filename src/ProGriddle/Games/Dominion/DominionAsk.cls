/* What the screen asks the human and what the dialog's buttons say, worked out from the game and the screen state with nothing drawn, so the
   painter that shows a dialog and the input that clicks it agree: which dialog is open, where its buttons are, their labels and whether they
   may be used. Confirm is the button that goes on (for a reaction or an option it is option 1), Skip the one that picks nothing (or option
   2), Undo the one that takes the picks back. An empty label means the dialog has no such button. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionAsk FINAL:

    /* The dialog open for the question waiting on a human, or NoDialog (no question, or a computer is answering it). */
    METHOD PUBLIC STATIC DominionDialog DialogOf(INPUT poGame AS DominionGame):
        VAR PendingChoice asked = poGame:World:Pending.
        IF NOT VALID-OBJECT(asked) OR poGame:World:GameOver THEN RETURN DominionDialog:NoDialog.
        IF NOT poGame:IsHuman(asked:Seat) THEN RETURN DominionDialog:NoDialog.
        CASE asked:Kind:
            WHEN ChoiceKind:PickFromHand THEN RETURN DominionDialog:FromHand.
            WHEN ChoiceKind:PickFromSupply THEN RETURN DominionDialog:FromSupply.
            WHEN ChoiceKind:PickFromDiscard THEN RETURN DominionDialog:FromDiscard.
            OTHERWISE
            DO:
                IF asked:Source = INTEGER(CardKind:Moat) THEN RETURN DominionDialog:React.
                IF asked:MaxPicks > 1 THEN RETURN DominionDialog:Several.
                RETURN (IF LENGTH(asked:Shown) > 0 THEN DominionDialog:Reveal ELSE DominionDialog:Option).
            END.
        END CASE.
    END METHOD.

    /* Where a button of the dialog open now is: as ButtonBox, but the Sickness question has its own, bigger, buttons. */
    METHOD PUBLIC STATIC DominionBox ButtonBoxFor(INPUT poGame AS DominionGame, INPUT poButton AS DominionButton):
        VAR DominionDialog dialog = DialogOf(poGame).
        IF dialog = DominionDialog:Option AND poGame:World:Pending:Source = INTEGER(CardKind:SicknessAsk) THEN
            CASE poButton:
                WHEN DominionButton:Confirm THEN RETURN NEW DominionBox(352, 262, 180, 56).
                WHEN DominionButton:Skip THEN RETURN NEW DominionBox(540, 262, 180, 56).
                OTHERWISE RETURN ?.
            END CASE.
        RETURN ButtonBox(dialog, poButton).
    END METHOD.

    /* Where a button of a dialog is, or unknown when that dialog has no such button. A pick from the supply has none of its own: it uses the table's main button. */
    METHOD PUBLIC STATIC DominionBox ButtonBox(INPUT poDialog AS DominionDialog, INPUT poButton AS DominionButton):
        VAR DominionBox found.
        CASE poDialog:
            WHEN DominionDialog:FromHand THEN
                CASE poButton:
                    /* all left of the zoom card */
                    WHEN DominionButton:Confirm THEN found = NEW DominionBox(296, 336, 160, 24).
                    WHEN DominionButton:Skip THEN found = NEW DominionBox(462, 336, 100, 24).
                    WHEN DominionButton:Undo THEN found = NEW DominionBox(568, 336, 88, 24).
                END CASE.
            WHEN DominionDialog:React THEN
                CASE poButton:
                    WHEN DominionButton:Confirm THEN found = NEW DominionBox(136, 304, 248, 40).
                    WHEN DominionButton:Skip THEN found = NEW DominionBox(416, 304, 248, 40).
                END CASE.
            WHEN DominionDialog:Option THEN
                CASE poButton:
                    WHEN DominionButton:Confirm THEN found = NEW DominionBox(220, 220, 172, 56).
                    WHEN DominionButton:Skip THEN found = NEW DominionBox(408, 220, 172, 56).
                END CASE.
            WHEN DominionDialog:Reveal THEN
                CASE poButton:
                    WHEN DominionButton:Confirm THEN found = NEW DominionBox(220, 332, 172, 40).
                    WHEN DominionButton:Skip THEN found = NEW DominionBox(408, 332, 172, 40).
                END CASE.
            WHEN DominionDialog:FromDiscard THEN
                CASE poButton:
                    WHEN DominionButton:Confirm THEN found = NEW DominionBox(200, 316, 184, 40).
                    WHEN DominionButton:Skip THEN found = NEW DominionBox(416, 316, 184, 40).
                END CASE.
            WHEN DominionDialog:Several THEN
                CASE poButton:
                    /* the zoom card on the left, then four toggle tiles in two columns, then the two buttons */
                    WHEN DominionButton:Option1 THEN found = NEW DominionBox(280, 100, 184, 44).
                    WHEN DominionButton:Option2 THEN found = NEW DominionBox(472, 100, 184, 44).
                    WHEN DominionButton:Option3 THEN found = NEW DominionBox(280, 152, 184, 44).
                    WHEN DominionButton:Option4 THEN found = NEW DominionBox(472, 152, 184, 44).
                    WHEN DominionButton:Confirm THEN found = NEW DominionBox(280, 316, 184, 40).
                    WHEN DominionButton:Undo THEN found = NEW DominionBox(472, 316, 184, 40).
                END CASE.
        END CASE.
        RETURN found.
    END METHOD.

    /* How many different cards the discard pile of the player asked holds: the cards the Harbinger dialog shows, one each, lowest card number first. */
    METHOD PUBLIC STATIC INTEGER DiscardKinds(INPUT poGame AS DominionGame):
        VAR INTEGER card.
        VAR INTEGER found.
        VAR CardZone pile = poGame:World:PlayerAt(poGame:World:Pending:Seat):Discard.
        DO card = 0 TO INTEGER(CardKind:Poacher):
            IF pile:CountOf(card) > 0 THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* The card number of the piPlace'th kind (1 up) of the discard pile, unknown when there is no such place. */
    METHOD PUBLIC STATIC INTEGER DiscardKindAt(INPUT poGame AS DominionGame, INPUT piPlace AS INTEGER):
        VAR INTEGER card.
        VAR INTEGER found.
        VAR CardZone pile = poGame:World:PlayerAt(poGame:World:Pending:Seat):Discard.
        DO card = 0 TO INTEGER(CardKind:Poacher):
            IF pile:CountOf(card) > 0 THEN
            DO:
                found = found + 1.
                IF found = piPlace THEN RETURN card.
            END.
        END.
        RETURN ?.
    END METHOD.

    /* The words of option 1 to 4 of a card that lets you choose two of them. */
    METHOD PUBLIC STATIC CHARACTER OptionLabel(INPUT piOption AS INTEGER):
        RETURN ENTRY(piOption, "+2 ACTIONS,+2 COINS,THE OTHERS GAIN A CURSE,GAIN A SILVER").
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER ConfirmLabel(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        VAR PendingChoice asked = poGame:World:Pending.
        VAR INTEGER picked = Picks:Entries(poUi:Picks).
        CASE DialogOf(poGame):
            WHEN DominionDialog:React THEN RETURN "SHOW MOAT".
            WHEN DominionDialog:Option THEN RETURN (IF asked:Source = INTEGER(CardKind:SicknessAsk) THEN "TAKE A CURSE" ELSE "YES").
            WHEN DominionDialog:Several THEN RETURN "CONFIRM".
            WHEN DominionDialog:FromDiscard THEN RETURN "PUT ON DECK".
            WHEN DominionDialog:Reveal THEN RETURN RevealLabel(asked, 1).
            WHEN DominionDialog:FromHand THEN
                CASE CardKind:GetEnum(asked:Source):
                    WHEN CardKind:Cellar THEN RETURN SUBSTITUTE("DISCARD &1, DRAW &1", picked).
                    WHEN CardKind:Remodel OR WHEN CardKind:Mine OR WHEN CardKind:Moneylender OR WHEN CardKind:Change OR WHEN CardKind:RiceBroker
                    OR WHEN CardKind:Tanuki OR WHEN CardKind:MountainShrine THEN
                        RETURN (IF picked = 0 THEN "TRASH A CARD" ELSE "TRASH " + PickedTitle(poGame, poUi)).
                    WHEN CardKind:ThroneRoom THEN RETURN (IF picked = 0 THEN "PLAY IT TWICE" ELSE PickedTitle(poGame, poUi) + " TWICE").
                    WHEN CardKind:Chapel OR WHEN CardKind:RiverShrine THEN RETURN SUBSTITUTE("TRASH &1", picked).
                    WHEN CardKind:Bureaucrat THEN RETURN "PUT ON YOUR DECK".
                    WHEN CardKind:EventAsk THEN
                    DO:
                        IF TRUNCATE(asked:Stage / 10, 0) = INTEGER(EventKind:Practice) THEN RETURN (IF picked = 0 THEN "PLAY IT TWICE" ELSE PickedTitle(poGame, poUi) + " TWICE").
                        RETURN SUBSTITUTE("TRASH &1", picked).
                    END.
                    OTHERWISE RETURN SUBSTITUTE("DISCARD &1", picked).
                END CASE.
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

    /* The words of option 1 or 2 about cards that are shown. */
    METHOD PRIVATE STATIC CHARACTER RevealLabel(INPUT poAsked AS PendingChoice, INPUT piOption AS INTEGER):
        CASE CardKind:GetEnum(poAsked:Source):
            WHEN CardKind:Library THEN RETURN ENTRY(piOption, "SET IT ASIDE,KEEP IT").
            WHEN CardKind:Spy THEN RETURN ENTRY(piOption, "DISCARD IT,PUT IT BACK").
            WHEN CardKind:Thief THEN
            DO:
                IF poAsked:Stage = 1 THEN RETURN "TRASH " + CAPS(CardInfo:Title(INTEGER(ENTRY(piOption, poAsked:Shown)))).
                RETURN ENTRY(piOption, "KEEP IT,LEAVE IT").
            END.
            OTHERWISE RETURN ENTRY(piOption, "YES,NO").
        END CASE.
    END METHOD.

    METHOD PRIVATE STATIC CHARACTER PickedTitle(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        RETURN CAPS(CardInfo:Title(poGame:World:CardInReach(poGame:World:Pending:Seat, Picks:PickAt(poUi:Picks, 1)))).
    END METHOD.

    /* True when the picks made so far are an answer the card will take. */
    METHOD PUBLIC STATIC LOGICAL ConfirmEnabled(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        VAR PendingChoice asked = poGame:World:Pending.
        VAR INTEGER picked = Picks:Entries(poUi:Picks).
        CASE DialogOf(poGame):
            WHEN DominionDialog:React OR WHEN DominionDialog:Option OR WHEN DominionDialog:Reveal THEN RETURN TRUE.
            /* where picking nothing is allowed that is the NONE button's job, except for a Cellar, which may swap no cards */
            WHEN DominionDialog:FromHand THEN
                RETURN picked >= asked:MinPicks AND picked <= asked:MaxPicks AND (picked > 0 OR asked:Source = INTEGER(CardKind:Cellar))
                       AND (NOT asked:AllOrNone OR picked = asked:MaxPicks).
            WHEN DominionDialog:Several THEN RETURN picked = asked:MinPicks.
            WHEN DominionDialog:FromDiscard THEN RETURN picked = 1.
            OTHERWISE RETURN FALSE.
        END CASE.
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER SkipLabel(INPUT poGame AS DominionGame):
        CASE DialogOf(poGame):
            WHEN DominionDialog:React THEN RETURN "NO".
            WHEN DominionDialog:Option THEN RETURN (IF poGame:World:Pending:Source = INTEGER(CardKind:SicknessAsk) THEN "DISCARD 3" ELSE "NO").
            WHEN DominionDialog:Reveal THEN RETURN RevealLabel(poGame:World:Pending, 2).
            WHEN DominionDialog:FromHand THEN RETURN (IF poGame:World:Pending:MinPicks = 0 THEN "NONE" ELSE "").
            WHEN DominionDialog:FromDiscard THEN RETURN "NONE".
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

    /* The words beside the buttons when more cards must be picked ("PICK 1 MORE"), or empty. */
    METHOD PUBLIC STATIC CHARACTER MoreWanted(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        VAR INTEGER short.
        VAR INTEGER picked = Picks:Entries(poUi:Picks).
        VAR DominionDialog dialog = DialogOf(poGame).
        IF dialog <> DominionDialog:FromHand AND dialog <> DominionDialog:Several THEN RETURN "".
        short = poGame:World:Pending:MinPicks - picked.
        /* both or neither: one picked is not an answer */
        IF poGame:World:Pending:AllOrNone AND picked > 0 THEN short = poGame:World:Pending:MaxPicks - picked.
        RETURN (IF short > 0 THEN SUBSTITUTE("PICK &1 MORE", short) ELSE "").
    END METHOD.

END CLASS.
