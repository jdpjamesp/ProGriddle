/* The opponents' strength: a skilled player slips less the stronger it is, plays soundly at 100, and the human's rating goes up and down with
   the games and sets how strong the opponents are when they adapt. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionAdaptiveTests:

    /* A world in the buy phase with some coins, and what a player of a skill buys there. The dice always say 0, so any slip that can happen does. */
    METHOD PRIVATE DominionWorld Buying(INPUT piCoins AS INTEGER):
        VAR DominionWorld world = DominionScene:Table(2).
        world:Phase = TurnPhase:Buying.
        world:Coins = piCoins.
        RETURN world.
    END METHOD.

    METHOD PRIVATE INTEGER Bought(INPUT piSkill AS INTEGER, INPUT poWorld AS DominionWorld):
        VAR SkilledBrain brain = NEW SkilledBrain(piSkill, NEW ScriptedRandom("0")).
        RETURN brain:ChooseBuy(poWorld).
    END METHOD.

    /* A finished two player game that seat 1 wins or loses. */
    METHOD PRIVATE DominionWorld Finished(INPUT plWon AS LOGICAL):
        VAR DominionWorld world = DominionScene:Table(2).
        DominionScene:Fill(world:PlayerAt((IF plWon THEN 1 ELSE 2)):Deck, "Province").
        world:GameOver = TRUE.
        RETURN world.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheStrongerAPlayerTheLessItSlips():
        VAR SkilledBrain best = NEW SkilledBrain(100, NEW ScriptedRandom("0")).
        VAR SkilledBrain worst = NEW SkilledBrain(0, NEW ScriptedRandom("0")).
        VAR SkilledBrain middle = NEW SkilledBrain(50, NEW ScriptedRandom("0")).
        Assert:Equals(100, best:Skill).
        Assert:Equals(0, best:SlipChance()).
        Assert:Equals(32, middle:SlipChance()).
        Assert:Equals(65, worst:SlipChance()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASoundPlayerBuysTheRightCardForItsCoins():
        Assert:Equals(DominionScene:Card("Gold"), Bought(100, Buying(8))).
        Assert:Equals(DominionScene:Card("Gold"), Bought(100, Buying(6))).
        Assert:Equals(DominionScene:Card("Market"), Bought(100, Buying(5))).
        Assert:Equals(DominionScene:Card("Militia"), Bought(100, Buying(4))).
        Assert:Equals(DominionScene:Card("Silver"), Bought(100, Buying(3))).
        Assert:IsTrue(Bought(100, Buying(1)) = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASoundPlayerDoesNotEndTheGameWhileBehind():
        VAR DominionWorld world = Buying(8).
        VAR INTEGER province = DominionScene:Card("Province").
        VAR INTEGER i.
        VAR INTEGER allButOne.
        allButOne = world:PileCount(province) - 1.
        DO i = 1 TO allButOne:
            world:GainCard(2, province).
        END.
        DominionScene:Fill(world:PlayerAt(1):Deck, "Gold").
        Assert:Equals(DominionScene:Card("Duchy"), Bought(100, world)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASlipTakesSomeOtherCard():
        /* the first card of the supply it can pay for */
        Assert:Equals(DominionScene:Card("Copper"), Bought(0, Buying(8))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ItPlaysTheCardsThatGiveActionsFirstAndAnswersSensibly():
        VAR DominionWorld world = DominionScene:Table(2).
        VAR SkilledBrain brain = NEW SkilledBrain(100, NEW ScriptedRandom("0")).
        DominionScene:Fill(world:PlayerAt(1):Hand, "Smithy,Village,Militia").
        Assert:Equals(2, brain:ChooseAction(world)).
        world:Ask(ChoiceKind:PickOption, 1, DominionScene:Card("Moat"), 1, 1, 1, 2, "REVEAL?").
        Assert:Equals("1", brain:Answer(world)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASkillOutsideTheDialIsRefused():
        VAR LOGICAL refused.
        VAR SkilledBrain made.
        DO ON ERROR UNDO, THROW:
            made = NEW SkilledBrain(101, NEW ScriptedRandom("0")).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheRatingStartsInTheMiddleAndMovesWithTheGames():
        VAR MemorySettings settings = NEW MemorySettings().
        VAR DominionRating rating = NEW DominionRating(settings).
        Assert:Equals(40, rating:Level).
        Assert:Equals(0, rating:Games).
        Assert:IsTrue(rating:Expected(40) = 0.5).
        rating:Record(Finished(TRUE), 1, "0,40").
        Assert:Equals(57, rating:Level).
        Assert:Equals(17, rating:LastChange).
        Assert:Equals(1, rating:Games).
        rating:Record(Finished(FALSE), 1, "0,57").
        Assert:Equals(42, rating:Level).
        /* it is kept in the settings */
        rating = NEW DominionRating(settings).
        Assert:Equals(42, rating:Level).
        Assert:Equals(2, rating:Games).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BeatingAStrongOpponentCountsForMore():
        VAR DominionRating weak = NEW DominionRating(NEW MemorySettings()).
        VAR DominionRating strong = NEW DominionRating(NEW MemorySettings()).
        weak:Record(Finished(TRUE), 1, "0,10").
        strong:Record(Finished(TRUE), 1, "0,90").
        Assert:IsTrue(strong:LastChange > weak:LastChange).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheOpponentsAreFixedUnlessAskedToAdapt():
        VAR DominionChoices choices = NEW DominionChoices().
        VAR MemorySettings settings = NEW MemorySettings().
        Assert:IsFalse(choices:Adaptive).
        Assert:Equals(25, choices:SkillOf(2)).
        Assert:Equals(55, choices:SkillOf(3)).
        Assert:Equals(90, choices:SkillOf(4)).
        settings:SetInteger("dominion.rating.level", 70).
        choices:UseRating(NEW DominionRating(settings)).
        choices:Adaptive = TRUE.
        Assert:IsTrue(choices:Rating:Adaptive).
        Assert:Equals(58, choices:SkillOf(2)).
        Assert:Equals(70, choices:SkillOf(3)).
        Assert:Equals(82, choices:SkillOf(4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AFinishedGameIsRatedOnce():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        VAR DominionUi ui = NEW DominionUi().
        ui:Choices:Apply(game, ui, "").
        Assert:Equals("", ui:Choices:RatingLine(game:World)).
        game:World:GameOver = TRUE.
        ui:Follow(game).
        ui:Follow(game).
        ui:Choices:Rate(game).
        Assert:Equals(1, ui:Choices:Rating:Games).
        Assert:IsTrue(ui:Choices:RatingLine(game:World) BEGINS "YOUR RATING ").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayingAgainSeatsAdaptingOpponentsAfresh():
        VAR DominionGame game = NEW DominionGame(NEW ScriptedRandom("0")).
        VAR DominionUi ui = NEW DominionUi().
        VAR DominionInput clicks = NEW DominionInput(game, ui).
        VAR DominionBox box = DominionPages:AdaptChip().
        VAR DominionWorld played.
        ui:Mode = DominionMode:Setup.
        clicks:PrimaryAction(box:X + 5, box:Y + 5).
        Assert:IsTrue(ui:Choices:Adaptive).
        ui:Choices:Apply(game, ui, "").
        played = game:World.
        played:GameOver = TRUE.
        ui:Follow(game).
        clicks:HandleKey("Space").
        Assert:IsTrue(game:World <> played).
        Assert:IsFalse(game:World:GameOver).
        Assert:IsTrue(ui:Mode = DominionMode:Table).
    END METHOD.

END CLASS.
