/* The part of an attack card that happens to each other player. AttackFlow takes the players one at a time (letting a reaction block it first) and calls Hit for each one that is not blocked. */
USING ProGriddle.Games.Dominion.*.

INTERFACE ProGriddle.Games.Dominion.IAttackEffect:

    /* Applies the attack to the player in piSeat. Returns true when it put a question to that player (so the attack waits for the answer and carries on from the card's Answer), false when it is done with the player. */
    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER).

END INTERFACE.
