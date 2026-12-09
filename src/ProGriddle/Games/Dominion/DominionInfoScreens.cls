/* The screens that tell the player things (section 8.5 of the design): every card of the supply at full size, how a turn goes, the pause
   menu and the viewer of a pile of cards. The first two are on the desk without mats, the last two over the dimmed table. They draw into a
   canvas that is already in a batch. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionInfoScreens FINAL:

    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.

    CONSTRUCTOR PUBLIC DominionInfoScreens(INPUT poCanvas AS PixelCanvas, INPUT poBank AS StampBank, INPUT poWidgets AS DominionWidgets, INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        mCanvas = poCanvas.
        mBank = poBank.
        mWidgets = poWidgets.
        mGame = poGame.
        mUi = poUi.
    END CONSTRUCTOR.

    /* Draws the details, help, pause or viewer screen, whichever the screen state is on. */
    METHOD PUBLIC VOID Draw():
        CASE mUi:Mode:
            WHEN DominionMode:Details THEN DrawDetails().
            WHEN DominionMode:Help THEN DrawHelp().
            WHEN DominionMode:Paused THEN DrawPaused().
            WHEN DominionMode:Viewer THEN DrawViewer().
        END CASE.
    END METHOD.

    /* The card at a place (1 to 10) of the details screen: the ten kingdom cards of the game (or from the setup screen the ten that are chosen), or the seven basic cards. Unknown for a place with none. */
    METHOD PUBLIC INTEGER DetailsCard(INPUT piPlace AS INTEGER):
        IF mUi:ShowBasics THEN RETURN (IF piPlace <= 7 THEN INTEGER(CardKind:Copper) + piPlace - 1 ELSE ?).
        IF mUi:ReturnMode <> DominionMode:Setup AND mGame:World:SupplyTotal >= 17 THEN
        DO:
            IF piPlace <= mGame:World:KingdomTotal() THEN RETURN mGame:World:KingdomCardAt(piPlace).
            /* after the piles, the card the Riverboats play */
            RETURN (IF piPlace = mGame:World:KingdomTotal() + 1 THEN mGame:World:BoatCard ELSE ?).
        END.
        RETURN (IF piPlace <= 10 THEN mUi:Choices:KingdomCard(piPlace) ELSE ?).
    END METHOD.

    /* How many of a card the viewer's pile holds. */
    METHOD PUBLIC INTEGER ViewedCountOf(INPUT piCard AS INTEGER):
        CASE mUi:Viewing:
            WHEN DominionViewing:Trash THEN RETURN mGame:World:TrashPile:CountOf(piCard).
            WHEN DominionViewing:Discard THEN RETURN mGame:World:PlayerAt(mUi:ViewerSeat):Discard:CountOf(piCard).
            OTHERWISE RETURN mGame:World:PlayerAt(mUi:ViewerSeat):OwnedCount(piCard).
        END CASE.
    END METHOD.

    /* The number of cards in the viewer's pile. */
    METHOD PUBLIC INTEGER ViewedTotal():
        VAR INTEGER card.
        VAR INTEGER total.
        DO card = INTEGER(CardKind:Copper) TO CardInfo:LastKingdom():
            total = total + ViewedCountOf(card).
        END.
        RETURN total.
    END METHOD.

    /* The pages of 27 cards the viewer needs, at least one. */
    METHOD PUBLIC INTEGER ViewerPages():
        RETURN MAXIMUM(1, INTEGER(TRUNCATE((ViewedTotal() + 26) / 27, 0))).
    END METHOD.

    METHOD PRIVATE VOID DrawPageButton(INPUT poButton AS DominionButton, INPUT pcLabel AS CHARACTER, INPUT plPrimary AS LOGICAL):
        VAR DominionBox box = DominionPages:ButtonBox(mUi:Mode, poButton).
        VAR LOGICAL over = (mUi:HoverTarget = DominionTarget:Button AND mUi:HoverIndex = INTEGER(poButton)).
        mWidgets:Button(box:X, box:Y, box:Wide, box:High, pcLabel, (IF over THEN "hover" ELSE "normal"), plPrimary, 1).
    END METHOD.

    /* The Prophecy of the game (or, from the setup screen, of the chosen kingdom when it comes with one), as INTEGER(ProphecyKind:Name), or unknown. */
    METHOD PUBLIC INTEGER DetailsProphecy():
        IF mUi:ReturnMode <> DominionMode:Setup AND mGame:World:SupplyTotal >= 17 THEN RETURN mGame:World:Prophecy.
        RETURN mUi:Choices:FixedProphecy().
    END METHOD.

    /* The Events of the game (or, from the setup screen, of the chosen kingdom), as a comma list of names, empty for none. */
    METHOD PUBLIC CHARACTER DetailsEvents():
        VAR INTEGER i.
        VAR CHARACTER named = "".
        IF mUi:ReturnMode <> DominionMode:Setup AND mGame:World:SupplyTotal >= 17 THEN
        DO:
            DO i = 1 TO mGame:World:EventTotal:
                named = named + (IF i = 1 THEN "" ELSE ",") + STRING(mGame:World:EventAt(i)).
            END.
            RETURN named.
        END.
        RETURN mUi:Choices:FixedEvents().
    END METHOD.

    /* How many things the Events and Prophecy tab holds. */
    METHOD PUBLIC INTEGER LandscapeTotal():
        RETURN (IF DetailsProphecy() = ? THEN 0 ELSE 1) + (IF LENGTH(DetailsEvents()) = 0 THEN 0 ELSE NUM-ENTRIES(DetailsEvents())).
    END METHOD.

    /* How many kingdom piles the cards page of this game (or of the chosen kingdom) shows. */
    METHOD PUBLIC INTEGER KingdomCount():
        IF mUi:ReturnMode <> DominionMode:Setup AND mGame:World:SupplyTotal >= 17 THEN RETURN mGame:World:KingdomTotal().
        RETURN DominionRules:KingdomSize().
    END METHOD.

    /* The tabs of the Cards in Supply page of a Rising Sun game. */
    METHOD PRIVATE VOID DrawDetailsTabs():
        VAR INTEGER tab.
        VAR DominionBox box.
        DO tab = 1 TO 2:
            box = DominionPages:DetailsTabBox(tab).
            mWidgets:Chip(box:X, box:Y, box:Wide, box:High, (IF tab = 1 THEN SUBSTITUTE("KINGDOM (&1)", KingdomCount()) ELSE SUBSTITUTE("EVENTS AND PROPHECY (&1)", LandscapeTotal())), (IF mUi:DetailsTab = tab THEN "lit" ELSE "unlit")).
        END.
    END METHOD.

    /* The Events and Prophecy tab: the Events as zoom cards along the top, the Prophecy at the centre with its Sun tokens, and a note on how each works. */
    METHOD PRIVATE VOID DrawLandscapes():
        VAR INTEGER prophecy = DetailsProphecy().
        VAR CHARACTER events = DetailsEvents().
        VAR INTEGER suns.
        VAR INTEGER total.
        VAR INTEGER i.
        VAR INTEGER cardX.
        IF LENGTH(events) > 0 THEN
        DO:
            DO i = 1 TO NUM-ENTRIES(events):
                cardX = (IF NUM-ENTRIES(events) = 1 THEN 272 ELSE 128 + 288 * (i - 1)).
                mCanvas:CheckerRect(cardX + 4, 52, 256, 136, mWidgets:Hue(DominionTint:DeskDark), 0).
                mBank:EventZoomStamp(EventKind:GetEnum(ENTRY(i, events))):DrawFastTo(mCanvas, cardX, 48).
            END.
            mBank:DrawTextCentred(mCanvas, TRUE, "AN EVENT IS BOUGHT WITH A BUY AND IS NOT A CARD: IT DOES ITS WORK AT ONCE", 0, 800, 196, mWidgets:Hue(DominionTint:TextDim), 1).
        END.
        IF prophecy = ? THEN
        DO:
            IF LENGTH(events) > 0 THEN RETURN.
            mBank:DrawTextCentred(mCanvas, TRUE, "THIS KINGDOM HAS NO EVENTS OR PROPHECY", 0, 800, 200, mWidgets:Hue(DominionTint:TextDim), 1).
            RETURN.
        END.
        IF mUi:ReturnMode <> DominionMode:Setup AND mGame:World:SupplyTotal >= 17 THEN
            ASSIGN suns = mGame:World:Suns total = MAXIMUM(DominionRules:SunsFor(mGame:World:PlayerCount), mGame:World:Suns).
        ELSE
            ASSIGN total = DominionRules:SunsFor(mUi:Choices:Opponents + 1) suns = total.
        mCanvas:CheckerRect(276, 212, 256, 136, mWidgets:Hue(DominionTint:DeskDark), 0).
        mBank:ProphecyStamp(ProphecyKind:GetEnum(prophecy), suns, total):DrawFastTo(mCanvas, 272, 208).
        mBank:DrawTextCentred(mCanvas, TRUE, "THE PROPHECY SLEEPS UNTIL THE LAST SUN IS TAKEN (OMEN CARDS TAKE THEM), THEN IT IS IN FORCE", 0, 800, 360, mWidgets:Hue(DominionTint:TextDim), 1).
        mBank:DrawTextCentred(mCanvas, TRUE, "FOR EVERYONE TO THE END OF THE GAME", 0, 800, 370, mWidgets:Hue(DominionTint:TextDim), 1).
    END METHOD.

    METHOD PRIVATE VOID DrawDetails():
        VAR INTEGER place.
        VAR INTEGER card.
        VAR INTEGER x.
        VAR INTEGER y.
        VAR LOGICAL eleven = (NOT mUi:ShowBasics AND DetailsCard(11) <> ?).
        VAR INTEGER across = (IF eleven THEN 6 ELSE 5).
        VAR LOGICAL tabbed = (mUi:Choices:Variant() = DominionVariant:RisingSun AND NOT mUi:ShowBasics).
        mBank:DrawTextCentred(mCanvas, TRUE, (IF mUi:ShowBasics THEN "THE BASIC CARDS" ELSE "CARDS IN SUPPLY"), 0, 800, 10, mWidgets:Hue(DominionTint:TextHi), 2).
        IF tabbed THEN DrawDetailsTabs().
        IF tabbed AND mUi:DetailsTab = 2 THEN DrawLandscapes().
        ELSE
        DO:
        IF NOT tabbed THEN mBank:DrawTextCentred(mCanvas, TRUE, (IF mUi:ShowBasics THEN "IN EVERY GAME" ELSE (IF mUi:ReturnMode <> DominionMode:Setup AND mGame:World:BoatCard <> ? THEN "THE LAST CARD HERE IS THE ONE THE RIVERBOAT PLAYS"
                ELSE IF eleven THEN "THE ELEVEN KINGDOM CARDS OF THIS GAME" ELSE "THE TEN KINGDOM CARDS OF THIS GAME")), 0, 800, 28, mWidgets:Hue(DominionTint:TextDim), 1).
        DO place = 1 TO 12:
            card = DetailsCard(place).
            IF card = ? THEN LEAVE.
            x = (IF eleven THEN 11 + 130 * ((place - 1) MODULO across) ELSE 48 + 144 * ((place - 1) MODULO across)).
            y = 40 + 188 * INTEGER(TRUNCATE((place - 1) / across, 0)).
            mCanvas:CheckerRect(x + 4, y + 4, 128, 176, mWidgets:Hue(DominionTint:DeskDark), 0).
            mBank:ZoomStamp(card):DrawFastTo(mCanvas, x, y).
        END.
        END.
        DrawPageButton(DominionButton:Basics, (IF mUi:ShowBasics THEN "SHOW KINGDOM" ELSE "SHOW BASIC CARDS"), FALSE).
        DrawPageButton(DominionButton:Back, "BACK", TRUE).
    END METHOD.

    METHOD PRIVATE VOID DrawLines(INPUT pcLines AS CHARACTER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piPitch AS INTEGER):
        VAR INTEGER i.
        DO i = 1 TO NUM-ENTRIES(pcLines, "|"):
            mBank:DrawText(mCanvas, TRUE, ENTRY(i, pcLines, "|"), piX, piY + piPitch * (i - 1), mWidgets:Hue(DominionTint:Text), 1).
        END.
    END METHOD.

    METHOD PRIVATE VOID DrawHelp():
        mBank:DrawTextCentred(mCanvas, TRUE, "HOW A TURN GOES", 0, 800, 12, mWidgets:Hue(DominionTint:TextHi), 2).
        mWidgets:Panel(24, 40, 240, 200, "1. ACTION", 3).
        DrawLines("YOU HAVE ONE ACTION.|CLICK AN ACTION CARD|IN YOUR HAND TO PLAY IT.|SOME CARDS GIVE YOU|MORE ACTIONS.", 36, 70, 16).
        mWidgets:Panel(280, 40, 240, 200, "2. BUY", 3).
        DrawLines("PLAY TREASURES FOR|COINS, OR PRESS T.|THEN CLICK A PILE TO|BUY IT. YOU HAVE ONE|BUY A TURN.", 292, 70, 16).
        mWidgets:Panel(536, 40, 240, 200, "3. CLEANUP", 3).
        DrawLines("EVERYTHING GOES TO|YOUR DISCARD PILE|AND YOU DRAW FIVE|NEW CARDS. THEN THE|NEXT PLAYER STARTS.", 548, 70, 16).
        mWidgets:Panel(24, 252, 752, 168, "CONTROLS", 3).
        DrawLines("CLICK A CARD       PLAY IT|CLICK A PILE       BUY IT|RIGHT CLICK        LOOK AT A CARD|CLICK A PLAYER     SEE THEIR CARDS", 40, 280, 20).
        DrawLines("E OR SPACE    END THE PHASE|T             PLAY ALL TREASURES|D             CARDS IN SUPPLY|H             THIS HELP|P OR ESCAPE   PAUSE OR BACK", 420, 280, 20).
        IF mUi:Choices:Variant() = DominionVariant:RisingSun THEN
            DrawLines("RISING SUN: SOME CARDS GIVE YOU DEBT. YOU CANNOT BUY WHILE YOU OWE ANY.|PAY IT OFF AT ANY POINT OF YOUR TURN, ONE COIN EACH, WITH PAY DEBT OR B.", 40, 386, 16).
        mBank:DrawTextCentred(mCanvas, TRUE, "THE GAME ENDS WHEN THE PROVINCES, OR ANY THREE PILES, RUN OUT. MOST POINTS WINS.", 0, 800, 432, mWidgets:Hue(DominionTint:TextDim), 1).
        DrawPageButton(DominionButton:Back, "BACK", TRUE).
    END METHOD.

    METHOD PRIVATE VOID DrawPaused():
        mWidgets:Panel(280, 120, 240, (IF mUi:SoundOn = ? THEN 224 ELSE 258), "", 3).
        mBank:DrawTextCentred(mCanvas, TRUE, "PAUSED", 280, 240, 132, mWidgets:Hue(DominionTint:TextHi), 2).
        DrawPageButton(DominionButton:Resume, "RESUME", TRUE).
        DrawPageButton(DominionButton:Help, "HELP AND RULES", FALSE).
        DrawPageButton(DominionButton:Details, "CARDS IN SUPPLY", FALSE).
        DrawPageButton(DominionButton:NewGame, "NEW GAME", FALSE).
        DrawPageButton(DominionButton:MainMenu, "MAIN MENU", FALSE).
        IF mUi:SoundOn <> ? THEN DrawPageButton(DominionButton:Sound, (IF mUi:SoundOn THEN "SOUND: ON (M)" ELSE "SOUND: OFF (M)"), FALSE).
    END METHOD.

    METHOD PRIVATE CHARACTER ViewerTitle():
        VAR CHARACTER whose.
        IF mUi:Viewing = DominionViewing:Trash THEN RETURN "THE TRASH".
        whose = CAPS(mGame:World:PlayerAt(mUi:ViewerSeat):PlayerName).
        RETURN whose + (IF mUi:Viewing = DominionViewing:Discard THEN ": DISCARD PILE" ELSE ": THE WHOLE DECK").
    END METHOD.

    /* The cards cheapest first, 9 across and 3 down. */
    METHOD PRIVATE VOID DrawViewer():
        VAR INTEGER cost.
        VAR INTEGER card.
        VAR INTEGER copy.
        VAR INTEGER seen.
        VAR INTEGER slot.
        VAR INTEGER total = ViewedTotal().
        VAR INTEGER shownPage = MINIMUM(mUi:ViewerPage, ViewerPages()).
        VAR INTEGER x.
        VAR INTEGER y.
        mWidgets:Panel(80, 48, 640, 384, SUBSTITUTE("&1: &2 &3, CHEAPEST FIRST", ViewerTitle(), total, (IF total = 1 THEN "CARD" ELSE "CARDS")), 3).
        DO cost = 0 TO 8:
            DO card = INTEGER(CardKind:Copper) TO CardInfo:LastKingdom():
                IF CardInfo:Cost(card) <> cost THEN NEXT.
                DO copy = 1 TO ViewedCountOf(card):
                    slot = seen - 27 * (shownPage - 1).
                    seen = seen + 1.
                    IF slot < 0 OR slot > 26 THEN NEXT.
                    x = 100 + 66 * (slot MODULO 9).
                    y = 76 + 100 * INTEGER(TRUNCATE(slot / 9, 0)).
                    mWidgets:Shadow(x, y, 56, 80).
                    mBank:TableStamp(card):DrawFastTo(mCanvas, x, y).
                END.
            END.
        END.
        IF ViewerPages() > 1 THEN
        DO:
            mBank:SpriteStamp(DominionSprite:ArrowUp, ?):DrawFastTo(mCanvas, 704, 80).
            mBank:DrawText(mCanvas, TRUE, "V", 704, 374, mWidgets:Hue(DominionTint:TextHi), 1).
            mBank:DrawText(mCanvas, TRUE, SUBSTITUTE("PAGE &1 OF &2", shownPage, ViewerPages()), 100, 406, mWidgets:Hue(DominionTint:TextDim), 1).
        END.
        DrawPageButton(DominionButton:Close, "CLOSE", TRUE).
    END METHOD.

END CLASS.
