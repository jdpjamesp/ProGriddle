/* The screens before and after a game (section 8.5 of the design): the title, the setup of a new game and the end with the scores. They draw
   on the desk without mats, into a canvas that is in a batch. The title deals its five cards onto the table and then a glint crosses its name every 4 seconds, and the end screen rains
   confetti while the crown drops on the winner. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionFrontScreens FINAL:

    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.

    CONSTRUCTOR PUBLIC DominionFrontScreens(INPUT poCanvas AS PixelCanvas, INPUT poBank AS StampBank, INPUT poWidgets AS DominionWidgets, INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        mCanvas = poCanvas.
        mBank = poBank.
        mWidgets = poWidgets.
        mGame = poGame.
        mUi = poUi.
    END CONSTRUCTOR.

    /* Draws the title, setup or end screen, whichever the screen state is on. */
    METHOD PUBLIC VOID Draw():
        CASE mUi:Mode:
            WHEN DominionMode:Title THEN DrawTitle().
            WHEN DominionMode:Setup THEN DrawSetup().
            WHEN DominionMode:End THEN DrawEnd().
        END CASE.
    END METHOD.

    /* True while something on the title or the end screen is still moving. */
    METHOD PUBLIC LOGICAL Animating():
        CASE mUi:Mode:
            WHEN DominionMode:Title THEN RETURN Elapsed() < 680 OR GlintAt() >= 0.
            WHEN DominionMode:End THEN RETURN Elapsed() < 3000.
            OTHERWISE RETURN FALSE.
        END CASE.
    END METHOD.

    /* How far into a glint the title is, from 0 to 399 ms, or -1 when there is none. One starts every 4 seconds. */
    METHOD PUBLIC INTEGER GlintAt():
        VAR INTEGER shownFor = mUi:NowMs - mUi:ModeSince.
        IF mUi:Choices:Animation = DominionAnimation:Off OR shownFor < 4000 OR shownFor MODULO 4000 >= 400 THEN RETURN -1.
        RETURN shownFor MODULO 4000.
    END METHOD.

    /* A slanting line of light, 2 cells wide, on the letters of the title only, from their left to past their right. */
    METHOD PRIVATE VOID DrawGlint(INPUT pcHeading AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER glintMs = GlintAt().
        VAR INTEGER colour = mWidgets:Shade(DominionRow:Lit, 1).
        VAR PixelStamp letters.
        VAR INTEGER lineX.
        VAR INTEGER cellAt.
        VAR INTEGER rowAt.
        VAR INTEGER thick.
        IF glintMs < 0 THEN RETURN.
        letters = mBank:TextStamp(TRUE, pcHeading, colour, 4).
        lineX = INTEGER(TRUNCATE((letters:Width + letters:Height) * glintMs / 400, 0)) - letters:Height.
        DO rowAt = 0 TO letters:Height - 1:
            DO thick = 0 TO 1:
                cellAt = lineX + letters:Height - 1 - rowAt + thick.
                IF cellAt >= 0 AND cellAt < letters:Width THEN
                    IF letters:ColourAt(cellAt, rowAt) >= 0 THEN mCanvas:Plot(piX + cellAt, piY + rowAt, 0, colour).
            END.
        END.
    END METHOD.

    /* The time since the screen came up, in the time of the design: twice as fast when short, and long over when off. */
    METHOD PRIVATE INTEGER Elapsed():
        VAR INTEGER shownFor = MAXIMUM(mUi:NowMs - mUi:ModeSince, 0).
        CASE mUi:Choices:Animation:
            WHEN DominionAnimation:Off THEN RETURN 100000.
            WHEN DominionAnimation:Short THEN RETURN 2 * shownFor.
            OTHERWISE RETURN shownFor.
        END CASE.
    END METHOD.

    /* 40 bits of confetti falling over the scores for 3 seconds. */
    METHOD PRIVATE VOID DrawConfetti():
        VAR INTEGER elapsed = Elapsed().
        VAR INTEGER i.
        VAR INTEGER x.
        VAR INTEGER y.
        IF elapsed >= 3000 THEN RETURN.
        DO i = 0 TO 39:
            x = 130 + (i * 137) MODULO 537 + (INTEGER(TRUNCATE(elapsed / 160, 0)) + i) MODULO 3.
            y = 42 + (i * 23) MODULO 70 + INTEGER(TRUNCATE(elapsed * (60 + 22 * (i MODULO 5)) / 1000, 0)).
            IF y < 434 THEN mWidgets:Box(x, y, 3, 2 + i MODULO 3, mWidgets:Hue(DominionTint:GetEnum("Confetti" + STRING(1 + i MODULO 4)))).
        END.
    END METHOD.

    /* True while the "press space" line of the title is lit: 600 ms on, 400 ms off. */
    METHOD PUBLIC LOGICAL PromptLit():
        RETURN mUi:NowMs MODULO 1000 < 600.
    END METHOD.

    /* Why the game ended, in words. */
    METHOD PUBLIC CHARACTER EndReason():
        IF mGame:World:PileCount(INTEGER(CardKind:Province)) = 0 THEN RETURN "THE PROVINCES HAVE ALL BEEN TAKEN".
        RETURN "THREE PILES OF THE SUPPLY ARE EMPTY".
    END METHOD.

    METHOD PRIVATE VOID DrawPageButton(INPUT poButton AS DominionButton, INPUT pcLabel AS CHARACTER, INPUT plPrimary AS LOGICAL, INPUT piScale AS INTEGER):
        VAR DominionBox box = DominionPages:ButtonBox(mUi:Mode, poButton, mUi:Choices:Variant()).
        VAR LOGICAL over = (mUi:HoverTarget = DominionTarget:Button AND mUi:HoverIndex = INTEGER(poButton)).
        mWidgets:Button(box:X, box:Y, box:Wide, box:High, pcLabel, (IF over THEN "hover" ELSE "normal"), plPrimary, piScale).
    END METHOD.

    METHOD PRIVATE VOID DrawChip(INPUT poBox AS DominionBox, INPUT pcLabel AS CHARACTER, INPUT plChosen AS LOGICAL):
        mWidgets:Chip(poBox:X, poBox:Y, poBox:Wide, poBox:High, pcLabel, (IF plChosen THEN "lit" ELSE "unlit")).
    END METHOD.

    /* A seat's face in its frame. */
    METHOD PRIVATE VOID DrawFace(INPUT poFace AS DominionFace, INPUT piSeat AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        mWidgets:Box(piX, piY, 26, 26, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(piX + 1, piY + 1, 24, 24, mWidgets:Shade(DominionRow:GetEnum("Seat" + STRING(piSeat)), 5)).
        mBank:SpriteStamp(DominionSprite:GetEnum("Face" + STRING(poFace)),
                          DominionRow:GetEnum("Seat" + STRING(INTEGER(poFace) + 1))):DrawFastTo(mCanvas, piX + 1, piY + 1).
    END METHOD.

    /* The RISING SUN seal, 32 x 32 times piScale: Omen 4 with a Paper keyline, the sun on its tile and the two words. */
    METHOD PRIVATE VOID DrawSeal(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piScale AS INTEGER):
        VAR INTEGER s = piScale.
        mWidgets:Box(piX, piY, 32 * s, 32 * s, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(piX + s, piY + s, 30 * s, 30 * s, mWidgets:Shade(DominionRow:Omen, 4)).
        mWidgets:Box(piX + 3 * s, piY + 3 * s, 26 * s, 26 * s, mWidgets:Hue(DominionTint:Paper)).
        mWidgets:Box(piX + 4 * s, piY + 4 * s, 24 * s, 24 * s, mWidgets:Shade(DominionRow:Omen, 4)).
        mWidgets:Box(piX + 16 * s - 5 * s, piY + 6 * s, 10 * s, 10 * s, mWidgets:Shade(DominionRow:Omen, 2)).
        mBank:SpriteStamp(DominionSprite:IconSun, ?):DrawFastTo(mCanvas, piX + 16 * s - 3, piY + 11 * s - 3).
        mBank:DrawTextCentred(mCanvas, FALSE, "RISING", piX, 32 * s, piY + 17 * s, mWidgets:Hue(DominionTint:Paper), s).
        mBank:DrawTextCentred(mCanvas, FALSE, "SUN", piX, 32 * s, piY + 23 * s, mWidgets:Hue(DominionTint:Paper), s).
    END METHOD.

    METHOD PRIVATE VOID DrawTitle():
        VAR CHARACTER heading = "DOMINION".
        VAR INTEGER wide = CardText:BigWidth(heading, 4).
        VAR INTEGER x = 400 - INTEGER(TRUNCATE(wide / 2, 0)).
        VAR INTEGER i.
        VAR INTEGER dx.
        VAR INTEGER dy.
        VAR INTEGER cardX.
        VAR INTEGER cardY.
        VAR CHARACTER fan = "Estate,Village,Province,Market,Gold".
        VAR INTEGER dealt.
        VAR INTEGER rest.
        /* the madder ribbon, then the title with an Ink outline */
        mWidgets:Box(x - 40, 84, wide + 80, 52, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(x - 39, 85, wide + 78, 50, mWidgets:Shade(DominionRow:Victory, 4)).
        mWidgets:Box(x - 39, 85, wide + 78, 2, mWidgets:Shade(DominionRow:Victory, 2)).
        DO dx = -2 TO 2 BY 2:
            DO dy = -2 TO 2 BY 2:
                mBank:DrawText(mCanvas, TRUE, heading, x + dx, 96 + dy, mWidgets:Hue(DominionTint:Ink), 4).
            END.
        END.
        mBank:DrawText(mCanvas, TRUE, heading, x, 96, mWidgets:Shade(DominionRow:Treasure, 2), 4).
        DrawGlint(heading, x, 96).
        IF mUi:Choices:Variant() = DominionVariant:RisingSun THEN DrawSeal(x + wide + 56, 76, 2).
        mBank:DrawTextCentred(mCanvas, TRUE, "BUILD A DECK, CLAIM THE LAND", 0, 800, 148, mWidgets:Hue(DominionTint:Text), 1).
        DO i = 0 TO 4:
            cardX = 244 + 64 * i.
            cardY = 200 + 6 * ABSOLUTE(i - 2).
            /* dealt one after another from below, fast at first and landing softly */
            dealt = Elapsed() - 120 * i.
            IF dealt < 0 THEN NEXT.
            IF dealt < 200 THEN
            DO:
                rest = (200 - dealt) * (200 - dealt).
                cardX = cardX + INTEGER(TRUNCATE((372 - cardX) * rest / 40000, 0)).
                cardY = cardY + INTEGER(TRUNCATE((300 - cardY) * rest / 40000, 0)).
            END.
            mWidgets:Shadow(cardX, cardY, 56, 80).
            mBank:TableStamp(INTEGER(CardKind:GetEnum(ENTRY(i + 1, fan)))):DrawFastTo(mCanvas, cardX, cardY).
        END.
        IF PromptLit() THEN mBank:DrawTextCentred(mCanvas, TRUE, "CLICK OR PRESS SPACE TO PLAY", 0, 800, 380, mWidgets:Hue(DominionTint:TextHi), 2).
        mBank:DrawTextCentred(mCanvas, TRUE, "CLICK CARDS TO PLAY AND BUY, H FOR HELP", 0, 800, 420, mWidgets:Hue(DominionTint:TextDim), 1).
        mBank:DrawTextCentred(mCanvas, FALSE, "PROGRIDDLE ARCADE", 0, 800, 466, mWidgets:Hue(DominionTint:TextDim), 1).
    END METHOD.

    METHOD PRIVATE CHARACTER KingdomWord(INPUT poKingdom AS DominionKingdom):
        CASE poKingdom:
            WHEN DominionKingdom:FirstGame THEN RETURN "FIRST GAME".
            WHEN DominionKingdom:MarketDay THEN RETURN "MARKET DAY".
            WHEN DominionKingdom:HardTimes THEN RETURN "HARD TIMES".
            WHEN DominionKingdom:RisingMixed THEN RETURN "RANDOM MIXED".
            WHEN DominionKingdom:HeadingEast THEN RETURN "HEADING EAST".
            WHEN DominionKingdom:SpringForward THEN RETURN "SPRING FORWARD".
            WHEN DominionKingdom:DawnOfAnEra THEN RETURN "DAWN OF AN ERA".
            WHEN DominionKingdom:MoneyToBurn THEN RETURN "MONEY TO BURN".
            OTHERWISE RETURN "RANDOM".
        END CASE.
    END METHOD.

    METHOD PRIVATE CHARACTER KingdomBlurb(INPUT poKingdom AS DominionKingdom):
        CASE poKingdom:
            WHEN DominionKingdom:FirstGame THEN RETURN "A GENTLE MIX TO LEARN WITH".
            WHEN DominionKingdom:MarketDay THEN RETURN "MONEY AND CLEVER PLAYS".
            WHEN DominionKingdom:HardTimes THEN RETURN "ATTACKS FROM ALL SIDES".
            WHEN DominionKingdom:RandomTen THEN RETURN "TEN OF THE TWENTY FOUR CARDS".
            WHEN DominionKingdom:RisingRandom THEN RETURN "TEN RISING SUN CARDS".
            WHEN DominionKingdom:HeadingEast OR WHEN DominionKingdom:DawnOfAnEra THEN RETURN "SUGGESTED BY THE RULEBOOK".
            WHEN DominionKingdom:SpringForward OR WHEN DominionKingdom:MoneyToBurn THEN RETURN "SUGGESTED BY THE RULEBOOK, WITH BASE GAME CARDS".
            OTHERWISE RETURN "TEN FROM RISING SUN AND CLASSIC".
        END CASE.
    END METHOD.

    METHOD PRIVATE VOID DrawSetup():
        VAR DominionChoices choices = mUi:Choices.
        VAR INTEGER i.
        VAR INTEGER seat.
        VAR INTEGER y.
        VAR INTEGER cardX.
        VAR INTEGER cardY.
        mBank:DrawTextCentred(mCanvas, TRUE, "NEW GAME", 0, 800, 12, mWidgets:Hue(DominionTint:TextHi), 2).
        mWidgets:Panel(16, 40, 372, 300, "PLAYERS", 3).
        mBank:DrawText(mCanvas, TRUE, "OPPONENTS", 28, 62, mWidgets:Hue(DominionTint:TextDim), 1).
        DO i = 1 TO 3:
            DrawChip(DominionPages:OpponentChip(i), STRING(i), choices:Opponents = i).
        END.
        DO seat = 1 TO choices:Opponents + 1:
            y = 84 + 62 * (seat - 1).
            mWidgets:Panel(24, y, 356, 54, "", 2).
            mWidgets:Box(25, y + 1, 4, 52, mWidgets:Shade(DominionRow:GetEnum("Seat" + STRING(seat)), 3)).
            IF seat = 1 THEN
            DO:
                DrawName(y).
            END.
            ELSE
            DO:
                DrawFace(choices:FaceOf(seat), seat, 36, y + 13).
                mBank:DrawText(mCanvas, TRUE, CAPS(choices:NameOf(seat)), 74, y + 8, mWidgets:Hue(DominionTint:Text), 2).
                DO i = 1 TO 3:
                    DrawChip(DominionPages:LevelChip(seat, i), (IF choices:Adaptive THEN ENTRY(i, "GENTLE,EVEN,STRETCH") ELSE CAPS(STRING(DominionLevel:GetEnum(i)))), INTEGER(choices:LevelOf(seat)) = i).
                END.
            END.
        END.
        DrawChip(DominionPages:AdaptChip(), "ADAPT TO ME", choices:Adaptive).
        mBank:DrawText(mCanvas, TRUE, SUBSTITUTE("YOUR RATING &1 OF 100, GAMES &2", choices:Rating:Level, choices:Rating:Games), 28, 329, mWidgets:Hue(DominionTint:TextDim), 1).
        mWidgets:Panel(400, 40, 384, 300, "THE KINGDOM", 3).
        DO i = 1 TO 2:
            DrawChip(DominionPages:VariantChip(i), ENTRY(i, "CLASSIC,RISING SUN"), INTEGER(choices:Variant()) = i).
        END.
        IF choices:Variant() = DominionVariant:RisingSun THEN mBank:DrawText(mCanvas, TRUE, "THE EASTERN CARDS", 602, 62, mWidgets:Hue(DominionTint:TextDim), 1).
        DO i = 1 TO choices:KingdomChips():
            DrawChip(DominionPages:KingdomChip(i, choices:Variant()), KingdomWord(choices:KingdomOfChip(i)), choices:Kingdom = choices:KingdomOfChip(i)).
        END.
        DO i = 0 TO DominionRules:KingdomSize() - 1:
            cardX = 414 + 72 * (i MODULO 5).
            cardY = 110 + 84 * INTEGER(TRUNCATE(i / 5, 0)).
            mWidgets:Shadow(cardX, cardY, 56, 80).
            mBank:TableStamp(choices:KingdomCard(i + 1)):DrawFastTo(mCanvas, cardX, cardY).
        END.
        IF choices:Variant() = DominionVariant:RisingSun THEN
        DO:
            mBank:DrawText(mCanvas, TRUE, KingdomBlurb(choices:Kingdom), 152, 406, mWidgets:Hue(DominionTint:TextDim), 1).
            DO i = 1 TO NUM-ENTRIES(choices:FixedEvents()):
                cardX = 414 + 112 * (i - 1).
                mWidgets:Shadow(cardX, 276, 108, 60).
                mBank:EventTableStamp(EventKind:GetEnum(ENTRY(i, choices:FixedEvents()))):DrawFastTo(mCanvas, cardX, 276).
            END.
            IF choices:FixedProphecy() <> ? THEN
            DO:
                mWidgets:Shadow(638, 276, 108, 60).
                mBank:ProphecyTableStamp(ProphecyKind:GetEnum(choices:FixedProphecy()), DominionRules:SunsFor(choices:Opponents + 1)):DrawFastTo(mCanvas, 638, 276).
            END.
        END.
        ELSE mBank:DrawTextCentred(mCanvas, TRUE, KingdomBlurb(choices:Kingdom), 400, 384, 282, mWidgets:Hue(DominionTint:TextDim), 1).
        DrawPageButton(DominionButton:Details, "CARDS IN SUPPLY", FALSE, 1).
        IF choices:IsDrawn() THEN DrawPageButton(DominionButton:Shuffle, "SHUFFLE", FALSE, 1).
        mWidgets:Panel(16, 352, 768, 40, "", 3).
        mBank:DrawText(mCanvas, TRUE, "COMPUTER PACE", 32, 369, mWidgets:Hue(DominionTint:TextDim), 1).
        DO i = 1 TO 4:
            DrawChip(DominionPages:PaceChip(i), CAPS(STRING(DominionPace:GetEnum(i))), INTEGER(choices:Pace) = i).
        END.
        mBank:DrawText(mCanvas, TRUE, "ANIMATION", 514, 369, mWidgets:Hue(DominionTint:TextDim), 1).
        DO i = 1 TO 3:
            DrawChip(DominionPages:AnimationChip(i), CAPS(STRING(DominionAnimation:GetEnum(i))), INTEGER(choices:Animation) = i).
        END.
        DrawPageButton(DominionButton:Back, "BACK", FALSE, 1).
        DrawPageButton(DominionButton:StartGame, "START GAME", TRUE, 2).
    END METHOD.

    /* The human's row of the setup screen: the name, or the name being typed with a cursor after it, and under it what to do. */
    METHOD PRIVATE VOID DrawName(INPUT piY AS INTEGER):
        VAR DominionBox box = DominionPages:NameBox().
        VAR CHARACTER shown = CAPS((IF mUi:EditingName THEN mUi:NameDraft ELSE mUi:Choices:PlayerName)).
        VAR CHARACTER advice = "CLICK TO CHANGE YOUR NAME".
        VAR LOGICAL warned = (mUi:EditingName AND mUi:HasHint()).
        DrawFace(DominionFace:You, 1, 36, piY + 13).
        IF mUi:EditingName THEN advice = (IF warned THEN mUi:HintText ELSE "TYPE A NAME, THEN PRESS ENTER").
        IF mUi:EditingName OR mUi:HoverTarget = DominionTarget:NameBox THEN
            mWidgets:Ring(box:X, box:Y, box:Wide, box:High, mWidgets:Shade(DominionRow:Lit, 3), 0, FALSE).
        mBank:DrawText(mCanvas, TRUE, shown, 74, piY + 10, mWidgets:Hue(DominionTint:Text), 2).
        IF mUi:EditingName THEN mWidgets:Box(74 + CardText:BigWidth(shown, 2) + 2, piY + 10, 2, 16, mWidgets:Hue(DominionTint:TextHi)).
        mBank:DrawText(mCanvas, TRUE, advice, 74, piY + 36, mWidgets:Hue((IF warned THEN DominionTint:TextWarn ELSE DominionTint:TextDim)), 1).
    END METHOD.

    /* A row of the end screen: the player, what they own and their points. */
    METHOD PRIVATE VOID DrawScoreRow(INPUT piSeat AS INTEGER, INPUT piRank AS INTEGER, INPUT piY AS INTEGER):
        VAR DominionPlayer who = mGame:World:PlayerAt(piSeat).
        VAR INTEGER i.
        VAR INTEGER[5] counted.
        VAR INTEGER score = Scoring:ScoreOf(mGame:World, piSeat).
        VAR CHARACTER places = "WINNER,SECOND,THIRD,FOURTH".
        VAR INTEGER above = MAXIMUM(200 - Elapsed(), 0).
        mWidgets:Panel(128, piY, 544, 64, "", (IF piRank = 1 THEN 2 ELSE 4)).
        IF piRank = 1 THEN mWidgets:Ring(128, piY, 544, 64, mWidgets:Shade(DominionRow:Lit, 3), 0, FALSE).
        mWidgets:Box(129, piY + 1, 4, 62, mWidgets:Shade(DominionRow:GetEnum("Seat" + STRING(piSeat)), 3)).
        DrawFace(mUi:FaceOf(piSeat), piSeat, 142, piY + 28).
        IF piRank = 1 THEN mBank:SpriteStamp(DominionSprite:Crown, DominionRow:Treasure):DrawFastTo(mCanvas, 143, piY + 3 - INTEGER(TRUNCATE(above / 10, 0))).
        mBank:DrawText(mCanvas, TRUE, CAPS(SUBSTRING(who:PlayerName, 1, 12)), 176, piY + 16, mWidgets:Hue(DominionTint:Text), 2).
        mBank:DrawText(mCanvas, TRUE, ENTRY(piRank, places), 176, piY + 40, mWidgets:Hue((IF piRank = 1 THEN DominionTint:TextHi ELSE DominionTint:TextDim)), 1).
        /* Debt that was never paid: it does not change the score */
        IF who:Debt > 0 THEN
        DO:
            mBank:SpriteStamp(DominionSprite:Debt9, ?):DrawFastTo(mCanvas, 252, piY + 38).
            mBank:DrawText(mCanvas, TRUE, SUBSTITUTE("&1 UNPAID", who:Debt), 266, piY + 40, mWidgets:Hue(DominionTint:TextDim), 1).
        END.
        counted[1] = who:OwnedCount(INTEGER(CardKind:Province)).
        counted[2] = who:OwnedCount(INTEGER(CardKind:Duchy)).
        counted[3] = who:OwnedCount(INTEGER(CardKind:Estate)).
        counted[4] = who:OwnedCount(INTEGER(CardKind:Curse)).
        counted[5] = who:OwnedTotal() - counted[1] - counted[2] - counted[3] - counted[4].
        DO i = 1 TO 5:
            mBank:DrawTextCentred(mCanvas, TRUE, STRING(counted[i]), 324 + 48 * (i - 1), 48, piY + 24, mWidgets:Hue(DominionTint:Text), 2).
        END.
        mBank:DrawTextRight(mCanvas, TRUE, STRING(score), 660, piY + 20, mWidgets:Hue((IF score < 0 THEN DominionTint:TextWarn ELSE DominionTint:TextHi)), 3).
        mBank:SpriteStamp(DominionSprite:VictoryPoint, ?):DrawFastTo(mCanvas, 660 - CardText:BigWidth(STRING(score), 3) - 14, piY + 27).
    END METHOD.

    METHOD PRIVATE VOID DrawEnd():
        VAR DominionWorld world = mGame:World.
        VAR INTEGER place.
        VAR INTEGER seat.
        VAR INTEGER shown.
        VAR INTEGER i.
        VAR CHARACTER heads = "PROVINCE,DUCHY,ESTATE,CURSE,OTHER".
        mWidgets:Panel(120, 40, 560, 400, "", 3).
        mBank:DrawTextCentred(mCanvas, TRUE, "THE GAME IS OVER", 120, 560, 52, mWidgets:Hue(DominionTint:TextHi), 2).
        mBank:DrawTextCentred(mCanvas, TRUE, EndReason() + (IF world:Prophecy <> ? AND world:SunRoseOn <> ? THEN SUBSTITUTE(". THE SUN ROSE ON TURN &1", world:SunRoseOn) ELSE ""), 120, 560, 74, mWidgets:Hue(DominionTint:TextDim), 1).
        IF mUi:Choices:Variant() = DominionVariant:RisingSun THEN DrawSeal(640, 48, 1).
        DO i = 0 TO 4:
            mBank:DrawTextCentred(mCanvas, FALSE, ENTRY(i + 1, heads), 324 + 48 * i, 48, 96, mWidgets:Hue(DominionTint:TextDim), 1).
        END.
        mBank:DrawTextRight(mCanvas, FALSE, "POINTS", 660, 96, mWidgets:Hue(DominionTint:TextDim), 1).
        /* best first: every seat of place 1, then of place 2, and so on */
        DO place = 1 TO world:PlayerCount:
            DO seat = 1 TO world:PlayerCount:
                IF Scoring:RankOf(world, seat) = place THEN
                DO:
                    DrawScoreRow(seat, place, 106 + 72 * shown).
                    shown = shown + 1.
                END.
            END.
        END.
        IF world:Prophecy <> ? AND world:Suns = 0 THEN mBank:DrawTextCentred(mCanvas, TRUE, CAPS(ProphecyInfo:Title(ProphecyKind:GetEnum(world:Prophecy))) + " WAS IN FORCE", 120, 560, 391, mWidgets:Shade(DominionRow:Omen, 2), 1).
        mBank:DrawTextCentred(mCanvas, TRUE, mUi:Choices:RatingLine(world), 0, 800, 452, mWidgets:Hue(DominionTint:Text), 1).
        DrawConfetti().
        DrawPageButton(DominionButton:SeeDecks, "SEE DECKS", FALSE, 1).
        DrawPageButton(DominionButton:PlayAgain, "PLAY AGAIN", TRUE, 1).
        DrawPageButton(DominionButton:MainMenu, "MAIN MENU", FALSE, 1).
    END METHOD.

END CLASS.
