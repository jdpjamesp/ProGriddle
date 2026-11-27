/* Draws the draughts pieces as pixel stamps of one tile (36 x 36), worked out from shapes, not typed in:
   a disc with a soft light from the top left, a darker rim, a thin inner ring, a soft shadow under it, and
   for a king a gold crown. The edge of the disc is blended into the colour of the square it sits on
   (anti-aliased), so every stamp is made for one square colour and carries the square with it, which is why
   a piece is drawn with a single stamp and no square under it.

   Pieces are numbered as in the position: 1 black man, 2 black king, 3 white man, 4 white king. A lifted
   piece (the one picked up) has a longer, softer shadow, as if it were held above the board.

   A stamp owns memory: whoever asks for one calls Dispose on it when finished. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsArt FINAL:

    /* The radius of a disc in pixels. */
    METHOD PUBLIC STATIC DECIMAL DiscRadius():
        RETURN 14.5.
    END METHOD.

    /* A piece on a square of the colour piBackdrop. Throws GridException for a piece that is not 1 to 4. */
    METHOD PUBLIC STATIC PixelStamp Piece(INPUT piPiece AS INTEGER, INPUT piBackdrop AS INTEGER, INPUT plLifted AS LOGICAL):
        VAR INTEGER[] colours.
        VAR INTEGER tileSize = DraughtsLayout:Tile().
        VAR DECIMAL mid = (tileSize - 1) / 2.
        VAR DECIMAL radius = DiscRadius().
        VAR DECIMAL shadowShift = (IF plLifted THEN 4 ELSE 2).
        VAR DECIMAL shadowSoft = (IF plLifted THEN 4 ELSE 3).
        VAR DECIMAL shadowStrength = (IF plLifted THEN 0.45 ELSE 0.35).
        VAR INTEGER lightTone.
        VAR INTEGER darkTone.
        VAR INTEGER rimTone.
        VAR INTEGER ringTone.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR DECIMAL dx.
        VAR DECIMAL dy.
        VAR DECIMAL dist.
        VAR DECIMAL cover.
        VAR DECIMAL spot.
        VAR DECIMAL part.
        VAR INTEGER shade.
        VAR INTEGER tone.
        VAR INTEGER pixel.
        VAR LOGICAL king = (piPiece MODULO 2 = 0).
        IF piPiece < 1 OR piPiece > 4 THEN UNDO, THROW NEW GridException("A piece is 1 to 4, not " + STRING(piPiece)).
        IF piPiece <= 2 THEN DO:
            lightTone = DraughtsLook:Colour(DraughtsTint:BlackLight).
            darkTone = DraughtsLook:Colour(DraughtsTint:BlackDark).
            rimTone = DraughtsLook:Colour(DraughtsTint:BlackRim).
            ringTone = DraughtsLook:Colour(DraughtsTint:BlackRing).
        END.
        ELSE DO:
            lightTone = DraughtsLook:Colour(DraughtsTint:WhiteLight).
            darkTone = DraughtsLook:Colour(DraughtsTint:WhiteDark).
            rimTone = DraughtsLook:Colour(DraughtsTint:WhiteRim).
            ringTone = DraughtsLook:Colour(DraughtsTint:WhiteRing).
        END.
        EXTENT(colours) = tileSize * tileSize.
        DO y = 0 TO tileSize - 1:
            DO x = 0 TO tileSize - 1:
                dx = x - mid.
                dy = y - mid.
                pixel = piBackdrop.
                /* the shadow: a soft disc a little below the piece */
                dist = SQRT(dx * dx + (dy - shadowShift) * (dy - shadowShift)).
                part = MAXIMUM(0, MINIMUM(1, (radius + shadowSoft - dist) / shadowSoft)).
                IF part > 0 THEN pixel = ColourMath:Mix(pixel, 0, INTEGER(ROUND(part * shadowStrength * 100, 0)), 100).
                /* the disc */
                dist = SQRT(dx * dx + dy * dy).
                cover = MAXIMUM(0, MINIMUM(1, radius + 0.5 - dist)).
                IF cover > 0 THEN DO:
                    spot = SQRT((dx + 4.5) * (dx + 4.5) + (dy + 5.5) * (dy + 5.5)).
                    shade = INTEGER(ROUND(MINIMUM(1, spot / (radius * 1.7)) * 100, 0)).
                    tone = ColourMath:Mix(lightTone, darkTone, shade, 100).
                    IF dist > radius - 2.2 THEN
                        tone = ColourMath:Mix(tone, rimTone, INTEGER(ROUND(MINIMUM(1, (dist - (radius - 2.2)) / 2.2) * 70, 0)), 100).
                    part = ABSOLUTE(dist - radius * 0.62).
                    IF part < 1 THEN tone = ColourMath:Mix(tone, ringTone, INTEGER(ROUND((1 - part) * 35, 0)), 100).
                    IF king AND InCrown(dx, dy + 1) THEN
                        tone = ColourMath:Mix(DraughtsLook:Colour(DraughtsTint:GoldLight), DraughtsLook:Colour(DraughtsTint:GoldDark),
                                              INTEGER(ROUND(MAXIMUM(0, MINIMUM(1, (dy + 1 + 5.5) / 11)) * 100, 0)), 100).
                    pixel = ColourMath:Mix(pixel, tone, INTEGER(ROUND(cover * 100, 0)), 100).
                END.
                colours[y * tileSize + x + 1] = pixel.
            END.
        END.
        RETURN NEW PixelStamp(tileSize, tileSize, colours).
    END METHOD.

    /* The little dot that marks a square a picked piece can go to, on a square of the colour piBackdrop. */
    METHOD PUBLIC STATIC PixelStamp Dot(INPUT piBackdrop AS INTEGER):
        VAR INTEGER[] colours.
        VAR INTEGER tileSize = DraughtsLayout:Tile().
        VAR DECIMAL mid = (tileSize - 1) / 2.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR DECIMAL cover.
        EXTENT(colours) = tileSize * tileSize.
        DO y = 0 TO tileSize - 1:
            DO x = 0 TO tileSize - 1:
                cover = MAXIMUM(0, MINIMUM(1, 5.5 + 0.5 - SQRT((x - mid) * (x - mid) + (y - mid) * (y - mid)))).
                colours[y * tileSize + x + 1] = ColourMath:Mix(piBackdrop, DraughtsLook:Colour(DraughtsTint:Dot), INTEGER(ROUND(cover * 75, 0)), 100).
            END.
        END.
        RETURN NEW PixelStamp(tileSize, tileSize, colours).
    END METHOD.

    /* True when a point, in pixels from the middle of a disc, is inside the crown: a band across the
       bottom and three points above it. */
    METHOD PUBLIC STATIC LOGICAL InCrown(INPUT pdX AS DECIMAL, INPUT pdY AS DECIMAL):
        IF pdY >= 2 AND pdY <= 5.5 AND ABSOLUTE(pdX) <= 6.75 THEN RETURN TRUE.
        IF pdY < -5.5 OR pdY >= 2 THEN RETURN FALSE.
        RETURN ABSOLUTE(pdX) <= (pdY + 6) * 0.3
            OR ABSOLUTE(pdX - 4.5) <= (pdY + 6) * 0.3
            OR ABSOLUTE(pdX + 4.5) <= (pdY + 6) * 0.3.
    END METHOD.

END CLASS.
