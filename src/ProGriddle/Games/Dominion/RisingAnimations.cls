/* How the animations of Rising Sun look at a moment (section 14.9 of the design): a Sun leaving the Prophecy, the Prophecy waking, Debt
   landing and being paid, a Shadow card leaping from the deck, the Divine Wind changing the kingdom and an Event being bought.
   DominionEffects decides when each starts and where; every method here draws one moment of one of them, piElapsed milliseconds in, with the
   lengths of the design stretched or squeezed to piLength. The canvas is in a batch, with the table already on it. */
USING Progress.Lang.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingAnimations FINAL:

    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.

    CONSTRUCTOR PUBLIC RisingAnimations(INPUT poCanvas AS PixelCanvas, INPUT poBank AS StampBank, INPUT poWidgets AS DominionWidgets):
        mCanvas = poCanvas.
        mBank = poBank.
        mWidgets = poWidgets.
    END CONSTRUCTOR.

    /* A time of the design (out of piDesign in all) for a move that has been stretched or squeezed to piLength. */
    METHOD PRIVATE INTEGER DesignTime(INPUT piElapsed AS INTEGER, INPUT piLength AS INTEGER, INPUT piDesign AS INTEGER):
        RETURN INTEGER(TRUNCATE(piElapsed * piDesign / MAXIMUM(piLength, 1), 0)).
    END METHOD.

    METHOD PRIVATE INTEGER Along(INPUT piFrom AS INTEGER, INPUT piTo AS INTEGER, INPUT piDone AS INTEGER, INPUT piOutOf AS INTEGER):
        RETURN piFrom + INTEGER(TRUNCATE((piTo - piFrom) * MINIMUM(MAXIMUM(piDone, 0), piOutOf) / piOutOf, 0)).
    END METHOD.

    /* Dithers a rectangle towards a colour: piQuarters of every 4 pixels (0 to 4) take it. */
    METHOD PRIVATE VOID Fade(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piWide AS INTEGER, INPUT piHigh AS INTEGER, INPUT piColour AS INTEGER, INPUT piQuarters AS INTEGER):
        VAR INTEGER x.
        VAR INTEGER y.
        IF piQuarters >= 4 THEN mWidgets:Box(piX, piY, piWide, piHigh, piColour).
        IF piQuarters >= 4 OR piQuarters < 1 THEN RETURN.
        IF piQuarters >= 2 THEN mCanvas:CheckerRect(piX, piY, piWide, piHigh, piColour, 0).
        IF piQuarters <> 2 THEN
        DO:
            DO y = piY TO piY + piHigh - 1 BY 2:
                DO x = piX + (IF piQuarters = 3 THEN 1 ELSE 0) TO piX + piWide - 1 BY 2:
                    IF mCanvas:InBounds(x, y) THEN mCanvas:Plot(x, y, 0, piColour).
                END.
            END.
        END.
    END METHOD.

    /* 440 ms. The tile lifts and fades from its place (piX, piY) in the strip, then its pip flies to (piToX, piToY) on the taker's plate. */
    METHOD PUBLIC VOID SunLeaves(INPUT piElapsed AS INTEGER, INPUT piLength AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piToX AS INTEGER, INPUT piToY AS INTEGER):
        VAR INTEGER moment = DesignTime(piElapsed, piLength, 440).
        VAR INTEGER pose.
        VAR PixelStamp tile.
        IF moment < 240 THEN
        DO:
            pose = INTEGER(TRUNCATE(moment / 60, 0)).
            tile = mBank:SpriteStamp(DominionSprite:Sun1, DominionRow:Omen).
            tile:DrawFastTo(mCanvas, piX, piY - 2 * (pose + 1)).
            Fade(piX, piY - 2 * (pose + 1), tile:Width, tile:Height, mWidgets:Hue(DominionTint:Paper), pose).
            RETURN.
        END.
        mBank:SpriteStamp(DominionSprite:SunPip, DominionRow:Omen):DrawFastTo(mCanvas, Along(piX, piToX, moment - 240, 200), Along(piY - 8, piToY, moment - 240, 200)).
    END METHOD.

    /* 1960 ms. Rays grow over the strip (piStrip), then a banner drops over the middle of the table, holds and rises away. */
    METHOD PUBLIC VOID ProphecyWakes(INPUT piElapsed AS INTEGER, INPUT piLength AS INTEGER, INPUT poStrip AS DominionBox, INPUT pcProphecy AS CHARACTER):
        VAR INTEGER moment = DesignTime(piElapsed, piLength, 1960).
        VAR INTEGER i.
        VAR INTEGER reach.
        VAR INTEGER y = 200.
        IF moment < 160 THEN
        DO:
            reach = (IF moment < 80 THEN 5 ELSE 11).
            DO i = poStrip:X + 4 TO poStrip:X + poStrip:Wide - 4 BY 8:
                mWidgets:Box(i, poStrip:Y - reach, 2, reach, mWidgets:Shade(DominionRow:Omen, (IF moment < 80 THEN 2 ELSE 1))).
            END.
            RETURN.
        END.
        IF moment < 310 THEN y = Along(184, 200, moment - 160, 150).
        ELSE IF moment >= 1810 THEN y = Along(200, 184, moment - 1810, 150).
        mWidgets:Shadow(236, y, 328, 34).
        mWidgets:Box(236, y, 328, 34, mWidgets:Shade(DominionRow:Omen, 4)).
        mWidgets:Box(239, y + 3, 322, 28, mWidgets:Shade(DominionRow:Omen, 5)).
        mBank:DrawTextCentred(mCanvas, TRUE, "THE SUN HAS RISEN", 236, 328, y + 9, mWidgets:Shade(DominionRow:Omen, 1), 1).
        mBank:DrawTextCentred(mCanvas, FALSE, pcProphecy + ": IN FORCE FOR EVERYONE", 236, 328, y + 22, mWidgets:Hue(DominionTint:Paper), 1).
    END METHOD.

    /* 400 ms. The diamond drops into its place (piX, piY) with a bounce while the number beside it counts up from piFrom to piTo. */
    METHOD PUBLIC VOID DebtLands(INPUT piElapsed AS INTEGER, INPUT piLength AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piFrom AS INTEGER, INPUT piTo AS INTEGER, INPUT plCounter AS LOGICAL):
        VAR INTEGER moment = DesignTime(piElapsed, piLength, 400).
        VAR INTEGER pose = INTEGER(TRUNCATE(moment / 40, 0)).
        VAR INTEGER sunk.
        VAR CHARACTER digits = STRING(MINIMUM(piTo, piFrom + pose + 1)).
        sunk = (IF pose < 4 THEN 4 * pose - 12 ELSE (IF pose = 4 THEN -1 ELSE 0)).
        IF plCounter THEN
        DO:
            mWidgets:Box(piX, piY, 15, 13, mWidgets:Shade(DominionRow:Panel, 3)).
            mWidgets:Box(piX + 16, piY - 1, CardText:BigWidth(STRING(piTo), 2), 14, mWidgets:Shade(DominionRow:Panel, 3)).
            mBank:DrawText(mCanvas, TRUE, digits, piX + 16, piY - 1, mWidgets:Hue(DominionTint:TextWarn), 2).
            mBank:SpriteStamp(DominionSprite:CntDebt2, ?):DrawFastTo(mCanvas, piX, piY + sunk).
        END.
        ELSE mBank:SpriteStamp(DominionSprite:Debt9, ?):DrawFastTo(mCanvas, piX, piY + sunk).
    END METHOD.

    /* The length in the design of paying piPaid Debt: 80 ms a coin, at most 8 coins, and 200 ms for the diamond to settle. */
    METHOD PUBLIC STATIC INTEGER PayingTime(INPUT piPaid AS INTEGER):
        RETURN 80 * MINIMUM(piPaid, 8) + 200.
    END METHOD.

    /* Coins fly from (piFromX, piY) into the diamond at (piX, piY) and the number counts down to piLeft; at nothing the diamond dims. */
    METHOD PUBLIC VOID DebtPaid(INPUT piElapsed AS INTEGER, INPUT piLength AS INTEGER, INPUT piFromX AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piPaid AS INTEGER, INPUT piLeft AS INTEGER):
        VAR INTEGER moment = DesignTime(piElapsed, piLength, PayingTime(piPaid)).
        VAR INTEGER coins = MINIMUM(piPaid, 8).
        VAR INTEGER arrived = MINIMUM(INTEGER(TRUNCATE(moment / 80, 0)), coins).
        VAR INTEGER owed.
        owed = piLeft + piPaid - INTEGER(TRUNCATE(piPaid * arrived / MAXIMUM(coins, 1), 0)).
        mWidgets:Box(piX, piY - 1, 16 + CardText:BigWidth(STRING(piLeft + piPaid), 2), 14, mWidgets:Shade(DominionRow:Panel, 3)).
        mBank:SpriteStamp(DominionSprite:CntDebt1, ?):DrawFastTo(mCanvas, piX, piY).
        mBank:DrawText(mCanvas, TRUE, STRING(owed), piX + 16, piY - 1, mWidgets:Hue(DominionTint:TextWarn), 2).
        IF arrived < coins THEN
            mBank:SpriteStamp(DominionSprite:CntCoin1, DominionRow:Treasure):DrawFastTo(mCanvas, Along(piFromX, piX, moment MODULO 80, 80), piY).
        ELSE IF piLeft = 0 THEN mCanvas:CheckerRect(piX, piY - 1, 16 + CardText:BigWidth("0", 2), 14, mWidgets:Shade(DominionRow:Panel, 3), 0).
    END METHOD.

    /* 400 ms. The back rises out of the deck, turns over, and the card lands at (piToX, piY) with a dip of one pixel. */
    METHOD PUBLIC VOID ShadowLeaps(INPUT piElapsed AS INTEGER, INPUT piLength AS INTEGER, INPUT piCard AS INTEGER, INPUT poSeat AS DominionRow, INPUT piFromX AS INTEGER, INPUT piToX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER moment = DesignTime(piElapsed, piLength, 400).
        VAR INTEGER pose = INTEGER(TRUNCATE(moment / 40, 0)).
        VAR INTEGER x.
        VAR INTEGER y = piY - 18.
        CASE pose:
            WHEN 0 OR WHEN 1 OR WHEN 2 THEN mBank:BackStamp(poSeat, FALSE):DrawFastTo(mCanvas, piFromX, piY - 6 * (pose + 1)).
            WHEN 3 THEN
            DO:
                mWidgets:Box(piFromX + 14, y, 28, 80, mWidgets:Hue(DominionTint:Ink)).
                mWidgets:Box(piFromX + 16, y + 2, 24, 76, mWidgets:Shade(poSeat, 3)).
            END.
            WHEN 4 THEN mWidgets:Box(piFromX + 27, y, 2, 80, mWidgets:Hue(DominionTint:Ink)).
            WHEN 5 THEN
            DO:
                mWidgets:Box(piFromX + 14, y, 28, 80, mWidgets:Hue(DominionTint:Ink)).
                mWidgets:Box(piFromX + 16, y + 2, 24, 76, mWidgets:Shade(CardInfo:FrameRow(piCard), 3)).
            END.
            OTHERWISE
            DO:
                x = Along(piFromX, piToX, moment - 240, 130).
                y = Along(piY - 18, piY, moment - 240, 130) + (IF moment >= 370 THEN 1 ELSE 0).
                mWidgets:Shadow(x, y, 56, 80).
                mBank:TableStamp(piCard):DrawFastTo(mCanvas, x, y).
            END.
        END CASE.
    END METHOD.

    /* One slot of the kingdom under the Divine Wind, which starts piWait ms in. The old pile stays until the wind reaches it (piReach ms into
       the sweep), fades under it, and after the sweep of 480 ms the new one is dealt, 40 ms after the one before it (piOrder, 0 up). piNewCard
       is unknown for a slot that has no new pile. */
    METHOD PUBLIC VOID WindPile(INPUT piElapsed AS INTEGER, INPUT piWait AS INTEGER, INPUT piReach AS INTEGER, INPUT piOldCard AS INTEGER, INPUT piNewCard AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piOrder AS INTEGER):
        VAR INTEGER moment = piElapsed - piWait.
        VAR INTEGER mat = mWidgets:Hue(DominionTint:Mat).
        IF moment >= 480 THEN
        DO:
            mWidgets:Box(piX - 1, piY - 5, 61, 87, mat).
            IF moment >= 480 + 40 * piOrder AND piNewCard <> ? THEN mBank:TableStamp(piNewCard):DrawFastTo(mCanvas, piX, piY).
            RETURN.
        END.
        mWidgets:Box(piX - 1, piY - 5, 61, 87, mat).
        mBank:TableStamp(piOldCard):DrawFastTo(mCanvas, piX, piY).
        IF moment >= piReach THEN Fade(piX, piY, 56, 80, mat, 1 + INTEGER(TRUNCATE((moment - piReach) / 60, 0))).
    END METHOD.

    /* The wind lines crossing the kingdom, which spans (piX, piY, piWide, piHigh), in 8 steps of 60 ms after piWait ms. */
    METHOD PUBLIC VOID WindBand(INPUT piElapsed AS INTEGER, INPUT piWait AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piWide AS INTEGER, INPUT piHigh AS INTEGER):
        VAR INTEGER moment = piElapsed - piWait.
        VAR INTEGER front.
        VAR INTEGER i.
        VAR INTEGER rowAt.
        VAR INTEGER tailX.
        IF moment < 0 OR moment >= 480 THEN RETURN.
        front = piX + INTEGER(TRUNCATE(piWide * (1 + INTEGER(TRUNCATE(moment / 60, 0))) / 8, 0)).
        DO i = 0 TO 15:
            rowAt = piY + INTEGER(TRUNCATE(i * piHigh / 16, 0)) + 3.
            tailX = MAXIMUM(front - 40 - (i * 23) MODULO 32, piX).
            mWidgets:Box(tailX, rowAt, MAXIMUM(front - tailX, 1), (IF i MODULO 3 = 0 THEN 2 ELSE 1), mWidgets:Shade(DominionRow:Prophecy, 1 + i MODULO 2)).
        END.
    END METHOD.

    /* 240 ms. The Event card goes down a pixel with a hole punched in its title, then a dotted ghost of it rises and goes. */
    METHOD PUBLIC VOID EventBought(INPUT piElapsed AS INTEGER, INPUT piLength AS INTEGER, INPUT poEvent AS EventKind, INPUT poBox AS DominionBox):
        VAR INTEGER moment = DesignTime(piElapsed, piLength, 240).
        VAR INTEGER lift.
        IF moment < 80 THEN
        DO:
            mBank:EventTableStamp(poEvent):DrawFastTo(mCanvas, poBox:X, poBox:Y + 1).
            mWidgets:Box(poBox:X + poBox:Wide - 10, poBox:Y + 5, 4, 4, mWidgets:Hue(DominionTint:Ink)).
            RETURN.
        END.
        lift = (IF moment < 160 THEN 6 ELSE 12).
        mWidgets:Box(poBox:X + poBox:Wide - 10, poBox:Y + 4, 4, 4, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Ring(poBox:X, poBox:Y - lift, poBox:Wide, poBox:High, mWidgets:Hue(DominionTint:Paper), 0, TRUE).
    END METHOD.

END CLASS.
