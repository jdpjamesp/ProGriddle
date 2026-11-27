USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.AdaptiveOpponentTests:

    /* black can play five moves here and 14-17 and 14-18 each lose a man to the white man on 22 */
    VAR PRIVATE CHARACTER mTrap = "5:1,6:1,14:1,22:3".

    METHOD PRIVATE AdaptiveOpponent Opponent(INPUT piLevel AS INTEGER, INPUT piSeed AS INTEGER):
        RETURN NEW AdaptiveOpponent(NEW FixedModel(piLevel), NEW SeededRandom(piSeed), NEW DraughtsSearch()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DepthGrowsWithTheLevel():
        Assert:Equals(1, AdaptiveOpponent:DepthFor(0)).
        Assert:Equals(3, AdaptiveOpponent:DepthFor(45)).
        Assert:Equals(6, AdaptiveOpponent:DepthFor(100)).
        Assert:Equals(6, AdaptiveOpponent:DepthFor(500)).
        Assert:Equals(1, AdaptiveOpponent:DepthFor(-5)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTemperatureFallsAsTheLevelRises():
        Assert:Equals(2, AdaptiveOpponent:TemperatureFor(100)).
        Assert:IsTrue(AdaptiveOpponent:TemperatureFor(50) < AdaptiveOpponent:TemperatureFor(20)).
        Assert:IsTrue(AdaptiveOpponent:TemperatureFor(0) > AdaptiveOpponent:TemperatureFor(50)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheWeightOfAMoveFallsTheFurtherItIsBehindTheBest():
        Assert:Equals(1, AdaptiveOpponent:WeightOf(0, 50)).
        Assert:Equals(1, AdaptiveOpponent:WeightOf(-5, 50)).
        Assert:IsTrue(AdaptiveOpponent:WeightOf(50, 50) < 0.4).
        Assert:IsTrue(AdaptiveOpponent:WeightOf(50, 50) > 0.3).
        Assert:IsTrue(AdaptiveOpponent:WeightOf(100, 50) < AdaptiveOpponent:WeightOf(50, 50)).
        Assert:Equals(0, AdaptiveOpponent:WeightOf(5000, 50)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AForcedMoveIsJustPlayed():
        Assert:Equals("14x23", Opponent(0, 1):ChooseMove(DraughtsBoards:Build("14:1,18:3,30:3"), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThereMustBeAMoveToChoose():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            Opponent(50, 1):ChooseMove(DraughtsBoards:Build("30:3"), 1).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AStrongComputerNeverWalksIntoTheTrap():
        VAR INTEGER seed.
        VAR CHARACTER chosen.
        DO seed = 1 TO 15:
            chosen = Opponent(100, seed):ChooseMove(DraughtsBoards:Build(mTrap), 1).
            Assert:IsTrue(chosen <> "14-17" AND chosen <> "14-18").
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AWeakComputerSometimesWalksIntoTheTrap():
        VAR INTEGER seed.
        VAR INTEGER blunders.
        VAR CHARACTER chosen.
        DO seed = 1 TO 40:
            chosen = Opponent(0, seed):ChooseMove(DraughtsBoards:Build(mTrap), 1).
            IF chosen = "14-17" OR chosen = "14-18" THEN blunders = blunders + 1.
        END.
        Assert:IsTrue(blunders > 0).
        Assert:IsTrue(blunders < 40).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSameSeedPlaysTheSameMove():
        Assert:Equals(Opponent(30, 7):ChooseMove(DraughtsRules:StartPosition(), 1), Opponent(30, 7):ChooseMove(DraughtsRules:StartPosition(), 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheComputerAlwaysPlaysALegalMove():
        VAR INTEGER seed.
        DO seed = 1 TO 10:
            Assert:IsTrue(LOOKUP(Opponent(seed * 10, seed):ChooseMove(DraughtsRules:StartPosition(), 2),
                                 DraughtsRules:Moves(DraughtsRules:StartPosition(), 2)) > 0).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ItNeedsAModelARandomSourceAndASearch():
        VAR INTEGER missing.
        DO ON ERROR UNDO, THROW:
            NEW AdaptiveOpponent(?, NEW SeededRandom(1), NEW DraughtsSearch()).
            CATCH e1 AS GridException:
                missing = missing + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW AdaptiveOpponent(NEW FixedModel(1), ?, NEW DraughtsSearch()).
            CATCH e2 AS GridException:
                missing = missing + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW AdaptiveOpponent(NEW FixedModel(1), NEW SeededRandom(1), ?).
            CATCH e3 AS GridException:
                missing = missing + 1.
            END CATCH.
        END.
        Assert:Equals(3, missing).
    END METHOD.


    @Test.
    METHOD PUBLIC VOID AStyleNudgeNeverMakesAStrongComputerBlunder():
        VAR INTEGER seed.
        VAR FixedModel model.
        VAR CHARACTER chosen.
        DO seed = 1 TO 8:
            model = NEW FixedModel(100).
            model:Confidence = 100.
            model:SetTrait(2, -1).
            model:SetTrait(3, -1).
            model:SetTrait(4, 1).
            chosen = NEW AdaptiveOpponent(model, NEW SeededRandom(seed), NEW DraughtsSearch()):ChooseMove(DraughtsBoards:Build(mTrap), 1).
            Assert:IsTrue(chosen <> "14-18").
        END.
    END METHOD.

END CLASS.
