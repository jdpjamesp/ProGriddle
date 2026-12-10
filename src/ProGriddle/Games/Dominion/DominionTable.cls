/* The table screen of Dominion, drawn from the game and the screen state as the design lays it out (section 8.2): the supply piles with their
   counts, the player plates, the trash and the two side buttons, the status bar with the hint line and the main buttons, the cards in play, the
   log, the viewed player's deck and discard pile and hand, and the zoom card of the card under the pointer. It draws into a canvas that is in
   a batch, on top of the desk that the painter has put there, and takes every picture and piece of text from the stamp bank. The table card is
   56 x 80 everywhere. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionTable FINAL:

    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.

    CONSTRUCTOR PUBLIC DominionTable(INPUT poCanvas AS PixelCanvas, INPUT poBank AS StampBank, INPUT poWidgets AS DominionWidgets, INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        mCanvas = poCanvas.
        mBank = poBank.
        mWidgets = poWidgets.
        mGame = poGame.
        mUi = poUi.
    END CONSTRUCTOR.

    /* The seat of the first human player, or 0 when every player is a computer. */
    METHOD PUBLIC INTEGER HumanSeat():
        VAR INTEGER seat.
        DO seat = 1 TO mGame:World:PlayerCount:
            IF mGame:IsHuman(seat) THEN RETURN seat.
        END.
        RETURN 0.
    END METHOD.

    /* The tone row of a seat (Seat1 to Seat4). */
    METHOD PUBLIC DominionRow SeatRow(INPUT piSeat AS INTEGER):
        RETURN DominionRow:GetEnum("Seat" + STRING(piSeat)).
    END METHOD.

    /* True when the human's own cards are the ones on show (the viewed seat is a human's). */
    METHOD PUBLIC LOGICAL ViewingHuman():
        RETURN mGame:IsHuman(mUi:ViewedSeat).
    END METHOD.

    /* True while it is the human's turn to play and no question is waiting. */
    METHOD PUBLIC LOGICAL HumanPlays():
        RETURN mGame:AwaitingHuman() AND NOT VALID-OBJECT(mGame:World:Pending).
    END METHOD.

    /* Draws the whole table screen. */
    METHOD PUBLIC VOID Draw():
        DrawUpper().
        DrawYourArea().
        DrawZoom().
    END METHOD.

    /* Draws everything above the viewed player's own area (rows 0 to 379), the part a dialog dims. */
    METHOD PUBLIC VOID DrawUpper():
        DrawSupply().
        DrawSide().
        DrawStatus().
        DrawInPlay().
        DrawLog().
    END METHOD.

    /* ---------------------------------------------------------------- the supply */

    /* How a pile is shown now: normal, afford (it can be bought or gained: lit ring), dear (it costs more than the coins: dim picture and a padlock), grey (a card that cannot be chosen now), hover or empty. */
    METHOD PUBLIC CHARACTER PileState(INPUT piCard AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR PendingChoice asked = world:Pending.
        VAR INTEGER count = world:PileCount(piCard).
        IF count = 0 THEN RETURN "empty".
        IF VALID-OBJECT(asked) AND asked:Kind = ChoiceKind:PickFromSupply AND mGame:IsHuman(asked:Seat) THEN
            RETURN (IF world:Choosable(asked, piCard) THEN "afford" ELSE "grey").
        IF HumanPlays() AND world:Phase = TurnPhase:Buying THEN
        DO:
            IF Turn:CanBuy(world, piCard) THEN RETURN "afford".
            RETURN "dear".
        END.
        IF mUi:HoverTarget = DominionTarget:SupplyPile AND mUi:HoverIndex = piCard THEN RETURN "hover".
        RETURN "normal".
    END METHOD.

    METHOD PRIVATE VOID DrawSupply():
        VAR DominionWorld world = mGame:World.
        VAR INTEGER place.
        VAR INTEGER card.
        VAR INTEGER pileX.
        VAR INTEGER pileY.
        DO place = 1 TO world:SupplyTotal:
            card = world:SupplyCardAt(place).
            pileX = DominionLayout:PileX(world, card).
            pileY = DominionLayout:PileY(world, card).
            DrawPile(card, pileX, pileY, world:PileCount(card), PileState(card)).
            IF card = INTEGER(CardKind:Riverboat) AND world:BoatCard <> ? THEN DrawBoatSlip(pileX, pileY, world:BoatCard).
            IF world:PileDebt(card) > 0 THEN DrawPileDebt(pileX, pileY, world:PileDebt(card)).
            ELSE IF world:ProphecyActive(ProphecyKind:FlourishingTrade) AND CardInfo:Cost(card) > 0 THEN DrawCheaper(pileX, pileY).
            IF CardInfo:IsKingdomCard(card) AND world:KingdomPlaceOf(card) = 11 THEN
                mBank:DrawText(mCanvas, FALSE, "PROPHECY", pileX + 12, pileY - 7, mWidgets:Shade(DominionRow:Prophecy, 2), 1).
        END.
    END METHOD.

    /* The Debt lying on a pile (Harsh Winter), at the top left of its picture. */
    METHOD PRIVATE VOID DrawPileDebt(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piDebt AS INTEGER):
        mBank:SpriteStamp(DominionSprite:Debt13, ?):DrawFastTo(mCanvas, piX + 2, piY + 12).
        mBank:DrawText(mCanvas, FALSE, STRING(piDebt), piX + 7, piY + 16, mWidgets:Hue(DominionTint:DebtText), 1).
    END METHOD.

    /* Under Flourishing Trade the price printed on a card is one too high: a small tag says so. */
    METHOD PRIVATE VOID DrawCheaper(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        mWidgets:Box(piX + 2, piY + 12, 13, 9, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(piX + 3, piY + 13, 11, 7, mWidgets:Hue(DominionTint:Paper)).
        mBank:DrawText(mCanvas, FALSE, "-1", piX + 5, piY + 14, mWidgets:Hue(DominionTint:Ink), 1).
    END METHOD.

    /* The card the Riverboat plays: a paper slip tied across its pile. */
    METHOD PRIVATE VOID DrawBoatSlip(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piCard AS INTEGER):
        VAR INTEGER x = piX - 2.
        VAR INTEGER y = piY + 33.
        mWidgets:Box(x + 30, y - 2, 1, 2, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(x, y, 60, 11, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(x + 1, y + 1, 58, 9, mWidgets:Hue(DominionTint:Paper)).
        mWidgets:Box(x + 1, y + 1, 3, 9, mWidgets:Shade(DominionRow:Action, 3)).
        mWidgets:Box(x + 56, y + 1, 3, 9, mWidgets:Shade(DominionRow:Action, 3)).
        mBank:DrawTextCentred(mCanvas, FALSE, CAPS(CardInfo:ShortTitle(piCard)), x, 60, y + 3, mWidgets:Hue(DominionTint:Ink), 1).
    END METHOD.

    /* True while the human who is buying owes Debt, so that nothing can be bought. */
    METHOD PRIVATE LOGICAL HumanOwes():
        RETURN HumanPlays() AND mGame:World:PlayerAt(mGame:World:ActiveSeat):Debt > 0.
    END METHOD.

    /* The layers of a stack of cards that shows how tall it is: none for one card or none, one edge for up to five, two for more. */
    METHOD PRIVATE INTEGER Layers(INPUT piCount AS INTEGER):
        RETURN (IF piCount <= 1 THEN 0 ELSE (IF piCount <= 5 THEN 1 ELSE 2)).
    END METHOD.

    METHOD PRIVATE VOID DrawPile(INPUT piCard AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piCount AS INTEGER, INPUT pcState AS CHARACTER):
        VAR INTEGER layer.
        VAR INTEGER stackLayers.
        VAR CHARACTER panelTitle.
        IF piCount = 0 THEN
        DO:
            mBank:SpriteStamp(DominionSprite:EmptySlot, ?):DrawFastTo(mCanvas, piX, piY).
            panelTitle = CAPS(CardInfo:Title(piCard)).
            mBank:DrawText(mCanvas, FALSE, panelTitle, piX + 28 - INTEGER(TRUNCATE((CardText:SmallWidth(panelTitle, 1) + 1) / 2, 0)), piY + 34, mWidgets:Hue(DominionTint:Slot), 1).
            mBank:DrawText(mCanvas, FALSE, "EMPTY", piX + 19, piY + 42, mWidgets:Hue(DominionTint:Slot), 1).
            mWidgets:Badge(piX + 58, piY - 4, 0, 2).
            RETURN.
        END.
        stackLayers = Layers(piCount).
        DO layer = stackLayers TO 1 BY -1:
            mWidgets:Box(piX + 2 * layer, piY + 2 * layer, 56, 80, mWidgets:Hue(DominionTint:Ink)).
            mWidgets:Box(piX + 2 * layer + 1, piY + 2 * layer + 1, 54, 78, mWidgets:Shade(DominionRow:Back, (IF layer = 1 THEN 4 ELSE 5))).
        END.
        mWidgets:Shadow(piX + 2 * stackLayers, piY + 2 * stackLayers, 56, 80).
        mBank:TableStamp(piCard):DrawFastTo(mCanvas, piX, piY).
        CASE pcState:
            WHEN "dear" THEN
            DO:
                mWidgets:Dim(piX + 4, piY + 14, 48, 28).
                mBank:SpriteStamp((IF HumanOwes() THEN DominionSprite:Owe ELSE DominionSprite:Padlock), ?):DrawFastTo(mCanvas, piX + 8, piY + 48).
            END.
            WHEN "afford" THEN mWidgets:GlowRing(piX, piY, 56, 80).
            WHEN "hover" THEN mWidgets:Ring(piX, piY, 56, 80, mWidgets:Hue(DominionTint:Hover), 1, FALSE).
            WHEN "grey" THEN mWidgets:Dim(piX, piY, 56, 80).
        END CASE.
        mWidgets:Badge(piX + 58, piY - 4, piCount, 2).
    END METHOD.

    /* ---------------------------------------------------------------- the right column: the plates, the trash and the two buttons */

    METHOD PRIVATE VOID DrawSide():
        VAR INTEGER seat.
        VAR CardZone trashed = mGame:World:TrashPile.
        DO seat = 1 TO mGame:World:PlayerCount:
            DrawPlate(seat).
        END.
        IF trashed:Total > 0 THEN DrawStack(DominionLayout:TrashX(), DominionLayout:TrashY(), trashed, DominionRow:Back, 0).
        ELSE
        DO:
            mBank:SpriteStamp(DominionSprite:EmptySlot, ?):DrawFastTo(mCanvas, DominionLayout:TrashX(), DominionLayout:TrashY()).
            mBank:SpriteStamp(DominionSprite:TrashEmpty, ?):DrawFastTo(mCanvas, DominionLayout:TrashX() + 16, DominionLayout:TrashY() + 28).
            mWidgets:Badge(DominionLayout:TrashX() + 58, DominionLayout:TrashY() - 4, 0, -1).
        END.
        mBank:DrawText(mCanvas, FALSE, "TRASH", DominionLayout:TrashX() + 19, DominionLayout:TrashY() + 88, mWidgets:Hue(DominionTint:TextDim), 1).
        mWidgets:Button(DominionLayout:SideButtonX(), DominionLayout:SupplyButtonY(), 112, 20, "CARDS IN SUPPLY", ButtonState(DominionButton:Details, TRUE), FALSE, 1).
        mWidgets:Button(DominionLayout:SideButtonX(), DominionLayout:HelpButtonY(), 112, 20, "HELP AND RULES", ButtonState(DominionButton:Help, TRUE), FALSE, 1).
        IF mUi:SoundOn <> ? THEN
            mWidgets:Button(DominionLayout:SideButtonX(), DominionLayout:SoundButtonY(), 112, 20, (IF mUi:SoundOn THEN "SOUND: ON" ELSE "SOUND: OFF"), ButtonState(DominionButton:Sound, TRUE), FALSE, 1).
    END METHOD.

    /* A button's state: "disabled" when it cannot be used, else "hover" while the pointer is on it, else "normal". */
    METHOD PRIVATE CHARACTER ButtonState(INPUT poButton AS DominionButton, INPUT plEnabled AS LOGICAL):
        IF NOT plEnabled THEN RETURN "disabled".
        IF mUi:HoverTarget = DominionTarget:Button AND mUi:HoverIndex = INTEGER(poButton) THEN RETURN "hover".
        RETURN "normal".
    END METHOD.

    METHOD PRIVATE VOID DrawPlate(INPUT piSeat AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR DominionPlayer who = world:PlayerAt(piSeat).
        VAR INTEGER x = DominionLayout:PlateX().
        VAR INTEGER y = DominionLayout:PlateY(piSeat).
        VAR DominionRow seatRow = SeatRow(piSeat).
        VAR DominionFace plateFace = mUi:FaceOf(piSeat).
        VAR LOGICAL isCurrent = (piSeat = world:ActiveSeat AND NOT world:GameOver).
        VAR LOGICAL viewed = (piSeat = mUi:ViewedSeat).
        VAR LOGICAL waiting = (VALID-OBJECT(world:Pending) AND world:Pending:Seat = piSeat AND NOT mGame:IsHuman(piSeat)).
        VAR LOGICAL thinking = (isCurrent AND NOT mGame:IsHuman(piSeat)) OR waiting.
        VAR INTEGER score = Scoring:ScoreOf(world, piSeat).
        VAR INTEGER k.
        VAR INTEGER j.
        VAR INTEGER i.
        VAR INTEGER scoreWide.
        VAR INTEGER countColour.
        VAR CHARACTER scoreText = STRING(score).
        VAR DominionSprite faceSprite.
        mWidgets:Panel(x, y, 196, 40, "", (IF viewed THEN 2 ELSE 3)).
        /* the seat strip down the left edge, then the portrait in an Ink frame on the seat colour */
        mWidgets:Box(x + 1, y + 1, 1, 38, mWidgets:Shade(seatRow, 2)).
        mWidgets:Box(x + 2, y + 1, 2, 38, mWidgets:Shade(seatRow, 3)).
        mWidgets:Box(x + 4, y + 1, 1, 38, mWidgets:Shade(seatRow, 4)).
        mWidgets:Box(x + 8, y + 7, 26, 26, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(x + 9, y + 8, 24, 24, mWidgets:Shade(seatRow, 5)).
        faceSprite = DominionSprite:GetEnum("Face" + STRING(plateFace) + (IF thinking THEN "Think" ELSE "")).
        mBank:SpriteStamp(faceSprite, DominionRow:GetEnum("Seat" + STRING(INTEGER(plateFace) + 1))):DrawFastTo(mCanvas, x + 9, y + 8).
        mBank:DrawText(mCanvas, TRUE, CAPS(SUBSTRING(who:PlayerName, 1, 12)), x + 40, y + 7, (IF isCurrent THEN mWidgets:Hue(DominionTint:TextHi) ELSE mWidgets:Hue(DominionTint:Text)), 1).
        /* the score: the shield and the number at twice the size, right aligned at x + 189 */
        scoreWide = CardText:BigWidth(scoreText, 2).
        mBank:DrawTextRight(mCanvas, TRUE, scoreText, x + 189, y + 5, (IF score < 0 THEN mWidgets:Hue(DominionTint:TextWarn) ELSE mWidgets:Hue(DominionTint:Text)), 2).
        mBank:SpriteStamp(DominionSprite:VictoryPoint, ?):DrawFastTo(mCanvas, x + 189 - scoreWide - 11, y + 8).
        /* the counts of the hand, the deck and the discard pile */
        mBank:SpriteStamp(DominionSprite:IcoHand, ?):DrawFastTo(mCanvas, x + 40, y + 22).
        mBank:SpriteStamp(DominionSprite:IcoDeck, ?):DrawFastTo(mCanvas, x + 80, y + 22).
        mBank:SpriteStamp(DominionSprite:IcoDiscard, ?):DrawFastTo(mCanvas, x + 120, y + 22).
        countColour = (IF viewed THEN mWidgets:Hue(DominionTint:Text) ELSE mWidgets:Hue(DominionTint:TextDim)).
        mBank:DrawText(mCanvas, TRUE, STRING(who:Hand:Total), x + 54, y + 25, countColour, 1).
        mBank:DrawText(mCanvas, TRUE, STRING(who:Deck:Total), x + 94, y + 25, countColour, 1).
        mBank:DrawText(mCanvas, TRUE, STRING(who:Discard:Total), x + 134, y + 25, countColour, 1).
        IF who:Debt > 0 THEN
        DO:
            mBank:SpriteStamp(DominionSprite:Debt9, ?):DrawFastTo(mCanvas, x + 150, y + 23).
            mBank:DrawText(mCanvas, TRUE, STRING(who:Debt), x + 161, y + 25, mWidgets:Hue(DominionTint:TextWarn), 1).
        END.
        IF isCurrent THEN
        DO:
            mWidgets:Ring(x, y, 196, 40, mWidgets:Shade(DominionRow:Lit, 3), 0, FALSE).
            mWidgets:Ring(x, y, 196, 40, mWidgets:Shade(DominionRow:Lit, 4), 1, FALSE).
            mBank:SpriteStamp((IF INTEGER(TRUNCATE(mUi:NowMs / 500, 0)) MODULO 2 = 0 THEN DominionSprite:Lamp1 ELSE DominionSprite:Lamp2), DominionRow:Lit):DrawFastTo(mCanvas, x + 178, y + 24).
        END.
        IF viewed THEN
        DO:
            /* the tab: a seat coloured arrow pointing into the plate from the left, 4 wide and 9 high */
            DO k = 0 TO 3:
                mWidgets:Box(x - 4 + k, y + 15 + k, 1, 9 - 2 * k, (IF k > 0 THEN mWidgets:Shade(seatRow, 3) ELSE mWidgets:Hue(DominionTint:Ink))).
            END.
        END.
        IF waiting THEN
        DO:
            /* a dashed Lit ring one cell outside the plate, 3 on and 3 off */
            DO i = x - 1 TO x + 196:
                IF INTEGER(TRUNCATE(i / 3, 0)) MODULO 2 = 0 THEN
                DO:
                    mCanvas:Plot(i, y - 1, 0, mWidgets:Shade(DominionRow:Lit, 1)).
                    mCanvas:Plot(i, y + 40, 0, mWidgets:Shade(DominionRow:Lit, 1)).
                END.
            END.
            DO j = y - 1 TO y + 40:
                IF INTEGER(TRUNCATE(j / 3, 0)) MODULO 2 = 0 THEN
                DO:
                    mCanvas:Plot(x - 1, j, 0, mWidgets:Shade(DominionRow:Lit, 1)).
                    mCanvas:Plot(x + 196, j, 0, mWidgets:Shade(DominionRow:Lit, 1)).
                END.
            END.
        END.
    END METHOD.

    /* A stack of cards in a zone with its top card face up (or backs, when piHidden is 1) at (piX, piY): the edges that show how tall it is, the shadow, the top card and the count badge. */
    METHOD PRIVATE VOID DrawStack(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT poZone AS CardZone, INPUT poRow AS DominionRow, INPUT piHidden AS INTEGER):
        VAR INTEGER layer.
        VAR INTEGER stackLayers = Layers(poZone:Total).
        IF poZone:Total = 0 THEN
        DO:
            mBank:SpriteStamp(DominionSprite:EmptySlot, ?):DrawFastTo(mCanvas, piX, piY).
            mWidgets:Badge(piX + 58, piY - 4, 0, -1).
            RETURN.
        END.
        DO layer = stackLayers TO 1 BY -1:
            mWidgets:Box(piX + 2 * layer, piY + 2 * layer, 56, 80, mWidgets:Hue(DominionTint:Ink)).
            mWidgets:Box(piX + 2 * layer + 1, piY + 2 * layer + 1, 54, 78, mWidgets:Shade(poRow, (IF layer = 2 AND piHidden = 1 THEN 5 ELSE 4))).
        END.
        mWidgets:Shadow(piX + 2 * stackLayers, piY + 2 * stackLayers, 56, 80).
        IF piHidden = 1 THEN mBank:BackStamp(poRow, FALSE):DrawFastTo(mCanvas, piX, piY).
        ELSE mBank:TableStamp(poZone:CardAt(poZone:Total)):DrawFastTo(mCanvas, piX, piY).
        mWidgets:Badge(piX + 58, piY - 4, poZone:Total, -1).
    END METHOD.

    /* ---------------------------------------------------------------- the status bar and the buttons */

    METHOD PRIVATE VOID DrawStatus():
        IF DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply THEN DrawSupplyQuestion().
        ELSE DrawCounters().
    END METHOD.

    /* While a card is to be gained, the status bar is the question and the main button names the pile under the pointer. */
    METHOD PRIVATE VOID DrawSupplyQuestion():
        VAR PendingChoice asked = mGame:World:Pending.
        VAR INTEGER x = DominionLayout:StatusX().
        VAR INTEGER y = DominionLayout:StatusY().
        VAR INTEGER penX = x + 28.
        VAR LOGICAL anyPrice = (asked:Allowance >= DominionRules:AnyCost()).
        VAR CHARACTER question = CAPS(CardInfo:Title(asked:Source)) + ": GAIN A " + (IF asked:Filter = CardFilter:TreasureCards THEN "TREASURE" ELSE "CARD") + (IF asked:MinCost > 0 THEN " COSTING AT LEAST" ELSE " COSTING UP TO").
        mWidgets:Panel(x, y, DominionLayout:StatusWide(), DominionLayout:StatusHigh(), "", 2).
        mBank:SpriteStamp(DominionSprite:IconScroll, CardInfo:FrameRow(asked:Source)):DrawFastTo(mCanvas, x + 8, y + 7).
        mBank:DrawText(mCanvas, TRUE, question, penX, y + 8, mWidgets:Hue(DominionTint:TextHi), 1).
        IF anyPrice THEN question = CAPS(CardInfo:Title(asked:Source)) + ": GAIN AN ACTION".
        penX = penX + CardText:BigWidth(question, 1) + 8.
        IF anyPrice THEN
            mBank:DrawText(mCanvas, TRUE, question, x + 28, y + 8, mWidgets:Hue(DominionTint:TextHi), 1).
        ELSE
        DO:
        mBank:SpriteStamp(DominionSprite:CntCoin1, DominionRow:Treasure):DrawFastTo(mCanvas, penX, y + 5).
        mBank:DrawText(mCanvas, TRUE, STRING((IF asked:MinCost > 0 THEN asked:MinCost ELSE asked:Allowance)), penX + 16, y + 4, mWidgets:Hue(DominionTint:TextHi), 2).
        IF asked:MaxDebt > 0 THEN DebtMark(penX + 40, y + 5, asked:MaxDebt).
        END.
        mBank:DrawText(mCanvas, TRUE, (IF mUi:HasHint() THEN mUi:HintText ELSE "CLICK ONE OF THE LIT PILES"), x + 28, y + 31,
                       mWidgets:Hue((IF mUi:HasHint() THEN DominionTint:TextWarn ELSE DominionTint:TextDim)), 1).
        mWidgets:Button(DominionLayout:ButtonX(), DominionLayout:MainButtonY(), 124, 19, MainLabel(), ButtonState(DominionButton:Main, HoveredGain() <> ?), TRUE, 1).
    END METHOD.

    /* The pile under the pointer that may be gained now, or unknown. */
    METHOD PUBLIC INTEGER HoveredGain():
        IF DominionAsk:DialogOf(mGame) <> DominionDialog:FromSupply THEN RETURN ?.
        IF mUi:HoverTarget <> DominionTarget:SupplyPile THEN RETURN ?.
        IF PileState(mUi:HoverIndex) <> "afford" THEN RETURN ?.
        RETURN mUi:HoverIndex.
    END METHOD.

    /* Where the number of a counter (1 actions, 2 buys, 3 coins) starts on the status bar. Its icon is 16 to the left of it. */
    METHOD PUBLIC INTEGER CounterX(INPUT piCounter AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR INTEGER penX = DominionLayout:StatusX() + 24.
        VAR INTEGER counter.
        VAR INTEGER amount.
        IF NOT mGame:IsHuman(world:ActiveSeat) THEN penX = penX + CardText:BigWidth(CAPS(world:PlayerAt(world:ActiveSeat):PlayerName), 1) + 8.
        DO counter = 1 TO piCounter - 1:
            amount = (IF counter = 1 THEN world:Actions ELSE world:Buys).
            penX = penX + CardText:BigWidth(STRING(amount), 2) + 4 + CardText:BigWidth(CounterWord(counter, amount), 1) + 8 + 9 + 16.
        END.
        RETURN penX.
    END METHOD.

    /* Where the diamond of the Debt counter is, across the status bar, whether or not any is owed now. Its number is 16 to the right. */
    METHOD PUBLIC INTEGER DebtX():
        RETURN CounterX(3) + CardText:BigWidth(STRING(mGame:World:Coins), 2) + 17.
    END METHOD.

    METHOD PRIVATE CHARACTER CounterWord(INPUT piCounter AS INTEGER, INPUT piAmount AS INTEGER):
        IF piCounter = 1 THEN RETURN (IF piAmount = 1 THEN "ACTION" ELSE "ACTIONS").
        RETURN (IF piAmount = 1 THEN "BUY" ELSE "BUYS").
    END METHOD.

    METHOD PRIVATE VOID DrawCounters():
        VAR DominionWorld world = mGame:World.
        VAR INTEGER x = DominionLayout:StatusX().
        VAR INTEGER y = DominionLayout:StatusY().
        VAR INTEGER penX = x + 8.
        VAR INTEGER counter.
        VAR INTEGER amount.
        VAR INTEGER phase = (IF world:Phase = TurnPhase:Acting THEN 0 ELSE 1).
        VAR INTEGER chip.
        VAR CHARACTER digits.
        VAR CHARACTER word.
        VAR CHARACTER chipState.
        VAR CHARACTER names = "ACTION,BUY,CLEANUP".
        VAR LOGICAL mine = HumanPlays().
        VAR DominionPlayer actor = world:PlayerAt(world:ActiveSeat).
        VAR DominionSprite counterIcon.
        mWidgets:Panel(x, y, DominionLayout:StatusWide(), DominionLayout:StatusHigh(), "", 3).
        IF NOT mGame:IsHuman(world:ActiveSeat) THEN
        DO:
            mBank:DrawText(mCanvas, TRUE, CAPS(actor:PlayerName), penX, y + 6, mWidgets:Hue(DominionTint:TextHi), 1).
            penX = penX + CardText:BigWidth(CAPS(actor:PlayerName), 1) + 8.
        END.
        DO counter = 1 TO 3:
            amount = (IF counter = 1 THEN world:Actions ELSE (IF counter = 2 THEN world:Buys ELSE world:Coins)).
            counterIcon = (IF counter = 1 THEN DominionSprite:CntAction1 ELSE (IF counter = 2 THEN DominionSprite:CntBuy1 ELSE DominionSprite:CntCoin1)).
            mBank:SpriteStamp(counterIcon, DominionRow:Treasure):DrawFastTo(mCanvas, penX, y + 5).
            penX = penX + 16.
            digits = STRING(amount).
            mBank:DrawText(mCanvas, TRUE, digits, penX, y + 4, (IF counter = 3 THEN mWidgets:Hue(DominionTint:TextHi) ELSE mWidgets:Hue(DominionTint:Text)), 2).
            penX = penX + CardText:BigWidth(digits, 2) + 4.
            IF counter < 3 THEN
            DO:
                word = CounterWord(counter, amount).
                mBank:DrawText(mCanvas, TRUE, word, penX, y + 11, mWidgets:Hue(DominionTint:TextDim), 1).
                penX = penX + CardText:BigWidth(word, 1) + 8.
                mWidgets:Box(penX, y + 6, 1, 11, mWidgets:Shade(DominionRow:Panel, 1)).
                penX = penX + 9.
            END.
        END.
        IF actor:Debt > 0 THEN DrawDebtCounter(penX, actor:Debt).
        /* the phase chips, with a small arrow between them */
        DO chip = 0 TO 2:
            chipState = (IF chip = phase AND NOT world:GameOver THEN "lit" ELSE (IF chip < phase THEN "done" ELSE "unlit")).
            mWidgets:Chip(456 + 64 * chip, y + 5, 60, 13, ENTRY(chip + 1, names), chipState).
            IF chip < 2 THEN mBank:DrawText(mCanvas, FALSE, ">", 456 + 64 * chip + 61, y + 9, mWidgets:Hue(DominionTint:TextDim), 1).
        END.
        /* the hint line: a lamp bullet and the sentence */
        mWidgets:Box(x + 8, y + 32, 5, 5, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(x + 9, y + 33, 3, 3, mWidgets:Shade(DominionRow:Lit, 3)).
        mBank:DrawText(mCanvas, TRUE, HintLine(), x + 18, y + 31, HintColour(), 1).
        /* the two buttons: the one that plays every treasure and the main one */
        mWidgets:Button(DominionLayout:ButtonX(), DominionLayout:AutoPlayY(), 124, 18, "AUTOPLAY TREASURES", ButtonState(DominionButton:AutoPlay, mine AND HasTreasure()), FALSE, 1).
        mWidgets:Button(DominionLayout:ButtonX(), DominionLayout:MainButtonY(), 124, 19, MainLabel(), ButtonState(DominionButton:Main, mine), TRUE, 1).
        IF mine AND actor:Debt > 0 THEN DrawPayDebt(actor:Debt).
    END METHOD.

    METHOD PRIVATE VOID DrawPayDebt(INPUT piDebt AS INTEGER):
        VAR DominionBox box = DominionLayout:PayDebtBox().
        mWidgets:Button(box:X, box:Y, box:Wide, box:High, "PAY DEBT (B)", ButtonState(DominionButton:PayDebt, mGame:World:Coins > 0), FALSE, 1).
    END METHOD.

    /* Debt owed beside a price: the red diamond with the number on it. */
    METHOD PRIVATE VOID DebtMark(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piDebt AS INTEGER):
        mBank:SpriteStamp(DominionSprite:Debt13, ?):DrawFastTo(mCanvas, piX, piY).
        mBank:DrawTextCentred(mCanvas, FALSE, STRING(piDebt), piX, 13, piY + 4, mWidgets:Hue(DominionTint:DebtText), 1).
    END METHOD.

    /* Debt on the status bar, one more term of the sentence of the counters: piX is where the coins end. */
    METHOD PRIVATE VOID DrawDebtCounter(INPUT piX AS INTEGER, INPUT piDebt AS INTEGER):
        VAR INTEGER y = DominionLayout:StatusY().
        VAR INTEGER penX = piX + 4.
        VAR CHARACTER digits = STRING(piDebt).
        mWidgets:Box(penX, y + 6, 1, 11, mWidgets:Shade(DominionRow:Panel, 1)).
        penX = penX + 9.
        mBank:SpriteStamp(DominionSprite:CntDebt1, ?):DrawFastTo(mCanvas, penX, y + 5).
        penX = penX + 16.
        mBank:DrawText(mCanvas, TRUE, digits, penX, y + 4, mWidgets:Hue(DominionTint:TextWarn), 2).
        mBank:DrawText(mCanvas, TRUE, "DEBT", penX + CardText:BigWidth(digits, 2) + 4, y + 11, mWidgets:Hue(DominionTint:TextDim), 1).
    END METHOD.

    METHOD PRIVATE LOGICAL HasTreasure():
        VAR INTEGER i.
        VAR CardZone hand = mGame:World:PlayerAt(mGame:World:ActiveSeat):Hand.
        DO i = 1 TO hand:Total:
            IF CardInfo:IsTreasure(hand:CardAt(i)) THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* The label of the main button: it ends the phase it is in, or while a card is to be gained it names the pile under the pointer. */
    METHOD PUBLIC CHARACTER MainLabel():
        VAR INTEGER gain.
        IF DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply THEN
        DO:
            gain = HoveredGain().
            RETURN (IF gain = ? THEN "GAIN A CARD" ELSE "GAIN " + CAPS(CardInfo:Title(gain))).
        END.
        RETURN (IF mGame:World:Phase = TurnPhase:Acting THEN "END ACTIONS" ELSE "END BUYS").
    END METHOD.

    /* The sentence of the hint line: the question waiting for the human, a refusal still showing, what the human may do, or what the computer player is doing. */
    METHOD PUBLIC CHARACTER HintLine():
        VAR DominionWorld world = mGame:World.
        VAR CHARACTER who = CAPS(world:PlayerAt(world:ActiveSeat):PlayerName).
        IF world:GameOver THEN RETURN "THE GAME IS OVER".
        IF mUi:HasHint() THEN RETURN mUi:HintText.
        IF VALID-OBJECT(world:Pending) AND mGame:IsHuman(world:Pending:Seat) THEN RETURN world:Pending:HintText.
        IF VALID-OBJECT(world:Pending) THEN RETURN CAPS(world:PlayerAt(world:Pending:Seat):PlayerName) + " IS DECIDING...".
        IF NOT mGame:IsHuman(world:ActiveSeat) THEN RETURN who + " IS " + (IF world:Phase = TurnPhase:Acting THEN "PLAYING..." ELSE "BUYING...").
        IF world:Phase = TurnPhase:Acting THEN RETURN "PLAY AN ACTION CARD, OR END ACTIONS".
        IF world:PlayerAt(world:ActiveSeat):Debt > 0 THEN
            RETURN SUBSTITUTE("YOU OWE &1: PAY YOUR DEBT BEFORE YOU BUY", world:PlayerAt(world:ActiveSeat):Debt).
        RETURN (IF world:BuysLeft() > 0 THEN "YOU MAY BUY CARDS" ELSE "YOU HAVE NO BUYS LEFT, END YOUR TURN").
    END METHOD.

    METHOD PRIVATE INTEGER HintColour():
        VAR DominionWorld world = mGame:World.
        IF mUi:HasHint() THEN RETURN mWidgets:Hue(DominionTint:TextWarn).
        IF VALID-OBJECT(world:Pending) AND mGame:IsHuman(world:Pending:Seat) THEN RETURN mWidgets:Hue(DominionTint:TextHi).
        IF NOT mGame:IsHuman(world:ActiveSeat) OR VALID-OBJECT(world:Pending) THEN RETURN mWidgets:Hue(DominionTint:TextDim).
        IF world:Phase = TurnPhase:Buying AND HumanOwes() THEN RETURN mWidgets:Hue(DominionTint:TextWarn).
        RETURN mWidgets:Hue(DominionTint:Text).
    END METHOD.

    /* ---------------------------------------------------------------- the cards in play and the log */

    METHOD PRIVATE VOID DrawInPlay():
        VAR CardZone played = mGame:World:PlayerAt(mUi:ViewedSeat):Played.
        VAR INTEGER i.
        VAR INTEGER x.
        VAR CHARACTER panelTitle = "IN PLAY".
        IF NOT ViewingHuman() THEN panelTitle = "IN PLAY: " + CAPS(mGame:World:PlayerAt(mUi:ViewedSeat):PlayerName).
        IF mGame:World:PlayerAt(mUi:ViewedSeat):Coming:Total > 0 THEN
            panelTitle = panelTitle + "   NEXT TURN " + STRING(mGame:World:PlayerAt(mUi:ViewedSeat):Coming:Total).
        mWidgets:Panel(DominionLayout:InPlayX(), DominionLayout:InPlayY(), 412, 120, panelTitle, 3).
        DO i = 1 TO played:Total:
            IF OnItsWay("p" + STRING(i)) THEN NEXT.
            x = DominionLayout:InPlayCardX(i, played:Total).
            mWidgets:Shadow(x, DominionLayout:InPlayCardY(), 56, 80).
            mBank:TableStamp(played:CardAt(i)):DrawFastTo(mCanvas, x, DominionLayout:InPlayCardY()).
            IF i <= mGame:World:PlayerAt(mUi:ViewedSeat):Held THEN DrawLastingTab(x, i = mGame:World:PlayerAt(mUi:ViewedSeat):Held).
            IF mUi:HoverTarget = DominionTarget:InPlayCard AND mUi:HoverIndex = i THEN
                mWidgets:Ring(x, DominionLayout:InPlayCardY(), 56, 80, mWidgets:Hue(DominionTint:Hover), 1, FALSE).
        END.
    END METHOD.

    /* A card left in play from an earlier turn: an hourglass tab over its top edge, and after the last of them a dotted rule. */
    METHOD PRIVATE VOID DrawLastingTab(INPUT piX AS INTEGER, INPUT plLast AS LOGICAL):
        VAR INTEGER y = DominionLayout:InPlayCardY().
        VAR INTEGER j.
        mWidgets:Box(piX + 21, y - 5, 15, 8, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(piX + 22, y - 4, 13, 7, mWidgets:Shade(DominionRow:Duration, 2)).
        mBank:SpriteStamp(DominionSprite:IconHourglass, ?):DrawFastTo(mCanvas, piX + 25, y - 4).
        mBank:DrawTextCentred(mCanvas, FALSE, "LAST TURN", piX, 56, y + 86, mWidgets:Shade(DominionRow:Duration, 2), 1).
        IF plLast THEN
            DO j = y - 2 TO y + 90:
                IF j MODULO 2 = 0 THEN mCanvas:Plot(piX + 58, j, 0, mWidgets:Shade(DominionRow:Duration, 3)).
            END.
    END METHOD.

    /* The kind of a log line: "turn", "gain", "attack" or "plain". */
    METHOD PUBLIC CHARACTER LogKind(INPUT pcLine AS CHARACTER):
        VAR INTEGER card.
        IF INDEX(pcLine, " starts turn ") > 0 OR INDEX(pcLine, " start turn ") > 0 THEN RETURN "turn".
        IF INDEX(pcLine, " buys ") > 0 OR INDEX(pcLine, " gains ") > 0 OR INDEX(pcLine, " buy ") > 0 OR INDEX(pcLine, " gain ") > 0 THEN RETURN "gain".
        DO card = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
            IF CardInfo:IsAttack(card) THEN
                IF INDEX(pcLine, " plays " + CardInfo:Title(card)) > 0 OR INDEX(pcLine, " play " + CardInfo:Title(card)) > 0 THEN RETURN "attack".
        END.
        RETURN "plain".
    END METHOD.

    /* The seat whose name a log line begins with, or 0 for a line that names nobody. */
    METHOD PUBLIC INTEGER LogSeat(INPUT pcLine AS CHARACTER):
        VAR INTEGER seat.
        DO seat = 1 TO mGame:World:PlayerCount:
            IF pcLine BEGINS mGame:World:PlayerAt(seat):PlayerName + " " THEN RETURN seat.
        END.
        RETURN 0.
    END METHOD.

    /* The Prophecy of the game across the top of the log panel: asleep, with its Sun tokens, or in force, in the Omen colours with the start
       of its rule. Resting the pointer on it shows the whole card. */
    METHOD PRIVATE VOID DrawProphecy():
        VAR DominionWorld world = mGame:World.
        VAR ProphecyKind foretold = ProphecyKind:GetEnum(world:Prophecy).
        VAR DominionBox box = DominionLayout:ProphecyBox().
        VAR LOGICAL awake = (world:Suns = 0).
        VAR DominionRow tones = (IF awake THEN DominionRow:Omen ELSE DominionRow:Prophecy).
        VAR INTEGER x = box:X.
        VAR INTEGER y = box:Y.
        VAR INTEGER ink = mWidgets:Hue(DominionTint:Ink).
        VAR INTEGER total = MAXIMUM(DominionRules:SunsFor(world:PlayerCount), world:Suns).
        VAR INTEGER pitch = (IF total <= 10 THEN 11 ELSE 9).
        VAR INTEGER i.
        VAR CHARACTER rule.
        mWidgets:Box(x, y, box:Wide, box:High, ink).
        mWidgets:Box(x + 1, y + 1, box:Wide - 2, box:High - 2, mWidgets:Shade(tones, 3)).
        mWidgets:Box(x + 1, y + 1, box:Wide - 2, 1, mWidgets:Shade(tones, 2)).
        mWidgets:Box(x + 1, y + box:High - 2, box:Wide - 2, 1, mWidgets:Shade(tones, 4)).
        mWidgets:Box(x + 3, y + 3, box:Wide - 6, box:High - 6, mWidgets:Hue(DominionTint:Paper)).
        mBank:SpriteStamp((IF awake THEN DominionSprite:IconSun ELSE DominionSprite:IconEye), ?):DrawFastTo(mCanvas, x + 6, y + 5).
        mBank:DrawText(mCanvas, TRUE, CAPS(ProphecyInfo:Title(foretold)), x + 16, y + 5, ink, 1).
        IF awake THEN
        DO:
            mWidgets:Box(x + box:Wide - 43, y + 4, 37, 9, ink).
            mWidgets:Box(x + box:Wide - 42, y + 5, 35, 7, mWidgets:Shade(DominionRow:Omen, 4)).
            mBank:DrawText(mCanvas, FALSE, "IN FORCE", x + box:Wide - 40, y + 6, mWidgets:Hue(DominionTint:Paper), 1).
            rule = CAPS(REPLACE(ProphecyInfo:RulesText(foretold), "|", " ")).
            IF LENGTH(rule) > 51 THEN rule = SUBSTRING(rule, 1, 49) + "..".
            mBank:DrawText(mCanvas, FALSE, rule, x + 6, y + 18, ink, 1).
            DO i = x + 4 TO x + box:Wide - 4 BY 8:
                mCanvas:Plot(i, y - 1, 0, mWidgets:Shade(DominionRow:Omen, 2)).
                mCanvas:Plot(i, y - 2, 0, mWidgets:Shade(DominionRow:Omen, 1)).
            END.
        END.
        ELSE
        DO:
            mBank:DrawTextRight(mCanvas, FALSE, "ASLEEP", x + box:Wide - 6, y + 6, mWidgets:Shade(DominionRow:Prophecy, 4), 1).
            DO i = 1 TO total:
                mBank:SpriteStamp((IF i <= world:Suns THEN DominionSprite:Sun1 ELSE DominionSprite:Sun0), DominionRow:Omen):DrawFastTo(mCanvas, x + 6 + pitch * (i - 1), y + 16).
            END.
            mBank:DrawTextRight(mCanvas, FALSE, SUBSTITUTE("&1 OF &2 SUNS LEFT", world:Suns, total), x + box:Wide - 6, y + 19, ink, 1).
        END.
    END METHOD.

    /* How an Event is shown now: afford (it can be bought: lit ring), dear (it costs more than the coins, or Debt is owed: dim picture and a
       padlock or the owe mark), grey (a question about the supply is open), hover or normal. */
    METHOD PUBLIC CHARACTER EventState(INPUT piSlot AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR PendingChoice asked = world:Pending.
        IF VALID-OBJECT(asked) THEN RETURN "grey".
        IF HumanPlays() AND world:Phase = TurnPhase:Buying THEN
        DO:
            IF EventEffect:CanBuy(world, world:EventAt(piSlot)) THEN RETURN (IF mUi:HoverTarget = DominionTarget:Event AND mUi:HoverIndex = piSlot THEN "hover" ELSE "afford").
            RETURN "dear".
        END.
        IF mUi:HoverTarget = DominionTarget:Event AND mUi:HoverIndex = piSlot THEN RETURN "hover".
        RETURN "normal".
    END METHOD.

    /* The Events under the Prophecy strip, or at the top of the log panel: their cards, and when there is one the note that says what an Event is. */
    METHOD PRIVATE VOID DrawEvents():
        VAR DominionWorld world = mGame:World.
        VAR DominionBox box.
        VAR INTEGER slot.
        VAR CHARACTER state.
        DO slot = 1 TO world:EventTotal:
            box = DominionLayout:EventBox(slot, world:Prophecy <> ?).
            state = EventState(slot).
            mBank:EventTableStamp(world:EventAt(slot)):DrawFastTo(mCanvas, box:X, box:Y).
            CASE state:
                WHEN "dear" THEN
                DO:
                    mWidgets:Dim(box:X + 4, box:Y + 14, 48, 28).
                    mBank:SpriteStamp((IF HumanOwes() THEN DominionSprite:Owe ELSE DominionSprite:Padlock), ?):DrawFastTo(mCanvas, box:X + 58, box:Y + 17).
                END.
                WHEN "afford" THEN mWidgets:GlowRing(box:X, box:Y, box:Wide, box:High).
                WHEN "hover" THEN mWidgets:Ring(box:X, box:Y, box:Wide, box:High, mWidgets:Hue(DominionTint:Hover), 1, FALSE).
                WHEN "grey" THEN mWidgets:Dim(box:X, box:Y, box:Wide, box:High).
            END CASE.
        END.
        IF world:EventTotal = 1 THEN
        DO:
            box = DominionLayout:EventBox(2, world:Prophecy <> ?).
            mBank:DrawText(mCanvas, FALSE, "AN EVENT IS BOUGHT", box:X + 6, box:Y + 20, mWidgets:Hue(DominionTint:TextDim), 1).
            mBank:DrawText(mCanvas, FALSE, "WITH A BUY. IT IS", box:X + 6, box:Y + 28, mWidgets:Hue(DominionTint:TextDim), 1).
            mBank:DrawText(mCanvas, FALSE, "NOT A CARD.", box:X + 6, box:Y + 36, mWidgets:Hue(DominionTint:TextDim), 1).
        END.
    END METHOD.

    METHOD PRIVATE VOID DrawLog():
        VAR DominionLog gameLog = mGame:World:GameLog.
        VAR LOGICAL foretold = (mGame:World:Prophecy <> ?).
        VAR LOGICAL withEvents = (mGame:World:EventTotal > 0).
        VAR LOGICAL titled = NOT (foretold OR withEvents).
        VAR INTEGER pitch = (IF withEvents THEN 10 ELSE 12).
        VAR INTEGER shown = MINIMUM(gameLog:Total, (IF foretold AND withEvents THEN 2 ELSE IF withEvents THEN 5 ELSE IF foretold THEN 6 ELSE 8)).
        VAR INTEGER top = (IF foretold AND withEvents THEN 351 ELSE IF withEvents THEN 320 ELSE DominionLayout:LogY() + (IF foretold THEN 40 ELSE 18)).
        VAR INTEGER i.
        VAR INTEGER y.
        VAR INTEGER seat.
        VAR INTEGER colour.
        VAR CHARACTER logLine.
        VAR CHARACTER lineKind.
        mWidgets:Panel(DominionLayout:LogX(), DominionLayout:LogY(), 224, 120, (IF titled THEN "LOG" ELSE ""), 3).
        IF foretold THEN DrawProphecy().
        IF withEvents THEN DrawEvents().
        DO i = 1 TO shown:
            logLine = gameLog:LineAt(shown - i + 1).
            lineKind = LogKind(logLine).
            seat = LogSeat(logLine).
            y = top + pitch * (i - 1).
            IF seat > 0 THEN
            DO:
                mWidgets:Box(DominionLayout:LogX() + 6, y + 1, 5, 5, mWidgets:Hue(DominionTint:Ink)).
                mWidgets:Box(DominionLayout:LogX() + 7, y + 2, 3, 3, mWidgets:Shade(SeatRow(seat), 3)).
            END.
            CASE lineKind:
                WHEN "gain" THEN colour = mWidgets:Hue(DominionTint:TextGood).
                WHEN "attack" THEN colour = mWidgets:Hue(DominionTint:TextWarn).
                WHEN "turn" THEN colour = mWidgets:Shade(DominionRow:Brass, 2).
                OTHERWISE colour = (IF i = shown THEN mWidgets:Hue(DominionTint:Text) ELSE mWidgets:Hue(DominionTint:TextDim)).
            END CASE.
            mBank:DrawText(mCanvas, TRUE, CAPS(SUBSTRING(logLine, 1, 32)), DominionLayout:LogX() + 14, y, colour, 1).
        END.
        mBank:SpriteStamp(DominionSprite:ArrowUp, ?):DrawFastTo(mCanvas, DominionLayout:LogX() + 213, DominionLayout:LogY() + (IF titled THEN 3 ELSE 109)).
    END METHOD.

    /* ---------------------------------------------------------------- the viewed player's area: deck, discard pile and hand */

    /* Draws the viewed player's own area: the deck, the discard pile and the hand. Under a pick from the supply the hand cannot be used. */
    METHOD PUBLIC VOID DrawYourArea():
        VAR DominionPlayer viewed = mGame:World:PlayerAt(mUi:ViewedSeat).
        VAR DominionRow toneRow = SeatRow(mUi:ViewedSeat).
        mBank:DrawText(mCanvas, FALSE, "DECK", DominionLayout:DeckX() + 2, 384, mWidgets:Hue(DominionTint:TextDim), 1).
        mBank:DrawText(mCanvas, FALSE, "DISCARD", DominionLayout:DiscardX() + 2, 384, mWidgets:Hue(DominionTint:TextDim), 1).
        DrawStack(DominionLayout:DeckX(), DominionLayout:HandY(), viewed:Deck, toneRow, 1).
        DrawDeckShadows(viewed:Deck, toneRow).
        DrawStack(DominionLayout:DiscardX(), DominionLayout:HandY(), viewed:Discard, toneRow, 0).
        IF ViewingHuman() THEN DrawHand().
        ELSE DrawOtherHand(viewed, toneRow).
        IF DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply THEN mWidgets:Dim(148, 384, 644, 92).
    END METHOD.

    /* The Shadow cards in a deck: the top card shows the Shadow back when it is one, and a badge on the deck counts them all. */
    METHOD PRIVATE VOID DrawDeckShadows(INPUT poDeck AS CardZone, INPUT poRow AS DominionRow):
        VAR INTEGER x = DominionLayout:DeckX().
        VAR INTEGER y = DominionLayout:HandY().
        VAR INTEGER shadows = ShadowsIn(poDeck).
        VAR INTEGER wide = (IF shadows < 10 THEN 20 ELSE 26).
        IF shadows = 0 THEN RETURN.
        IF CardInfo:IsShadow(poDeck:CardAt(poDeck:Total)) THEN
        DO:
            mBank:SpriteStamp(DominionSprite:BackShadowTable, poRow):DrawFastTo(mCanvas, x, y).
            mWidgets:Badge(x + 58, y - 4, poDeck:Total, -1).
        END.
        mWidgets:Box(x - 2, y + 71, wide, 13, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(x - 1, y + 72, wide - 2, 11, mWidgets:Shade(DominionRow:Shadow, 2)).
        mWidgets:Box(x, y + 73, wide - 4, 9, mWidgets:Shade(DominionRow:Shadow, 5)).
        mBank:SpriteStamp(DominionSprite:IconMoon, ?):DrawFastTo(mCanvas, x + 1, y + 74).
        mBank:DrawText(mCanvas, TRUE, STRING(shadows), x + 10, y + 74, mWidgets:Hue(DominionTint:Paper), 1).
    END METHOD.

    /* How many Shadow cards a zone holds. */
    METHOD PUBLIC INTEGER ShadowsIn(INPUT poZone AS CardZone):
        VAR INTEGER i.
        VAR INTEGER made.
        DO i = 1 TO poZone:Total:
            IF CardInfo:IsShadow(poZone:CardAt(i)) THEN made = made + 1.
        END.
        RETURN made.
    END METHOD.

    /* How a card of the human's hand is shown: playable (raised, lit), unplayable (picture dimmed), selected (raised, ringed, ticked), grey (cannot be chosen now), hover (raised a little) or normal. */
    METHOD PUBLIC CHARACTER HandState(INPUT piPosition AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR PendingChoice asked = world:Pending.
        VAR INTEGER card = world:CardInReach(mUi:ViewedSeat, piPosition).
        IF VALID-OBJECT(asked) AND mGame:IsHuman(asked:Seat) AND asked:Kind = ChoiceKind:PickFromHand THEN
        DO:
            IF LOOKUP(STRING(piPosition), mUi:Picks) > 0 THEN RETURN "selected".
            IF NOT asked:Allows(card) THEN RETURN "grey".
            IF piPosition > world:PlayerAt(mUi:ViewedSeat):Hand:Total AND NOT asked:FromDeckToo THEN RETURN "grey".
            IF Picks:Entries(mUi:Picks) >= asked:MaxPicks THEN RETURN "grey".
            RETURN (IF mUi:HoverTarget = DominionTarget:HandCard AND mUi:HoverIndex = piPosition THEN "hover" ELSE "normal").
        END.
        IF HumanPlays() AND mGame:World:ActiveSeat = mUi:ViewedSeat THEN
        DO:
            IF world:Phase = TurnPhase:Acting THEN
            DO:
                IF world:Actions > 0 AND world:IsAction(card) THEN RETURN "playable".
                RETURN "unplayable".
            END.
            IF CardInfo:IsTreasure(card) THEN RETURN "playable".
            RETURN "unplayable".
        END.
        IF mUi:HoverTarget = DominionTarget:HandCard AND mUi:HoverIndex = piPosition THEN RETURN "hover".
        RETURN "normal".
    END METHOD.

    /* True for a card an animation is bringing, which is not shown in its place yet. A dialog has no animations, so it shows every card. */
    METHOD PRIVATE LOGICAL OnItsWay(INPUT pcTag AS CHARACTER):
        VAR DominionDialog dialog.
        IF LOOKUP(pcTag, mUi:HiddenCards) = 0 THEN RETURN FALSE.
        dialog = DominionAsk:DialogOf(mGame).
        RETURN dialog = DominionDialog:NoDialog OR dialog = DominionDialog:FromSupply.
    END METHOD.

    /* How far a card of the hand is raised in a state. */
    METHOD PRIVATE INTEGER Lift(INPUT pcState AS CHARACTER):
        CASE pcState:
            WHEN "playable" THEN RETURN 4.
            WHEN "selected" THEN RETURN 8.
            WHEN "hover" THEN RETURN 2.
            OTHERWISE RETURN 0.
        END CASE.
    END METHOD.

    /* The hand, followed by the Shadow cards still in the deck, framed to say where they are. */
    METHOD PRIVATE VOID DrawHand():
        VAR INTEGER pass.
        VAR INTEGER i.
        VAR INTEGER lift.
        VAR INTEGER inHand = mGame:World:PlayerAt(mUi:ViewedSeat):Hand:Total.
        VAR INTEGER total = mGame:World:ReachTotal(mUi:ViewedSeat).
        VAR INTEGER frameX.
        IF total > inHand THEN
        DO:
            frameX = DominionLayout:HandCardX(inHand + 1, total) - 3.
            mWidgets:Ring(frameX, DominionLayout:HandY(), DominionLayout:HandCardX(total, total) + 59 - frameX, 80, mWidgets:Hue(DominionTint:TextDim), 3, TRUE).
            mBank:DrawText(mCanvas, FALSE, "IN DECK", frameX + 2, 380, mWidgets:Hue(DominionTint:TextDim), 1).
        END.
        /* the cards that stay down are drawn first and the raised ones after them, so a raised card is never hidden by its neighbour */
        DO pass = 1 TO 2:
            DO i = 1 TO total:
                lift = Lift(HandState(i)).
                IF (pass = 1 AND lift > 0) OR (pass = 2 AND lift = 0) OR OnItsWay("h" + STRING(i)) THEN NEXT.
                DrawHandCard(i, DominionLayout:HandCardX(i, total)).
            END.
        END.
    END METHOD.

    /* One card of the viewed hand as it is shown now, with its left at piX: where it belongs, or on the way there. */
    METHOD PUBLIC VOID DrawHandCard(INPUT piPosition AS INTEGER, INPUT piX AS INTEGER):
        VAR CHARACTER state = HandState(piPosition).
        VAR INTEGER lift = Lift(state).
        VAR INTEGER y = DominionLayout:HandY() - lift.
        mWidgets:Shadow(piX, y + INTEGER(TRUNCATE(lift / 2, 0)), 56, 80).
        mBank:TableStamp(mGame:World:CardInReach(mUi:ViewedSeat, piPosition)):DrawFastTo(mCanvas, piX, y).
        CASE state:
            WHEN "playable" THEN mWidgets:GlowRing(piX, y, 56, 80).
            WHEN "selected" THEN
            DO:
                mWidgets:Ring(piX, y, 56, 80, mWidgets:Hue(DominionTint:Select), 1, FALSE).
                mWidgets:Ring(piX, y, 56, 80, mWidgets:Hue(DominionTint:Glow), 2, FALSE).
                mBank:SpriteStamp(DominionSprite:Tick, ?):DrawFastTo(mCanvas, piX + 44, y + 3).
            END.
            WHEN "hover" THEN mWidgets:Ring(piX, y, 56, 80, mWidgets:Hue(DominionTint:Hover), 1, FALSE).
            WHEN "unplayable" THEN mWidgets:Dim(piX + 4, y + 14, 48, 28).
            WHEN "grey" THEN mWidgets:Dim(piX, y, 56, 80).
        END CASE.
    END METHOD.

    /* The hand of another player is never shown: their cards face down in their seat colour, a ribbon that says whose area it is, and the way back to your own hand. */
    METHOD PRIVATE VOID DrawOtherHand(INPUT poPlayer AS DominionPlayer, INPUT poRow AS DominionRow):
        VAR INTEGER i.
        VAR INTEGER x.
        VAR INTEGER human = HumanSeat().
        VAR CHARACTER ribbon = "VIEWING " + CAPS(poPlayer:PlayerName).
        VAR CHARACTER counted = "HAND: " + STRING(poPlayer:Hand:Total) + (IF poPlayer:Hand:Total = 1 THEN " CARD" ELSE " CARDS") + ", FACE DOWN".
        VAR INTEGER wide = CardText:BigWidth(ribbon, 2) + 24.
        DO i = 1 TO poPlayer:Hand:Total:
            x = DominionLayout:HandCardX(i, poPlayer:Hand:Total).
            mWidgets:Shadow(x, DominionLayout:HandY(), 56, 80).
            mBank:BackStamp(poRow, FALSE):DrawFastTo(mCanvas, x, DominionLayout:HandY()).
        END.
        mWidgets:Box(284, 412, wide, 22, mWidgets:Hue(DominionTint:Ink)).
        mWidgets:Box(285, 413, wide - 2, 20, mWidgets:Shade(poRow, 3)).
        mWidgets:Box(285, 413, wide - 2, 2, mWidgets:Shade(poRow, 2)).
        mWidgets:Box(285, 431, wide - 2, 2, mWidgets:Shade(poRow, 4)).
        mBank:DrawText(mCanvas, TRUE, ribbon, 284 + 12, 418, (IF poRow = DominionRow:Seat3 THEN mWidgets:Hue(DominionTint:Ink) ELSE mWidgets:Hue(DominionTint:Paper)), 2).
        mBank:DrawText(mCanvas, TRUE, counted, 284, 438, mWidgets:Hue(DominionTint:TextDim), 1).
        IF human > 0 THEN
            mWidgets:Button(600, 438, 188, 24, "BACK TO YOUR HAND (" + STRING(mGame:World:PlayerAt(human):Hand:Total) + ")", ButtonState(DominionButton:BackToHand, TRUE), FALSE, 1).
    END METHOD.

    /* ---------------------------------------------------------------- the zoom card */

    /* The card under the pointer whose zoom card is shown, or unknown for none. */
    METHOD PUBLIC INTEGER ZoomedCard():
        VAR DominionWorld world = mGame:World.
        IF NOT mUi:ZoomShows() THEN RETURN ?.
        CASE mUi:HoverTarget:
            WHEN DominionTarget:SupplyPile THEN RETURN mUi:HoverIndex.
            WHEN DominionTarget:HandCard THEN
            DO:
                IF mUi:HoverIndex < 1 OR mUi:HoverIndex > world:ReachTotal(mUi:ViewedSeat) OR NOT ViewingHuman() THEN RETURN ?.
                RETURN world:CardInReach(mUi:ViewedSeat, mUi:HoverIndex).
            END.
            WHEN DominionTarget:InPlayCard THEN
            DO:
                IF mUi:HoverIndex < 1 OR mUi:HoverIndex > world:PlayerAt(mUi:ViewedSeat):Played:Total THEN RETURN ?.
                RETURN world:PlayerAt(mUi:ViewedSeat):Played:CardAt(mUi:HoverIndex).
            END.
            WHEN DominionTarget:Trash THEN RETURN (IF world:TrashPile:Total > 0 THEN world:TrashPile:CardAt(world:TrashPile:Total) ELSE ?).
            OTHERWISE RETURN ?.
        END CASE.
    END METHOD.

    /* Draws the zoom card of the card under the pointer, when it has rested there long enough. */
    METHOD PUBLIC VOID DrawZoom():
        VAR INTEGER card = ZoomedCard().
        VAR INTEGER x.
        VAR INTEGER y = DominionLayout:ZoomY().
        IF mUi:ZoomShows() AND mUi:HoverTarget = DominionTarget:Prophecy AND mGame:World:Prophecy <> ? THEN DrawProphecyZoom().
        IF mUi:ZoomShows() AND mUi:HoverTarget = DominionTarget:Event AND mUi:HoverIndex >= 1 AND mUi:HoverIndex <= mGame:World:EventTotal THEN DrawEventZoom().
        IF card = ? THEN RETURN.
        x = DominionLayout:ZoomX().
        /* the shadow of a floating card: a chessboard of Desk Dark, 4 cells right and down */
        mCanvas:CheckerRect(x + 4, y + 4, 128, 176, mWidgets:Hue(DominionTint:DeskDark), 0).
        mBank:ZoomStamp(card):DrawFastTo(mCanvas, x, y).
        IF mUi:ZoomFading() THEN mCanvas:CheckerRect(x, y, 128, 176, mWidgets:Hue(DominionTint:DeskDark), 1).
    END METHOD.

    METHOD PRIVATE VOID DrawEventZoom():
        VAR DominionBox box = DominionLayout:ProphecyZoomBox().
        mCanvas:CheckerRect(box:X + 4, box:Y + 4, box:Wide, box:High, mWidgets:Hue(DominionTint:DeskDark), 0).
        mBank:EventZoomStamp(mGame:World:EventAt(mUi:HoverIndex)):DrawFastTo(mCanvas, box:X, box:Y).
        IF mUi:ZoomFading() THEN mCanvas:CheckerRect(box:X, box:Y, box:Wide, box:High, mWidgets:Hue(DominionTint:DeskDark), 1).
    END METHOD.

    METHOD PRIVATE VOID DrawProphecyZoom():
        VAR DominionWorld world = mGame:World.
        VAR DominionBox box = DominionLayout:ProphecyZoomBox().
        mCanvas:CheckerRect(box:X + 4, box:Y + 4, box:Wide, box:High, mWidgets:Hue(DominionTint:DeskDark), 0).
        mBank:ProphecyStamp(ProphecyKind:GetEnum(world:Prophecy), world:Suns, MAXIMUM(DominionRules:SunsFor(world:PlayerCount), world:Suns)):DrawFastTo(mCanvas, box:X, box:Y).
        IF mUi:ZoomFading() THEN mCanvas:CheckerRect(box:X, box:Y, box:Wide, box:High, mWidgets:Hue(DominionTint:DeskDark), 1).
    END METHOD.

END CLASS.
