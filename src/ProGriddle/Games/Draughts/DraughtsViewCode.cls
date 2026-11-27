/* What the "view" layer of a draughts grid holds for each cell: one number that says what to draw,
   kept up to date by the game after every change. A cell holds INTEGER(DraughtsViewCode:BlackMan)
   and so on. Light squares are never played on. Target marks an empty square the picked piece can
   go to next, and Trail the squares the last move left or passed over. */
ENUM ProGriddle.Games.Draughts.DraughtsViewCode:

    DEFINE ENUM Light = 0
                Dark
                Target
                Trail
                BlackMan
                BlackKing
                WhiteMan
                WhiteKing
                PickedBlackMan
                PickedBlackKing
                PickedWhiteMan
                PickedWhiteKing.

END ENUM.
