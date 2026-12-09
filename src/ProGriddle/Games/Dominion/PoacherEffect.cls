/* Poacher: +1 Card, +1 Action, +1 Coin, then discard a card for every empty pile of the supply. A hand with no more cards than that is discarded
   whole without a question, otherwise the player picks which cards go. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.PoacherEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER seat = poWorld:ActiveSeat.
        VAR INTEGER owed.
        VAR INTEGER i.
        poWorld:DrawCards(seat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        poWorld:Coins = poWorld:Coins + 1.
        owed = MINIMUM(poWorld:EmptyPiles(), poWorld:PlayerAt(seat):Hand:Total).
        IF owed = 0 THEN RETURN.
        IF owed = poWorld:PlayerAt(seat):Hand:Total THEN
        DO:
            DO i = owed TO 1 BY -1:
                poWorld:DiscardFromHand(seat, i).
            END.
            poWorld:Say(poWorld:PlayerAt(seat):PlayerName + " discards " + STRING(owed) + " card" + (IF owed = 1 THEN "" ELSE "s")).
            RETURN.
        END.
        poWorld:Ask(ChoiceKind:PickFromHand, seat, INTEGER(CardKind:Poacher), 1, owed, owed, 0, "DISCARD " + STRING(owed) + " CARD" + (IF owed = 1 THEN "" ELSE "S")).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR CHARACTER ordered = Picks:HighestFirst(pcPicks).
        VAR INTEGER i.
        DO i = 1 TO Picks:Entries(ordered):
            poWorld:DiscardFromHand(poAsked:Seat, Picks:PickAt(ordered, i)).
        END.
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " discards " + STRING(Picks:Entries(ordered)) + " card" + (IF Picks:Entries(ordered) = 1 THEN "" ELSE "s")).
    END METHOD.

END CLASS.
