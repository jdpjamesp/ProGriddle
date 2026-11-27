/* How draughts looks: a cool slate and teal board, shaded discs with a soft shadow and a gold crown on
   a king, a calm page behind. Every colour is a DraughtsTint, turned into a colour number (0xRRGGBB) by
   Colour. TextSymbols is for drawing the game's own grid as text in tests. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsLook FINAL:

    METHOD PUBLIC STATIC INTEGER Colour(INPUT poTint AS DraughtsTint):
        CASE poTint:
            WHEN DraughtsTint:Page THEN RETURN ColourMath:FromHex("161A21").
            WHEN DraughtsTint:Edge THEN RETURN ColourMath:FromHex("0E1116").
            WHEN DraughtsTint:LightSquare THEN RETURN ColourMath:FromHex("DDE5EE").
            WHEN DraughtsTint:DarkSquare THEN RETURN ColourMath:FromHex("4F6D8C").
            WHEN DraughtsTint:LastSquare THEN RETURN ColourMath:FromHex("5E8F8B").
            WHEN DraughtsTint:PickedSquare THEN RETURN ColourMath:FromHex("D9A441").
            WHEN DraughtsTint:Dot THEN RETURN ColourMath:FromHex("EEF3F8").
            WHEN DraughtsTint:BlackLight THEN RETURN ColourMath:FromHex("5C626C").
            WHEN DraughtsTint:BlackDark THEN RETURN ColourMath:FromHex("1A1D22").
            WHEN DraughtsTint:BlackRim THEN RETURN ColourMath:FromHex("0B0C0E").
            WHEN DraughtsTint:BlackRing THEN RETURN ColourMath:FromHex("8B919B").
            WHEN DraughtsTint:WhiteLight THEN RETURN ColourMath:FromHex("FFFFFF").
            WHEN DraughtsTint:WhiteDark THEN RETURN ColourMath:FromHex("D5DAE0").
            WHEN DraughtsTint:WhiteRim THEN RETURN ColourMath:FromHex("9BA3AE").
            WHEN DraughtsTint:WhiteRing THEN RETURN ColourMath:FromHex("A8B0BB").
            WHEN DraughtsTint:GoldLight THEN RETURN ColourMath:FromHex("FFD76A").
            WHEN DraughtsTint:GoldDark THEN RETURN ColourMath:FromHex("D99A1E").
            WHEN DraughtsTint:Ink THEN RETURN ColourMath:FromHex("D5DCE6").
            WHEN DraughtsTint:InkDim THEN RETURN ColourMath:FromHex("7F8A99").
            WHEN DraughtsTint:BarTrack THEN RETURN ColourMath:FromHex("262C36").
            WHEN DraughtsTint:BarFill THEN RETURN ColourMath:FromHex("4FB3A5").
            WHEN DraughtsTint:Digits THEN RETURN ColourMath:FromHex("6A87A5").
            WHEN DraughtsTint:Plate THEN RETURN ColourMath:FromHex("20262F").
            OTHERWISE UNDO, THROW NEW GridException("There is no such tint").
        END CASE.
    END METHOD.

    /* One character per view code (see DraughtsViewCode), for drawing a grid as text in tests: _ a light
       square, . a dark one, + a target, - the trail, b a black man, k a black king, w a white man, q a
       white king, and the digits 1 to 4 for a picked black man, black king, white man and white king. */
    METHOD PUBLIC STATIC CHARACTER TextSymbols():
        RETURN "_.+-bkwq1234".
    END METHOD.

END CLASS.
