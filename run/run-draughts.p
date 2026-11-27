/* Draughts (English rules) against a computer that learns you, in a window. This is the composition
   root: the only place that builds the concrete classes and wires them together.

   Arcade: Draughts | English draughts against a computer that learns how you play and matches your strength. | orange
   Category: Strategy

   Run it under prowin from the repository root:
     prowin.exe -T "%TEMP%\ProGriddle" -l 1024 -p tools/launch.p -param "run/run-draughts.p"
   Optional entries after the program name: the settings file ("default" for
   %APPDATA%\ProGriddle\settings.json), a number of seconds after which the window closes by itself
   (for scripted checks), and a seed for the computer's choices (for scripted checks).

   Settings: the window saves draughts.side (Black (first) or White) and its own size and position.
   The computer keeps what it has learned about you under draughts.profile.* (see DraughtsProfile). */
USING Progress.Lang.*.
USING System.Windows.Forms.Application FROM ASSEMBLY.
USING System.Windows.Forms.Screen FROM ASSEMBLY.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.
USING ProGriddle.UI.WinForms.*.

VAR CHARACTER cSettingsFile = "default".
VAR INTEGER iAutoClose.
VAR INT64 iSeed.
VAR ISettings oSettings.
VAR DraughtsProfile oProfile.
VAR AdaptiveOpponent oOpponent.
VAR DraughtsGame oGame.
VAR GridView oView.
VAR DraughtsPainter oPainter.
VAR DECIMAL dScale.
VAR WinFormsClock oClock.
VAR TurnController oController.
VAR GameWindow oWindow.

IF NUM-ENTRIES(SESSION:PARAMETER) >= 2 THEN cSettingsFile = ENTRY(2, SESSION:PARAMETER).
IF NUM-ENTRIES(SESSION:PARAMETER) >= 3 THEN iAutoClose = INTEGER(ENTRY(3, SESSION:PARAMETER)).
iSeed = MTIME.
IF NUM-ENTRIES(SESSION:PARAMETER) >= 4 THEN iSeed = INT64(ENTRY(4, SESSION:PARAMETER)).

DO ON ERROR UNDO, THROW:
    Application:EnableVisualStyles().

    IF cSettingsFile = "default" THEN cSettingsFile = JsonFileSettings:DefaultPath().
    oSettings = NEW JsonFileSettings(cSettingsFile).

    /* the game starts with the player as Black. The window then applies the saved side. A turn based
       game has no use for a clock, so the window gets one that never runs */
    oClock = NEW WinFormsClock().
    oProfile = NEW DraughtsProfile(oSettings, NEW DraughtsSearch()).
    oOpponent = NEW AdaptiveOpponent(oProfile, NEW SeededRandom(iSeed), NEW DraughtsSearch()).
    oGame = DraughtsFactory:Create(oOpponent, oProfile).

    /* the picture is drawn by the painter on a canvas of its own, and the view shows that canvas in direct colour, with no grid lines,
       scaled to fill the window. A click arrives as a pixel of that canvas */
    oView = NEW GridView().
    oView:DirectColor = TRUE.
    oView:ShowGridLines = FALSE.
    oView:FitToWindow = TRUE.
    oPainter = NEW DraughtsPainter(NEW WinFormsGridRenderer(oView, "view"), oGame, oProfile).
    oController = NEW TurnController(oGame, oPainter).

    /* a window the shape of the picture, as big as the screen has room for, up to 3 pixels to a pixel of the picture. The toolbar and
       the status bar take about 66 more, the title bar and frame about 50 */
    dScale = MINIMUM(3.0, MINIMUM((Screen:PrimaryScreen:WorkingArea:Height - 66 - 50) / oPainter:Canvas:Height, Screen:PrimaryScreen:WorkingArea:Width / oPainter:Canvas:Width)).
    oSettings:SetInteger("draughts.window.width", INTEGER(TRUNCATE(oPainter:Canvas:Width * dScale, 0))).
    oSettings:SetInteger("draughts.window.height", INTEGER(TRUNCATE(oPainter:Canvas:Height * dScale, 0)) + 66).
    oWindow = NEW GameWindow("ProGriddle Draughts", oController, oView, NEW DraughtsInput(oGame, oProfile),
                             oClock, oSettings, "draughts").
    IF iAutoClose > 0 THEN oWindow:AutoCloseSeconds = iAutoClose.

    WAIT-FOR Application:Run(oWindow).

    CATCH eRun AS Progress.Lang.Error:
        MESSAGE "ProGriddle Draughts could not start:" SKIP eRun:GetMessage(1) VIEW-AS ALERT-BOX ERROR.
    END CATCH.
    FINALLY:
        IF VALID-OBJECT(oController) THEN oController:Dispose().
        IF VALID-OBJECT(oPainter) THEN oPainter:Dispose().
        IF VALID-OBJECT(oGame) THEN oGame:Dispose().
        IF VALID-OBJECT(oClock) THEN oClock:Dispose().
    END FINALLY.
END.
QUIT.
