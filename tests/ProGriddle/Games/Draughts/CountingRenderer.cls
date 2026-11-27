/* Test double: a renderer that only counts how many times it was given a picture. Not a test class itself
   (the name does not end in Tests). */
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.CountingRenderer IMPLEMENTS IGridRenderer:

    DEFINE PUBLIC PROPERTY RenderCount AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    METHOD PUBLIC VOID Render(INPUT poGrid AS Grid, INPUT poGame AS IGame):
        RenderCount = RenderCount + 1.
    END METHOD.

END CLASS.
