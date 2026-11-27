/* Workshop: gain a card costing up to 4 coins. The player is asked which pile (nothing is asked when no pile has a card that cheap). */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.WorkshopEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        IF poWorld:AnyGainable(4) THEN
            poWorld:Ask(ChoiceKind:PickFromSupply, poWorld:ActiveSeat, INTEGER(CardKind:Workshop), 1, 1, 1, 4, "GAIN A CARD COSTING UP TO 4").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card = Picks:PickAt(pcPicks, 1).
        poWorld:GainCard(poAsked:Seat, card).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " gains " + CardInfo:Title(card)).
    END METHOD.

END CLASS.
