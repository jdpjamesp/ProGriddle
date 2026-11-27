USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsReportTests:

    @Test.
    METHOD PUBLIC VOID ABarShowsWhichWayAndHowFarAValueLeans():
        Assert:Equals("[..........|..........]", DraughtsReport:Bar(0)).
        Assert:Equals("[..........|##########]", DraughtsReport:Bar(1)).
        Assert:Equals("[##########|..........]", DraughtsReport:Bar(-1)).
        Assert:Equals("[..........|#####.....]", DraughtsReport:Bar(0.5)).
        Assert:Equals("[.......###|..........]", DraughtsReport:Bar(-0.3)).
        Assert:Equals("[..........|##########]", DraughtsReport:Bar(5)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANewPlayersReportSaysNothingIsKnown():
        VAR CHARACTER report = DraughtsReport:Build(NEW DraughtsProfile(NEW MemorySettings())).
        Assert:IsTrue(INDEX(report, "Built from 0 of your moves. The computer is 0% confident") > 0).
        Assert:IsTrue(INDEX(report, "None seen yet.") > 0).
        Assert:IsTrue(INDEX(report, "No finished games yet. The computer starts at level 30%.") > 0).
        Assert:IsTrue(INDEX(report, "Runs advanced pieces forward") > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlayedProfileShowsTheRecordTheOpeningsAndTheLevels():
        VAR DraughtsProfile profile = NEW DraughtsProfile(NEW MemorySettings()).
        VAR CHARACTER report.
        profile:Observe(DraughtsRules:StartPosition(), 1, "11-15").
        profile:RecordGame(DraughtsResult:PlayerWon).
        profile:RecordGame(DraughtsResult:PlayerLost).
        report = DraughtsReport:Build(profile).
        Assert:IsTrue(INDEX(report, "Games 2   Win rate 50%   Won-lost-drawn 1-1-0") > 0).
        Assert:IsTrue(INDEX(report, "11-15 x1") > 0).
        Assert:IsTrue(INDEX(report, "54W 32L") > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheReportNeedsAProfile():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            DraughtsReport:Build(?).
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.


    @Test.
    METHOD PUBLIC VOID TheReportSaysHowMuchThePlayerGivesAwayOnceItHasEnoughMoves():
        VAR MemorySettings settings = NEW MemorySettings().
        VAR CHARACTER report.
        settings:SetInteger("draughts.profile.lossmoves", 20).
        settings:SetDecimal("draughts.profile.loss", 12).
        report = DraughtsReport:Build(NEW DraughtsProfile(settings)).
        Assert:IsTrue(INDEX(report, "You give away about 0.12 of a man a move, like a level") > 0).
        settings:SetDecimal("draughts.profile.loss", 3).
        Assert:IsTrue(INDEX(DraughtsReport:Build(NEW DraughtsProfile(settings)), "like a level 65 or better player.") > 0).
        settings:SetDecimal("draughts.profile.loss", 12).
        settings:SetInteger("draughts.profile.lossmoves", 5).
        Assert:IsTrue(INDEX(DraughtsReport:Build(NEW DraughtsProfile(settings)), "give away") = 0).
    END METHOD.

END CLASS.
