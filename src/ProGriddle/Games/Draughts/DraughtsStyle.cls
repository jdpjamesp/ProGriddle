/* How the computer uses what it has learned about the player's style to choose between moves that are
   about as good as each other. It never trades a real advantage for a style point: the push it gives a move
   is at most MaxShift hundredths of a man (15, a seventh of a man), so it only decides between moves the
   search finds nearly equal.

   The player's habits are turned into what the computer would like to have on the board after its move:
   - a player who does not fight for the centre, or who hugs the edges, is met by a computer that holds the centre
   - a player who gives up the back row early is met by a computer that advances its men, to break through
   - a player who pushes forward or chases kings is met by a computer that keeps its own back row at home,
     since that is the player's way to a king
   How much of this it wants grows with how strong the habit is (the trait, 0 to 1) and with how sure the
   model is (its confidence), so a new player is met with no style push at all.

   Everything here is static and works on positions, so the search can use it without objects. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsStyle FINAL:

    /* The most a move can be pushed up or down for style, in hundredths of a man. */
    METHOD PUBLIC STATIC INTEGER MaxShift():
        RETURN 15.
    END METHOD.

    /* How much the computer likes a position for a side, given the player's style, in hundredths of a man
       (a number with no meaning on its own: only the difference between two positions is used, see Shift). */
    METHOD PUBLIC STATIC DECIMAL Liking(INPUT pcPosition AS CHARACTER, INPUT piSide AS INTEGER, INPUT poModel AS IPlayerModel):
        VAR DECIMAL wantCentre.
        VAR DECIMAL wantBreakthrough.
        VAR DECIMAL wantSolid.
        VAR INTEGER sq.
        VAR INTEGER piece.
        VAR INTEGER centreHeld.
        VAR INTEGER advanceSum.
        VAR INTEGER backHeld.
        VAR DECIMAL confidence.
        wantCentre = MAXIMUM(0, - poModel:TraitValue(2)) + MAXIMUM(0, poModel:TraitValue(4)).
        wantBreakthrough = MAXIMUM(0, - poModel:TraitValue(3)).
        wantSolid = MAXIMUM(0, MAXIMUM(poModel:TraitValue(1), poModel:TraitValue(6))).
        confidence = MAXIMUM(0, MINIMUM(100, poModel:Confidence)) / 100.
        IF confidence = 0 OR (wantCentre = 0 AND wantBreakthrough = 0 AND wantSolid = 0) THEN RETURN 0.
        DO sq = 1 TO 32:
            piece = INTEGER(SUBSTRING(pcPosition, sq, 1)).
            IF DraughtsRules:OwnerOf(piece) <> piSide THEN NEXT.
            IF sq = 10 OR sq = 11 OR sq = 14 OR sq = 15 OR sq = 18 OR sq = 19 OR sq = 22 OR sq = 23 THEN centreHeld = centreHeld + 1.
            IF piece MODULO 2 = 1 THEN advanceSum = advanceSum + (IF piSide = 1 THEN DraughtsRules:RowOf(sq) ELSE 7 - DraughtsRules:RowOf(sq)).
            IF (piSide = 1 AND sq <= 4) OR (piSide = 2 AND sq >= 29) THEN backHeld = backHeld + 1.
        END.
        RETURN confidence * (wantCentre * 6 * centreHeld + wantBreakthrough * 3 * advanceSum + wantSolid * 8 * backHeld).
    END METHOD.

    /* How much a move should be pushed up (or down) for style: the change in how much the computer likes
       the position, from before the move to after it, held to plus or minus MaxShift. */
    METHOD PUBLIC STATIC INTEGER Shift(INPUT pcBefore AS CHARACTER, INPUT pcAfter AS CHARACTER, INPUT piSide AS INTEGER,
                                       INPUT poModel AS IPlayerModel):
        VAR INTEGER change = INTEGER(ROUND(Liking(pcAfter, piSide, poModel) - Liking(pcBefore, piSide, poModel), 0)).
        RETURN MAXIMUM(- MaxShift(), MINIMUM(MaxShift(), change)).
    END METHOD.

END CLASS.
