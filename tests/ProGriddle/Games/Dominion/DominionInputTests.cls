/* The mouse and keys: what is under a pixel, the moves a click makes, the refusals, the dialogs and the way from screen to screen. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionInputTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionInput mInput.

    @Setup.
    METHOD PUBLIC VOID BuildInput():
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mUi = NEW DominionUi().
        mUi:Choices:Apply(mGame, mUi, "Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
        mGame:World:ActiveSeat = 1.
        mGame:World:Phase = TurnPhase:Acting.
        mGame:World:Actions = 1.
        mGame:World:Buys = 1.
        mGame:World:Coins = 0.
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Smithy,Copper,Estate,Silver").
        mUi:Follow(mGame).
        mInput = NEW DominionInput(mGame, mUi).
    END METHOD.

    METHOD PRIVATE VOID ClickHand(INPUT piPlace AS INTEGER):
        mInput:PrimaryAction(DominionLayout:HandCardX(piPlace, mGame:World:PlayerAt(1):Hand:Total) + 20, 430).
    END METHOD.

    /* the Silver pile */
    METHOD PRIVATE VOID ClickSilver():
        mInput:PrimaryAction(20, 140).
    END METHOD.

    METHOD PRIVATE VOID ClickBox(INPUT poBox AS DominionBox):
        mInput:PrimaryAction(poBox:X + 2, poBox:Y + 2).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHitsFindWhatIsDrawnThere():
        VAR INTEGER found.
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 20, 140, OUTPUT found) = DominionTarget:SupplyPile).
        Assert:Equals(INTEGER(CardKind:Silver), found).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 500, 60, OUTPUT found) = DominionTarget:Plate).
        Assert:Equals(2, found).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 700, 230, OUTPUT found) = DominionTarget:Button).
        Assert:Equals(INTEGER(DominionButton:Main), found).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 220, 430, OUTPUT found) = DominionTarget:HandCard).
        Assert:Equals(2, found).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 750, 40, OUTPUT found) = DominionTarget:Trash).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 20, 400, OUTPUT found) = DominionTarget:DeckPile).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 90, 400, OUTPUT found) = DominionTarget:DiscardPile).
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, 135, 460, OUTPUT found) = DominionTarget:Nothing).
        /* seat 1's hand was swapped for one with fewer Estates, so seat 2 leads */
        Assert:Equals(2, DominionHits:EndRowSeat(mGame:World, 1)).
        Assert:IsTrue(DominionHits:EndRowSeat(mGame:World, 3) = ?).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID APointerOverAThingIsRememberedAndARightClickLooksAtOnce():
        mInput:HoverAction(20, 140).
        Assert:IsTrue(mUi:HoverTarget = DominionTarget:SupplyPile).
        Assert:IsFalse(mUi:ZoomShows()).
        mInput:SecondaryAction(20, 140).
        Assert:IsTrue(mUi:ZoomShows()).
        mInput:HoverAction(20, 48).
        mUi:ZoomNow().
        Assert:IsTrue(mUi:ZoomShows()).
        mInput:HoverAction(-1, -1).
        Assert:IsTrue(mUi:HoverTarget = DominionTarget:Nothing).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnActionIsPlayedAndATreasureWaitsForTheBuyPhase():
        ClickHand(2).
        Assert:Equals(4, mGame:World:PlayerAt(1):Hand:Total).
        Assert:IsTrue(mUi:HasHint()).
        ClickHand(1).
        Assert:Equals(1, mGame:World:PlayerAt(1):Played:Total).
        Assert:IsTrue(mGame:World:Phase = TurnPhase:Buying).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TreasuresArePlayedAndACardBought():
        mInput:HandleKey("E").
        Assert:IsTrue(mGame:World:Phase = TurnPhase:Buying).
        ClickSilver().
        Assert:Equals("SILVER COSTS 3, YOU HAVE 0", mUi:HintText).
        Assert:IsTrue(mInput:HandleKey("T")).
        Assert:Equals(3, mGame:World:Coins).
        ClickSilver().
        Assert:Equals(1, mGame:World:PlayerAt(1):Discard:Total).
        Assert:Equals(0, mGame:World:Buys).
        ClickSilver().
        Assert:Equals("YOU HAVE NO BUYS LEFT", mUi:HintText).
        mInput:HandleKey("Space").
        Assert:Equals(2, mGame:World:ActiveSeat).
        mInput:HandleKey("E").
        Assert:IsTrue(INDEX(mUi:HintText, "WAIT FOR") = 1).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CardsArePickedForACellarAndTheDialogAnswers():
        mGame:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Cellar), 1, 0, 4, 0, "x").
        ClickHand(2).
        ClickHand(3).
        Assert:Equals("2,3", mUi:Picks).
        ClickHand(2).
        Assert:Equals("3", mUi:Picks).
        ClickBox(DominionAsk:ButtonBox(DominionDialog:FromHand, DominionButton:Undo)).
        Assert:Equals("", mUi:Picks).
        ClickHand(3).
        ClickBox(DominionAsk:ButtonBox(DominionDialog:FromHand, DominionButton:Confirm)).
        Assert:IsFalse(VALID-OBJECT(mGame:World:Pending)).
        Assert:Equals(1, mGame:World:PlayerAt(1):Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WhereOneCardIsWantedAnotherClickMovesThePickAndASupplyQuestionIsAnsweredByAPile():
        mGame:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Remodel), 1, 1, 1, 0, "x").
        ClickHand(2).
        ClickHand(3).
        Assert:Equals("3", mUi:Picks).
        mInput:HandleKey("Return").
        Assert:IsTrue(mGame:World:Pending:Kind = ChoiceKind:PickFromSupply).
        /* the question that follows takes no answer at once, so that a double click does not pick a pile */
        ClickSilver().
        Assert:IsTrue(VALID-OBJECT(mGame:World:Pending)).
        mUi:NowMs = mUi:NowMs + 400.
        ClickSilver().
        Assert:IsFalse(VALID-OBJECT(mGame:World:Pending)).
        Assert:Equals(1, mGame:World:PlayerAt(1):Discard:CountOf(INTEGER(CardKind:Silver))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AReactionIsAnsweredWithOneOrTwo():
        mGame:World:ActiveSeat = 2.
        mGame:World:AttackCard = INTEGER(CardKind:Militia).
        mGame:World:AttackCursor = 1.
        mGame:World:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "x").
        Assert:IsTrue(mInput:HandleKey("D1")).
        Assert:IsFalse(VALID-OBJECT(mGame:World:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheScreensLeadToOneAnotherAndBack():
        mInput:HandleKey("H").
        Assert:IsTrue(mUi:Mode = DominionMode:Help).
        Assert:IsTrue(mGame:Held).
        mInput:HandleKey("Escape").
        Assert:IsTrue(mUi:Mode = DominionMode:Table).
        mInput:HandleKey("P").
        Assert:IsTrue(mUi:Mode = DominionMode:Paused).
        ClickBox(DominionPages:ButtonBox(DominionMode:Paused, DominionButton:Details)).
        Assert:IsTrue(mUi:Mode = DominionMode:Details).
        ClickBox(DominionPages:ButtonBox(DominionMode:Details, DominionButton:Back)).
        Assert:IsTrue(mUi:Mode = DominionMode:Paused).
        ClickBox(DominionPages:ButtonBox(DominionMode:Paused, DominionButton:MainMenu)).
        Assert:IsTrue(mUi:Mode = DominionMode:Title).
        mInput:PrimaryAction(1, 1).
        Assert:IsTrue(mUi:Mode = DominionMode:Setup).
        ClickBox(DominionPages:OpponentChip(3)).
        ClickBox(DominionPages:LevelChip(2, 3)).
        ClickBox(DominionPages:PaceChip(4)).
        ClickBox(DominionPages:ButtonBox(DominionMode:Setup, DominionButton:StartGame)).
        Assert:IsTrue(mUi:Mode = DominionMode:Table).
        Assert:Equals(4, mGame:World:PlayerCount).
        Assert:Equals("Radomir", mGame:World:PlayerAt(2):PlayerName).
        Assert:Equals(0, mGame:PaceMs).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheViewerOpensOnAPileWithCardsInIt():
        mInput:PrimaryAction(750, 40).
        Assert:IsTrue(mUi:Mode = DominionMode:Table).
        Assert:Equals("THERE IS NOTHING THERE YET", mUi:HintText).
        mGame:World:PlayerAt(1):Discard:AddCard(INTEGER(CardKind:Copper)).
        mInput:PrimaryAction(90, 400).
        Assert:IsTrue(mUi:Mode = DominionMode:Viewer).
        mInput:HandleKey("Down").
        Assert:Equals(2, mUi:ViewerPage).
        mInput:HandleKey("Escape").
        Assert:IsTrue(mUi:Mode = DominionMode:Table).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheEndScreenShowsADeckOrStartsAgain():
        mGame:World:GameOver = TRUE.
        mUi:Follow(mGame).
        mInput:PrimaryAction(300, 130).
        Assert:IsTrue(mUi:Mode = DominionMode:Viewer).
        mInput:HandleKey("Escape").
        Assert:IsTrue(mUi:Mode = DominionMode:End).
        mInput:HandleKey("Return").
        Assert:IsTrue(mUi:Mode = DominionMode:Table).
        Assert:IsFalse(mGame:World:GameOver).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheWindowIsGivenAStatusAndNothingElse():
        VAR LOGICAL refusedChoice.
        VAR LOGICAL refusedCommand.
        Assert:IsTrue(INDEX(mInput:StatusText, "Turn") = 1).
        Assert:Equals("", mInput:ChoiceLabel).
        Assert:Equals("", mInput:ChoiceNames).
        Assert:Equals("", mInput:Choice).
        Assert:Equals("", mInput:CommandNames).
        Assert:Equals("", mInput:BannerText).
        Assert:Equals("", mInput:InfoLabel).
        Assert:Equals("", mInput:InfoText).
        Assert:Equals("", mInput:TakeNotice()).
        mInput:ReleaseKey("E").
        mInput:TertiaryAction(1, 1).
        Assert:IsFalse(mInput:HandleKey("Q")).
        DO ON ERROR UNDO, THROW:
            mInput:Choice = "x".
            CATCH e AS GridException:
                refusedChoice = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mInput:Perform("x").
            CATCH e AS GridException:
                refusedCommand = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refusedChoice).
        Assert:IsTrue(refusedCommand).
    END METHOD.

END CLASS.
