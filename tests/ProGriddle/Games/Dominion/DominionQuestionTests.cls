/* A question that follows another is not answered by the tail of a double click, and a Moat that is shown is said on the screen. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionQuestionTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionInput mInput.

    @Setup.
    METHOD PUBLIC VOID DealAGame():
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mUi = NEW DominionUi().
        mUi:Choices:Apply(mGame, mUi, "Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,Spy").
        mGame:World:ActiveSeat = 1.
        mGame:World:Phase = TurnPhase:Acting.
        mGame:World:Actions = 1.
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Spy").
        DominionScene:Fill(mGame:World:PlayerAt(1):Deck, "Estate,Copper,Copper").
        DominionScene:Fill(mGame:World:PlayerAt(2):Hand, "Copper").
        DominionScene:Fill(mGame:World:PlayerAt(2):Deck, "Gold").
        mUi:Mode = DominionMode:Table.
        mUi:NowMs = 10000.
        mUi:Follow(mGame).
        mInput = NEW DominionInput(mGame, mUi).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID EndTheGame():
        IF VALID-OBJECT(mGame) THEN mGame:Dispose().
    END METHOD.

    METHOD PRIVATE VOID PlaySpy():
        Turn:PlayAction(mGame:World, 1).
        mUi:Follow(mGame).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheFirstQuestionCanBeAnsweredAtOnce():
        PlaySpy().
        Assert:IsTrue(mUi:AskReady()).
        mInput:HandleKey("Return").
        Assert:Equals(2, mGame:World:Pending:Stage).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheQuestionThatFollowsWaitsBeforeItTakesAnAnswer():
        PlaySpy().
        mInput:HandleKey("Return").
        Assert:IsFalse(mUi:AskReady()).
        mUi:NowMs = 10200.
        mInput:HandleKey("Return").
        mInput:HandleKey("D2").
        Assert:IsTrue(VALID-OBJECT(mGame:World:Pending)).
        Assert:Equals(0, mUi:Hints).
        mUi:NowMs = 10400.
        mInput:HandleKey("D2").
        Assert:IsFalse(VALID-OBJECT(mGame:World:Pending)).
    END METHOD.

    /* a game started again has its clock back at nothing, and an old wait must not hold the new one */
    @Test.
    METHOD PUBLIC VOID AClockThatGoesBackEndsTheWait():
        PlaySpy().
        mInput:HandleKey("Return").
        mUi:NowMs = 30.
        Assert:IsTrue(mUi:AskReady()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AShownMoatIsSaidForAWhile():
        Assert:IsFalse(mUi:HasNotice()).
        mGame:World:Events:Add(DominionDeed:Blocked, 2, INTEGER(CardKind:Moat), 0).
        mUi:Follow(mGame).
        Assert:IsTrue(mUi:HasNotice()).
        Assert:Equals(CAPS(mGame:World:PlayerAt(2):PlayerName) + " SHOWED A MOAT", mUi:NoticeText).
        Assert:Equals(13000, mUi:NoticeUntil).
        mUi:NowMs = 12999.
        Assert:IsTrue(mUi:HasNotice()).
        mUi:NowMs = 13000.
        Assert:IsFalse(mUi:HasNotice()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TwoMoatsAreSaidTogetherAndYourOwnNotAtAll():
        mGame:World:Events:Add(DominionDeed:Blocked, 1, INTEGER(CardKind:Moat), 0).
        mUi:Follow(mGame).
        Assert:IsFalse(mUi:HasNotice()).
        mGame:World:Events:Add(DominionDeed:Blocked, 2, INTEGER(CardKind:Moat), 0).
        mGame:World:Events:Add(DominionDeed:Blocked, 2, INTEGER(CardKind:Moat), 0).
        mUi:Follow(mGame).
        Assert:Equals(CAPS(mGame:World:PlayerAt(2):PlayerName) + " SHOWED A MOAT", mUi:NoticeText).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheQuestionSaysWhoseCardItShows():
        VAR PixelCanvas canvas.
        VAR Grid sheet = NEW Grid(NEW ArrayStore(800, 480, "view,kind,back")).
        VAR StampBank bank = NEW StampBank().
        VAR DominionDialogs dialogs.
        canvas = NEW PixelCanvas(sheet).
        dialogs = NEW DominionDialogs(canvas, bank, NEW DominionWidgets(canvas, bank), mGame, mUi).
        Assert:Equals("", dialogs:Whose()).
        PlaySpy().
        Assert:Equals("YOUR TOP CARD", dialogs:Whose()).
        mInput:HandleKey("Return").
        Assert:Equals(CAPS(mGame:World:PlayerAt(2):PlayerName) + "'S TOP CARD", dialogs:Whose()).
        FINALLY:
            bank:Dispose().
            canvas:Dispose().
            sheet:Dispose().
        END FINALLY.
    END METHOD.

END CLASS.
