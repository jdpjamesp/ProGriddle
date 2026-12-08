/* The score at the end of the game: the victory points of every card a player owns (Estates, Duchies and Provinces up, Curses down, and for each Gardens a point for every 10 cards owned), and who won. The tie break is the player who took fewer turns, and players still level share the win. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.Scoring FINAL:

    /* The victory points of every card the seat owns, in the deck, hand, discard pile and played cards. */
    METHOD PUBLIC STATIC INTEGER ScoreOf(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR INTEGER total.
        VAR DominionPlayer who = poWorld:PlayerAt(piSeat).
        total = SumZone(who:Deck) + SumZone(who:Hand) + SumZone(who:Discard) + SumZone(who:Played) + SumZone(who:Bided) + SumZone(who:Coming)
              + who:OwnedCount(INTEGER(CardKind:Gardens)) * INTEGER(TRUNCATE(who:OwnedTotal() / 10, 0)).
        RETURN total.
    END METHOD.

    /* The place of a seat, 1 for a winner. A player is ahead of another with a higher score, or the same score in fewer turns. Players level in both share a place. */
    METHOD PUBLIC STATIC INTEGER RankOf(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR INTEGER other.
        VAR INTEGER ahead.
        VAR INTEGER myScore = ScoreOf(poWorld, piSeat).
        VAR INTEGER myTurns = poWorld:PlayerAt(piSeat):Turns.
        DO other = 1 TO poWorld:PlayerCount:
            IF other <> piSeat THEN
            DO:
                IF ScoreOf(poWorld, other) > myScore THEN ahead = ahead + 1.
                ELSE IF ScoreOf(poWorld, other) = myScore AND poWorld:PlayerAt(other):Turns < myTurns THEN ahead = ahead + 1.
            END.
        END.
        RETURN ahead + 1.
    END METHOD.

    METHOD PRIVATE STATIC INTEGER SumZone(INPUT poZone AS CardZone):
        VAR INTEGER i.
        VAR INTEGER total.
        DO i = 1 TO poZone:Total:
            total = total + CardInfo:Points(poZone:CardAt(i)).
        END.
        RETURN total.
    END METHOD.

END CLASS.
