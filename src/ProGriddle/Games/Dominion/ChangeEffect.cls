/* Change: in Debt it is +3 coins. Otherwise trash a card from your hand, gain a card costing more coins than it, and take the difference as Debt. Stage 1 asks what to trash, stage 2 what to gain. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ChangeEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Debt > 0 THEN poWorld:Coins = poWorld:Coins + 3.
        ELSE IF poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:Change), 1, 1, 1, 0, "TRASH A CARD FROM YOUR HAND").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card.
        VAR INTEGER dearer.
        VAR CHARACTER who = poWorld:PlayerAt(poAsked:Seat):PlayerName.
        CASE poAsked:Stage:
            WHEN 1 THEN
            DO:
                card = poWorld:TrashFromHand(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
                poWorld:Say(who + " trashes " + CardInfo:Title(card)).
                dearer = poWorld:CostOf(card) + 1.
                IF poWorld:AnyBetween(dearer, DominionRules:AnyCost()) THEN
                DO:
                    poWorld:Ask(ChoiceKind:PickFromSupply, poAsked:Seat, INTEGER(CardKind:Change), 2, 1, 1, DominionRules:AnyCost(), "GAIN A CARD COSTING MORE").
                    poWorld:Pending:MinCost = dearer.
                END.
            END.
            OTHERWISE
            DO:
                card = Picks:PickAt(pcPicks, 1).
                poWorld:GainCard(poAsked:Seat, card).
                poWorld:Say(who + " gains " + CardInfo:Title(card)).
                poWorld:TakeDebt(poAsked:Seat, poWorld:CostOf(card) - poAsked:MinCost + 1).
            END.
        END CASE.
    END METHOD.

END CLASS.
