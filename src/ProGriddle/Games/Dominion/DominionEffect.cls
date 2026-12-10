/* The kinds of animation over the table: the new turn banner, a card sliding from the hand into play, a card drawn from the deck, the sparkle and flight of a gained card, the riffle of a shuffle, a trashed card crumbling, the flash of a pile that ran out, the shake of something that cannot be done, the puff a Curse arrives in, a counter rolling to its new number and the hand closing up. Rising Sun adds a Sun leaving the Prophecy, the Prophecy waking, Debt landing and being paid, a Shadow card leaping from the deck, the Divine Wind (a move for each pile and one for the wind itself) and an Event being bought. */
ENUM ProGriddle.Games.Dominion.DominionEffect:

    DEFINE ENUM Banner = 1
                Slide
                DrawFlight
                GainFlight
                Riffle
                Crumble
                PileOut
                Shake
                CursePuff
                CounterRoll
                CloseUp
                SunLeaves
                ProphecyWakes
                DebtLands
                DebtPaid
                ShadowLeap
                WindPile
                WindBand
                EventBought.

END ENUM.
