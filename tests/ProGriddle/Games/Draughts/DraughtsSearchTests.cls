USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsSearchTests:

    VAR PRIVATE DraughtsSearch mSearch.

    @Setup.
    METHOD PUBLIC VOID BuildSearch():
        mSearch = NEW DraughtsSearch().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheStartPositionIsLevelForBothSides():
        Assert:Equals(0, mSearch:Evaluate(DraughtsRules:StartPosition(), 1)).
        Assert:Equals(0, mSearch:Evaluate(DraughtsRules:StartPosition(), 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ExtraMaterialIsGoodForItsOwner():
        VAR CHARACTER pos = DraughtsBoards:Build("14:1,15:1,30:3").
        Assert:IsTrue(mSearch:Evaluate(pos, 1) > 90).
        Assert:Equals(- mSearch:Evaluate(pos, 1), mSearch:Evaluate(pos, 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AKingIsWorthMoreThanAMan():
        Assert:IsTrue(mSearch:Evaluate(DraughtsBoards:Build("14:2,30:3"), 1) > mSearch:Evaluate(DraughtsBoards:Build("14:1,30:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThereAreNoScoresWhenThereAreNoMoves():
        Assert:Equals("", mSearch:ScoreMoves(DraughtsBoards:Build("30:3"), 1, 3)).
        Assert:Equals(0, mSearch:DepthReached).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThereIsOneScorePerLegalMove():
        VAR CHARACTER scores = mSearch:ScoreMoves(DraughtsRules:StartPosition(), 1, 3).
        Assert:Equals(7, NUM-ENTRIES(scores)).
        Assert:IsTrue(mSearch:NodesSearched > 0).
        Assert:IsTrue(mSearch:DepthReached >= 1).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMoveThatLosesAManScoresLowerWhenLookingTwoMovesAhead():
        /* black moves are 5-9, 6-9, 6-10, 14-17, 14-18, and the last two walk into a capture by 22 */
        VAR CHARACTER pos = DraughtsBoards:Build("5:1,6:1,14:1,22:3").
        VAR CHARACTER scores = mSearch:ScoreMoves(pos, 1, 2).
        Assert:Equals("5-9,6-9,6-10,14-17,14-18", DraughtsRules:Moves(pos, 1)).
        Assert:IsTrue(INTEGER(ENTRY(4, scores)) < INTEGER(ENTRY(1, scores)) - 50).
        Assert:IsTrue(INTEGER(ENTRY(5, scores)) < INTEGER(ENTRY(1, scores)) - 50).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASmallNodeLimitStopsTheSearchEarly():
        mSearch:NodeLimit = 60.
        mSearch:ScoreMoves(DraughtsRules:StartPosition(), 1, 6).
        Assert:IsTrue(mSearch:DepthReached >= 1).
        Assert:IsTrue(mSearch:DepthReached < 6).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheNodeLimitMustBeAtLeastOne():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            mSearch:NodeLimit = 0.
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
        Assert:Equals(4000, mSearch:NodeLimit).
    END METHOD.


    @Test.
    METHOD PUBLIC VOID TheBestMoveLosesNothingAndABlunderLosesAMan():
        VAR CHARACTER pos = DraughtsBoards:Build("5:1,6:1,14:1,22:3").
        Assert:IsTrue(mSearch:MoveLoss(pos, 1, "14-17", 2) > 50).
        Assert:IsTrue(mSearch:MoveLoss(pos, 1, "14-18", 2) > 50).
        Assert:Equals(0, MINIMUM(mSearch:MoveLoss(pos, 1, "5-9", 2), MINIMUM(mSearch:MoveLoss(pos, 1, "6-9", 2), mSearch:MoveLoss(pos, 1, "6-10", 2)))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AForcedMoveLosesNothing():
        Assert:Equals(0, mSearch:MoveLoss(DraughtsBoards:Build("14:1,18:3,30:3"), 1, "14x23", 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MoveLossRefusesAnIllegalMove():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            mSearch:MoveLoss(DraughtsRules:StartPosition(), 1, "14-18", 2).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheLossIsHeldToTenMen():
        /* walking into the capture of the last piece loses the game, which counts as ten men and no more */
        VAR CHARACTER pos = DraughtsBoards:Build("14:1,22:3,5:1").
        Assert:IsTrue(mSearch:MoveLoss(pos, 1, "14-17", 3) <= 2000).
    END METHOD.

END CLASS.
