/* The table screen layout: the positions of the design for the piles, the plates, the buttons, the panels, the hand and the zoom card. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionLayoutTests:

    METHOD PRIVATE LOGICAL Refused(INPUT pcWhat AS CHARACTER):
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            CASE pcWhat:
                WHEN "place" THEN DominionLayout:KingdomX(12).
                WHEN "fixed" THEN DominionLayout:FixedX(INTEGER(CardKind:Smithy)).
                WHEN "plate" THEN DominionLayout:PlateY(5).
                WHEN "hand" THEN DominionLayout:HandCardX(0, 5).
                WHEN "inplay" THEN DominionLayout:InPlayCardX(3, 2).
            END CASE.
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        RETURN refused.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTableCardIsFiftySixByEighty():
        Assert:Equals(56, DominionLayout:CardWide()).
        Assert:Equals(80, DominionLayout:CardHigh()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTenKingdomPilesAreFiveAcrossAndTwoDownFromOneFortyEightSixteen():
        Assert:Equals(148, DominionLayout:KingdomX(1)).
        Assert:Equals(16, DominionLayout:KingdomY(1)).
        Assert:Equals(404, DominionLayout:KingdomX(5)).
        Assert:Equals(16, DominionLayout:KingdomY(5)).
        Assert:Equals(148, DominionLayout:KingdomX(6)).
        Assert:Equals(108, DominionLayout:KingdomY(6)).
        Assert:Equals(404, DominionLayout:KingdomX(10)).
        Assert:Equals(108, DominionLayout:KingdomY(10)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSevenFixedPilesAreInTwoNarrowColumnsWithTheCurseAlone():
        Assert:Equals(8, DominionLayout:FixedX(INTEGER(CardKind:Copper))).
        Assert:Equals(16, DominionLayout:FixedY(INTEGER(CardKind:Copper))).
        Assert:Equals(72, DominionLayout:FixedX(INTEGER(CardKind:Estate))).
        Assert:Equals(16, DominionLayout:FixedY(INTEGER(CardKind:Estate))).
        Assert:Equals(8, DominionLayout:FixedX(INTEGER(CardKind:Silver))).
        Assert:Equals(108, DominionLayout:FixedY(INTEGER(CardKind:Silver))).
        Assert:Equals(72, DominionLayout:FixedX(INTEGER(CardKind:Duchy))).
        Assert:Equals(108, DominionLayout:FixedY(INTEGER(CardKind:Duchy))).
        Assert:Equals(8, DominionLayout:FixedX(INTEGER(CardKind:Gold))).
        Assert:Equals(200, DominionLayout:FixedY(INTEGER(CardKind:Gold))).
        Assert:Equals(72, DominionLayout:FixedX(INTEGER(CardKind:Province))).
        Assert:Equals(200, DominionLayout:FixedY(INTEGER(CardKind:Province))).
        Assert:Equals(40, DominionLayout:FixedX(INTEGER(CardKind:Curse))).
        Assert:Equals(292, DominionLayout:FixedY(INTEGER(CardKind:Curse))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACountBadgeHasItsTopRightCornerAtFiftyEightMinusFourOfTheCard():
        Assert:Equals(55, DominionLayout:BadgeX(8, 1)).
        Assert:Equals(49, DominionLayout:BadgeX(8, 2)).
        Assert:Equals(12, DominionLayout:BadgeY(16)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePlatesAreOneUnderTheOtherFortyFourApart():
        Assert:Equals(476, DominionLayout:PlateX()).
        Assert:Equals(8, DominionLayout:PlateY(1)).
        Assert:Equals(52, DominionLayout:PlateY(2)).
        Assert:Equals(140, DominionLayout:PlateY(4)).
        Assert:Equals(196, DominionLayout:PlateWide()).
        Assert:Equals(40, DominionLayout:PlateHigh()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTrashTheButtonsTheStatusBarAndThePanelsAreWhereTheDesignPutsThem():
        Assert:Equals(728, DominionLayout:TrashX()).
        Assert:Equals(16, DominionLayout:TrashY()).
        Assert:Equals(680, DominionLayout:SideButtonX()).
        Assert:Equals(120, DominionLayout:SupplyButtonY()).
        Assert:Equals(146, DominionLayout:HelpButtonY()).
        Assert:Equals(148, DominionLayout:StatusX()).
        Assert:Equals(196, DominionLayout:StatusY()).
        Assert:Equals(644, DominionLayout:StatusWide()).
        Assert:Equals(48, DominionLayout:StatusHigh()).
        Assert:Equals(664, DominionLayout:ButtonX()).
        Assert:Equals(200, DominionLayout:AutoPlayY()).
        Assert:Equals(221, DominionLayout:MainButtonY()).
        Assert:Equals(148, DominionLayout:InPlayX()).
        Assert:Equals(252, DominionLayout:InPlayY()).
        Assert:Equals(568, DominionLayout:LogX()).
        Assert:Equals(252, DominionLayout:LogY()).
        Assert:Equals(8, DominionLayout:DeckX()).
        Assert:Equals(72, DominionLayout:DiscardX()).
        Assert:Equals(392, DominionLayout:HandY()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CardsInPlayAreSixtyApartAndOverlapEvenlyPastSixToEndAtFourNinetySix():
        Assert:Equals(156, DominionLayout:InPlayCardX(1, 3)).
        Assert:Equals(276, DominionLayout:InPlayCardX(3, 6)).
        Assert:Equals(156, DominionLayout:InPlayCardX(1, 7)).
        Assert:Equals(496, DominionLayout:InPlayCardX(7, 7)).
        Assert:Equals(270, DominionLayout:InPlayCardY()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHandIsSixtyFourApartUpToTenCardsThenSpreadEvenlyWithinTheBar():
        Assert:Equals(148, DominionLayout:HandCardX(1, 5)).
        Assert:Equals(212, DominionLayout:HandCardX(2, 5)).
        Assert:Equals(724, DominionLayout:HandCardX(10, 10)).
        Assert:Equals(148, DominionLayout:HandCardX(1, 12)).
        Assert:Equals(201, DominionLayout:HandCardX(2, 12)).
        Assert:Equals(732, DominionLayout:HandCardX(12, 12)).
        Assert:Equals(732, DominionLayout:HandCardX(20, 20)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheZoomCardHasOnePlaceClearOfTheButtons():
        VAR DominionBox box.
        Assert:Equals(660, DominionLayout:ZoomX()).
        Assert:Equals(246, DominionLayout:ZoomY()).
        /* below the button that ends the phase (19 high), and right of the buttons of a question about the hand */
        Assert:IsTrue(DominionLayout:ZoomY() >= DominionLayout:MainButtonY() + 19).
        box = DominionAsk:ButtonBox(DominionDialog:FromHand, DominionButton:Undo).
        Assert:IsTrue(box:X + box:Wide <= DominionLayout:ZoomX()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlaceOrCardOrSeatThatDoesNotExistIsRefused():
        Assert:IsTrue(Refused("place")).
        Assert:IsTrue(Refused("fixed")).
        Assert:IsTrue(Refused("plate")).
        Assert:IsTrue(Refused("hand")).
        Assert:IsTrue(Refused("inplay")).
    END METHOD.

END CLASS.
