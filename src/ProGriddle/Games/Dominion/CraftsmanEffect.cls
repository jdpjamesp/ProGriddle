/* Craftsman: take 2 Debt, then gain a card costing up to 5 coins (a card with Debt in its cost is not "up to" anything). */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CraftsmanEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:TakeDebt(poWorld:ActiveSeat, 2).
        IF poWorld:AnyGainable(5) THEN
            poWorld:Ask(ChoiceKind:PickFromSupply, poWorld:ActiveSeat, INTEGER(CardKind:Craftsman), 1, 1, 1, 5, "GAIN A CARD COSTING UP TO 5").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card = Picks:PickAt(pcPicks, 1).
        poWorld:GainCard(poAsked:Seat, card).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " gains " + CardInfo:Title(card)).
    END METHOD.

END CLASS.
