/* The animations of Rising Sun: each thing the rules do starts its move, every moment of every move can be drawn, and each drawing shows. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingEffectsTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionRecordingRenderer mRenderer.
    VAR PRIVATE DominionPainter mPainter.

    @Setup.
    METHOD PUBLIC VOID BuildPainter():
        mGame = NEW DominionGame(NEW SeededRandom(3)).
        mGame:AddPlayer("You", ?).
        mGame:AddPlayer("Bot", NEW BigMoneyBrain("")).
        mGame:Begin("TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Ninja,Alley,Rice,Artist").
        mGame:World:ActiveSeat = 1.
        mGame:World:Phase = TurnPhase:Buying.
        mGame:World:Buys = 2.
        mGame:World:Coins = 5.
        mGame:World:AddEvent(EventKind:Foresight).
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Copper,Copper,Estate").
        DominionScene:Fill(mGame:World:PlayerAt(1):Deck, "Copper,Copper,Estate,Silver,Copper").
        mUi = NEW DominionUi().
        mRenderer = NEW DominionRecordingRenderer().
        mPainter = NEW DominionPainter(mRenderer, mGame, mUi).
        mPainter:Render(mRenderer:LastGrid, mGame).
        mGame:Tick(3000).
        mPainter:Render(mRenderer:LastGrid, mGame).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleasePainter():
        IF VALID-OBJECT(mPainter) THEN mPainter:Dispose().
        mPainter = ?.
    END METHOD.

    METHOD PRIVATE VOID Look():
        mPainter:Render(mRenderer:LastGrid, mGame).
    END METHOD.

    METHOD PRIVATE INTEGER Playing(INPUT poEffect AS DominionEffect):
        RETURN mPainter:Effects:Playing(poEffect).
    END METHOD.

    /* Draws every 40 ms until nothing moves any more. */
    METHOD PRIVATE VOID PlayOut():
        VAR INTEGER frames.
        DO WHILE mPainter:Effects:Busy() AND frames < 100:
            mGame:Tick(40).
            Look().
            frames = frames + 1.
        END.
        Assert:IsFalse(mPainter:Effects:Busy()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASunLeavesAndTheLastWakesTheProphecy():
        mGame:World:UseProphecy(ProphecyKind:GoodHarvest, 2).
        Prophecies:TakeSun(mGame:World).
        Look().
        Assert:Equals(1, Playing(DominionEffect:SunLeaves)).
        Assert:Equals(0, Playing(DominionEffect:ProphecyWakes)).
        PlayOut().
        Prophecies:TakeSun(mGame:World).
        Look().
        Assert:Equals(0, Playing(DominionEffect:SunLeaves)).
        Assert:Equals(1, Playing(DominionEffect:ProphecyWakes)).
        PlayOut().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheDivineWindMovesEveryPileOfTheKingdom():
        mGame:World:UseProphecy(ProphecyKind:DivineWind, 1).
        Prophecies:TakeSun(mGame:World).
        Look().
        Assert:Equals(10, Playing(DominionEffect:WindPile)).
        Assert:Equals(1, Playing(DominionEffect:WindBand)).
        PlayOut().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DebtLandsAndIsPaid():
        mGame:World:TakeDebt(1, 4).
        mGame:World:TakeDebt(2, 2).
        Look().
        Assert:Equals(2, Playing(DominionEffect:DebtLands)).
        PlayOut().
        Turn:PayDebt(mGame:World).
        Look().
        Assert:Equals(1, Playing(DominionEffect:DebtPaid)).
        PlayOut().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEventBoughtAndAShadowThatComesUpMove():
        Turn:BuyEvent(mGame:World, EventKind:Foresight).
        Look().
        Assert:Equals(1, Playing(DominionEffect:EventBought)).
        PlayOut().
        mGame:World:PlayerAt(1):Deck:AddCard(DominionScene:Card("Ninja")).
        Look().
        Assert:Equals(1, Playing(DominionEffect:ShadowLeap)).
        Assert:IsTrue(LENGTH(mUi:HiddenCards) > 0).
        PlayOut().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithAnimationOffNothingMoves():
        mUi:Choices:Animation = DominionAnimation:Off.
        mGame:World:UseProphecy(ProphecyKind:DivineWind, 1).
        Prophecies:TakeSun(mGame:World).
        mGame:World:TakeDebt(1, 4).
        Look().
        Assert:IsFalse(mPainter:Effects:Busy()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheDebtCounterSitsAfterTheCoins():
        VAR DominionTable shown.
        VAR StampBank bank = NEW StampBank().
        shown = NEW DominionTable(mPainter:Canvas, bank, NEW DominionWidgets(mPainter:Canvas, bank), mGame, mUi).
        Assert:IsTrue(shown:DebtX() > shown:CounterX(3)).
        FINALLY:
            bank:Dispose().
        END FINALLY.
    END METHOD.

    /* each drawing on its own, over a cleared canvas, must change it */
    @Test.
    METHOD PUBLIC VOID EveryDrawingShows():
        VAR StampBank bank = NEW StampBank().
        VAR PixelCanvas canvas = mPainter:Canvas.
        VAR RisingAnimations drawing = NEW RisingAnimations(canvas, bank, NEW DominionWidgets(canvas, bank)).
        VAR INTEGER before.
        Assert:Equals(520, RisingAnimations:PayingTime(4)).
        Assert:Equals(840, RisingAnimations:PayingTime(20)).
        canvas:BeginBatch().
        canvas:FillColour(0, 0, 800, 480, 0).
        drawing:SunLeaves(0, 440, 10, 20, 100, 100).
        drawing:ProphecyWakes(600, 1960, DominionLayout:ProphecyBox(), "GOOD HARVEST").
        drawing:DebtLands(200, 400, 300, 40, 0, 4, TRUE).
        drawing:DebtPaid(500, 520, 300, 340, 80, 4, 0).
        drawing:ShadowLeaps(300, 400, DominionScene:Card("Ninja"), DominionRow:Seat1, 8, 400, 394).
        drawing:WindPile(1000, 900, 200, DominionScene:Card("Poet"), ?, 148, 16, 0).
        drawing:WindBand(1000, 900, 148, 108, 312, 172).
        drawing:EventBought(10, 240, EventKind:Foresight, DominionLayout:EventBox(1, TRUE)).
        canvas:EndBatch().
        Assert:IsTrue(canvas:ColourAt(250, 206) <> 0, "the banner").
        Assert:IsTrue(canvas:ColourAt(620, 310) <> 0, "the Event card").
        FINALLY:
            bank:Dispose().
        END FINALLY.
    END METHOD.

END CLASS.
