USING OpenEdge.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsLookTests:

    @Test.
    METHOD PUBLIC VOID TextSymbolsHaveOneCharacterPerViewCode():
        Assert:Equals(12, LENGTH(DraughtsLook:TextSymbols())).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryTintIsAColourNumber():
        VAR INTEGER i.
        DO i = 0 TO 22:
            Assert:IsTrue(DraughtsLook:Colour(DraughtsTint:GetEnum(i)) >= 0).
            Assert:IsTrue(DraughtsLook:Colour(DraughtsTint:GetEnum(i)) <= 16777215).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSquaresAndThePiecesCanBeToldApart():
        Assert:IsTrue(DraughtsLook:Colour(DraughtsTint:LightSquare) <> DraughtsLook:Colour(DraughtsTint:DarkSquare)).
        Assert:IsTrue(DraughtsLook:Colour(DraughtsTint:DarkSquare) <> DraughtsLook:Colour(DraughtsTint:LastSquare)).
        Assert:IsTrue(DraughtsLook:Colour(DraughtsTint:DarkSquare) <> DraughtsLook:Colour(DraughtsTint:PickedSquare)).
        Assert:IsTrue(ColourMath:Red(DraughtsLook:Colour(DraughtsTint:BlackDark)) < ColourMath:Red(DraughtsLook:Colour(DraughtsTint:WhiteLight))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ViewCodesAreInTheOrderTheSymbolsUse():
        Assert:Equals(0, INTEGER(DraughtsViewCode:Light)).
        Assert:Equals(4, INTEGER(DraughtsViewCode:BlackMan)).
        Assert:Equals(8, INTEGER(DraughtsViewCode:PickedBlackMan)).
        Assert:Equals(11, INTEGER(DraughtsViewCode:PickedWhiteKing)).
    END METHOD.

END CLASS.
