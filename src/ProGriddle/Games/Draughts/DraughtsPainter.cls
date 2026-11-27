/* Draws draughts in a modern flat look on a pixel canvas of its own and hands the canvas to the window's
   renderer, so the game's own grid (with its piece and view layers and its tests) is left as it is. It reads a
   DraughtsGame and never changes it.

   The picture is 320 x 346 pixels (see DraughtsLayout): a calm page, the board of 8 x 8 squares in cool light
   and dark tones, and a footer with the computer's level as a bar. The static part (the page and the squares) is
   drawn once and kept as the canvas background. Each frame puts back that background, draws every dark square
   that is not plain (the squares of the last move, the picked piece's square, the targets) and every piece as
   one stamp from DraughtsArt, and then writes the small square numbers on empty squares (so a move such as
   11-15 can be found), the footer, and, when the game is over, a dimmed board with the result over it.

   What the game's view layer says is used for the picked piece, the targets and the trail of a jump half made.
   The squares of the last move are taken from the game's LastMove. The painter owns stamps and a canvas: the
   owner calls Dispose (a destructor does it as a safety net). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsPainter FINAL IMPLEMENTS IGridRenderer:

    VAR PRIVATE IGridRenderer mInner.
    VAR PRIVATE DraughtsGame mGame.
    VAR PRIVATE IPlayerModel mModel.
    VAR PRIVATE Grid mGrid.
    VAR PRIVATE PixelCanvas mCanvas.
    /* the pieces on each of the three square colours, made when first needed: (piece - 1) * 6 + backdrop * 2 + lifted + 1,
       where the backdrop is 0 plain, 1 last move, 2 picked */
    VAR PRIVATE PixelStamp[24] mPiece.
    VAR PRIVATE PixelStamp mDot.
    VAR PRIVATE LOGICAL mDisposed.

    /* The canvas the picture is drawn on, and the grid it is on (what the window's renderer is given). */
    DEFINE PUBLIC PROPERTY Canvas AS PixelCanvas NO-UNDO
        GET():
            RETURN mCanvas.
        END GET.

    DEFINE PUBLIC PROPERTY CanvasGrid AS Grid NO-UNDO
        GET():
            RETURN mGrid.
        END GET.

    CONSTRUCTOR PUBLIC DraughtsPainter(INPUT poInner AS IGridRenderer, INPUT poGame AS DraughtsGame, INPUT poModel AS IPlayerModel):
        IF NOT VALID-OBJECT(poInner) THEN UNDO, THROW NEW GridException("A draughts painter needs a renderer to hand the picture to").
        IF NOT VALID-OBJECT(poGame) THEN UNDO, THROW NEW GridException("A draughts painter needs a game").
        IF NOT VALID-OBJECT(poModel) THEN UNDO, THROW NEW GridException("A draughts painter needs a player model").
        mInner = poInner.
        mGame = poGame.
        mModel = poModel.
        mGrid = NEW Grid(NEW ArrayStore(DraughtsLayout:CanvasWidth(), DraughtsLayout:CanvasHeight(), "view,kind,back")).
        mCanvas = NEW PixelCanvas(mGrid).
        BuildBackground().
    END CONSTRUCTOR.

    DESTRUCTOR PUBLIC DraughtsPainter():
        Dispose().
    END DESTRUCTOR.

    /* Draws the game on the canvas and gives the canvas to the window's renderer. Throws GridException for
       a game that is not a draughts game. */
    METHOD PUBLIC VOID Render(INPUT poGrid AS Grid, INPUT poGame AS IGame):
        VAR INTEGER sq.
        VAR INTEGER cell.
        VAR INTEGER code.
        VAR INTEGER piece.
        VAR INTEGER backdrop.
        VAR INTEGER picked.
        VAR INTEGER px.
        VAR INTEGER py.
        VAR CHARACTER lastSquares.
        VAR CHARACTER digits.
        IF NOT VALID-OBJECT(poGame) OR NOT TYPE-OF(poGame, DraughtsGame) THEN UNDO, THROW NEW GridException("A draughts painter draws a draughts game").
        lastSquares = REPLACE(REPLACE(mGame:LastMove, "x", ","), "-", ",").
        mCanvas:Restore().
        mCanvas:BeginBatch().
        DO sq = 1 TO 32:
            cell = mGame:CellOfSquare(sq).
            code = mGame:Grid:Store:GetCellAt(2, cell).
            piece = mGame:Grid:Store:GetCellAt(1, cell).
            px = DraughtsLayout:BoardLeft() + mGame:Grid:XOf(cell) * DraughtsLayout:Tile().
            py = DraughtsLayout:BoardTop() + mGame:Grid:YOf(cell) * DraughtsLayout:Tile().
            picked = (IF code >= INTEGER(DraughtsViewCode:PickedBlackMan) THEN 1 ELSE 0).
            backdrop = (IF picked = 1 THEN 2 ELSE IF LOOKUP(STRING(sq), lastSquares) > 0 OR code = INTEGER(DraughtsViewCode:Trail) THEN 1 ELSE 0).
            IF piece > 0 THEN PieceStamp(piece, backdrop, picked):DrawTo(mCanvas, px, py).
            ELSE IF code = INTEGER(DraughtsViewCode:Target) THEN DotStamp():DrawTo(mCanvas, px, py).
            ELSE IF backdrop = 1 THEN mCanvas:FillRect(px, py, DraughtsLayout:Tile(), DraughtsLayout:Tile(), 0, BackdropColour(1)).
        END.
        mCanvas:EndBatch().
        /* the small numbers of the empty squares, then the footer: text cannot be drawn in a batch */
        DO sq = 1 TO 32:
            cell = mGame:Grid:Store:GetCellAt(1, mGame:CellOfSquare(sq)).
            IF cell <> 0 THEN NEXT.
            cell = mGame:CellOfSquare(sq).
            mCanvas:DrawText(STRING(sq), DraughtsLayout:BoardLeft() + mGame:Grid:XOf(cell) * DraughtsLayout:Tile() + 3,
                             DraughtsLayout:BoardTop() + mGame:Grid:YOf(cell) * DraughtsLayout:Tile() + 3,
                             (IF LOOKUP(STRING(sq), lastSquares) > 0 THEN DraughtsLook:Colour(DraughtsTint:Ink) ELSE DraughtsLook:Colour(DraughtsTint:Digits))).
        END.
        DrawFooter().
        IF mGame:IsOver THEN DrawResult().
        mInner:Render(mGrid, poGame).
    END METHOD.

    /* Frees the canvas and the stamps. Safe to call more than once. */
    METHOD PUBLIC VOID Dispose():
        VAR INTEGER i.
        IF mDisposed THEN RETURN.
        mDisposed = TRUE.
        DO i = 1 TO EXTENT(mPiece):
            IF VALID-OBJECT(mPiece[i]) THEN mPiece[i]:Dispose().
            mPiece[i] = ?.
        END.
        IF VALID-OBJECT(mDot) THEN mDot:Dispose().
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
        mDot = ?.
        mCanvas = ?.
        mGrid = ?.
    END METHOD.

    /* The colour of a square of the kinds that vary: 0 plain dark, 1 last move, 2 picked. */
    METHOD PUBLIC STATIC INTEGER BackdropColour(INPUT piBackdrop AS INTEGER):
        CASE piBackdrop:
            WHEN 0 THEN RETURN DraughtsLook:Colour(DraughtsTint:DarkSquare).
            WHEN 1 THEN RETURN DraughtsLook:Colour(DraughtsTint:LastSquare).
            WHEN 2 THEN RETURN DraughtsLook:Colour(DraughtsTint:PickedSquare).
            OTHERWISE UNDO, THROW NEW GridException("There is no square colour " + STRING(piBackdrop)).
        END CASE.
    END METHOD.

    METHOD PRIVATE PixelStamp PieceStamp(INPUT piPiece AS INTEGER, INPUT piBackdrop AS INTEGER, INPUT piLifted AS INTEGER):
        VAR INTEGER slot = (piPiece - 1) * 6 + piBackdrop * 2 + piLifted + 1.
        IF NOT VALID-OBJECT(mPiece[slot]) THEN mPiece[slot] = DraughtsArt:Piece(piPiece, BackdropColour(piBackdrop), piLifted = 1).
        RETURN mPiece[slot].
    END METHOD.

    METHOD PRIVATE PixelStamp DotStamp():
        IF NOT VALID-OBJECT(mDot) THEN mDot = DraughtsArt:Dot(BackdropColour(0)).
        RETURN mDot.
    END METHOD.

    /* The page, a thin edge round the board and the 64 squares, drawn once and kept as the background. */
    METHOD PRIVATE VOID BuildBackground():
        VAR INTEGER sq.
        VAR INTEGER rowNo.
        VAR INTEGER colNo.
        mCanvas:BeginBatch().
        mCanvas:FillRect(0, 0, DraughtsLayout:CanvasWidth(), DraughtsLayout:CanvasHeight(), 0, DraughtsLook:Colour(DraughtsTint:Page)).
        mCanvas:FillRect(DraughtsLayout:BoardLeft() - 3, DraughtsLayout:BoardTop() - 3, DraughtsLayout:BoardSize() + 6, DraughtsLayout:BoardSize() + 6,
                         0, DraughtsLook:Colour(DraughtsTint:Edge)).
        mCanvas:FillRect(DraughtsLayout:BoardLeft(), DraughtsLayout:BoardTop(), DraughtsLayout:BoardSize(), DraughtsLayout:BoardSize(),
                         0, DraughtsLook:Colour(DraughtsTint:LightSquare)).
        DO rowNo = 0 TO 7:
            DO colNo = 0 TO 7:
                IF (rowNo + colNo) MODULO 2 = 1 THEN
                    mCanvas:FillRect(DraughtsLayout:BoardLeft() + colNo * DraughtsLayout:Tile(), DraughtsLayout:BoardTop() + rowNo * DraughtsLayout:Tile(),
                                     DraughtsLayout:Tile(), DraughtsLayout:Tile(), 0, DraughtsLook:Colour(DraughtsTint:DarkSquare)).
            END.
        END.
        mCanvas:EndBatch().
        mCanvas:BakeView().
    END METHOD.

    /* Who you are on the left and the computer's level on the right, with a bar under them. */
    METHOD PRIVATE VOID DrawFooter():
        VAR CHARACTER mine = (IF mGame:PlayerSide = 1 THEN "YOU PLAY BLACK" ELSE "YOU PLAY WHITE").
        VAR CHARACTER theirs = "COMPUTER LEVEL " + STRING(mModel:Level).
        VAR INTEGER barTop = DraughtsLayout:FooterTop() + 14.
        VAR INTEGER barWidth = DraughtsLayout:BoardSize().
        VAR INTEGER filled = INTEGER(TRUNCATE(barWidth * MAXIMUM(0, MINIMUM(100, mModel:Level)) / 100, 0)).
        mCanvas:DrawText(mine, DraughtsLayout:BoardLeft(), DraughtsLayout:FooterTop(), DraughtsLook:Colour(DraughtsTint:InkDim)).
        mCanvas:DrawText(theirs, DraughtsLayout:BoardLeft() + barWidth - PixelFont:WidthOf(theirs), DraughtsLayout:FooterTop(), DraughtsLook:Colour(DraughtsTint:Ink)).
        mCanvas:FillRect(DraughtsLayout:BoardLeft(), barTop, barWidth, 6, 0, DraughtsLook:Colour(DraughtsTint:BarTrack)).
        IF filled > 0 THEN mCanvas:FillRect(DraughtsLayout:BoardLeft(), barTop, filled, 6, 0, DraughtsLook:Colour(DraughtsTint:BarFill)).
    END METHOD.

    /* The board dimmed, and the result on a plate across the middle. */
    METHOD PRIVATE VOID DrawResult():
        VAR CHARACTER words = (IF mGame:IsWon THEN "YOU WIN" ELSE IF mGame:IsLost THEN "YOU LOSE" ELSE "DRAW").
        VAR INTEGER plateWidth = PixelCanvas:ScaledWidth(words, 3) + 40.
        VAR INTEGER plateHeight = 7 * 3 + 28.
        VAR INTEGER plateLeft = DraughtsLayout:BoardLeft() + INTEGER(TRUNCATE((DraughtsLayout:BoardSize() - plateWidth) / 2, 0)).
        VAR INTEGER plateTop = DraughtsLayout:BoardTop() + INTEGER(TRUNCATE((DraughtsLayout:BoardSize() - plateHeight) / 2, 0)).
        mCanvas:DimRect(DraughtsLayout:BoardLeft(), DraughtsLayout:BoardTop(), DraughtsLayout:BoardSize(), DraughtsLayout:BoardSize(),
                        55, DraughtsLook:Colour(DraughtsTint:Page)).
        mCanvas:FillRect(plateLeft, plateTop, plateWidth, plateHeight, 0, DraughtsLook:Colour(DraughtsTint:Plate)).
        mCanvas:FillRect(plateLeft, plateTop + plateHeight - 3, plateWidth, 3, 0,
                         (IF mGame:IsWon THEN DraughtsLook:Colour(DraughtsTint:BarFill) ELSE IF mGame:IsLost THEN DraughtsLook:Colour(DraughtsTint:PickedSquare) ELSE DraughtsLook:Colour(DraughtsTint:InkDim))).
        mCanvas:DrawTextScaled(words, plateLeft + 20, plateTop + 14, DraughtsLook:Colour(DraughtsTint:Ink), DraughtsLook:Colour(DraughtsTint:WhiteDark), 3).
    END METHOD.

END CLASS.
