USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsProfileTests:

    VAR PRIVATE MemorySettings mSettings.
    VAR PRIVATE DraughtsProfile mProfile.

    @Setup.
    METHOD PUBLIC VOID BuildProfile():
        mSettings = NEW MemorySettings().
        mProfile = NEW DraughtsProfile(mSettings).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANewPlayerStartsAtTheStartLevelWithNothingKnown():
        Assert:Equals(30, DraughtsProfile:StartLevel()).
        Assert:Equals(30, mProfile:Level).
        Assert:Equals(0, mProfile:Games).
        Assert:Equals(0, mProfile:Wins).
        Assert:Equals(0, mProfile:Losses).
        Assert:Equals(0, mProfile:Draws).
        Assert:Equals(0, mProfile:MovesSeen).
        Assert:Equals(0, mProfile:Confidence).
        Assert:Equals(0, mProfile:WinRate).
        Assert:Equals("", mProfile:LevelHistory()).
        Assert:Equals("", mProfile:Outcomes()).
        Assert:Equals("", mProfile:TopOpenings(3)).
        Assert:Equals("Not enough moves seen yet to say.", mProfile:StyleLines()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AWinRaisesTheLevelAndIsRecorded():
        mProfile:RecordGame(DraughtsResult:PlayerWon).
        Assert:Equals(54, mProfile:Level).
        Assert:Equals(1, mProfile:Games).
        Assert:Equals(1, mProfile:Wins).
        Assert:Equals(100, mProfile:WinRate).
        Assert:Equals("54", mProfile:LevelHistory()).
        Assert:Equals("W", mProfile:Outcomes()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ALossLowersTheLevelAndADrawLeavesIt():
        mProfile:RecordGame(DraughtsResult:PlayerLost).
        Assert:Equals(6, mProfile:Level).
        Assert:Equals(1, mProfile:Losses).
        mProfile:Reset().
        mProfile:RecordGame(DraughtsResult:Drawn).
        Assert:Equals(30, mProfile:Level).
        Assert:Equals(1, mProfile:Draws).
        Assert:Equals(50, mProfile:WinRate).
        Assert:Equals("D", mProfile:Outcomes()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheLevelNeverLeavesZeroToOneHundred():
        VAR INTEGER i.
        DO i = 1 TO 12:
            mProfile:RecordGame(DraughtsResult:PlayerWon).
        END.
        Assert:Equals(100, mProfile:Level).
        DO i = 1 TO 30:
            mProfile:RecordGame(DraughtsResult:PlayerLost).
        END.
        Assert:Equals(0, mProfile:Level).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSwingSettlesAsGamesAreSeen():
        VAR INTEGER i.
        DO i = 1 TO 12:
            mProfile:RecordGame(DraughtsResult:Drawn).
        END.
        Assert:Equals(30, mProfile:Level).
        mProfile:RecordGame(DraughtsResult:PlayerWon).
        Assert:Equals(36, mProfile:Level).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AlternatingWinsAndLossesSettleNearTheMiddle():
        VAR INTEGER i.
        DO i = 1 TO 40:
            mProfile:RecordGame(IF i MODULO 2 = 0 THEN DraughtsResult:PlayerWon ELSE DraughtsResult:PlayerLost).
        END.
        Assert:IsTrue(mProfile:Level >= 20 AND mProfile:Level <= 40).
        Assert:Equals(50, mProfile:WinRate).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHistoryKeepsTheLastFortyGames():
        VAR INTEGER i.
        DO i = 1 TO 45:
            mProfile:RecordGame(DraughtsResult:Drawn).
        END.
        Assert:Equals(40, NUM-ENTRIES(mProfile:LevelHistory())).
        Assert:Equals(40, LENGTH(mProfile:Outcomes())).
        Assert:Equals(45, mProfile:Games).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheRecordIsKeptInTheSettingsSoANewProfileSeesIt():
        VAR DraughtsProfile again.
        mProfile:RecordGame(DraughtsResult:PlayerWon).
        again = NEW DraughtsProfile(mSettings).
        Assert:Equals(54, again:Level).
        Assert:Equals(1, again:Wins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AForcedMoveTeachesNothing():
        mProfile:Observe(DraughtsBoards:Build("14:1,18:3,30:3"), 1, "14x23").
        Assert:Equals(0, mProfile:MovesSeen).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AChosenMoveIsCountedAndItsFirstMovesBecomeOpenings():
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "11-15").
        Assert:Equals(1, mProfile:MovesSeen).
        Assert:Equals("11-15:1", mProfile:TopOpenings(3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OnlyTheFirstThreeMovesOfAGameCountAsOpenings():
        VAR INTEGER i.
        DO i = 1 TO 5:
            mProfile:Observe(DraughtsRules:StartPosition(), 1, "11-15").
        END.
        Assert:Equals("11-15:3", mProfile:TopOpenings(3)).
        mProfile:BeginGame().
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "11-15").
        Assert:Equals("11-15:4", mProfile:TopOpenings(3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TopOpeningsAreMostPlayedFirst():
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "9-13").
        mProfile:BeginGame().
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "11-15").
        mProfile:BeginGame().
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "11-15").
        Assert:Equals("11-15:2,9-13:1", mProfile:TopOpenings(5)).
        Assert:Equals("11-15:2", mProfile:TopOpenings(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMoveThatIsNotLegalIsRefused():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            mProfile:Observe(DraughtsRules:StartPosition(), 1, "9-14-18").
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMoveToTheEdgeShowsTheEdgeTrait():
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "9-13").
        Assert:Equals(1, mProfile:TraitValue(4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID LeavingAPieceToBeCapturedShowsAsUnsafe():
        mProfile:Observe(DraughtsBoards:Build("5:1,6:1,14:1,22:3"), 1, "14-17").
        Assert:Equals(-1, mProfile:TraitValue(5)).
        mProfile:Reset().
        mProfile:Observe(DraughtsBoards:Build("5:1,6:1,14:1,22:3"), 1, "5-9").
        Assert:Equals(1, mProfile:TraitValue(5)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MakingAKingShowsTheKingTrait():
        mProfile:Observe(DraughtsBoards:Build("28:1,5:1"), 1, "28-32").
        Assert:Equals(1, mProfile:TraitValue(6)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MovingTowardsTheMiddleShowsTheCentreTrait():
        VAR DECIMAL middle.
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "11-15").
        middle = mProfile:TraitValue(2).
        Assert:IsTrue(middle > 0.4).
        mProfile:Reset().
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "12-16").
        Assert:IsTrue(mProfile:TraitValue(2) < middle).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID KeepingTheBackRowShowsTheBackRowTrait():
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "11-15").
        Assert:Equals(1, mProfile:TraitValue(3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MarchingForwardShowsTheAdvanceTrait():
        mProfile:Observe(DraughtsBoards:Build("22:1,5:1"), 1, "22-26").
        Assert:IsTrue(mProfile:TraitValue(1) > 0.4).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TraitNamesAndCodesExistForSixTraits():
        VAR INTEGER i.
        Assert:Equals(6, DraughtsProfile:TraitCount()).
        DO i = 1 TO 6:
            Assert:IsTrue(DraughtsProfile:TraitName(i) <> "").
            Assert:IsTrue(DraughtsProfile:TraitCode(i) <> "").
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ATraitThatDoesNotExistThrows():
        VAR INTEGER caught.
        DO ON ERROR UNDO, THROW:
            DraughtsProfile:TraitName(7).
            CATCH e1 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            DraughtsProfile:TraitCode(0).
            CATCH e2 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        Assert:Equals(2, caught).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ConfidenceGrowsWithTheMovesSeen():
        mSettings:SetInteger("draughts.profile.moves", 144).
        Assert:Equals(96, mProfile:Confidence).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID StyleLinesNameTheClearHabits():
        mSettings:SetInteger("draughts.profile.moves", 40).
        mSettings:SetDecimal("draughts.profile.trait.edges", 0.8).
        mSettings:SetDecimal("draughts.profile.trait.safe", -0.6).
        Assert:Equals("You like the edges of the board." + CHR(10) + "You often leave pieces to be captured.", mProfile:StyleLines()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithNoClearHabitsTheStyleSaysSo():
        mSettings:SetInteger("draughts.profile.moves", 40).
        Assert:Equals("No strong habits yet: a balanced player.", mProfile:StyleLines()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ResetForgetsEverything():
        mProfile:Observe(DraughtsRules:StartPosition(), 1, "9-13").
        mProfile:RecordGame(DraughtsResult:PlayerWon).
        mProfile:Reset().
        Assert:Equals(30, mProfile:Level).
        Assert:Equals(0, mProfile:Games).
        Assert:Equals(0, mProfile:MovesSeen).
        Assert:Equals(0, mProfile:TraitValue(4)).
        Assert:Equals("", mProfile:TopOpenings(3)).
        Assert:Equals("", mProfile:LevelHistory()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID LevelExactKeepsTheFraction():
        mSettings:SetDecimal("draughts.profile.level", 42.5).
        Assert:Equals(42.5, mProfile:LevelExact()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AProfileNeedsSettings():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsProfile(?).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.


    @Test.
    METHOD PUBLIC VOID LevelForLossFallsAsTheMistakesGrow():
        VAR INTEGER loss.
        VAR INTEGER previous = 101.
        VAR INTEGER level.
        DO loss = 0 TO 80 BY 2:
            level = DraughtsProfile:LevelForLoss(loss).
            Assert:IsTrue(level <= previous).
            Assert:IsTrue(level >= 0 AND level <= 100).
            previous = level.
        END.
        Assert:Equals(100, DraughtsProfile:LevelForLoss(0)).
        Assert:Equals(0, DraughtsProfile:LevelForLoss(500)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithoutASearchNoMistakesAreMeasured():
        mProfile:Observe(DraughtsBoards:Build("5:1,6:1,14:1,22:3"), 1, "14-17").
        Assert:Equals(0, mProfile:LossMoves).
        Assert:Equals(0, mProfile:AverageLoss).
        Assert:IsTrue(mProfile:MeasuredLevel() = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABlunderIsMeasuredWhenAProfileHasASearch():
        VAR DraughtsProfile measuring = NEW DraughtsProfile(mSettings, NEW DraughtsSearch()).
        measuring:Observe(DraughtsBoards:Build("5:1,6:1,14:1,22:3"), 1, "14-18").
        Assert:Equals(1, measuring:LossMoves).
        Assert:IsTrue(measuring:AverageLoss > 50).
        Assert:IsTrue(measuring:MeasuredLevel() < 50).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AGoodMoveKeepsTheAverageMistakeSmall():
        VAR DraughtsProfile measuring = NEW DraughtsProfile(mSettings, NEW DraughtsSearch()).
        measuring:Observe(DraughtsBoards:Build("5:1,6:1,14:1,22:3"), 1, "5-9").
        Assert:IsTrue(measuring:AverageLoss <= 20).
        Assert:Equals(1, measuring:LossMoves).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMistakePullsTheLevelTowardsWhatTheyPointTo():
        mSettings:SetDecimal("draughts.profile.level", 50).
        mSettings:SetInteger("draughts.profile.lossmoves", 60).
        mSettings:SetDecimal("draughts.profile.loss", 999).
        mProfile:RecordGame(DraughtsResult:Drawn).
        /* mistakes say 0, so a draw moves the level half way there */
        Assert:Equals(25, mProfile:Level).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AStrongMeasureOnlyPullsTheLevelUpToTheCapAndNeverDown():
        mSettings:SetDecimal("draughts.profile.level", 50).
        mSettings:SetInteger("draughts.profile.lossmoves", 60).
        mSettings:SetDecimal("draughts.profile.loss", 0).
        mProfile:RecordGame(DraughtsResult:Drawn).
        Assert:Equals(58, mProfile:Level).
        mSettings:SetDecimal("draughts.profile.level", 90).
        mProfile:RecordGame(DraughtsResult:Drawn).
        Assert:Equals(90, mProfile:Level).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMeasureCapIsBelowWhereTheCalibrationGoesFlat():
        Assert:Equals(65, DraughtsProfile:MeasureCap()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FewMeasuredMovesPullTheLevelLess():
        mSettings:SetDecimal("draughts.profile.level", 50).
        mSettings:SetInteger("draughts.profile.lossmoves", 30).
        mSettings:SetDecimal("draughts.profile.loss", 0).
        mProfile:RecordGame(DraughtsResult:Drawn).
        Assert:Equals(54, mProfile:Level).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMistakesAreForgottenToo():
        VAR DraughtsProfile measuring = NEW DraughtsProfile(mSettings, NEW DraughtsSearch()).
        measuring:Observe(DraughtsBoards:Build("5:1,6:1,14:1,22:3"), 1, "14-18").
        measuring:Reset().
        Assert:Equals(0, measuring:LossMoves).
        Assert:Equals(0, measuring:AverageLoss).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AProfileThatMeasuresNeedsASearch():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsProfile(mSettings, ?).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheProfileSharesWhatItKnowsWithTheOpponentThroughTheModelInterface():
        mSettings:SetInteger("draughts.profile.moves", 144).
        mSettings:SetDecimal("draughts.profile.trait.centre", -0.5).
        Assert:Equals(96, CAST(mProfile, IPlayerModel):Confidence).
        Assert:Equals(-0.5, CAST(mProfile, IPlayerModel):TraitValue(2)).
    END METHOD.

END CLASS.
