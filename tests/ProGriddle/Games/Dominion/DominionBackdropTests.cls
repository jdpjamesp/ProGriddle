/* The desk: unpacked to the size of the canvas, with the grain, and with the mats of the table or without them. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionBackdropTests:

    VAR PRIVATE PixelBuffer mTable.
    VAR PRIVATE PixelBuffer mTitle.

    @Setup.
    METHOD PUBLIC VOID BuildDesks():
        mTable = DominionBackdrop:Build(TRUE).
        mTitle = DominionBackdrop:Build(FALSE).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseDesks():
        IF VALID-OBJECT(mTable) THEN mTable:Dispose().
        IF VALID-OBJECT(mTitle) THEN mTitle:Dispose().
        mTable = ?.
        mTitle = ?.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheDeskIsTheSizeOfTheCanvasWithADarkTopAndBottomRow():
        Assert:Equals(800, mTable:Width).
        Assert:Equals(480, mTable:Height).
        Assert:Equals(DominionLook:Colour(DominionTint:DeskDark), mTable:ColourAt(300, 0)).
        Assert:Equals(DominionLook:Colour(DominionTint:DeskDark), mTable:ColourAt(300, 479)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryPixelOfTheDeskHasAColour():
        VAR INTEGER x.
        VAR INTEGER y.
        DO y = 0 TO 479 BY 7:
            DO x = 0 TO 799 BY 5:
                Assert:IsTrue(mTable:ColourAt(x, y) >= 0).
                Assert:IsTrue(mTitle:ColourAt(x, y) >= 0).
            END.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSupplyMatIsAnLWithALightTopLeftEdgeAndAMatInside():
        Assert:Equals(DominionLook:Colour(DominionTint:MatLight), mTable:ColourAt(4, 4)).
        Assert:Equals(DominionLook:Colour(DominionTint:Mat), mTable:ColourAt(200, 100)).
        Assert:Equals(DominionLook:Colour(DominionTint:Mat), mTable:ColourAt(40, 300)).
        Assert:IsFalse(mTable:ColourAt(300, 300) = DominionLook:Colour(DominionTint:Mat)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID YourMatRunsAlongTheBottomWithItsOwnLightEdge():
        Assert:Equals(DominionLook:Colour(DominionTint:MatLight), mTable:ColourAt(4, 380)).
        Assert:Equals(DominionLook:Colour(DominionTint:Mat), mTable:ColourAt(400, 430)).
        Assert:Equals(DominionLook:Colour(DominionTint:DeskDark), mTable:ColourAt(795, 475)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTitleDeskHasNoMats():
        VAR INTEGER x.
        VAR INTEGER y.
        DO y = 5 TO 470 BY 11:
            DO x = 5 TO 790 BY 9:
                Assert:IsFalse(mTitle:ColourAt(x, y) = DominionLook:Colour(DominionTint:Mat)).
            END.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ADeskLetterHasItsColourAndAnUnknownOneIsRefused():
        VAR LOGICAL refused.
        Assert:Equals(DominionLook:Colour(DominionTint:MatStud), DominionBackdrop:ColourOf("F")).
        Assert:Equals(DominionLook:Colour(DominionTint:Desk), DominionBackdrop:ColourOf("A")).
        DO ON ERROR UNDO, THROW:
            DominionBackdrop:ColourOf("Z").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

END CLASS.
