/* What an action card does. Play runs when the active player has just played the card (it is already in the played cards, the action is already spent), and may put a question with World:Ask. Answer runs when that question has been answered: poAsked is the question, pcPicks the answer. An effect with no question has an Answer that is never called. */
USING ProGriddle.Games.Dominion.*.

INTERFACE ProGriddle.Games.Dominion.ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld).

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER).

END INTERFACE.
