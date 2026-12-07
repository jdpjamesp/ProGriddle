/* A whole game from the title to the end screen the way the window drives it: the clock ticks the computers, the human's moves are clicks and
   keys, and every frame goes through the painter. It catches what only shows after a long game (a stamp bank that has had to forget its text,
   a screen that cannot draw a late position). */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionWholeGameTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionRecordingRenderer mRenderer.
    VAR PRIVATE DominionPainter mPainter.
    VAR PRIVATE DominionInput mInput.

    @Setup.
    METHOD PUBLIC VOID BuildGame():
        mGame = NEW DominionGame(NEW SeededRandom(11)).
        mUi = NEW DominionUi().
        mUi:Mode = DominionMode:Title.
        mRenderer = NEW DominionRecordingRenderer().
        mPainter = NEW DominionPainter(mRenderer, mGame, mUi).
        mInput = NEW DominionInput(mGame, mUi).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseGame():
        IF VALID-OBJECT(mPainter) THEN mPainter:Dispose().
    END METHOD.

    METHOD PRIVATE VOID TickAndDraw():
        mGame:Tick(100).
        mPainter:Render(mGame:Grid, mGame).
    END METHOD.

    METHOD PRIVATE VOID ClickPile(INPUT piCard AS INTEGER):
        VAR INTEGER place.
        IF NOT CardInfo:IsKingdomCard(piCard) THEN
        DO:
            mInput:PrimaryAction(DominionLayout:FixedX(piCard) + 10, DominionLayout:FixedY(piCard) + 30).
            RETURN.
        END.
        DO place = 8 TO mGame:World:SupplyTotal:
            IF mGame:World:SupplyCardAt(place) = piCard THEN
                mInput:PrimaryAction(DominionLayout:KingdomX(place - 7) + 10, DominionLayout:KingdomY(place - 7) + 30).
        END.
    END METHOD.

    /* The human's move: what a Big Money player would do, made with the mouse and the keys. */
    METHOD PRIVATE VOID HumanMove(INPUT poMind AS BigMoneyBrain):
        VAR DominionWorld world = mGame:World.
        VAR CHARACTER answer.
        VAR INTEGER i.
        VAR INTEGER pick.
        VAR INTEGER total.
        IF VALID-OBJECT(world:Pending) THEN
        DO:
            answer = poMind:Answer(world).
            CASE DominionAsk:DialogOf(mGame):
                WHEN DominionDialog:FromSupply THEN ClickPile(INTEGER(answer)).
                WHEN DominionDialog:FromHand THEN
                DO:
                    total = world:PlayerAt(1):Hand:Total.
                    DO i = 1 TO Picks:Entries(answer):
                        mInput:PrimaryAction(DominionLayout:HandCardX(Picks:PickAt(answer, i), total) + 5, 430).
                    END.
                    mInput:HandleKey("Return").
                END.
                OTHERWISE mInput:HandleKey("D1").
            END CASE.
            RETURN.
        END.
        IF world:Phase = TurnPhase:Acting THEN
        DO:
            pick = poMind:ChooseAction(world).
            IF pick > 0 THEN mInput:PrimaryAction(DominionLayout:HandCardX(pick, world:PlayerAt(1):Hand:Total) + 5, 430).
            ELSE mInput:HandleKey("E").
            RETURN.
        END.
        mInput:HandleKey("T").
        pick = (IF world:Buys < 1 THEN ? ELSE poMind:ChooseBuy(world)).
        IF pick = ? THEN mInput:HandleKey("E").
        ELSE ClickPile(pick).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AGameIsPlayedFromTheTitleToTheEndScreen():
        VAR INTEGER moves.
        VAR BigMoneyBrain mind = NEW BigMoneyBrain("Smithy,Militia,Cellar,Remodel,Workshop,Moat").
        TickAndDraw().
        mInput:HandleKey("Space").
        TickAndDraw().
        mInput:PrimaryAction(DominionPages:OpponentChip(3):X + 2, DominionPages:OpponentChip(3):Y + 2).
        mInput:PrimaryAction(DominionPages:PaceChip(4):X + 2, DominionPages:PaceChip(4):Y + 2).
        TickAndDraw().
        mInput:HandleKey("Return").
        TickAndDraw().
        DO WHILE NOT mGame:World:GameOver AND moves < 3000:
            moves = moves + 1.
            IF mGame:AwaitingHuman() THEN HumanMove(mind).
            TickAndDraw().
        END.
        Assert:IsTrue(mGame:World:GameOver).
        Assert:IsTrue(mUi:Mode = DominionMode:End).
        mInput:PrimaryAction(DominionPages:ButtonBox(DominionMode:End, DominionButton:SeeDecks):X + 2, 410).
        TickAndDraw().
        mInput:HandleKey("Down").
        TickAndDraw().
        Assert:IsTrue(mUi:Mode = DominionMode:Viewer).
        Assert:IsTrue(mPainter:FramesDrawn > 20).
    END METHOD.

END CLASS.
