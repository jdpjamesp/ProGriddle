/* What a draughts window can do:

     left click    (the window reports a click as a pixel of the picture, see DraughtsLayout) pick one of your pieces, then click the square to move it to. A jump that goes
                   on is made one hop at a time: click each landing square in turn
     right click   put a picked piece back

   The extra commands are Takeback (undo your last move and the computer's reply) and Forget (erase
   what the computer has learned about you: press it twice, the first press only asks). Profile opens the
   screen of what the computer has learned. The drop down list "You play" chooses Black (who moves
   first) or White and starts a new game. F2 starts a new game on the same side. A click or command
   that cannot be done leaves a notice saying why. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Draughts.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Draughts.DraughtsInput FINAL IMPLEMENTS IGameInput, IGameOptions:

    VAR PRIVATE DraughtsGame mGame.
    VAR PRIVATE DraughtsProfile mProfile.
    VAR PRIVATE CHARACTER mNotice.
    /* true after a first press of Forget, until anything else is done */
    VAR PRIVATE LOGICAL mForgetAsked.

    DEFINE PUBLIC PROPERTY StatusText AS CHARACTER NO-UNDO
        GET():
            VAR CHARACTER head.
            head = SUBSTITUTE("You are &1   Pieces &2 v &3   Computer level &4%   Games &5 (&6-&7-&8)",
                              (IF mGame:PlayerSide = 1 THEN "Black" ELSE "White"),
                              mGame:PiecesOf(mGame:PlayerSide), mGame:PiecesOf(DraughtsRules:Opponent(mGame:PlayerSide)),
                              mProfile:Level, mProfile:Games, mProfile:Wins, mProfile:Losses, mProfile:Draws).
            IF mGame:IsWon THEN RETURN "You win! " + mGame:LastEvent + "   " + head.
            IF mGame:IsLost THEN RETURN "You lose. " + mGame:LastEvent + "   " + head.
            IF mGame:IsDrawn THEN RETURN "A draw. " + mGame:LastEvent + "   " + head.
            RETURN (IF DraughtsRules:MustJump(mGame:Position, mGame:SideToMove) THEN "Your move: you must capture" ELSE "Your move")
                   + "   " + head + (IF mGame:LastEvent <> "" THEN "   " + mGame:LastEvent ELSE "").
        END GET.

    /* The side is chosen with the option list below, not a picker. */
    DEFINE PUBLIC PROPERTY ChoiceLabel AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    DEFINE PUBLIC PROPERTY ChoiceNames AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    {&_proparse_ prolint-nowarn(varusage)}
    DEFINE PUBLIC PROPERTY Choice AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.
        SET(INPUT pcValue AS CHARACTER):
        END SET.

    DEFINE PUBLIC PROPERTY CommandNames AS CHARACTER NO-UNDO
        GET():
            RETURN "Takeback:U,Forget:X".
        END GET.

    /* The board is drawn with no banner: the status line says how the game ended. */
    DEFINE PUBLIC PROPERTY BannerText AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    DEFINE PUBLIC PROPERTY InfoLabel AS CHARACTER NO-UNDO
        GET():
            RETURN "Profile:P".
        END GET.

    DEFINE PUBLIC PROPERTY InfoText AS CHARACTER NO-UNDO
        GET():
            RETURN DraughtsReport:Build(mProfile).
        END GET.

    DEFINE PUBLIC PROPERTY OptionCount AS INTEGER NO-UNDO
        GET():
            RETURN 1.
        END GET.

    CONSTRUCTOR PUBLIC DraughtsInput(INPUT poGame AS DraughtsGame, INPUT poProfile AS DraughtsProfile):
        IF NOT VALID-OBJECT(poGame) THEN UNDO, THROW NEW GridException("Draughts input needs a game").
        IF NOT VALID-OBJECT(poProfile) THEN UNDO, THROW NEW GridException("Draughts input needs a profile").
        mGame = poGame.
        mProfile = poProfile.
    END CONSTRUCTOR.

    METHOD PUBLIC CHARACTER OptionLabel(INPUT piOption AS INTEGER):
        CheckOption(piOption).
        RETURN "You play".
    END METHOD.

    METHOD PUBLIC CHARACTER OptionKey(INPUT piOption AS INTEGER):
        CheckOption(piOption).
        RETURN "side".
    END METHOD.

    METHOD PUBLIC CHARACTER OptionNames(INPUT piOption AS INTEGER):
        CheckOption(piOption).
        RETURN "Black (first),White".
    END METHOD.

    METHOD PUBLIC CHARACTER OptionValue(INPUT piOption AS INTEGER):
        CheckOption(piOption).
        RETURN (IF mGame:PlayerSide = 1 THEN "Black (first)" ELSE "White").
    END METHOD.

    /* Chooses a side and starts a new game on it, even when it is the one already chosen. */
    METHOD PUBLIC VOID SetOption(INPUT piOption AS INTEGER, INPUT pcValue AS CHARACTER):
        CheckOption(piOption).
        CASE pcValue:
            WHEN "Black (first)" THEN mGame:NewGame(1).
            WHEN "White" THEN mGame:NewGame(2).
            OTHERWISE UNDO, THROW NEW GridException("Unknown side: " + STRING(pcValue)).
        END CASE.
        mForgetAsked = FALSE.
    END METHOD.

    METHOD PRIVATE VOID CheckOption(INPUT piOption AS INTEGER):
        IF piOption <> 1 THEN UNDO, THROW NEW GridException("There is no option " + STRING(piOption)).
    END METHOD.

    METHOD PUBLIC CHARACTER TakeNotice():
        VAR CHARACTER notice.
        notice = mNotice + mGame:TakeNotice().
        mNotice = "".
        RETURN notice.
    END METHOD.

    /* Draughts uses no keys of its own. */
    METHOD PUBLIC LOGICAL HandleKey(INPUT pcKey AS CHARACTER):
        RETURN FALSE.
    END METHOD.

    METHOD PUBLIC VOID ReleaseKey(INPUT pcKey AS CHARACTER):
    END METHOD.

    METHOD PUBLIC VOID Perform(INPUT pcCommand AS CHARACTER):
        CASE pcCommand:
            WHEN "Takeback" THEN DO:
                mForgetAsked = FALSE.
                IF mGame:TakeBack() THEN mNotice = "Your last move was taken back".
                ELSE IF mGame:IsOver THEN mNotice = "The game is over".
                ELSE mNotice = "Nothing to take back".
            END.
            WHEN "Forget" THEN DO:
                IF mForgetAsked THEN DO:
                    mProfile:Reset().
                    mForgetAsked = FALSE.
                    mNotice = "The computer has forgotten you".
                END.
                ELSE DO:
                    mForgetAsked = TRUE.
                    mNotice = "Press Forget again to erase everything the computer has learned".
                END.
            END.
            OTHERWISE UNDO, THROW NEW GridException("Unknown Draughts command: " + STRING(pcCommand)).
        END CASE.
    END METHOD.

    /* A left click on a pixel of the picture: a click on the board is a click on the board cell under it. */
    METHOD PUBLIC VOID PrimaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER cellX.
        VAR INTEGER cellY.
        mForgetAsked = FALSE.
        IF DraughtsLayout:CellOfPixel(piX, piY, cellX, cellY) THEN mGame:ClickCell(cellX, cellY).
    END METHOD.

    /* A right click puts a picked piece back. */
    METHOD PUBLIC VOID SecondaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        mForgetAsked = FALSE.
        mGame:CancelPick().
    END METHOD.

    /* Draughts has no use for both buttons together. */
    METHOD PUBLIC VOID TertiaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
    END METHOD.

END CLASS.
