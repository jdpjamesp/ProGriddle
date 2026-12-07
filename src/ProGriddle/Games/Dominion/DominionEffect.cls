/* The kinds of animation over the table: the new turn banner, a card sliding from the hand into play, a card drawn from the deck, the sparkle and flight of a gained card, the riffle of a shuffle, a trashed card crumbling, the flash of a pile that ran out and the shake of something that cannot be done. */
ENUM ProGriddle.Games.Dominion.DominionEffect:

    DEFINE ENUM Banner = 1
                Slide
                DrawFlight
                GainFlight
                Riffle
                Crumble
                PileOut
                Shake.

END ENUM.
