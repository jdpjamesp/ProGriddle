/* Ronin: draw until you have 7 cards in hand. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RoninEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER short = DominionRules:RoninHand() - poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total.
        IF short > 0 THEN poWorld:DrawCards(poWorld:ActiveSeat, short).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
    END METHOD.

END CLASS.
