/* The profile screen as text, for the dialog the window opens: the record, how strong the computer
   plays, how the player plays (in words and as bars), the habitual openings, and how the level
   moved game by game. A bar runs from -1 on the left to +1 on the right with a bar in the middle for
   0, so "[.....|#####]" is a clear lean one way. Lines are separated by CHR(10). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsReport FINAL:

    /* A bar of 21 characters for a value from -1 to +1. */
    METHOD PUBLIC STATIC CHARACTER Bar(INPUT pdValue AS DECIMAL):
        VAR INTEGER filled = INTEGER(ROUND(ABSOLUTE(MAXIMUM(-1, MINIMUM(1, pdValue))) * 10, 0)).
        IF pdValue >= 0 THEN RETURN "[" + FILL(".", 10) + "|" + FILL("#", filled) + FILL(".", 10 - filled) + "]".
        RETURN "[" + FILL(".", 10 - filled) + FILL("#", filled) + "|" + FILL(".", 10) + "]".
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER Build(INPUT poProfile AS DraughtsProfile):
        VAR CHARACTER report.
        VAR CHARACTER history.
        VAR CHARACTER outcomes.
        VAR CHARACTER openings.
        VAR INTEGER i.
        IF NOT VALID-OBJECT(poProfile) THEN UNDO, THROW NEW GridException("A report needs a profile").
        report = SUBSTITUTE("Built from &1 of your moves. The computer is &2% confident in this picture.",
                          poProfile:MovesSeen, poProfile:Confidence) + CHR(10) + CHR(10).
        report = report + SUBSTITUTE("Games &1   Win rate &2%   Won-lost-drawn &3-&4-&5   Computer level &6%",
                                 poProfile:Games, poProfile:WinRate, poProfile:Wins, poProfile:Losses, poProfile:Draws, poProfile:Level)
                    + CHR(10) + CHR(10).
        report = report + "HOW YOU PLAY" + CHR(10) + poProfile:StyleLines() + CHR(10).
        IF poProfile:LossMoves >= 10 THEN
            report = report + SUBSTITUTE("You give away about &1 of a man a move, like a level &2&3 player.",
                                         TRIM(STRING(ROUND(poProfile:AverageLoss / 100, 2), ">>9.99")),
                                         MINIMUM(poProfile:MeasuredLevel(), DraughtsProfile:MeasureCap()),
                                         (IF poProfile:MeasuredLevel() >= DraughtsProfile:MeasureCap() THEN " or better" ELSE "")) + CHR(10).
        report = report + CHR(10).
        report = report + "STYLE TRAITS (left: the opposite, right: the trait)" + CHR(10).
        DO i = 1 TO DraughtsProfile:TraitCount():
            report = report + DraughtsReport:Bar(poProfile:TraitValue(i)) + " " + DraughtsProfile:TraitName(i) + CHR(10).
        END.
        report = report + CHR(10) + "HABITUAL EARLY MOVES" + CHR(10).
        openings = poProfile:TopOpenings(3).
        IF openings = "" THEN report = report + "None seen yet." + CHR(10).
        ELSE DO i = 1 TO NUM-ENTRIES(openings):
            report = report + ENTRY(1, ENTRY(i, openings), ":") + " x" + ENTRY(2, ENTRY(i, openings), ":") + "   ".
        END.
        IF openings <> "" THEN report = report + CHR(10).
        report = report + CHR(10) + "HOW THE COMPUTER HAS ADAPTED" + CHR(10).
        history = poProfile:LevelHistory().
        outcomes = poProfile:Outcomes().
        IF history = "" THEN report = report + "No finished games yet. The computer starts at level " + STRING(DraughtsProfile:StartLevel()) + "%." + CHR(10).
        ELSE DO:
            report = report + "Computer level after each game (W you won, L you lost, D a draw):" + CHR(10).
            DO i = 1 TO NUM-ENTRIES(history):
                report = report + ENTRY(i, history) + SUBSTRING(outcomes, i, 1) + " ".
            END.
            report = report + CHR(10).
        END.
        report = report + CHR(10) + "The computer tries to match you, so that you win about half your games."
                    + CHR(10) + "This is kept in the settings file. Use Forget to erase it.".
        RETURN report.
    END METHOD.

END CLASS.
