USING OpenEdge.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsLayoutTests:

    @Test.
    METHOD PUBLIC VOID TheBoardIsEightTilesWithAMarginAndAFooter():
        Assert:Equals(36, DraughtsLayout:Tile()).
        Assert:Equals(288, DraughtsLayout:BoardSize()).
        Assert:Equals(16, DraughtsLayout:BoardLeft()).
        Assert:Equals(16, DraughtsLayout:BoardTop()).
        Assert:Equals(320, DraughtsLayout:CanvasWidth()).
        Assert:Equals(318, DraughtsLayout:FooterTop()).
        Assert:Equals(346, DraughtsLayout:CanvasHeight()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APixelOnTheBoardIsAnotherCellOnceItCrossesATileEdge():
        VAR INTEGER cx.
        VAR INTEGER cy.
        Assert:IsTrue(DraughtsLayout:CellOfPixel(16, 16, cx, cy)).
        Assert:Equals(0, cx).
        Assert:Equals(0, cy).
        Assert:IsTrue(DraughtsLayout:CellOfPixel(51, 52, cx, cy)).
        Assert:Equals(0, cx).
        Assert:Equals(1, cy).
        Assert:IsTrue(DraughtsLayout:CellOfPixel(52, 16, cx, cy)).
        Assert:Equals(1, cx).
        Assert:IsTrue(DraughtsLayout:CellOfPixel(303, 303, cx, cy)).
        Assert:Equals(7, cx).
        Assert:Equals(7, cy).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APixelOffTheBoardIsNoCell():
        VAR INTEGER cx.
        VAR INTEGER cy.
        Assert:IsFalse(DraughtsLayout:CellOfPixel(15, 100, cx, cy)).
        Assert:Equals(-1, cx).
        Assert:Equals(-1, cy).
        Assert:IsFalse(DraughtsLayout:CellOfPixel(100, 304, cx, cy)).
        Assert:IsFalse(DraughtsLayout:CellOfPixel(304, 100, cx, cy)).
        Assert:IsFalse(DraughtsLayout:CellOfPixel(100, 330, cx, cy)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMiddleOfACellIsInThatCell():
        VAR INTEGER cx.
        VAR INTEGER cy.
        VAR INTEGER i.
        DO i = 0 TO 7:
            Assert:IsTrue(DraughtsLayout:CellOfPixel(DraughtsLayout:CentreX(i), DraughtsLayout:CentreY(7 - i), cx, cy)).
            Assert:Equals(i, cx).
            Assert:Equals(7 - i, cy).
        END.
    END METHOD.

END CLASS.
