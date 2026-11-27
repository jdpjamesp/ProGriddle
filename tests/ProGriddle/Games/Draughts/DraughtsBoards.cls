/* Test helper: builds a draughts position from a list such as "1:1,22:3,30:4" (square, then
   the piece: 1 black man, 2 black king, 3 white man, 4 white king). Not a test class itself. */
USING Progress.Lang.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsBoards FINAL:

    METHOD PUBLIC STATIC CHARACTER Build(INPUT pcPieces AS CHARACTER):
        VAR CHARACTER result = FILL("0", 32).
        VAR INTEGER i.
        VAR CHARACTER item.
        IF pcPieces = "" THEN RETURN result.
        DO i = 1 TO NUM-ENTRIES(pcPieces):
            item = ENTRY(i, pcPieces).
            SUBSTRING(result, INTEGER(ENTRY(1, item, ":")), 1) = ENTRY(2, item, ":").
        END.
        RETURN result.
    END METHOD.

END CLASS.
