/* Dominion in a window: build a deck from a kingdom of ten cards and claim the most land, against one to three computer players. This is the
   composition root: the only place that builds the concrete classes and wires them together.

   Arcade: Dominion | Build a deck card by card and claim the most land, against Dominique, Valdomiro and Radomir. | purple
   Category: Strategy

   Run it under prowin from the repository root:
     prowin.exe -T "%TEMP%\ProGriddle" -l 2048 -p tools/launch.p -param "run/run-dominion.p"
   Optional entries after the program name: the settings file ("default" for %APPDATA%\ProGriddle\settings.json), a number of seconds after
   which the window closes by itself (for scripted checks), and a seed for the game (for scripted checks).

   The window is always full screen. Settings keys: dominion.rating.* and dominion.adapt (your rating and whether the opponents
   adapt to it), dominion.setup.* (the choices of the setup screen), dominion.name (your name), and sound.on and sound.volume (the M
   key switches the sound).

   The picture is drawn by DominionPainter on a pixel canvas of 800 x 480, and the window is made the shape of it, up to 2 pixels to a pixel
   where the screen is big enough. The clock moves the computer players and the card under the pointer. The painter makes its card pictures
   when it is built, which takes a few seconds before the window shows. */
USING Progress.Lang.*.
USING System.Windows.Forms.Application FROM ASSEMBLY.
USING System.Drawing.Color FROM ASSEMBLY.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.
USING ProGriddle.UI.WinForms.*.
USING ProGriddle.UI.Audio.*.

VAR CHARACTER cSettingsFile = "default".
VAR INTEGER iAutoClose.
VAR INT64 iSeed.
VAR ISettings oSettings.
VAR DominionGame oGame.
VAR DominionUi oUi.
VAR GridView oView.
VAR DominionPainter oPainter.
VAR WinFormsClock oClock.
VAR RealTimeController oController.
VAR GameWindow oWindow.
VAR SoundBank oBank.
VAR WaveOutPlayer oPlayer.
VAR SoundRenderer oSound.

IF NUM-ENTRIES(SESSION:PARAMETER) >= 2 THEN cSettingsFile = ENTRY(2, SESSION:PARAMETER).
IF NUM-ENTRIES(SESSION:PARAMETER) >= 3 THEN iAutoClose = INTEGER(ENTRY(3, SESSION:PARAMETER)).
iSeed = MTIME.
IF NUM-ENTRIES(SESSION:PARAMETER) >= 4 THEN iSeed = INT64(ENTRY(4, SESSION:PARAMETER)).

DO ON ERROR UNDO, THROW:
    /* before anything measures the screen or builds a window: draw for the real pixels, not for pixels Windows will stretch */
    RUN ProGriddle/UI/WinForms/DpiAware.p.
    Application:EnableVisualStyles().

    IF cSettingsFile = "default" THEN cSettingsFile = JsonFileSettings:DefaultPath().
    oSettings = NEW JsonFileSettings(cSettingsFile).

    oClock = NEW WinFormsClock().
    oClock:Interval = 30.
    oGame = NEW DominionGame(NEW SeededRandom(iSeed)).
    oUi = NEW DominionUi().
    oUi:Choices:UseRating(NEW DominionRating(oSettings)).
    oUi:Choices:UseSettings(oSettings).
    oUi:Mode = DominionMode:Title.

    /* the picture is drawn by the painter on a canvas of its own, and the view shows that canvas in direct colour, with no grid lines */
    oView = NEW GridView().
    oView:DirectColor = TRUE.
    oView:ShowGridLines = FALSE.
    oView:FitToWindow = TRUE.
    oView:CrispScale = TRUE.
    oView:BackColor = Color:FromArgb(22, 15, 17).
    oPainter = NEW DominionPainter(NEW WinFormsGridRenderer(oView, "view"), oGame, oUi).
    /* the player opens its voices for the format of the sounds, so the bank is filled first */
    oBank = NEW SoundBank().
    DominionSounds:Fill(oBank).
    oPlayer = NEW WaveOutPlayer(oBank).
    SoundSettings:Apply(oPlayer, oSettings).
    oSound = NEW SoundRenderer(oPainter, NEW DominionCues(oUi), oPlayer).
    oController = NEW RealTimeController(oGame, oSound, oClock).

    oWindow = NEW GameWindow("ProGriddle Dominion", oController, oView, NEW DominionInput(oGame, oUi, oPlayer, oSettings), oClock, oSettings, "dominion").
    oWindow:FullScreen = TRUE.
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
        /* the player before the bank: it plays from the bank's memory */
        IF VALID-OBJECT(oPlayer) THEN oPlayer:Dispose().
        IF VALID-OBJECT(oBank) THEN oBank:Dispose().
        IF VALID-OBJECT(oClock) THEN oClock:Dispose().
    END FINALLY.
END.
QUIT.
