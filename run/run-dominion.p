/* Dominion in a window: build a deck from a kingdom of ten cards and claim the most land, against one to three computer players. This is the
   composition root: the only place that builds the concrete classes and wires them together.

   Arcade: Dominion | Build a deck card by card and claim the most land, against Dominique, Valdomiro and Radomir. | purple
   Category: Strategy

   Run it under prowin from the repository root:
     prowin.exe -T "%TEMP%\ProGriddle" -l 2048 -p tools/launch.p -param "run/run-dominion.p"
   Optional entries after the program name: the settings file ("default" for %APPDATA%\ProGriddle\settings.json), a number of seconds after
   which the window closes by itself (for scripted checks), and a seed for the game (for scripted checks).

   Settings keys: dominion.window.* (the window's size and place), dominion.rating.* and dominion.adapt (your rating and whether the opponents
   adapt to it).

   The picture is drawn by DominionPainter on a pixel canvas of 800 x 480, and the window is made the shape of it, up to 2 pixels to a pixel
   where the screen is big enough. The clock moves the computer players and the card under the pointer. The painter makes its card pictures
   when it is built, which takes a few seconds before the window shows. */
USING Progress.Lang.*.
USING System.Windows.Forms.Application FROM ASSEMBLY.
USING System.Windows.Forms.Screen FROM ASSEMBLY.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.
USING ProGriddle.UI.WinForms.*.

VAR CHARACTER cSettingsFile = "default".
VAR INTEGER iAutoClose.
VAR INT64 iSeed.
VAR DECIMAL dScale.
VAR ISettings oSettings.
VAR DominionGame oGame.
VAR DominionUi oUi.
VAR GridView oView.
VAR DominionPainter oPainter.
VAR WinFormsClock oClock.
VAR RealTimeController oController.
VAR GameWindow oWindow.

IF NUM-ENTRIES(SESSION:PARAMETER) >= 2 THEN cSettingsFile = ENTRY(2, SESSION:PARAMETER).
IF NUM-ENTRIES(SESSION:PARAMETER) >= 3 THEN iAutoClose = INTEGER(ENTRY(3, SESSION:PARAMETER)).
iSeed = MTIME.
IF NUM-ENTRIES(SESSION:PARAMETER) >= 4 THEN iSeed = INT64(ENTRY(4, SESSION:PARAMETER)).

DO ON ERROR UNDO, THROW:
    Application:EnableVisualStyles().

    IF cSettingsFile = "default" THEN cSettingsFile = JsonFileSettings:DefaultPath().
    oSettings = NEW JsonFileSettings(cSettingsFile).

    oClock = NEW WinFormsClock().
    oClock:Interval = 30.
    oGame = NEW DominionGame(NEW SeededRandom(iSeed)).
    oUi = NEW DominionUi().
    oUi:Choices:UseRating(NEW DominionRating(oSettings)).
    oUi:Mode = DominionMode:Title.

    /* the picture is drawn by the painter on a canvas of its own, and the view shows that canvas in direct colour, with no grid lines */
    oView = NEW GridView().
    oView:DirectColor = TRUE.
    oView:ShowGridLines = FALSE.
    oView:FitToWindow = TRUE.
    oPainter = NEW DominionPainter(NEW WinFormsGridRenderer(oView, "view"), oGame, oUi).
    oController = NEW RealTimeController(oGame, oPainter, oClock).

    /* a window the shape of the picture, as big as the screen has room for, up to 2 pixels to a pixel. The toolbar and the status bar take
       about 66 more, the title bar and frame about 50. */
    dScale = MINIMUM(2.0, MINIMUM((Screen:PrimaryScreen:WorkingArea:Height - 66 - 50) / oPainter:Canvas:Height, Screen:PrimaryScreen:WorkingArea:Width / oPainter:Canvas:Width)).
    oSettings:SetInteger("dominion.window.width", INTEGER(TRUNCATE(oPainter:Canvas:Width * dScale, 0))).
    oSettings:SetInteger("dominion.window.height", INTEGER(TRUNCATE(oPainter:Canvas:Height * dScale, 0)) + 66).

    oWindow = NEW GameWindow("ProGriddle Dominion", oController, oView, NEW DominionInput(oGame, oUi), oClock, oSettings, "dominion").
    IF iAutoClose > 0 THEN oWindow:AutoCloseSeconds = iAutoClose.

    oController:Start().

    WAIT-FOR Application:Run(oWindow).

    CATCH eRun AS Progress.Lang.Error:
        MESSAGE "ProGriddle Dominion could not start:" SKIP eRun:GetMessage(1) VIEW-AS ALERT-BOX ERROR.
    END CATCH.
    FINALLY:
        IF VALID-OBJECT(oController) THEN oController:Dispose().
        IF VALID-OBJECT(oPainter) THEN oPainter:Dispose().
        IF VALID-OBJECT(oGame) THEN oGame:Dispose().
        IF VALID-OBJECT(oClock) THEN oClock:Dispose().
    END FINALLY.
END.
QUIT.
