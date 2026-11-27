/* What the computer has learned about the human player, kept in the settings so it outlives the
   window. It does two jobs:

   1. Strength. Level (0 to 100) is the strength the computer plays at. After every game it moves
      towards the point where the player wins about half the games: up when the player wins, down
      when the player loses, a little for a draw. Early games move it a lot (a new player is found
      quickly), later games less. A new player starts at StartLevel.
   2. Style. Every move the player chooses (apart from forced ones) is scored on six traits, each a
      running average from -1 to +1 (see TraitName), and the first three moves of every game are
      counted, so the computer knows the player's habitual openings. The traits, the openings, the
      record and the level after each game are what the profile screen shows.

   3. Mistakes. When the profile is built with a search, every move you choose is also compared with the best
      move the search finds (3 half moves deep): the shortfall, in hundredths of a man, is kept as a running
      average (AverageLoss). That says how well you play after a handful of moves, where wins and losses need
      many games, so after every game the level is pulled towards the level that gives away as much per move
      (LevelForLoss), as well as moved by the result.

   Settings (all under "draughts.profile."): loss and lossmoves (the average mistake and how many moves it is
   from), games, wins, losses, draws, moves, level, history (the
   level after each game, comma separated, latest last), outcomes (one letter per game: W, L or D),
   openings ("11-16:6,9-13:4" move and count) and trait.<code> for the six traits. A key that is
   missing or damaged reads as its starting value. Reset forgets everything. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsProfile FINAL IMPLEMENTS IPlayerModel:

    VAR PRIVATE ISettings mSettings.
    /* measures the shortfall of each move, or unknown when the profile does not measure mistakes */
    VAR PRIVATE DraughtsSearch mSearch.
    /* the player's moves seen in the game now being played */
    VAR PRIVATE INTEGER mMovesThisGame.

    DEFINE PUBLIC PROPERTY Level AS INTEGER NO-UNDO
        GET():
            RETURN INTEGER(ROUND(LevelExact(), 0)).
        END GET.

    DEFINE PUBLIC PROPERTY Games AS INTEGER NO-UNDO
        GET():
            RETURN mSettings:GetInteger("draughts.profile.games", 0).
        END GET.

    DEFINE PUBLIC PROPERTY Wins AS INTEGER NO-UNDO
        GET():
            RETURN mSettings:GetInteger("draughts.profile.wins", 0).
        END GET.

    DEFINE PUBLIC PROPERTY Losses AS INTEGER NO-UNDO
        GET():
            RETURN mSettings:GetInteger("draughts.profile.losses", 0).
        END GET.

    DEFINE PUBLIC PROPERTY Draws AS INTEGER NO-UNDO
        GET():
            RETURN mSettings:GetInteger("draughts.profile.draws", 0).
        END GET.

    /* How many of the player's moves the computer has learned from. */
    DEFINE PUBLIC PROPERTY MovesSeen AS INTEGER NO-UNDO
        GET():
            RETURN mSettings:GetInteger("draughts.profile.moves", 0).
        END GET.

    /* How sure the computer is of the picture, 0 to 100: it grows with the moves seen. */
    DEFINE PUBLIC PROPERTY Confidence AS INTEGER NO-UNDO
        GET():
            RETURN INTEGER(TRUNCATE(100 * MovesSeen / (MovesSeen + 6), 0)).
        END GET.

    /* The percentage of games the player has won, counting a draw as half, or 0 with no games. */
    DEFINE PUBLIC PROPERTY WinRate AS INTEGER NO-UNDO
        GET():
            IF Games = 0 THEN RETURN 0.
            RETURN INTEGER(ROUND(100 * (Wins + Draws / 2) / Games, 0)).
        END GET.

    /* The average mistake in a move, in hundredths of a man, over about the last 40 moves with a choice (0 before any). */
    DEFINE PUBLIC PROPERTY AverageLoss AS DECIMAL NO-UNDO
        GET():
            RETURN MAXIMUM(0, mSettings:GetDecimal("draughts.profile.loss", 0)).
        END GET.

    /* How many moves the average mistake is made from. */
    DEFINE PUBLIC PROPERTY LossMoves AS INTEGER NO-UNDO
        GET():
            RETURN mSettings:GetInteger("draughts.profile.lossmoves", 0).
        END GET.

    /* The level a new player starts against. */
    METHOD PUBLIC STATIC INTEGER StartLevel():
        RETURN 30.
    END METHOD.

    CONSTRUCTOR PUBLIC DraughtsProfile(INPUT poSettings AS ISettings):
        IF NOT VALID-OBJECT(poSettings) THEN UNDO, THROW NEW GridException("A profile needs settings").
        mSettings = poSettings.
    END CONSTRUCTOR.

    /* A profile that also measures the player's mistakes with poSearch. The search is used for nothing
       else while the profile holds it, because the profile sets its node limit to 2500 so that the
       measure is the same one the levels were calibrated with (tools/calibrate-draughts.p). */
    CONSTRUCTOR PUBLIC DraughtsProfile(INPUT poSettings AS ISettings, INPUT poSearch AS DraughtsSearch):
        THIS-OBJECT(poSettings).
        IF NOT VALID-OBJECT(poSearch) THEN UNDO, THROW NEW GridException("A profile that measures mistakes needs a search").
        mSearch = poSearch.
        mSearch:NodeLimit = 2500.
    END CONSTRUCTOR.

    /* The level that gives away pdLoss hundredths of a man a move, from calibration: the computer gives away about
       5 at level 100 and 30 at level 0 (measured by tools/calibrate-draughts.p: 5.4, 6.8, 5.7, 12.7, 25.2, 30.2 for levels 100, 80, 60, 40, 20, 0; the
       top three are flat because the measure looks only 3 half moves ahead, so the table is smoothed to rise at every step). Between the points it is a straight line, and beyond them it is held at 0 or 100. */
    METHOD PUBLIC STATIC INTEGER LevelForLoss(INPUT pdLoss AS DECIMAL):
        VAR CHARACTER losses = "5,6,8,13,25,30".
        VAR INTEGER i.
        VAR DECIMAL lo.
        VAR DECIMAL hi.
        IF pdLoss <= DECIMAL(ENTRY(1, losses)) THEN RETURN 100.
        IF pdLoss >= DECIMAL(ENTRY(NUM-ENTRIES(losses), losses)) THEN RETURN 0.
        DO i = 2 TO NUM-ENTRIES(losses):
            lo = DECIMAL(ENTRY(i - 1, losses)).
            hi = DECIMAL(ENTRY(i, losses)).
            IF pdLoss <= hi THEN RETURN INTEGER(ROUND(100 - (i - 2) * 20 - 20 * (pdLoss - lo) / MAXIMUM(0.001, hi - lo), 0)).
        END.
        RETURN 0.
    END METHOD.

    /* The highest level the mistake measure can tell apart (65): above it the computer's own mistakes, as the measure sees them, are all
       alike (see LevelForLoss). A player who measures at or above it is a strong player, and nothing more is known from the mistakes. */
    METHOD PUBLIC STATIC INTEGER MeasureCap():
        RETURN 65.
    END METHOD.

    /* The level the player's mistakes say they play at, or unknown when no moves have been measured. A value of
       MeasureCap or more means "at least that". */
    METHOD PUBLIC INTEGER MeasuredLevel():
        IF LossMoves < 1 THEN RETURN ?.
        RETURN LevelForLoss(AverageLoss).
    END METHOD.

    METHOD PUBLIC VOID BeginGame():
        mMovesThisGame = 0.
    END METHOD.

    /* How many traits there are. */
    METHOD PUBLIC STATIC INTEGER TraitCount():
        RETURN 6.
    END METHOD.

    /* The settings code of trait 1 to 6. */
    METHOD PUBLIC STATIC CHARACTER TraitCode(INPUT piTrait AS INTEGER):
        CASE piTrait:
            WHEN 1 THEN RETURN "advance".
            WHEN 2 THEN RETURN "centre".
            WHEN 3 THEN RETURN "backrow".
            WHEN 4 THEN RETURN "edges".
            WHEN 5 THEN RETURN "safe".
            WHEN 6 THEN RETURN "kings".
            OTHERWISE UNDO, THROW NEW GridException("There is no trait " + STRING(piTrait)).
        END CASE.
    END METHOD.

    /* What a trait is called on the profile screen: the high end of the trait. */
    METHOD PUBLIC STATIC CHARACTER TraitName(INPUT piTrait AS INTEGER):
        CASE piTrait:
            WHEN 1 THEN RETURN "Runs advanced pieces forward".
            WHEN 2 THEN RETURN "Fights for the centre".
            WHEN 3 THEN RETURN "Guards the back row".
            WHEN 4 THEN RETURN "Hugs the edges".
            WHEN 5 THEN RETURN "Plays safe".
            WHEN 6 THEN RETURN "Chases kings".
            OTHERWISE UNDO, THROW NEW GridException("There is no trait " + STRING(piTrait)).
        END CASE.
    END METHOD.

    /* How strongly the player shows a trait, -1 to +1 (0 before any move has been seen). */
    METHOD PUBLIC DECIMAL TraitValue(INPUT piTrait AS INTEGER):
        VAR DECIMAL v = mSettings:GetDecimal("draughts.profile.trait." + TraitCode(piTrait), 0).
        RETURN MAXIMUM(-1, MINIMUM(1, v)).
    END METHOD.

    /* The level as a decimal, 0 to 100, kept so that small changes are not lost to rounding. */
    METHOD PUBLIC DECIMAL LevelExact():
        VAR DECIMAL v = mSettings:GetDecimal("draughts.profile.level", StartLevel()).
        RETURN MAXIMUM(0, MINIMUM(100, v)).
    END METHOD.

    METHOD PUBLIC VOID Observe(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER, INPUT pcMove AS CHARACTER):
        VAR CHARACTER legal = DraughtsRules:Moves(pcPosition, piSide).
        VAR CHARACTER after.
        VAR INTEGER fromSq = DraughtsRules:FromOf(pcMove).
        VAR INTEGER toSq = DraughtsRules:ToOf(pcMove).
        VAR INTEGER piece = DraughtsRules:PieceAt(pcPosition, fromSq).
        VAR INTEGER advanceRows.
        VAR INTEGER held.
        VAR INTEGER sq.
        VAR DECIMAL distance.
        VAR DECIMAL sample.
        IF LOOKUP(pcMove, legal) = 0 THEN UNDO, THROW NEW GridException("Not a legal move here: " + pcMove).
        IF NUM-ENTRIES(legal) = 1 THEN RETURN.
        after = DraughtsRules:Play(pcPosition, pcMove).
        advanceRows = (IF piSide = 1 THEN DraughtsRules:RowOf(toSq) ELSE 7 - DraughtsRules:RowOf(toSq)).

        /* 1 advance: how far up the board the piece it moved to is, from -1 (home row) to +1 (the far row) */
        Learn(1, (advanceRows - 3.5) / 3.5).
        /* 2 centre: how close to the middle of the board the square it moved to is */
        distance = ABSOLUTE(DraughtsRules:RowOf(toSq) - 3.5) + ABSOLUTE(DraughtsRules:ColOf(toSq) - 3.5).
        sample = 1 - (distance - 1) / 2.5.
        Learn(2, MAXIMUM(-1, MINIMUM(1, sample))).
        /* 3 back row: how many of its own back row squares are still held, from none (-1) to all four (+1) */
        DO sq = (IF piSide = 1 THEN 1 ELSE 29) TO (IF piSide = 1 THEN 4 ELSE 32):
            IF DraughtsRules:OwnerOf(DraughtsRules:PieceAt(after, sq)) = piSide THEN held = held + 1.
        END.
        Learn(3, held / 2 - 1).
        /* 4 edges: the move ends on the side of the board */
        Learn(4, (IF DraughtsRules:ColOf(toSq) = 0 OR DraughtsRules:ColOf(toSq) = 7 THEN 1 ELSE -1)).
        /* 5 safe: after the move the opponent has no piece to capture */
        Learn(5, (IF DraughtsRules:MustJump(after, DraughtsRules:Opponent(piSide)) THEN -1 ELSE 1)).
        /* 6 kings: crowning is 1, a king move a little, a man well up the board a little */
        IF piece MODULO 2 = 1 AND DraughtsRules:IsKingRow(piece, toSq) THEN sample = 1.
        ELSE IF piece MODULO 2 = 0 THEN sample = 0.3.
        ELSE sample = (IF advanceRows >= 5 THEN 0.5 ELSE -0.5).
        Learn(6, sample).

        IF VALID-OBJECT(mSearch) THEN MeasureMistake(pcPosition, piSide, pcMove).
        mSettings:SetInteger("draughts.profile.moves", MovesSeen + 1).
        mMovesThisGame = mMovesThisGame + 1.
        IF mMovesThisGame <= 3 THEN CountOpening(pcMove).
    END METHOD.

    /* Adds the shortfall of a move to the running average of mistakes. */
    METHOD PRIVATE VOID MeasureMistake(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER, INPUT pcMove AS CHARACTER):
        /* one disastrous move counts as at most three men, so it cannot swamp the average */
        VAR INTEGER shortfall.
        VAR DECIMAL rate.
        shortfall = MINIMUM(300, mSearch:MoveLoss(pcPosition, piSide, pcMove, 3)).
        rate = 1 / MINIMUM(LossMoves + 1, 40).
        mSettings:SetDecimal("draughts.profile.loss", AverageLoss + (shortfall - AverageLoss) * rate).
        mSettings:SetInteger("draughts.profile.lossmoves", LossMoves + 1).
    END METHOD.

    /* Moves a trait's running average towards a new sample: a plain average over the first moves,
       then a window of about the last 30 moves. */
    METHOD PRIVATE VOID Learn(INPUT piTrait AS INTEGER, INPUT pdSample AS DECIMAL):
        VAR DECIMAL before = TraitValue(piTrait).
        VAR DECIMAL rate = 1 / MINIMUM(MovesSeen + 1, 30).
        mSettings:SetDecimal("draughts.profile.trait." + TraitCode(piTrait), before + (pdSample - before) * rate).
    END METHOD.

    METHOD PRIVATE VOID CountOpening(INPUT pcMove AS CHARACTER):
        VAR CHARACTER entries = mSettings:GetString("draughts.profile.openings", "").
        VAR CHARACTER rebuilt.
        VAR INTEGER i.
        VAR LOGICAL found.
        VAR CHARACTER item.
        DO i = 1 TO NUM-ENTRIES(entries):
            item = ENTRY(i, entries).
            IF ENTRY(1, item, ":") = pcMove THEN DO:
                item = pcMove + ":" + STRING(INTEGER(ENTRY(2, item, ":")) + 1).
                found = TRUE.
            END.
            rebuilt = rebuilt + (IF rebuilt <> "" THEN "," ELSE "") + item.
        END.
        IF NOT found THEN rebuilt = rebuilt + (IF rebuilt <> "" THEN "," ELSE "") + pcMove + ":1".
        mSettings:SetString("draughts.profile.openings", rebuilt).
    END METHOD.

    /* The most played opening moves, most often first, as "11-16:6,9-13:4,16-20:4" (move and count),
       at most piHowMany of them. Ties keep the order they were first seen. */
    METHOD PUBLIC CHARACTER TopOpenings(INPUT piHowMany AS INTEGER):
        VAR CHARACTER entries = mSettings:GetString("draughts.profile.openings", "").
        VAR CHARACTER result.
        VAR CHARACTER used = ",".
        VAR INTEGER n = NUM-ENTRIES(entries).
        VAR INTEGER pass.
        VAR INTEGER i.
        VAR INTEGER bestAt.
        VAR INTEGER bestCount.
        VAR INTEGER thisCount.
        DO pass = 1 TO MINIMUM(piHowMany, n):
            bestAt = 0.
            bestCount = 0.
            DO i = 1 TO n:
                IF INDEX(used, "," + STRING(i) + ",") > 0 THEN NEXT.
                thisCount = INTEGER(ENTRY(2, ENTRY(i, entries), ":")).
                IF thisCount > bestCount THEN DO:
                    bestCount = thisCount.
                    bestAt = i.
                END.
            END.
            IF bestAt = 0 THEN LEAVE.
            used = used + STRING(bestAt) + ",".
            result = result + (IF result <> "" THEN "," ELSE "") + ENTRY(bestAt, entries).
        END.
        RETURN result.
    END METHOD.

    /* The level after each game, comma separated, oldest first, at most the last 40. */
    METHOD PUBLIC CHARACTER LevelHistory():
        RETURN mSettings:GetString("draughts.profile.history", "").
    END METHOD.

    /* One letter for each game the history covers: W the player won, L lost, D drew. */
    METHOD PUBLIC CHARACTER Outcomes():
        RETURN mSettings:GetString("draughts.profile.outcomes", "").
    END METHOD.

    /* Settles a finished game: the record, the level and the history. Saves the settings. */
    METHOD PUBLIC VOID RecordGame(INPUT poResult AS DraughtsResult):
        VAR DECIMAL played = 0.5.
        VAR DECIMAL swing.
        VAR DECIMAL newLevel.
        VAR DECIMAL measureWeight.
        VAR DECIMAL target.
        VAR CHARACTER letter.
        VAR CHARACTER history.
        VAR CHARACTER outcomes.
        VAR INTEGER excess.
        CASE poResult:
            WHEN DraughtsResult:PlayerWon THEN DO:
                played = 1.
                letter = "W".
                mSettings:SetInteger("draughts.profile.wins", Wins + 1).
            END.
            WHEN DraughtsResult:PlayerLost THEN DO:
                played = 0.
                letter = "L".
                mSettings:SetInteger("draughts.profile.losses", Losses + 1).
            END.
            OTHERWISE DO:
                letter = "D".
                mSettings:SetInteger("draughts.profile.draws", Draws + 1).
            END.
        END CASE.
        /* a new player is found fast: the swing starts at 24 points for a win or a loss and settles at 6 */
        swing = MAXIMUM(6, 24 - 2 * Games).
        /* the result moves the level, and so do the mistakes: the more moves they are measured from, the more the level is
           pulled half way to the level they point to, and the less the result moves it */
        measureWeight = (IF LossMoves >= 1 THEN MINIMUM(1, LossMoves / 60) ELSE 0).
        newLevel = LevelExact() + (played - 0.5) * 2 * swing * (1 - measureWeight / 2).
        IF measureWeight > 0 THEN DO:
            /* a measure at the cap only says "strong": it can pull the level up to the cap but never down */
            target = MeasuredLevel().
            IF target >= MeasureCap() THEN target = MAXIMUM(MeasureCap(), LevelExact()).
            newLevel = newLevel + (target - LevelExact()) * measureWeight / 2.
        END.
        newLevel = MAXIMUM(0, MINIMUM(100, newLevel)).
        mSettings:SetInteger("draughts.profile.games", Games + 1).
        mSettings:SetDecimal("draughts.profile.level", newLevel).
        history = mSettings:GetString("draughts.profile.history", "").
        history = history + (IF history <> "" THEN "," ELSE "") + STRING(INTEGER(ROUND(newLevel, 0))).
        outcomes = mSettings:GetString("draughts.profile.outcomes", "") + letter.
        /* keep the last 40 */
        DO WHILE NUM-ENTRIES(history) > 40:
            history = SUBSTRING(history, INDEX(history, ",") + 1).
        END.
        excess = LENGTH(outcomes) - 40.
        IF excess > 0 THEN outcomes = SUBSTRING(outcomes, excess + 1).
        mSettings:SetString("draughts.profile.history", history).
        mSettings:SetString("draughts.profile.outcomes", outcomes).
        mSettings:Save().
    END METHOD.

    /* Forgets everything: record, level, traits, openings. Saves the settings. */
    METHOD PUBLIC VOID Reset():
        VAR INTEGER i.
        mSettings:SetInteger("draughts.profile.games", 0).
        mSettings:SetInteger("draughts.profile.wins", 0).
        mSettings:SetInteger("draughts.profile.losses", 0).
        mSettings:SetInteger("draughts.profile.draws", 0).
        mSettings:SetInteger("draughts.profile.moves", 0).
        mSettings:SetDecimal("draughts.profile.loss", 0).
        mSettings:SetInteger("draughts.profile.lossmoves", 0).
        mSettings:SetDecimal("draughts.profile.level", StartLevel()).
        mSettings:SetString("draughts.profile.history", "").
        mSettings:SetString("draughts.profile.outcomes", "").
        mSettings:SetString("draughts.profile.openings", "").
        DO i = 1 TO TraitCount():
            mSettings:SetDecimal("draughts.profile.trait." + TraitCode(i), 0).
        END.
        mMovesThisGame = 0.
        mSettings:Save().
    END METHOD.

    /* A sentence for each trait the player shows clearly (beyond 0.25 either way), strongest first,
       one per CHR(10), or a line saying there is not enough yet. */
    METHOD PUBLIC CHARACTER StyleLines():
        VAR CHARACTER result.
        VAR INTEGER i.
        VAR INTEGER j.
        VAR INTEGER pickedAt.
        VAR DECIMAL strongest.
        VAR CHARACTER used = ",".
        IF MovesSeen < 10 THEN RETURN "Not enough moves seen yet to say.".
        DO j = 1 TO TraitCount():
            pickedAt = 0.
            strongest = 0.25.
            DO i = 1 TO TraitCount():
                IF INDEX(used, "," + STRING(i) + ",") > 0 THEN NEXT.
                IF ABSOLUTE(TraitValue(i)) > strongest THEN DO:
                    strongest = ABSOLUTE(TraitValue(i)).
                    pickedAt = i.
                END.
            END.
            IF pickedAt = 0 THEN LEAVE.
            used = used + STRING(pickedAt) + ",".
            result = result + (IF result <> "" THEN CHR(10) ELSE "") + StyleSentence(pickedAt, TraitValue(pickedAt) > 0).
        END.
        IF result = "" THEN RETURN "No strong habits yet: a balanced player.".
        RETURN result.
    END METHOD.

    METHOD PRIVATE CHARACTER StyleSentence(INPUT piTrait AS INTEGER, INPUT plHigh AS LOGICAL):
        CASE piTrait:
            WHEN 1 THEN RETURN (IF plHigh THEN "You like to push your pieces up the board." ELSE "You keep your pieces back and wait.").
            WHEN 2 THEN RETURN (IF plHigh THEN "You fight for the middle of the board." ELSE "You stay away from the middle.").
            WHEN 3 THEN RETURN (IF plHigh THEN "You keep your back row guarded for a long time." ELSE "You give up your back row early.").
            WHEN 4 THEN RETURN (IF plHigh THEN "You like the edges of the board." ELSE "You keep off the edges.").
            WHEN 5 THEN RETURN (IF plHigh THEN "You rarely leave a piece where it can be captured." ELSE "You often leave pieces to be captured.").
            OTHERWISE RETURN (IF plHigh THEN "You go out of your way to make kings." ELSE "You are in no hurry to make kings.").
        END CASE.
    END METHOD.

END CLASS.
