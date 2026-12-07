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
            OTHERWISE RETURN (IF asked:Source = INTEGER(CardKind:Moat) THEN DominionDialog:React ELSE DominionDialog:Option).
        END CASE.
    END METHOD.

    /* Where a button of a dialog is, or unknown when that dialog has no such button. A pick from the supply has none of its own: it uses the table's main button. */
    METHOD PUBLIC STATIC DominionBox ButtonBox(INPUT poDialog AS DominionDialog, INPUT poButton AS DominionButton):
        VAR DominionBox found.
        CASE poDialog:
            WHEN DominionDialog:FromHand THEN
                CASE poButton:
                    WHEN DominionButton:Confirm THEN found = NEW DominionBox(296, 336, 180, 24).
                    WHEN DominionButton:Skip THEN found = NEW DominionBox(484, 336, 120, 24).
                    WHEN DominionButton:Undo THEN found = NEW DominionBox(612, 336, 120, 24).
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
        END CASE.
        RETURN found.
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER ConfirmLabel(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        VAR PendingChoice asked = poGame:World:Pending.
        VAR INTEGER picked = Picks:Entries(poUi:Picks).
        CASE DialogOf(poGame):
            WHEN DominionDialog:React THEN RETURN "SHOW MOAT".
            WHEN DominionDialog:Option THEN RETURN "YES".
            WHEN DominionDialog:FromHand THEN
                CASE CardKind:GetEnum(asked:Source):
                    WHEN CardKind:Cellar THEN RETURN SUBSTITUTE("DISCARD &1, DRAW &1", picked).
                    WHEN CardKind:Remodel THEN
                    DO:
                        IF picked = 0 THEN RETURN "TRASH A CARD".
                        RETURN "TRASH " + CAPS(CardInfo:Title(poGame:World:PlayerAt(asked:Seat):Hand:CardAt(Picks:PickAt(poUi:Picks, 1)))).
                    END.
                    OTHERWISE RETURN SUBSTITUTE("DISCARD &1", picked).
                END CASE.
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

    /* True when the picks made so far are an answer the card will take. */
    METHOD PUBLIC STATIC LOGICAL ConfirmEnabled(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        VAR PendingChoice asked = poGame:World:Pending.
        VAR INTEGER picked = Picks:Entries(poUi:Picks).
        CASE DialogOf(poGame):
            WHEN DominionDialog:React OR WHEN DominionDialog:Option THEN RETURN TRUE.
            WHEN DominionDialog:FromHand THEN RETURN picked >= asked:MinPicks AND picked <= asked:MaxPicks.
            OTHERWISE RETURN FALSE.
        END CASE.
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER SkipLabel(INPUT poGame AS DominionGame):
        CASE DialogOf(poGame):
            WHEN DominionDialog:React OR WHEN DominionDialog:Option THEN RETURN "NO".
            WHEN DominionDialog:FromHand THEN RETURN (IF poGame:World:Pending:MinPicks = 0 THEN "NONE" ELSE "").
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

    /* The words beside the buttons when more cards must be picked ("PICK 1 MORE"), or empty. */
    METHOD PUBLIC STATIC CHARACTER MoreWanted(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        VAR INTEGER short.
        IF DialogOf(poGame) <> DominionDialog:FromHand THEN RETURN "".
        short = poGame:World:Pending:MinPicks - Picks:Entries(poUi:Picks).
        RETURN (IF short > 0 THEN SUBSTITUTE("PICK &1 MORE", short) ELSE "").
    END METHOD.

END CLASS.
