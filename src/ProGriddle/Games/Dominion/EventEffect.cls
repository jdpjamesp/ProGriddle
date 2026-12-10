/* What the Events do. Perform runs when an Event has been bought and its cost paid, and puts the first question when it has one. The questions come back through Answer (the card kind EventAsk names this class), and the Stage of a question is the Event's number times ten plus the step it is on. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.EventEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
    END METHOD.

    /* True when the active player may buy the Event now: no Debt, a buy left, the coins to pay, and for Continue not yet used this turn. */
    METHOD PUBLIC STATIC LOGICAL CanBuy(INPUT poWorld AS DominionWorld, INPUT poEvent AS EventKind):
        IF poWorld:GameOver OR VALID-OBJECT(poWorld:Pending) THEN RETURN FALSE.
        IF NOT poWorld:HasEvent(poEvent) THEN RETURN FALSE.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Debt > 0 THEN RETURN FALSE.
        IF poEvent = EventKind:Continue AND poWorld:ContinueUsed THEN RETURN FALSE.
        RETURN poWorld:BuysLeft() > 0 AND EventInfo:Cost(poEvent) <= poWorld:Coins.
    END METHOD.

    /* Does what the Event says, for the active player. */
    METHOD PUBLIC STATIC VOID Perform(INPUT poWorld AS DominionWorld, INPUT poEvent AS EventKind):
        VAR INTEGER seat = poWorld:ActiveSeat.
        VAR DominionPlayer who = poWorld:PlayerAt(seat).
        VAR INTEGER i.
        VAR INTEGER card.
        VAR INTEGER found = 0.
        VAR CardZone revealed.
        CASE poEvent:
            WHEN EventKind:Amass THEN
            DO:
                IF PlayedActions(poWorld) = 0 AND poWorld:AnyGainableOf(5, CardFilter:ActionCards) THEN
                DO:
                    poWorld:Ask(ChoiceKind:PickFromSupply, seat, INTEGER(CardKind:EventAsk), StageOf(poEvent, 1), 1, 1, 5, "GAIN AN ACTION COSTING UP TO 5").
                    poWorld:Pending:Filter = CardFilter:ActionCards.
                END.
            END.
            WHEN EventKind:Asceticism THEN
            DO:
                IF poWorld:Coins > 0 AND who:Hand:Total > 0 THEN
                    poWorld:Ask(ChoiceKind:PickFromHand, seat, INTEGER(CardKind:EventAsk), StageOf(poEvent, 1), 0, MINIMUM(poWorld:Coins, who:Hand:Total), 0, "PAY A COIN PER CARD TO TRASH").
            END.
            WHEN EventKind:Continue THEN
            DO:
                poWorld:ContinueUsed = TRUE.
                poWorld:EventBought = FALSE.
                poWorld:Phase = TurnPhase:Acting.
                poWorld:Actions = poWorld:Actions + 1.
                poWorld:Buys = poWorld:Buys + 1.
                IF poWorld:AnyGainableOf(4, CardFilter:PeacefulActions) THEN
                DO:
                    poWorld:Ask(ChoiceKind:PickFromSupply, seat, INTEGER(CardKind:EventAsk), StageOf(poEvent, 1), 1, 1, 4, "GAIN AN ACTION COSTING UP TO 4").
                    poWorld:Pending:Filter = CardFilter:PeacefulActions.
                END.
            END.
            WHEN EventKind:Credit THEN
            DO:
                IF poWorld:AnyGainableOf(8, CardFilter:ActionOrTreasure) THEN
                DO:
                    poWorld:Ask(ChoiceKind:PickFromSupply, seat, INTEGER(CardKind:EventAsk), StageOf(poEvent, 1), 1, 1, 8, "GAIN AN ACTION OR TREASURE").
                    poWorld:Pending:Filter = CardFilter:ActionOrTreasure.
                END.
            END.
            WHEN EventKind:Foresight THEN
            DO:
                /* the revealed cards are discarded only when the search is over, or they would be shuffled back into the deck */
                revealed = NEW CardZone().
                DO WHILE found = 0 AND poWorld:RefillDeck(seat):
                    card = who:Deck:TakeTop().
                    IF poWorld:IsAction(card) THEN
                    DO:
                        who:Foreseen:AddCard(card).
                        poWorld:Say(who:PlayerName + " sets aside " + CardInfo:Title(card)).
                        found = 1.
                    END.
                    ELSE revealed:AddCard(card).
                END.
                revealed:MoveAllTo(who:Discard).
            END.
            WHEN EventKind:Gather THEN AskGather(poWorld, 3).
            WHEN EventKind:Kintsugi THEN
            DO:
                IF who:Hand:Total > 0 THEN
                    poWorld:Ask(ChoiceKind:PickFromHand, seat, INTEGER(CardKind:EventAsk), StageOf(poEvent, 1), 1, 1, 0, "TRASH A CARD FROM YOUR HAND").
            END.
            WHEN EventKind:Practice THEN
            DO:
                IF Turn:HasActionToPlay(poWorld) THEN
                DO:
                    poWorld:Ask(ChoiceKind:PickFromHand, seat, INTEGER(CardKind:EventAsk), StageOf(poEvent, 1), 0, 1, 0, "PICK AN ACTION TO PLAY TWICE").
                    poWorld:Pending:Filter = CardFilter:ActionCards.
                END.
            END.
            WHEN EventKind:ReceiveTribute THEN
            DO:
                IF poWorld:GainsThisTurn >= 3 THEN AskTribute(poWorld, 1, PlayedList(poWorld)).
            END.
            WHEN EventKind:SeaTrade THEN
            DO:
                found = PlayedActions(poWorld).
                poWorld:DrawCards(seat, found).
                IF found > 0 AND who:Hand:Total > 0 THEN
                    poWorld:Ask(ChoiceKind:PickFromHand, seat, INTEGER(CardKind:EventAsk), StageOf(poEvent, 1), 0, MINIMUM(found, who:Hand:Total), 0, "TRASH UP TO " + STRING(found) + " CARDS").
            END.
        END CASE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR EventKind happening = EventKind:GetEnum(INTEGER(TRUNCATE(poAsked:Stage / 10, 0))).
        VAR INTEGER stepNumber = poAsked:Stage MODULO 10.
        VAR INTEGER seat = poAsked:Seat.
        VAR DominionPlayer who = poWorld:PlayerAt(seat).
        VAR INTEGER card.
        VAR INTEGER i.
        VAR INTEGER trashed = 0.
        VAR CHARACTER ordered.
        CASE happening:
            WHEN EventKind:Amass THEN GainPicked(poWorld, seat, pcPicks).
            WHEN EventKind:Asceticism OR WHEN EventKind:SeaTrade THEN
            DO:
                ordered = Picks:HighestFirst(pcPicks).
                DO i = 1 TO Picks:Entries(ordered):
                    card = poWorld:TrashFromHand(seat, Picks:PickAt(ordered, i)).
                    trashed = trashed + 1.
                END.
                IF trashed > 0 THEN poWorld:Say(who:PlayerName + " trashes " + STRING(trashed) + " card" + (IF trashed = 1 THEN "" ELSE "s")).
                IF happening = EventKind:Asceticism THEN poWorld:Coins = poWorld:Coins - trashed.
            END.
            WHEN EventKind:Continue THEN
            DO:
                card = Picks:PickAt(pcPicks, 1).
                poWorld:GainCard(seat, card).
                poWorld:Say(who:PlayerName + " gains " + CardInfo:Title(card)).
                i = who:Discard:FindCard(card).
                IF i > 0 THEN
                DO:
                    who:Discard:TakeAt(i).
                    who:Played:AddCard(card).
                    poWorld:Say(who:PlayerName + " plays " + CardInfo:Title(card)).
                    poWorld:Events:Add(DominionDeed:Played, seat, card, who:Played:Total).
                    Turn:Perform(poWorld, card).
                END.
            END.
            WHEN EventKind:Credit THEN
            DO:
                card = Picks:PickAt(pcPicks, 1).
                poWorld:GainCard(seat, card).
                poWorld:Say(who:PlayerName + " gains " + CardInfo:Title(card)).
                poWorld:TakeDebt(seat, poWorld:CostOf(card)).
            END.
            WHEN EventKind:Gather THEN
            DO:
                GainPicked(poWorld, seat, pcPicks).
                IF stepNumber < 5 THEN AskGather(poWorld, stepNumber + 1).
            END.
            WHEN EventKind:Kintsugi THEN
            DO:
                IF stepNumber = 1 THEN
                DO:
                    card = poWorld:TrashFromHand(seat, Picks:PickAt(pcPicks, 1)).
                    poWorld:Say(who:PlayerName + " trashes " + CardInfo:Title(card)).
                    IF who:GainedGold AND poWorld:AnyGainable(poWorld:CostOf(card) + 2) THEN
                    DO:
                        poWorld:Ask(ChoiceKind:PickFromSupply, seat, INTEGER(CardKind:EventAsk), StageOf(happening, 2), 1, 1, poWorld:CostOf(card) + 2, "GAIN A CARD COSTING UP TO " + STRING(poWorld:CostOf(card) + 2)).
                        poWorld:Pending:MaxDebt = poWorld:DebtOf(card).
                    END.
                END.
                ELSE GainPicked(poWorld, seat, pcPicks).
            END.
            WHEN EventKind:Practice THEN
            DO:
                IF Picks:Entries(pcPicks) = 0 THEN RETURN.
                card = poWorld:TakeInReach(seat, Picks:PickAt(pcPicks, 1)).
                who:Played:AddCard(card).
                poWorld:Say(who:PlayerName + " plays " + CardInfo:Title(card) + " twice").
                poWorld:Events:Add(DominionDeed:Played, seat, card, who:Played:Total).
                poWorld:Replays:AddCard(card).
                Turn:Perform(poWorld, card).
            END.
            WHEN EventKind:ReceiveTribute THEN
            DO:
                IF Picks:Entries(pcPicks) = 0 THEN RETURN.
                card = Picks:PickAt(pcPicks, 1).
                GainPicked(poWorld, seat, pcPicks).
                IF stepNumber < 3 THEN AskTribute(poWorld, stepNumber + 1, poAsked:Excluded + (IF LENGTH(poAsked:Excluded) > 0 THEN "," ELSE "") + STRING(card)).
            END.
        END CASE.
    END METHOD.

    /* The Stage of a question: the Event's number times ten plus the step. */
    METHOD PRIVATE STATIC INTEGER StageOf(INPUT poEvent AS EventKind, INPUT piStepNumber AS INTEGER):
        RETURN INTEGER(poEvent) * 10 + piStepNumber.
    END METHOD.

    /* The Action cards the active player has in play. */
    METHOD PRIVATE STATIC INTEGER PlayedActions(INPUT poWorld AS DominionWorld):
        VAR CardZone played = poWorld:PlayerAt(poWorld:ActiveSeat):Played.
        VAR INTEGER i.
        VAR INTEGER found = 0.
        DO i = 1 TO played:Total:
            IF poWorld:IsAction(played:CardAt(i)) THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* The Action cards in play, as a comma list of card numbers. */
    METHOD PRIVATE STATIC CHARACTER PlayedList(INPUT poWorld AS DominionWorld):
        VAR CardZone played = poWorld:PlayerAt(poWorld:ActiveSeat):Played.
        VAR CHARACTER listed = "".
        VAR INTEGER i.
        DO i = 1 TO played:Total:
            IF poWorld:IsAction(played:CardAt(i)) AND LOOKUP(STRING(played:CardAt(i)), listed) = 0 THEN
                listed = listed + (IF LENGTH(listed) > 0 THEN "," ELSE "") + STRING(played:CardAt(i)).
        END.
        RETURN listed.
    END METHOD.

    /* Gains the card an answer picked, when there is one. */
    METHOD PRIVATE STATIC VOID GainPicked(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card.
        IF Picks:Entries(pcPicks) = 0 THEN RETURN.
        card = Picks:PickAt(pcPicks, 1).
        poWorld:GainCard(piSeat, card).
        poWorld:Say(poWorld:PlayerAt(piSeat):PlayerName + " gains " + CardInfo:Title(card)).
    END METHOD.

    /* Gather: the next card to gain costs exactly piCost (3, 4 then 5), skipping a cost with no card to gain. */
    METHOD PRIVATE STATIC VOID AskGather(INPUT poWorld AS DominionWorld, INPUT piCost AS INTEGER):
        VAR INTEGER cost = piCost.
        DO WHILE cost <= 5 AND NOT poWorld:AnyBetween(cost, cost):
            cost = cost + 1.
        END.
        IF cost > 5 THEN RETURN.
        poWorld:Ask(ChoiceKind:PickFromSupply, poWorld:ActiveSeat, INTEGER(CardKind:EventAsk), StageOf(EventKind:Gather, cost), 1, 1, cost, "GAIN A CARD COSTING " + STRING(cost)).
        poWorld:Pending:MinCost = cost.
    END METHOD.

    /* Receive Tribute: the next of up to three Actions with names not yet had, when one can be had. The question may be passed over with no pick. */
    METHOD PRIVATE STATIC VOID AskTribute(INPUT poWorld AS DominionWorld, INPUT piStepNumber AS INTEGER, INPUT pcExcluded AS CHARACTER):
        VAR INTEGER i.
        VAR PendingChoice asking.
        poWorld:Ask(ChoiceKind:PickFromSupply, poWorld:ActiveSeat, INTEGER(CardKind:EventAsk), StageOf(EventKind:ReceiveTribute, piStepNumber), 0, 1, DominionRules:AnyCost(), "GAIN A DIFFERENT ACTION (" + STRING(piStepNumber) + " OF 3)").
        asking = poWorld:Pending.
        asking:Filter = CardFilter:ActionCards.
        asking:Excluded = pcExcluded.
        asking:MaxDebt = DominionRules:AnyCost().
        DO i = 1 TO poWorld:SupplyTotal:
            IF poWorld:Choosable(asking, poWorld:SupplyCardAt(i)) THEN RETURN.
        END.
        poWorld:ClearAsk().
    END METHOD.

END CLASS.
