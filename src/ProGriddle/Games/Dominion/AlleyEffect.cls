/* Alley: +1 Card, +1 Action, then discard a card from the hand. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.AlleyEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:Alley), 1, 1, 1, 0, "DISCARD A CARD").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card = poWorld:PlayerAt(poAsked:Seat):Hand:CardAt(Picks:PickAt(pcPicks, 1)).
        poWorld:DiscardFromHand(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " discards " + CardInfo:Title(card)).
    END METHOD.

END CLASS.
