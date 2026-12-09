/* The Rising Sun additions to the table: the zoomed Prophecy card, its places on the screen, its stamp, the Shadow cards counted in a deck and
   the Prophecy found under the pointer. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingTableTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionInput mClicks.
    VAR PRIVATE Grid mGrid.
    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionTable mTable.

    @Setup.
    METHOD PUBLIC VOID BuildTable():
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mGame:AddPlayer("You", ?).
        mGame:AddPlayer("Bot", NEW BigMoneyBrain("")).
        mGame:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
        mGame:World:ActiveSeat = 1.
        mUi = NEW DominionUi().
        mUi:Choices:Animation = DominionAnimation:Off.
        mClicks = NEW DominionInput(mGame, mUi).
        mGrid = NEW Grid(NEW ArrayStore(800, 480, "view,kind,back")).
        mCanvas = NEW PixelCanvas(mGrid).
        mBank = NEW StampBank().
        mWidgets = NEW DominionWidgets(mCanvas, mBank).
        mTable = NEW DominionTable(mCanvas, mBank, mWidgets, mGame, mUi).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseTable():
        IF VALID-OBJECT(mBank) THEN mBank:Dispose().
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AZoomedLandscapeCardIs256By136():
        Assert:Equals(256, LandscapeCard:ZoomWidth()).
        Assert:Equals(136, LandscapeCard:ZoomHeight()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WrappedBreaksRulesIntoCapitalLinesOfLimitedLength():
        VAR CHARACTER made = LandscapeCard:Wrapped("Gain a Gold|to your hand", 10).
        VAR INTEGER i.
        Assert:Equals("GAIN A|GOLD TO|YOUR HAND", made).
        DO i = 1 TO NUM-ENTRIES(made, "|"):
            Assert:IsTrue(LENGTH(ENTRY(i, made, "|")) <= 10).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WrappedKeepsAWordLongerThanTheLineWhole():
        Assert:Equals("ABCDEFGHIJKL|AB", LandscapeCard:Wrapped("abcdefghijkl ab", 5)).
        Assert:Equals("", LandscapeCard:Wrapped("", 10)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheProphecyZoomIsBuiltToTheSizeOfALandscapeCardWithAndWithoutSuns():
        VAR PixelBuffer waiting = LandscapeCard:ProphecyZoom(ProphecyKind:GreatLeader, 3, 5).
        VAR PixelBuffer inForce = LandscapeCard:ProphecyZoom(ProphecyKind:GreatLeader, 0, 5).
        Assert:Equals(LandscapeCard:ZoomWidth(), waiting:Width).
        Assert:Equals(LandscapeCard:ZoomHeight(), waiting:Height).
        Assert:Equals(LandscapeCard:ZoomWidth(), inForce:Width).
        Assert:Equals(LandscapeCard:ZoomHeight(), inForce:Height).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheProphecyBoxIsAcrossTheLogAndItsZoomIsOverTheCardsInPlay():
        VAR DominionBox strip = DominionLayout:ProphecyBox().
        VAR DominionBox zoom = DominionLayout:ProphecyZoomBox().
        Assert:Equals(216, strip:Wide).
        Assert:Equals(30, strip:High).
        Assert:IsTrue(strip:Holds(600, 270)).
        Assert:IsFalse(strip:Holds(100, 270)).
        Assert:Equals(LandscapeCard:ZoomWidth(), zoom:Wide).
        Assert:Equals(LandscapeCard:ZoomHeight(), zoom:High).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheProphecyAtTableSizeIsALandscapeCardOf108By60():
        VAR PixelBuffer waiting = LandscapeCard:ProphecyTable(ProphecyKind:Progress, 8).
        VAR PixelBuffer inForce = LandscapeCard:ProphecyTable(ProphecyKind:Progress, 0).
        Assert:Equals(108, waiting:Width).
        Assert:Equals(60, waiting:Height).
        Assert:Equals(108, inForce:Width).
        Assert:Equals(60, inForce:Height).
        Assert:IsTrue(mBank:ProphecyTableStamp(ProphecyKind:Progress, 8) = mBank:ProphecyTableStamp(ProphecyKind:Progress, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSetupChipsAndButtonsMoveForRisingSun():
        VAR DominionBox classicChip = DominionPages:KingdomChip(2, DominionVariant:Classic).
        VAR DominionBox risingChip = DominionPages:KingdomChip(4, DominionVariant:RisingSun).
        Assert:Equals(76, classicChip:Y).
        Assert:Equals(414, risingChip:X).
        Assert:Equals(91, risingChip:Y).
        Assert:Equals(118, risingChip:Wide).
        Assert:Equals(420, DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Details, DominionVariant:RisingSun):Y).
        Assert:Equals(306, DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Details, DominionVariant:Classic):Y).
        Assert:Equals(310, DominionPages:ButtonBox(DominionMode:Setup, DominionButton:Shuffle, DominionVariant:RisingSun):X).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AProphecyStampIsMadeOnceKeptAndTheSizeOfTheCard():
        VAR PixelStamp one = mBank:ProphecyStamp(ProphecyKind:Growth, 2, 5).
        VAR PixelStamp two = mBank:ProphecyStamp(ProphecyKind:Growth, 2, 5).
        VAR PixelStamp other = mBank:ProphecyStamp(ProphecyKind:Growth, 1, 5).
        Assert:IsTrue(one = two).
        Assert:IsFalse(one = other).
        Assert:Equals(256, one:Width).
        Assert:Equals(136, one:Height).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ShadowsInCountsOnlyTheShadowCardsOfAZone():
        VAR CardZone zone = NEW CardZone().
        Assert:Equals(0, mTable:ShadowsIn(zone)).
        zone:AddCard(INTEGER(CardKind:Copper)).
        zone:AddCard(INTEGER(CardKind:Ninja)).
        zone:AddCard(INTEGER(CardKind:Tanuki)).
        zone:AddCard(INTEGER(CardKind:Alley)).
        Assert:Equals(3, mTable:ShadowsIn(zone)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HoveringTheProphecyStripTargetsItOnlyInAGameWithAProphecy():
        mClicks:HoverAction(600, 270).
        Assert:IsFalse(mUi:HoverTarget = DominionTarget:Prophecy).
        mGame:World:UseProphecy(ProphecyKind:GreatLeader, 3).
        mClicks:HoverAction(600, 270).
        Assert:IsTrue(mUi:HoverTarget = DominionTarget:Prophecy).
        mClicks:HoverAction(10, 10).
        Assert:IsFalse(mUi:HoverTarget = DominionTarget:Prophecy).
    END METHOD.

END CLASS.
