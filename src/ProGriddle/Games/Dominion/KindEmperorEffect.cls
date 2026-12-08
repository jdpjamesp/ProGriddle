/* The Kind Emperor Prophecy: gain an Action into your hand, whatever it costs. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.KindEmperorEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
    END METHOD.

    /* Asks the active player which Action to take, when there is one to take. */
    METHOD PUBLIC STATIC VOID Offer(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        poWorld:Ask(ChoiceKind:PickFromSupply, poWorld:ActiveSeat, INTEGER(CardKind:KindEmperorAsk), 1, 1, 1, DominionRules:AnyCost(), "GAIN AN ACTION INTO YOUR HAND").
        poWorld:Pending:Filter = CardFilter:ActionCards.
        poWorld:Pending:MaxDebt = DominionRules:AnyCost().
        DO i = 1 TO poWorld:SupplyTotal:
            IF poWorld:Choosable(poWorld:Pending, poWorld:SupplyCardAt(i)) THEN RETURN.
        END.
        poWorld:ClearAsk().
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card = Picks:PickAt(pcPicks, 1).
        poWorld:GainToHand(poAsked:Seat, card).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " gains " + CardInfo:Title(card)).
    END METHOD.

END CLASS.
