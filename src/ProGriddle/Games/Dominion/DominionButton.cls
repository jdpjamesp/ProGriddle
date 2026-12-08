/* The buttons of the table screen: the one that lists the supply (Details), the one for the rules (Help), the one that plays every treasure (AutoPlay), the main one that ends the phase or the turn (Main), the one that pays off Debt (PayDebt, last in the list), the one that brings the human's hand back after viewing another player (BackToHand), and the ones of a dialog (Confirm, Skip, Undo). The rest belong to the other screens. */
ENUM ProGriddle.Games.Dominion.DominionButton:

    DEFINE ENUM Details = 0
                Help
                AutoPlay
                Main
                BackToHand
                Confirm
                Skip
                Undo
                Back
                Basics
                Close
                Resume
                NewGame
                PlayAgain
                MainMenu
                SeeDecks
                StartGame
                Shuffle
                PageUp
                PageDown
                Sound
                PayDebt.

END ENUM.
