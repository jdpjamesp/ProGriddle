/* A game of Dominion from the outside: add the players (a brain for each computer, none for the human), Begin it, and then either call the Turn commands for the human or let the clock run the computer players. A window drives it as a real time game: Tick is given the milliseconds that went by, and every PaceMs of them the computer player who has to act makes one move (Step: play an action, play the treasures, buy an Event or a card, answer a question, or end the turn), so the human can follow what the computers do. It keeps each computer seat's IBrain, and what it needs to start the game again (Initialise). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionGame FINAL IMPLEMENTS IRealTimeGame, IAnimated:

    VAR PRIVATE IBrain[4] mBrain.
    VAR PRIVATE CHARACTER[4] mPlayerName.
    VAR PRIVATE INTEGER mPlayers.
    VAR PRIVATE CHARACTER mKingdom.
    VAR PRIVATE LOGICAL mBegun.
    VAR PRIVATE IRandom mDice.
    VAR PRIVATE INTEGER mWaitMs.

    DEFINE PUBLIC PROPERTY World AS DominionWorld NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Name AS CHARACTER NO-UNDO INITIAL "Dominion"
        GET.

    /* The window's grid for the game. The picture is on the painter's own canvas, so this is a token one. */
    DEFINE PUBLIC PROPERTY Grid AS Grid NO-UNDO
        GET.
        PRIVATE SET.

    /* True once the game has ended. */
    DEFINE PUBLIC PROPERTY IsOver AS LOGICAL NO-UNDO
        GET():
            RETURN World:GameOver.
        END GET.

    /* While true the clock does nothing. */
    DEFINE PUBLIC PROPERTY Paused AS LOGICAL NO-UNDO
        GET.
        SET.

    /* The screen has time based parts (the zoom card's wait, the title, the banners), so it is always drawn on every tick. */
    DEFINE PUBLIC PROPERTY Animating AS LOGICAL NO-UNDO INITIAL TRUE
        GET.

    /* While true the computer players wait, but the clock runs on: another screen is over the table. */
    DEFINE PUBLIC PROPERTY Held AS LOGICAL NO-UNDO
        GET.
        SET.

    /* The milliseconds between two moves of the computer players. */
    DEFINE PUBLIC PROPERTY PaceMs AS INTEGER NO-UNDO INITIAL 500
        GET.
        SET.

    /* The milliseconds the clock has run, not counting the time paused. */
    DEFINE PUBLIC PROPERTY ClockMs AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The random source is used for every shuffle and for the first player. */
    /* The Prophecy and the Riverboats' card the next games are to be dealt, unknown to draw them. */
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

    CONSTRUCTOR PUBLIC DominionGame(INPUT poDice AS IRandom):
        THIS-OBJECT(NEW Grid(NEW ArrayStore(1, 1, "state")), poDice).
    END CONSTRUCTOR.

    CONSTRUCTOR PUBLIC DominionGame(INPUT poGrid AS Grid, INPUT poDice AS IRandom):
        IF NOT VALID-OBJECT(poGrid) THEN UNDO, THROW NEW GridException("A Dominion game needs a grid").
        IF NOT VALID-OBJECT(poDice) THEN UNDO, THROW NEW GridException("A Dominion game needs a random source").
        Grid = poGrid.
        mDice = poDice.
        World = NEW DominionWorld(poDice).
    END CONSTRUCTOR.

    /* Adds a player in the next seat. poBrain is a computer's mind, or unknown for the human. Returns the seat. */
    METHOD PUBLIC INTEGER AddPlayer(INPUT pcName AS CHARACTER, INPUT poBrain AS IBrain):
        VAR INTEGER seat = World:AddPlayer(pcName).
        mBrain[seat] = poBrain.
        mPlayerName[seat] = pcName.
        mPlayers = seat.
        RETURN seat.
    END METHOD.

    /* True when the seat is played by a person (it has no brain). */
    METHOD PUBLIC LOGICAL IsHuman(INPUT piSeat AS INTEGER):
        IF piSeat < 1 OR piSeat > World:PlayerCount THEN UNDO, THROW NEW GridException("No player in seat " + STRING(piSeat)).
        RETURN NOT VALID-OBJECT(mBrain[piSeat]).
    END METHOD.

    /* Deals the game and starts the first turn. pcKingdom is ten card names, or empty for a random kingdom. */
    METHOD PUBLIC VOID Begin(INPUT pcKingdom AS CHARACTER):
        mKingdom = pcKingdom.
        mBegun = TRUE.
        mWaitMs = PaceMs.
        Wishes().
        DominionSetup:Start(World, pcKingdom).
    END METHOD.

    /* Starts the game again with the same players and the same kingdom choice (a new shuffle, from the random source that goes on). Does nothing before Begin. */
    METHOD PUBLIC VOID Initialise():
        VAR INTEGER seat.
        IF NOT mBegun THEN RETURN.
        World = NEW DominionWorld(mDice).
        DO seat = 1 TO mPlayers:
            World:AddPlayer(mPlayerName[seat]).
        END.
        ClockMs = 0.
        mWaitMs = PaceMs.
        Wishes().
        DominionSetup:Start(World, mKingdom).
    END METHOD.

    METHOD PRIVATE VOID Wishes():
        World:WantedProphecy = WantedProphecy.
        World:WantedBoat = WantedBoat.
        World:WantedEvents = WantedEvents.
    END METHOD.

    /* Takes every player away, so that a game with other players can be set up and begun. */
    METHOD PUBLIC VOID ClearSeats():
        World = NEW DominionWorld(mDice).
        mPlayers = 0.
        mBegun = FALSE.
    END METHOD.

    /* Releases the grid. */
    METHOD PUBLIC VOID Dispose():
        IF VALID-OBJECT(Grid) THEN Grid:Dispose().
    END METHOD.

    /* True while the game is waiting for the human (the seat that has to act has no brain) and is not over. */
    METHOD PUBLIC LOGICAL AwaitingHuman():
        IF World:GameOver THEN RETURN FALSE.
        RETURN IsHuman(World:ActorSeat()).
    END METHOD.

    /* Makes one move for the computer player who has to act and returns true, or returns false (and does nothing) when the game is over or it is the human's move. */
    METHOD PUBLIC LOGICAL Step():
        VAR IBrain brain.
        VAR INTEGER pick.
        IF World:GameOver OR AwaitingHuman() THEN RETURN FALSE.
        brain = mBrain[World:ActorSeat()].
        IF VALID-OBJECT(World:Pending) THEN
        DO:
            Turn:Choose(World, brain:Answer(World)).
            RETURN TRUE.
        END.
        CASE World:Phase:
            WHEN TurnPhase:Acting THEN
            DO:
                pick = brain:ChooseAction(World).
                IF pick > 0 THEN Turn:PlayAction(World, pick).
                ELSE Turn:EndActions(World).
            END.
            OTHERWISE
            DO:
                /* a Treasure drawn after an Event was bought stays in hand */
                IF HasTreasureInHand() AND NOT World:EventBought THEN Turn:PlayAllTreasures(World).
                ELSE IF World:Coins > 0 AND World:PlayerAt(World:ActiveSeat):Debt > 0 THEN Turn:PayDebt(World).
                ELSE
                DO:
                    pick = (IF World:BuysLeft() < 1 OR World:PlayerAt(World:ActiveSeat):Debt > 0 THEN ? ELSE brain:ChooseEvent(World)).
                    IF pick <> ? THEN Turn:BuyEvent(World, EventKind:GetEnum(pick)).
                    ELSE
                    DO:
                        pick = (IF World:BuysLeft() < 1 OR World:PlayerAt(World:ActiveSeat):Debt > 0 THEN ? ELSE brain:ChooseBuy(World)).
                        IF pick = ? THEN Turn:EndTurn(World).
                        ELSE Turn:Buy(World, pick).
                    END.
                END.
            END.
        END CASE.
        RETURN TRUE.
    END METHOD.

    /* Steps until the human has to act or the game is over, at most piMaxSteps moves (a guard against a brain that never ends). Returns the moves made. Throws GridException when the limit is reached. */
    METHOD PUBLIC INTEGER StepUntilHuman(INPUT piMaxSteps AS INTEGER):
        VAR INTEGER moves.
        DO WHILE Step():
            moves = moves + 1.
            IF moves >= piMaxSteps THEN UNDO, THROW NEW GridException("The computer players made " + STRING(moves) + " moves without stopping").
        END.
        RETURN moves.
    END METHOD.

    /* Moves time on by piElapsedMs milliseconds. Every PaceMs of them, while a computer player has to act, it makes one move (the human's own moves wait for the human, and the pace starts again from when the human has finished). Returns false while Paused and true otherwise, move or no move, because the screen has things that change with the clock alone (the card under the pointer, a message that goes, the title) and the controller redraws only on true: the painter finds out whether anything did change. No move is made before Begin, when the game is over or while Held. */
    METHOD PUBLIC LOGICAL Tick(INPUT piElapsedMs AS INTEGER):
        IF Paused THEN RETURN FALSE.
        ClockMs = ClockMs + piElapsedMs.
        IF Held OR NOT mBegun OR World:GameOver THEN RETURN TRUE.
        IF AwaitingHuman() THEN
        DO:
            mWaitMs = PaceMs.
            RETURN TRUE.
        END.
        mWaitMs = mWaitMs - piElapsedMs.
        IF mWaitMs > 0 THEN RETURN TRUE.
        mWaitMs = PaceMs.
        Step().
        RETURN TRUE.
    END METHOD.

    METHOD PRIVATE LOGICAL HasTreasureInHand():
        VAR INTEGER i.
        VAR CardZone hand = World:PlayerAt(World:ActiveSeat):Hand.
        DO i = 1 TO hand:Total:
            IF CardInfo:IsTreasure(hand:CardAt(i)) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

END CLASS.
