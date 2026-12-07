/* Adventurer: reveal cards from your deck until you have found 2 Treasures; they go to your hand and the others are discarded. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.AdventurerEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER found.
        VAR INTEGER card.
        VAR INTEGER seat = poWorld:ActiveSeat.
        VAR DominionPlayer who = poWorld:PlayerAt(seat).
        DO WHILE found < 2:
            IF NOT poWorld:RefillDeck(seat) THEN LEAVE.
            card = who:Deck:TakeTop().
            IF CardInfo:IsTreasure(card) THEN
            DO:
                who:Hand:AddCard(card).
                poWorld:Events:Add(DominionDeed:Drew, seat, card, who:Hand:Total).
                found = found + 1.
            END.
            ELSE poWorld:Aside:AddCard(card).
        END.
        poWorld:Aside:MoveAllTo(who:Discard).
        poWorld:Say(who:PlayerName + " finds " + STRING(found) + " treasure" + (IF found = 1 THEN "" ELSE "s")).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        UNDO, THROW NEW GridException("Adventurer asks no question").
    END METHOD.

END CLASS.
