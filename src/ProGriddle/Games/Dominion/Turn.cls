/* The rules of a turn, working on a DominionWorld: the action phase (PlayAction, EndActions), the buy phase (PlayTreasure, PlayAllTreasures, Buy), the cleanup and the next player (EndTurn), and answering a question a card has asked (Choose). Nothing here names a card: the cards' own effects (ICardEffect) do what they do. A move that is not allowed throws GridException. The game never moves on while a question is waiting. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.Turn FINAL:

    /* Starts the active player's turn: one action, one buy, no coins, in the action phase (or straight to the buy phase when there is no action card to play). */
    METHOD PUBLIC STATIC VOID Begin(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        poWorld:Actions = 1.
        poWorld:Buys = 1.
        poWorld:Coins = 0.
        poWorld:Phase = TurnPhase:Acting.
        poWorld:ShrinePlays = 0.
        poWorld:GainedInBuy = FALSE.
        poWorld:GainsThisTurn = 0.
        poWorld:ContinueUsed = FALSE.
        poWorld:EventBought = FALSE.
        poWorld:Daimyos = 0.
        poWorld:Growing:RemoveAll().
        poWorld:GrowingSeats:RemoveAll().
        poWorld:SilversPlayed = 0.
        poWorld:MerchantBonus = 0.
        who:Turns = who:Turns + 1.
        poWorld:Say(who:PlayerName + " starts turn " + STRING(who:Turns)).
        poWorld:Events:Add(DominionDeed:TurnBegan, poWorld:ActiveSeat, who:Turns, 0).
        Durations:TurnBegins(poWorld).
        Prophecies:TurnBegins(poWorld).
        Settle(poWorld).
    END METHOD.

    /* True when the active player has an action card in hand, or a Shadow card in the deck. */
    METHOD PUBLIC STATIC LOGICAL HasActionToPlay(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        DO i = 1 TO poWorld:ReachTotal(poWorld:ActiveSeat):
            IF poWorld:IsAction(poWorld:CardInReach(poWorld:ActiveSeat, i)) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* Finishes what is owed, as far as a question allows: an Omen's own text, a Throne Room's second play, the steps of Clean-up. Then moves the action phase on to the buy phase when there is nothing left to do in it (no action left or no action card to play). Does nothing while a question is waiting. */
    METHOD PUBLIC STATIC VOID Settle(INPUT poWorld AS DominionWorld):
        DO WHILE NOT VALID-OBJECT(poWorld:Pending) AND NOT poWorld:GameOver:
            IF poWorld:Growing:Total > 0 THEN Grow(poWorld).
            ELSE IF poWorld:Deferred:Total > 0 THEN Follow(poWorld, poWorld:Deferred:TakeTop()).
            ELSE IF poWorld:Replays:Total > 0 THEN Perform(poWorld, poWorld:Replays:TakeTop()).
            ELSE IF poWorld:Arriving:Total > 0 THEN PlayArrival(poWorld).
            ELSE IF poWorld:BoatPlays > 0 THEN PlayFromBoat(poWorld).
            ELSE IF poWorld:Cleaning THEN CleanUp(poWorld).
            ELSE LEAVE.
        END.
        IF poWorld:GameOver OR VALID-OBJECT(poWorld:Pending) THEN RETURN.
        IF poWorld:Phase = TurnPhase:Acting AND (poWorld:Actions < 1 OR NOT HasActionToPlay(poWorld)) THEN
            poWorld:Phase = TurnPhase:Buying.
    END METHOD.

    /* Growth: the player who gained a Treasure gains a cheaper card, when there is one. */
    METHOD PRIVATE STATIC VOID Grow(INPUT poWorld AS DominionWorld):
        VAR INTEGER card = poWorld:Growing:TakeAt(1).
        VAR INTEGER seat = poWorld:GrowingSeats:TakeAt(1).
        VAR INTEGER cheaper = poWorld:CostOf(card) - 1.
        IF cheaper < 0 THEN RETURN.
        IF NOT poWorld:AnyGainable(cheaper) THEN RETURN.
        poWorld:Ask(ChoiceKind:PickFromSupply, seat, INTEGER(CardKind:GrowthAsk), 1, 1, 1, cheaper, "GROWTH: GAIN A CARD COSTING UP TO " + STRING(cheaper)).
    END METHOD.

    /* A card gained under Rapid Expansion goes into play and is played. */
    METHOD PRIVATE STATIC VOID PlayArrival(INPUT poWorld AS DominionWorld):
        VAR INTEGER card = poWorld:Arriving:TakeAt(1).
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        who:Played:AddCard(card).
        poWorld:Say(who:PlayerName + " plays " + CardInfo:Title(card)).
        poWorld:Events:Add(DominionDeed:Played, poWorld:ActiveSeat, card, who:Played:Total).
        Perform(poWorld, card).
    END METHOD.

    /* The card set aside for the Riverboats is played where it lies. */
    METHOD PRIVATE STATIC VOID PlayFromBoat(INPUT poWorld AS DominionWorld):
        poWorld:BoatPlays = poWorld:BoatPlays - 1.
        poWorld:Say(poWorld:PlayerAt(poWorld:ActiveSeat):PlayerName + " plays " + CardInfo:Title(poWorld:BoatCard)).
        Perform(poWorld, poWorld:BoatCard).
    END METHOD.

    /* Plays the action card at a hand position: it costs an action, goes to the played cards and does what it says. */
    METHOD PUBLIC STATIC VOID PlayAction(INPUT poWorld AS DominionWorld, INPUT piPosition AS INTEGER):
        VAR INTEGER card.
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        Guard(poWorld).
        IF NOT (poWorld:Phase = TurnPhase:Acting) THEN UNDO, THROW NEW GridException("Action cards are played in the action phase").
        IF poWorld:Actions < 1 THEN UNDO, THROW NEW GridException("There are no actions left").
        card = poWorld:CardInReach(poWorld:ActiveSeat, piPosition).
        IF NOT poWorld:IsAction(card) THEN UNDO, THROW NEW GridException(CardInfo:Title(card) + " is not an action card").
        poWorld:TakeInReach(poWorld:ActiveSeat, piPosition).
        who:Played:AddCard(card).
        poWorld:Actions = poWorld:Actions - 1.
        poWorld:Say(who:PlayerName + " plays " + CardInfo:Title(card)).
        poWorld:Events:Add(DominionDeed:Played, poWorld:ActiveSeat, card, who:Played:Total).
        Perform(poWorld, card).
        Settle(poWorld).
    END METHOD.

    /* Does what a card says, for the active player. Every play of a card comes through here (from the hand, again for a Throne Room, or by
       a card that plays another), so that a rule about playing cards has one place to be. The card is already where it is played to. */
    METHOD PUBLIC STATIC VOID Perform(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        VAR INTEGER i.
        /* queued before the card does anything, so that whatever it replays itself is finished first */
        IF poWorld:Daimyos > 0 AND poWorld:IsAction(piCard) AND NOT CardInfo:IsCommand(piCard) THEN
        DO:
            DO i = 1 TO poWorld:Daimyos:
                poWorld:Replays:AddCard(piCard).
                Durations:Replayed(poWorld, INTEGER(CardKind:Daimyo), piCard).
            END.
            poWorld:Daimyos = 0.
        END.
        IF CardInfo:IsOmen(piCard) THEN Prophecies:TakeSun(poWorld).
        IF VALID-OBJECT(poWorld:Pending) THEN poWorld:Deferred:AddCard(piCard).
        ELSE Follow(poWorld, piCard).
    END METHOD.

    METHOD PRIVATE STATIC VOID Follow(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        /* Enlightenment: a Treasure played in the Action phase does not do what it says */
        IF poWorld:Phase = TurnPhase:Acting AND CardInfo:IsTreasure(piCard) AND poWorld:ProphecyActive(ProphecyKind:Enlightenment) THEN
        DO:
            poWorld:DrawCards(poWorld:ActiveSeat, 1).
            poWorld:Actions = poWorld:Actions + 1.
            Prophecies:AfterPlay(poWorld, piCard).
            RETURN.
        END.
        IF CardInfo:IsTreasure(piCard) THEN poWorld:Coins = poWorld:Coins + CardInfo:Coins(piCard).
        /* the first Silver of the turn pays every Merchant played before it */
        IF piCard = INTEGER(CardKind:Silver) THEN
        DO:
            IF poWorld:SilversPlayed = 0 THEN poWorld:Coins = poWorld:Coins + poWorld:MerchantBonus.
            poWorld:SilversPlayed = poWorld:SilversPlayed + 1.
        END.
        IF CardInfo:HasInstructions(piCard) THEN CardCatalog:EffectFor(piCard):Play(poWorld).
        Prophecies:AfterPlay(poWorld, piCard).
    END METHOD.

    /* Gives up the rest of the action phase and goes to the buy phase. */
    METHOD PUBLIC STATIC VOID EndActions(INPUT poWorld AS DominionWorld):
        Guard(poWorld).
        IF poWorld:Phase = TurnPhase:Acting THEN poWorld:Phase = TurnPhase:Buying.
    END METHOD.

    /* Plays the treasure at a hand position for its coins. Playing a treasure ends the action phase. */
    METHOD PUBLIC STATIC VOID PlayTreasure(INPUT poWorld AS DominionWorld, INPUT piPosition AS INTEGER):
        VAR INTEGER card.
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        Guard(poWorld).
        IF poWorld:EventBought THEN UNDO, THROW NEW GridException("No Treasures are played after buying an Event").
        card = who:Hand:CardAt(piPosition).
        IF NOT CardInfo:IsTreasure(card) THEN UNDO, THROW NEW GridException(CardInfo:Title(card) + " is not a treasure").
        poWorld:Phase = TurnPhase:Buying.
        who:Hand:TakeAt(piPosition).
        who:Played:AddCard(card).
        poWorld:Events:Add(DominionDeed:Played, poWorld:ActiveSeat, card, who:Played:Total).
        Prophecies:BeforeTreasure(poWorld, card).
        Perform(poWorld, card).
    END METHOD.

    /* Plays every treasure in hand and returns the coins they brought. */
    METHOD PUBLIC STATIC INTEGER PlayAllTreasures(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER before = poWorld:Coins.
        VAR INTEGER played.
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        Guard(poWorld).
        IF poWorld:EventBought THEN RETURN 0.
        DO i = who:Hand:Total TO 1 BY -1:
            IF CardInfo:IsTreasure(who:Hand:CardAt(i)) THEN
            DO:
                PlayTreasure(poWorld, i).
                played = played + 1.
            END.
        END.
        IF played > 0 THEN poWorld:Say(who:PlayerName + " plays " + STRING(played) + " treasure" + (IF played = 1 THEN "" ELSE "s") + " for " + STRING(poWorld:Coins) + " coins").
        RETURN poWorld:Coins - before.
    END METHOD.

    /* Pays off the active player's Debt, a coin for each, as far as the coins go, and returns how much was paid. It uses no action or buy. */
    METHOD PUBLIC STATIC INTEGER PayDebt(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        VAR INTEGER paid.
        Guard(poWorld).
        paid = MINIMUM(who:Debt, poWorld:Coins).
        IF paid < 1 THEN RETURN 0.
        who:Debt = who:Debt - paid.
        poWorld:Coins = poWorld:Coins - paid.
        poWorld:Events:Add(DominionDeed:DebtPaid, poWorld:ActiveSeat, 0, paid).
        poWorld:Say(who:PlayerName + " pays off " + STRING(paid) + " Debt").
        RETURN paid.
    END METHOD.

    /* True when the active player may buy a card now: no Debt, a buy left, the pile not empty, and the coins to pay for it. */
    METHOD PUBLIC STATIC LOGICAL CanBuy(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        IF poWorld:GameOver OR VALID-OBJECT(poWorld:Pending) THEN RETURN FALSE.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Debt > 0 THEN RETURN FALSE.
        RETURN poWorld:BuysLeft() > 0 AND poWorld:PileCount(piCard) > 0 AND poWorld:CostOf(piCard) <= poWorld:Coins.
    END METHOD.

    /* Buys a card: the coins and a buy are spent, any Debt in its cost is taken, and the card goes to the discard pile. Buying ends the action phase. */
    METHOD PUBLIC STATIC VOID Buy(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        Guard(poWorld).
        IF who:Debt > 0 THEN UNDO, THROW NEW GridException("Pay off your Debt before buying").
        IF poWorld:BuysLeft() < 1 THEN UNDO, THROW NEW GridException("There are no buys left").
        IF poWorld:PileCount(piCard) < 1 THEN UNDO, THROW NEW GridException("There is no " + CardInfo:Title(piCard) + " left to buy").
        IF poWorld:CostOf(piCard) > poWorld:Coins THEN
            UNDO, THROW NEW GridException(CardInfo:Title(piCard) + " costs " + STRING(poWorld:CostOf(piCard)) + " and there are " + STRING(poWorld:Coins) + " coins").
        poWorld:Phase = TurnPhase:Buying.
        poWorld:GainCard(poWorld:ActiveSeat, piCard).
        poWorld:Events:Add(DominionDeed:Bought, poWorld:ActiveSeat, piCard, 0).
        poWorld:SpendBuy().
        poWorld:Coins = poWorld:Coins - poWorld:CostOf(piCard).
        who:Debt = who:Debt + poWorld:DebtOf(piCard).
        IF poWorld:DebtOf(piCard) > 0 THEN poWorld:Events:Add(DominionDeed:DebtTaken, poWorld:ActiveSeat, piCard, poWorld:DebtOf(piCard)).
        poWorld:Say(who:PlayerName + " buys " + CardInfo:Title(piCard)).
        Settle(poWorld).
    END METHOD.

    /* Buys an Event: its coins are spent, a buy and any Debt in its cost are taken, and it does what it says. Treasures are not played afterwards. */
    METHOD PUBLIC STATIC VOID BuyEvent(INPUT poWorld AS DominionWorld, INPUT poEvent AS EventKind):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        Guard(poWorld).
        IF NOT poWorld:HasEvent(poEvent) THEN UNDO, THROW NEW GridException(EventInfo:Title(poEvent) + " is not in this game").
        IF who:Debt > 0 THEN UNDO, THROW NEW GridException("Pay off your Debt before buying").
        IF poWorld:BuysLeft() < 1 THEN UNDO, THROW NEW GridException("There are no buys left").
        IF poEvent = EventKind:Continue AND poWorld:ContinueUsed THEN UNDO, THROW NEW GridException("Continue is used once a turn").
        IF EventInfo:Cost(poEvent) > poWorld:Coins THEN
            UNDO, THROW NEW GridException(EventInfo:Title(poEvent) + " costs " + STRING(EventInfo:Cost(poEvent)) + " and there are " + STRING(poWorld:Coins) + " coins").
        poWorld:Phase = TurnPhase:Buying.
        poWorld:SpendBuy().
        poWorld:Coins = poWorld:Coins - EventInfo:Cost(poEvent).
        who:Debt = who:Debt + EventInfo:Debt(poEvent).
        poWorld:EventBought = TRUE.
        poWorld:Events:Add(DominionDeed:EventBought, poWorld:ActiveSeat, INTEGER(poEvent), 0).
        poWorld:Say(who:PlayerName + " buys the Event " + EventInfo:Title(poEvent)).
        EventEffect:Perform(poWorld, poEvent).
        Settle(poWorld).
    END METHOD.

    /* True when the game has to end: the Province pile is empty or three piles of the supply are. */
    METHOD PUBLIC STATIC LOGICAL GameEnded(INPUT poWorld AS DominionWorld):
        IF poWorld:InSupply(INTEGER(CardKind:Province)) AND poWorld:PileCount(INTEGER(CardKind:Province)) = 0 THEN RETURN TRUE.
        RETURN poWorld:EmptyPiles() >= DominionRules:EmptyPilesToEnd().
    END METHOD.

    /* Ends the turn: what acts at the start of Clean-up does so, then the hand and the played cards go to the discard pile, five new cards
       are drawn, and the next player starts, unless the game has ended. */
    METHOD PUBLIC STATIC VOID EndTurn(INPUT poWorld AS DominionWorld):
        Guard(poWorld).
        poWorld:Cleaning = TRUE.
        Settle(poWorld).
    END METHOD.

    /* One step of Clean-up: the next River Shrine, or the clearing away. */
    METHOD PRIVATE STATIC VOID CleanUp(INPUT poWorld AS DominionWorld):
        IF poWorld:ShrinePlays > 0 THEN
        DO:
            poWorld:ShrinePlays = poWorld:ShrinePlays - 1.
            IF NOT poWorld:GainedInBuy AND poWorld:AnyGainable(4) THEN
                poWorld:Ask(ChoiceKind:PickFromSupply, poWorld:ActiveSeat, INTEGER(CardKind:RiverShrine), 2, 1, 1, 4, "GAIN A CARD COSTING UP TO 4").
            RETURN.
        END.
        poWorld:Cleaning = FALSE.
        ClearAway(poWorld).
    END METHOD.

    METHOD PRIVATE STATIC VOID ClearAway(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        IF who:Hand:Total + who:Played:Total > 0 THEN poWorld:Events:Add(DominionDeed:Discarded, poWorld:ActiveSeat, 0, 0).
        IF poWorld:ProphecyActive(ProphecyKind:BidingTime) THEN who:Hand:MoveAllTo(who:Bided).
        ELSE who:Hand:MoveAllTo(who:Discard).
        Durations:ClearPlayed(poWorld).
        poWorld:DrawCards(poWorld:ActiveSeat, DominionRules:HandSize()).
        who:Foreseen:MoveAllTo(who:Hand).
        IF GameEnded(poWorld) THEN
        DO:
            poWorld:GameOver = TRUE.
            poWorld:Phase = TurnPhase:Finished.
            poWorld:Say("The game is over").
            RETURN.
        END.
        poWorld:ActiveSeat = (poWorld:ActiveSeat MODULO poWorld:PlayerCount) + 1.
        Begin(poWorld).
    END METHOD.

    /* Answers the question that is waiting. pcPicks is a comma list of hand positions, the card number of a pile, or the number of an option. A bad answer throws GridException and the question stays. */
    METHOD PUBLIC STATIC VOID Choose(INPUT poWorld AS DominionWorld, INPUT pcPicks AS CHARACTER):
        VAR CHARACTER problem.
        VAR PendingChoice asked = poWorld:Pending.
        IF NOT VALID-OBJECT(asked) THEN UNDO, THROW NEW GridException("No question is waiting for an answer").
        problem = Picks:Problem(poWorld, asked, pcPicks).
        IF problem > "" THEN UNDO, THROW NEW GridException(problem).
        poWorld:ClearAsk().
        CardCatalog:EffectFor(asked:Source):Answer(poWorld, asked, pcPicks).
        Settle(poWorld).
    END METHOD.

    METHOD PRIVATE STATIC VOID Guard(INPUT poWorld AS DominionWorld):
        IF poWorld:GameOver THEN UNDO, THROW NEW GridException("The game is over").
        IF VALID-OBJECT(poWorld:Pending) THEN UNDO, THROW NEW GridException("Answer the question first: " + poWorld:Pending:HintText).
    END METHOD.

END CLASS.
