/* River Shrine: trash up to 2 cards. At the start of Clean-up, if you gained nothing in your Buy phase, gain a card costing up to 4 Coins. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RiverShrineEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:ShrinePlays = poWorld:ShrinePlays + 1.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:RiverShrine), 1, 0, 2, 0, "TRASH UP TO 2 CARDS").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER card.
        VAR CHARACTER ordered.
        VAR CHARACTER who = poWorld:PlayerAt(poAsked:Seat):PlayerName.
        IF poAsked:Stage = 1 THEN
        DO:
            ordered = Picks:HighestFirst(pcPicks).
            DO i = 1 TO Picks:Entries(pcPicks):
                card = poWorld:TrashFromHand(poAsked:Seat, INTEGER(ENTRY(i, ordered))).
                poWorld:Say(who + " trashes " + CardInfo:Title(card)).
            END.
            RETURN.
        END.
        card = Picks:PickAt(pcPicks, 1).
        poWorld:GainCard(poAsked:Seat, card).
        poWorld:Say(who + " gains " + CardInfo:Title(card)).
    END METHOD.

END CLASS.
