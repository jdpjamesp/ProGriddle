/* Where things are on the draughts picture, in pixels: the board is 8 tiles of 36 pixels with a margin of
   16 round it, and a footer under it for the level bar. The painter draws from these numbers and the input
   turns a click (which the window reports as a pixel of the picture) back into a board cell with them. */
USING Progress.Lang.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsLayout FINAL:

    /* The side of a square in pixels. */
    METHOD PUBLIC STATIC INTEGER Tile():
        RETURN 36.
    END METHOD.

    /* The pixel where the board starts, across and down. */
    METHOD PUBLIC STATIC INTEGER BoardLeft():
        RETURN 16.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER BoardTop():
        RETURN 16.
    END METHOD.

    /* The width and the height of the board in pixels. */
    METHOD PUBLIC STATIC INTEGER BoardSize():
        RETURN 8 * Tile().
    END METHOD.

    /* Where the footer, with the level bar, starts down the picture. */
    METHOD PUBLIC STATIC INTEGER FooterTop():
        RETURN BoardTop() + BoardSize() + 14.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER CanvasWidth():
        RETURN BoardLeft() * 2 + BoardSize().
    END METHOD.

    METHOD PUBLIC STATIC INTEGER CanvasHeight():
        RETURN FooterTop() + 28.
    END METHOD.

    /* The board cell (0 to 7 across and down) under a pixel of the picture. Returns false, and -1
       for both, when the pixel is off the board. */
    METHOD PUBLIC STATIC LOGICAL CellOfPixel(INPUT piX AS INTEGER, INPUT piY AS INTEGER,
                                             OUTPUT piCellX AS INTEGER, OUTPUT piCellY AS INTEGER):
        VAR INTEGER relX = piX - BoardLeft().
        VAR INTEGER relY = piY - BoardTop().
        piCellX = -1.
        piCellY = -1.
        IF relX < 0 OR relY < 0 OR relX >= BoardSize() OR relY >= BoardSize() THEN RETURN FALSE.
        piCellX = INTEGER(TRUNCATE(relX / Tile(), 0)).
        piCellY = INTEGER(TRUNCATE(relY / Tile(), 0)).
        RETURN TRUE.
    END METHOD.

    /* The pixel across at the middle of a board cell, and the pixel down. */
    METHOD PUBLIC STATIC INTEGER CentreX(INPUT piCellX AS INTEGER):
        RETURN BoardLeft() + piCellX * Tile() + INTEGER(TRUNCATE(Tile() / 2, 0)).
    END METHOD.

    METHOD PUBLIC STATIC INTEGER CentreY(INPUT piCellY AS INTEGER):
        RETURN BoardTop() + piCellY * Tile() + INTEGER(TRUNCATE(Tile() / 2, 0)).
    END METHOD.

END CLASS.
