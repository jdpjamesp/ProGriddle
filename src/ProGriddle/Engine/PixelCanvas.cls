/* The picture of a pixel game, kept as three layers of one grid, one cell to a pixel:

     view   the colour of the cell, 0xRRGGBB, which is what the window shows (the view uses direct colour)
     kind   what is in the cell (the game decides): 0 for empty space, else a shield, an alien, a bomb and so on.
            Shots and bombs look at this to know what they hit, never at the colour
     back   the colour of the cell when nothing is on it: the starry sky, the ground line

   A kind is any whole number the game likes, 0 meaning empty space.
   Drawing a sprite sets view and kind for each of its cells. Erasing one puts the background colour back
   and the kind to 0, but only in the cells that are still of that kind, so something that has moved on top
   of a cell is not wiped out by the thing it covered. Cells outside the board are skipped, so a sprite can
   go half off an edge. Restore puts the whole board back to the empty sky in one block copy.

   Lines can be drawn in a batch for speed: BeginBatch copies the board into the canvas's own memory, DrawLine
   then writes straight into that, and EndBatch puts the whole board back in one block. Until EndBatch the
   board itself has not changed, and only DrawLine and Restore may be used, any other drawing is refused.

   The canvas needs an ArrayStore with exactly the layers view, kind and back. It keeps work memory for the
   block copy, which Dispose frees (a destructor does it as a safety net). It does not own the grid. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.PixelCanvas FINAL:

    &SCOPED-DEFINE KIND-NONE 0

    VAR PRIVATE ArrayStore mStore.
    VAR PRIVATE INTEGER mWidth.
    VAR PRIVATE INTEGER mHeight.
    VAR PRIVATE INTEGER mView.
    VAR PRIVATE INTEGER mKind.
    VAR PRIVATE INTEGER mBack.
    /* work memory for the block copy: the raw bytes of the store, and a layer of zeros */
    VAR PRIVATE MEMPTR mWork.
    VAR PRIVATE MEMPTR mZero.
    VAR PRIVATE MEMPTR mRow.
    /* rows of one colour across the whole board, kept for FillColour in 509 slots: a colour has the slot its number leaves over when divided by 509, and mCacheColour holds the colour plus one that a slot was made for (0 for none) */
    VAR PRIVATE MEMPTR mRowCache.
    VAR PRIVATE INTEGER[509] mCacheColour.
    /* true between BeginBatch and EndBatch, when mWork holds the picture being drawn */
    VAR PRIVATE LOGICAL mBatch.

    &SCOPED-DEFINE NOT-IN-BATCH IF mBatch THEN UNDO, THROW NEW GridException("The canvas is in a batch: only DrawLine, FillRect, Plot, PutCells and Restore work until EndBatch").

    DEFINE PUBLIC PROPERTY Width AS INTEGER NO-UNDO
        GET():
            RETURN mWidth.
        END GET.

    DEFINE PUBLIC PROPERTY Height AS INTEGER NO-UNDO
        GET():
            RETURN mHeight.
        END GET.

    /* The grid must be on an ArrayStore with the layers view, kind and back. */
    CONSTRUCTOR PUBLIC PixelCanvas(INPUT poGrid AS Grid):
        IF NOT VALID-OBJECT(poGrid) THEN UNDO, THROW NEW GridException("A canvas needs a grid").
        IF NOT TYPE-OF(poGrid:Store, ArrayStore) THEN UNDO, THROW NEW GridException("A canvas needs an ArrayStore").
        IF poGrid:Store:LayerCount <> 3 THEN UNDO, THROW NEW GridException("A canvas grid has the three layers view, kind and back").
        mStore = CAST(poGrid:Store, ArrayStore).
        mWidth = poGrid:Width.
        mHeight = poGrid:Height.
        mView = mStore:LayerIndex("view").
        mKind = mStore:LayerIndex("kind").
        mBack = mStore:LayerIndex("back").
    END CONSTRUCTOR.

    DESTRUCTOR PUBLIC PixelCanvas():
        Dispose().
    END DESTRUCTOR.

    /* Frees the work memory. Safe to call more than once. */
    METHOD PUBLIC VOID Dispose():
        SET-SIZE(mWork) = 0.
        SET-SIZE(mZero) = 0.
        SET-SIZE(mRow) = 0.
        SET-SIZE(mRowCache) = 0.
        mCacheColour = 0.
    END METHOD.

    METHOD PUBLIC LOGICAL InBounds(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        RETURN piX >= 0 AND piX < mWidth AND piY >= 0 AND piY < mHeight.
    END METHOD.

    /* What is in a cell, as the game numbers kinds. A cell outside the board is empty space, so a shot that
       leaves the board meets nothing. */
    METHOD PUBLIC INTEGER KindAt(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF NOT InBounds(piX, piY) THEN RETURN {&KIND-NONE}.
        RETURN mStore:GetCellAt(mKind, piY * mWidth + piX).
    END METHOD.

    /* The colour of a cell now, or -1 outside the board. */
    METHOD PUBLIC INTEGER ColourAt(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF NOT InBounds(piX, piY) THEN RETURN -1.
        RETURN mStore:GetCellAt(mView, piY * mWidth + piX).
    END METHOD.

    /* The colour a cell goes back to when nothing is on it, or -1 outside the board. */
    METHOD PUBLIC INTEGER BackAt(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF NOT InBounds(piX, piY) THEN RETURN -1.
        RETURN mStore:GetCellAt(mBack, piY * mWidth + piX).
    END METHOD.

    /* Sets the background colour of a cell. It shows once the cell is empty: SetBack does not change
       what is showing. A cell outside the board is ignored. */
    METHOD PUBLIC VOID SetBack(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER):
        {&NOT-IN-BATCH}
        IF InBounds(piX, piY) THEN mStore:SetCellAt(mBack, piY * mWidth + piX, piColour).
    END METHOD.

    /* Gives every row of the background its own colour, which is how a gradient sky is made. There
       must be one colour for each row of the board. It does not change what is showing: Restore does. */
    METHOD PUBLIC VOID SetBackRows(INPUT piColours AS INTEGER EXTENT):
        VAR INTEGER x.
        VAR INTEGER y.
        {&NOT-IN-BATCH}
        IF EXTENT(piColours) <> mHeight THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("The background needs one colour for each of the &1 rows, not &2", mHeight, EXTENT(piColours))).
        DO y = 0 TO mHeight - 1:
            DO x = 0 TO mWidth - 1:
                mStore:SetCellAt(mBack, y * mWidth + x, piColours[y + 1]).
            END.
        END.
    END METHOD.

    /* Puts the whole board back to its background with nothing on it: every cell shows its background
       colour and has kind 0. One block copy, so it is cheap enough to call when a screen changes. */
    METHOD PUBLIC VOID Restore():
        VAR INTEGER bytes.
        bytes = mWidth * mHeight * 4.
        IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
            SET-SIZE(mWork) = 0.
            SET-SIZE(mWork) = bytes * 3.
        END.
        IF GET-SIZE(mZero) <> bytes THEN DO:
            SET-SIZE(mZero) = 0.
            SET-SIZE(mZero) = bytes.
        END.
        IF NOT mBatch THEN mStore:CopyBytesTo(mWork).
        COPY-LOB FROM mWork STARTING AT (mBack - 1) * bytes + 1 FOR bytes TO mWork OVERLAY AT (mView - 1) * bytes + 1.
        COPY-LOB FROM mZero FOR bytes TO mWork OVERLAY AT (mKind - 1) * bytes + 1.
        IF NOT mBatch THEN mStore:CopyBytesFrom(mWork).
    END METHOD.

    /* Makes what is showing the new background: the colours of the view layer are copied into the back layer, so a
       Restore brings them back. For a picture that is built up and then stays (the settled blocks of a puzzle game),
       so it costs nothing to draw again each frame. Kinds are not part of the background. One block copy. */
    METHOD PUBLIC VOID BakeView():
        VAR INTEGER bytes.
        bytes = mWidth * mHeight * 4.
        IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
            SET-SIZE(mWork) = 0.
            SET-SIZE(mWork) = bytes * 3.
        END.
        IF NOT mBatch THEN mStore:CopyBytesTo(mWork).
        COPY-LOB FROM mWork STARTING AT (mView - 1) * bytes + 1 FOR bytes TO mWork OVERLAY AT (mBack - 1) * bytes + 1.
        IF NOT mBatch THEN mStore:CopyBytesFrom(mWork).
    END METHOD.

    /* Copies the background (the back layer) of another canvas of the same size into this one. The view is not touched
       until the next Restore. For going back to a plain background that was made once and kept. Throws GridException
       for a canvas of another size or no canvas, or while a batch is open. */
    METHOD PUBLIC VOID LoadBack(INPUT poOther AS PixelCanvas):
        VAR INTEGER bytes.
        VAR MEMPTR tmp.
        IF NOT VALID-OBJECT(poOther) THEN UNDO, THROW NEW GridException("There is no canvas to copy the background from").
        IF poOther:Width <> mWidth OR poOther:Height <> mHeight THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("A background of &1 x &2 does not fit a canvas of &3 x &4", poOther:Width, poOther:Height, mWidth, mHeight)).
        {&NOT-IN-BATCH}
        bytes = mWidth * mHeight * 4.
        DO ON ERROR UNDO, THROW:
            SET-SIZE(tmp) = bytes * 3.
            poOther:CopyAllTo(tmp).
            IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
                SET-SIZE(mWork) = 0.
                SET-SIZE(mWork) = bytes * 3.
            END.
            mStore:CopyBytesTo(mWork).
            COPY-LOB FROM tmp STARTING AT (poOther:BackLayer() - 1) * bytes + 1 FOR bytes TO mWork OVERLAY AT (mBack - 1) * bytes + 1.
            mStore:CopyBytesFrom(mWork).
            FINALLY:
                SET-SIZE(tmp) = 0.
            END FINALLY.
        END.
    END METHOD.

    /* The three layers as bytes, for LoadBack. */
    METHOD PRIVATE VOID CopyAllTo(INPUT-OUTPUT pmBytes AS MEMPTR):
        mStore:CopyBytesTo(pmBytes).
    END METHOD.

    /* The place of the back layer, for LoadBack. */
    METHOD PRIVATE INTEGER BackLayer():
        RETURN mBack.
    END METHOD.

    /* Starts a batch of lines: the board is copied into the canvas's work memory, and DrawLine writes into
       that until EndBatch. Faster than drawing a line a cell at a time through the store. Throws GridException
       if a batch is already open. */
    METHOD PUBLIC VOID BeginBatch():
        VAR INTEGER bytes.
        IF mBatch THEN UNDO, THROW NEW GridException("A batch is already open").
        bytes = mWidth * mHeight * 4.
        IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
            SET-SIZE(mWork) = 0.
            SET-SIZE(mWork) = bytes * 3.
        END.
        mStore:CopyBytesTo(mWork).
        mBatch = TRUE.
    END METHOD.

    /* Ends the batch: everything drawn in it goes onto the board in one block. Throws GridException if no
       batch is open. */
    METHOD PUBLIC VOID EndBatch():
        IF NOT mBatch THEN UNDO, THROW NEW GridException("There is no batch to end").
        mBatch = FALSE.
        mStore:CopyBytesFrom(mWork).
    END METHOD.

    /* Draws a sprite with its top left cell at piX, piY. Every cell of the sprite takes piKind and
       the colour of its tone (piColour1 for "#", 2 for "+", 3 for "*"). */
    METHOD PUBLIC VOID Draw(INPUT poSprite AS Sprite, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piKind AS INTEGER,
                            INPUT piColour1 AS INTEGER, INPUT piColour2 AS INTEGER, INPUT piColour3 AS INTEGER):
        DrawCells(poSprite, piX, piY, piKind, piColour1, piColour2, piColour3, FALSE).
    END METHOD.

    /* The same, but only in cells that are empty (kind 0), so a flash or an explosion never paints over
       a shield or an alien. */
    METHOD PUBLIC VOID DrawOnEmpty(INPUT poSprite AS Sprite, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piKind AS INTEGER,
                                   INPUT piColour1 AS INTEGER, INPUT piColour2 AS INTEGER, INPUT piColour3 AS INTEGER):
        DrawCells(poSprite, piX, piY, piKind, piColour1, piColour2, piColour3, TRUE).
    END METHOD.

    /* Takes a sprite off: each of its cells that is still of kind piKind goes back to its background
       colour and to kind 0. Cells that something else has taken over are left alone. */
    METHOD PUBLIC VOID Erase(INPUT poSprite AS Sprite, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piKind AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER idx.
        {&NOT-IN-BATCH}
        DO i = 0 TO poSprite:Count - 1:
            x = piX + poSprite:CellX(i).
            y = piY + poSprite:CellY(i).
            IF NOT InBounds(x, y) THEN NEXT.
            idx = y * mWidth + x.
            IF mStore:GetCellAt(mKind, idx) = piKind THEN DO:
                mStore:SetCellAt(mKind, idx, {&KIND-NONE}).
                mStore:SetCellAt(mView, idx, mStore:GetCellAt(mBack, idx)).
            END.
        END.
    END METHOD.

    /* Colours one cell, giving it a kind. A cell outside the board is ignored. In a batch it goes into the batch. */
    METHOD PUBLIC VOID Plot(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piKind AS INTEGER, INPUT piColour AS INTEGER):
        VAR INTEGER idx.
        IF NOT InBounds(piX, piY) THEN RETURN.
        idx = piY * mWidth + piX.
        IF mBatch THEN DO:
            PUT-LONG(mWork, (mKind - 1) * mWidth * mHeight * 4 + idx * 4 + 1) = piKind.
            PUT-LONG(mWork, (mView - 1) * mWidth * mHeight * 4 + idx * 4 + 1) = piColour.
            RETURN.
        END.
        mStore:SetCellAt(mKind, idx, piKind).
        mStore:SetCellAt(mView, idx, piColour).
    END METHOD.

    /* Draws a straight line one cell thick from one cell to another, both ends included, with an integer
       line algorithm (no blending, no anti-aliasing). The ends may be anywhere, even far off the board: the
       cells outside it are skipped. Every cell takes piKind and piColour, so piKind 0 draws a picture
       element that nothing can hit. In a batch it writes into the batch (see BeginBatch). */
    METHOD PUBLIC VOID DrawLine(INPUT piX0 AS INTEGER, INPUT piY0 AS INTEGER, INPUT piX1 AS INTEGER, INPUT piY1 AS INTEGER,
                                INPUT piKind AS INTEGER, INPUT piColour AS INTEGER):
        VAR INTEGER dx.
        VAR INTEGER dy.
        VAR INTEGER sx.
        VAR INTEGER sy.
        VAR INTEGER err.
        VAR INTEGER e2.
        VAR INTEGER idx.
        VAR INTEGER viewBase.
        VAR INTEGER kindBase.
        viewBase = (mView - 1) * mWidth * mHeight * 4 + 1.
        kindBase = (mKind - 1) * mWidth * mHeight * 4 + 1.
        dx = ABSOLUTE(piX1 - piX0).
        dy = - ABSOLUTE(piY1 - piY0).
        sx = (IF piX0 < piX1 THEN 1 ELSE -1).
        sy = (IF piY0 < piY1 THEN 1 ELSE -1).
        err = dx + dy.
        /* the usual case, a line wholly on the board in a batch: no need to look at every cell */
        IF mBatch AND piX0 >= 0 AND piX0 < mWidth AND piY0 >= 0 AND piY0 < mHeight AND
                      piX1 >= 0 AND piX1 < mWidth AND piY1 >= 0 AND piY1 < mHeight THEN DO:
            DO WHILE TRUE:
                idx = (piY0 * mWidth + piX0) * 4.
                PUT-LONG(mWork, kindBase + idx) = piKind.
                PUT-LONG(mWork, viewBase + idx) = piColour.
                IF piX0 = piX1 AND piY0 = piY1 THEN RETURN.
                e2 = 2 * err.
                IF e2 >= dy THEN DO:
                    err = err + dy.
                    piX0 = piX0 + sx.
                END.
                IF e2 <= dx THEN DO:
                    err = err + dx.
                    piY0 = piY0 + sy.
                END.
            END.
        END.
        DO WHILE TRUE:
            IF piX0 >= 0 AND piX0 < mWidth AND piY0 >= 0 AND piY0 < mHeight THEN DO:
                idx = piY0 * mWidth + piX0.
                IF mBatch THEN DO:
                    PUT-LONG(mWork, kindBase + idx * 4) = piKind.
                    PUT-LONG(mWork, viewBase + idx * 4) = piColour.
                END.
                ELSE DO:
                    mStore:SetCellAt(mKind, idx, piKind).
                    mStore:SetCellAt(mView, idx, piColour).
                END.
            END.
            IF piX0 = piX1 AND piY0 = piY1 THEN LEAVE.
            e2 = 2 * err.
            IF e2 >= dy THEN DO:
                err = err + dy.
                piX0 = piX0 + sx.
            END.
            IF e2 <= dx THEN DO:
                err = err + dx.
                piY0 = piY0 + sy.
            END.
        END.
    END METHOD.

    /* Colours a list of cells in one quick loop, which is how a TextStamp is drawn. pmCells holds piCount cells of three
       whole numbers each (4 bytes each): across and down from (piX, piY), and the colour. Only the colour of a cell is
       set, its kind stays as it was. Cells outside the board are skipped. In a batch it goes into the batch. */
    METHOD PUBLIC VOID PutCells(INPUT pmCells AS MEMPTR, INPUT piCount AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER viewBase.
        IF piCount > 0 AND GET-SIZE(pmCells) < piCount * 12 THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("&1 cells need &2 bytes, not &3", piCount, piCount * 12, GET-SIZE(pmCells))).
        viewBase = (mView - 1) * mWidth * mHeight * 4 + 1.
        DO i = 0 TO piCount - 1:
            x = piX + GET-LONG(pmCells, i * 12 + 1).
            y = piY + GET-LONG(pmCells, i * 12 + 5).
            IF x < 0 OR x >= mWidth OR y < 0 OR y >= mHeight THEN NEXT.
            IF mBatch THEN PUT-LONG(mWork, viewBase + (y * mWidth + x) * 4) = GET-LONG(pmCells, i * 12 + 9).
            ELSE mStore:SetCellAt(mView, y * mWidth + x, GET-LONG(pmCells, i * 12 + 9)).
        END.
    END METHOD.

    /* Colours one run of cells in a row in one block copy, which is how a PixelStamp is drawn quickly (DrawRunsTo): piCount colours,
       four bytes each, taken from pmColours piOffset bytes in, go onto the board from (piX, piY) to the right. Only the colour is set,
       the kind stays as it was. The part outside the board is skipped. In a batch it is one block copy, outside one it is a cell at
       a time. Throws GridException when pmColours is too short. */
    METHOD PUBLIC VOID PutRun(INPUT pmColours AS MEMPTR, INPUT piOffset AS INTEGER, INPUT piCount AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER cutOff.
        VAR INTEGER n.
        VAR INTEGER x.
        VAR INTEGER i.
        IF piCount < 1 OR piY < 0 OR piY >= mHeight THEN RETURN.
        IF GET-SIZE(pmColours) < piOffset + piCount * 4 THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("A run of &1 colours at &2 needs &3 bytes, not &4", piCount, piOffset, piOffset + piCount * 4, GET-SIZE(pmColours))).
        n = piCount.
        x = piX.
        IF x < 0 THEN ASSIGN cutOff = - x
                             n = n + x
                             x = 0.
        IF x + n > mWidth THEN n = mWidth - x.
        IF n <= 0 THEN RETURN.
        IF mBatch THEN COPY-LOB FROM pmColours STARTING AT piOffset + cutOff * 4 + 1 FOR n * 4 TO mWork OVERLAY AT (mView - 1) * mWidth * mHeight * 4 + (piY * mWidth + x) * 4 + 1.
        ELSE DO i = 0 TO n - 1:
            mStore:SetCellAt(mView, piY * mWidth + x + i, GET-LONG(pmColours, piOffset + (cutOff + i) * 4 + 1)).
        END.
    END METHOD.

    /* Puts one colour on every other cell of a rectangle, in a chessboard pattern: the cells where the column plus the row plus piPhase is even
       (piPhase 0 or 1). A half dim with no blending, for the table behind a dialog or a card that cannot be chosen. Only the colour is set, the
       kind stays as it was. The part outside the board is skipped. In a batch it works on the batch's memory, outside one a cell at a time. */
    METHOD PUBLIC VOID CheckerRect(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piWidth AS INTEGER, INPUT piHeight AS INTEGER,
                                   INPUT piColour AS INTEGER, INPUT piPhase AS INTEGER):
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER x0.
        VAR INTEGER x1.
        VAR INTEGER viewBase.
        x0 = MAXIMUM(piX, 0).
        x1 = MINIMUM(piX + piWidth - 1, mWidth - 1).
        viewBase = (mView - 1) * mWidth * mHeight * 4 + 1.
        DO y = MAXIMUM(piY, 0) TO MINIMUM(piY + piHeight - 1, mHeight - 1):
            DO x = x0 + ((x0 + y + piPhase) MODULO 2) TO x1 BY 2:
                IF mBatch THEN PUT-LONG(mWork, viewBase + (y * mWidth + x) * 4) = piColour.
                ELSE mStore:SetCellAt(mView, y * mWidth + x, piColour).
            END.
        END.
    END METHOD.

    /* Fills a rectangle with one colour and leaves the kinds alone, the quick way for the plates and panels of a screen: a row of that colour
       across the board is made once and kept (509 colours), and every row of the rectangle is one block copy of part of it (a rectangle one or
       two cells wide is written directly). Quick in a batch, a cell at a time outside one. The part outside the board is skipped. */
    METHOD PUBLIC VOID FillColour(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER, INPUT piColour AS INTEGER):
        VAR INTEGER x0 = MAXIMUM(piX, 0).
        VAR INTEGER x1 = MINIMUM(piX + piW - 1, mWidth - 1).
        VAR INTEGER y.
        VAR INTEGER i.
        VAR INTEGER slot.
        VAR INTEGER spot.
        VAR INTEGER rowBytes = mWidth * 4.
        VAR INTEGER viewBase = (mView - 1) * mWidth * mHeight * 4 + 1.
        IF x1 < x0 THEN RETURN.
        IF NOT mBatch THEN
        DO:
            DO y = MAXIMUM(piY, 0) TO MINIMUM(piY + piH - 1, mHeight - 1):
                DO i = x0 TO x1:
                    mStore:SetCellAt(mView, y * mWidth + i, piColour).
                END.
            END.
            RETURN.
        END.
        IF x1 - x0 < 2 THEN
        DO:
            DO y = MAXIMUM(piY, 0) TO MINIMUM(piY + piH - 1, mHeight - 1):
                spot = viewBase + (y * mWidth + x0) * 4.
                PUT-LONG(mWork, spot) = piColour.
                IF x1 > x0 THEN PUT-LONG(mWork, spot + 4) = piColour.
            END.
            RETURN.
        END.
        slot = piColour MODULO 509.
        IF mCacheColour[slot + 1] <> piColour + 1 THEN
        DO:
            IF GET-SIZE(mRowCache) = 0 THEN SET-SIZE(mRowCache) = 509 * rowBytes.
            DO i = 0 TO mWidth - 1:
                PUT-LONG(mRowCache, slot * rowBytes + i * 4 + 1) = piColour.
            END.
            mCacheColour[slot + 1] = piColour + 1.
        END.
        DO y = MAXIMUM(piY, 0) TO MINIMUM(piY + piH - 1, mHeight - 1):
            COPY-LOB FROM mRowCache STARTING AT slot * rowBytes + x0 * 4 + 1 FOR (x1 - x0 + 1) * 4 TO mWork OVERLAY AT viewBase + (y * mWidth + x0) * 4.
        END.
    END METHOD.

    /* Fills a rectangle with one colour and one kind, a row at a time: the first row is made once and the others are copied from it,
       so a plate of a hundred cells is far quicker than the same lines drawn one by one. The part outside the board is skipped. In a
       batch it goes into the batch. */
    METHOD PUBLIC VOID FillRect(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER,
                                INPUT piKind AS INTEGER, INPUT piColour AS INTEGER):
        VAR INTEGER x0.
        VAR INTEGER x1.
        VAR INTEGER y.
        VAR INTEGER i.
        VAR INTEGER n.
        VAR INTEGER plane.
        VAR INTEGER viewBase.
        VAR INTEGER kindBase.
        x0 = MAXIMUM(piX, 0).
        x1 = MINIMUM(piX + piW - 1, mWidth - 1).
        IF x1 < x0 THEN RETURN.
        IF NOT mBatch THEN DO:
            DO y = MAXIMUM(piY, 0) TO MINIMUM(piY + piH - 1, mHeight - 1):
                DrawLine(x0, y, x1, y, piKind, piColour).
            END.
            RETURN.
        END.
        n = x1 - x0 + 1.
        plane = mWidth * mHeight * 4.
        viewBase = (mView - 1) * plane + 1.
        kindBase = (mKind - 1) * plane + 1.
        IF n = 1 THEN DO:
            DO y = MAXIMUM(piY, 0) TO MINIMUM(piY + piH - 1, mHeight - 1):
                PUT-LONG(mWork, kindBase + (y * mWidth + x0) * 4) = piKind.
                PUT-LONG(mWork, viewBase + (y * mWidth + x0) * 4) = piColour.
            END.
            RETURN.
        END.
        IF GET-SIZE(mRow) < n * 4 THEN DO:
            SET-SIZE(mRow) = 0.
            SET-SIZE(mRow) = mWidth * 4.
        END.
        DO i = 0 TO n - 1:
            PUT-LONG(mRow, i * 4 + 1) = piColour.
        END.
        DO y = MAXIMUM(piY, 0) TO MINIMUM(piY + piH - 1, mHeight - 1):
            COPY-LOB FROM mRow FOR n * 4 TO mWork OVERLAY AT viewBase + (y * mWidth + x0) * 4.
        END.
        DO i = 0 TO n - 1:
            PUT-LONG(mRow, i * 4 + 1) = piKind.
        END.
        DO y = MAXIMUM(piY, 0) TO MINIMUM(piY + piH - 1, mHeight - 1):
            COPY-LOB FROM mRow FOR n * 4 TO mWork OVERLAY AT kindBase + (y * mWidth + x0) * 4.
        END.
    END METHOD.

    /* Moves the colours of a rectangle of the picture (the view layer) by piDx across and piDy down, for shaking the picture. What the
       rectangle covered at its new place is replaced, and the cells it leaves are left as they were. Parts that would go off the board are
       dropped. Kinds do not move. Throws GridException while a batch is open. */
    METHOD PUBLIC VOID ShiftView(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER,
                                 INPUT piDx AS INTEGER, INPUT piDy AS INTEGER):
        VAR INTEGER bytes.
        VAR INTEGER viewBase.
        VAR MEMPTR tmp.
        VAR INTEGER r.
        VAR INTEGER yy.
        VAR INTEGER lo.
        VAR INTEGER hi.
        {&NOT-IN-BATCH}
        piX = MAXIMUM(piX, 0).
        piY = MAXIMUM(piY, 0).
        piW = MINIMUM(piW, mWidth - piX).
        piH = MINIMUM(piH, mHeight - piY).
        IF piW < 1 OR piH < 1 OR (piDx = 0 AND piDy = 0) THEN RETURN.
        bytes = mWidth * mHeight * 4.
        IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
            SET-SIZE(mWork) = 0.
            SET-SIZE(mWork) = bytes * 3.
        END.
        viewBase = (mView - 1) * bytes + 1.
        mStore:CopyBytesTo(mWork).
        DO ON ERROR UNDO, THROW:
            SET-SIZE(tmp) = piW * piH * 4.
            DO r = 0 TO piH - 1:
                COPY-LOB FROM mWork STARTING AT viewBase + ((piY + r) * mWidth + piX) * 4 FOR piW * 4 TO tmp OVERLAY AT r * piW * 4 + 1.
            END.
            lo = MAXIMUM(0, piX + piDx).
            hi = MINIMUM(mWidth - 1, piX + piDx + piW - 1).
            IF lo <= hi THEN DO r = 0 TO piH - 1:
                yy = piY + r + piDy.
                IF yy < 0 OR yy >= mHeight THEN NEXT.
                COPY-LOB FROM tmp STARTING AT r * piW * 4 + (lo - (piX + piDx)) * 4 + 1 FOR (hi - lo + 1) * 4
                         TO mWork OVERLAY AT viewBase + (yy * mWidth + lo) * 4.
            END.
            mStore:CopyBytesFrom(mWork).
            FINALLY:
                SET-SIZE(tmp) = 0.
            END FINALLY.
        END.
    END METHOD.

    /* Puts one cell back to empty space: its background colour and kind 0. */
    METHOD PUBLIC VOID Unplot(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER idx.
        {&NOT-IN-BATCH}
        IF NOT InBounds(piX, piY) THEN RETURN.
        idx = piY * mWidth + piX.
        mStore:SetCellAt(mKind, idx, {&KIND-NONE}).
        mStore:SetCellAt(mView, idx, mStore:GetCellAt(mBack, idx)).
    END METHOD.

    /* Puts a rectangle of cells back to empty space. The part outside the board is ignored. */
    METHOD PUBLIC VOID ClearRect(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piWidth AS INTEGER, INPUT piHeight AS INTEGER):
        VAR INTEGER x.
        VAR INTEGER y.
        {&NOT-IN-BATCH}
        DO y = MAXIMUM(0, piY) TO MINIMUM(mHeight - 1, piY + piHeight - 1):
            DO x = MAXIMUM(0, piX) TO MINIMUM(mWidth - 1, piX + piWidth - 1):
                Unplot(x, y).
            END.
        END.
    END METHOD.

    /* Shows the background of a cell, but only when nothing is on it: for a star that has moved on, or
       a background colour that has changed under a picture. A cell outside the board is ignored. */
    METHOD PUBLIC VOID ShowBack(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER idx.
        {&NOT-IN-BATCH}
        IF NOT InBounds(piX, piY) THEN RETURN.
        idx = piY * mWidth + piX.
        IF mStore:GetCellAt(mKind, idx) = {&KIND-NONE} THEN mStore:SetCellAt(mView, idx, mStore:GetCellAt(mBack, idx)).
    END METHOD.

    /* Dims what is showing: every cell's colour is multiplied by piPercent percent (45 leaves a little under half
       the brightness). The kinds and the background are not touched, so Restore undoes it. It visits the whole
       board once, so call it once for a screen, such as a pause, not every frame. */
    METHOD PUBLIC VOID Dim(INPUT piPercent AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER colour.
        VAR INTEGER lastIn = ?.
        VAR INTEGER lastOut.
        {&NOT-IN-BATCH}
        DO i = 0 TO mWidth * mHeight - 1:
            colour = mStore:GetCellAt(mView, i).
            IF colour <> lastIn THEN DO:
                lastIn = colour.
                lastOut = ColourMath:Scale(colour, piPercent).
            END.
            mStore:SetCellAt(mView, i, lastOut).
        END.
    END METHOD.

    /* Dims one rectangle of what is showing, the way a pause dims a well: every colour in it moves piPercent percent of the way
       to piToColour (55 with a near black leaves 45 percent of the colour). The part of the rectangle that is off the
       board is skipped, and the kinds and the background are not touched, so Restore undoes it. In a batch it goes into the batch.
       Outside a batch it copies the board out and back, so a screen is dimmed with one call and not a row at a time. */
    METHOD PUBLIC VOID DimRect(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piWidth AS INTEGER, INPUT piHeight AS INTEGER,
                               INPUT piPercent AS INTEGER, INPUT piToColour AS INTEGER):
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER idx.
        VAR INTEGER colour.
        VAR INTEGER k.
        VAR INTEGER[61] cacheIn.
        VAR INTEGER[61] cacheOut.
        VAR INTEGER bytes.
        VAR INTEGER base.
        VAR INTEGER x0.
        VAR INTEGER x1.
        x0 = MAXIMUM(0, piX).
        x1 = MINIMUM(mWidth - 1, piX + piWidth - 1).
        IF x0 > x1 OR MAXIMUM(0, piY) > MINIMUM(mHeight - 1, piY + piHeight - 1) THEN RETURN.
        /* the board is copied out once (unless a batch has it out already), worked on as memory, which is much quicker than a cell at a
           time through the store, and copied back */
        bytes = mWidth * mHeight * 4.
        IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
            SET-SIZE(mWork) = 0.
            SET-SIZE(mWork) = bytes * 3.
        END.
        base = (mView - 1) * bytes + 1.
        IF NOT mBatch THEN mStore:CopyBytesTo(mWork).
        DO y = MAXIMUM(0, piY) TO MINIMUM(mHeight - 1, piY + piHeight - 1):
            DO x = x0 TO x1:
                idx = base + (y * mWidth + x) * 4.
                colour = GET-LONG(mWork, idx).
                k = colour MODULO 61 + 1.
                IF cacheIn[k] <> colour + 1 THEN DO:
                    cacheIn[k] = colour + 1.
                    cacheOut[k] = ColourMath:Mix(colour, piToColour, piPercent, 100).
                END.
                PUT-LONG(mWork, idx) = cacheOut[k].
            END.
        END.
        IF NOT mBatch THEN mStore:CopyBytesFrom(mWork).
    END METHOD.

    /* Moves the rows of the background (the back layer) from piY down for piHeight rows by piRows rows, the way a scrolling land
       moves down a screen. The rows that go off the bottom of the range are lost and the top piRows rows of the range are left as
       they were: the caller writes them with PutBackRow. One block copy. What is showing is not changed (Restore does that).
       Throws GridException while a batch is open, for a range outside the board or for piRows under 1. */
    METHOD PUBLIC VOID ScrollBackDown(INPUT piY AS INTEGER, INPUT piHeight AS INTEGER, INPUT piRows AS INTEGER):
        VAR INTEGER bytes.
        VAR INTEGER rowBytes.
        VAR INTEGER backBase.
        VAR INTEGER keep.
        VAR MEMPTR tmp.
        {&NOT-IN-BATCH}
        IF piY = ? OR piHeight = ? OR piRows = ? OR piRows < 1 OR piY < 0 OR piHeight < 1 OR piY + piHeight > mHeight THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("Cannot scroll rows &1 for &2 down by &3 on a board &4 high", piY, piHeight, piRows, mHeight)).
        IF piRows >= piHeight THEN RETURN.
        bytes = mWidth * mHeight * 4.
        rowBytes = mWidth * 4.
        keep = (piHeight - piRows) * rowBytes.
        IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
            SET-SIZE(mWork) = 0.
            SET-SIZE(mWork) = bytes * 3.
        END.
        backBase = (mBack - 1) * bytes + 1.
        mStore:CopyBytesTo(mWork).
        DO ON ERROR UNDO, THROW:
            SET-SIZE(tmp) = keep.
            COPY-LOB FROM mWork STARTING AT backBase + piY * rowBytes FOR keep TO tmp OVERLAY AT 1.
            COPY-LOB FROM tmp FOR keep TO mWork OVERLAY AT backBase + (piY + piRows) * rowBytes.
            mStore:CopyBytesFrom(mWork).
            FINALLY:
                SET-SIZE(tmp) = 0.
            END FINALLY.
        END.
    END METHOD.

    /* Writes one row of the background: pmColours holds one whole number (4 bytes) for each cell of the row, left to right. What is
       showing is not changed (Restore does that). Throws GridException while a batch is open, for a row off the board or for too
       few colours. */
    METHOD PUBLIC VOID PutBackRow(INPUT piY AS INTEGER, INPUT pmColours AS MEMPTR):
        VAR INTEGER bytes.
        {&NOT-IN-BATCH}
        IF piY = ? OR piY < 0 OR piY >= mHeight THEN UNDO, THROW NEW GridException("There is no row " + STRING(piY) + " to write").
        IF GET-SIZE(pmColours) < mWidth * 4 THEN UNDO, THROW NEW GridException(SUBSTITUTE("A row of &1 cells needs &2 bytes, not &3", mWidth, mWidth * 4, GET-SIZE(pmColours))).
        bytes = mWidth * mHeight * 4.
        IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
            SET-SIZE(mWork) = 0.
            SET-SIZE(mWork) = bytes * 3.
        END.
        mStore:CopyBytesTo(mWork).
        COPY-LOB FROM pmColours FOR mWidth * 4 TO mWork OVERLAY AT (mBack - 1) * bytes + piY * mWidth * 4 + 1.
        mStore:CopyBytesFrom(mWork).
    END METHOD.

    /* Writes a block of rows of the background from piY: pmColours holds the colours of whole rows (4 bytes a cell, left to right,
       row after row), as many rows as it holds. One block copy, for building a whole ground at once. What is showing is not changed
       (Restore does that). Throws GridException while a batch is open, for rows off the board or a block that is not whole rows. */
    METHOD PUBLIC VOID PutBackRows(INPUT piY AS INTEGER, INPUT pmColours AS MEMPTR):
        VAR INTEGER bytes.
        VAR INTEGER rows.
        {&NOT-IN-BATCH}
        IF GET-SIZE(pmColours) < mWidth * 4 OR GET-SIZE(pmColours) MODULO (mWidth * 4) <> 0 THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("A block of rows of &1 cells needs a whole number of rows of &2 bytes, not &3 bytes", mWidth, mWidth * 4, GET-SIZE(pmColours))).
        rows = INTEGER(GET-SIZE(pmColours) / (mWidth * 4)).
        IF piY = ? OR piY < 0 OR piY + rows > mHeight THEN UNDO, THROW NEW GridException(SUBSTITUTE("&1 rows from &2 do not fit a board &3 high", rows, piY, mHeight)).
        bytes = mWidth * mHeight * 4.
        IF GET-SIZE(mWork) <> bytes * 3 THEN DO:
            SET-SIZE(mWork) = 0.
            SET-SIZE(mWork) = bytes * 3.
        END.
        mStore:CopyBytesTo(mWork).
        COPY-LOB FROM pmColours FOR rows * mWidth * 4 TO mWork OVERLAY AT (mBack - 1) * bytes + piY * mWidth * 4 + 1.
        mStore:CopyBytesFrom(mWork).
    END METHOD.

    /* The same as PutCells, but the colours go into the background, so they stay (and scroll with ScrollBackDown) until the
       background is written over. What is showing is not changed (Restore does that). Throws GridException while a batch is open. */
    METHOD PUBLIC VOID PutBackCells(INPUT pmCells AS MEMPTR, INPUT piCount AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER x.
        VAR INTEGER y.
        {&NOT-IN-BATCH}
        IF piCount > 0 AND GET-SIZE(pmCells) < piCount * 12 THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("&1 cells need &2 bytes, not &3", piCount, piCount * 12, GET-SIZE(pmCells))).
        DO i = 0 TO piCount - 1:
            x = piX + GET-LONG(pmCells, i * 12 + 1).
            y = piY + GET-LONG(pmCells, i * 12 + 5).
            IF x < 0 OR x >= mWidth OR y < 0 OR y >= mHeight THEN NEXT.
            mStore:SetCellAt(mBack, y * mWidth + x, GET-LONG(pmCells, i * 12 + 9)).
        END.
    END METHOD.

    /* Tints a list of cells, in the form PutCells reads (only their places are used): each cell showing goes piPercent percent of the
       way to piColour, which is how a shadow or a haze is made. In a batch it goes into the batch. Cells outside the board are
       skipped. Throws GridException for a percent outside 0 to 100. */
    METHOD PUBLIC VOID TintCells(INPUT pmCells AS MEMPTR, INPUT piCount AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER,
                                 INPUT piColour AS INTEGER, INPUT piPercent AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER idx.
        VAR INTEGER viewBase.
        VAR INTEGER colour.
        VAR INTEGER k.
        VAR INTEGER[61] cacheIn.
        VAR INTEGER[61] cacheOut.
        IF piPercent = ? OR piPercent < 0 OR piPercent > 100 THEN UNDO, THROW NEW GridException("A tint is 0 to 100 percent, not " + STRING(piPercent)).
        IF piCount > 0 AND GET-SIZE(pmCells) < piCount * 12 THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("&1 cells need &2 bytes, not &3", piCount, piCount * 12, GET-SIZE(pmCells))).
        viewBase = (mView - 1) * mWidth * mHeight * 4 + 1.
        DO i = 0 TO piCount - 1:
            x = piX + GET-LONG(pmCells, i * 12 + 1).
            y = piY + GET-LONG(pmCells, i * 12 + 5).
            IF x < 0 OR x >= mWidth OR y < 0 OR y >= mHeight THEN NEXT.
            idx = y * mWidth + x.
            colour = (IF mBatch THEN GET-LONG(mWork, viewBase + idx * 4) ELSE mStore:GetCellAt(mView, idx)).
            k = colour MODULO 61 + 1.
            IF cacheIn[k] <> colour + 1 THEN DO:
                cacheIn[k] = colour + 1.
                cacheOut[k] = ColourMath:Mix(colour, piColour, piPercent, 100).
            END.
            IF mBatch THEN PUT-LONG(mWork, viewBase + idx * 4) = cacheOut[k].
            ELSE mStore:SetCellAt(mView, idx, cacheOut[k]).
        END.
    END METHOD.

    /* Counts the cells of one kind on the board. */
    METHOD PUBLIC INTEGER CountKind(INPUT piKind AS INTEGER):
        RETURN mStore:CountOf(mKind, piKind).
    END METHOD.

    /* Writes text in the pixel font with its top left cell at piX, piY, in one colour. The cells keep
       kind 0 and are taken off again with ClearRect, so the score can be written again in the same
       place. Characters off the board are skipped. */
    METHOD PUBLIC VOID DrawText(INPUT pcText AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER):
        VAR INTEGER c.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR CHARACTER glyph.
        VAR CHARACTER bitRow.
        VAR INTEGER startX.
        {&NOT-IN-BATCH}
        IF pcText = ? OR pcText = "" THEN RETURN.
        DO c = 1 TO LENGTH(pcText):
            glyph = PixelFont:Glyph(SUBSTRING(pcText, c, 1)).
            startX = piX + (c - 1) * (PixelFont:GlyphWidth() + PixelFont:Gap()).
            DO y = 0 TO PixelFont:GlyphHeight() - 1:
                bitRow = ENTRY(y + 1, glyph, "/").
                DO x = 0 TO PixelFont:GlyphWidth() - 1:
                    IF SUBSTRING(bitRow, x + 1, 1) = "#" AND InBounds(startX + x, piY + y) THEN
                        mStore:SetCellAt(mView, (piY + y) * mWidth + startX + x, piColour).
                END.
            END.
        END.
    END METHOD.

    /* The width in cells of text drawn at a scale: each cell of a glyph becomes piScale by piScale cells. */
    METHOD PUBLIC STATIC INTEGER ScaledWidth(INPUT pcText AS CHARACTER, INPUT piScale AS INTEGER):
        RETURN PixelFont:WidthOf(pcText) * MAXIMUM(1, piScale).
    END METHOD.

    /* Writes big text: each cell of the font becomes a block of piScale by piScale cells, and the colour goes
       from piTop on the top row of the letters to piBottom on the bottom row, in even steps, for a shaded
       title. Kind 0, like DrawText. */
    METHOD PUBLIC VOID DrawTextScaled(INPUT pcText AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER,
                                      INPUT piTop AS INTEGER, INPUT piBottom AS INTEGER, INPUT piScale AS INTEGER):
        VAR INTEGER c.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER dx.
        VAR INTEGER dy.
        VAR CHARACTER glyph.
        VAR CHARACTER bitRow.
        VAR INTEGER startX.
        VAR INTEGER colour.
        {&NOT-IN-BATCH}
        IF pcText = ? OR pcText = "" THEN RETURN.
        piScale = MAXIMUM(1, piScale).
        DO c = 1 TO LENGTH(pcText):
            glyph = PixelFont:Glyph(SUBSTRING(pcText, c, 1)).
            startX = piX + (c - 1) * (PixelFont:GlyphWidth() + PixelFont:Gap()) * piScale.
            DO y = 0 TO PixelFont:GlyphHeight() - 1:
                bitRow = ENTRY(y + 1, glyph, "/").
                colour = ColourMath:Mix(piTop, piBottom, y, PixelFont:GlyphHeight() - 1).
                DO x = 0 TO PixelFont:GlyphWidth() - 1:
                    IF SUBSTRING(bitRow, x + 1, 1) <> "#" THEN NEXT.
                    DO dy = 0 TO piScale - 1:
                        DO dx = 0 TO piScale - 1:
                            IF InBounds(startX + x * piScale + dx, piY + y * piScale + dy) THEN
                                mStore:SetCellAt(mView, (piY + y * piScale + dy) * mWidth + startX + x * piScale + dx, colour).
                        END.
                    END.
                END.
            END.
        END.
    END METHOD.

    /* Writes text over a picture that may have things in it: each cell of the font becomes piScale by piScale
       cells, shaded from piTop on the top row to piBottom on the bottom row, and a one cell edge of piEdge
       goes round the letters (piEdge below 0 for none) so they stay readable. Only cells with nothing in them
       (kind 0) are touched, so an invader or a shield in front of the text stays whole, and ShowBackRect takes the
       text off again without disturbing them. */
    METHOD PUBLIC VOID DrawOverlay(INPUT pcText AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER,
                                   INPUT piTop AS INTEGER, INPUT piBottom AS INTEGER, INPUT piScale AS INTEGER, INPUT piEdge AS INTEGER):
        VAR INTEGER pass.
        VAR INTEGER c.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER dx.
        VAR INTEGER dy.
        VAR INTEGER ex.
        VAR INTEGER ey.
        VAR CHARACTER glyph.
        VAR CHARACTER bitRow.
        VAR INTEGER startX.
        VAR INTEGER colour.
        {&NOT-IN-BATCH}
        IF pcText = ? OR pcText = "" THEN RETURN.
        piScale = MAXIMUM(1, piScale).
        DO pass = (IF piEdge < 0 THEN 2 ELSE 1) TO 2:
            DO c = 1 TO LENGTH(pcText):
                glyph = PixelFont:Glyph(SUBSTRING(pcText, c, 1)).
                startX = piX + (c - 1) * (PixelFont:GlyphWidth() + PixelFont:Gap()) * piScale.
                DO y = 0 TO PixelFont:GlyphHeight() - 1:
                    bitRow = ENTRY(y + 1, glyph, "/").
                    colour = ColourMath:Mix(piTop, piBottom, y, PixelFont:GlyphHeight() - 1).
                    DO x = 0 TO PixelFont:GlyphWidth() - 1:
                        IF SUBSTRING(bitRow, x + 1, 1) <> "#" THEN NEXT.
                        DO dy = 0 TO piScale - 1:
                            DO dx = 0 TO piScale - 1:
                                IF pass = 2 THEN PlotIfEmpty(startX + x * piScale + dx, piY + y * piScale + dy, colour).
                                ELSE DO ex = -1 TO 1:
                                    DO ey = -1 TO 1:
                                        PlotIfEmpty(startX + x * piScale + dx + ex, piY + y * piScale + dy + ey, piEdge).
                                    END.
                                END.
                            END.
                        END.
                    END.
                END.
            END.
        END.
    END METHOD.

    /* Shows the background in every empty cell (kind 0) of a rectangle and leaves the rest alone: it takes
       DrawOverlay text off a picture. The part outside the board is ignored. */
    METHOD PUBLIC VOID ShowBackRect(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piWidth AS INTEGER, INPUT piHeight AS INTEGER):
        VAR INTEGER x.
        VAR INTEGER y.
        {&NOT-IN-BATCH}
        DO y = MAXIMUM(0, piY) TO MINIMUM(mHeight - 1, piY + piHeight - 1):
            DO x = MAXIMUM(0, piX) TO MINIMUM(mWidth - 1, piX + piWidth - 1):
                ShowBack(x, y).
            END.
        END.
    END METHOD.

    METHOD PRIVATE VOID PlotIfEmpty(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piColour AS INTEGER):
        VAR INTEGER idx.
        IF NOT InBounds(piX, piY) THEN RETURN.
        idx = piY * mWidth + piX.
        IF mStore:GetCellAt(mKind, idx) = {&KIND-NONE} THEN mStore:SetCellAt(mView, idx, piColour).
    END METHOD.

    METHOD PRIVATE VOID DrawCells(INPUT poSprite AS Sprite, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piKind AS INTEGER,
                                  INPUT piColour1 AS INTEGER, INPUT piColour2 AS INTEGER, INPUT piColour3 AS INTEGER,
                                  INPUT plOnlyEmpty AS LOGICAL):
        VAR INTEGER i.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER idx.
        VAR INTEGER tone.
        {&NOT-IN-BATCH}
        DO i = 0 TO poSprite:Count - 1:
            x = piX + poSprite:CellX(i).
            y = piY + poSprite:CellY(i).
            IF NOT InBounds(x, y) THEN NEXT.
            idx = y * mWidth + x.
            IF plOnlyEmpty AND mStore:GetCellAt(mKind, idx) <> {&KIND-NONE} THEN NEXT.
            tone = poSprite:CellTone(i).
            mStore:SetCellAt(mKind, idx, piKind).
            mStore:SetCellAt(mView, idx, (IF tone = 1 THEN piColour1 ELSE IF tone = 2 THEN piColour2 ELSE piColour3)).
        END.
    END METHOD.

END CLASS.
