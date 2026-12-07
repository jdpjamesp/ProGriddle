/* Bureaucrat: gain a Silver onto your deck. Each other player puts a Victory card from their hand onto their deck (choosing when they hold different ones), or shows that they have none. An attack. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.BureaucratEffect FINAL IMPLEMENTS ICardEffect, IAttackEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:GainToDeck(poWorld:ActiveSeat, INTEGER(CardKind:Silver)).
        AttackFlow:Start(poWorld, INTEGER(CardKind:Bureaucrat)).
    END METHOD.

    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER firstAt.
        VAR LOGICAL differing.
        VAR CardZone hand = poWorld:PlayerAt(piSeat):Hand.
        DO i = 1 TO hand:Total:
            IF CardInfo:Matches(hand:CardAt(i), CardFilter:VictoryCards) THEN
            DO:
                IF firstAt = 0 THEN firstAt = i.
                ELSE IF hand:CardAt(i) <> hand:CardAt(firstAt) THEN differing = TRUE.
            END.
        END.
        IF firstAt = 0 THEN
        DO:
            poWorld:Say(poWorld:PlayerAt(piSeat):PlayerName + " shows no Victory card").
            RETURN FALSE.
        END.
        IF NOT differing THEN
        DO:
            Surrender(poWorld, piSeat, firstAt).
            RETURN FALSE.
        END.
        poWorld:Ask(ChoiceKind:PickFromHand, piSeat, INTEGER(CardKind:Bureaucrat), 2, 1, 1, 0, "PUT A VICTORY CARD ON YOUR DECK").
        poWorld:Pending:Filter = CardFilter:VictoryCards.
        RETURN TRUE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        Surrender(poWorld, poAsked:Seat, Picks:PickAt(pcPicks, 1)).
        AttackFlow:Proceed(poWorld).
    END METHOD.

    METHOD PRIVATE VOID Surrender(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER, INPUT piPosition AS INTEGER):
        VAR INTEGER card = poWorld:PutOnDeck(piSeat, piPosition).
        poWorld:Say(poWorld:PlayerAt(piSeat):PlayerName + " puts " + CardInfo:Title(card) + " on the deck").
    END METHOD.

END CLASS.
