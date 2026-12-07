/* What the setup screen has chosen for the next game: how many computer opponents (1 to 3), the level of each, how fast they move,
   how much the screen animates and which ten kingdom cards are dealt.
   Apply seats the players and deals. The opponents' names and faces follow from their level, and they are named here only. Each plays as a
   SkilledBrain: at 25, 55 or 90, or when Adaptive at the human's rating less 12, the rating, or the rating and 12.
   Version goes up with every change that is made. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionChoices FINAL:

    VAR PRIVATE DominionLevel[4] mLevel.
    /* the strength each seat of the game dealt last plays at, and the game once it has been rated */
    VAR PRIVATE CHARACTER mSkills.
    VAR PRIVATE DominionWorld mRated.
    /* the ten drawn for a random kingdom, as card names */
    VAR PRIVATE CHARACTER mDrawn.

    DEFINE PUBLIC PROPERTY Version AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The human's rating. It is kept in memory only until UseRating gives one that lasts. */
    DEFINE PUBLIC PROPERTY Rating AS DominionRating NO-UNDO
        GET.
        PRIVATE SET.

    /* True when the opponents are to play at a strength set from the human's rating. */
    DEFINE PUBLIC PROPERTY Adaptive AS LOGICAL NO-UNDO
        GET():
            RETURN Rating:Adaptive.
        END GET.
        SET(INPUT plAdaptive AS LOGICAL):
            Rating:Adaptive = plAdaptive.
            Version = Version + 1.
        END SET.

    DEFINE PUBLIC PROPERTY Opponents AS INTEGER NO-UNDO INITIAL 1
        GET.
        SET(INPUT piOpponents AS INTEGER):
            IF piOpponents < 1 OR piOpponents > 3 THEN UNDO, THROW NEW GridException("A game has 1 to 3 opponents, not " + STRING(piOpponents)).
            Opponents = piOpponents.
            Version = Version + 1.
        END SET.

    DEFINE PUBLIC PROPERTY Pace AS DominionPace NO-UNDO
        GET.
        SET(INPUT poPace AS DominionPace):
            Pace = poPace.
            Version = Version + 1.
        END SET.

    DEFINE PUBLIC PROPERTY Animation AS DominionAnimation NO-UNDO
        GET.
        SET(INPUT poAnimation AS DominionAnimation):
            Animation = poAnimation.
            Version = Version + 1.
        END SET.

    /* The set of kingdom cards chosen. A random one is drawn by ChooseKingdom. */
    DEFINE PUBLIC PROPERTY Kingdom AS DominionKingdom NO-UNDO
        GET.
        PRIVATE SET.

    CONSTRUCTOR PUBLIC DominionChoices():
        Rating = NEW DominionRating(NEW MemorySettings()).
        Pace = DominionPace:Normal.
        Animation = DominionAnimation:Full.
        Kingdom = DominionKingdom:FirstGame.
        mLevel[2] = DominionLevel:Easy.
        mLevel[3] = DominionLevel:Medium.
        mLevel[4] = DominionLevel:Hard.
    END CONSTRUCTOR.

    /* The level of the opponent in a seat (2 to 4). */
    METHOD PUBLIC DominionLevel LevelOf(INPUT piSeat AS INTEGER):
        CheckSeat(piSeat).
        RETURN mLevel[piSeat].
    END METHOD.

    METHOD PUBLIC VOID SetLevel(INPUT piSeat AS INTEGER, INPUT poLevel AS DominionLevel):
        CheckSeat(piSeat).
        mLevel[piSeat] = poLevel.
        Version = Version + 1.
    END METHOD.

    /* The name of the opponent in a seat, with a number when an earlier seat has the same level. */
    METHOD PUBLIC CHARACTER NameOf(INPUT piSeat AS INTEGER):
        VAR INTEGER seat.
        VAR INTEGER same = 1.
        VAR CHARACTER who.
        CheckSeat(piSeat).
        CASE mLevel[piSeat]:
            WHEN DominionLevel:Easy THEN who = "Dominique".
            WHEN DominionLevel:Medium THEN who = "Valdomiro".
            OTHERWISE who = "Radomir".
        END CASE.
        DO seat = 2 TO piSeat - 1:
            IF mLevel[seat] = mLevel[piSeat] THEN same = same + 1.
        END.
        RETURN who + (IF same > 1 THEN " " + STRING(same) ELSE "").
    END METHOD.

    METHOD PUBLIC DominionFace FaceOf(INPUT piSeat AS INTEGER):
        CheckSeat(piSeat).
        CASE mLevel[piSeat]:
            WHEN DominionLevel:Easy THEN RETURN DominionFace:Cautious.
            WHEN DominionLevel:Medium THEN RETURN DominionFace:Greedy.
            OTHERWISE RETURN DominionFace:Scheming.
        END CASE.
    END METHOD.

    METHOD PUBLIC VOID UseRating(INPUT poRating AS DominionRating):
        IF NOT VALID-OBJECT(poRating) THEN UNDO, THROW NEW GridException("There is no rating to use").
        Rating = poRating.
        Version = Version + 1.
    END METHOD.

    /* The strength the opponent in a seat (2 to 4) will play at. */
    METHOD PUBLIC INTEGER SkillOf(INPUT piSeat AS INTEGER):
        VAR INTEGER above.
        CheckSeat(piSeat).
        IF NOT Adaptive THEN
            CASE mLevel[piSeat]:
                WHEN DominionLevel:Easy THEN RETURN 25.
                WHEN DominionLevel:Medium THEN RETURN 55.
                OTHERWISE RETURN 90.
            END CASE.
        CASE mLevel[piSeat]:
            WHEN DominionLevel:Easy THEN above = -12.
            WHEN DominionLevel:Medium THEN above = 0.
            OTHERWISE above = 12.
        END CASE.
        RETURN MAXIMUM(MINIMUM(Rating:Level + above, 100), 0).
    END METHOD.

    /* Rates the game, if it is one Apply dealt, with the human in seat 1, and is over. A game is rated once. */
    METHOD PUBLIC VOID Rate(INPUT poGame AS DominionGame):
        VAR DominionWorld world = poGame:World.
        IF world = mRated OR NOT world:GameOver OR world:PlayerCount < 2 THEN RETURN.
        IF NUM-ENTRIES(mSkills) <> world:PlayerCount OR NOT poGame:IsHuman(1) THEN RETURN.
        mRated = world.
        Rating:Record(world, 1, mSkills).
        Version = Version + 1.
    END METHOD.

    /* What a rated game did to the rating, in words, or empty for a game that has not been rated. */
    METHOD PUBLIC CHARACTER RatingLine(INPUT poWorld AS DominionWorld):
        IF poWorld <> mRated THEN RETURN "".
        IF Rating:LastChange = 0 THEN RETURN SUBSTITUTE("YOUR RATING STAYS AT &1", Rating:Level).
        RETURN SUBSTITUTE("YOUR RATING IS NOW &1, &2 &3", Rating:Level, (IF Rating:LastChange > 0 THEN "UP" ELSE "DOWN"), ABSOLUTE(Rating:LastChange)).
    END METHOD.

    /* The milliseconds between two moves of the computer players. */
    METHOD PUBLIC INTEGER PaceMs():
        CASE Pace:
            WHEN DominionPace:Slow THEN RETURN 900.
            WHEN DominionPace:Normal THEN RETURN 500.
            WHEN DominionPace:Fast THEN RETURN 250.
            OTHERWISE RETURN 0.
        END CASE.
    END METHOD.

    /* Chooses the set of kingdom cards. Choosing the random one draws ten afresh from the random source, so choosing it again shuffles. */
    METHOD PUBLIC VOID ChooseKingdom(INPUT poKingdom AS DominionKingdom, INPUT poDice AS IRandom):
        VAR INTEGER i.
        VAR INTEGER j.
        VAR INTEGER held.
        VAR INTEGER[40] pool.
        VAR INTEGER poolSize = CardInfo:LastKingdom() - CardInfo:FirstKingdom() + 1.
        VAR CHARACTER drawn = "".
        IF poKingdom = DominionKingdom:RandomTen THEN
        DO:
            IF NOT VALID-OBJECT(poDice) THEN UNDO, THROW NEW GridException("A random kingdom needs a random source").
            DO i = 1 TO poolSize:
                pool[i] = CardInfo:FirstKingdom() + i - 1.
            END.
            DO i = 1 TO DominionRules:KingdomSize():
                j = i + poDice:NextInt(poolSize - i + 1).
                held = pool[i].
                pool[i] = pool[j].
                pool[j] = held.
                drawn = drawn + (IF i = 1 THEN "" ELSE ",") + STRING(CardKind:GetEnum(pool[i])).
            END.
            mDrawn = drawn.
        END.
        Kingdom = poKingdom.
        Version = Version + 1.
    END METHOD.

    /* The ten cards of the chosen kingdom as a comma list of names. */
    METHOD PUBLIC CHARACTER KingdomList():
        CASE Kingdom:
            WHEN DominionKingdom:FirstGame THEN RETURN "Cellar,Moat,Village,Woodcutter,Workshop,Militia,Remodel,Smithy,Market,Mine".
            WHEN DominionKingdom:MarketDay THEN RETURN "Chapel,Village,Feast,Moneylender,ThroneRoom,CouncilRoom,Laboratory,Market,Mine,Adventurer".
            WHEN DominionKingdom:HardTimes THEN RETURN "Chapel,Moat,Village,Bureaucrat,Militia,Spy,Thief,Gardens,Library,Witch".
            OTHERWISE RETURN mDrawn.
        END CASE.
    END METHOD.

    /* The card at a place (1 to 10) of the chosen kingdom, cheapest first, as it is laid out on the table. */
    METHOD PUBLIC INTEGER KingdomCard(INPUT piPlace AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER card.
        VAR INTEGER cost.
        VAR INTEGER seen.
        VAR CHARACTER chosen = KingdomList().
        IF piPlace < 1 OR piPlace > DominionRules:KingdomSize() THEN UNDO, THROW NEW GridException("A kingdom has places 1 to 10, not " + STRING(piPlace)).
        DO cost = 0 TO 8:
            DO card = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
                IF CardInfo:Cost(card) <> cost THEN NEXT.
                DO i = 1 TO NUM-ENTRIES(chosen):
                    IF ENTRY(i, chosen) = STRING(CardKind:GetEnum(card)) THEN
                    DO:
                        seen = seen + 1.
                        IF seen = piPlace THEN RETURN card.
                    END.
                END.
            END.
        END.
        RETURN ?.
    END METHOD.

    /* Seats the human and the chosen opponents, deals a new game and sets the screen to the table. pcKingdom is ten card names, or empty for the chosen kingdom. */
    METHOD PUBLIC VOID Apply(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi, INPUT pcKingdom AS CHARACTER):
        VAR INTEGER seat.
        poGame:ClearSeats().
        poGame:AddPlayer("You", ?).
        mSkills = "0".
        poUi:SetFace(1, DominionFace:You).
        DO seat = 2 TO Opponents + 1:
            poGame:AddPlayer(NameOf(seat), NEW SkilledBrain(SkillOf(seat), poGame:World:Dice)).
            mSkills = mSkills + "," + STRING(SkillOf(seat)).
            poUi:SetFace(seat, FaceOf(seat)).
        END.
        poGame:PaceMs = PaceMs().
        poGame:Begin((IF LENGTH(pcKingdom) > 0 THEN pcKingdom ELSE KingdomList())).
        poUi:ForgetGame().
        poUi:Mode = DominionMode:Table.
    END METHOD.

    METHOD PRIVATE VOID CheckSeat(INPUT piSeat AS INTEGER):
        IF piSeat < 2 OR piSeat > 4 THEN UNDO, THROW NEW GridException("An opponent sits in seat 2 to 4, not " + STRING(piSeat)).
    END METHOD.

END CLASS.
