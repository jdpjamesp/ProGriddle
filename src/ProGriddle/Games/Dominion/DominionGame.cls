/* A game of Dominion from the outside (it keeps each computer seat's IBrain): add the players (a brain for each computer, none for the human), Begin it, and then either call the Turn commands for the human or call Step to let the computer players move one step at a time. Step is one move (play an action, play the treasures, buy a card, answer a question, end the turn), so a screen can pause between moves and the player can follow what the computers do. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionGame FINAL:

    VAR PRIVATE IBrain[4] mBrain.

    DEFINE PUBLIC PROPERTY World AS DominionWorld NO-UNDO
        GET.
        PRIVATE SET.

    /* The random source is used for every shuffle and for the first player. */
    CONSTRUCTOR PUBLIC DominionGame(INPUT poDice AS IRandom):
        World = NEW DominionWorld(poDice).
    END CONSTRUCTOR.

    /* Adds a player in the next seat. poBrain is a computer's mind, or unknown for the human. Returns the seat. */
    METHOD PUBLIC INTEGER AddPlayer(INPUT pcName AS CHARACTER, INPUT poBrain AS IBrain):
        VAR INTEGER seat = World:AddPlayer(pcName).
        mBrain[seat] = poBrain.
        RETURN seat.
    END METHOD.

    /* True when the seat is played by a person (it has no brain). */
    METHOD PUBLIC LOGICAL IsHuman(INPUT piSeat AS INTEGER):
        IF piSeat < 1 OR piSeat > World:PlayerCount THEN UNDO, THROW NEW GridException("No player in seat " + STRING(piSeat)).
        RETURN NOT VALID-OBJECT(mBrain[piSeat]).
    END METHOD.

    /* Deals the game and starts the first turn. pcKingdom is ten card names, or empty for a random kingdom. */
    METHOD PUBLIC VOID Begin(INPUT pcKingdom AS CHARACTER):
        DominionSetup:Start(World, pcKingdom).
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
                IF HasTreasureInHand() THEN Turn:PlayAllTreasures(World).
                ELSE
                DO:
                    pick = (IF World:Buys < 1 THEN ? ELSE brain:ChooseBuy(World)).
                    IF pick = ? THEN Turn:EndTurn(World).
                    ELSE Turn:Buy(World, pick).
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

    METHOD PRIVATE LOGICAL HasTreasureInHand():
        VAR INTEGER i.
        VAR CardZone hand = World:PlayerAt(World:ActiveSeat):Hand.
        DO i = 1 TO hand:Total:
            IF CardInfo:IsTreasure(hand:CardAt(i)) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

END CLASS.
