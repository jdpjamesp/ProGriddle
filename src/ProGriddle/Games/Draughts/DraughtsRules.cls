/* The rules of English draughts (American checkers), with no grid and no window.

   A position is a CHARACTER of 32 digits, one per dark square in the standard numbering 1 to 32
   (square 1 is at the top left of the board as Black sees it from the Black side, square 32 at
   the bottom right). Each digit is 0 empty, 1 black man, 2 black king, 3 white man, 4 white king.
   Black sits on squares 1 to 12 and moves first, towards higher numbers. White sits on 21 to 32
   and moves towards lower numbers. The side to move is passed in as 1 (black) or 2 (white).

   A move is a string in the usual notation: "11-15" for a step and "22x15x8" for a jump, with the
   squares it visits. The rules are:
   - a man moves one square diagonally forward, a king one square in any diagonal direction
   - a piece next to an enemy piece with an empty square behind it must jump it, and must go on
     jumping while it can. When any jump is possible, only jumps are legal
   - a man that reaches the far row becomes a king and its move ends there
   - captured pieces stay on the board until the move ends, so they cannot be jumped twice
   - a side with no legal move loses

   Everything here is static and works on strings, so the search can try thousands of positions
   without allocating objects. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsRules FINAL:

    /* The square one step away in each of four directions, for every square: entry (square - 1) * 4 + d.
       Direction 1 is down and left, 2 down and right, 3 up and left, 4 up and right (down is towards
       square 32). 0 means off the board. */
    VAR PRIVATE STATIC INTEGER[128] sStep.
    /* The square two steps away in each direction. */
    VAR PRIVATE STATIC INTEGER[128] sHop.

    CONSTRUCTOR STATIC DraughtsRules():
        VAR INTEGER sq.
        VAR INTEGER d.
        VAR INTEGER rowNo.
        VAR INTEGER colNo.
        VAR INTEGER stepRow.
        VAR INTEGER stepCol.
        VAR INTEGER hops.
        VAR INTEGER newRow.
        VAR INTEGER newCol.
        DO sq = 1 TO 32:
            rowNo = RowOf(sq).
            colNo = ColOf(sq).
            DO d = 1 TO 4:
                stepRow = (IF d <= 2 THEN 1 ELSE -1).
                stepCol = (IF d MODULO 2 = 1 THEN -1 ELSE 1).
                DO hops = 1 TO 2:
                    newRow = rowNo + stepRow * hops.
                    newCol = colNo + stepCol * hops.
                    IF newRow >= 0 AND newRow <= 7 AND newCol >= 0 AND newCol <= 7 THEN DO:
                        IF hops = 1 THEN sStep[(sq - 1) * 4 + d] = SquareAt(newRow, newCol).
                        ELSE sHop[(sq - 1) * 4 + d] = SquareAt(newRow, newCol).
                    END.
                END.
            END.
        END.
    END CONSTRUCTOR.

    /* The board row of a square, 0 at the top (Black's home) to 7 at the bottom. */
    METHOD PUBLIC STATIC INTEGER RowOf(INPUT piSquare AS INTEGER):
        RETURN INTEGER(TRUNCATE((piSquare - 1) / 4, 0)).
    END METHOD.

    /* The board column of a square, 0 to 7. Dark squares are the ones where row plus column is odd. */
    METHOD PUBLIC STATIC INTEGER ColOf(INPUT piSquare AS INTEGER):
        RETURN ((piSquare - 1) MODULO 4) * 2 + (IF RowOf(piSquare) MODULO 2 = 0 THEN 1 ELSE 0).
    END METHOD.

    /* The square at a board row and column, or 0 when that is a light square or off the board. */
    METHOD PUBLIC STATIC INTEGER SquareAt(INPUT piRow AS INTEGER, INPUT piCol AS INTEGER):
        IF piRow < 0 OR piRow > 7 OR piCol < 0 OR piCol > 7 THEN RETURN 0.
        IF (piRow + piCol) MODULO 2 = 0 THEN RETURN 0.
        RETURN piRow * 4 + INTEGER(TRUNCATE(piCol / 2, 0)) + 1.
    END METHOD.

    /* The starting position: black men on 1 to 12, white men on 21 to 32. */
    METHOD PUBLIC STATIC CHARACTER StartPosition():
        RETURN "111111111111" + "00000000" + "333333333333".
    END METHOD.

    /* 1 for a black piece, 2 for a white piece, 0 for an empty square. */
    METHOD PUBLIC STATIC INTEGER OwnerOf(INPUT piPiece AS INTEGER):
        IF piPiece = 1 OR piPiece = 2 THEN RETURN 1.
        IF piPiece = 3 OR piPiece = 4 THEN RETURN 2.
        RETURN 0.
    END METHOD.

    /* The other side. */
    METHOD PUBLIC STATIC INTEGER Opponent(INPUT piSide AS INTEGER):
        RETURN 3 - piSide.
    END METHOD.

    /* The piece on a square, 0 to 4. */
    METHOD PUBLIC STATIC INTEGER PieceAt(INPUT pcPosition AS CHARACTER, INPUT piSquare AS INTEGER):
        IF piSquare < 1 OR piSquare > 32 THEN UNDO, THROW NEW GridException("No such square: " + STRING(piSquare)).
        RETURN INTEGER(SUBSTRING(pcPosition, piSquare, 1)).
    END METHOD.

    /* How many pieces of one kind there are (1 black man, 2 black king, 3 white man, 4 white king). */
    METHOD PUBLIC STATIC INTEGER CountPieces(INPUT pcPosition AS CHARACTER, INPUT piPiece AS INTEGER):
        VAR INTEGER sq.
        VAR INTEGER found.
        VAR CHARACTER wanted = STRING(piPiece).
        DO sq = 1 TO 32:
            IF SUBSTRING(pcPosition, sq, 1) = wanted THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* Every legal move for a side, comma separated, or an empty string when it has none (and has
       therefore lost). When a jump is possible only jumps are returned. */
    METHOD PUBLIC STATIC CHARACTER Moves(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER):
        VAR CHARACTER jumpList.
        jumpList = JumpMoves(pcPosition, piSide).
        IF jumpList <> "" THEN RETURN jumpList.
        RETURN SlideMoves(pcPosition, piSide).
    END METHOD.

    /* True when the legal moves of the side are jumps, so the player must capture. */
    METHOD PUBLIC STATIC LOGICAL MustJump(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER):
        RETURN JumpMoves(pcPosition, piSide) <> "".
    END METHOD.

    /* The one step moves (no jump), for a side, comma separated. */
    METHOD PUBLIC STATIC CHARACTER SlideMoves(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER):
        VAR CHARACTER found.
        VAR INTEGER sq.
        VAR INTEGER d.
        VAR INTEGER piece.
        VAR INTEGER dFirst.
        VAR INTEGER dLast.
        VAR INTEGER target.
        DO sq = 1 TO 32:
            piece = INTEGER(SUBSTRING(pcPosition, sq, 1)).
            IF OwnerOf(piece) <> piSide THEN NEXT.
            dFirst = FirstDirection(piece).
            dLast = LastDirection(piece).
            DO d = dFirst TO dLast:
                target = sStep[(sq - 1) * 4 + d].
                IF target > 0 AND SUBSTRING(pcPosition, target, 1) = "0" THEN
                    found = found + (IF found <> "" THEN "," ELSE "") + STRING(sq) + "-" + STRING(target).
            END.
        END.
        RETURN found.
    END METHOD.

    /* The jump moves (complete sequences), for a side, comma separated. */
    METHOD PUBLIC STATIC CHARACTER JumpMoves(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER):
        VAR CHARACTER found.
        VAR CHARACTER work.
        VAR CHARACTER sequences.
        VAR INTEGER sq.
        VAR INTEGER piece.
        DO sq = 1 TO 32:
            piece = INTEGER(SUBSTRING(pcPosition, sq, 1)).
            IF OwnerOf(piece) <> piSide THEN NEXT.
            work = pcPosition.
            SUBSTRING(work, sq, 1) = "0".
            sequences = Extend(work, sq, piece, STRING(sq)).
            IF sequences <> "" THEN found = found + (IF found <> "" THEN "," ELSE "") + sequences.
        END.
        RETURN found.
    END METHOD.

    /* The sequences that continue a jump from a square. pcWork has the jumping piece lifted off its
       start and the pieces already captured marked 9. Returns an empty string when it cannot jump on. */
    METHOD PRIVATE STATIC CHARACTER Extend(INPUT pcWork AS CHARACTER, INPUT piSquare AS INTEGER,
                                           INPUT piPiece AS INTEGER, INPUT pcPath AS CHARACTER):
        VAR CHARACTER found.
        VAR CHARACTER nextWork.
        VAR CHARACTER newPath.
        VAR CHARACTER tail.
        VAR INTEGER d.
        VAR INTEGER over.
        VAR INTEGER land.
        VAR INTEGER victim.
        DO d = FirstDirection(piPiece) TO LastDirection(piPiece):
            over = sStep[(piSquare - 1) * 4 + d].
            land = sHop[(piSquare - 1) * 4 + d].
            IF over = 0 OR land = 0 THEN NEXT.
            victim = INTEGER(SUBSTRING(pcWork, over, 1)).
            IF victim = 9 OR OwnerOf(victim) <> Opponent(OwnerOf(piPiece)) THEN NEXT.
            IF SUBSTRING(pcWork, land, 1) <> "0" THEN NEXT.
            nextWork = pcWork.
            SUBSTRING(nextWork, over, 1) = "9".
            newPath = pcPath + "x" + STRING(land).
            IF IsKingRow(piPiece, land) AND piPiece MODULO 2 = 1 THEN tail = newPath.
            ELSE DO:
                tail = Extend(nextWork, land, piPiece, newPath).
                IF tail = "" THEN tail = newPath.
            END.
            found = found + (IF found <> "" THEN "," ELSE "") + tail.
        END.
        RETURN found.
    END METHOD.

    /* True when a square is the far row for a piece, where a man becomes a king. */
    METHOD PUBLIC STATIC LOGICAL IsKingRow(INPUT piPiece AS INTEGER, INPUT piSquare AS INTEGER):
        IF OwnerOf(piPiece) = 1 THEN RETURN piSquare >= 29.
        RETURN piSquare <= 4.
    END METHOD.

    METHOD PRIVATE STATIC INTEGER FirstDirection(INPUT piPiece AS INTEGER):
        IF piPiece = 3 THEN RETURN 3.
        RETURN 1.
    END METHOD.

    METHOD PRIVATE STATIC INTEGER LastDirection(INPUT piPiece AS INTEGER):
        IF piPiece = 1 THEN RETURN 2.
        RETURN 4.
    END METHOD.

    /* The position after a legal move. The move is not checked against the rules, only that it
       starts on a piece and is well formed, so use Moves to find the legal ones. A man that ends
       on the far row is crowned. Throws GridException for a move that cannot be read. */
    METHOD PUBLIC STATIC CHARACTER Play(INPUT pcPosition AS CHARACTER, INPUT pcMove AS CHARACTER):
        VAR CHARACTER result = pcPosition.
        VAR CHARACTER delim.
        VAR INTEGER n.
        VAR INTEGER i.
        VAR INTEGER fromSq.
        VAR INTEGER toSq.
        VAR INTEGER piece.
        VAR INTEGER d.
        delim = (IF INDEX(pcMove, "x") > 0 THEN "x" ELSE "-").
        n = NUM-ENTRIES(pcMove, delim).
        IF n < 2 THEN UNDO, THROW NEW GridException("Not a move: " + STRING(pcMove)).
        fromSq = INTEGER(ENTRY(1, pcMove, delim)).
        toSq = INTEGER(ENTRY(n, pcMove, delim)).
        IF fromSq < 1 OR fromSq > 32 OR toSq < 1 OR toSq > 32 THEN UNDO, THROW NEW GridException("Not a move: " + STRING(pcMove)).
        piece = INTEGER(SUBSTRING(pcPosition, fromSq, 1)).
        IF piece = 0 THEN UNDO, THROW NEW GridException("No piece to move on square " + STRING(fromSq)).
        IF delim = "x" THEN DO:
            DO i = 1 TO n - 1:
                fromSq = INTEGER(ENTRY(i, pcMove, delim)).
                DO d = 1 TO 4:
                    IF sHop[(fromSq - 1) * 4 + d] = INTEGER(ENTRY(i + 1, pcMove, delim)) THEN
                        SUBSTRING(result, sStep[(fromSq - 1) * 4 + d], 1) = "0".
                END.
            END.
        END.
        fromSq = INTEGER(ENTRY(1, pcMove, delim)).
        SUBSTRING(result, fromSq, 1) = "0".
        IF piece MODULO 2 = 1 AND IsKingRow(piece, toSq) THEN piece = piece + 1.
        SUBSTRING(result, toSq, 1) = STRING(piece).
        RETURN result.
    END METHOD.

    /* The squares a move captures, comma separated, or an empty string for a step. */
    METHOD PUBLIC STATIC CHARACTER Captured(INPUT pcPosition AS CHARACTER, INPUT pcMove AS CHARACTER):
        VAR CHARACTER found.
        VAR INTEGER n.
        VAR INTEGER i.
        VAR INTEGER d.
        VAR INTEGER fromSq.
        IF INDEX(pcMove, "x") = 0 THEN RETURN "".
        n = NUM-ENTRIES(pcMove, "x").
        DO i = 1 TO n - 1:
            fromSq = INTEGER(ENTRY(i, pcMove, "x")).
            DO d = 1 TO 4:
                IF sHop[(fromSq - 1) * 4 + d] = INTEGER(ENTRY(i + 1, pcMove, "x")) THEN
                    found = found + (IF found <> "" THEN "," ELSE "") + STRING(sStep[(fromSq - 1) * 4 + d]).
            END.
        END.
        RETURN found.
    END METHOD.

    /* The first square of a move. */
    METHOD PUBLIC STATIC INTEGER FromOf(INPUT pcMove AS CHARACTER):
        RETURN INTEGER(ENTRY(1, pcMove, (IF INDEX(pcMove, "x") > 0 THEN "x" ELSE "-"))).
    END METHOD.

    /* The last square of a move. */
    METHOD PUBLIC STATIC INTEGER ToOf(INPUT pcMove AS CHARACTER):
        VAR CHARACTER delim = (IF INDEX(pcMove, "x") > 0 THEN "x" ELSE "-").
        RETURN INTEGER(ENTRY(NUM-ENTRIES(pcMove, delim), pcMove, delim)).
    END METHOD.

    /* True when a move is a jump. */
    METHOD PUBLIC STATIC LOGICAL IsJump(INPUT pcMove AS CHARACTER):
        RETURN INDEX(pcMove, "x") > 0.
    END METHOD.

    /* The square one step from a square in a direction (1 down left, 2 down right, 3 up left,
       4 up right), or 0 off the board. */
    METHOD PUBLIC STATIC INTEGER Neighbour(INPUT piSquare AS INTEGER, INPUT piDirection AS INTEGER):
        IF piSquare < 1 OR piSquare > 32 OR piDirection < 1 OR piDirection > 4 THEN
            UNDO, THROW NEW GridException("No such square or direction").
        RETURN sStep[(piSquare - 1) * 4 + piDirection].
    END METHOD.

END CLASS.
