/* Mountain Shrine: +2 Coins. You may trash a card. Then, if there is any Action card in the trash, +2 Cards. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.MountainShrineEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:Coins = poWorld:Coins + 2.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:MountainShrine), 1, 0, 1, 0, "YOU MAY TRASH A CARD").
        ELSE Reward(poWorld).
    END METHOD.

    METHOD PRIVATE VOID Reward(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        DO i = 1 TO poWorld:TrashPile:Total:
            IF CardInfo:IsAction(poWorld:TrashPile:CardAt(i)) THEN
            DO:
                poWorld:DrawCards(poWorld:ActiveSeat, 2).
                RETURN.
            END.
        END.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card.
        IF Picks:Entries(pcPicks) > 0 THEN
        DO:
            card = poWorld:TrashFromHand(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
            poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " trashes " + CardInfo:Title(card)).
        END.
        Reward(poWorld).
    END METHOD.

END CLASS.
