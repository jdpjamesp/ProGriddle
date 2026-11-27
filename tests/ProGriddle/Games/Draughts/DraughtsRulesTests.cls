USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsRulesTests:

    @Test.
    METHOD PUBLIC VOID SquaresSitOnTheDarkDiagonals():
        Assert:Equals(0, DraughtsRules:RowOf(1)).
        Assert:Equals(1, DraughtsRules:ColOf(1)).
        Assert:Equals(0, DraughtsRules:ColOf(5)).
        Assert:Equals(1, DraughtsRules:RowOf(5)).
        Assert:Equals(7, DraughtsRules:RowOf(32)).
        Assert:Equals(6, DraughtsRules:ColOf(32)).
        Assert:Equals(0, DraughtsRules:ColOf(29)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SquareAtFindsTheSquareOrZeroForALightOne():
        Assert:Equals(1, DraughtsRules:SquareAt(0, 1)).
        Assert:Equals(0, DraughtsRules:SquareAt(0, 0)).
        Assert:Equals(32, DraughtsRules:SquareAt(7, 6)).
        Assert:Equals(0, DraughtsRules:SquareAt(8, 1)).
        Assert:Equals(0, DraughtsRules:SquareAt(3, -1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheStartPositionHasTwelveMenEach():
        VAR CHARACTER start = DraughtsRules:StartPosition().
        Assert:Equals(32, LENGTH(start)).
        Assert:Equals(12, DraughtsRules:CountPieces(start, 1)).
        Assert:Equals(12, DraughtsRules:CountPieces(start, 3)).
        Assert:Equals(0, DraughtsRules:CountPieces(start, 2)).
        Assert:Equals(1, DraughtsRules:PieceAt(start, 12)).
        Assert:Equals(0, DraughtsRules:PieceAt(start, 13)).
        Assert:Equals(3, DraughtsRules:PieceAt(start, 21)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PieceAtThrowsForAnUnknownSquare():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            DraughtsRules:PieceAt(DraughtsRules:StartPosition(), 33).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OwnerAndOpponentAreOneAndTwo():
        Assert:Equals(1, DraughtsRules:OwnerOf(1)).
        Assert:Equals(1, DraughtsRules:OwnerOf(2)).
        Assert:Equals(2, DraughtsRules:OwnerOf(3)).
        Assert:Equals(2, DraughtsRules:OwnerOf(4)).
        Assert:Equals(0, DraughtsRules:OwnerOf(0)).
        Assert:Equals(2, DraughtsRules:Opponent(1)).
        Assert:Equals(1, DraughtsRules:Opponent(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BlackHasSevenOpeningMoves():
        Assert:Equals("9-13,9-14,10-14,10-15,11-15,11-16,12-16", DraughtsRules:Moves(DraughtsRules:StartPosition(), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhiteHasSevenOpeningMoves():
        Assert:Equals("21-17,22-17,22-18,23-18,23-19,24-19,24-20", DraughtsRules:Moves(DraughtsRules:StartPosition(), 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANearEdgeManHasOnlyOneStep():
        Assert:Equals("12-16", DraughtsRules:Moves(DraughtsBoards:Build("12:1,30:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACaptureIsCompulsory():
        VAR CHARACTER pos = DraughtsBoards:Build("14:1,18:3,30:3").
        Assert:Equals("14x23", DraughtsRules:Moves(pos, 1)).
        Assert:IsTrue(DraughtsRules:MustJump(pos, 1)).
        Assert:IsFalse(DraughtsRules:MustJump(DraughtsRules:StartPosition(), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APieceWithNoEmptySquareBehindItCannotBeJumped():
        VAR CHARACTER pos = DraughtsBoards:Build("14:1,18:3,23:3").
        Assert:IsFalse(DraughtsRules:MustJump(pos, 1)).
        Assert:Equals("14-17", DraughtsRules:Moves(pos, 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AManCannotJumpBackwards():
        Assert:IsFalse(DraughtsRules:MustJump(DraughtsBoards:Build("18:1,14:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AKingJumpsBackwards():
        Assert:Equals("18x9", DraughtsRules:Moves(DraughtsBoards:Build("18:2,14:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AJumpMustBeContinuedAndTheWholeSequenceIsOneMove():
        Assert:Equals("5x14x23", DraughtsRules:Moves(DraughtsBoards:Build("5:1,9:3,18:3,30:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AKingChainsJumps():
        Assert:Equals("14x23x30", DraughtsRules:Moves(DraughtsBoards:Build("14:2,18:3,26:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenTwoJumpsAreOpenBothAreListed():
        VAR CHARACTER moves = DraughtsRules:Moves(DraughtsBoards:Build("14:1,17:3,18:3"), 1).
        Assert:Equals(2, NUM-ENTRIES(moves)).
        Assert:IsTrue(LOOKUP("14x21", moves) > 0).
        Assert:IsTrue(LOOKUP("14x23", moves) > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AManThatReachesTheFarRowByJumpingStopsThere():
        Assert:Equals("22x31", DraughtsRules:Moves(DraughtsBoards:Build("22:1,26:3,27:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayMovesAPiece():
        VAR CHARACTER after = DraughtsRules:Play(DraughtsRules:StartPosition(), "11-15").
        Assert:Equals(0, DraughtsRules:PieceAt(after, 11)).
        Assert:Equals(1, DraughtsRules:PieceAt(after, 15)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayRemovesCapturedPieces():
        VAR CHARACTER after = DraughtsRules:Play(DraughtsBoards:Build("5:1,9:3,18:3,30:3"), "5x14x23").
        Assert:Equals(0, DraughtsRules:PieceAt(after, 5)).
        Assert:Equals(0, DraughtsRules:PieceAt(after, 9)).
        Assert:Equals(0, DraughtsRules:PieceAt(after, 18)).
        Assert:Equals(1, DraughtsRules:PieceAt(after, 23)).
        Assert:Equals(1, DraughtsRules:CountPieces(after, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayCrownsAManOnTheFarRow():
        Assert:Equals(2, DraughtsRules:PieceAt(DraughtsRules:Play(DraughtsBoards:Build("28:1"), "28-32"), 32)).
        Assert:Equals(4, DraughtsRules:PieceAt(DraughtsRules:Play(DraughtsBoards:Build("5:3"), "5-1"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayDoesNotCrownAKingTwiceOrAManInTheMiddle():
        Assert:Equals(2, DraughtsRules:PieceAt(DraughtsRules:Play(DraughtsBoards:Build("28:2"), "28-32"), 32)).
        Assert:Equals(1, DraughtsRules:PieceAt(DraughtsRules:Play(DraughtsBoards:Build("1:1"), "1-5"), 5)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayThrowsForAMoveFromAnEmptySquare():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            DraughtsRules:Play(DraughtsRules:StartPosition(), "14-18").
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayThrowsForAMoveItCannotRead():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            DraughtsRules:Play(DraughtsRules:StartPosition(), "banana").
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CapturedListsTheSquaresJumped():
        VAR CHARACTER pos = DraughtsBoards:Build("5:1,9:3,18:3,30:3").
        Assert:Equals("9,18", DraughtsRules:Captured(pos, "5x14x23")).
        Assert:Equals("", DraughtsRules:Captured(pos, "30-26")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FromToAndIsJumpReadAMove():
        Assert:Equals(22, DraughtsRules:FromOf("22x15x8")).
        Assert:Equals(8, DraughtsRules:ToOf("22x15x8")).
        Assert:Equals(11, DraughtsRules:FromOf("11-15")).
        Assert:Equals(15, DraughtsRules:ToOf("11-15")).
        Assert:IsTrue(DraughtsRules:IsJump("22x15")).
        Assert:IsFalse(DraughtsRules:IsJump("11-15")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASideWithNoPiecesHasNoMoves():
        Assert:Equals("", DraughtsRules:Moves(DraughtsBoards:Build("30:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SlideMovesAndJumpMovesAreTheTwoHalves():
        VAR CHARACTER pos = DraughtsBoards:Build("14:1,18:3,30:3").
        Assert:Equals("14x23", DraughtsRules:JumpMoves(pos, 1)).
        Assert:Equals("14-17", DraughtsRules:SlideMoves(pos, 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NeighbourGivesTheDiagonalSquare():
        Assert:Equals(5, DraughtsRules:Neighbour(1, 1)).
        Assert:Equals(6, DraughtsRules:Neighbour(1, 2)).
        Assert:Equals(0, DraughtsRules:Neighbour(1, 3)).
        Assert:Equals(0, DraughtsRules:Neighbour(5, 1)).
        Assert:Equals(1, DraughtsRules:Neighbour(5, 4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID IsKingRowIsTheFarRowForEachSide():
        Assert:IsTrue(DraughtsRules:IsKingRow(1, 29)).
        Assert:IsFalse(DraughtsRules:IsKingRow(1, 4)).
        Assert:IsTrue(DraughtsRules:IsKingRow(3, 4)).
        Assert:IsFalse(DraughtsRules:IsKingRow(3, 29)).
    END METHOD.

END CLASS.
