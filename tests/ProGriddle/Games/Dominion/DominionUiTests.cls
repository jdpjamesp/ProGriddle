/* The screen state: the screen mode, the viewed seat, the hover with its wait for the zoom card, the picks, the hint line message and the faces. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionUiTests:

    VAR PRIVATE DominionUi mUi.

    @Setup.
    METHOD PUBLIC VOID BuildUi():
        mUi = NEW DominionUi().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANewScreenIsOnTheTableViewingSeatOneWithNothingUnderThePointer():
        Assert:IsTrue(mUi:Mode = DominionMode:Table).
        Assert:Equals(1, mUi:ViewedSeat).
        Assert:IsTrue(mUi:HoverTarget = DominionTarget:Nothing).
        Assert:Equals("", mUi:Picks).
        Assert:IsFalse(mUi:HasHint()).
        Assert:IsFalse(mUi:ZoomShows()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChangingTheModeRaisesTheVersion():
        VAR INTEGER before = mUi:Version.
        mUi:Mode = DominionMode:Details.
        Assert:IsTrue(mUi:Mode = DominionMode:Details).
        Assert:IsTrue(mUi:Version > before).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheViewedSeatIsOneToFourAndOnlyAChangeRaisesTheVersion():
        VAR INTEGER before.
        VAR LOGICAL refused.
        mUi:ViewedSeat = 3.
        Assert:Equals(3, mUi:ViewedSeat).
        before = mUi:Version.
        mUi:ViewedSeat = 3.
        Assert:Equals(before, mUi:Version).
        DO ON ERROR UNDO, THROW:
            mUi:ViewedSeat = 5.
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HoverRemembersWhatAndWhenAndTheSameHoverChangesNothing():
        VAR INTEGER before.
        mUi:NowMs = 1000.
        mUi:Hover(DominionTarget:HandCard, 3).
        Assert:IsTrue(mUi:HoverTarget = DominionTarget:HandCard).
        Assert:Equals(3, mUi:HoverIndex).
        Assert:Equals(1000, mUi:HoverSince).
        before = mUi:Version.
        mUi:NowMs = 1200.
        mUi:Hover(DominionTarget:HandCard, 3).
        Assert:Equals(before, mUi:Version).
        Assert:Equals(1000, mUi:HoverSince).
        mUi:Hover(DominionTarget:HandCard, 4).
        Assert:Equals(1200, mUi:HoverSince).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheZoomCardShowsAfterAQuarterSecondOnACardAndNeverOnAButton():
        mUi:NowMs = 1000.
        mUi:Hover(DominionTarget:SupplyPile, INTEGER(CardKind:Smithy)).
        mUi:NowMs = 1249.
        Assert:IsFalse(mUi:ZoomShows()).
        mUi:NowMs = 1250.
        Assert:IsTrue(mUi:ZoomShows()).
        mUi:Hover(DominionTarget:Button, INTEGER(DominionButton:Main)).
        mUi:NowMs = 5000.
        Assert:IsFalse(mUi:ZoomShows()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APickChangeRaisesTheVersionButTheSamePicksDoNot():
        VAR INTEGER before.
        mUi:Picks = "2,4".
        Assert:Equals("2,4", mUi:Picks).
        before = mUi:Version.
        mUi:Picks = "2,4".
        Assert:Equals(before, mUi:Version).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AHintShowsForTheTimeGivenAndThenGoes():
        mUi:NowMs = 100.
        mUi:Say("WAIT FOR DOMINIQUE", 2000).
        Assert:IsTrue(mUi:HasHint()).
        Assert:Equals("WAIT FOR DOMINIQUE", mUi:HintText).
        Assert:Equals(2100, mUi:HintUntil).
        mUi:NowMs = 2099.
        Assert:IsTrue(mUi:HasHint()).
        mUi:NowMs = 2100.
        Assert:IsFalse(mUi:HasHint()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EachSeatHasADefaultFaceAndItCanBeChanged():
        VAR LOGICAL refused.
        Assert:IsTrue(mUi:FaceOf(1) = DominionFace:You).
        Assert:IsTrue(mUi:FaceOf(2) = DominionFace:Greedy).
        Assert:IsTrue(mUi:FaceOf(3) = DominionFace:Cautious).
        Assert:IsTrue(mUi:FaceOf(4) = DominionFace:Scheming).
        mUi:SetFace(2, DominionFace:Cautious).
        Assert:IsTrue(mUi:FaceOf(2) = DominionFace:Cautious).
        DO ON ERROR UNDO, THROW:
            mUi:FaceOf(0).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

END CLASS.
