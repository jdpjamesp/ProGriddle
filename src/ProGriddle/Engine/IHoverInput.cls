/* An optional extra for a game input (IGameInput) that cares where the pointer is without a button down, such as a card game that shows the
   card under it at full size. The window calls HoverAction as the pointer moves over the board. Inputs that do not care need not implement
   it. */
USING ProGriddle.Engine.*.

INTERFACE ProGriddle.Engine.IHoverInput:

    /* The pointer is over a cell, or off the board (both -1). Nothing is redrawn for it until the next tick or action, so it suits a game whose
       clock is running. */
    METHOD PUBLIC VOID HoverAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER).

END INTERFACE.
