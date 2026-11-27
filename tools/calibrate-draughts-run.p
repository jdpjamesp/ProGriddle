/* The body of tools/calibrate-draughts.p (kept apart so the PROPATH is set before the USING statements are read). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

VAR INTEGER iGames = 3.
VAR INT64 iSeed = 1.
VAR CHARACTER cLevels = "0,20,40,60,80,100".
VAR INTEGER iLevel.
VAR INTEGER i.
VAR INTEGER iGame.
VAR INTEGER iPly.
VAR INTEGER iSide.
VAR INTEGER iLoss.
VAR INTEGER iSum.
VAR INTEGER iMoves.
VAR CHARACTER cPos.
VAR CHARACTER cMove.
VAR FixedModel oModel.
VAR AdaptiveOpponent oBlack.
VAR AdaptiveOpponent oWhite.
VAR DraughtsSearch oMeter.

IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 1 THEN iGames = INTEGER(ENTRY(1, SESSION:PARAMETER, "|")).
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 2 THEN iSeed = INT64(ENTRY(2, SESSION:PARAMETER, "|")).
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 3 THEN cLevels = REPLACE(ENTRY(3, SESSION:PARAMETER, "|"), ";", ",").

DO ON ERROR UNDO, THROW:
    oMeter = NEW DraughtsSearch().
    oMeter:NodeLimit = 2500.
    DO i = 1 TO NUM-ENTRIES(cLevels):
        iLevel = INTEGER(ENTRY(i, cLevels)).
        oModel = NEW FixedModel(iLevel).
        oBlack = NEW AdaptiveOpponent(oModel, NEW SeededRandom(iSeed + i), NEW DraughtsSearch()).
        oWhite = NEW AdaptiveOpponent(oModel, NEW SeededRandom(iSeed + 100 + i), NEW DraughtsSearch()).
        iSum = 0.
        iMoves = 0.
        DO iGame = 1 TO iGames:
            cPos = DraughtsRules:StartPosition().
            iSide = 1.
            DO iPly = 1 TO 120:
                IF DraughtsRules:Moves(cPos, iSide) = "" THEN LEAVE.
                cMove = (IF iSide = 1 THEN oBlack:ChooseMove(cPos, iSide) ELSE oWhite:ChooseMove(cPos, iSide)).
                IF NUM-ENTRIES(DraughtsRules:Moves(cPos, iSide)) > 1 THEN DO:
                    iLoss = oMeter:MoveLoss(cPos, iSide, cMove, 3).
                    iSum = iSum + iLoss.
                    iMoves = iMoves + 1.
                END.
                cPos = DraughtsRules:Play(cPos, cMove).
                iSide = DraughtsRules:Opponent(iSide).
            END.
        END.
        MESSAGE SUBSTITUTE("level &1: average loss &2 over &3 moves", iLevel, TRUNCATE(iSum / MAXIMUM(1, iMoves), 1), iMoves).
    END.
    CATCH eRun AS Progress.Lang.Error:
        MESSAGE "Calibration failed:" eRun:GetMessage(1).
    END CATCH.
END.
QUIT.
