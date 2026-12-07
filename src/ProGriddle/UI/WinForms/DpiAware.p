/* Tells Windows that this process draws for the screen's real pixels, so that a display scaled to 125% or more does not stretch (and blur)
   its windows. RUN it once, before any window is built or the screen is measured; it lasts for the life of the process and cannot be undone.
   It is a procedure file because an EXTERNAL procedure cannot be declared inside a class. */

VAR INTEGER rc.

PROCEDURE SetProcessDPIAware EXTERNAL "user32.dll":
    DEFINE RETURN PARAMETER rc AS LONG.
END PROCEDURE.

RUN SetProcessDPIAware (OUTPUT rc).
