/* What the setup screen has chosen for the next game: how many computer opponents (1 to 3), the level of each, how fast they move,
   how much the screen animates and which ten kingdom cards are dealt.
   Apply seats the players and deals. The opponents' names and faces follow from their level, and they are named here only. Each plays as a
   SkilledBrain: at 25, 55 or 90, or when Adaptive at the human's rating less 12, the rating, or the rating and 12.
   It also holds the human's name. Once UseSettings has given it somewhere to keep them, the choices are read from there and written there
   with every change: dominion.setup.opponents, .level2 to .level4, .pace, .animation, .kingdom and .drawn, and dominion.name. A saved value
   that makes no sense is ignored.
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
    /* the kingdom last chosen for each variant */
    VAR PRIVATE CHARACTER mDrawnEvents.
    VAR PRIVATE DominionKingdom mClassicKingdom.
    VAR PRIVATE DominionKingdom mRisingKingdom.
    /* the ten drawn for a random kingdom, as card names */
    VAR PRIVATE CHARACTER mDrawn.
    /* where the choices are kept, once there is somewhere */
    VAR PRIVATE ISettings mSettings.

    DEFINE PUBLIC PROPERTY Version AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The human's name, "You" until another is given. */
    DEFINE PUBLIC PROPERTY PlayerName AS CHARACTER NO-UNDO INITIAL "You"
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
            Changed().
        END SET.

    DEFINE PUBLIC PROPERTY Pace AS DominionPace NO-UNDO
        GET.
        SET(INPUT poPace AS DominionPace):
            Pace = poPace.
            Changed().
        END SET.

    DEFINE PUBLIC PROPERTY Animation AS DominionAnimation NO-UNDO
        GET.
        SET(INPUT poAnimation AS DominionAnimation):
            Animation = poAnimation.
            Changed().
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
        mClassicKingdom = DominionKingdom:FirstGame.
        mRisingKingdom = DominionKingdom:RisingRandom.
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
        Changed().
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

    METHOD PUBLIC DominionVariant Variant():
        RETURN Variant(Kingdom).
    END METHOD.

    /* The variant a set of kingdom cards belongs to. */
    METHOD PRIVATE DominionVariant Variant(INPUT poKingdom AS DominionKingdom):
        RETURN (IF INTEGER(poKingdom) >= INTEGER(DominionKingdom:RisingRandom) THEN DominionVariant:RisingSun ELSE DominionVariant:Classic).
    END METHOD.

    /* Two different Events drawn from the random source, as a comma list of names. */
    METHOD PRIVATE CHARACTER DrawEvents(INPUT poDice AS IRandom):
        VAR CHARACTER pool = EventInfo:Built().
        VAR INTEGER firstPick = poDice:NextInt(NUM-ENTRIES(pool)) + 1.
        VAR INTEGER secondPick = poDice:NextInt(NUM-ENTRIES(pool) - 1) + 1.
        IF secondPick >= firstPick THEN secondPick = secondPick + 1.
        RETURN ENTRY(firstPick, pool) + "," + ENTRY(secondPick, pool).
    END METHOD.

    /* Changes to the other game, with the kingdom last chosen for it. */
    METHOD PUBLIC VOID ChooseVariant(INPUT poVariant AS DominionVariant, INPUT poDice AS IRandom):
        IF poVariant = Variant() THEN RETURN.
        ChooseKingdom((IF poVariant = DominionVariant:RisingSun THEN mRisingKingdom ELSE mClassicKingdom), poDice).
    END METHOD.

    /* How many kingdoms the chosen variant offers. */
    METHOD PUBLIC INTEGER KingdomChips():
        RETURN (IF Variant() = DominionVariant:RisingSun THEN 6 ELSE 4).
    END METHOD.

    /* The kingdom of a chip (1 onwards) of the chosen variant. */
    METHOD PUBLIC DominionKingdom KingdomOfChip(INPUT piChip AS INTEGER):
        IF piChip < 1 OR piChip > KingdomChips() THEN UNDO, THROW NEW GridException("There is no kingdom chip " + STRING(piChip)).
        IF Variant() = DominionVariant:RisingSun THEN
            CASE piChip:
                WHEN 1 THEN RETURN DominionKingdom:HeadingEast.
                WHEN 2 THEN RETURN DominionKingdom:DawnOfAnEra.
                WHEN 3 THEN RETURN DominionKingdom:SpringForward.
                WHEN 4 THEN RETURN DominionKingdom:MoneyToBurn.
                WHEN 5 THEN RETURN DominionKingdom:RisingRandom.
                OTHERWISE RETURN DominionKingdom:RisingMixed.
            END CASE.
        RETURN DominionKingdom:GetEnum(piChip).
    END METHOD.

    /* True when the chosen kingdom is one drawn at random, so that it can be shuffled. */
    METHOD PUBLIC LOGICAL IsDrawn():
        RETURN DrawsAtRandom(Kingdom).
    END METHOD.

    METHOD PRIVATE LOGICAL DrawsAtRandom(INPUT poKingdom AS DominionKingdom):
        CASE poKingdom:
            WHEN DominionKingdom:RandomTen OR WHEN DominionKingdom:RisingRandom OR WHEN DominionKingdom:RisingMixed THEN RETURN TRUE.
            OTHERWISE RETURN FALSE.
        END CASE.
    END METHOD.

    /* True when a random kingdom may hold the card. */
    METHOD PRIVATE LOGICAL InPool(INPUT poKingdom AS DominionKingdom, INPUT piCard AS INTEGER):
        CASE poKingdom:
            WHEN DominionKingdom:RisingRandom THEN RETURN CardInfo:SetOf(piCard) = CardSet:RisingSunSet.
            WHEN DominionKingdom:RisingMixed THEN RETURN CardInfo:SetOf(piCard) <> CardSet:BasicSet.
            OTHERWISE RETURN CardInfo:SetOf(piCard) = CardSet:ClassicSet.
        END CASE.
    END METHOD.

    /* Chooses the set of kingdom cards. Choosing a random one draws ten afresh from the random source, so choosing it again shuffles. */
    METHOD PUBLIC VOID ChooseKingdom(INPUT poKingdom AS DominionKingdom, INPUT poDice AS IRandom):
        VAR INTEGER i.
        VAR INTEGER j.
        VAR INTEGER held.
        VAR INTEGER[100] pool.
        VAR INTEGER poolSize.
        VAR CHARACTER drawn = "".
        IF DrawsAtRandom(poKingdom) THEN
        DO:
            IF NOT VALID-OBJECT(poDice) THEN UNDO, THROW NEW GridException("A random kingdom needs a random source").
            DO i = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
                IF NOT InPool(poKingdom, i) THEN NEXT.
                poolSize = poolSize + 1.
                pool[poolSize] = i.
            END.
            DO i = 1 TO DominionRules:KingdomSize():
                j = i + poDice:NextInt(poolSize - i + 1).
                held = pool[i].
                pool[i] = pool[j].
                pool[j] = held.
                drawn = drawn + (IF i = 1 THEN "" ELSE ",") + STRING(CardKind:GetEnum(pool[i])).
            END.
            mDrawn = drawn.
            mDrawnEvents = (IF Variant(poKingdom) = DominionVariant:RisingSun THEN DrawEvents(poDice) ELSE "").
        END.
        Kingdom = poKingdom.
        Remember().
        Changed().
    END METHOD.

    METHOD PRIVATE VOID Remember():
        IF Variant() = DominionVariant:RisingSun THEN mRisingKingdom = Kingdom.
        ELSE mClassicKingdom = Kingdom.
    END METHOD.

    /* The Prophecy the chosen kingdom comes with, as INTEGER(ProphecyKind:Name), or unknown to draw one. */
    METHOD PUBLIC INTEGER FixedProphecy():
        CASE Kingdom:
            WHEN DominionKingdom:HeadingEast THEN RETURN INTEGER(ProphecyKind:Progress).
            WHEN DominionKingdom:SpringForward THEN RETURN INTEGER(ProphecyKind:RapidExpansion).
            WHEN DominionKingdom:DawnOfAnEra THEN RETURN INTEGER(ProphecyKind:KindEmperor).
            WHEN DominionKingdom:MoneyToBurn THEN RETURN INTEGER(ProphecyKind:Panic).
            OTHERWISE RETURN ?.
        END CASE.
    END METHOD.

    /* The Events the chosen kingdom comes with, as a comma list of names: its own, the two drawn for a random one, or none. */
    METHOD PUBLIC CHARACTER FixedEvents():
        CASE Kingdom:
            WHEN DominionKingdom:DawnOfAnEra THEN RETURN "Practice".
            WHEN DominionKingdom:MoneyToBurn THEN RETURN "Gather".
            WHEN DominionKingdom:RisingRandom OR WHEN DominionKingdom:RisingMixed THEN RETURN mDrawnEvents.
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

    /* The card the Riverboat plays that the chosen kingdom comes with, as a card number, or unknown to draw one. */
    METHOD PUBLIC INTEGER FixedBoat():
        RETURN (IF Kingdom = DominionKingdom:SpringForward THEN INTEGER(CardKind:Market) ELSE ?).
    END METHOD.

    /* The ten cards of the chosen kingdom as a comma list of names. */
    METHOD PUBLIC CHARACTER KingdomList():
        CASE Kingdom:
            WHEN DominionKingdom:FirstGame THEN RETURN "Cellar,Moat,Village,Woodcutter,Workshop,Militia,Remodel,Smithy,Market,Mine".
            WHEN DominionKingdom:MarketDay THEN RETURN "Chapel,Village,Feast,Moneylender,ThroneRoom,CouncilRoom,Laboratory,Market,Mine,Adventurer".
            WHEN DominionKingdom:HardTimes THEN RETURN "Chapel,Moat,Village,Bureaucrat,Militia,Spy,Thief,Gardens,Library,Witch".
            WHEN DominionKingdom:HeadingEast THEN RETURN "Alley,Artist,Craftsman,Fishmonger,Litter,Rice,RiverShrine,RusticVillage,Samurai,TeaHouse".
            WHEN DominionKingdom:DawnOfAnEra THEN RETURN "Aristocrat,Change,Daimyo,GoldMine,ImperialEnvoy,Kitsune,MountainShrine,Ninja,RiceBroker,Ronin".
            WHEN DominionKingdom:MoneyToBurn THEN RETURN "Change,Craftsman,Poet,Ronin,SnakeWitch,Bureaucrat,Cellar,Festival,Merchant,Poacher".
            WHEN DominionKingdom:SpringForward THEN RETURN "GoldMine,MountainShrine,Riverboat,RootCellar,Tanuki,Artisan,Harbinger,Smithy,ThroneRoom,Workshop".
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
                IF CardInfo:Cost(card) + CardInfo:Debt(card) <> cost THEN NEXT.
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
        poGame:AddPlayer(PlayerName, ?).
        mSkills = "0".
        poUi:SetFace(1, DominionFace:You).
        DO seat = 2 TO Opponents + 1:
            poGame:AddPlayer(NameOf(seat), NEW SkilledBrain(SkillOf(seat), poGame:World:Dice)).
            mSkills = mSkills + "," + STRING(SkillOf(seat)).
            poUi:SetFace(seat, FaceOf(seat)).
        END.
        poGame:PaceMs = PaceMs().
        poGame:WantedProphecy = (IF LENGTH(pcKingdom) > 0 THEN ? ELSE FixedProphecy()).
        poGame:WantedBoat = (IF LENGTH(pcKingdom) > 0 THEN ? ELSE FixedBoat()).
        poGame:WantedEvents = (IF LENGTH(pcKingdom) > 0 THEN "" ELSE FixedEvents()).
        poGame:Begin((IF LENGTH(pcKingdom) > 0 THEN pcKingdom ELSE KingdomList())).
        poUi:ForgetGame().
        poUi:Mode = DominionMode:Table.
    END METHOD.

    /* Reads the choices kept in the settings, and keeps every later change there. */
    METHOD PUBLIC VOID UseSettings(INPUT poSettings AS ISettings):
        VAR INTEGER seat.
        VAR INTEGER saved.
        VAR CHARACTER drawn.
        VAR CHARACTER who.
        IF NOT VALID-OBJECT(poSettings) THEN UNDO, THROW NEW GridException("There are no settings to keep the choices in").
        /* nothing is written while reading */
        mSettings = ?.
        saved = poSettings:GetInteger("dominion.setup.opponents", Opponents).
        IF saved >= 1 AND saved <= 3 THEN Opponents = saved.
        DO seat = 2 TO 4:
            saved = poSettings:GetInteger("dominion.setup.level" + STRING(seat), INTEGER(mLevel[seat])).
            IF saved >= 1 AND saved <= 3 THEN mLevel[seat] = DominionLevel:GetEnum(saved).
        END.
        saved = poSettings:GetInteger("dominion.setup.pace", INTEGER(Pace)).
        IF saved >= 1 AND saved <= 4 THEN Pace = DominionPace:GetEnum(saved).
        saved = poSettings:GetInteger("dominion.setup.animation", INTEGER(Animation)).
        IF saved >= 1 AND saved <= 3 THEN Animation = DominionAnimation:GetEnum(saved).
        drawn = poSettings:GetString("dominion.setup.drawn", "").
        IF IsKingdom(drawn) THEN mDrawn = drawn.
        mDrawnEvents = PairOfEvents(poSettings:GetString("dominion.setup.drawnevents", "")).
        saved = poSettings:GetInteger("dominion.setup.kingdom", INTEGER(Kingdom)).
        IF saved >= 1 AND saved <= INTEGER(DominionKingdom:MoneyToBurn) THEN
            IF NOT DrawsAtRandom(DominionKingdom:GetEnum(saved)) OR LENGTH(mDrawn) > 0 THEN
            DO:
                Kingdom = DominionKingdom:GetEnum(saved).
                Remember().
            END.
        who = poSettings:GetString("dominion.name", PlayerName).
        IF LENGTH(NameRefusal(who)) = 0 THEN SetPlayerName(who).
        mSettings = poSettings.
        Version = Version + 1.
    END METHOD.

    /* Why a name will not do, in words for the screen, or empty when it will. An opponent's name would be mistaken in the log, and the log
       takes a line starting "You " to be about the human. */
    METHOD PUBLIC CHARACTER NameRefusal(INPUT pcName AS CHARACTER):
        VAR CHARACTER wanted = TRIM(pcName).
        VAR CHARACTER opening = "".
        IF LENGTH(wanted) > 0 THEN opening = ENTRY(1, wanted, " ").
        IF LENGTH(wanted) > DominionRules:NameLength() THEN RETURN SUBSTITUTE("A NAME HAS UP TO &1 LETTERS", DominionRules:NameLength()).
        IF LOOKUP(opening, "Dominique,Valdomiro,Radomir") > 0 THEN RETURN CAPS(opening) + " IS PLAYING ALREADY".
        IF opening = "You" AND wanted <> "You" THEN RETURN "A NAME CANNOT START WITH YOU".
        RETURN "".
    END METHOD.

    /* The human's name from now on. An empty one goes back to "You". */
    METHOD PUBLIC VOID SetPlayerName(INPUT pcName AS CHARACTER):
        VAR CHARACTER wanted = TRIM(pcName).
        IF LENGTH(NameRefusal(wanted)) > 0 THEN UNDO, THROW NEW GridException("That name will not do: " + wanted).
        PlayerName = (IF LENGTH(wanted) = 0 OR wanted = "You" THEN "You" ELSE wanted).
        Changed().
    END METHOD.

    /* The text if it is two different Events by name, else empty. */
    METHOD PRIVATE CHARACTER PairOfEvents(INPUT pcEvents AS CHARACTER):
        IF NUM-ENTRIES(pcEvents) <> 2 OR ENTRY(1, pcEvents) = ENTRY(2, pcEvents) THEN RETURN "".
        IF LOOKUP(ENTRY(1, pcEvents), EventInfo:Built()) = 0 OR LOOKUP(ENTRY(2, pcEvents), EventInfo:Built()) = 0 THEN RETURN "".
        RETURN pcEvents.
    END METHOD.

    /* True for ten different kingdom cards by name. */
    METHOD PRIVATE LOGICAL IsKingdom(INPUT pcCards AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER card.
        VAR LOGICAL known.
        IF NUM-ENTRIES(pcCards) <> DominionRules:KingdomSize() THEN RETURN FALSE.
        DO i = 1 TO NUM-ENTRIES(pcCards):
            known = FALSE.
            DO card = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
                IF ENTRY(i, pcCards) = STRING(CardKind:GetEnum(card)) THEN known = TRUE.
            END.
            IF NOT known OR LOOKUP(ENTRY(i, pcCards), pcCards) < i THEN RETURN FALSE.
        END.
        RETURN TRUE.
    END METHOD.

    /* Counts a change, and writes the choices where they are kept. */
    METHOD PRIVATE VOID Changed():
        VAR INTEGER seat.
        Version = Version + 1.
        IF NOT VALID-OBJECT(mSettings) THEN RETURN.
        mSettings:SetInteger("dominion.setup.opponents", Opponents).
        DO seat = 2 TO 4:
            mSettings:SetInteger("dominion.setup.level" + STRING(seat), INTEGER(mLevel[seat])).
        END.
        mSettings:SetInteger("dominion.setup.pace", INTEGER(Pace)).
        mSettings:SetInteger("dominion.setup.animation", INTEGER(Animation)).
        mSettings:SetInteger("dominion.setup.kingdom", INTEGER(Kingdom)).
        mSettings:SetString("dominion.setup.drawn", mDrawn).
        mSettings:SetString("dominion.setup.drawnevents", mDrawnEvents).
        mSettings:SetString("dominion.name", PlayerName).
        mSettings:Save().
    END METHOD.

    METHOD PRIVATE VOID CheckSeat(INPUT piSeat AS INTEGER):
        IF piSeat < 2 OR piSeat > 4 THEN UNDO, THROW NEW GridException("An opponent sits in seat 2 to 4, not " + STRING(piSeat)).
    END METHOD.

END CLASS.
