/* Remodel, and Tanuki which does the same: trash a card from your hand, then gain a card costing up to 2 coins more than it. Two questions: which card to trash (stage 1), then which pile to gain from (stage 2, skipped when no pile is cheap enough). Nothing is asked with an empty hand. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RemodelEffect FINAL IMPLEMENTS ICardEffect:

    /* the card that asks the questions */
    VAR PRIVATE INTEGER mSource.

    CONSTRUCTOR PUBLIC RemodelEffect():
        mSource = INTEGER(CardKind:Remodel).
    END CONSTRUCTOR.

    CONSTRUCTOR PUBLIC RemodelEffect(INPUT piSource AS INTEGER):
        mSource = piSource.
    END CONSTRUCTOR.

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, mSource, 1, 1, 1, 0, "TRASH A CARD FROM YOUR HAND").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card.
        VAR INTEGER allowance.
        VAR INTEGER owed.
        VAR CHARACTER who = poWorld:PlayerAt(poAsked:Seat):PlayerName.
        CASE poAsked:Stage:
            WHEN 1 THEN
            DO:
                card = poWorld:TrashFromHand(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
                allowance = poWorld:CostOf(card) + 2.
                owed = poWorld:DebtOf(card).
                poWorld:Say(who + " trashes " + CardInfo:Title(card)).
                IF poWorld:AnyGainable(allowance) THEN
                DO:
                    poWorld:Ask(ChoiceKind:PickFromSupply, poAsked:Seat, mSource, 2, 1, 1, allowance, "GAIN A CARD COSTING UP TO " + STRING(allowance)).
                    poWorld:Pending:MaxDebt = owed.
                END.
            END.
            OTHERWISE
            DO:
                card = Picks:PickAt(pcPicks, 1).
                poWorld:GainCard(poAsked:Seat, card).
                poWorld:Say(who + " gains " + CardInfo:Title(card)).
            END.
        END CASE.
    END METHOD.

END CLASS.
