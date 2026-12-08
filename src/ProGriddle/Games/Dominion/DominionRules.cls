/* Every plain number of the rules in one place: hand size, the starting deck, the player limits, how many empty piles end the game, how big each pile of the supply is for a number of players. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionRules FINAL:

    /* Cards in a hand at the start of a turn. */
    METHOD PUBLIC STATIC INTEGER HandSize():
        RETURN 5.
    END METHOD.

    /* Coppers in each player's starting deck. */
    METHOD PUBLIC STATIC INTEGER StarterCoppers():
        RETURN 7.
    END METHOD.

    /* Estates in each player's starting deck. */
    METHOD PUBLIC STATIC INTEGER StarterEstates():
        RETURN 3.
    END METHOD.

    /* The most characters a player's name has, which is what fits on a plate. */
    METHOD PUBLIC STATIC INTEGER NameLength():
        RETURN 12.
    END METHOD.

    /* Kingdom piles in a game. */
    /* A limit no card's price reaches, for a question with no upper one. */
    METHOD PUBLIC STATIC INTEGER AnyCost():
        RETURN 99.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER KingdomSize():
        RETURN 10.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER MinPlayers():
        RETURN 2.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER MaxPlayers():
        RETURN 4.
    END METHOD.

    /* The game ends when this many supply piles are empty (or the Province pile is). */
    METHOD PUBLIC STATIC INTEGER EmptyPilesToEnd():
        RETURN 3.
    END METHOD.

    /* The Sun tokens put on a Prophecy: 5, 8 or 10 for 2, 3 or 4 players. */
    METHOD PUBLIC STATIC INTEGER SunsFor(INPUT piPlayers AS INTEGER):
        CASE piPlayers:
            WHEN 2 THEN RETURN 5.
            WHEN 3 THEN RETURN 8.
            OTHERWISE RETURN 10.
        END CASE.
    END METHOD.

    /* The cards a Sickness makes you discard. */
    METHOD PUBLIC STATIC INTEGER SicknessDiscard():
        RETURN 3.
    END METHOD.

    /* The hand size a Ronin draws up to. */
    METHOD PUBLIC STATIC INTEGER RoninHand():
        RETURN 7.
    END METHOD.

    /* The hand size a Militia makes the other players discard down to. */
    METHOD PUBLIC STATIC INTEGER MilitiaLimit():
        RETURN 3.
    END METHOD.

    /* How many cards a pile of piCard starts with in a game of piPlayers: coppers are 60 less the starting decks, silver 40, gold 30, victory cards 8 (two players) or 12, curses 10 for each player after the first, a kingdom card 10. */
    METHOD PUBLIC STATIC INTEGER PileSize(INPUT piCard AS INTEGER, INPUT piPlayers AS INTEGER):
        IF piPlayers < MinPlayers() OR piPlayers > MaxPlayers() THEN
            UNDO, THROW NEW GridException("A game has 2 to 4 players, not " + STRING(piPlayers)).
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper THEN RETURN 60 - StarterCoppers() * piPlayers.
            WHEN CardKind:Silver THEN RETURN 40.
            WHEN CardKind:Gold THEN RETURN 30.
            WHEN CardKind:Estate OR WHEN CardKind:Duchy OR WHEN CardKind:Province OR WHEN CardKind:Gardens THEN
                RETURN (IF piPlayers = 2 THEN 8 ELSE 12).
            WHEN CardKind:Curse THEN RETURN (piPlayers - 1) * 10.
            OTHERWISE RETURN 10.
        END CASE.
    END METHOD.

END CLASS.
