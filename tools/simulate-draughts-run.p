/* The body of tools/simulate-draughts.p (kept apart so the PROPATH is set before the USING statements
   are read). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

VAR INTEGER iHumanLevel = 60.
VAR INTEGER iGames = 10.
VAR INT64 iSeed = 1.
VAR MemorySettings oComputerSettings.
VAR MemorySettings oHumanSettings.
VAR DraughtsProfile oProfile.
VAR DraughtsProfile oHumanModel.
VAR AdaptiveOpponent oComputer.
VAR AdaptiveOpponent oHuman.
VAR DraughtsGame oGame.
VAR INTEGER iGame.
VAR INTEGER iStart.
VAR INTEGER iWins.
VAR INTEGER iLosses.
VAR INTEGER iDraws.
VAR CHARACTER cResult.
VAR CHARACTER cLine.

IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 1 THEN iHumanLevel = INTEGER(ENTRY(1, SESSION:PARAMETER, "|")).
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 2 THEN iGames = INTEGER(ENTRY(2, SESSION:PARAMETER, "|")).
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 3 THEN iSeed = INT64(ENTRY(3, SESSION:PARAMETER, "|")).

DO ON ERROR UNDO, THROW:
    oComputerSettings = NEW MemorySettings().
    oProfile = NEW DraughtsProfile(oComputerSettings, NEW DraughtsSearch()).
    oHumanSettings = NEW MemorySettings().
    oHumanSettings:SetDecimal("draughts.profile.level", iHumanLevel).
    oHumanModel = NEW DraughtsProfile(oHumanSettings).
    oComputer = NEW AdaptiveOpponent(oProfile, NEW SeededRandom(iSeed), NEW DraughtsSearch()).
    oHuman = NEW AdaptiveOpponent(oHumanModel, NEW SeededRandom(iSeed + 1000), NEW DraughtsSearch()).
    oGame = DraughtsFactory:Create(oComputer, oProfile).

    DO iGame = 1 TO iGames:
        iStart = ETIME(TRUE).
        oGame:NewGame(IF iGame MODULO 2 = 1 THEN 1 ELSE 2).
        DO WHILE NOT oGame:IsOver:
            oGame:PlayMove(oHuman:ChooseMove(oGame:Position, oGame:PlayerSide)).
        END.
        IF oGame:IsWon THEN DO:
            cResult = "human won".
            iWins = iWins + 1.
        END.
        ELSE IF oGame:IsLost THEN DO:
            cResult = "human lost".
            iLosses = iLosses + 1.
        END.
        ELSE DO:
            cResult = "draw".
            iDraws = iDraws + 1.
        END.
        cLine = SUBSTITUTE("game &1  human &2  &3  half moves &4  &5 s  computer level now &6 (mistakes say &7)",
                           iGame, (IF oGame:PlayerSide = 1 THEN "black" ELSE "white"), cResult, oGame:Turn,
                           TRUNCATE(ETIME / 1000, 1), oProfile:Level, oProfile:MeasuredLevel()).
        MESSAGE cLine.
    END.
    MESSAGE SUBSTITUTE("human level &1: won &2 lost &3 drawn &4, computer level &5", iHumanLevel, iWins, iLosses, iDraws, oProfile:Level).

    CATCH eRun AS Progress.Lang.Error:
        MESSAGE "Simulation failed:" eRun:GetMessage(1).
    END CATCH.
    FINALLY:
        IF VALID-OBJECT(oGame) THEN oGame:Dispose().
    END FINALLY.
END.
QUIT.
