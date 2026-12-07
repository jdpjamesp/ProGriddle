/* A rectangle on the screen: where a button or a card is, so the painter that draws it and the input that reads clicks use the same numbers. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionBox FINAL:

    DEFINE PUBLIC PROPERTY X AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Y AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Wide AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY High AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    CONSTRUCTOR PUBLIC DominionBox(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piWide AS INTEGER, INPUT piHigh AS INTEGER):
        X = piX.
        Y = piY.
        Wide = piWide.
        High = piHigh.
    END CONSTRUCTOR.

    /* True when the pixel is inside the rectangle. */
    METHOD PUBLIC LOGICAL Holds(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        RETURN piX >= X AND piX < X + Wide AND piY >= Y AND piY < Y + High.
    END METHOD.

END CLASS.
