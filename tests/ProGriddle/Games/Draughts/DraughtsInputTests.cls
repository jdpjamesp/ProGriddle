USING OpenEdge.Core.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsInputTests:

    VAR PRIVATE DraughtsGame mGame.
    VAR PRIVATE DraughtsProfile mProfile.
    VAR PRIVATE MemorySettings mSettings.
    VAR PRIVATE DraughtsInput mInput.

    @Setup.
    METHOD PUBLIC VOID BuildInput():
        mSettings = NEW MemorySettings().
        mProfile = NEW DraughtsProfile(mSettings).
        mGame = DraughtsFactory:Create(NEW ScriptedDraughtsOpponent("22-18,11-15"), mProfile).
        mInput = NEW DraughtsInput(mGame, mProfile).
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID DisposeGame():
        mGame:Dispose().
    END METHOD.

    METHOD PRIVATE VOID ClickSquare(INPUT piSquare AS INTEGER):
        VAR INTEGER cell = mGame:CellOfSquare(piSquare).
        mInput:PrimaryAction(DraughtsLayout:CentreX(mGame:Grid:XOf(cell)), DraughtsLayout:CentreY(mGame:Grid:YOf(cell))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheStatusLineSaysWhoYouAreAndWhatTheComputerIsLike():
        Assert:IsTrue(mInput:StatusText BEGINS "Your move").
        Assert:IsTrue(INDEX(mInput:StatusText, "You are Black") > 0).
        Assert:IsTrue(INDEX(mInput:StatusText, "Pieces 12 v 12") > 0).
        Assert:IsTrue(INDEX(mInput:StatusText, "Computer level 30%") > 0).
        Assert:IsTrue(INDEX(mInput:StatusText, "Games 0 (0-0-0)") > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheStatusLineSaysWhenACaptureIsCompulsory():
        mGame:LoadPosition(DraughtsBoards:Build("14:1,18:3,30:3"), 1).
        Assert:IsTrue(mInput:StatusText BEGINS "Your move: you must capture").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheStatusLineSaysHowTheGameEnded():
        mGame:LoadPosition(DraughtsBoards:Build("14:1,18:3"), 1).
        mGame:PlayMove("14x23").
        Assert:IsTrue(mInput:StatusText BEGINS "You win!").
        mGame:LoadPosition(DraughtsBoards:Build("30:3"), 1).
        Assert:IsTrue(mInput:StatusText BEGINS "You lose.").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheStatusLineSaysADraw():
        VAR INTEGER i.
        mGame:Dispose().
        mGame = DraughtsFactory:Create(NEW ScriptedDraughtsOpponent("32-28,28-32"), mProfile).
        mInput = NEW DraughtsInput(mGame, mProfile).
        mGame:LoadPosition(DraughtsBoards:Build("1:2,32:4"), 1).
        DO i = 1 TO 40:
            mGame:PlayMove((IF i MODULO 2 = 1 THEN "1-5" ELSE "5-1")).
        END.
        Assert:IsTrue(mInput:StatusText BEGINS "A draw.").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThereIsNoPickerAndNoBanner():
        Assert:Equals("", mInput:ChoiceLabel).
        Assert:Equals("", mInput:ChoiceNames).
        Assert:Equals("", mInput:Choice).
        mInput:Choice = "anything".
        Assert:Equals("", mInput:Choice).
        Assert:Equals("", mInput:BannerText).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheCommandsAndTheProfileScreenAreOffered():
        Assert:Equals("Takeback:U,Forget:X", mInput:CommandNames).
        Assert:Equals("Profile:P", mInput:InfoLabel).
        Assert:IsTrue(mInput:InfoText BEGINS "Built from 0 of your moves").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSideIsAnOptionThatStartsANewGame():
        /* the computer's script is its first move as Black */
        mGame:Dispose().
        mGame = DraughtsFactory:Create(NEW ScriptedDraughtsOpponent("11-15"), mProfile).
        mInput = NEW DraughtsInput(mGame, mProfile).
        Assert:Equals(1, mInput:OptionCount).
        Assert:Equals("You play", mInput:OptionLabel(1)).
        Assert:Equals("side", mInput:OptionKey(1)).
        Assert:Equals("Black (first),White", mInput:OptionNames(1)).
        Assert:Equals("Black (first)", mInput:OptionValue(1)).
        mInput:SetOption(1, "White").
        Assert:Equals(2, mGame:PlayerSide).
        Assert:Equals("White", mInput:OptionValue(1)).
        Assert:Equals(1, mGame:Turn).
        mInput:SetOption(1, "Black (first)").
        Assert:Equals(1, mGame:PlayerSide).
        Assert:Equals(0, mGame:Turn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OptionsRefuseAnUnknownOptionOrSide():
        VAR INTEGER caught.
        DO ON ERROR UNDO, THROW:
            mInput:OptionLabel(2).
            CATCH e1 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mInput:SetOption(1, "Green").
            CATCH e2 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mInput:OptionKey(0).
            CATCH e3 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mInput:OptionNames(5).
            CATCH e4 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mInput:OptionValue(5).
            CATCH e5 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        Assert:Equals(5, caught).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ALeftClickPicksAndMoves():
        ClickSquare(11).
        Assert:Equals(11, mGame:SelectedSquare).
        ClickSquare(15).
        Assert:Equals(2, mGame:Turn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AClickOffTheBoardDoesNothing():
        ClickSquare(11).
        mInput:PrimaryAction(2, 2).
        mInput:PrimaryAction(100, 340).
        Assert:Equals(11, mGame:SelectedSquare).
        Assert:Equals("", mInput:TakeNotice()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARightClickPutsThePieceBack():
        ClickSquare(11).
        mInput:SecondaryAction(0, 0).
        Assert:Equals(0, mGame:SelectedSquare).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AClickThatFailsLeavesANoticeOnce():
        ClickSquare(11).
        ClickSquare(14).
        Assert:Equals("That is not a legal move", mInput:TakeNotice()).
        Assert:Equals("", mInput:TakeNotice()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TakebackUndoesTheMoveOrSaysThereIsNothing():
        mInput:Perform("Takeback").
        Assert:Equals("Nothing to take back", mInput:TakeNotice()).
        mGame:PlayMove("11-15").
        mInput:Perform("Takeback").
        Assert:Equals("Your last move was taken back", mInput:TakeNotice()).
        Assert:Equals(0, mGame:Turn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TakebackAfterTheEndSaysTheGameIsOver():
        mGame:LoadPosition(DraughtsBoards:Build("14:1,18:3"), 1).
        mGame:PlayMove("14x23").
        mInput:Perform("Takeback").
        Assert:Equals("The game is over", mInput:TakeNotice()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ForgetNeedsToBePressedTwice():
        mProfile:RecordGame(DraughtsResult:PlayerWon).
        mInput:Perform("Forget").
        Assert:Equals("Press Forget again to erase everything the computer has learned", mInput:TakeNotice()).
        Assert:Equals(1, mProfile:Games).
        mInput:Perform("Forget").
        Assert:Equals("The computer has forgotten you", mInput:TakeNotice()).
        Assert:Equals(0, mProfile:Games).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DoingAnythingElseDisarmsForget():
        mProfile:RecordGame(DraughtsResult:PlayerWon).
        mInput:Perform("Forget").
        mInput:TakeNotice().
        ClickSquare(11).
        mInput:Perform("Forget").
        Assert:Equals(1, mProfile:Games).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnUnknownCommandThrows():
        VAR LOGICAL thrown.
        DO ON ERROR UNDO, THROW:
            mInput:Perform("Dance").
            CATCH e AS GridException:
                thrown = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(thrown).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheInputUsesNoKeysAndNoThirdButton():
        Assert:IsFalse(mInput:HandleKey("Space")).
        mInput:ReleaseKey("Space").
        mInput:TertiaryAction(0, 0).
        Assert:Equals(0, mGame:Turn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheInputNeedsAGameAndAProfile():
        VAR INTEGER caught.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsInput(?, mProfile).
            CATCH e1 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            NEW DraughtsInput(mGame, ?).
            CATCH e2 AS GridException:
                caught = caught + 1.
            END CATCH.
        END.
        Assert:Equals(2, caught).
    END METHOD.

END CLASS.
