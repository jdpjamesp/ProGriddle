/* Feast: trash this card, then gain a card costing up to 5 coins. Played a second time by a Throne Room there is no card left to trash, but it still gains. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.FeastEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR CardZone played = poWorld:PlayerAt(poWorld:ActiveSeat):Played.
        VAR INTEGER pickedAt = played:FindCard(INTEGER(CardKind:Feast)).
        IF pickedAt > 0 THEN poWorld:TrashLoose(poWorld:ActiveSeat, played:TakeAt(pickedAt)).
        IF poWorld:AnyGainable(5) THEN
            poWorld:Ask(ChoiceKind:PickFromSupply, poWorld:ActiveSeat, INTEGER(CardKind:Feast), 1, 1, 1, 5, "GAIN A CARD COSTING UP TO 5").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card = Picks:PickAt(pcPicks, 1).
        poWorld:GainCard(poAsked:Seat, card).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " gains " + CardInfo:Title(card)).
    END METHOD.

END CLASS.
