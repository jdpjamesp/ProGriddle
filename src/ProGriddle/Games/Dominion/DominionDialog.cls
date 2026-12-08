/* The question the screen is putting to the human, if any: none, a pick from the hand (a panel over the dimmed table), a pick from the supply (the status bar asks and the piles answer), a reaction to an attack, a choice between two options, a choice of several options out of a list, or a choice about cards that are shown. */
ENUM ProGriddle.Games.Dominion.DominionDialog:

    DEFINE ENUM NoDialog = 0
                FromHand
                FromSupply
                React
                Option
                Reveal
                Several.

END ENUM.
