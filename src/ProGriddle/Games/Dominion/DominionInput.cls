/* The mouse and keys of Dominion. A click is on a pixel of the painter's canvas: DominionHits says what is there, and this does what that
   means on the screen that is up, either a move of the game (through Turn) or a change of the screen state. A move that is not allowed is not
   made, and the hint line says why for two seconds. It implements IHoverInput so that the card under the pointer can be shown at full size.
   The keys: Space or Return goes on (start, end the phase, confirm), E ends the phase, T plays the treasures, D shows the cards, H the help,
   P or Escape pauses or goes back, 1 and 2 answer a question with two answers.
   While a name is being typed on the setup screen every key goes to the name: Return keeps it, Escape does not, and a click elsewhere keeps
   it if it will do. A letter that starts a word is a capital, and so is one typed with Shift (it implements IModifierKeys for that).
   Sound (M, and a button of the pause menu) switches the sound on or off, when there is a sound device, and saves the choice as sound.on. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionInput FINAL IMPLEMENTS IGameInput, IHoverInput, IModifierKeys:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE ISoundPlayer mPlayer.
    VAR PRIVATE ISettings mSettings.
    VAR PRIVATE CHARACTER mNotice.
    /* what the click being handled was on, so a refusal can shake it */
    VAR PRIVATE DominionTarget mClicked.
    VAR PRIVATE INTEGER mClickedIndex.

    DEFINE PUBLIC PROPERTY ShiftDown AS LOGICAL NO-UNDO
        GET.
        SET.

    DEFINE PUBLIC PROPERTY StatusText AS CHARACTER NO-UNDO
        GET():
            IF mGame:World:PlayerCount = 0 OR mUi:Mode = DominionMode:Title OR mUi:Mode = DominionMode:Setup THEN RETURN "Dominion".
            IF mGame:World:GameOver THEN RETURN "The game is over".
            RETURN SUBSTITUTE("Turn &1: &2", mGame:World:PlayerAt(mGame:World:ActiveSeat):Turns, mGame:World:PlayerAt(mGame:World:ActiveSeat):PlayerName).
        END GET.

    DEFINE PUBLIC PROPERTY ChoiceLabel AS CHARACTER NO-UNDO
        GET.

    DEFINE PUBLIC PROPERTY ChoiceNames AS CHARACTER NO-UNDO
        GET.

    DEFINE PUBLIC PROPERTY Choice AS CHARACTER NO-UNDO
        GET.
        SET(INPUT pcChoice AS CHARACTER):
            UNDO, THROW NEW GridException("Dominion has no choices to pick from, so not " + pcChoice).
        END SET.

    DEFINE PUBLIC PROPERTY CommandNames AS CHARACTER NO-UNDO
        GET():
            RETURN (IF mPlayer:Working THEN "Sound:M" ELSE "").
        END GET.

    /* The painter draws every word itself. */
    DEFINE PUBLIC PROPERTY BannerText AS CHARACTER NO-UNDO
        GET.

    DEFINE PUBLIC PROPERTY InfoLabel AS CHARACTER NO-UNDO
        GET.

    DEFINE PUBLIC PROPERTY InfoText AS CHARACTER NO-UNDO
        GET.

    /* With no sound. */
    CONSTRUCTOR PUBLIC DominionInput(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi):
        THIS-OBJECT(poGame, poUi, NEW NullSoundPlayer(), NEW MemorySettings()).
    END CONSTRUCTOR.

    /* With the sound played by poPlayer, whose switch is saved in poSettings. */
    CONSTRUCTOR PUBLIC DominionInput(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi, INPUT poPlayer AS ISoundPlayer, INPUT poSettings AS ISettings):
        IF NOT VALID-OBJECT(poGame) THEN UNDO, THROW NEW GridException("The Dominion input needs a game").
        IF NOT VALID-OBJECT(poUi) THEN UNDO, THROW NEW GridException("The Dominion input needs the screen state").
        IF NOT VALID-OBJECT(poPlayer) OR NOT VALID-OBJECT(poSettings) THEN UNDO, THROW NEW GridException("The Dominion input needs a player and settings").
        mGame = poGame.
        mUi = poUi.
        mPlayer = poPlayer.
        mSettings = poSettings.
        mUi:SoundOn = (IF mPlayer:Working THEN NOT mPlayer:Muted ELSE ?).
    END CONSTRUCTOR.

    METHOD PUBLIC CHARACTER TakeNotice():
        VAR CHARACTER notice = mNotice.
        mNotice = "".
        RETURN notice.
    END METHOD.

    METHOD PUBLIC VOID ReleaseKey(INPUT pcKey AS CHARACTER):
    END METHOD.

    METHOD PUBLIC VOID Perform(INPUT pcCommand AS CHARACTER):
        IF pcCommand <> "Sound" THEN UNDO, THROW NEW GridException("Dominion has no command " + pcCommand).
        mNotice = SoundSettings:Toggle(mPlayer, mSettings).
        mSettings:Save().
        IF mPlayer:Working THEN mUi:SoundOn = NOT mPlayer:Muted.
    END METHOD.

    METHOD PUBLIC VOID TertiaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
    END METHOD.

    METHOD PUBLIC VOID HoverAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER found.
        VAR DominionTarget target = DominionHits:TargetAt(mGame, mUi, piX, piY, OUTPUT found).
        mUi:Hover(target, (IF target = DominionTarget:Nothing THEN 0 ELSE found)).
    END METHOD.

    /* A right click looks at the card under the pointer at once. */
    METHOD PUBLIC VOID SecondaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        HoverAction(piX, piY).
        mUi:ZoomNow().
    END METHOD.

    METHOD PUBLIC VOID PrimaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER found.
        VAR DominionTarget target.
        /* the screen state first catches up with the game, so that a question new since the last frame does not lose the pick this click makes */
        mUi:Follow(mGame).
        target = DominionHits:TargetAt(mGame, mUi, piX, piY, OUTPUT found).
        mClicked = target.
        mClickedIndex = found.
        IF mUi:EditingName AND target <> DominionTarget:NameBox THEN
        DO:
            IF LENGTH(mUi:Choices:NameRefusal(mUi:NameDraft)) = 0 THEN mUi:Choices:SetPlayerName(mUi:NameDraft).
            mUi:EditingName = FALSE.
        END.
        IF mUi:Mode = DominionMode:Title THEN
        DO:
            mUi:Click().
            mUi:Mode = DominionMode:Setup.
        END.
        ELSE
        DO:
            CASE target:
                WHEN DominionTarget:OpponentChip OR WHEN DominionTarget:LevelChip OR WHEN DominionTarget:PaceChip OR WHEN DominionTarget:KingdomChip
                OR WHEN DominionTarget:AdaptChip OR WHEN DominionTarget:AnimationChip OR WHEN DominionTarget:NameBox OR WHEN DominionTarget:Plate
                OR WHEN DominionTarget:VariantChip OR WHEN DominionTarget:DetailsTab OR WHEN DominionTarget:DiscardChoice THEN mUi:Click().
            END CASE.
            CASE target:
                WHEN DominionTarget:Button THEN Press(DominionButton:GetEnum(found)).
                WHEN DominionTarget:HandCard THEN ClickHand(found).
                WHEN DominionTarget:SupplyPile THEN ClickPile(found).
                WHEN DominionTarget:Event THEN ClickEvent(found).
                WHEN DominionTarget:Plate THEN ClickPlate(found).
                WHEN DominionTarget:Trash THEN OpenViewer(DominionViewing:Trash, 1, mGame:World:TrashPile:Total).
                WHEN DominionTarget:DiscardPile THEN OpenViewer(DominionViewing:Discard, mUi:ViewedSeat, mGame:World:PlayerAt(mUi:ViewedSeat):Discard:Total).
                WHEN DominionTarget:DeckPile THEN Refuse("THE DECK IS FACE DOWN").
                WHEN DominionTarget:OpponentChip THEN mUi:Choices:Opponents = found.
                WHEN DominionTarget:LevelChip THEN mUi:Choices:SetLevel(INTEGER(TRUNCATE(found / 10, 0)), DominionLevel:GetEnum(found MODULO 10)).
                WHEN DominionTarget:PaceChip THEN mUi:Choices:Pace = DominionPace:GetEnum(found).
                WHEN DominionTarget:KingdomChip THEN mUi:Choices:ChooseKingdom(mUi:Choices:KingdomOfChip(found), mGame:World:Dice).
                WHEN DominionTarget:VariantChip THEN mUi:Choices:ChooseVariant(DominionVariant:GetEnum(found), mGame:World:Dice).
                WHEN DominionTarget:AdaptChip THEN mUi:Choices:Adaptive = NOT mUi:Choices:Adaptive.
                WHEN DominionTarget:AnimationChip THEN mUi:Choices:Animation = DominionAnimation:GetEnum(found).
                WHEN DominionTarget:NameBox THEN EditName().
                WHEN DominionTarget:DetailsTab THEN mUi:DetailsTab = found.
                WHEN DominionTarget:DiscardChoice THEN mUi:Picks = (IF mUi:Picks = STRING(found) THEN "" ELSE STRING(found)).
            END CASE.
        END.
        mUi:Follow(mGame).
    END METHOD.

    METHOD PUBLIC LOGICAL HandleKey(INPUT pcKey AS CHARACTER):
        VAR LOGICAL used = TRUE.
        mClicked = DominionTarget:Nothing.
        mUi:Follow(mGame).
        IF mUi:EditingName THEN
        DO:
            TypeName(pcKey).
            RETURN TRUE.
        END.
        CASE mUi:Mode:
            WHEN DominionMode:Title THEN
                CASE pcKey:
                    WHEN "Space" OR WHEN "Return" OR WHEN "Enter" THEN
                    DO:
                        mUi:Click().
                        mUi:Mode = DominionMode:Setup.
                    END.
                    WHEN "H" THEN OpenPage(DominionMode:Help).
                    OTHERWISE used = FALSE.
                END CASE.
            WHEN DominionMode:Setup THEN
                CASE pcKey:
                    WHEN "Space" OR WHEN "Return" OR WHEN "Enter" THEN Press(DominionButton:StartGame).
                    WHEN "Escape" THEN Press(DominionButton:Back).
                    WHEN "H" THEN OpenPage(DominionMode:Help).
                    WHEN "D" THEN OpenPage(DominionMode:Details).
                    OTHERWISE used = FALSE.
                END CASE.
            WHEN DominionMode:Table THEN used = TableKey(pcKey).
            WHEN DominionMode:Details OR WHEN DominionMode:Help THEN
                CASE pcKey:
                    WHEN "Space" OR WHEN "Return" OR WHEN "Enter" OR WHEN "Escape" OR WHEN "D" OR WHEN "H" THEN Press(DominionButton:Back).
                    OTHERWISE used = FALSE.
                END CASE.
            WHEN DominionMode:Paused THEN
                CASE pcKey:
                    WHEN "Space" OR WHEN "Return" OR WHEN "Enter" OR WHEN "Escape" OR WHEN "P" THEN Press(DominionButton:Resume).
                    WHEN "H" THEN Press(DominionButton:Help).
                    WHEN "D" THEN Press(DominionButton:Details).
                    OTHERWISE used = FALSE.
                END CASE.
            WHEN DominionMode:Viewer THEN
                CASE pcKey:
                    WHEN "Space" OR WHEN "Return" OR WHEN "Enter" OR WHEN "Escape" THEN Press(DominionButton:Close).
                    WHEN "Up" OR WHEN "PageUp" THEN Press(DominionButton:PageUp).
                    WHEN "Down" OR WHEN "Next" OR WHEN "PageDown" THEN Press(DominionButton:PageDown).
                    OTHERWISE used = FALSE.
                END CASE.
            WHEN DominionMode:End THEN
                CASE pcKey:
                    WHEN "Space" OR WHEN "Return" OR WHEN "Enter" THEN Press(DominionButton:PlayAgain).
                    WHEN "Escape" THEN Press(DominionButton:MainMenu).
                    OTHERWISE used = FALSE.
                END CASE.
        END CASE.
        mUi:Follow(mGame).
        RETURN used.
    END METHOD.

    METHOD PRIVATE VOID EditName():
        IF mUi:EditingName THEN RETURN.
        mUi:NameDraft = (IF mUi:Choices:PlayerName = "You" THEN "" ELSE mUi:Choices:PlayerName).
        mUi:EditingName = TRUE.
    END METHOD.

    /* One key of a name being typed. Keys with no character to give are ignored. */
    METHOD PRIVATE VOID TypeName(INPUT pcKey AS CHARACTER):
        VAR CHARACTER draft = mUi:NameDraft.
        VAR CHARACTER typed = "".
        VAR CHARACTER reason.
        VAR LOGICAL opensWord = TRUE.
        IF LENGTH(draft) > 0 THEN opensWord = LOOKUP(STRING(ASC(SUBSTRING(draft, LENGTH(draft), 1))), "32,45") > 0.
        CASE pcKey:
            WHEN "Return" OR WHEN "Enter" THEN
            DO:
                reason = mUi:Choices:NameRefusal(draft).
                IF LENGTH(reason) > 0 THEN mUi:Say(reason, 2000).
                ELSE
                DO:
                    mUi:Choices:SetPlayerName(draft).
                    mUi:EditingName = FALSE.
                END.
            END.
            WHEN "Escape" THEN mUi:EditingName = FALSE.
            WHEN "Back" THEN
                IF LENGTH(draft) > 0 THEN mUi:NameDraft = SUBSTRING(draft, 1, LENGTH(draft) - 1).
            WHEN "Space" THEN
                IF NOT opensWord THEN typed = " ".
            WHEN "OemMinus" OR WHEN "Subtract" THEN
                IF NOT opensWord THEN typed = "-".
            OTHERWISE
            DO:
                IF LENGTH(pcKey) = 1 AND INDEX("ABCDEFGHIJKLMNOPQRSTUVWXYZ", pcKey) > 0 THEN
                    typed = (IF opensWord OR ShiftDown THEN CAPS(pcKey) ELSE LC(pcKey)).
                ELSE IF LENGTH(pcKey) = 2 AND pcKey BEGINS "D" AND INDEX("0123456789", SUBSTRING(pcKey, 2, 1)) > 0 THEN
                    typed = SUBSTRING(pcKey, 2, 1).
                ELSE IF LENGTH(pcKey) = 7 AND pcKey BEGINS "NumPad" THEN
                    typed = SUBSTRING(pcKey, 7, 1).
            END.
        END CASE.
        IF LENGTH(typed) > 0 AND LENGTH(draft) < DominionRules:NameLength() THEN mUi:NameDraft = draft + typed.
    END METHOD.

    METHOD PRIVATE LOGICAL TableKey(INPUT pcKey AS CHARACTER):
        VAR DominionDialog dialog = DominionAsk:DialogOf(mGame).
        CASE pcKey:
            WHEN "Space" OR WHEN "Return" OR WHEN "Enter" THEN
                Press((IF dialog = DominionDialog:NoDialog THEN DominionButton:Main ELSE DominionButton:Confirm)).
            WHEN "E" THEN Press(DominionButton:Main).
            WHEN "T" THEN Press(DominionButton:AutoPlay).
            WHEN "B" THEN Press(DominionButton:PayDebt).
            WHEN "D" THEN OpenPage(DominionMode:Details).
            WHEN "H" THEN OpenPage(DominionMode:Help).
            WHEN "P" OR WHEN "Escape" THEN
            DO:
                IF pcKey = "Escape" AND LENGTH(mUi:Picks) > 0 THEN mUi:Picks = "".
                ELSE mUi:Mode = DominionMode:Paused.
            END.
            WHEN "D3" OR WHEN "NumPad3" THEN
                IF dialog = DominionDialog:Several THEN Press(DominionButton:Option3).
            WHEN "D4" OR WHEN "NumPad4" THEN
                IF dialog = DominionDialog:Several THEN Press(DominionButton:Option4).
            WHEN "D1" OR WHEN "NumPad1" THEN
                IF dialog = DominionDialog:Several THEN Press(DominionButton:Option1).
                ELSE IF dialog = DominionDialog:React OR dialog = DominionDialog:Option OR dialog = DominionDialog:Reveal THEN Press(DominionButton:Confirm).
            WHEN "D2" OR WHEN "NumPad2" THEN
                IF dialog = DominionDialog:Several THEN Press(DominionButton:Option2).
                ELSE IF dialog = DominionDialog:React OR dialog = DominionDialog:Option OR dialog = DominionDialog:Reveal THEN Press(DominionButton:Skip).
            OTHERWISE RETURN FALSE.
        END CASE.
        RETURN TRUE.
    END METHOD.

    METHOD PRIVATE VOID Refuse(INPUT pcReason AS CHARACTER):
        mUi:Say(pcReason, 2000).
        IF mClicked = DominionTarget:HandCard OR mClicked = DominionTarget:SupplyPile THEN mUi:Cannot(mClicked, mClickedIndex).
    END METHOD.

    /* Opens the help or the card details, to come back to the screen that is up now. */
    METHOD PRIVATE VOID OpenPage(INPUT poPage AS DominionMode):
        mUi:Click().
        mUi:ReturnMode = mUi:Mode.
        mUi:ShowBasics = FALSE.
        mUi:DetailsTab = 1.
        mUi:Mode = poPage.
    END METHOD.

    METHOD PRIVATE VOID OpenViewer(INPUT poViewing AS DominionViewing, INPUT piSeat AS INTEGER, INPUT piTotal AS INTEGER):
        IF piTotal = 0 THEN
        DO:
            Refuse("THERE IS NOTHING THERE YET").
            RETURN.
        END.
        mUi:Click().
        mUi:Viewing = poViewing.
        mUi:ViewerSeat = piSeat.
        mUi:ViewerPage = 1.
        mUi:ReturnMode = mUi:Mode.
        mUi:Mode = DominionMode:Viewer.
    END METHOD.

    METHOD PRIVATE VOID ClickPlate(INPUT piSeat AS INTEGER):
        IF mUi:Mode = DominionMode:End THEN OpenViewer(DominionViewing:Owned, piSeat, 1).
        ELSE mUi:ViewedSeat = piSeat.
    END METHOD.

    /* Why the human cannot act now, or empty when it is their turn and nothing is waiting. */
    METHOD PRIVATE CHARACTER NotYourMove():
        VAR DominionWorld world = mGame:World.
        IF mGame:AwaitingHuman() AND NOT VALID-OBJECT(world:Pending) THEN RETURN "".
        RETURN "WAIT FOR " + CAPS(world:PlayerAt(world:ActorSeat()):PlayerName) + " TO FINISH".
    END METHOD.

    METHOD PRIVATE VOID ClickHand(INPUT piPlace AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR INTEGER card = world:CardInReach(mUi:ViewedSeat, piPlace).
        VAR CHARACTER reason.
        IF DominionAsk:DialogOf(mGame) = DominionDialog:FromHand THEN
        DO:
            TogglePick(piPlace).
            RETURN.
        END.
        reason = NotYourMove().
        IF LENGTH(reason) > 0 THEN Refuse(reason).
        /* under Enlightenment a Treasure is an Action too, in the Action phase */
        ELSE IF CardInfo:IsAction(card) OR (world:Phase = TurnPhase:Acting AND world:IsAction(card)) THEN
        DO:
            IF world:Phase <> TurnPhase:Acting THEN Refuse("ACTIONS ARE PLAYED BEFORE YOU BUY").
            ELSE IF world:Actions < 1 THEN Refuse("YOU HAVE NO ACTIONS LEFT").
            ELSE Turn:PlayAction(world, piPlace).
        END.
        ELSE IF CardInfo:IsTreasure(card) THEN
        DO:
            IF world:Phase = TurnPhase:Acting THEN Refuse("END ACTIONS FIRST, THEN PLAY TREASURES").
            ELSE Turn:PlayTreasure(world, piPlace).
        END.
        ELSE Refuse(CAPS(CardInfo:Title(card)) + " CANNOT BE PLAYED").
    END METHOD.

    /* Picks a card of the hand for the question, or takes it back. Where one card is wanted, another click moves the pick. */
    METHOD PRIVATE VOID TogglePick(INPUT piPlace AS INTEGER):
        VAR PendingChoice asked = mGame:World:Pending.
        VAR CHARACTER chosen = mUi:Picks.
        VAR INTEGER pickedAt = LOOKUP(STRING(piPlace), chosen).
        VAR INTEGER i.
        VAR CHARACTER kept.
        IF pickedAt > 0 THEN
        DO:
            mUi:Click().
            DO i = 1 TO NUM-ENTRIES(chosen):
                IF i <> pickedAt THEN kept = kept + (IF LENGTH(kept) = 0 THEN "" ELSE ",") + ENTRY(i, chosen).
            END.
            mUi:Picks = kept.
        END.
        ELSE IF piPlace > mGame:World:PlayerAt(asked:Seat):Hand:Total AND NOT asked:FromDeckToo THEN Refuse("THAT CARD IS IN YOUR DECK").
        ELSE IF NOT asked:Allows(mGame:World:CardInReach(asked:Seat, piPlace)) THEN Refuse("THAT CARD WILL NOT DO HERE").
        ELSE IF asked:MaxPicks > 1 AND Picks:Entries(chosen) >= asked:MaxPicks THEN Refuse("THAT IS AS MANY AS YOU MAY PICK").
        ELSE
        DO:
            mUi:Click().
            mUi:Picks = (IF asked:MaxPicks = 1 OR LENGTH(chosen) = 0 THEN "" ELSE chosen + ",") + STRING(piPlace).
        END.
    END METHOD.

    /* Picks an option of a list, or takes it back. */
    METHOD PRIVATE VOID ToggleOption(INPUT piOption AS INTEGER):
        VAR CHARACTER chosen = mUi:Picks.
        VAR CHARACTER kept = "".
        VAR INTEGER i.
        IF LOOKUP(STRING(piOption), chosen) > 0 THEN
        DO:
            DO i = 1 TO NUM-ENTRIES(chosen):
                IF ENTRY(i, chosen) <> STRING(piOption) THEN kept = kept + (IF LENGTH(kept) = 0 THEN "" ELSE ",") + ENTRY(i, chosen).
            END.
        END.
        ELSE IF Picks:Entries(chosen) >= mGame:World:Pending:MaxPicks THEN
        DO:
            Refuse("THAT IS AS MANY AS YOU MAY PICK").
            RETURN.
        END.
        ELSE kept = (IF LENGTH(chosen) = 0 THEN "" ELSE chosen + ",") + STRING(piOption).
        mUi:Click().
        mUi:Picks = kept.
    END METHOD.

    METHOD PRIVATE VOID ClickPile(INPUT piCard AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR CHARACTER reason.
        VAR CHARACTER panelName = CAPS(CardInfo:Title(piCard)).
        IF DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply THEN
        DO:
            IF NOT mUi:AskReady() THEN RETURN.
            IF world:PileCount(piCard) < 1 THEN Refuse("THAT PILE IS EMPTY").
            ELSE IF world:CostOf(piCard) < world:Pending:MinCost THEN Refuse(panelName + " COSTS TOO LITTLE").
            ELSE IF world:CostOf(piCard) > world:Pending:Allowance OR world:DebtOf(piCard) > world:Pending:MaxDebt THEN Refuse(panelName + " COSTS TOO MUCH").
            ELSE IF NOT world:Pending:Allows(piCard) THEN Refuse("ONLY A TREASURE WILL DO").
            ELSE Answer(STRING(piCard)).
            RETURN.
        END.
        reason = NotYourMove().
        IF LENGTH(reason) > 0 THEN Refuse(reason).
        ELSE IF world:Phase = TurnPhase:Acting THEN Refuse("END ACTIONS BEFORE YOU BUY").
        ELSE IF world:BuysLeft() < 1 THEN Refuse("YOU HAVE NO BUYS LEFT").
        ELSE IF world:PileCount(piCard) < 1 THEN Refuse("THAT PILE IS EMPTY").
        ELSE IF world:PlayerAt(world:ActiveSeat):Debt > 0 THEN Refuse("PAY OFF YOUR DEBT FIRST").
        ELSE IF world:CostOf(piCard) > world:Coins THEN Refuse(SUBSTITUTE("&1 COSTS &2, YOU HAVE &3", panelName, world:CostOf(piCard), world:Coins)).
        ELSE Turn:Buy(world, piCard).
    END METHOD.

    /* A click on an Event of the table buys it, or says why it cannot be bought now. A question open for a card or another Event is answered first. */
    METHOD PRIVATE VOID ClickEvent(INPUT piSlot AS INTEGER):
        VAR DominionWorld world = mGame:World.
        VAR EventKind happening = world:EventAt(piSlot).
        VAR CHARACTER reason.
        VAR CHARACTER eventName.
        IF happening = ? THEN RETURN.
        eventName = CAPS(EventInfo:Title(happening)).
        IF VALID-OBJECT(world:Pending) AND mGame:IsHuman(world:Pending:Seat) THEN
        DO:
            Refuse("ANSWER THE QUESTION FIRST").
            RETURN.
        END.
        reason = NotYourMove().
        IF LENGTH(reason) > 0 THEN Refuse(reason).
        ELSE IF world:Phase = TurnPhase:Acting THEN Refuse("END ACTIONS BEFORE YOU BUY").
        ELSE IF world:BuysLeft() < 1 THEN Refuse("YOU HAVE NO BUYS LEFT").
        ELSE IF world:PlayerAt(world:ActiveSeat):Debt > 0 THEN Refuse("PAY OFF YOUR DEBT FIRST").
        ELSE IF happening = EventKind:Continue AND world:ContinueUsed THEN Refuse("CONTINUE IS USED ONCE A TURN").
        ELSE IF EventInfo:Cost(happening) > world:Coins THEN Refuse(SUBSTITUTE("&1 COSTS &2, YOU HAVE &3", eventName, EventInfo:Cost(happening), world:Coins)).
        ELSE Turn:BuyEvent(world, happening).
    END METHOD.

    METHOD PRIVATE VOID Answer(INPUT pcPicks AS CHARACTER):
        mUi:Answered().
        Turn:Choose(mGame:World, pcPicks).
        mUi:Picks = "".
    END METHOD.

    /* The main button: ends the action phase, or the turn. */
    METHOD PRIVATE VOID PressMain():
        VAR CHARACTER reason.
        IF DominionAsk:DialogOf(mGame) <> DominionDialog:NoDialog THEN RETURN.
        reason = NotYourMove().
        IF LENGTH(reason) > 0 THEN Refuse(reason).
        ELSE IF mGame:World:Phase = TurnPhase:Acting THEN Turn:EndActions(mGame:World).
        ELSE Turn:EndTurn(mGame:World).
    END METHOD.

    /* Debt may be paid at any point of your turn, with whatever coins you have by then. */
    METHOD PRIVATE VOID PressPayDebt():
        VAR DominionWorld world = mGame:World.
        VAR CHARACTER reason.
        IF DominionAsk:DialogOf(mGame) <> DominionDialog:NoDialog THEN RETURN.
        reason = NotYourMove().
        IF LENGTH(reason) > 0 THEN Refuse(reason).
        ELSE IF world:PlayerAt(world:ActiveSeat):Debt < 1 THEN Refuse("YOU OWE NOTHING").
        ELSE IF world:Coins < 1 THEN Refuse("YOU HAVE NO COINS TO PAY WITH").
        ELSE Turn:PayDebt(world).
    END METHOD.

    METHOD PRIVATE VOID PressAutoPlay():
        VAR CHARACTER reason.
        IF DominionAsk:DialogOf(mGame) <> DominionDialog:NoDialog THEN RETURN.
        reason = NotYourMove().
        IF LENGTH(reason) > 0 THEN Refuse(reason).
        ELSE Turn:PlayAllTreasures(mGame:World).
    END METHOD.

    METHOD PRIVATE VOID PressDialog(INPUT poButton AS DominionButton):
        VAR DominionDialog dialog = DominionAsk:DialogOf(mGame).
        IF dialog = DominionDialog:NoDialog OR dialog = DominionDialog:FromSupply THEN RETURN.
        /* the question has only just come up: this press was meant for the one before it */
        IF NOT mUi:AskReady() THEN RETURN.
        CASE poButton:
            WHEN DominionButton:Confirm THEN
            DO:
                IF NOT DominionAsk:ConfirmEnabled(mGame, mUi) THEN
                    Refuse((IF LENGTH(DominionAsk:MoreWanted(mGame, mUi)) > 0 THEN DominionAsk:MoreWanted(mGame, mUi) ELSE "PICK A CARD, OR CHOOSE NONE")).
                ELSE Answer((IF dialog = DominionDialog:FromHand OR dialog = DominionDialog:Several OR dialog = DominionDialog:FromDiscard THEN mUi:Picks ELSE "1")).
            END.
            WHEN DominionButton:Skip THEN
                IF LENGTH(DominionAsk:SkipLabel(mGame)) > 0 THEN Answer((IF dialog = DominionDialog:FromHand OR dialog = DominionDialog:FromDiscard THEN "" ELSE "2")).
            WHEN DominionButton:Undo THEN mUi:Picks = "".
            WHEN DominionButton:Option1 OR WHEN DominionButton:Option2 OR WHEN DominionButton:Option3 OR WHEN DominionButton:Option4 THEN
                IF dialog = DominionDialog:Several THEN ToggleOption(INTEGER(poButton) - INTEGER(DominionButton:Option1) + 1).
        END CASE.
    END METHOD.

    METHOD PRIVATE VOID Press(INPUT poButton AS DominionButton):
        /* the buttons that only change the screen click; a move of the game has its own sound, and Details, Help and the viewer click as they open */
        CASE poButton:
            WHEN DominionButton:Undo OR WHEN DominionButton:Back OR WHEN DominionButton:Basics OR WHEN DominionButton:Close OR WHEN DominionButton:PageUp
            OR WHEN DominionButton:PageDown OR WHEN DominionButton:Resume OR WHEN DominionButton:NewGame OR WHEN DominionButton:MainMenu
            OR WHEN DominionButton:StartGame OR WHEN DominionButton:Shuffle OR WHEN DominionButton:PlayAgain OR WHEN DominionButton:BackToHand THEN mUi:Click().
        END CASE.
        CASE poButton:
            WHEN DominionButton:Sound THEN
            DO:
                Perform("Sound").
                mUi:Click().
            END.
            WHEN DominionButton:Confirm OR WHEN DominionButton:Skip OR WHEN DominionButton:Undo OR WHEN DominionButton:Option1
            OR WHEN DominionButton:Option2 OR WHEN DominionButton:Option3 OR WHEN DominionButton:Option4 THEN PressDialog(poButton).
            WHEN DominionButton:Main THEN PressMain().
            WHEN DominionButton:AutoPlay THEN PressAutoPlay().
            WHEN DominionButton:PayDebt THEN PressPayDebt().
            WHEN DominionButton:BackToHand THEN mUi:ViewedSeat = 1.
            WHEN DominionButton:Details THEN OpenPage(DominionMode:Details).
            WHEN DominionButton:Help THEN OpenPage(DominionMode:Help).
            WHEN DominionButton:Basics THEN mUi:ShowBasics = NOT mUi:ShowBasics.
            WHEN DominionButton:Back THEN mUi:Mode = (IF mUi:Mode = DominionMode:Setup THEN DominionMode:Title ELSE mUi:ReturnMode).
            WHEN DominionButton:Close THEN mUi:Mode = mUi:ReturnMode.
            WHEN DominionButton:PageUp THEN mUi:ViewerPage = mUi:ViewerPage - 1.
            WHEN DominionButton:PageDown THEN mUi:ViewerPage = mUi:ViewerPage + 1.
            WHEN DominionButton:Resume THEN mUi:Mode = DominionMode:Table.
            WHEN DominionButton:NewGame THEN mUi:Mode = DominionMode:Setup.
            WHEN DominionButton:MainMenu THEN mUi:Mode = DominionMode:Title.
            WHEN DominionButton:SeeDecks THEN OpenViewer(DominionViewing:Owned, 1, 1).
            WHEN DominionButton:StartGame THEN mUi:Choices:Apply(mGame, mUi, "").
            WHEN DominionButton:Shuffle THEN
                IF mUi:Choices:IsDrawn() THEN mUi:Choices:ChooseKingdom(mUi:Choices:Kingdom, mGame:World:Dice).
            WHEN DominionButton:PlayAgain THEN
            DO:
                /* adapting opponents are seated again, at the strength the last game left */
                IF mUi:Choices:Adaptive THEN mUi:Choices:Apply(mGame, mUi, "").
                ELSE
                DO:
                    mGame:Initialise().
                    mUi:ForgetGame().
                    mUi:Mode = DominionMode:Table.
                END.
            END.
        END CASE.
    END METHOD.

END CLASS.
