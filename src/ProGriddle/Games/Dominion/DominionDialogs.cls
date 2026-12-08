/* Draws the dialogs of section 8.4 of the design on top of the dimmed table: the pick from the hand (the asking card at full size, the
   question, how many are picked and the buttons; the hand itself stays bright under it and is drawn by the table), the reaction to an
   attack, the choice between two options, and the choice about cards that are shown. The words and button states come from DominionAsk. The canvas must be in a batch. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionDialogs FINAL:

    VAR PRIVATE PixelCanvas mCanvas.
    VAR PRIVATE StampBank mBank.
    VAR PRIVATE DominionWidgets mWidgets.
    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.

    CONSTRUCTOR PUBLIC DominionDialogs(INPUT poCanvas AS PixelCanvas, INPUT poBank AS StampBank, INPUT poWidgets AS DominionWidgets, INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        mCanvas = poCanvas.
        mBank = poBank.
        mWidgets = poWidgets.
        mGame = poGame.
        mUi = poUi.
    END CONSTRUCTOR.

    /* Draws the dialog that is open, if it is one with a panel. */
    METHOD PUBLIC VOID Draw():
        CASE DominionAsk:DialogOf(mGame):
            WHEN DominionDialog:FromHand THEN DrawFromHand().
            WHEN DominionDialog:React THEN DrawReact().
            WHEN DominionDialog:Option THEN DrawOption().
            WHEN DominionDialog:Reveal THEN DrawReveal().
            WHEN DominionDialog:Several THEN DrawSeveral().
        END CASE.
    END METHOD.

    METHOD PRIVATE VOID DrawZoomCard(INPUT piCard AS INTEGER, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        mCanvas:CheckerRect(piX + 4, piY + 4, 128, 176, mWidgets:Hue(DominionTint:DeskDark), 0).
        mBank:ZoomStamp(piCard):DrawFastTo(mCanvas, piX, piY).
    END METHOD.

    METHOD PRIVATE VOID DrawButton(INPUT poButton AS DominionButton, INPUT pcLabel AS CHARACTER, INPUT plEnabled AS LOGICAL, INPUT plPrimary AS LOGICAL, INPUT piScale AS INTEGER):
        VAR DominionBox box = DominionAsk:ButtonBox(DominionAsk:DialogOf(mGame), poButton).
        VAR CHARACTER state = "normal".
        IF NOT plEnabled THEN state = "disabled".
        ELSE IF mUi:HoverTarget = DominionTarget:Button AND mUi:HoverIndex = INTEGER(poButton) THEN state = "hover".
        mWidgets:Button(box:X, box:Y, box:Wide, box:High, pcLabel, state, plPrimary, piScale).
    END METHOD.

    METHOD PRIVATE VOID DrawFromHand():
        VAR DominionWorld world = mGame:World.
        VAR PendingChoice asked = world:Pending.
        VAR INTEGER picked = Picks:Entries(mUi:Picks).
        VAR LOGICAL attacked = (asked:Seat <> world:ActiveSeat).
        VAR CHARACTER heading = CAPS(CardInfo:Title(asked:Source)).
        VAR CHARACTER range.
        VAR CHARACTER skipWords = DominionAsk:SkipLabel(mGame).
        IF attacked THEN heading = CAPS(world:PlayerAt(world:ActiveSeat):PlayerName) + " PLAYS " + heading.
        mWidgets:Panel(148, 188, 644, 188, "", 3).
        /* a Prophecy asks with no card of its own: its words stand where the card would */
        IF asked:Source >= INTEGER(CardKind:KindEmperorAsk) THEN DrawProphecyWords(154, 194).
        ELSE DrawZoomCard(asked:Source, 154, 194).
        mBank:DrawText(mCanvas, TRUE, heading, 296, 198, mWidgets:Hue((IF attacked THEN DominionTint:TextWarn ELSE DominionTint:TextHi)), 2).
        mBank:DrawText(mCanvas, TRUE, asked:HintText, 296, 222, mWidgets:Hue(DominionTint:Text), 1).
        mBank:DrawText(mCanvas, TRUE, "CLICK CARDS IN YOUR HAND", 296, 252, mWidgets:Hue(DominionTint:TextDim), 1).
        range = (IF asked:MinPicks = asked:MaxPicks THEN "OF " + STRING(asked:MaxPicks) ELSE SUBSTITUTE("OF &1 TO &2", asked:MinPicks, asked:MaxPicks)).
        mBank:DrawText(mCanvas, TRUE, "PICKED", 296, 281, mWidgets:Hue(DominionTint:TextDim), 1).
        mBank:DrawText(mCanvas, TRUE, STRING(picked), 340, 274, mWidgets:Hue(DominionTint:TextHi), 3).
        mBank:DrawText(mCanvas, TRUE, range, 340 + CardText:BigWidth(STRING(picked), 3) + 8, 281, mWidgets:Hue(DominionTint:TextDim), 1).
        mBank:DrawText(mCanvas, TRUE, DominionAsk:MoreWanted(mGame, mUi), 296, 318, mWidgets:Hue(DominionTint:TextWarn), 1).
        DrawButton(DominionButton:Confirm, DominionAsk:ConfirmLabel(mGame, mUi), DominionAsk:ConfirmEnabled(mGame, mUi), TRUE, 1).
        IF LENGTH(skipWords) > 0 THEN DrawButton(DominionButton:Skip, skipWords, TRUE, FALSE, 1).
        DrawButton(DominionButton:Undo, "UNDO PICKS", picked > 0, FALSE, 1).
    END METHOD.

    METHOD PRIVATE VOID DrawReact():
        VAR DominionWorld world = mGame:World.
        VAR INTEGER attack = (IF world:AttackCard = ? THEN INTEGER(CardKind:Militia) ELSE world:AttackCard).
        VAR INTEGER i.
        mWidgets:Panel(120, 64, 560, 300, "AN ATTACK", 3).
        DrawZoomCard(attack, 136, 88).
        DrawZoomCard(world:Pending:Source, 536, 88).
        mBank:DrawTextCentred(mCanvas, TRUE, CAPS(world:PlayerAt(world:ActiveSeat):PlayerName) + " PLAYS", 264, 272, 104, mWidgets:Hue(DominionTint:TextWarn), 1).
        mBank:DrawTextCentred(mCanvas, TRUE, CAPS(CardInfo:Title(attack)), 264, 272, 120, mWidgets:Hue(DominionTint:TextWarn), 2).
        DO i = 0 TO 4:
            mBank:DrawText(mCanvas, TRUE, ">", 344 + 24 * i, 170, mWidgets:Hue(DominionTint:TextWarn), 2).
        END.
        mBank:DrawTextCentred(mCanvas, TRUE, "SHOW YOUR MOAT", 264, 272, 220, mWidgets:Hue(DominionTint:TextHi), 1).
        mBank:DrawTextCentred(mCanvas, TRUE, "TO BLOCK THE ATTACK?", 264, 272, 234, mWidgets:Hue(DominionTint:TextHi), 1).
        DrawButton(DominionButton:Confirm, DominionAsk:ConfirmLabel(mGame, mUi), TRUE, TRUE, 2).
        DrawButton(DominionButton:Skip, DominionAsk:SkipLabel(mGame), TRUE, FALSE, 2).
    END METHOD.

    /* One or two cards turned up, the question about them and its two answers. */
    METHOD PRIVATE VOID DrawReveal():
        VAR PendingChoice asked = mGame:World:Pending.
        VAR INTEGER shown = NUM-ENTRIES(asked:Shown).
        VAR INTEGER i.
        mWidgets:Panel(200, 92, 400, 292, CAPS(CardInfo:Title(asked:Source)), 3).
        /* a card of another player's is named in large letters, so that it is not taken for one's own */
        IF LENGTH(Whose()) > 0 THEN
        DO:
            mBank:DrawTextCentred(mCanvas, TRUE, Whose(), 200, 400, 108, mWidgets:Hue(DominionTint:TextHi), 2).
            mBank:DrawTextCentred(mCanvas, TRUE, (IF asked:Source = INTEGER(CardKind:Spy) THEN "DISCARD IT, OR PUT IT BACK?" ELSE asked:HintText), 200, 400, 129, mWidgets:Hue(DominionTint:Text), 1).
        END.
        ELSE mBank:DrawTextCentred(mCanvas, TRUE, asked:HintText, 200, 400, 120, mWidgets:Hue(DominionTint:TextHi), 1).
        DO i = 1 TO shown:
            DrawZoomCard(INTEGER(ENTRY(i, asked:Shown)), (IF shown = 1 THEN 336 ELSE 252 + 168 * (i - 1)), 140).
        END.
        DrawButton(DominionButton:Confirm, DominionAsk:ConfirmLabel(mGame, mUi), TRUE, TRUE, 1).
        DrawButton(DominionButton:Skip, DominionAsk:SkipLabel(mGame), TRUE, FALSE, 1).
    END METHOD.

    /* Whose cards a Spy or a Thief is showing, or empty for any other question. */
    METHOD PUBLIC CHARACTER Whose():
        VAR DominionWorld world = mGame:World.
        VAR PendingChoice asked = world:Pending.
        VAR CHARACTER victim.
        IF NOT VALID-OBJECT(asked) THEN RETURN "".
        IF asked:Source <> INTEGER(CardKind:Spy) AND asked:Source <> INTEGER(CardKind:Thief) THEN RETURN "".
        IF asked:Source = INTEGER(CardKind:Spy) AND asked:Stage = 1 THEN RETURN "YOUR TOP CARD".
        victim = CAPS(world:PlayerAt(AttackFlow:VictimSeat(world)):PlayerName).
        IF asked:Source = INTEGER(CardKind:Spy) THEN RETURN victim + "'S TOP CARD".
        RETURN (IF asked:Stage = 1 THEN victim + "'S CARDS" ELSE "TAKEN FROM " + victim).
    END METHOD.

    /* The Prophecy of the game in a box the size of a zoomed card, a few words to a line. */
    METHOD PRIVATE VOID DrawProphecyWords(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR CHARACTER rules = REPLACE(ProphecyInfo:RulesText(ProphecyKind:GetEnum(mGame:World:Prophecy)), "|", " ").
        VAR CHARACTER oneWord.
        VAR CHARACTER soFar = "".
        VAR INTEGER y = piY + 28.
        VAR INTEGER i.
        mWidgets:Panel(piX, piY, 128, 176, "PROPHECY", 3).
        DO i = 1 TO NUM-ENTRIES(rules, " "):
            oneWord = CAPS(ENTRY(i, rules, " ")).
            IF LENGTH(soFar) > 0 AND CardText:BigWidth(soFar + " " + oneWord, 1) > 116 THEN
            DO:
                mBank:DrawText(mCanvas, TRUE, soFar, piX + 6, y, mWidgets:Hue(DominionTint:Text), 1).
                y = y + 12.
                soFar = oneWord.
            END.
            ELSE soFar = (IF LENGTH(soFar) = 0 THEN oneWord ELSE soFar + " " + oneWord).
        END.
        mBank:DrawText(mCanvas, TRUE, soFar, piX + 6, y, mWidgets:Hue(DominionTint:Text), 1).
    END METHOD.

    /* A list of options to choose two of: the chosen ones are lit. */
    METHOD PRIVATE VOID DrawSeveral():
        VAR PendingChoice asked = mGame:World:Pending.
        VAR INTEGER choice.
        mWidgets:Panel(200, 130, 400, 220, CAPS(CardInfo:Title(asked:Source)), 3).
        mBank:DrawTextCentred(mCanvas, TRUE, asked:HintText, 200, 400, 150, mWidgets:Hue(DominionTint:TextHi), 1).
        DO choice = 1 TO asked:Allowance:
            DrawButton(DominionButton:GetEnum(INTEGER(DominionButton:Option1) + choice - 1), STRING(choice) + ". " + DominionAsk:OptionLabel(choice),
                       TRUE, LOOKUP(STRING(choice), mUi:Picks) > 0, 1).
        END.
        mBank:DrawTextCentred(mCanvas, TRUE, DominionAsk:MoreWanted(mGame, mUi), 200, 400, 284, mWidgets:Hue(DominionTint:TextWarn), 1).
        DrawButton(DominionButton:Confirm, DominionAsk:ConfirmLabel(mGame, mUi), DominionAsk:ConfirmEnabled(mGame, mUi), TRUE, 1).
    END METHOD.

    METHOD PRIVATE VOID DrawOption():
        VAR PendingChoice asked = mGame:World:Pending.
        mWidgets:Panel(200, 150, 400, 160, CAPS(CardInfo:Title(asked:Source)), 3).
        mBank:DrawText(mCanvas, TRUE, asked:HintText, 220, 180, mWidgets:Hue(DominionTint:TextHi), 1).
        DrawButton(DominionButton:Confirm, DominionAsk:ConfirmLabel(mGame, mUi), TRUE, TRUE, 2).
        DrawButton(DominionButton:Skip, DominionAsk:SkipLabel(mGame), TRUE, FALSE, 2).
    END METHOD.

END CLASS.
