/* The sounds of Dominion. A member's number is its cue in the SoundBank and its name is its file in the Sounds folder
   (tools/gen-dominion-sounds.py makes them). The A, B and C of a sound are variations of it, taken in turn.
   Rising Sun has a set of its own (the files in Sounds/Rising), kept in the bank at the cue's number plus DominionSounds:RisingOffset. The
   members after Lose are the moments only Rising Sun has, so they are only ever played from that set. */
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
                Lose
                SunTaken
                ProphecyWakes
                DebtTaken
                DebtPaid
                EventBought
                DivineWind
                ShadowPlay.

END ENUM.
