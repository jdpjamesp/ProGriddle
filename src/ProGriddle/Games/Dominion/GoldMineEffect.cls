/* Gold Mine: +1 card, +1 action, +1 buy, and you may gain a Gold and take 4 Debt for it. Nothing is asked when there is no Gold. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.GoldMineEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        poWorld:Buys = poWorld:Buys + 1.
        IF poWorld:PileCount(INTEGER(CardKind:Gold)) > 0 THEN
            poWorld:Ask(ChoiceKind:PickOption, poWorld:ActiveSeat, INTEGER(CardKind:GoldMine), 1, 1, 1, 2, "GAIN A GOLD AND TAKE 4 DEBT?").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        IF Picks:PickAt(pcPicks, 1) <> 1 THEN RETURN.
        poWorld:GainCard(poAsked:Seat, INTEGER(CardKind:Gold)).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " gains Gold").
        poWorld:TakeDebt(poAsked:Seat, 4).
    END METHOD.

END CLASS.
