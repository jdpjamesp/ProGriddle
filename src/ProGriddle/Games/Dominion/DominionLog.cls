/* The last 40 lines of what happened in the game ("Rich plays Smithy"). The screen shows the newest few, so LineAt counts back from the newest: 1 is the last line said. Version goes up with every line, so a painter can tell when to redraw. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionLog FINAL:

    VAR PRIVATE CHARACTER[40] mLine.

    /* How many lines are kept now, up to 40. */
    DEFINE PUBLIC PROPERTY Total AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* Goes up by one for every line added. */
    DEFINE PUBLIC PROPERTY Version AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* Adds a line as the newest, forgetting the oldest when 40 are kept. */
    METHOD PUBLIC VOID AddLine(INPUT pcText AS CHARACTER):
        VAR INTEGER i.
        IF Total >= EXTENT(mLine) THEN
        DO:
            DO i = 1 TO Total - 1:
                mLine[i] = mLine[i + 1].
            END.
        END.
        ELSE Total = Total + 1.
        mLine[Total] = pcText.
        Version = Version + 1.
    END METHOD.

    /* A line counted back from the newest: 1 is the newest. */
    METHOD PUBLIC CHARACTER LineAt(INPUT piBack AS INTEGER):
        IF piBack < 1 OR piBack > Total THEN
            UNDO, THROW NEW GridException("No log line " + STRING(piBack) + " back of " + STRING(Total)).
        RETURN mLine[Total - piBack + 1].
    END METHOD.

END CLASS.
