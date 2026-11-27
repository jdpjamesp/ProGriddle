/* Looks ahead for the computer: a negamax search with alpha-beta pruning over the moves of
   DraughtsRules, with a small evaluation (men and kings, how far men have advanced, the centre,
   and the back row). Scores are in hundredths of a man, from the point of view of the side that
   is about to move, so a man up is about 100.

   The search is iterative: it finishes depth 1, then depth 2 and so on up to the depth asked
   for, and stops when a depth would use more than NodeLimit positions, so the time it takes is
   bounded however open the position is. The scores of the deepest depth that finished are the
   answer. A jump at the end of the search is followed a little further, so it never stops in the
   middle of a trade. An instance keeps no state between calls except the node counter. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsSearch FINAL:

    VAR PRIVATE INTEGER mNodes.
    VAR PRIVATE LOGICAL mAbort.

    /* The most positions one depth may look at before the search gives up on that depth. */
    DEFINE PUBLIC PROPERTY NodeLimit AS INTEGER INITIAL 4000 NO-UNDO
        GET.
        SET(INPUT piValue AS INTEGER):
            IF piValue < 1 THEN UNDO, THROW NEW GridException("The node limit must be at least 1").
            NodeLimit = piValue.
        END SET.

    /* How many positions the last call to ScoreMoves looked at (all depths together). */
    DEFINE PUBLIC PROPERTY NodesSearched AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The depth the last call to ScoreMoves got to. */
    DEFINE PUBLIC PROPERTY DepthReached AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* A static judgement of a position for the side to move: positive is good for that side. */
    METHOD PUBLIC INTEGER Evaluate(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER):
        VAR INTEGER sq.
        VAR INTEGER piece.
        VAR INTEGER mine.
        VAR INTEGER theirs.
        VAR INTEGER worth.
        VAR INTEGER advance.
        DO sq = 1 TO 32:
            piece = INTEGER(SUBSTRING(pcPosition, sq, 1)).
            IF piece = 0 THEN NEXT.
            IF piece MODULO 2 = 0 THEN worth = 170.
            ELSE DO:
                /* how many rows the man has marched from its own back row */
                advance = (IF piece = 1 THEN DraughtsRules:RowOf(sq) ELSE 7 - DraughtsRules:RowOf(sq)).
                worth = 100 + advance * 3.
                IF advance = 0 THEN worth = worth + 6.
            END.
            IF sq = 10 OR sq = 11 OR sq = 14 OR sq = 15 OR sq = 18 OR sq = 19 OR sq = 22 OR sq = 23 THEN worth = worth + 4.
            IF DraughtsRules:OwnerOf(piece) = piSide THEN mine = mine + worth.
            ELSE theirs = theirs + worth.
        END.
        RETURN mine - theirs.
    END METHOD.

    /* The score of each legal move of a side, comma separated and in the same order as
       DraughtsRules:Moves, from the side's own point of view (higher is better). An empty string
       when there are no moves. */
    METHOD PUBLIC CHARACTER ScoreMoves(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER, INPUT piDepth AS INTEGER):
        VAR CHARACTER moves.
        VAR CHARACTER scores.
        VAR CHARACTER finished.
        VAR INTEGER plies.
        VAR INTEGER i.
        VAR INTEGER n.
        VAR INTEGER moveScore.
        moves = DraughtsRules:Moves(pcPosition, piSide).
        NodesSearched = 0.
        DepthReached = 0.
        IF moves = "" THEN RETURN "".
        n = NUM-ENTRIES(moves).
        DO plies = 1 TO MAXIMUM(1, piDepth):
            mNodes = 0.
            mAbort = FALSE.
            scores = "".
            DO i = 1 TO n:
                /* every move is scored with a full window, so the scores are exact enough to choose between */
                moveScore = - Negamax(DraughtsRules:Play(pcPosition, ENTRY(i, moves)), DraughtsRules:Opponent(piSide),
                                      plies - 1, -20000, 20000, 0).
                IF mAbort AND plies > 1 THEN LEAVE.
                scores = scores + (IF i > 1 THEN "," ELSE "") + STRING(moveScore).
            END.
            NodesSearched = NodesSearched + mNodes.
            IF mAbort AND plies > 1 THEN LEAVE.
            finished = scores.
            DepthReached = plies.
            IF mNodes > NodeLimit / 3 THEN LEAVE.
        END.
        RETURN finished.
    END METHOD.

    /* How much worse a move is than the best one, in hundredths of a man, by a search piDepth half moves
       deep: 0 for the best move. Scores are held to plus or minus 1000 first, so a move that loses the game
       counts as losing ten men and no more. A position with only one legal move gives 0. Throws GridException
       when the move is not legal. */
    METHOD PUBLIC INTEGER MoveLoss(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER, INPUT pcMove AS CHARACTER, INPUT piDepth AS INTEGER):
        VAR CHARACTER moves = DraughtsRules:Moves(pcPosition, piSide).
        VAR CHARACTER scores.
        VAR INTEGER chosenAt = LOOKUP(pcMove, moves).
        VAR INTEGER i.
        VAR INTEGER topScore = -99999.
        VAR INTEGER one.
        IF chosenAt = 0 THEN UNDO, THROW NEW GridException("Not a legal move here: " + STRING(pcMove)).
        IF NUM-ENTRIES(moves) = 1 THEN RETURN 0.
        scores = ScoreMoves(pcPosition, piSide, piDepth).
        DO i = 1 TO NUM-ENTRIES(scores):
            one = MAXIMUM(-1000, MINIMUM(1000, INTEGER(ENTRY(i, scores)))).
            IF one > topScore THEN topScore = one.
        END.
        RETURN topScore - MAXIMUM(-1000, MINIMUM(1000, INTEGER(ENTRY(chosenAt, scores)))).
    END METHOD.

    /* The value of a position for the side to move, looking plies ahead. */
    METHOD PRIVATE INTEGER Negamax(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER, INPUT piPlies AS INTEGER,
                                   INPUT piAlpha AS INTEGER, INPUT piBeta AS INTEGER, INPUT piExtra AS INTEGER):
        VAR CHARACTER moves.
        VAR INTEGER i.
        VAR INTEGER n.
        VAR INTEGER moveScore.
        VAR INTEGER topScore = -30000.
        VAR INTEGER alpha = piAlpha.
        mNodes = mNodes + 1.
        IF mNodes > NodeLimit THEN DO:
            mAbort = TRUE.
            RETURN 0.
        END.
        moves = DraughtsRules:Moves(pcPosition, piSide).
        /* no move is a loss, and a loss that comes sooner is worse */
        IF moves = "" THEN RETURN -10000 - piPlies.
        /* out of depth: stop, unless the side to move must jump (a trade in progress) and we have not gone too far */
        IF piPlies <= 0 AND (piExtra >= 4 OR NOT DraughtsRules:IsJump(ENTRY(1, moves))) THEN
            RETURN Evaluate(pcPosition, piSide).
        n = NUM-ENTRIES(moves).
        DO i = 1 TO n:
            moveScore = - Negamax(DraughtsRules:Play(pcPosition, ENTRY(i, moves)), DraughtsRules:Opponent(piSide),
                                  piPlies - 1, - piBeta, - alpha, (IF piPlies <= 0 THEN piExtra + 1 ELSE piExtra)).
            IF mAbort THEN RETURN 0.
            IF moveScore > topScore THEN topScore = moveScore.
            IF moveScore > alpha THEN alpha = moveScore.
            IF alpha >= piBeta THEN LEAVE.
        END.
        RETURN topScore.
    END METHOD.

END CLASS.
