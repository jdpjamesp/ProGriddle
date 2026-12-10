/* All the state of a game of Dominion: the players and their cards, the supply piles, the trash, whose turn it is and what they may still do (actions, buys, coins), the question waiting for an answer, and the log. The rules are in static helper classes that work on one of these (Turn, DominionSetup, Scoring, AttackFlow, Picks), so a test builds any position by hand with AddPlayer, AddPile and the zones of PlayerAt.

   Seats are numbered 1 to 4 in the order the players were added. All random numbers (shuffles, the first player, a random kingdom) come from the random source given. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionWorld FINAL:

    VAR PRIVATE DominionPlayer[4] mPlayer.
    VAR PRIVATE INTEGER mPlayerCount.
    VAR PRIVATE INTEGER[2] mEvent.
    VAR PRIVATE INTEGER[100] mSupplyCard.
    VAR PRIVATE INTEGER[100] mPile.
    VAR PRIVATE LOGICAL[100] mInSupply.
    VAR PRIVATE INTEGER[100] mPileDebt.

    /* The random source for shuffles and any other chance. */
    DEFINE PUBLIC PROPERTY Dice AS IRandom NO-UNDO
        GET.
        PRIVATE SET.

    /* The number of piles in the supply (7 fixed and 10 kingdom in a normal game). */
    DEFINE PUBLIC PROPERTY SupplyTotal AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The seat whose turn it is. */
    DEFINE PUBLIC PROPERTY ActiveSeat AS INTEGER NO-UNDO
        GET.
        SET.

    DEFINE PUBLIC PROPERTY Phase AS TurnPhase NO-UNDO
        GET.
        SET.

    /* Action cards the active player may still play this turn. */
    DEFINE PUBLIC PROPERTY Actions AS INTEGER NO-UNDO
        GET.
        SET.

    /* Cards the active player may still buy this turn. */
    DEFINE PUBLIC PROPERTY Buys AS INTEGER NO-UNDO
        GET.
        SET.

    /* Coins the active player has to spend. */
    DEFINE PUBLIC PROPERTY Coins AS INTEGER NO-UNDO
        GET.
        SET.

    /* The question waiting for an answer, or unknown when there is none. */
    DEFINE PUBLIC PROPERTY Pending AS PendingChoice NO-UNDO
        GET.
        SET.

    /* True once the game has ended. */
    DEFINE PUBLIC PROPERTY GameOver AS LOGICAL NO-UNDO
        GET.
        SET.

    /* The attack being worked through (as INTEGER(CardKind:Name)), or unknown when none is. See AttackFlow. */
    DEFINE PUBLIC PROPERTY AttackCard AS INTEGER NO-UNDO INITIAL ?
        GET.
        SET.

    /* How many of the other players the attack has got to. */
    DEFINE PUBLIC PROPERTY AttackCursor AS INTEGER NO-UNDO
        GET.
        SET.

    /* The cards trashed in the game. */
    DEFINE PUBLIC PROPERTY TrashPile AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* Cards turned face up while a card does its work: revealed, or set aside to be discarded after. Empty between plays. */
    DEFINE PUBLIC PROPERTY Aside AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* Actions still to be played a second time (Throne Room), the next one on top. Turn:Settle plays them. */
    DEFINE PUBLIC PROPERTY Replays AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* The Prophecy of this game as INTEGER(ProphecyKind:Name), unknown without one. */
    DEFINE PUBLIC PROPERTY Prophecy AS INTEGER NO-UNDO INITIAL ?
        GET.
        PRIVATE SET.

    /* The turn (of the player whose turn it was) on which the last Sun was taken and the Prophecy came true, unknown while it sleeps. */
    DEFINE PUBLIC PROPERTY SunRoseOn AS INTEGER NO-UNDO INITIAL ?
        GET.
        SET.

    /* The Sun tokens still on the Prophecy: it comes true when there are none. */
    DEFINE PUBLIC PROPERTY Suns AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* Omens waiting to do the rest of what they say, because taking their Sun asked a question. */
    DEFINE PUBLIC PROPERTY Deferred AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* The River Shrines still to act at Clean-up this turn. */
    DEFINE PUBLIC PROPERTY ShrinePlays AS INTEGER NO-UNDO
        GET.
        SET.

    /* True once the player whose turn it is has gained a card in the Buy phase of this turn. */
    DEFINE PUBLIC PROPERTY GainedInBuy AS LOGICAL NO-UNDO
        GET.
        SET.

    /* True from the end of the turn until the cards are cleared away. */
    DEFINE PUBLIC PROPERTY Cleaning AS LOGICAL NO-UNDO
        GET.
        SET.

    /* The card set aside for the Riverboats, unknown without one. It never moves. */
    DEFINE PUBLIC PROPERTY BoatCard AS INTEGER NO-UNDO INITIAL ?
        GET.
        SET.

    /* What a game asks to be dealt instead of drawing it: the Prophecy, and the Riverboats' card. Unknown to draw. */
    DEFINE PUBLIC PROPERTY WantedProphecy AS INTEGER NO-UNDO INITIAL ?
        GET.
        SET.

    DEFINE PUBLIC PROPERTY WantedBoat AS INTEGER NO-UNDO INITIAL ?
        GET.
        SET.

    /* The Events the next game is dealt, as a comma list of their names (at most two). Empty for none. */
    DEFINE PUBLIC PROPERTY WantedEvents AS CHARACTER NO-UNDO INITIAL ""
        GET.
        SET.

    /* Plays of the set aside card still to be made at the start of this turn. */
    DEFINE PUBLIC PROPERTY BoatPlays AS INTEGER NO-UNDO
        GET.
        SET.

    /* Cards still to be played at the start of this turn (Rapid Expansion), the next one at the bottom. */
    DEFINE PUBLIC PROPERTY Arriving AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* Silvers played this turn, and the coins the Merchants played before the first of them will give it. */
    DEFINE PUBLIC PROPERTY SilversPlayed AS INTEGER NO-UNDO
        GET.
        SET.

    DEFINE PUBLIC PROPERTY MerchantBonus AS INTEGER NO-UNDO
        GET.
        SET.

    /* The Events of this game (none to two): how many there are. */
    DEFINE PUBLIC PROPERTY EventTotal AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* Cards gained by the active player this turn. */
    DEFINE PUBLIC PROPERTY GainsThisTurn AS INTEGER NO-UNDO
        GET.
        SET.

    /* True once the active player has used Continue this turn. */
    DEFINE PUBLIC PROPERTY ContinueUsed AS LOGICAL NO-UNDO
        GET.
        SET.

    /* True once the active player has bought an Event this turn: no more Treasures are played. */
    DEFINE PUBLIC PROPERTY EventBought AS LOGICAL NO-UNDO
        GET.
        SET.

    /* Daimyos waiting for the next Action that is not a Command. */
    DEFINE PUBLIC PROPERTY Daimyos AS INTEGER NO-UNDO
        GET.
        SET.

    /* Treasures gained under Growth that still owe a cheaper card, and the seat that gained each, the next one at the bottom. */
    DEFINE PUBLIC PROPERTY Growing AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY GrowingSeats AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* Counts the changes of which piles the supply has, for a screen to notice. */
    DEFINE PUBLIC PROPERTY SupplyVersion AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY GameLog AS DominionLog NO-UNDO
        GET.
        PRIVATE SET.

    /* What has happened to the cards, for a screen to animate. */
    DEFINE PUBLIC PROPERTY Events AS DominionEvents NO-UNDO
        GET.
        PRIVATE SET.

    /* The number of players added. */
    DEFINE PUBLIC PROPERTY PlayerCount AS INTEGER NO-UNDO
        GET:
            RETURN mPlayerCount.
        END GET.

    CONSTRUCTOR PUBLIC DominionWorld(INPUT poDice AS IRandom):
        Dice = poDice.
        TrashPile = NEW CardZone().
        Aside = NEW CardZone().
        Replays = NEW CardZone().
        Deferred = NEW CardZone().
        Arriving = NEW CardZone().
        Growing = NEW CardZone().
        GrowingSeats = NEW CardZone().
        GameLog = NEW DominionLog().
        Events = NEW DominionEvents().
    END CONSTRUCTOR.

    /* Adds a player in the next seat and returns the seat. Who plays a seat (a person or a brain) is the game's business, not the world's. */
    METHOD PUBLIC INTEGER AddPlayer(INPUT pcName AS CHARACTER):
        IF mPlayerCount >= DominionRules:MaxPlayers() THEN
            UNDO, THROW NEW GridException("A game has at most 4 players").
        mPlayerCount = mPlayerCount + 1.
        mPlayer[mPlayerCount] = NEW DominionPlayer(pcName).
        RETURN mPlayerCount.
    END METHOD.

    /* The player in a seat (1 up to PlayerCount). */
    METHOD PUBLIC DominionPlayer PlayerAt(INPUT piSeat AS INTEGER):
        IF piSeat < 1 OR piSeat > mPlayerCount THEN
            UNDO, THROW NEW GridException("No player in seat " + STRING(piSeat)).
        RETURN mPlayer[piSeat].
    END METHOD.

    /* The seat that has to act now: the one a question is waiting on, else the active player. */
    METHOD PUBLIC INTEGER ActorSeat():
        IF VALID-OBJECT(Pending) THEN RETURN Pending:Seat.
        RETURN ActiveSeat.
    END METHOD.

    /* Adds a pile to the supply, after the ones already there (the order is the order shown), with piHowMany cards. */
    METHOD PUBLIC VOID AddPile(INPUT piCard AS INTEGER, INPUT piHowMany AS INTEGER):
        IF mInSupply[piCard + 1] THEN UNDO, THROW NEW GridException(CardInfo:Title(piCard) + " is already in the supply").
        IF piHowMany < 0 THEN UNDO, THROW NEW GridException("A pile cannot hold " + STRING(piHowMany)).
        SupplyTotal = SupplyTotal + 1.
        mSupplyCard[SupplyTotal] = piCard.
        mPile[piCard + 1] = piHowMany.
        mInSupply[piCard + 1] = TRUE.
        SupplyVersion = SupplyVersion + 1.
    END METHOD.

    /* Takes every kingdom pile out of the supply (Divine Wind), with what lay on it. The fixed piles stay. */
    METHOD PUBLIC VOID RemoveKingdom():
        VAR INTEGER i.
        VAR INTEGER kept.
        VAR INTEGER card.
        DO i = 1 TO SupplyTotal:
            card = mSupplyCard[i].
            IF CardInfo:IsKingdomCard(card) THEN
            DO:
                mInSupply[card + 1] = FALSE.
                mPile[card + 1] = 0.
                mPileDebt[card + 1] = 0.
            END.
            ELSE
            DO:
                kept = kept + 1.
                mSupplyCard[kept] = card.
            END.
        END.
        SupplyTotal = kept.
        SupplyVersion = SupplyVersion + 1.
    END METHOD.

    /* The Debt lying on a card's pile (Harsh Winter). */
    METHOD PUBLIC INTEGER PileDebt(INPUT piCard AS INTEGER):
        IF NOT InSupply(piCard) THEN RETURN 0.
        RETURN mPileDebt[piCard + 1].
    END METHOD.

    /* True when the card is an Action now: Enlightenment makes the Treasures Actions too. */
    METHOD PUBLIC LOGICAL IsAction(INPUT piCard AS INTEGER):
        IF CardInfo:IsAction(piCard) THEN RETURN TRUE.
        RETURN ProphecyActive(ProphecyKind:Enlightenment) AND CardInfo:IsTreasure(piCard).
    END METHOD.

    /* True when the filter allows the card now. */
    METHOD PUBLIC LOGICAL Fits(INPUT piCard AS INTEGER, INPUT poFilter AS CardFilter):
        IF CardInfo:Matches(piCard, poFilter) THEN RETURN TRUE.
        IF NOT ProphecyActive(ProphecyKind:Enlightenment) OR NOT CardInfo:IsTreasure(piCard) THEN RETURN FALSE.
        RETURN poFilter = CardFilter:ActionCards OR poFilter = CardFilter:PeacefulActions.
    END METHOD.

    /* The buys the active player has left. Under Flourishing Trade the Action plays not used count as Buys too. */
    METHOD PUBLIC INTEGER BuysLeft():
        IF ProphecyActive(ProphecyKind:FlourishingTrade) THEN RETURN Buys + Actions.
        RETURN Buys.
    END METHOD.

    /* Uses up one buy: a Buy first, then an Action play where those may be used. */
    METHOD PUBLIC VOID SpendBuy():
        IF BuysLeft() < 1 THEN UNDO, THROW NEW GridException("There are no buys left").
        IF Buys > 0 THEN Buys = Buys - 1.
        ELSE Actions = Actions - 1.
    END METHOD.

    /* The card of the pile at a place in the supply (1 up to SupplyTotal). */
    METHOD PUBLIC INTEGER SupplyCardAt(INPUT piPlace AS INTEGER):
        IF piPlace < 1 OR piPlace > SupplyTotal THEN
            UNDO, THROW NEW GridException("No supply pile at " + STRING(piPlace)).
        RETURN mSupplyCard[piPlace].
    END METHOD.

    /* True when the card has a pile in this game. */
    METHOD PUBLIC LOGICAL InSupply(INPUT piCard AS INTEGER):
        RETURN piCard >= 0 AND piCard < EXTENT(mInSupply) AND mInSupply[piCard + 1].
    END METHOD.

    /* The cards left in a card's pile, 0 when it has none or is not in the game. */
    METHOD PUBLIC INTEGER PileCount(INPUT piCard AS INTEGER):
        IF NOT InSupply(piCard) THEN RETURN 0.
        RETURN mPile[piCard + 1].
    END METHOD.

    /* How many piles of the supply are empty. */
    METHOD PUBLIC INTEGER EmptyPiles():
        VAR INTEGER i.
        VAR INTEGER found.
        DO i = 1 TO SupplyTotal:
            IF mPile[mSupplyCard[i] + 1] = 0 THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* What a card costs now, in coins. Every rule that prices or compares a card asks the world, because a rule in play can change it. */
    METHOD PUBLIC INTEGER CostOf(INPUT piCard AS INTEGER):
        IF ProphecyActive(ProphecyKind:FlourishingTrade) THEN RETURN MAXIMUM(CardInfo:Cost(piCard) - 1, 0).
        RETURN CardInfo:Cost(piCard).
    END METHOD.

    /* The Debt in a card's cost. */
    METHOD PUBLIC INTEGER DebtOf(INPUT piCard AS INTEGER):
        RETURN CardInfo:Debt(piCard).
    END METHOD.

    /* True when the card costs "up to" piMaxCost coins: no more coins than that, and no Debt at all. */
    METHOD PUBLIC LOGICAL CostsUpTo(INPUT piCard AS INTEGER, INPUT piMaxCost AS INTEGER):
        RETURN DebtOf(piCard) = 0 AND CostOf(piCard) <= piMaxCost.
    END METHOD.

    /* True when some pile has a card costing at least piMinCost and up to piMaxCost. */
    METHOD PUBLIC LOGICAL AnyBetween(INPUT piMinCost AS INTEGER, INPUT piMaxCost AS INTEGER):
        VAR INTEGER i.
        DO i = 1 TO SupplyTotal:
            IF mPile[mSupplyCard[i] + 1] > 0 AND CostOf(mSupplyCard[i]) >= piMinCost AND CostsUpTo(mSupplyCard[i], piMaxCost) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* True when a question about the supply may be answered with this card: its pile has one, its price is in the question's range and the
       question allows that sort of card. */
    METHOD PUBLIC LOGICAL Choosable(INPUT poAsked AS PendingChoice, INPUT piCard AS INTEGER):
        RETURN PileCount(piCard) > 0 AND CostOf(piCard) >= poAsked:MinCost AND CostOf(piCard) <= poAsked:Allowance AND DebtOf(piCard) <= poAsked:MaxDebt
               AND poAsked:Allows(piCard).
    END METHOD.

    /* Gives a player Debt. */
    METHOD PUBLIC VOID TakeDebt(INPUT piSeat AS INTEGER, INPUT piDebt AS INTEGER):
        VAR DominionPlayer who = PlayerAt(piSeat).
        IF piDebt < 1 THEN RETURN.
        who:Debt = who:Debt + piDebt.
        Events:Add(DominionDeed:DebtTaken, piSeat, 0, piDebt).
        Say(who:PlayerName + " takes " + STRING(piDebt) + " Debt").
    END METHOD.

    /* The number of kingdom piles in the supply: ten, or more when a rule has added one. */
    METHOD PUBLIC INTEGER KingdomTotal():
        VAR INTEGER i.
        VAR INTEGER found.
        DO i = 1 TO SupplyTotal:
            IF CardInfo:IsKingdomCard(mSupplyCard[i]) THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* The card of the kingdom pile at a place (1 up to KingdomTotal), in the order the piles were added. */
    METHOD PUBLIC INTEGER KingdomCardAt(INPUT piPlace AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER found.
        DO i = 1 TO SupplyTotal:
            IF NOT CardInfo:IsKingdomCard(mSupplyCard[i]) THEN NEXT.
            found = found + 1.
            IF found = piPlace THEN RETURN mSupplyCard[i].
        END.
        UNDO, THROW NEW GridException("No kingdom pile at " + STRING(piPlace)).
    END METHOD.

    /* The kingdom place of a card's pile, 0 for a fixed pile or a card with no pile. */
    METHOD PUBLIC INTEGER KingdomPlaceOf(INPUT piCard AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER found.
        DO i = 1 TO SupplyTotal:
            IF NOT CardInfo:IsKingdomCard(mSupplyCard[i]) THEN NEXT.
            found = found + 1.
            IF mSupplyCard[i] = piCard THEN RETURN found.
        END.
        RETURN 0.
    END METHOD.

    /* True when some pile has a card costing at most piMaxCost. */
    METHOD PUBLIC LOGICAL AnyGainable(INPUT piMaxCost AS INTEGER):
        VAR INTEGER i.
        DO i = 1 TO SupplyTotal:
            IF mPile[mSupplyCard[i] + 1] > 0 AND CostsUpTo(mSupplyCard[i], piMaxCost) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* True when some pile has a card costing at most piMaxCost that the filter allows. */
    METHOD PUBLIC LOGICAL AnyGainableOf(INPUT piMaxCost AS INTEGER, INPUT poFilter AS CardFilter):
        VAR INTEGER i.
        DO i = 1 TO SupplyTotal:
            IF mPile[mSupplyCard[i] + 1] > 0 AND CostsUpTo(mSupplyCard[i], piMaxCost) AND Fits(mSupplyCard[i], poFilter) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* How many cards of the seat's hand the filter allows. */
    METHOD PUBLIC INTEGER CountInHand(INPUT piSeat AS INTEGER, INPUT poFilter AS CardFilter):
        VAR INTEGER i.
        VAR INTEGER found.
        VAR CardZone hand = PlayerAt(piSeat):Hand.
        DO i = 1 TO hand:Total:
            IF Fits(hand:CardAt(i), poFilter) THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* True when the seat holds the card in hand. */
    METHOD PUBLIC LOGICAL HasInHand(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        RETURN PlayerAt(piSeat):Hand:CountOf(piCard) > 0.
    END METHOD.

    /* Takes a card from its pile and puts it in the seat's discard pile. Returns false (and changes nothing) when the pile is empty or is not in the game. */
    METHOD PUBLIC VOID UseProphecy(INPUT poProphecy AS ProphecyKind, INPUT piSuns AS INTEGER):
        Prophecy = INTEGER(poProphecy).
        Suns = piSuns.
    END METHOD.

    /* True when this is the game's Prophecy and it has come true. */
    METHOD PUBLIC LOGICAL ProphecyActive(INPUT poProphecy AS ProphecyKind):
        IF Prophecy = ? OR Suns > 0 THEN RETURN FALSE.
        RETURN Prophecy = INTEGER(poProphecy).
    END METHOD.

    METHOD PUBLIC VOID RemoveSun():
        IF Prophecy <> ? AND Suns > 0 THEN Suns = Suns - 1.
        IF Prophecy <> ? AND Suns = 0 AND SunRoseOn = ? AND ActiveSeat >= 1 AND ActiveSeat <= PlayerCount THEN SunRoseOn = PlayerAt(ActiveSeat):Turns.
    END METHOD.

    /* Puts an Event in the game, as one of at most two. */
    METHOD PUBLIC VOID AddEvent(INPUT poEvent AS EventKind):
        IF EventTotal >= 2 THEN UNDO, THROW NEW GridException("A game has at most two Events").
        EventTotal = EventTotal + 1.
        mEvent[EventTotal] = INTEGER(poEvent).
    END METHOD.

    /* The Event in a place, 1 up. */
    METHOD PUBLIC EventKind EventAt(INPUT piPlace AS INTEGER):
        IF piPlace < 1 OR piPlace > EventTotal THEN UNDO, THROW NEW GridException("There is no Event " + STRING(piPlace)).
        RETURN EventKind:GetEnum(mEvent[piPlace]).
    END METHOD.

    /* True when the Event is in the game. */
    METHOD PUBLIC LOGICAL HasEvent(INPUT poEvent AS EventKind):
        VAR INTEGER i.
        DO i = 1 TO EventTotal:
            IF mEvent[i] = INTEGER(poEvent) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* What follows from any card gained. */
    /* Where a gained card goes: where the card gaining it says, unless the Prophecy says otherwise. */
    METHOD PRIVATE CardZone Landing(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER, INPUT poUsual AS CardZone):
        IF ProphecyActive(ProphecyKind:RapidExpansion) AND (CardInfo:IsAction(piCard) OR CardInfo:IsTreasure(piCard)) THEN
            RETURN PlayerAt(piSeat):Coming.
        IF ProphecyActive(ProphecyKind:Progress) THEN RETURN PlayerAt(piSeat):Deck.
        RETURN poUsual.
    END METHOD.

    METHOD PRIVATE VOID AfterGain(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        IF piSeat = ActiveSeat AND Phase = TurnPhase:Buying AND NOT Cleaning THEN GainedInBuy = TRUE.
        IF piSeat = ActiveSeat THEN GainsThisTurn = GainsThisTurn + 1.
        IF piCard = INTEGER(CardKind:Gold) THEN PlayerAt(piSeat):GainedGold = TRUE.
        IF ProphecyActive(ProphecyKind:Bureaucracy) AND CostOf(piCard) + DebtOf(piCard) > 0 THEN GainCard(piSeat, INTEGER(CardKind:Copper)).
        IF ProphecyActive(ProphecyKind:HarshWinter) AND piSeat = ActiveSeat AND InSupply(piCard) THEN Winter(piSeat, piCard).
        IF ProphecyActive(ProphecyKind:Growth) AND CardInfo:IsTreasure(piCard) THEN
        DO:
            Growing:AddCard(piCard).
            GrowingSeats:AddCard(piSeat).
        END.
    END METHOD.

    /* Harsh Winter: the Debt on the pile is taken, or 2 is put there. */
    METHOD PRIVATE VOID Winter(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        IF mPileDebt[piCard + 1] > 0 THEN
        DO:
            TakeDebt(piSeat, mPileDebt[piCard + 1]).
            mPileDebt[piCard + 1] = 0.
        END.
        ELSE mPileDebt[piCard + 1] = 2.
    END METHOD.

    METHOD PUBLIC LOGICAL GainCard(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        IF PileCount(piCard) < 1 THEN RETURN FALSE.
        Landing(piSeat, piCard, PlayerAt(piSeat):Discard):AddCard(piCard).
        TakeFromPile(piSeat, piCard).
        RETURN TRUE.
    END METHOD.

    /* Takes a card from its pile and puts it in the seat's hand (for a card that gains to the hand). Returns false when the pile is empty. */
    METHOD PUBLIC LOGICAL GainToHand(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        IF PileCount(piCard) < 1 THEN RETURN FALSE.
        Landing(piSeat, piCard, PlayerAt(piSeat):Hand):AddCard(piCard).
        TakeFromPile(piSeat, piCard).
        RETURN TRUE.
    END METHOD.

    /* Takes a card from its pile and puts it on top of the seat's deck. Returns false when the pile is empty. */
    METHOD PUBLIC LOGICAL GainToDeck(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        IF PileCount(piCard) < 1 THEN RETURN FALSE.
        Landing(piSeat, piCard, PlayerAt(piSeat):Deck):AddCard(piCard).
        TakeFromPile(piSeat, piCard).
        RETURN TRUE.
    END METHOD.

    /* Makes sure the seat's deck has a card to look at, shuffling the discard pile into a new deck when it is empty. False when both are. */
    METHOD PUBLIC LOGICAL RefillDeck(INPUT piSeat AS INTEGER):
        VAR DominionPlayer who = PlayerAt(piSeat).
        IF who:Deck:Total > 0 THEN RETURN TRUE.
        IF who:Discard:Total = 0 THEN RETURN FALSE.
        who:Discard:MoveAllTo(who:Deck).
        who:Deck:ShuffleWith(Dice).
        SinkShadows(who:Deck).
        Events:Add(DominionDeed:Shuffled, piSeat, 0, 0).
        RETURN TRUE.
    END METHOD.

    /* Moves the card at a hand position to the top of the seat's deck and returns it. */
    METHOD PUBLIC INTEGER PutOnDeck(INPUT piSeat AS INTEGER, INPUT piPosition AS INTEGER):
        VAR INTEGER card = PlayerAt(piSeat):Hand:TakeAt(piPosition).
        PlayerAt(piSeat):Deck:AddCard(card).
        RETURN card.
    END METHOD.

    /* Puts a card that is not in anyone's hand into the trash. */
    METHOD PUBLIC VOID TrashLoose(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        TrashPile:AddCard(piCard).
        Events:Add(DominionDeed:Trashed, piSeat, piCard, 0).
    END METHOD.

    /* Moves the newest card of that kind in the trash to the seat's discard pile. False when the trash has none. */
    METHOD PUBLIC LOGICAL GainFromTrash(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        VAR INTEGER i.
        DO i = TrashPile:Total TO 1 BY -1:
            IF TrashPile:CardAt(i) = piCard THEN
            DO:
                TrashPile:TakeAt(i).
                Landing(piSeat, piCard, PlayerAt(piSeat):Discard):AddCard(piCard).
                Events:Add(DominionDeed:Gained, piSeat, piCard, 0).
                AfterGain(piSeat, piCard).
                RETURN TRUE.
            END.
        END.
        RETURN FALSE.
    END METHOD.

    /* Draws up to piHowMany cards into the seat's hand. When the deck runs out the discard pile is shuffled to make a new one, and when both are empty the drawing stops. Returns the cards drawn. */
    METHOD PRIVATE VOID SinkShadows(INPUT poDeck AS CardZone):
        VAR INTEGER i.
        DO i = 1 TO poDeck:Total:
            IF CardInfo:IsShadow(poDeck:CardAt(i)) THEN poDeck:Sink(i).
        END.
    END METHOD.

    /* The Shadow cards in a deck, which can be played from there. */
    METHOD PUBLIC INTEGER ShadowsInDeck(INPUT piSeat AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER found.
        VAR CardZone deck = PlayerAt(piSeat):Deck.
        DO i = 1 TO deck:Total:
            IF CardInfo:IsShadow(deck:CardAt(i)) THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* What a seat can play from: the places of its hand, followed by the Shadow cards in its deck, the nearest the top first. */
    METHOD PUBLIC INTEGER ReachTotal(INPUT piSeat AS INTEGER):
        RETURN PlayerAt(piSeat):Hand:Total + ShadowsInDeck(piSeat).
    END METHOD.

    METHOD PUBLIC INTEGER CardInReach(INPUT piSeat AS INTEGER, INPUT piPlace AS INTEGER):
        VAR DominionPlayer who = PlayerAt(piSeat).
        IF piPlace <= who:Hand:Total THEN RETURN who:Hand:CardAt(piPlace).
        RETURN who:Deck:CardAt(DeckPlace(piSeat, piPlace - who:Hand:Total)).
    END METHOD.

    /* Takes the card at a place in reach out of the hand or the deck, and returns it. */
    METHOD PUBLIC INTEGER TakeInReach(INPUT piSeat AS INTEGER, INPUT piPlace AS INTEGER):
        VAR DominionPlayer who = PlayerAt(piSeat).
        IF piPlace <= who:Hand:Total THEN RETURN who:Hand:TakeAt(piPlace).
        RETURN who:Deck:TakeAt(DeckPlace(piSeat, piPlace - who:Hand:Total)).
    END METHOD.

    /* The position in the deck of a Shadow card, counted from the top. */
    METHOD PRIVATE INTEGER DeckPlace(INPUT piSeat AS INTEGER, INPUT piShadow AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER found.
        VAR CardZone deck = PlayerAt(piSeat):Deck.
        DO i = deck:Total TO 1 BY -1:
            IF CardInfo:IsShadow(deck:CardAt(i)) THEN found = found + 1.
            IF found = piShadow THEN RETURN i.
        END.
        UNDO, THROW NEW GridException("There is no Shadow card " + STRING(piShadow) + " in the deck").
    END METHOD.

    /* A card goes back on its supply pile. A card whose pile has gone from the supply has nowhere to go back to: nothing happens. */
    METHOD PUBLIC VOID ReturnToPile(INPUT piCard AS INTEGER):
        IF NOT InSupply(piCard) THEN RETURN.
        mPile[piCard + 1] = mPile[piCard + 1] + 1.
    END METHOD.

    METHOD PUBLIC INTEGER DrawCards(INPUT piSeat AS INTEGER, INPUT piHowMany AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER drawn.
        VAR DominionPlayer who = PlayerAt(piSeat).
        DO i = 1 TO piHowMany:
            IF NOT RefillDeck(piSeat) THEN LEAVE.
            who:Hand:AddCard(who:Deck:TakeTop()).
            Events:Add(DominionDeed:Drew, piSeat, who:Hand:CardAt(who:Hand:Total), who:Hand:Total).
            drawn = drawn + 1.
        END.
        RETURN drawn.
    END METHOD.

    /* Moves the card at a hand position to the seat's discard pile and returns it. */
    METHOD PUBLIC INTEGER DiscardFromHand(INPUT piSeat AS INTEGER, INPUT piPosition AS INTEGER):
        VAR DominionPlayer who = PlayerAt(piSeat).
        VAR INTEGER card = who:Hand:TakeAt(piPosition).
        who:Discard:AddCard(card).
        Events:Add(DominionDeed:Discarded, piSeat, card, piPosition).
        RETURN card.
    END METHOD.

    /* Moves the card at a hand position to the trash and returns it. */
    METHOD PUBLIC INTEGER TrashFromHand(INPUT piSeat AS INTEGER, INPUT piPosition AS INTEGER):
        VAR INTEGER card = PlayerAt(piSeat):Hand:TakeAt(piPosition).
        TrashPile:AddCard(card).
        Events:Add(DominionDeed:Trashed, piSeat, card, piPosition).
        RETURN card.
    END METHOD.

    /* A card has been gained: its pile is one shorter. */
    METHOD PRIVATE VOID TakeFromPile(INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        mPile[piCard + 1] = mPile[piCard + 1] - 1.
        Events:Add(DominionDeed:Gained, piSeat, piCard, 0).
        IF mPile[piCard + 1] = 0 THEN Events:Add(DominionDeed:PileRanOut, piSeat, piCard, 0).
        AfterGain(piSeat, piCard).
    END METHOD.

    /* Adds a line to the log. A line about the player called You is put right ("You buy Silver", not "You buys Silver"). */
    METHOD PUBLIC VOID Say(INPUT pcText AS CHARACTER):
        GameLog:AddLine((IF pcText BEGINS "You " THEN SecondPerson(pcText) ELSE pcText)).
    END METHOD.

    METHOD PRIVATE CHARACTER SecondPerson(INPUT pcText AS CHARACTER):
        VAR CHARACTER verb = ENTRY(2, pcText, " ").
        CASE verb:
            WHEN "trashes" THEN ENTRY(2, pcText, " ") = "trash".
            OTHERWISE ENTRY(2, pcText, " ") = SUBSTRING(verb, 1, LENGTH(verb) - 1).
        END CASE.
        RETURN pcText.
    END METHOD.

    /* Puts a question to a player. The game waits until Turn:Choose answers it. */
    METHOD PUBLIC VOID Ask(INPUT poKind AS ChoiceKind, INPUT piSeat AS INTEGER, INPUT piSource AS INTEGER, INPUT piStage AS INTEGER, INPUT piMinPicks AS INTEGER, INPUT piMaxPicks AS INTEGER, INPUT piAllowance AS INTEGER, INPUT pcHint AS CHARACTER):
        IF VALID-OBJECT(Pending) THEN UNDO, THROW NEW GridException("A question is already waiting for an answer").
        Pending = NEW PendingChoice(poKind, piSeat, piSource, piStage, piMinPicks, piMaxPicks, piAllowance, pcHint).
        Pending:TreasuresAreActions = ProphecyActive(ProphecyKind:Enlightenment).
    END METHOD.

    /* Forgets the waiting question (Turn:Choose does this before it hands the answer to the card). */
    METHOD PUBLIC VOID ClearAsk():
        Pending = ?.
    END METHOD.

END CLASS.
