/* Moneylender: you may trash a Copper from your hand for +3 Coins. Nothing is asked without a Copper. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.MoneylenderEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        IF poWorld:CountInHand(poWorld:ActiveSeat, CardFilter:CopperCards) = 0 THEN RETURN.
        poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:Moneylender), 1, 0, 1, 0, "TRASH A COPPER FOR +3 COINS?").
        poWorld:Pending:Filter = CardFilter:CopperCards.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        IF Picks:Entries(pcPicks) = 0 THEN RETURN.
        poWorld:TrashFromHand(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
        poWorld:Coins = poWorld:Coins + 3.
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " trashes Copper for 3 coins").
    END METHOD.

END CLASS.
