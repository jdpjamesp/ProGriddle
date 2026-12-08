/* Rice Broker: +1 action, then trash a card from your hand. A Treasure gives +2 cards and an Action +5 (a card that is both gives both). */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RiceBrokerEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:Actions = poWorld:Actions + 1.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:RiceBroker), 1, 1, 1, 0, "TRASH A CARD FROM YOUR HAND").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card = poWorld:TrashFromHand(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " trashes " + CardInfo:Title(card)).
        IF CardInfo:IsTreasure(card) THEN poWorld:DrawCards(poAsked:Seat, 2).
        IF CardInfo:IsAction(card) THEN poWorld:DrawCards(poAsked:Seat, 5).
    END METHOD.

END CLASS.
