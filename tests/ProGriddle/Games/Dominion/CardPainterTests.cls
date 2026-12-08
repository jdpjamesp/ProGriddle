/* The card painter: card sizes, the frame in the card's type, the picture in its window, the text where the design puts it, the rules text
   wrapping, and the backs. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardPainterTests:

    VAR PRIVATE CardPainter mPainter.

    @Setup.
    METHOD PUBLIC VOID BuildPainter():
        mPainter = NEW CardPainter().
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleasePainter():
        IF VALID-OBJECT(mPainter) THEN mPainter:Dispose().
        mPainter = ?.
    END METHOD.

    METHOD PRIVATE INTEGER InkIn(INPUT poCard AS PixelBuffer, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piW AS INTEGER, INPUT piH AS INTEGER):
        VAR INTEGER x.
        VAR INTEGER y.
        VAR INTEGER found.
        DO y = piY TO piY + piH - 1:
            DO x = piX TO piX + piW - 1:
                IF poCard:ColourAt(x, y) = DominionLook:Colour(DominionTint:Ink) THEN found = found + 1.
            END.
        END.
        RETURN found.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSizesOfTheTwoCards():
        VAR PixelBuffer tableCard = mPainter:TableCard(INTEGER(CardKind:Copper)).
        VAR PixelBuffer zoomCard = mPainter:ZoomCard(INTEGER(CardKind:Copper)).
        Assert:Equals(56, CardPainter:TableWidth()).
        Assert:Equals(80, CardPainter:TableHeight()).
        Assert:Equals(128, CardPainter:ZoomWidth()).
        Assert:Equals(176, CardPainter:ZoomHeight()).
        Assert:Equals(56, tableCard:Width).
        Assert:Equals(80, tableCard:Height).
        Assert:Equals(128, zoomCard:Width).
        Assert:Equals(176, zoomCard:Height).
        tableCard:Dispose().
        zoomCard:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TwoCardsOfOneTypeDoNotShareTheirPixelsAndDisposeIsSafeToRepeat():
        VAR PixelBuffer frameOne = mPainter:TableCard(INTEGER(CardKind:Copper)).
        VAR PixelBuffer frameTwo = mPainter:TableCard(INTEGER(CardKind:Silver)).
        frameOne:SetPixel(28, 1, 12345).
        Assert:IsFalse(frameTwo:ColourAt(28, 1) = 12345).
        frameOne:Dispose().
        frameTwo:Dispose().
        mPainter:Dispose().
        mPainter:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheFrameIsInTheToneRowOfTheCardsMostSpecificType():
        VAR INTEGER card.
        VAR PixelBuffer made.
        DO card = 0 TO CardInfo:LastKingdom():
            made = mPainter:TableCard(card).
            Assert:Equals(DominionLook:Tone(CardInfo:FrameRow(card), 2), made:ColourAt(28, 1)).
            made:Dispose().
        END.
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Militia)) = DominionRow:Attack).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Moat)) = DominionRow:Reaction).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Smithy)) = DominionRow:Action).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Gold)) = DominionRow:Treasure).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Province)) = DominionRow:Victory).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Curse)) = DominionRow:Curse).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheCornersOfARoundCardAreCutAwayAndTheKeylineIsInk():
        VAR PixelBuffer tableCard = mPainter:TableCard(INTEGER(CardKind:Gold)).
        Assert:Equals(-1, tableCard:ColourAt(0, 0)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), tableCard:ColourAt(20, 0)).
        Assert:Equals(DominionLook:Colour(DominionTint:Ink), tableCard:ColourAt(20, 79)).
        tableCard:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThePictureIsInItsWindowAtFourFourteenOnATableCardAndEightTwentySixOnAZoomCard():
        VAR PixelBuffer tableCard = mPainter:TableCard(INTEGER(CardKind:Smithy)).
        VAR PixelBuffer zoomCard = mPainter:ZoomCard(INTEGER(CardKind:Smithy)).
        VAR PixelBuffer tablePicture = SpriteBuffer:Build(DominionSprite:PicSmithyTable, ?).
        VAR PixelBuffer zoomPicture = SpriteBuffer:Build(DominionSprite:PicSmithyZoom, ?).
        Assert:Equals(tablePicture:ColourAt(0, 0), tableCard:ColourAt(4, 14)).
        Assert:Equals(tablePicture:ColourAt(47, 27), tableCard:ColourAt(51, 41)).
        Assert:Equals(zoomPicture:ColourAt(0, 0), zoomCard:ColourAt(8, 26)).
        Assert:Equals(zoomPicture:ColourAt(111, 71), zoomCard:ColourAt(119, 97)).
        tableCard:Dispose().
        zoomCard:Dispose().
        tablePicture:Dispose().
        zoomPicture:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTitleCostAndGlanceAreDrawnInInkWhereTheDesignPutsThem():
        VAR PixelBuffer tableCard = mPainter:TableCard(INTEGER(CardKind:Smithy)).
        Assert:IsTrue(InkIn(tableCard, 3, 6, 50, 5) > 0).
        Assert:IsTrue(InkIn(tableCard, 10, 51, 3, 5) > 0).
        Assert:IsTrue(InkIn(tableCard, 20, 47, 32, 12) > 0).
        tableCard:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryCardPaintsAtBothSizesWithoutError():
        VAR INTEGER card.
        VAR PixelBuffer made.
        DO card = 0 TO CardInfo:LastKingdom():
            made = mPainter:TableCard(card).
            made:Dispose().
            made = mPainter:ZoomCard(card).
            Assert:IsTrue(InkIn(made, 26, 9, 94, 10) > 0).
            made:Dispose().
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheZoomCardShowsTheRulesTextTheTreasureValueAndThePoints():
        VAR PixelBuffer actionCard = mPainter:ZoomCard(INTEGER(CardKind:Smithy)).
        VAR PixelBuffer treasure = mPainter:ZoomCard(INTEGER(CardKind:Gold)).
        VAR PixelBuffer victory = mPainter:ZoomCard(INTEGER(CardKind:Province)).
        Assert:IsTrue(InkIn(actionCard, 5, 101, 118, 56) > 0).
        Assert:IsTrue(InkIn(treasure, 5, 104, 118, 30) > 0).
        Assert:IsTrue(InkIn(treasure, 5, 136, 118, 10) > 0).
        Assert:IsTrue(InkIn(victory, 5, 104, 118, 30) > 0).
        actionCard:Dispose().
        treasure:Dispose().
        victory:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APlusLineIsKeptWholeAndTheRestIsWrappedAtNineteenLettersWithAGapBetween():
        Assert:Equals("+1 CARD|+2 ACTIONS", CardPainter:RulesLines("+1 Card|+2 Actions")).
        Assert:Equals("+1 ACTION||DISCARD ANY NUMBER|OF CARDS, THEN DRAW|THAT MANY.", CardPainter:RulesLines(CardInfo:RulesText(INTEGER(CardKind:Cellar)))).
        Assert:Equals("+4 CARDS|+1 BUY||EACH OTHER PLAYER|DRAWS A CARD.", CardPainter:RulesLines(CardInfo:RulesText(INTEGER(CardKind:CouncilRoom)))).
        Assert:Equals("GAIN A CARD COSTING|UP TO 4 COINS.", CardPainter:RulesLines(CardInfo:RulesText(INTEGER(CardKind:Workshop)))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryKingdomCardsRulesTextFitsTheSixLinesOfAZoomCard():
        VAR INTEGER card.
        DO card = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
            Assert:IsTrue(NUM-ENTRIES(CardPainter:RulesLines(CardInfo:RulesText(card)), "|") <= 6).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ATypeNameHasItsIconAndAnUnknownOneIsRefused():
        VAR LOGICAL refused.
        Assert:IsTrue(CardPainter:TypeIcon("TREASURE") = DominionSprite:IconCoin).
        Assert:IsTrue(CardPainter:TypeIcon("VICTORY") = DominionSprite:IconBanner).
        Assert:IsTrue(CardPainter:TypeIcon("ACTION") = DominionSprite:IconScroll).
        Assert:IsTrue(CardPainter:TypeIcon("ATTACK") = DominionSprite:IconSword).
        Assert:IsTrue(CardPainter:TypeIcon("REACTION") = DominionSprite:IconShield).
        Assert:IsTrue(CardPainter:TypeIcon("CURSE") = DominionSprite:IconSkull).
        DO ON ERROR UNDO, THROW:
            CardPainter:TypeIcon("NOSUCHTYPE").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheFrameAndPictureSpritesAreFoundByNameForEveryCard():
        VAR INTEGER card.
        Assert:IsTrue(CardPainter:FrameSprite(DominionRow:Attack, FALSE) = DominionSprite:FrameAttackTable).
        Assert:IsTrue(CardPainter:FrameSprite(DominionRow:Curse, TRUE) = DominionSprite:FrameCurseZoom).
        DO card = 0 TO CardInfo:LastKingdom():
            Assert:IsTrue(DominionArt:IsPicture(CardPainter:PictureSprite(card, TRUE))).
            Assert:Equals(112, DominionArt:Width(CardPainter:PictureSprite(card, TRUE))).
            Assert:Equals(48, DominionArt:Width(CardPainter:PictureSprite(card, FALSE))).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheRisingSunTypesHaveTheirOwnFramesAndIcons():
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Samurai)) = DominionRow:Duration).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Ninja)) = DominionRow:Attack).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Alley)) = DominionRow:Shadow).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:TeaHouse)) = DominionRow:Omen).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Daimyo)) = DominionRow:Command).
        Assert:IsTrue(CardPainter:FrameSprite(DominionRow:Duration, TRUE) = DominionSprite:FrameDurationZoom).
        Assert:IsTrue(CardPainter:TypeIcon("DURATION") = DominionSprite:IconHourglass).
        Assert:IsTrue(CardPainter:TypeIcon("SHADOW") = DominionSprite:IconMoon).
        Assert:IsTrue(CardPainter:TypeIcon("OMEN") = DominionSprite:IconSun).
        Assert:IsTrue(CardPainter:TypeIcon("COMMAND") = DominionSprite:IconFan).
        Assert:IsTrue(CardPainter:TypeIcon("EVENT") = DominionSprite:IconTicket).
        Assert:IsTrue(CardPainter:TypeIcon("PROPHECY") = DominionSprite:IconEye).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACardThatCostsOnlyDebtHasADiamondWhereTheCoinWouldBe():
        VAR PixelBuffer owed = mPainter:TableCard(INTEGER(CardKind:Daimyo)).
        VAR PixelBuffer diamond = SpriteBuffer:Build(DominionSprite:Debt13, ?).
        Assert:Equals(diamond:ColourAt(6, 0), owed:ColourAt(11, 47)).
        Assert:Equals(diamond:ColourAt(0, 6), owed:ColourAt(5, 53)).
        owed:Dispose().
        diamond:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheBacksComeInBothSizesInAnyRow():
        VAR PixelBuffer tableCard = CardPainter:BackCard(DominionRow:Seat2, FALSE).
        VAR PixelBuffer zoomCard = CardPainter:BackCard(DominionRow:Back, TRUE).
        Assert:Equals(56, tableCard:Width).
        Assert:Equals(80, tableCard:Height).
        Assert:Equals(128, zoomCard:Width).
        Assert:Equals(176, zoomCard:Height).
        tableCard:Dispose().
        zoomCard:Dispose().
    END METHOD.

END CLASS.
