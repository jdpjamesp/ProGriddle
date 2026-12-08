/* A whole game (DominionGame): adding players, dealing, one computer move at a time, the human's turn, and full seeded games between computer players (they must end, the same seed must give the same game, and no card may appear or vanish on the way). */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionGameTests:

    VAR PRIVATE CHARACTER mKingdom = "Smithy,Village,Market,Cellar,Moat,Woodcutter,Workshop,Militia,Remodel,CouncilRoom".

    METHOD PRIVATE DominionGame Computers(INPUT piSeed AS INTEGER, INPUT piPlayers AS INTEGER):
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(piSeed)).
        game:AddPlayer("Ann", NEW BigMoneyBrain("Smithy,Militia")).
        game:AddPlayer("Bob", NEW BigMoneyBrain("Market,Moat,Workshop")).
        IF piPlayers > 2 THEN game:AddPlayer("Cat", NEW BigMoneyBrain("Village,Remodel,Cellar")).
        IF piPlayers > 3 THEN game:AddPlayer("Dan", NEW BigMoneyBrain("CouncilRoom,Woodcutter")).
        game:Begin(mKingdom).
        RETURN game.
    END METHOD.

    /* The cards in the piles plus every player's cards plus the trash, which never changes in a game. */
    METHOD PRIVATE INTEGER CardsInPlay(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER total = poWorld:TrashPile:Total.
        DO i = 1 TO poWorld:SupplyTotal:
            total = total + poWorld:PileCount(poWorld:SupplyCardAt(i)).
        END.
        DO i = 1 TO poWorld:PlayerCount:
            total = total + poWorld:PlayerAt(i):OwnedTotal().
        END.
        RETURN total.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AddPlayerReturnsTheSeatAndBeginDealsTheGame():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        Assert:Equals(1, game:AddPlayer("You", ?)).
        Assert:Equals(2, game:AddPlayer("Bot", NEW BigMoneyBrain(""))).
        game:Begin(mKingdom).
        Assert:Equals(17, game:World:SupplyTotal).
        Assert:Equals(5, game:World:PlayerAt(1):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASeatWithNoBrainIsHuman():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        VAR LOGICAL refused.
        game:AddPlayer("You", ?).
        game:AddPlayer("Bot", NEW BigMoneyBrain("")).
        Assert:IsTrue(game:IsHuman(1)).
        Assert:IsFalse(game:IsHuman(2)).
        DO ON ERROR UNDO, THROW:
            game:IsHuman(3).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGameWaitsForTheHumanAndStepDoesNothingThen():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        game:AddPlayer("You", ?).
        game:AddPlayer("Bot", NEW BigMoneyBrain("")).
        game:Begin(mKingdom).
        Assert:IsTrue(game:AwaitingHuman()).
        Assert:IsFalse(game:Step()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhenTheHumanEndsTheTurnTheComputerPlaysUntilItIsTheHumansTurnAgain():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        game:AddPlayer("You", ?).
        game:AddPlayer("Bot", NEW BigMoneyBrain("")).
        game:Begin(mKingdom).
        Turn:EndTurn(game:World).
        Assert:IsFalse(game:AwaitingHuman()).
        Assert:IsTrue(game:Step()).
        Assert:IsTrue(game:StepUntilHuman(100) > 0).
        Assert:IsTrue(game:AwaitingHuman()).
        Assert:Equals(1, game:World:ActiveSeat).
        Assert:Equals(2, game:World:PlayerAt(1):Turns).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AComputerAnswersAQuestionPutToIt():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(1)).
        game:AddPlayer("You", ?).
        game:AddPlayer("Bot", NEW BigMoneyBrain("")).
        game:Begin(mKingdom).
        game:World:ActiveSeat = 1.
        game:World:Ask(ChoiceKind:PickFromSupply, 2, INTEGER(CardKind:Workshop), 1, 1, 1, 4, "x").
        Assert:IsFalse(game:AwaitingHuman()).
        Assert:IsTrue(game:Step()).
        Assert:IsFalse(VALID-OBJECT(game:World:Pending)).
        Assert:Equals(1, game:World:PlayerAt(2):Discard:CountOf(INTEGER(CardKind:Silver))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TwoComputersPlayAWholeGameThatEnds():
        VAR DominionGame game = Computers(1, 2).
        VAR DominionWorld world = game:World.
        game:StepUntilHuman(40000).
        Assert:IsTrue(world:GameOver).
        Assert:IsFalse(game:AwaitingHuman()).
        Assert:IsFalse(game:Step()).
        Assert:IsTrue(Turn:GameEnded(world)).
        Assert:Equals(1, MINIMUM(Scoring:RankOf(world, 1), Scoring:RankOf(world, 2))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NoCardAppearsOrVanishesDuringAGame():
        VAR DominionGame game = Computers(2, 3).
        VAR INTEGER before = CardsInPlay(game:World).
        game:StepUntilHuman(60000).
        Assert:IsTrue(game:World:GameOver).
        Assert:Equals(before, CardsInPlay(game:World)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FourComputersPlayAWholeGameThatEnds():
        VAR DominionGame game = Computers(3, 4).
        game:StepUntilHuman(80000).
        Assert:IsTrue(game:World:GameOver).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSameSeedPlaysTheSameGame():
        VAR DominionGame gameA = Computers(5, 2).
        VAR DominionGame gameB = Computers(5, 2).
        gameA:StepUntilHuman(40000).
        gameB:StepUntilHuman(40000).
        Assert:Equals(Scoring:ScoreOf(gameA:World, 1), Scoring:ScoreOf(gameB:World, 1)).
        Assert:Equals(Scoring:ScoreOf(gameA:World, 2), Scoring:ScoreOf(gameB:World, 2)).
        Assert:Equals(gameA:World:PlayerAt(1):Turns, gameB:World:PlayerAt(1):Turns).
        Assert:Equals(gameA:World:GameLog:Version, gameB:World:GameLog:Version).
    END METHOD.

    METHOD PRIVATE DominionGame HumanAndBot():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        game:AddPlayer("You", ?).
        game:AddPlayer("Bot", NEW BigMoneyBrain("")).
        game:Begin(mKingdom).
        RETURN game.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGameHasANameAGridAndStartsUnpausedAndAlwaysAnimating():
        VAR DominionGame game = HumanAndBot().
        Assert:Equals("Dominion", game:Name).
        Assert:IsTrue(VALID-OBJECT(game:Grid)).
        Assert:IsFalse(game:Paused).
        Assert:IsTrue(game:Animating).
        Assert:Equals(500, game:PaceMs).
        Assert:IsFalse(game:IsOver).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheClockRunsAskingForARedrawExceptWhilePaused():
        VAR DominionGame early = NEW DominionGame(NEW ScriptedRandom("0")).
        VAR DominionGame game = HumanAndBot().
        Assert:IsTrue(early:Tick(1000)).
        /* the clock runs before the game is dealt, so the title screen can blink */
        Assert:Equals(1000, early:ClockMs).
        Assert:IsTrue(game:Tick(1000)).
        Assert:Equals(1000, game:ClockMs).
        game:Paused = TRUE.
        Assert:IsFalse(game:Tick(1000)).
        Assert:Equals(1000, game:ClockMs).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AComputerPlayerMakesOneMoveEveryPaceMillisecondsOfTheClock():
        VAR DominionGame game = HumanAndBot().
        VAR INTEGER logBefore.
        Turn:EndTurn(game:World).
        logBefore = game:World:GameLog:Version.
        game:Tick(499).
        Assert:Equals(logBefore, game:World:GameLog:Version).
        game:Tick(1).
        Assert:IsTrue(game:World:GameLog:Version > logBefore).
        logBefore = game:World:GameLog:Version.
        game:Tick(100).
        Assert:Equals(logBefore, game:World:GameLog:Version).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePaceCanBeChangedAndTheComputerPlaysOnUntilItIsTheHumansTurnAgain():
        VAR DominionGame game = HumanAndBot().
        VAR INTEGER ticks.
        game:PaceMs = 100.
        Turn:EndTurn(game:World).
        DO WHILE NOT game:AwaitingHuman() AND ticks < 500:
            game:Tick(100).
            ticks = ticks + 1.
        END.
        Assert:IsTrue(game:AwaitingHuman()).
        Assert:IsTrue(ticks < 500).
        Assert:Equals(1, game:World:ActiveSeat).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID InitialiseDealsANewGameWithTheSamePlayersAndDoesNothingBeforeBegin():
        VAR DominionGame early = NEW DominionGame(NEW ScriptedRandom("0")).
        VAR DominionGame game = HumanAndBot().
        early:AddPlayer("A", ?).
        early:Initialise().
        Assert:Equals(0, early:World:SupplyTotal).
        Turn:EndTurn(game:World).
        game:Tick(1000).
        game:Initialise().
        Assert:Equals(2, game:World:PlayerCount).
        Assert:Equals("You", game:World:PlayerAt(1):PlayerName).
        Assert:Equals(17, game:World:SupplyTotal).
        Assert:Equals(5, game:World:PlayerAt(1):Hand:Total).
        Assert:Equals(0, game:ClockMs).
        Assert:IsTrue(game:IsHuman(1)).
        Assert:IsFalse(game:IsHuman(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DisposeReleasesTheGrid():
        VAR DominionGame game = HumanAndBot().
        game:Dispose().
        game:Dispose().
        Assert:IsTrue(TRUE).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABrainThatNeverEndsIsStoppedByTheMoveLimit():
        VAR DominionGame game = Computers(1, 2).
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            game:StepUntilHuman(5).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AComputerPaysItsDebtBeforeItBuys():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        VAR DominionWorld world.
        game:AddPlayer("P1", NEW BigMoneyBrain("")).
        game:AddPlayer("P2", NEW BigMoneyBrain("")).
        game:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Militia,Remodel,Smithy,Market,Mine").
        world = game:World.
        world:Phase = TurnPhase:Buying.
        DominionScene:Fill(world:PlayerAt(world:ActiveSeat):Hand, "").
        world:Coins = 8.
        world:PlayerAt(world:ActiveSeat):Debt = 2.
        game:Step().
        Assert:Equals(0, world:PlayerAt(world:ActiveSeat):Debt).
        Assert:Equals(6, world:Coins).
        game:Dispose().
    END METHOD.

END CLASS.
