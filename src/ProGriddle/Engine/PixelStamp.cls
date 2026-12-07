/* A small picture worked out once as a list of coloured cells and copied onto a canvas whenever it is wanted: a block
   of a puzzle game, a segment of a snake. It is what a TextStamp is for text. The picture is given as a width, a height
   and one colour for each pixel, row by row (-1 for a pixel that is left out so the background shows through), and is
   kept as a list of the pixels that have a colour, each a position from the stamp's top left and a colour, so drawing it
   is one quick loop (PixelCanvas:PutCells).

   A stamp owns memory: the owner calls Dispose when it has done with it (a destructor does it as a safety net). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.PixelStamp FINAL:

    /* three whole numbers a cell: across, down, and the colour */
    VAR PRIVATE MEMPTR mCells.
    /* the colour of every pixel, row by row, four bytes each, -1 for none, kept to answer ColourAt (a MEMPTR, because an array of
       whole numbers cannot hold more than about 8000) */
    VAR PRIVATE MEMPTR mColour.
    /* the runs of coloured pixels along the rows, three whole numbers each: the row, the column the run starts at, and its length */
    VAR PRIVATE MEMPTR mRuns.

    DEFINE PUBLIC PROPERTY Width AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Height AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* How many runs of neighbouring coloured pixels there are along the rows (a card with round corners has a run or two in a row). */
    DEFINE PUBLIC PROPERTY RunCount AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* How many pixels have a colour. */
    DEFINE PUBLIC PROPERTY Count AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* Throws GridException for a size under 1, or a list of colours that is not width times height long. */
    CONSTRUCTOR PUBLIC PixelStamp(INPUT piWidth AS INTEGER, INPUT piHeight AS INTEGER, INPUT piColours AS INTEGER EXTENT):
        VAR INTEGER i.
        IF piWidth = ? OR piWidth < 1 OR piHeight = ? OR piHeight < 1 THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("A pixel stamp is 1 x 1 or more, not &1 x &2", piWidth, piHeight)).
        IF EXTENT(piColours) <> piWidth * piHeight THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("A pixel stamp of &1 x &2 needs &3 colours, not &4", piWidth, piHeight, piWidth * piHeight, EXTENT(piColours))).
        Width = piWidth.
        Height = piHeight.
        SET-SIZE(mColour) = piWidth * piHeight * 4.
        DO i = 1 TO piWidth * piHeight:
            PUT-LONG(mColour, (i - 1) * 4 + 1) = piColours[i].
        END.
        BuildCells().
    END CONSTRUCTOR.

    /* A stamp of a finished PixelBuffer (the picture is copied, so the buffer can be disposed of). Use this for a picture of more
       than about 8000 pixels, which an array of colours cannot hold. Throws GridException for no buffer. */
    CONSTRUCTOR PUBLIC PixelStamp(INPUT poBuffer AS PixelBuffer):
        IF NOT VALID-OBJECT(poBuffer) THEN UNDO, THROW NEW GridException("There is no buffer to make a stamp of").
        Width = poBuffer:Width.
        Height = poBuffer:Height.
        SET-SIZE(mColour) = Width * Height * 4.
        poBuffer:CopyColoursInto(mColour).
        BuildCells().
    END CONSTRUCTOR.

    DESTRUCTOR PUBLIC PixelStamp():
        Dispose().
    END DESTRUCTOR.

    /* Frees the cells. Safe to call more than once. */
    METHOD PUBLIC VOID Dispose():
        SET-SIZE(mCells) = 0.
        SET-SIZE(mColour) = 0.
        SET-SIZE(mRuns) = 0.
    END METHOD.

    /* Works the list of coloured cells, and the list of runs along the rows, out of the colour of every pixel. */
    METHOD PRIVATE VOID BuildCells():
        VAR INTEGER i.
        VAR INTEGER o.
        VAR INTEGER r.
        VAR INTEGER colour.
        VAR LOGICAL inRun.
        DO i = 0 TO Width * Height - 1:
            IF i MODULO Width = 0 THEN inRun = FALSE.
            IF GET-LONG(mColour, i * 4 + 1) >= 0 THEN
            DO:
                Count = Count + 1.
                IF NOT inRun THEN RunCount = RunCount + 1.
                inRun = TRUE.
            END.
            ELSE inRun = FALSE.
        END.
        IF Count > 0 THEN SET-SIZE(mCells) = Count * 12.
        IF RunCount > 0 THEN SET-SIZE(mRuns) = RunCount * 12.
        r = -1.
        DO i = 0 TO Width * Height - 1:
            IF i MODULO Width = 0 THEN inRun = FALSE.
            colour = GET-LONG(mColour, i * 4 + 1).
            IF colour < 0 THEN
            DO:
                inRun = FALSE.
                NEXT.
            END.
            PUT-LONG(mCells, o * 12 + 1) = i MODULO Width.
            PUT-LONG(mCells, o * 12 + 5) = INTEGER(TRUNCATE(i / Width, 0)).
            PUT-LONG(mCells, o * 12 + 9) = colour.
            o = o + 1.
            IF NOT inRun THEN
            DO:
                r = r + 1.
                PUT-LONG(mRuns, r * 12 + 1) = INTEGER(TRUNCATE(i / Width, 0)).
                PUT-LONG(mRuns, r * 12 + 5) = i MODULO Width.
                PUT-LONG(mRuns, r * 12 + 9) = 0.
                inRun = TRUE.
            END.
            PUT-LONG(mRuns, r * 12 + 9) = GET-LONG(mRuns, r * 12 + 9) + 1.
        END.
    END METHOD.

    /* The colour of the pixel at (piX, piY) of the stamp, or -1 where it has none. Throws GridException outside it. */
    METHOD PUBLIC INTEGER ColourAt(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF piX = ? OR piX < 0 OR piX >= Width OR piY = ? OR piY < 0 OR piY >= Height THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("Pixel (&1,&2) is outside a stamp of &3 x &4", piX, piY, Width, Height)).
        IF GET-SIZE(mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel stamp has been disposed of").
        RETURN GET-LONG(mColour, (piY * Width + piX) * 4 + 1).
    END METHOD.

    /* Copies the stamp onto a canvas with its top left at piX, piY. Pixels off the canvas are skipped. In a batch it goes
       into the batch. Throws GridException for no canvas, or a stamp that has been disposed of. */
    METHOD PUBLIC VOID DrawTo(INPUT poCanvas AS PixelCanvas, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF NOT VALID-OBJECT(poCanvas) THEN UNDO, THROW NEW GridException("There is no canvas to draw on").
        IF Count > 0 AND GET-SIZE(mCells) = 0 THEN UNDO, THROW NEW GridException("This pixel stamp has been disposed of").
        IF Count > 0 THEN poCanvas:PutCells(mCells, Count, piX, piY).
    END METHOD.

    /* Copies the stamp onto a canvas like DrawTo, but a run of pixels at a time (one block copy for each run) instead of a pixel at a time, which is
       many times quicker for a big picture such as a card. It is quick only inside a canvas batch (BeginBatch), and outside one it is as slow as
       DrawTo. Throws GridException for no canvas, or a stamp that has been disposed of. */
    METHOD PUBLIC VOID DrawRunsTo(INPUT poCanvas AS PixelCanvas, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER r.
        VAR INTEGER rowAt.
        VAR INTEGER colAt.
        IF NOT VALID-OBJECT(poCanvas) THEN UNDO, THROW NEW GridException("There is no canvas to draw on").
        IF Count > 0 AND GET-SIZE(mColour) = 0 THEN UNDO, THROW NEW GridException("This pixel stamp has been disposed of").
        DO r = 0 TO RunCount - 1:
            rowAt = GET-LONG(mRuns, r * 12 + 1).
            colAt = GET-LONG(mRuns, r * 12 + 5).
            poCanvas:PutRun(mColour, (rowAt * Width + colAt) * 4, GET-LONG(mRuns, r * 12 + 9), piX + colAt, piY + rowAt).
        END.
    END METHOD.

    /* Copies the stamp onto a canvas the quickest way for this picture: a run at a time when its runs are long (a card), a pixel at a time
       when they are short (text), by the same rule as DrawTo. Both are quick only inside a canvas batch (BeginBatch). Throws GridException for
       no canvas, or a stamp that has been disposed of. */
    METHOD PUBLIC VOID DrawFastTo(INPUT poCanvas AS PixelCanvas, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF RunCount = 0 THEN RETURN.
        IF Count >= RunCount * 6 THEN DrawRunsTo(poCanvas, piX, piY).
        ELSE DrawTo(poCanvas, piX, piY).
    END METHOD.

    /* Copies the stamp into the background of a canvas with its top left at piX, piY, so it stays there (a scorch on a land that
       scrolls). Throws GridException for no canvas, a stamp that has been disposed of, or an open batch. */
    METHOD PUBLIC VOID DrawBackTo(INPUT poCanvas AS PixelCanvas, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF NOT VALID-OBJECT(poCanvas) THEN UNDO, THROW NEW GridException("There is no canvas to draw on").
        IF Count > 0 AND GET-SIZE(mCells) = 0 THEN UNDO, THROW NEW GridException("This pixel stamp has been disposed of").
        IF Count > 0 THEN poCanvas:PutBackCells(mCells, Count, piX, piY).
    END METHOD.

    /* Tints the cells the stamp would cover, with its top left at piX, piY, piPercent percent of the way to piColour: the shadow
       of the picture, or a glow round it. Throws GridException for no canvas or a stamp that has been disposed of. */
    METHOD PUBLIC VOID TintTo(INPUT poCanvas AS PixelCanvas, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER,
                              INPUT piPercent AS INTEGER):
        IF NOT VALID-OBJECT(poCanvas) THEN UNDO, THROW NEW GridException("There is no canvas to draw on").
        IF Count > 0 AND GET-SIZE(mCells) = 0 THEN UNDO, THROW NEW GridException("This pixel stamp has been disposed of").
        IF Count > 0 THEN poCanvas:TintCells(mCells, Count, piX, piY, piColour, piPercent).
    END METHOD.

END CLASS.
