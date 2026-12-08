/* The sounds of Dominion. A member's number is its cue in the SoundBank and its name is its file in the Sounds folder
   (tools/gen-dominion-sounds.py makes them). The A, B and C of a sound are variations of it, taken in turn. */
ENUM ProGriddle.Games.Dominion.DominionCue:

    DEFINE ENUM CardPlayA = 1
                CardPlayB
                CardPlayC
                DrawA
                DrawB
                DrawC
                CoinA
                CoinB
                Discard
                Shuffle
                Trash
                Buy
                Gain
                Curse
                Attack
                Blocked
                PileOut
                YourTurn
                Refused
                Click
                Win
                Lose.

END ENUM.
