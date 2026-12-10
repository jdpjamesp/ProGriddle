/* A computer player's mind, kept by DominionGame for each computer seat. The game asks it one question at a time, and the brain only reads the world (it never changes it): which action card to play, which Event and what card to buy, and the answer to a pending choice. A brain is given to a seat when the player is added, and a seat with no brain is the human. */
USING ProGriddle.Games.Dominion.*.

INTERFACE ProGriddle.Games.Dominion.IBrain:

    /* The hand position (1 up) of the action card to play, or 0 to play no more actions. Asked only when an action can be played. */
    METHOD PUBLIC INTEGER ChooseAction(INPUT poWorld AS DominionWorld).

    /* The card to buy with the coins and buys left, as INTEGER(CardKind:Name), or ? to buy nothing and end the turn. */
    METHOD PUBLIC INTEGER ChooseBuy(INPUT poWorld AS DominionWorld).

    /* The Event to buy now, as INTEGER(EventKind:Name), or ? for none. Asked before ChooseBuy, while there are buys left and no Debt. */
    METHOD PUBLIC INTEGER ChooseEvent(INPUT poWorld AS DominionWorld).

    /* The answer to poWorld:Pending, in the form Turn:Choose takes: a comma list of hand positions, the card number of a pile, or the number of the option. */
    METHOD PUBLIC CHARACTER Answer(INPUT poWorld AS DominionWorld).

END INTERFACE.
