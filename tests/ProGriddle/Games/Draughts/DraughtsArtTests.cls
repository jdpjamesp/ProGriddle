USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsArtTests:

    METHOD PRIVATE INTEGER DarkBack():
        RETURN DraughtsLook:Colour(DraughtsTint:DarkSquare).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APieceIsOneTileBigAndItsCornerIsTheSquare():
        VAR PixelStamp s = DraughtsArt:Piece(1, DarkBack(), FALSE).
        Assert:Equals(36, s:Width).
        Assert:Equals(36, s:Height).
        Assert:Equals(DarkBack(), s:ColourAt(0, 0)).
        Assert:Equals(DarkBack(), s:ColourAt(35, 0)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABlackManIsDarkAndAWhiteManIsLight():
        VAR PixelStamp black = DraughtsArt:Piece(1, DarkBack(), FALSE).
        VAR PixelStamp white = DraughtsArt:Piece(3, DarkBack(), FALSE).
        Assert:IsTrue(ColourMath:Red(black:ColourAt(18, 18)) < 100).
        Assert:IsTrue(ColourMath:Red(white:ColourAt(18, 18)) > 200).
        black:Dispose().
        white:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheLightFallsOnTheTopLeftOfADisc():
        VAR PixelStamp white = DraughtsArt:Piece(3, DarkBack(), FALSE).
        Assert:IsTrue(ColourMath:Red(white:ColourAt(12, 12)) > ColourMath:Red(white:ColourAt(24, 24))).
        white:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AKingWearsAGoldCrownAndAManDoesNot():
        VAR PixelStamp king = DraughtsArt:Piece(2, DarkBack(), FALSE).
        VAR PixelStamp man = DraughtsArt:Piece(1, DarkBack(), FALSE).
        Assert:IsTrue(ColourMath:Red(king:ColourAt(17, 21)) > 200).
        Assert:IsTrue(ColourMath:Blue(king:ColourAt(17, 21)) < 100).
        Assert:IsTrue(ColourMath:Red(man:ColourAt(17, 21)) < 120).
        king:Dispose().
        man:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheEdgeOfADiscIsBlendedIntoTheSquare():
        VAR PixelStamp white = DraughtsArt:Piece(3, DarkBack(), FALSE).
        /* a pixel right on the edge is neither the square nor the disc */
        Assert:IsTrue(white:ColourAt(18, 3) <> DarkBack()).
        Assert:IsTrue(white:ColourAt(18, 3) <> white:ColourAt(18, 18)).
        white:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ALiftedPieceCastsALongerDarkerShadow():
        VAR PixelStamp flat = DraughtsArt:Piece(3, DarkBack(), FALSE).
        VAR PixelStamp lifted = DraughtsArt:Piece(3, DarkBack(), TRUE).
        Assert:IsTrue(ColourMath:Red(lifted:ColourAt(17, 35)) < ColourMath:Red(flat:ColourAt(17, 35))).
        flat:Dispose().
        lifted:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APieceTakesTheColourOfItsSquareAtTheCorners():
        VAR PixelStamp s = DraughtsArt:Piece(4, DraughtsLook:Colour(DraughtsTint:PickedSquare), TRUE).
        Assert:Equals(DraughtsLook:Colour(DraughtsTint:PickedSquare), s:ColourAt(0, 0)).
        s:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OnlyPiecesOneToFourExist():
        VAR INTEGER caught.
        DO ON ERROR UNDO, THROW:
            DraughtsArt:Piece(0, DarkBack(), FALSE).
            CATCH e1 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            DraughtsArt:Piece(5, DarkBack(), FALSE).
            CATCH e2 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        Assert:Equals(2, caught).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheDotIsASmallLightCircleInTheMiddle():
        VAR PixelStamp dot = DraughtsArt:Dot(DarkBack()).
        Assert:Equals(DarkBack(), dot:ColourAt(0, 0)).
        Assert:Equals(DarkBack(), dot:ColourAt(18, 5)).
        Assert:IsTrue(ColourMath:Red(dot:ColourAt(18, 18)) > ColourMath:Red(DarkBack()) + 60).
        dot:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheCrownHasAThreePointedTopAndABand():
        Assert:IsTrue(DraughtsArt:InCrown(0, 3)).
        Assert:IsTrue(DraughtsArt:InCrown(6, 4)).
        Assert:IsFalse(DraughtsArt:InCrown(8, 4)).
        Assert:IsTrue(DraughtsArt:InCrown(0, -4)).
        Assert:IsTrue(DraughtsArt:InCrown(4.5, -4)).
        Assert:IsFalse(DraughtsArt:InCrown(2.5, -4)).
        Assert:IsFalse(DraughtsArt:InCrown(0, 8)).
        Assert:IsFalse(DraughtsArt:InCrown(0, -6)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheDiscRadiusFitsInATile():
        Assert:IsTrue(DraughtsArt:DiscRadius() * 2 < DraughtsLayout:Tile()).
    END METHOD.

END CLASS.
