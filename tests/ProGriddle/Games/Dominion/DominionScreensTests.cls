/* The screens that are not the table: where their buttons are, what the setup chooses and deals, how the screen state follows the game, and
   what the screens count and draw. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionScreensTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE Grid mGrid.
    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionFrontScreens mFront.
    VAR PRIVATE DominionInfoScreens mInfo.

    @Setup.
    METHOD PUBLIC VOID BuildScreens():
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mUi = NEW DominionUi().
        mUi:Choices:Apply(mGame, mUi, "Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
        mGrid = NEW Grid(NEW ArrayStore(800, 480, "view,kind,back")).
        mCanvas = NEW PixelCanvas(mGrid).
        mBank = NEW StampBank().
        mWidgets = NEW DominionWidgets(mCanvas, mBank).
        mFront = NEW DominionFrontScreens(mCanvas, mBank, mWidgets, mGame, mUi).
        mInfo = NEW DominionInfoScreens(mCanvas, mBank, mWidgets, mGame, mUi).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseScreens():
        IF VALID-OBJECT(mBank) THEN mBank:Dispose().
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
    END METHOD.

    METHOD PRIVATE VOID DrawFront():
        mCanvas:BeginBatch().
        mFront:Draw().
        mCanvas:EndBatch().
    END METHOD.

    METHOD PRIVATE VOID DrawInfo():
        mCanvas:BeginBatch().
        mInfo:Draw().
        mCanvas:EndBatch().
    END METHOD.

    METHOD PRIVATE LOGICAL OutlinedAt(INPUT poBox AS DominionBox):
        RETURN mCanvas:ColourAt(poBox:X, poBox:Y) = DominionLook:Colour(DominionTint:Ink).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ApplyingTheChoicesSeatsTheOpponentsAndDealsAtTheChosenPace():
        mUi:Choices:Opponents = 3.
        mUi:Choices:Pace = DominionPace:Fast.
        mUi:Choices:Apply(mGame, mUi, "").
        Assert:Equals(4, mGame:World:PlayerCount).
        Assert:Equals("You", mGame:World:PlayerAt(1):PlayerName).
        Assert:Equals("Dominique", mGame:World:PlayerAt(2):PlayerName).
        Assert:Equals("Radomir", mGame:World:PlayerAt(4):PlayerName).
        Assert:IsTrue(mGame:IsHuman(1)).
        Assert:IsFalse(mGame:IsHuman(2)).
        Assert:Equals(250, mGame:PaceMs).
        Assert:Equals(17, mGame:World:SupplyTotal).
        Assert:IsTrue(mUi:Mode = DominionMode:Table).
        Assert:IsTrue(mUi:FaceOf(4) = DominionFace:Scheming).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheLevelDecidesTheNameAndFaceAndASecondOfALevelIsNumbered():
        VAR DominionChoices choices = NEW DominionChoices().
        VAR INTEGER before = choices:Version.
        Assert:Equals(1, choices:Opponents).
        Assert:IsTrue(choices:LevelOf(3) = DominionLevel:Medium).
        Assert:Equals("Valdomiro", choices:NameOf(3)).
        choices:SetLevel(3, DominionLevel:Easy).
        Assert:Equals("Dominique 2", choices:NameOf(3)).
        Assert:IsTrue(choices:FaceOf(3) = DominionFace:Cautious).
        Assert:IsTrue(choices:Version > before).
        Assert:Equals(500, choices:PaceMs()).
        choices:Pace = DominionPace:Instant.
        Assert:Equals(0, choices:PaceMs()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PagesPutTheirButtonsAndChipsWhereTheyCanBeClicked():
        Assert:IsTrue(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:StartGame):Holds(684, 432)).
        Assert:IsFalse(VALID-OBJECT(DominionPages:ButtonBox(DominionMode:Help, DominionButton:Resume))).
        Assert:IsTrue(DominionPages:OpponentChip(2):Holds(154, 56)).
        Assert:IsTrue(DominionPages:LevelChip(2, 1):Holds(74, 176)).
        Assert:IsTrue(DominionPages:PaceChip(4):Holds(412, 362)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheViewGoesToTheTurnPlayerAndToAHumanWhoIsAsked():
        mGame:World:ActiveSeat = 2.
        mUi:Follow(mGame).
        Assert:Equals(2, mUi:ViewedSeat).
        /* a click on a plate stays until the turn or the question changes */
        mUi:ViewedSeat = 1.
        mUi:Follow(mGame).
        Assert:Equals(1, mUi:ViewedSeat).
        mUi:ViewedSeat = 2.
        mGame:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Militia), 1, 1, 1, 0, "x").
        mUi:Follow(mGame).
        Assert:Equals(1, mUi:ViewedSeat).
        mUi:Picks = "2".
        mGame:World:ClearAsk().
        mUi:Follow(mGame).
        Assert:Equals("", mUi:Picks).
        Assert:Equals(2, mUi:ViewedSeat).
        mUi:ForgetGame().
        Assert:Equals(1, mUi:ViewedSeat).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AFinishedGameShowsTheEndAndTheComputersWaitOnOtherScreens():
        mUi:Follow(mGame).
        Assert:IsFalse(mGame:Held).
        mUi:Mode = DominionMode:Help.
        mUi:Follow(mGame).
        Assert:IsTrue(mGame:Held).
        mGame:World:ActiveSeat = 2.
        mGame:Tick(5000).
        Assert:Equals(2, mGame:World:ActiveSeat).
        Assert:Equals(5, mGame:World:PlayerAt(2):Hand:Total).
        mUi:Mode = DominionMode:Table.
        mGame:World:GameOver = TRUE.
        mUi:Follow(mGame).
        Assert:IsTrue(mUi:Mode = DominionMode:End).
        mGame:Initialise().
        mUi:Follow(mGame).
        Assert:IsTrue(mUi:Mode = DominionMode:Table).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClearingTheSeatsLeavesAnEmptyTableWhoseClockStillRuns():
        mGame:ClearSeats().
        Assert:Equals(0, mGame:World:PlayerCount).
        mGame:Tick(100).
        Assert:Equals(100, mGame:ClockMs).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheScreenStateKeepsWhereToGoBackToAndWhatTheViewerShows():
        VAR INTEGER before = mUi:Version.
        mUi:ReturnMode = DominionMode:Setup.
        mUi:ShowBasics = TRUE.
        mUi:Viewing = DominionViewing:Discard.
        mUi:ViewerSeat = 2.
        mUi:ViewerPage = 0.
        Assert:IsTrue(mUi:ReturnMode = DominionMode:Setup).
        Assert:IsTrue(mUi:ShowBasics).
        Assert:Equals(2, mUi:ViewerSeat).
        Assert:Equals(1, mUi:ViewerPage).
        Assert:IsTrue(mUi:Version > before).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTitleBlinksAndTheSetupAndEndScreensDrawTheirButtons():
        mUi:Mode = DominionMode:Title.
        mUi:NowMs = 100.
        Assert:IsTrue(mFront:PromptLit()).
        mUi:NowMs = 700.
        Assert:IsFalse(mFront:PromptLit()).
        DrawFront().
        mUi:Mode = DominionMode:Setup.
        DrawFront().
        Assert:IsTrue(OutlinedAt(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:StartGame))).
        mUi:Mode = DominionMode:End.
        mGame:World:GameOver = TRUE.
        DrawFront().
        Assert:IsTrue(OutlinedAt(DominionPages:ButtonBox(DominionMode:End, DominionButton:PlayAgain))).
        Assert:Equals("THREE PILES OF THE SUPPLY ARE EMPTY", mFront:EndReason()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DetailsShowTheKingdomOrTheBasicCards():
        Assert:Equals(INTEGER(CardKind:Cellar), mInfo:DetailsCard(1)).
        Assert:Equals(INTEGER(CardKind:CouncilRoom), mInfo:DetailsCard(10)).
        mUi:ShowBasics = TRUE.
        Assert:Equals(INTEGER(CardKind:Copper), mInfo:DetailsCard(1)).
        Assert:IsTrue(mInfo:DetailsCard(8) = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheViewerCountsItsPileAndPagesItInTwentySevens():
        VAR INTEGER i.
        Assert:Equals(0, mInfo:ViewedTotal()).
        Assert:Equals(1, mInfo:ViewerPages()).
        mUi:Viewing = DominionViewing:Owned.
        mUi:ViewerSeat = 2.
        Assert:Equals(10, mInfo:ViewedTotal()).
        Assert:Equals(3, mInfo:ViewedCountOf(INTEGER(CardKind:Estate))).
        DO i = 1 TO 20:
            mGame:World:PlayerAt(2):Discard:AddCard(INTEGER(CardKind:Copper)).
        END.
        Assert:Equals(2, mInfo:ViewerPages()).
        mUi:Viewing = DominionViewing:Discard.
        Assert:Equals(20, mInfo:ViewedTotal()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HelpPauseAndViewerDrawTheirButtons():
        mUi:Mode = DominionMode:Help.
        DrawInfo().
        Assert:IsTrue(OutlinedAt(DominionPages:ButtonBox(DominionMode:Help, DominionButton:Back))).
        mUi:Mode = DominionMode:Paused.
        DrawInfo().
        Assert:IsTrue(OutlinedAt(DominionPages:ButtonBox(DominionMode:Paused, DominionButton:Resume))).
        mUi:Mode = DominionMode:Viewer.
        DrawInfo().
        Assert:IsTrue(OutlinedAt(DominionPages:ButtonBox(DominionMode:Viewer, DominionButton:Close))).
        mUi:Mode = DominionMode:Details.
        DrawInfo().
        Assert:IsTrue(OutlinedAt(DominionPages:ButtonBox(DominionMode:Details, DominionButton:Back))).
    END METHOD.

END CLASS.
