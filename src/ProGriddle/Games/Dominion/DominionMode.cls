/* Which screen the player is on: the Title, the Setup of a new game, the Table (where the game is played, with any question as a dialog over it), the supply Details (every kingdom card at full size), Help, Paused, the Viewer of a pile of cards (the trash, a discard pile) and the End screen with the scores. */
ENUM ProGriddle.Games.Dominion.DominionMode:

    DEFINE ENUM Title = 0
                Setup
                Table
                Details
                Help
                Paused
                Viewer
                End.

END ENUM.
