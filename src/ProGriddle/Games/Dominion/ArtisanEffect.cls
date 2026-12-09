/* Artisan: gain a card costing up to 5 Coins to your hand, then put a card from your hand onto your deck. Two questions: the pile (stage 1,
   skipped when no pile is cheap enough) and the card to put back (stage 2, skipped with an empty hand). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ArtisanEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        IF poWorld:AnyGainable(5) THEN
            poWorld:Ask(ChoiceKind:PickFromSupply, poWorld:ActiveSeat, INTEGER(CardKind:Artisan), 1, 1, 1, 5, "GAIN A CARD COSTING UP TO 5 TO YOUR HAND").
        ELSE AskToPutBack(poWorld, poWorld:ActiveSeat).
    END METHOD.

    METHOD PRIVATE VOID AskToPutBack(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        IF poWorld:PlayerAt(piSeat):Hand:Total > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, piSeat, INTEGER(CardKind:Artisan), 2, 1, 1, 0, "PUT A CARD FROM YOUR HAND ONTO YOUR DECK").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card.
        VAR CHARACTER who = poWorld:PlayerAt(poAsked:Seat):PlayerName.
        CASE poAsked:Stage:
            WHEN 1 THEN
            DO:
                card = Picks:PickAt(pcPicks, 1).
                poWorld:GainToHand(poAsked:Seat, card).
                poWorld:Say(who + " gains " + CardInfo:Title(card) + " to the hand").
                AskToPutBack(poWorld, poAsked:Seat).
            END.
            OTHERWISE
            DO:
                card = poWorld:PutOnDeck(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
                poWorld:Say(who + " puts a card onto the deck").
            END.
        END CASE.
    END METHOD.

END CLASS.
