/* The fonts of the Dominion design: the 3 x 5 small font and the six extra 5 x 7 glyphs, on top of the house font. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionGlyphsTests:

    @Test.
    METHOD PUBLIC VOID ASmallGlyphIsThreeCellsWideFiveHighWithAnAdvanceOfFour():
        Assert:Equals(3, DominionGlyphs:SmallWidth()).
        Assert:Equals(5, DominionGlyphs:SmallHeight()).
        Assert:Equals(4, DominionGlyphs:SmallAdvance()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSmallGlyphsOfTheDesignAreAsTheDesignDrawsThem():
        Assert:Equals(".#./#.#/###/#.#/#.#", DominionGlyphs:Small("A")).
        Assert:Equals("###/#.#/#.#/#.#/###", DominionGlyphs:Small("0")).
        Assert:Equals("#../.#./..#/.#./#..", DominionGlyphs:Small(">")).
        Assert:Equals(".#./#../#../#../.#.", DominionGlyphs:Small("(")).
        Assert:Equals(".../.../.../.../...", DominionGlyphs:Small(" ")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ALowerCaseLetterGivesTheCapitalsGlyph():
        Assert:Equals(DominionGlyphs:Small("A"), DominionGlyphs:Small("a")).
        Assert:IsTrue(DominionGlyphs:HasSmall("q")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACharacterWithNoSmallGlyphIsDrawnAsAQuestionMark():
        Assert:IsFalse(DominionGlyphs:HasSmall("@")).
        Assert:Equals(DominionGlyphs:Small("?"), DominionGlyphs:Small("@")).
        Assert:IsFalse(DominionGlyphs:HasSmall(?)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SmallTextWidthIsFourCellsALetterLessTheLastGap():
        Assert:Equals(0, DominionGlyphs:SmallTextWidth("")).
        Assert:Equals(3, DominionGlyphs:SmallTextWidth("A")).
        Assert:Equals(47, DominionGlyphs:SmallTextWidth("WOODCUTTER  ")).
        Assert:Equals(39, DominionGlyphs:SmallTextWidth("WOODCUTTER")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSixExtraBigGlyphsAreTheDesignsAndTheRestComeFromTheHouseFont():
        Assert:Equals("....#/....#/...#./..#../.#.../#..../#....", DominionGlyphs:Big("/")).
        Assert:Equals("##.../##..#/...#./..#../.#.../#..##/...##", DominionGlyphs:Big("%")).
        Assert:Equals(PixelFont:Glyph("A"), DominionGlyphs:Big("A")).
        Assert:Equals(PixelFont:Glyph("7"), DominionGlyphs:Big("7")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HasBigIsTrueForTheHouseGlyphsAndTheSixExtraOnes():
        Assert:IsTrue(DominionGlyphs:HasBig("A")).
        Assert:IsTrue(DominionGlyphs:HasBig("/")).
        Assert:IsTrue(DominionGlyphs:HasBig(",")).
        Assert:IsTrue(DominionGlyphs:HasBig("'")).
        Assert:IsTrue(DominionGlyphs:HasBig("(")).
        Assert:IsTrue(DominionGlyphs:HasBig(")")).
        Assert:IsTrue(DominionGlyphs:HasBig("%")).
        Assert:IsFalse(DominionGlyphs:HasBig("@")).
    END METHOD.

END CLASS.
