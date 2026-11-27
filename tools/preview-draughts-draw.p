/* The drawing half of preview-draughts.p. The picture is drawn three times as big as the canvas. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

VAR CHARACTER cScenario.
VAR CHARACTER cFile.
VAR DraughtsGame oGame.
VAR DraughtsPainter oPainter.
VAR DraughtsProfile oProfile.
VAR MemorySettings oSettings.
VAR PixelCanvas oCanvas.
VAR MEMPTR mBmp.
VAR INTEGER x.
VAR INTEGER y.
VAR INTEGER c.
VAR INTEGER iPos.
VAR INTEGER iScale = 3.
VAR INTEGER iWidth.
VAR INTEGER iHeight.
VAR INTEGER cell.

cScenario = ENTRY(1, SESSION:PARAMETER, "|").
cFile = ENTRY(2, SESSION:PARAMETER, "|").

DO ON ERROR UNDO, THROW:
    oSettings = NEW MemorySettings().
    oSettings:SetDecimal("draughts.profile.level", 47).
    oProfile = NEW DraughtsProfile(oSettings).
    oGame = DraughtsFactory:Create(NEW AdaptiveOpponent(oProfile, NEW SeededRandom(3), NEW DraughtsSearch()), oProfile).
    oPainter = NEW DraughtsPainter(NEW CountingRenderer(), oGame, oProfile).
    CASE cScenario:
        WHEN "start" THEN oGame:Initialise().
        WHEN "pick" THEN DO:
            oGame:PlayMove("11-15").
            cell = oGame:CellOfSquare(10).
            oGame:ClickCell(oGame:Grid:XOf(cell), oGame:Grid:YOf(cell)).
        END.
        WHEN "mid" THEN DO:
            oGame:LoadPosition(DraughtsBoards:Build("2:1,3:1,10:1,11:1,6:2,13:3,18:3,22:3,27:3,31:4"), 1).
            cell = oGame:CellOfSquare(10).
            oGame:ClickCell(oGame:Grid:XOf(cell), oGame:Grid:YOf(cell)).
        END.
        WHEN "won" THEN DO:
            oGame:LoadPosition(DraughtsBoards:Build("14:1,18:3"), 1).
            oGame:PlayMove("14x23").
        END.
        WHEN "lost" THEN DO:
            oGame:LoadPosition(DraughtsBoards:Build("30:3"), 1).
        END.
    END CASE.
    oPainter:Render(oGame:Grid, oGame).
    oCanvas = oPainter:Canvas.
    iWidth = oCanvas:Width * iScale.
    iHeight = oCanvas:Height * iScale.
    SET-SIZE(mBmp) = 54 + iWidth * 3 * iHeight.
    PUT-STRING(mBmp, 1, 2) = "BM".
    PUT-LONG(mBmp, 3) = 54 + iWidth * 3 * iHeight.
    PUT-LONG(mBmp, 11) = 54.
    PUT-LONG(mBmp, 15) = 40.
    PUT-LONG(mBmp, 19) = iWidth.
    PUT-LONG(mBmp, 23) = iHeight.
    PUT-SHORT(mBmp, 27) = 1.
    PUT-SHORT(mBmp, 29) = 24.
    iPos = 55.
    DO y = iHeight - 1 TO 0 BY -1:
        DO x = 0 TO iWidth - 1:
            c = oCanvas:ColourAt(INTEGER(TRUNCATE(x / iScale, 0)), INTEGER(TRUNCATE(y / iScale, 0))).
            PUT-BYTE(mBmp, iPos) = c MODULO 256.
            PUT-BYTE(mBmp, iPos + 1) = INTEGER(TRUNCATE(c / 256, 0)) MODULO 256.
            PUT-BYTE(mBmp, iPos + 2) = INTEGER(TRUNCATE(c / 65536, 0)).
            iPos = iPos + 3.
        END.
    END.
    COPY-LOB FROM mBmp TO FILE cFile.
    MESSAGE "Wrote" cFile "(" iWidth "x" iHeight ")".

    CATCH eAny AS Progress.Lang.Error:
        MESSAGE "Preview failed:" eAny:GetMessage(1).
    END CATCH.
    FINALLY:
        SET-SIZE(mBmp) = 0.
        IF VALID-OBJECT(oPainter) THEN oPainter:Dispose().
        IF VALID-OBJECT(oGame) THEN oGame:Dispose().
    END FINALLY.
END.
QUIT.
