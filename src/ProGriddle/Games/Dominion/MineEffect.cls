/* Mine: you may trash a Treasure from your hand, then gain a Treasure costing up to 3 more, into your hand. Stage 1 picks the one to trash, stage 2 the pile. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.MineEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        IF poWorld:CountInHand(poWorld:ActiveSeat, CardFilter:TreasureCards) = 0 THEN RETURN.
        poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:Mine), 1, 0, 1, 0, "TRASH A TREASURE TO UPGRADE IT").
        poWorld:Pending:Filter = CardFilter:TreasureCards.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card.
        VAR INTEGER allowance.
        VAR CHARACTER who = poWorld:PlayerAt(poAsked:Seat):PlayerName.
        IF Picks:Entries(pcPicks) = 0 THEN RETURN.
        CASE poAsked:Stage:
            WHEN 1 THEN
            DO:
                card = poWorld:TrashFromHand(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
                allowance = poWorld:CostOf(card) + 3.
                poWorld:Say(who + " trashes " + CardInfo:Title(card)).
                IF NOT poWorld:AnyGainableOf(allowance, CardFilter:TreasureCards) THEN RETURN.
                poWorld:Ask(ChoiceKind:PickFromSupply, poAsked:Seat, INTEGER(CardKind:Mine), 2, 1, 1, allowance, "GAIN A TREASURE COSTING UP TO " + STRING(allowance)).
                poWorld:Pending:Filter = CardFilter:TreasureCards.
            END.
            OTHERWISE
            DO:
                card = Picks:PickAt(pcPicks, 1).
                poWorld:GainToHand(poAsked:Seat, card).
                poWorld:Say(who + " gains " + CardInfo:Title(card)).
            END.
        END CASE.
    END METHOD.

END CLASS.
