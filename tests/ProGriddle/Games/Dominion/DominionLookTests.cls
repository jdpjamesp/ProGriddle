/* The generated colours of Dominion: the canvas size and the single colours and tone rows as the design gives them. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionLookTests:

    @Test.
    METHOD PUBLIC VOID TheCanvasIsEightHundredByFourEighty():
        Assert:Equals(800, DominionLook:Width()).
        Assert:Equals(480, DominionLook:Height()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASingleColourIsItsHexValueFromTheDesign():
        Assert:Equals(INTEGER(0x21171A), DominionLook:Colour(DominionTint:Desk)).
        Assert:Equals(INTEGER(0xF2E6C8), DominionLook:Colour(DominionTint:Text)).
        Assert:Equals(INTEGER(0x2A1A1C), DominionLook:Colour(DominionTint:Ink)).
        Assert:Equals(INTEGER(0xFFD15C), DominionLook:Colour(DominionTint:Glow)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APictureColourHasItsOwnName():
        Assert:Equals(INTEGER(0xC9DDD8), DominionLook:Colour(DominionTint:PicSky)).
        Assert:Equals(INTEGER(0x46612D), DominionLook:Colour(DominionTint:PicLeafDark)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AToneIsTheNthColourOfARowFromHighlightToEdge():
        Assert:Equals(INTEGER(0xFFF0B8), DominionLook:Tone(DominionRow:Treasure, 1)).
        Assert:Equals(INTEGER(0xDDA43A), DominionLook:Tone(DominionRow:Treasure, 3)).
        Assert:Equals(INTEGER(0x5E3A16), DominionLook:Tone(DominionRow:Treasure, 5)).
        Assert:Equals(INTEGER(0x4E7FC8), DominionLook:Tone(DominionRow:Seat1, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ATonePastFiveOrBelowOneIsRefused():
        VAR LOGICAL low.
        VAR LOGICAL high.
        DO ON ERROR UNDO, THROW:
            DominionLook:Tone(DominionRow:Lit, 0).
            CATCH e AS GridException:
                low = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            DominionLook:Tone(DominionRow:Lit, 6).
            CATCH e AS GridException:
                high = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(low).
        Assert:IsTrue(high).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheLastTintAndTheLastRowAreThere():
        Assert:IsTrue(DominionLook:Colour(DominionTint:Confetti4) > 0).
        Assert:Equals(INTEGER(0x4A3418), DominionLook:Tone(DominionRow:Brass, 5)).
    END METHOD.

END CLASS.
