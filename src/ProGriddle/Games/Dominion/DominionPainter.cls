/* Draws a game of Dominion: the picture is made on a canvas of its own (800 x 480, one cell to a pixel) and handed to the window's renderer.
   Every frame starts from the desk, which is baked into the canvas background once, then draws the screen the screen state is on (the table so
   far) in one batch, only when something it shows has changed since the last frame, with every picture a card, an icon or a piece of text is a stamp from the bank that is made once. The painter owns the
   canvas and the bank, so its owner calls Dispose. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionPainter FINAL IMPLEMENTS IGridRenderer:

    VAR PRIVATE IGridRenderer mInner.
    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE Grid mGrid.
    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionTable mTable.
    VAR PRIVATE LOGICAL mInBatch.
    VAR PRIVATE LOGICAL mDisposed.
    /* what the last picture was drawn from, so an unchanged table is not drawn again */
    VAR PRIVATE DominionWorld mDrawnWorld.
    VAR PRIVATE CHARACTER mDrawnFrom.

    /* How many times the picture has been drawn. A frame in which nothing has changed adds nothing. */
    DEFINE PUBLIC PROPERTY FramesDrawn AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The canvas the picture is drawn on, for a preview that writes it to a file. */
    DEFINE PUBLIC PROPERTY Canvas AS PixelCanvas NO-UNDO
        GET():
            RETURN mCanvas.
        END GET.

    /* The bank of stamps, for the input and the tests. */
    DEFINE PUBLIC PROPERTY Bank AS StampBank NO-UNDO
        GET():
            RETURN mBank.
        END GET.

    /* A painter for a game, drawing the screens from the screen state poUi (which the input changes) and giving each picture to poInner. Throws GridException for no renderer, game or screen state. */
    CONSTRUCTOR PUBLIC DominionPainter(INPUT poInner AS IGridRenderer, INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        VAR PixelBuffer desk.
        VAR PixelStamp deskStamp.
        IF NOT VALID-OBJECT(poInner) THEN UNDO, THROW NEW GridException("A Dominion painter needs a renderer to hand the picture to").
        IF NOT VALID-OBJECT(poGame) THEN UNDO, THROW NEW GridException("A Dominion painter needs a game").
        IF NOT VALID-OBJECT(poUi) THEN UNDO, THROW NEW GridException("A Dominion painter needs the screen state").
        mInner = poInner.
        mGame = poGame.
        mUi = poUi.
        mGrid = NEW Grid(NEW ArrayStore(DominionLook:Width(), DominionLook:Height(), "view,kind,back")).
        mCanvas = NEW PixelCanvas(mGrid).
        mBank = NEW StampBank().
        mWidgets = NEW DominionWidgets(mCanvas, mBank).
        mTable = NEW DominionTable(mCanvas, mBank, mWidgets, mGame, mUi).
        /* the desk goes into the background of the canvas once, so every frame can begin with one block copy */
        desk = DominionBackdrop:Build(TRUE).
        deskStamp = desk:ToStamp().
        desk:Dispose().
        mCanvas:BeginBatch().
        deskStamp:DrawRunsTo(mCanvas, 0, 0).
        mCanvas:EndBatch().
        mCanvas:BakeView().
        deskStamp:Dispose().
        PrepareCards().
    END CONSTRUCTOR.

    DESTRUCTOR PUBLIC DominionPainter():
        Dispose().
    END DESTRUCTOR.

    /* Makes the table card of every pile of the supply and the card backs, so that the first frame has nothing left to make. */
    METHOD PUBLIC VOID PrepareCards():
        VAR INTEGER place.
        VAR INTEGER seat.
        DO place = 1 TO mGame:World:SupplyTotal:
            mBank:TableStamp(mGame:World:SupplyCardAt(place)).
        END.
        mBank:BackStamp(DominionRow:Back, FALSE).
        DO seat = 1 TO mGame:World:PlayerCount:
            mBank:BackStamp(mTable:SeatRow(seat), FALSE).
        END.
    END METHOD.

    /* Draws the game on the canvas, unless nothing it shows has changed, and gives the canvas to the window's renderer. */
    METHOD PUBLIC VOID Render(INPUT poGrid AS Grid, INPUT poGame AS IGame):
        IF NOT VALID-OBJECT(poGame) OR NOT TYPE-OF(poGame, DominionGame) THEN UNDO, THROW NEW GridException("A Dominion painter draws a Dominion game").
        mUi:NowMs = mGame:ClockMs.
        IF Changed() THEN DrawPicture().
        mInner:Render(mGrid, poGame).
    END METHOD.

    /* True when the picture would differ from the one on the canvas, and remembers what it is about to be drawn from. */
    METHOD PRIVATE LOGICAL Changed():
        VAR CHARACTER drawnFrom = Signature().
        IF FramesDrawn > 0 AND mDrawnWorld = mGame:World AND drawnFrom = mDrawnFrom THEN RETURN FALSE.
        mDrawnWorld = mGame:World.
        mDrawnFrom = drawnFrom.
        RETURN TRUE.
    END METHOD.

    /* Everything the picture depends on, in one string: the screen state, the log, the turn and its counters, the question waiting, the
       sizes of every pile of cards, and the three things that change with the clock alone (the lamp, the zoom card and the hint message). */
    METHOD PRIVATE CHARACTER Signature():
        VAR DominionWorld world = mGame:World.
        VAR DominionPlayer who.
        VAR PendingChoice asked = world:Pending.
        VAR INTEGER seat.
        VAR INTEGER place.
        VAR INTEGER stocked.
        VAR CHARACTER made.
        made = SUBSTITUTE("&1 &2 &3 &4 &5 &6 &7 &8", mUi:Version, world:GameLog:Version, INTEGER(world:Phase), world:Actions,
                          world:Buys, world:Coins, world:ActiveSeat, world:GameOver).
        IF VALID-OBJECT(asked) THEN made = made + SUBSTITUTE(" ask &1 &2 &3 &4", INTEGER(asked:Kind), asked:Seat, asked:Source, asked:Stage).
        DO seat = 1 TO world:PlayerCount:
            who = world:PlayerAt(seat).
            made = made + SUBSTITUTE(" &1 &2 &3 &4", who:Hand:Total, who:Deck:Total, who:Discard:Total, who:Played:Total).
        END.
        DO place = 1 TO world:SupplyTotal:
            stocked = stocked + world:PileCount(world:SupplyCardAt(place)).
        END.
        RETURN made + SUBSTITUTE(" &1 &2 &3 &4 &5", world:TrashPile:Total, stocked, TRUNCATE(mUi:NowMs / 500, 0), mUi:ZoomShows(), mUi:HasHint()).
    END METHOD.

    METHOD PRIVATE VOID DrawPicture():
        mCanvas:Restore().
        DO ON ERROR UNDO, THROW:
            mCanvas:BeginBatch().
            mInBatch = TRUE.
            mTable:Draw().
            FINALLY:
                IF mInBatch THEN
                DO:
                    mInBatch = FALSE.
                    mCanvas:EndBatch().
                END.
            END FINALLY.
        END.
        FramesDrawn = FramesDrawn + 1.
    END METHOD.

    /* Frees the canvas, the grid and the bank. Safe to call more than once. */
    METHOD PUBLIC VOID Dispose():
        IF mDisposed THEN RETURN.
        mDisposed = TRUE.
        IF VALID-OBJECT(mBank) THEN mBank:Dispose().
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
    END METHOD.

END CLASS.
