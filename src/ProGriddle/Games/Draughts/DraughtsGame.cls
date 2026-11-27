/* English draughts against a computer that learns the player, as a turn based game.

   The rules are in DraughtsRules, the choice of the computer's move is an IDraughtsOpponent, and
   what is learned about the player is an IPlayerModel: this class holds the position, takes the
   player's moves, makes the computer reply at once, and keeps the grid up to date.

   You play Black (who moves first) or White (PlayerSide 1 or 2). Your pieces are always drawn at the
   bottom of the board. To move, click a piece (the squares it can go to light up), then a square. A
   jump that goes on is made one hop at a time: click each square in turn, and the move is made when
   the last hop is clicked. When a capture is possible it is compulsory, and only pieces that can
   capture can be picked. The game is drawn when 80 half moves in a row (40 each) pass with no capture
   and no man moved. TakeBack undoes your last move and the computer's reply.

   The grid is 8 x 8 with two layers:
     piece  0 empty, 1 black man, 2 black king, 3 white man, 4 white king (light squares stay 0)
     view   what to draw (see the DraughtsViewCode enum), kept up to date after every change
   The game owns its grid; Dispose releases it. The opponent and the model belong to whoever built them. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsGame FINAL INHERITS AbstractGame IMPLEMENTS ITurnBasedGame:

    VAR PRIVATE IDraughtsOpponent mOpponent.
    VAR PRIVATE IPlayerModel mModel.
    VAR PRIVATE CHARACTER mPosition.
    VAR PRIVATE INTEGER mToMove = 1.
    VAR PRIVATE INTEGER mPlayerSide = 1.
    /* the squares of the move being made, comma separated, such as "22,15" (empty when nothing is picked) */
    VAR PRIVATE CHARACTER mPath.
    /* the positions at the start of each of the player's turns, so a move can be taken back: entries of
       "position,quiet half moves,turn" joined by a bar */
    VAR PRIVATE CHARACTER mHistory.
    VAR PRIVATE INTEGER mQuiet.
    VAR PRIVATE CHARACTER mLastMove.
    VAR PRIVATE CHARACTER mNotice.

    DEFINE PUBLIC PROPERTY Turn AS INTEGER NO-UNDO
        GET():
            RETURN Generation.
        END GET.

    /* 1 when the player has Black, 2 for White. */
    DEFINE PUBLIC PROPERTY PlayerSide AS INTEGER NO-UNDO
        GET():
            RETURN mPlayerSide.
        END GET.

    /* Whose move it is, 1 for Black, 2 for White. */
    DEFINE PUBLIC PROPERTY SideToMove AS INTEGER NO-UNDO
        GET():
            RETURN mToMove.
        END GET.

    /* The position as 32 digits (see DraughtsRules). */
    DEFINE PUBLIC PROPERTY Position AS CHARACTER NO-UNDO
        GET():
            RETURN mPosition.
        END GET.

    DEFINE PUBLIC PROPERTY IsPlayerTurn AS LOGICAL NO-UNDO
        GET():
            RETURN NOT IsOver AND mToMove = mPlayerSide.
        END GET.

    /* How the game ended for the player, or unknown while it is still being played. */
    DEFINE PUBLIC PROPERTY Result AS DraughtsResult NO-UNDO
        GET.
        PRIVATE SET.

    /* The last move made by either side, in notation such as "22x15", or empty before the first. */
    DEFINE PUBLIC PROPERTY LastMove AS CHARACTER NO-UNDO
        GET():
            RETURN mLastMove.
        END GET.

    /* What the last move was, in words, for the status line. */
    DEFINE PUBLIC PROPERTY LastEvent AS CHARACTER NO-UNDO
        GET.
        PRIVATE SET.

    /* The square of the piece picked up, or 0 when none is. */
    DEFINE PUBLIC PROPERTY SelectedSquare AS INTEGER NO-UNDO
        GET():
            IF mPath = "" THEN RETURN 0.
            RETURN INTEGER(ENTRY(1, mPath)).
        END GET.

    /* True when the player has a move to take back. */
    DEFINE PUBLIC PROPERTY CanTakeBack AS LOGICAL NO-UNDO
        GET():
            RETURN NOT IsOver AND mHistory <> "".
        END GET.

    /* True while the board is drawn the other way up, which it is when the player has Black. */
    DEFINE PUBLIC PROPERTY Flipped AS LOGICAL NO-UNDO
        GET():
            RETURN mPlayerSide = 1.
        END GET.

    /* How many half moves in a row have had no capture and no man moved (80 is a draw). */
    DEFINE PUBLIC PROPERTY QuietMoves AS INTEGER NO-UNDO
        GET():
            RETURN mQuiet.
        END GET.

    DEFINE PUBLIC PROPERTY IsWon AS LOGICAL NO-UNDO
        GET():
            RETURN VALID-OBJECT(Result) AND Result = DraughtsResult:PlayerWon.
        END GET.

    DEFINE PUBLIC PROPERTY IsLost AS LOGICAL NO-UNDO
        GET():
            RETURN VALID-OBJECT(Result) AND Result = DraughtsResult:PlayerLost.
        END GET.

    DEFINE PUBLIC PROPERTY IsDrawn AS LOGICAL NO-UNDO
        GET():
            RETURN VALID-OBJECT(Result) AND Result = DraughtsResult:Drawn.
        END GET.

    /* The grid must be 8 x 8 with exactly the layers piece and view. The game starts with the
       player as Black. */
    CONSTRUCTOR PUBLIC DraughtsGame(INPUT poGrid AS Grid, INPUT poOpponent AS IDraughtsOpponent, INPUT poModel AS IPlayerModel):
        SUPER("Draughts", poGrid).
        IF poGrid:Width <> 8 OR poGrid:Height <> 8 THEN UNDO, THROW NEW GridException("A draughts grid is 8 x 8").
        IF poGrid:Store:LayerCount <> 2 OR poGrid:Store:LayerName(1) <> "piece" OR poGrid:Store:LayerName(2) <> "view" THEN
            UNDO, THROW NEW GridException("A draughts grid has exactly the layers piece and view").
        IF NOT VALID-OBJECT(poOpponent) THEN UNDO, THROW NEW GridException("A draughts game needs an opponent").
        IF NOT VALID-OBJECT(poModel) THEN UNDO, THROW NEW GridException("A draughts game needs a player model").
        mOpponent = poOpponent.
        mModel = poModel.
        Initialise().
    END CONSTRUCTOR.

    /* Starts a new game with the player on a side (1 Black, who moves first, or 2 White). Throws
       GridException for any other number. */
    METHOD PUBLIC VOID NewGame(INPUT piPlayerSide AS INTEGER):
        IF piPlayerSide <> 1 AND piPlayerSide <> 2 THEN
            UNDO, THROW NEW GridException("The player is Black (1) or White (2), not " + STRING(piPlayerSide)).
        mPlayerSide = piPlayerSide.
        Initialise().
    END METHOD.

    METHOD PROTECTED OVERRIDE VOID OnInitialise():
        mPosition = DraughtsRules:StartPosition().
        mToMove = 1.
        mPath = "".
        mHistory = "".
        mQuiet = 0.
        mLastMove = "".
        mNotice = "".
        LastEvent = "".
        Result = ?.
        mModel:BeginGame().
        IF mToMove <> mPlayerSide THEN LetComputerPlay().
        Refresh().
    END METHOD.

    /* Puts a position on the board for a given side to move, with no history, as a game that is
       just starting. If it is the computer's turn it does not move: call LetComputerPlay. Throws
       GridException when the position is not 32 digits. */
    METHOD PUBLIC VOID LoadPosition(INPUT pcPosition AS CHARACTER, INPUT piToMove AS INTEGER):
        IF pcPosition = ? OR LENGTH(pcPosition) <> 32 THEN UNDO, THROW NEW GridException("A position is 32 digits").
        IF piToMove <> 1 AND piToMove <> 2 THEN UNDO, THROW NEW GridException("The side to move is 1 or 2").
        mPosition = pcPosition.
        mToMove = piToMove.
        mPath = "".
        mHistory = "".
        mQuiet = 0.
        mLastMove = "".
        mNotice = "".
        LastEvent = "".
        IsOver = FALSE.
        Result = ?.
        Generation = 0.
        CheckEnd().
        Refresh().
    END METHOD.

    /* How many pieces, men and kings, a side has. */
    METHOD PUBLIC INTEGER PiecesOf(INPUT piSide AS INTEGER):
        IF piSide = 1 THEN RETURN DraughtsRules:CountPieces(mPosition, 1) + DraughtsRules:CountPieces(mPosition, 2).
        RETURN DraughtsRules:CountPieces(mPosition, 3) + DraughtsRules:CountPieces(mPosition, 4).
    END METHOD.

    /* The square number (1 to 32) shown at a grid cell, or 0 for a light square or a cell off the board. */
    METHOD PUBLIC INTEGER SquareOfCell(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        IF NOT Grid:InBounds(piX, piY) THEN RETURN 0.
        IF Flipped THEN RETURN DraughtsRules:SquareAt(7 - piY, 7 - piX).
        RETURN DraughtsRules:SquareAt(piY, piX).
    END METHOD.

    /* The grid cell a square is shown at. */
    METHOD PUBLIC INTEGER CellOfSquare(INPUT piSquare AS INTEGER):
        VAR INTEGER boardRow = DraughtsRules:RowOf(piSquare).
        VAR INTEGER boardCol = DraughtsRules:ColOf(piSquare).
        IF Flipped THEN RETURN Grid:IndexOf(7 - boardCol, 7 - boardRow).
        RETURN Grid:IndexOf(boardCol, boardRow).
    END METHOD.

    /* A click on a cell: picks a piece, goes on with a jump, or makes the move. Returns true when
       something changed. When it cannot do what was asked it leaves a notice (see TakeNotice). */
    METHOD PUBLIC LOGICAL ClickCell(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER sq = SquareOfCell(piX, piY).
        VAR CHARACTER legal.
        VAR CHARACTER wanted.
        VAR CHARACTER full.
        VAR CHARACTER found.
        VAR CHARACTER one.
        VAR INTEGER i.
        IF IsOver THEN DO:
            mNotice = "The game is over. Press F2 for a new one".
            RETURN FALSE.
        END.
        IF mToMove <> mPlayerSide OR sq = 0 THEN RETURN FALSE.
        legal = DraughtsRules:Moves(mPosition, mToMove).
        /* a piece of the player's own is picked, unless a jump is half made */
        IF DraughtsRules:OwnerOf(DraughtsRules:PieceAt(mPosition, sq)) = mToMove AND NUM-ENTRIES(mPath) <= 1 THEN DO:
            IF NOT CanMoveFrom(legal, sq) THEN DO:
                mNotice = (IF DraughtsRules:MustJump(mPosition, mToMove) THEN "You must capture" ELSE "That piece cannot move").
                RETURN FALSE.
            END.
            mPath = STRING(sq).
            Refresh().
            RETURN TRUE.
        END.
        IF mPath = "" THEN RETURN FALSE.
        wanted = mPath + "," + STRING(sq) + ",".
        DO i = 1 TO NUM-ENTRIES(legal):
            one = ENTRY(i, legal).
            full = REPLACE(REPLACE(one, "x", ","), "-", ",") + ",".
            IF full BEGINS wanted THEN DO:
                IF full = wanted THEN DO:
                    MakePlayerMove(one).
                    RETURN TRUE.
                END.
                found = one.
            END.
        END.
        IF found <> "" THEN DO:
            mPath = mPath + "," + STRING(sq).
            Refresh().
            RETURN TRUE.
        END.
        mNotice = (IF DraughtsRules:MustJump(mPosition, mToMove) THEN "You must capture" ELSE "That is not a legal move").
        RETURN FALSE.
    END METHOD.

    /* Puts a picked piece back, so nothing is picked. Returns true when a piece was picked. */
    METHOD PUBLIC LOGICAL CancelPick():
        IF mPath = "" THEN RETURN FALSE.
        mPath = "".
        Refresh().
        RETURN TRUE.
    END METHOD.

    /* Makes a move for the player without clicking, for scripts and tests. The move must be one of
       DraughtsRules:Moves for the side to move, and it must be the player's turn. Throws GridException
       otherwise. */
    METHOD PUBLIC VOID PlayMove(INPUT pcMove AS CHARACTER):
        IF IsOver THEN UNDO, THROW NEW GridException("The game is over").
        IF mToMove <> mPlayerSide THEN UNDO, THROW NEW GridException("It is not the player's turn").
        IF LOOKUP(pcMove, DraughtsRules:Moves(mPosition, mToMove)) = 0 THEN
            UNDO, THROW NEW GridException("Not a legal move here: " + STRING(pcMove)).
        MakePlayerMove(pcMove).
    END METHOD.

    /* Makes the computer move if it is its turn and the game is not over. Returns true when it moved. */
    METHOD PUBLIC LOGICAL LetComputerPlay():
        VAR CHARACTER chosen.
        IF IsOver OR mToMove = mPlayerSide THEN RETURN FALSE.
        chosen = mOpponent:ChooseMove(mPosition, mToMove).
        IF LOOKUP(chosen, DraughtsRules:Moves(mPosition, mToMove)) = 0 THEN
            UNDO, THROW NEW GridException("The opponent chose an illegal move: " + STRING(chosen)).
        ApplyMove(chosen, FALSE).
        RETURN TRUE.
    END METHOD.

    /* Takes back the player's last move and the computer's reply, so it is the player's turn again in
       the position before that move. Returns false when there is nothing to take back (or the game is
       over). What the computer learned from the move is not unlearned. */
    METHOD PUBLIC LOGICAL TakeBack():
        VAR CHARACTER saved.
        VAR INTEGER cut.
        IF NOT CanTakeBack THEN RETURN FALSE.
        cut = R-INDEX(mHistory, "|").
        IF cut = 0 THEN DO:
            saved = mHistory.
            mHistory = "".
        END.
        ELSE DO:
            saved = SUBSTRING(mHistory, cut + 1).
            mHistory = SUBSTRING(mHistory, 1, cut - 1).
        END.
        mPosition = ENTRY(1, saved).
        mQuiet = INTEGER(ENTRY(2, saved)).
        Generation = INTEGER(ENTRY(3, saved)).
        mToMove = mPlayerSide.
        mPath = "".
        mLastMove = "".
        LastEvent = "Move taken back".
        Refresh().
        RETURN TRUE.
    END METHOD.

    /* The words about the last click or move that did not work, or an empty string, and forgets them. */
    METHOD PUBLIC CHARACTER TakeNotice():
        VAR CHARACTER notice = mNotice.
        mNotice = "".
        RETURN notice.
    END METHOD.

    METHOD PRIVATE VOID MakePlayerMove(INPUT pcMove AS CHARACTER):
        mHistory = mHistory + (IF mHistory <> "" THEN "|" ELSE "") + mPosition + "," + STRING(mQuiet) + "," + STRING(Generation).
        mPath = "".
        ApplyMove(pcMove, TRUE).
        IF NOT IsOver THEN LetComputerPlay().
        Refresh().
    END METHOD.

    /* Plays a legal move for the side to move, and settles the game if it ends it. */
    METHOD PRIVATE VOID ApplyMove(INPUT pcMove AS CHARACTER, INPUT plByPlayer AS LOGICAL):
        VAR INTEGER piece = DraughtsRules:PieceAt(mPosition, DraughtsRules:FromOf(pcMove)).
        IF plByPlayer THEN mModel:Observe(mPosition, mToMove, pcMove).
        mPosition = DraughtsRules:Play(mPosition, pcMove).
        IF DraughtsRules:IsJump(pcMove) OR piece MODULO 2 = 1 THEN mQuiet = 0.
        ELSE mQuiet = mQuiet + 1.
        mLastMove = pcMove.
        Generation = Generation + 1.
        mToMove = DraughtsRules:Opponent(mToMove).
        LastEvent = (IF plByPlayer THEN "You play " ELSE "Computer plays ") + pcMove.
        CheckEnd().
    END METHOD.

    /* Ends the game when the side to move has no move (it has lost) or the quiet moves run out. */
    METHOD PRIVATE VOID CheckEnd():
        IF DraughtsRules:Moves(mPosition, mToMove) = "" THEN DO:
            IsOver = TRUE.
            Result = (IF mToMove = mPlayerSide THEN DraughtsResult:PlayerLost ELSE DraughtsResult:PlayerWon).
        END.
        ELSE IF mQuiet >= 80 THEN DO:
            IsOver = TRUE.
            Result = DraughtsResult:Drawn.
        END.
        IF IsOver THEN mModel:RecordGame(Result).
    END METHOD.

    METHOD PRIVATE LOGICAL CanMoveFrom(INPUT pcLegal AS CHARACTER, INPUT piSquare AS INTEGER):
        VAR INTEGER i.
        DO i = 1 TO NUM-ENTRIES(pcLegal):
            IF DraughtsRules:FromOf(ENTRY(i, pcLegal)) = piSquare THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* Writes both layers from the position, the picked piece, its targets and the trail of the last move. */
    METHOD PRIVATE VOID Refresh():
        VAR INTEGER sq.
        VAR INTEGER piece.
        VAR INTEGER cell.
        VAR INTEGER i.
        VAR INTEGER hops.
        VAR INTEGER code.
        VAR CHARACTER legal.
        VAR CHARACTER stepList.
        VAR CHARACTER prefix.
        VAR CHARACTER full.
        VAR INTEGER pickedSquare = SelectedSquare.
        Grid:Store:FillLayer(1, 0).
        Grid:Store:FillLayer(2, INTEGER(DraughtsViewCode:Light)).
        DO sq = 1 TO 32:
            piece = DraughtsRules:PieceAt(mPosition, sq).
            cell = CellOfSquare(sq).
            Grid:Store:SetCellAt(1, cell, piece).
            IF piece = 0 THEN code = INTEGER(DraughtsViewCode:Dark).
            ELSE code = INTEGER(DraughtsViewCode:BlackMan) + piece - 1 + (IF sq = pickedSquare THEN 4 ELSE 0).
            Grid:Store:SetCellAt(2, cell, code).
        END.
        /* where the last move came from and went through */
        IF mLastMove <> "" AND mPath = "" THEN DO:
            stepList = REPLACE(REPLACE(mLastMove, "x", ","), "-", ",").
            DO i = 1 TO NUM-ENTRIES(stepList) - 1:
                cell = CellOfSquare(INTEGER(ENTRY(i, stepList))).
                IF Grid:Store:GetCellAt(1, cell) = 0 THEN Grid:Store:SetCellAt(2, cell, INTEGER(DraughtsViewCode:Trail)).
            END.
        END.
        /* the picked piece: the squares it has landed on so far, and where it can go next */
        IF mPath <> "" THEN DO:
            hops = NUM-ENTRIES(mPath).
            DO i = 2 TO hops:
                cell = CellOfSquare(INTEGER(ENTRY(i, mPath))).
                Grid:Store:SetCellAt(2, cell, INTEGER(DraughtsViewCode:Trail)).
            END.
            legal = DraughtsRules:Moves(mPosition, mToMove).
            prefix = mPath + ",".
            DO i = 1 TO NUM-ENTRIES(legal):
                full = REPLACE(REPLACE(ENTRY(i, legal), "x", ","), "-", ",") + ",".
                IF full BEGINS prefix THEN DO:
                    cell = CellOfSquare(INTEGER(ENTRY(hops + 1, full))).
                    Grid:Store:SetCellAt(2, cell, INTEGER(DraughtsViewCode:Target)).
                END.
            END.
        END.
    END METHOD.

END CLASS.
