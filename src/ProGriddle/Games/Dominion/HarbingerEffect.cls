/* Harbinger: +1 Card, +1 Action, then look through the discard pile and you may put a card from it onto your deck. The question is a pick of
   one card number from the discard pile, or none. Nothing is asked when the discard pile is empty. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.HarbingerEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER seat = poWorld:ActiveSeat.
        poWorld:DrawCards(seat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        IF poWorld:PlayerAt(seat):Discard:Total > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromDiscard, seat, INTEGER(CardKind:Harbinger), 1, 0, 1, 0, "PUT A CARD FROM YOUR DISCARD PILE ONTO YOUR DECK").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR DominionPlayer who = poWorld:PlayerAt(poAsked:Seat).
        VAR INTEGER card.
        IF Picks:Entries(pcPicks) = 0 THEN RETURN.
        card = Picks:PickAt(pcPicks, 1).
        who:Deck:AddCard(who:Discard:TakeAt(who:Discard:FindCard(card))).
        poWorld:Say(who:PlayerName + " puts " + CardInfo:Title(card) + " onto the deck").
    END METHOD.

END CLASS.
