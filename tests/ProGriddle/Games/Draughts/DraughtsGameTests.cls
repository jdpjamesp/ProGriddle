USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.
USING ProGriddle.UI.Text.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

/* The game with the computer's moves scripted and the player model replaced by a double. The board
   is read back as text with the symbols of DraughtsLook:TextSymbols(), rows separated by "/". The
   player is Black by default, so the board is drawn the other way up: black at the bottom. */
CLASS ProGriddle.Games.Draughts.DraughtsGameTests:

    VAR PRIVATE DraughtsGame mGame.
    VAR PRIVATE FixedModel mModel.
    VAR PRIVATE ScriptedDraughtsOpponent mOpponent.
    VAR PRIVATE TextGridRenderer mText.

    @Setup.
    METHOD PUBLIC VOID BuildGame():
        Build("22-18").
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID DisposeGame():
        IF VALID-OBJECT(mGame) THEN mGame:Dispose().
    END METHOD.

    METHOD PRIVATE VOID Build(INPUT pcComputerMoves AS CHARACTER):
        IF VALID-OBJECT(mGame) THEN mGame:Dispose().
        mModel = NEW FixedModel(50).
        mOpponent = NEW ScriptedDraughtsOpponent(pcComputerMoves).
        mGame = DraughtsFactory:Create(mOpponent, mModel).
        mText = NEW TextGridRenderer("view", DraughtsLook:TextSymbols()).
    END METHOD.

    METHOD PRIVATE CHARACTER Board():
        RETURN REPLACE(mText:ToText(mGame:Grid), CHR(10), "/").
    END METHOD.

    /* one row of the board, 0 for the top */
    METHOD PRIVATE CHARACTER BoardRow(INPUT piRow AS INTEGER):
        RETURN ENTRY(piRow + 1, Board(), "/").
    END METHOD.

    /* click the cell where a square is shown */
    METHOD PRIVATE LOGICAL ClickSquare(INPUT piSquare AS INTEGER):
        VAR INTEGER cell = mGame:CellOfSquare(piSquare).
        RETURN mGame:ClickCell(mGame:Grid:XOf(cell), mGame:Grid:YOf(cell)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANewGameStartsWithBlackAtTheBottomForABlackPlayer():
        Assert:Equals("_w_w_w_w/w_w_w_w_/_w_w_w_w/._._._._/_._._._./b_b_b_b_/_b_b_b_b/b_b_b_b_", Board()).
        Assert:Equals(1, mGame:PlayerSide).
        Assert:Equals(1, mGame:SideToMove).
        Assert:IsTrue(mGame:IsPlayerTurn).
        Assert:IsTrue(mGame:Flipped).
        Assert:IsFalse(mGame:IsOver).
        Assert:Equals(0, mGame:Turn).
        Assert:Equals(1, mModel:GamesBegun).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AWhitePlayerSeesTheBoardTheRightWayUpAndTheComputerMovesFirst():
        Build("11-15").
        mGame:NewGame(2).
        Assert:Equals(2, mGame:PlayerSide).
        Assert:IsFalse(mGame:Flipped).
        Assert:Equals(2, mGame:SideToMove).
        Assert:Equals(1, mGame:Turn).
        Assert:Equals("11-15", mGame:LastMove).
        Assert:Equals("Computer plays 11-15", mGame:LastEvent).
        Assert:Equals("_b_b_b_b/b_b_b_b_/_b_b_-_b/._._b_._/_._._._./w_w_w_w_/_w_w_w_w/w_w_w_w_", Board()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NewGameNeedsBlackOrWhite():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            mGame:NewGame(3).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID InitialiseKeepsTheSideAndStartsAgain():
        Build("11-15,9-13").
        mGame:NewGame(2).
        mGame:PlayMove("23-19").
        mGame:Initialise().
        Assert:Equals(2, mGame:PlayerSide).
        Assert:Equals(1, mGame:Turn).
        Assert:Equals("11-15", mGame:LastMove).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingAPiecePicksItAndLightsItsTargets():
        Assert:IsTrue(ClickSquare(11)).
        Assert:Equals(11, mGame:SelectedSquare).
        Assert:Equals("_+_+_._.", BoardRow(4)).
        Assert:Equals("b_1_b_b_", BoardRow(5)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingATargetMakesTheMoveAndTheComputerReplies():
        ClickSquare(11).
        Assert:IsTrue(ClickSquare(15)).
        Assert:Equals(1, DraughtsRules:PieceAt(mGame:Position, 15)).
        Assert:Equals(0, DraughtsRules:PieceAt(mGame:Position, 11)).
        Assert:Equals(3, DraughtsRules:PieceAt(mGame:Position, 18)).
        Assert:Equals(0, DraughtsRules:PieceAt(mGame:Position, 22)).
        Assert:Equals(2, mGame:Turn).
        Assert:Equals(1, mGame:SideToMove).
        Assert:Equals("22-18", mGame:LastMove).
        Assert:Equals("Computer plays 22-18", mGame:LastEvent).
        Assert:Equals(0, mGame:SelectedSquare).
        Assert:Equals(1, mOpponent:Calls).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OnlyThePlayersMovesAreShownToTheModel():
        mGame:PlayMove("11-15").
        Assert:Equals("11-15", mModel:MovesObserved).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheLastMoveLeavesATrailOnItsStartingSquare():
        mGame:PlayMove("11-15").
        /* the computer's 22-18 left square 22 empty, which is the fifth column of the third row */
        Assert:Equals("_w_w_-_w", BoardRow(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AJumpThatGoesOnIsMadeOneHopAtATime():
        Build("30-26").
        mGame:LoadPosition(DraughtsBoards:Build("5:1,9:3,18:3,30:3"), 1).
        ClickSquare(5).
        Assert:IsTrue(ClickSquare(14)).
        Assert:Equals(5, mGame:SelectedSquare).
        Assert:Equals(1, DraughtsRules:PieceAt(mGame:Position, 5)).
        Assert:Equals(3, DraughtsRules:PieceAt(mGame:Position, 9)).
        Assert:IsTrue(ClickSquare(23)).
        Assert:Equals(0, DraughtsRules:PieceAt(mGame:Position, 9)).
        Assert:Equals(0, DraughtsRules:PieceAt(mGame:Position, 18)).
        Assert:Equals(1, DraughtsRules:PieceAt(mGame:Position, 23)).
        Assert:Equals(1, mGame:PiecesOf(2)).
        Assert:Equals("5x14x23", mModel:MovesObserved).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMustCapturePositionOnlyLetsTheCapturingPieceBePicked():
        mGame:LoadPosition(DraughtsBoards:Build("5:1,14:1,18:3,30:3"), 1).
        Assert:IsFalse(ClickSquare(5)).
        Assert:Equals("You must capture", mGame:TakeNotice()).
        Assert:Equals(0, mGame:SelectedSquare).
        Assert:IsTrue(ClickSquare(14)).
        Assert:Equals(14, mGame:SelectedSquare).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APieceThatCannotMoveSaysSo():
        /* a black man on the far row (32) has nowhere to go */
        mGame:LoadPosition(DraughtsBoards:Build("1:1,32:1,30:3"), 1).
        Assert:IsFalse(ClickSquare(32)).
        Assert:Equals("That piece cannot move", mGame:TakeNotice()).
        Assert:IsTrue(ClickSquare(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingASquareThePickedPieceCannotReachSaysSo():
        ClickSquare(11).
        Assert:IsFalse(ClickSquare(14)).
        Assert:Equals("That is not a legal move", mGame:TakeNotice()).
        Assert:Equals(11, mGame:SelectedSquare).
        Assert:Equals("", mGame:TakeNotice()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingALightSquareOrNothingPickedDoesNothing():
        Assert:IsFalse(mGame:ClickCell(0, 0)).
        Assert:IsFalse(mGame:ClickCell(9, 9)).
        Assert:IsFalse(ClickSquare(15)).
        Assert:Equals(0, mGame:SelectedSquare).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingAnotherOwnPieceChangesThePick():
        ClickSquare(11).
        Assert:IsTrue(ClickSquare(10)).
        Assert:Equals(10, mGame:SelectedSquare).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CancelPickPutsThePieceBack():
        Assert:IsFalse(mGame:CancelPick()).
        ClickSquare(11).
        Assert:IsTrue(mGame:CancelPick()).
        Assert:Equals(0, mGame:SelectedSquare).
        Assert:IsFalse(mGame:CancelPick()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WinningCapturesTheLastPieceAndTellsTheModel():
        mGame:LoadPosition(DraughtsBoards:Build("14:1,18:3"), 1).
        mGame:PlayMove("14x23").
        Assert:IsTrue(mGame:IsOver).
        Assert:IsTrue(mGame:IsWon).
        Assert:IsFalse(mGame:IsLost).
        Assert:IsFalse(mGame:IsDrawn).
        Assert:IsTrue(mGame:Result = DraughtsResult:PlayerWon).
        Assert:IsTrue(mModel:LastResult = DraughtsResult:PlayerWon).
        Assert:Equals(0, mOpponent:Calls).
        Assert:IsFalse(mGame:IsPlayerTurn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASideWithNoMovesLosesAtOnce():
        mGame:LoadPosition(DraughtsBoards:Build("30:3"), 1).
        Assert:IsTrue(mGame:IsOver).
        Assert:IsTrue(mGame:IsLost).
        Assert:IsTrue(mModel:LastResult = DraughtsResult:PlayerLost).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AfterTheGameIsOverClicksAreRefusedWithAnExplanation():
        mGame:LoadPosition(DraughtsBoards:Build("30:3"), 1).
        Assert:IsFalse(mGame:ClickCell(0, 0)).
        Assert:Equals("The game is over. Press F2 for a new one", mGame:TakeNotice()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EightyQuietHalfMovesMakeADraw():
        VAR INTEGER i.
        Build("32-28,28-32").
        mGame:LoadPosition(DraughtsBoards:Build("1:2,32:4"), 1).
        DO i = 1 TO 40:
            Assert:IsFalse(mGame:IsOver).
            mGame:PlayMove((IF i MODULO 2 = 1 THEN "1-5" ELSE "5-1")).
        END.
        Assert:IsTrue(mGame:IsOver).
        Assert:IsTrue(mGame:IsDrawn).
        Assert:Equals(80, mGame:QuietMoves).
        Assert:IsTrue(mModel:LastResult = DraughtsResult:Drawn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACaptureOrAManMoveRestartsTheQuietCount():
        mGame:PlayMove("11-15").
        Assert:Equals(0, mGame:QuietMoves).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TakeBackPutsTheGameBackBeforeTheLastMove():
        mGame:PlayMove("11-15").
        Assert:IsTrue(mGame:CanTakeBack).
        Assert:IsTrue(mGame:TakeBack()).
        Assert:Equals(DraughtsRules:StartPosition(), mGame:Position).
        Assert:Equals(0, mGame:Turn).
        Assert:Equals(1, mGame:SideToMove).
        Assert:IsFalse(mGame:CanTakeBack).
        Assert:IsFalse(mGame:TakeBack()).
        Assert:Equals("Move taken back", mGame:LastEvent).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TakeBackGoesBackOneMoveAtATime():
        Build("21-17,22-18").
        mGame:PlayMove("11-15").
        mGame:PlayMove("9-13").
        Assert:Equals(4, mGame:Turn).
        mGame:TakeBack().
        Assert:Equals(2, mGame:Turn).
        Assert:Equals(1, DraughtsRules:PieceAt(mGame:Position, 15)).
        Assert:Equals(1, DraughtsRules:PieceAt(mGame:Position, 9)).
        Assert:Equals(0, DraughtsRules:PieceAt(mGame:Position, 13)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThereIsNothingToTakeBackOnceTheGameIsOver():
        mGame:LoadPosition(DraughtsBoards:Build("14:1,18:3"), 1).
        mGame:PlayMove("14x23").
        Assert:IsFalse(mGame:CanTakeBack).
        Assert:IsFalse(mGame:TakeBack()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayMoveRefusesAnIllegalMoveAndAMoveOutOfTurnAndAMoveAfterTheEnd():
        VAR INTEGER caught.
        DO ON ERROR UNDO, THROW:
            mGame:PlayMove("14-18").
            CATCH e1 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        mGame:LoadPosition(DraughtsRules:StartPosition(), 2).
        DO ON ERROR UNDO, THROW:
            mGame:PlayMove("22-18").
            CATCH e2 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        mGame:LoadPosition(DraughtsBoards:Build("30:3"), 1).
        DO ON ERROR UNDO, THROW:
            mGame:PlayMove("1-5").
            CATCH e3 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        Assert:Equals(3, caught).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID LetComputerPlayMovesOnlyOnTheComputersTurn():
        Assert:IsFalse(mGame:LetComputerPlay()).
        mGame:LoadPosition(DraughtsRules:StartPosition(), 2).
        Assert:IsTrue(mGame:LetComputerPlay()).
        Assert:Equals("22-18", mGame:LastMove).
        Assert:Equals(1, mGame:SideToMove).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnIllegalMoveFromTheOpponentIsCaught():
        VAR LOGICAL thrown.
        Build("14-18").
        mGame:LoadPosition(DraughtsRules:StartPosition(), 2).
        DO ON ERROR UNDO, THROW:
            mGame:LetComputerPlay().
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID LoadPositionChecksItsArguments():
        VAR INTEGER caught.
        DO ON ERROR UNDO, THROW:
            mGame:LoadPosition("111", 1).
            CATCH e1 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mGame:LoadPosition(DraughtsRules:StartPosition(), 3).
            CATCH e2 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        Assert:Equals(2, caught).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PiecesOfCountsMenAndKings():
        Assert:Equals(12, mGame:PiecesOf(1)).
        Assert:Equals(12, mGame:PiecesOf(2)).
        mGame:LoadPosition(DraughtsBoards:Build("1:2,2:1,30:4"), 1).
        Assert:Equals(2, mGame:PiecesOf(1)).
        Assert:Equals(1, mGame:PiecesOf(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SquaresAndCellsMapBothWaysInBothOrientations():
        VAR INTEGER sq.
        VAR INTEGER side.
        DO side = 1 TO 2:
            Build("11-15").
            mGame:NewGame(side).
            DO sq = 1 TO 32:
                Assert:Equals(sq, mGame:SquareOfCell(mGame:Grid:XOf(mGame:CellOfSquare(sq)), mGame:Grid:YOf(mGame:CellOfSquare(sq)))).
            END.
        END.
        Assert:Equals(0, mGame:SquareOfCell(-1, 0)).
        Assert:Equals(0, mGame:SquareOfCell(0, 8)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TakeNoticeGivesTheNoticeOnceOnly():
        ClickSquare(11).
        ClickSquare(14).
        Assert:Equals("That is not a legal move", mGame:TakeNotice()).
        Assert:Equals("", mGame:TakeNotice()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGridMustBeEightByEightWithTheRightLayers():
        VAR INTEGER caught.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsGame(NEW Grid(NEW ArrayStore(8, 8, "piece,other"), NEW BoundedTopology(), NEW MooreNeighbourhood()), mOpponent, mModel).
            CATCH e1 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsGame(NEW Grid(NEW ArrayStore(10, 10, "piece,view"), NEW BoundedTopology(), NEW MooreNeighbourhood()), mOpponent, mModel).
            CATCH e2 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsGame(DraughtsFactory:CreateGrid(), ?, mModel).
            CATCH e3 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsGame(DraughtsFactory:CreateGrid(), mOpponent, ?).
            CATCH e4 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        Assert:Equals(4, caught).
    END METHOD.

END CLASS.
