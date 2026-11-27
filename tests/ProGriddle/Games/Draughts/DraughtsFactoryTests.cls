USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsFactoryTests:

    @Test.
    METHOD PUBLIC VOID TheLayersArePieceAndView():
        Assert:Equals("piece,view", DraughtsFactory:Layers()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGridIsEightByEightWithTwoLayers():
        VAR Grid g = DraughtsFactory:CreateGrid().
        Assert:Equals(8, g:Width).
        Assert:Equals(8, g:Height).
        Assert:Equals(2, g:Store:LayerCount).
        g:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CreateGivesAGameReadyToPlay():
        VAR DraughtsGame g = DraughtsFactory:Create(NEW ScriptedDraughtsOpponent("22-18"), NEW FixedModel(50)).
        Assert:Equals(0, g:Turn).
        Assert:Equals(1, g:SideToMove).
        g:Dispose().
    END METHOD.

END CLASS.
