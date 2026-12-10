/* Draws a game of Dominion: the picture is made on a canvas of its own (800 x 480, one cell to a pixel) and handed to the window's renderer.
   Every frame starts from the canvas background (the desk, or under a dialog the desk with the dimmed table, baked once for each question),
   then draws the screen the screen state is on (the table and its dialogs, or one of the other screens) in one batch, only when something it shows has changed since the last frame, with every picture a card, an icon or a piece of text is a stamp from the bank that is made once. The painter owns the
   canvas and the bank, so its owner calls Dispose.

   While cards are moving over the table (DominionEffects), the table is baked into the background and each frame draws only what moves. */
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
    VAR PRIVATE DominionDialogs mDialogs.
    VAR PRIVATE DominionFrontScreens mFront.
    VAR PRIVATE DominionInfoScreens mInfo.
    VAR PRIVATE DominionEffects mEffects.
    /* what the baked table of the animations was drawn from */
    VAR PRIVATE CHARACTER mSceneFrom.
    /* the desk without mats, made the first time a screen needs it */
    VAR PRIVATE Grid mPlainGrid.
    VAR PRIVATE PixelCanvas mPlain.
    /* the desk, kept so that it can be put back after a dialog has been baked over it */
    VAR PRIVATE Grid mDeskGrid.
    VAR PRIVATE PixelCanvas mDesk.
    /* what is in the background now: "desk", "plain", "paused", "viewer" or "ask", and for "ask" the question it was dimmed for */
    VAR PRIVATE CHARACTER mBaked.
    VAR PRIVATE PendingChoice mBakedFor.
    VAR PRIVATE LOGICAL mInBatch.
    VAR PRIVATE LOGICAL mDisposed.
    /* what the last picture was drawn from, so an unchanged table is not drawn again */
    VAR PRIVATE DominionWorld mDrawnWorld.
    VAR PRIVATE CHARACTER mDrawnFrom.

    /* How many times the picture has been drawn. A frame in which nothing has changed adds nothing. */
    DEFINE PUBLIC PROPERTY FramesDrawn AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The animations over the table. */
    DEFINE PUBLIC PROPERTY Effects AS DominionEffects NO-UNDO
        GET():
            RETURN mEffects.
        END GET.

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
        mDialogs = NEW DominionDialogs(mCanvas, mBank, mWidgets, mGame, mUi).
        mFront = NEW DominionFrontScreens(mCanvas, mBank, mWidgets, mGame, mUi).
        mInfo = NEW DominionInfoScreens(mCanvas, mBank, mWidgets, mGame, mUi).
        mEffects = NEW DominionEffects(mCanvas, mBank, mWidgets, mTable, mGame, mUi).
        mBaked = "desk".
        /* the desk goes into the background of the canvas once, so every frame can begin with one block copy */
        desk = DominionBackdrop:Build(TRUE).
        deskStamp = desk:ToStamp().
        desk:Dispose().
        mCanvas:BeginBatch().
        deskStamp:DrawRunsTo(mCanvas, 0, 0).
        mCanvas:EndBatch().
        mCanvas:BakeView().
        deskStamp:Dispose().
        mDeskGrid = NEW Grid(NEW ArrayStore(DominionLook:Width(), DominionLook:Height(), "view,kind,back")).
        mDesk = NEW PixelCanvas(mDeskGrid).
        mDesk:LoadBack(mCanvas).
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

    /* Draws the game on the canvas and gives the canvas to the window's renderer. When nothing it shows has changed it does neither, so that a clock tick costs next to nothing. */
    METHOD PUBLIC VOID Render(INPUT poGrid AS Grid, INPUT poGame AS IGame):
        IF NOT VALID-OBJECT(poGame) OR NOT TYPE-OF(poGame, DominionGame) THEN UNDO, THROW NEW GridException("A Dominion painter draws a Dominion game").
        mUi:NowMs = mGame:ClockMs.
        mEffects:Collect().
        mUi:Follow(mGame).
        IF NOT Changed() THEN RETURN.
        DrawPicture().
        mInner:Render(mGrid, poGame).
    END METHOD.

    /* True when the picture would differ from the one on the canvas, and remembers what it is about to be drawn from. */
    METHOD PRIVATE LOGICAL Changed():
        VAR CHARACTER drawnFrom = Signature().
        /* something moving makes a new picture about 30 times a second, and one more when it stops */
        IF mEffects:Busy() OR mFront:Animating() THEN drawnFrom = drawnFrom + " move " + STRING(TRUNCATE(mUi:NowMs / 30, 0)).
        IF mDrawnWorld <> mGame:World THEN mSceneFrom = "".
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
        IF VALID-OBJECT(asked) THEN made = made + SUBSTITUTE(" ask &1 &2 &3 &4 &5 &6", INTEGER(asked:Kind), asked:Seat, asked:Source, asked:Stage, asked:Shown, asked:HintText).
        DO seat = 1 TO world:PlayerCount:
            who = world:PlayerAt(seat).
            made = made + SUBSTITUTE(" &1 &2 &3 &4 &5", who:Hand:Total, who:Deck:Total, who:Discard:Total, who:Played:Total, who:Debt).
        END.
        DO place = 1 TO world:SupplyTotal:
            stocked = stocked + world:PileCount(world:SupplyCardAt(place)).
        END.
        made = made + SUBSTITUTE(" &1 &2 &3 &4 &5", world:Prophecy, world:Suns, world:BoatCard, world:EventTotal, world:SupplyVersion).
        DO place = 1 TO world:SupplyTotal:
            made = made + (IF world:PileDebt(world:SupplyCardAt(place)) > 0 THEN SUBSTITUTE(" d&1", world:SupplyCardAt(place)) ELSE "").
        END.
        DO seat = 1 TO world:PlayerCount:
            made = made + SUBSTITUTE(" &1 &2 &3", world:PlayerAt(seat):Held, world:PlayerAt(seat):Coming:Total, mTable:ShadowsIn(world:PlayerAt(seat):Deck)).
        END.
        made = made + SUBSTITUTE(" &1 &2 &3 &4 &5", world:TrashPile:Total, stocked, mUi:ZoomShows(), mUi:HasHint(), mUi:Choices:Version)
               + SUBSTITUTE(" &1 &2", mUi:HasNotice(), mUi:ZoomFading()).
        CASE mUi:Mode:
            WHEN DominionMode:Title THEN made = made + " " + STRING(mFront:PromptLit()).
            WHEN DominionMode:Table THEN made = made + " " + STRING(TRUNCATE(mUi:NowMs / 500, 0)).
        END CASE.
        RETURN made.
    END METHOD.

    /* The background the screen needs now. The viewer of a finished game's decks has nothing but the desk behind it. */
    METHOD PRIVATE CHARACTER WantedBackground(INPUT poDialog AS DominionDialog):
        CASE mUi:Mode:
            WHEN DominionMode:Table THEN
                RETURN (IF poDialog = DominionDialog:NoDialog OR poDialog = DominionDialog:FromSupply THEN "desk" ELSE "ask").
            WHEN DominionMode:Paused THEN RETURN "paused".
            WHEN DominionMode:Viewer THEN RETURN (IF mGame:World:GameOver THEN "plain" ELSE "viewer").
            OTHERWISE RETURN "plain".
        END CASE.
    END METHOD.

    /* The desk without mats, made once. */
    METHOD PRIVATE VOID MakePlain():
        VAR PixelBuffer desk.
        VAR PixelStamp deskStamp.
        IF VALID-OBJECT(mPlain) THEN RETURN.
        mPlainGrid = NEW Grid(NEW ArrayStore(DominionLook:Width(), DominionLook:Height(), "view,kind,back")).
        mPlain = NEW PixelCanvas(mPlainGrid).
        desk = DominionBackdrop:Build(FALSE).
        deskStamp = desk:ToStamp().
        desk:Dispose().
        mPlain:BeginBatch().
        deskStamp:DrawRunsTo(mPlain, 0, 0).
        mPlain:EndBatch().
        mPlain:BakeView().
        deskStamp:Dispose().
    END METHOD.

    /* Puts the right background under the picture: the desk, the desk without mats, or the table drawn once on the desk and dimmed (the part
       above the hand for a pick from the hand, else all of it), so that the frames that follow do not draw it again. */
    METHOD PRIVATE VOID PrepareBackground(INPUT poDialog AS DominionDialog):
        VAR CHARACTER wanted = WantedBackground(poDialog).
        VAR PendingChoice asked.
        VAR LOGICAL upperOnly = (wanted = "ask" AND poDialog = DominionDialog:FromHand).
        IF wanted = "ask" THEN asked = mGame:World:Pending.
        IF wanted = mBaked AND asked = mBakedFor THEN RETURN.
        mBaked = wanted.
        mBakedFor = asked.
        IF wanted = "plain" THEN
        DO:
            MakePlain().
            mCanvas:LoadBack(mPlain).
            RETURN.
        END.
        mCanvas:LoadBack(mDesk).
        IF wanted = "desk" THEN RETURN.
        mCanvas:Restore().
        mCanvas:BeginBatch().
        mTable:DrawUpper().
        IF NOT upperOnly THEN mTable:DrawYourArea().
        mCanvas:CheckerRect(0, 0, DominionLook:Width(), (IF upperOnly THEN 380 ELSE DominionLook:Height()), DominionLook:Colour(DominionTint:DeskDark), 0).
        mCanvas:EndBatch().
        mCanvas:BakeView().
    END METHOD.

    /* Draws the screen the screen state is on, into the batch. */
    METHOD PRIVATE VOID DrawScreen(INPUT poDialog AS DominionDialog):
        CASE mUi:Mode:
            WHEN DominionMode:Title OR WHEN DominionMode:Setup OR WHEN DominionMode:End THEN mFront:Draw().
            WHEN DominionMode:Table THEN
                CASE poDialog:
                    WHEN DominionDialog:FromHand THEN
                    DO:
                        mDialogs:Draw().
                        mTable:DrawYourArea().
                        mTable:DrawZoom().
                    END.
                    WHEN DominionDialog:React OR WHEN DominionDialog:Option OR WHEN DominionDialog:Reveal OR WHEN DominionDialog:Several OR WHEN DominionDialog:FromDiscard THEN
                        mDialogs:Draw().
                    OTHERWISE mTable:Draw().
                END CASE.
            OTHERWISE mInfo:Draw().
        END CASE.
    END METHOD.

    /* The table without the zoom card, baked into the background, again only when something on it has changed. */
    METHOD PRIVATE VOID PrepareScene():
        VAR CHARACTER drawnFrom = Signature().
        IF mBaked = "scene" AND drawnFrom = mSceneFrom THEN RETURN.
        mBaked = "scene".
        mBakedFor = ?.
        mSceneFrom = drawnFrom.
        mCanvas:LoadBack(mDesk).
        mCanvas:Restore().
        mCanvas:BeginBatch().
        mTable:DrawUpper().
        mTable:DrawYourArea().
        mCanvas:EndBatch().
        mCanvas:BakeView().
    END METHOD.

    METHOD PRIVATE VOID DrawPicture():
        VAR DominionDialog dialog = DominionAsk:DialogOf(mGame).
        VAR LOGICAL moving = (mUi:Mode = DominionMode:Table AND mEffects:Busy()
                              AND (dialog = DominionDialog:NoDialog OR dialog = DominionDialog:FromSupply)).
        IF moving THEN PrepareScene().
        ELSE PrepareBackground(dialog).
        mCanvas:Restore().
        DO ON ERROR UNDO, THROW:
            mCanvas:BeginBatch().
            mInBatch = TRUE.
            IF moving THEN
            DO:
                mEffects:Draw().
                mTable:DrawZoom().
            END.
            ELSE DrawScreen(dialog).
            IF mUi:Mode = DominionMode:Table AND mUi:HasNotice() THEN DrawNotice().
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

    /* The notice, over the table and anything on it. */
    METHOD PRIVATE VOID DrawNotice():
        VAR INTEGER wide = CardText:BigWidth(mUi:NoticeText, 1) + 32.
        VAR INTEGER x = 400 - INTEGER(TRUNCATE(wide / 2, 0)).
        mWidgets:Box(x, 66, wide, 22, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(x + 1, 67, wide - 2, 20, mWidgets:Shade(DominionRow:Reaction, 3)).
        mBank:DrawTextCentred(mCanvas, TRUE, mUi:NoticeText, x, wide, 73, mWidgets:Hue(DominionTint:Ink), 1).
    END METHOD.

    /* Frees the canvas, the grid and the bank. Safe to call more than once. */
    METHOD PUBLIC VOID Dispose():
        IF mDisposed THEN RETURN.
        mDisposed = TRUE.
        IF VALID-OBJECT(mBank) THEN mBank:Dispose().
        IF VALID-OBJECT(mCanvas) THEN mCanvas:Dispose().
        IF VALID-OBJECT(mGrid) THEN mGrid:Dispose().
        IF VALID-OBJECT(mDesk) THEN mDesk:Dispose().
        IF VALID-OBJECT(mDeskGrid) THEN mDeskGrid:Dispose().
        IF VALID-OBJECT(mPlain) THEN mPlain:Dispose().
        IF VALID-OBJECT(mPlainGrid) THEN mPlainGrid:Dispose().
    END METHOD.

END CLASS.
