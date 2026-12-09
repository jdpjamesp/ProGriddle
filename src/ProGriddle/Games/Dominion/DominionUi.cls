/* What the screen remembers that is not part of the game: which screen it is on, whose cards are on show (the viewed seat), what the pointer is
   over and since when, the cards picked so far for a question, the little message of the hint line (why a click was refused), each player's face,
   and the clock the animations run on. The input changes it, the painter reads it. Version goes up with every change that shows, so a painter
   knows when to draw again.

   It also keeps two things that guard against a question going by unseen: a question that follows one just answered takes no answer for
   400 ms (so the tail of a double click does not answer it), and a Moat that another player shows is said in a notice for 3 seconds. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionUi FINAL:

    VAR PRIVATE DominionFace[4] mFace.
    /* what Follow saw last, so that it moves the view only when the turn or the question changes */
    VAR PRIVATE INTEGER mFollowed.
    VAR PRIVATE PendingChoice mAsked.
    /* when the human last answered a question, and the time the question on show takes an answer from */
    VAR PRIVATE INTEGER mAnsweredAt = -100000.
    VAR PRIVATE INTEGER mReadyAt.
    /* the events already looked through for the notice, and the names in it */
    VAR PRIVATE DominionWorld mNoticed.
    VAR PRIVATE INTEGER mNoticedUpTo.
    VAR PRIVATE CHARACTER mShowed.
    /* the view stays where it is until this time */
    VAR PRIVATE INTEGER mHeldUntil.

    /* Goes up whenever something the screen shows has changed. */
    DEFINE PUBLIC PROPERTY Version AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The setup screen's choices. */
    DEFINE PUBLIC PROPERTY Choices AS DominionChoices NO-UNDO
        GET.
        PRIVATE SET.

    /* True when the sound is on, false when it is switched off, and unknown when there is no sound to switch. */
    DEFINE PUBLIC PROPERTY SoundOn AS LOGICAL NO-UNDO INITIAL ?
        GET.
        SET(INPUT plSound AS LOGICAL):
            SoundOn = plSound.
            Version = Version + 1.
        END SET.

    /* How many messages Say has shown, and how many presses Click has counted, for whoever makes a sound of them. */
    DEFINE PUBLIC PROPERTY Hints AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Clicks AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* True while the human is typing a name on the setup screen. */
    DEFINE PUBLIC PROPERTY EditingName AS LOGICAL NO-UNDO
        GET.
        SET(INPUT plEditing AS LOGICAL):
            EditingName = plEditing.
            Version = Version + 1.
        END SET.

    /* The name as typed so far. */
    DEFINE PUBLIC PROPERTY NameDraft AS CHARACTER NO-UNDO
        GET.
        SET(INPUT pcDraft AS CHARACTER):
            NameDraft = pcDraft.
            Version = Version + 1.
        END SET.

    /* The screen the help and the card details go back to. */
    DEFINE PUBLIC PROPERTY ReturnMode AS DominionMode NO-UNDO
        GET.
        SET.

    /* True while the details screen shows the seven basic cards. */
    DEFINE PUBLIC PROPERTY ShowBasics AS LOGICAL NO-UNDO
        GET.
        SET(INPUT plBasics AS LOGICAL):
            ShowBasics = plBasics.
            Version = Version + 1.
        END SET.

    /* The tab of the details screen of a Rising Sun game that is showing: 1 the kingdom cards, 2 the Events and the Prophecy. */
    DEFINE PUBLIC PROPERTY DetailsTab AS INTEGER NO-UNDO INITIAL 1
        GET.
        SET(INPUT piTab AS INTEGER):
            DetailsTab = piTab.
            Version = Version + 1.
        END SET.

    /* What the pile viewer shows, whose it is, and its page from 1. */
    DEFINE PUBLIC PROPERTY Viewing AS DominionViewing NO-UNDO
        GET.
        SET(INPUT poViewing AS DominionViewing):
            Viewing = poViewing.
            Version = Version + 1.
        END SET.

    DEFINE PUBLIC PROPERTY ViewerSeat AS INTEGER NO-UNDO INITIAL 1
        GET.
        SET(INPUT piSeat AS INTEGER):
            ViewerSeat = piSeat.
            Version = Version + 1.
        END SET.

    DEFINE PUBLIC PROPERTY ViewerPage AS INTEGER NO-UNDO INITIAL 1
        GET.
        SET(INPUT piPage AS INTEGER):
            ViewerPage = MAXIMUM(1, piPage).
            Version = Version + 1.
        END SET.

    /* The time the animations run on, in milliseconds, which the game's clock advances. */
    DEFINE PUBLIC PROPERTY NowMs AS INTEGER NO-UNDO
        GET.
        SET.

    /* The clock time the screen was last changed to another. */
    DEFINE PUBLIC PROPERTY ModeSince AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Mode AS DominionMode NO-UNDO
        GET.
        SET(INPUT poMode AS DominionMode):
            IF poMode <> Mode THEN ModeSince = NowMs.
            Mode = poMode.
            Version = Version + 1.
        END SET.

    /* The seat whose cards (played cards, deck, discard) are on show, 1 to 4. */
    DEFINE PUBLIC PROPERTY ViewedSeat AS INTEGER NO-UNDO INITIAL 1
        GET.
        SET(INPUT piSeat AS INTEGER):
            IF piSeat < 1 OR piSeat > 4 THEN UNDO, THROW NEW GridException("There is no seat " + STRING(piSeat)).
            IF piSeat <> ViewedSeat THEN Version = Version + 1.
            ViewedSeat = piSeat.
        END SET.

    /* What the pointer is over, and which one (the place in the hand, the card number of a pile, the seat of a plate, the DominionButton). */
    DEFINE PUBLIC PROPERTY HoverTarget AS DominionTarget NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY HoverIndex AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The clock time the pointer came to rest on what it is over. */
    DEFINE PUBLIC PROPERTY HoverSince AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The cards that are on their way and so not shown where they are going, as a comma list: h3 is the third of the hand, p2 the second in play. */
    DEFINE PUBLIC PROPERTY HiddenCards AS CHARACTER NO-UNDO
        GET.
        SET(INPUT pcHidden AS CHARACTER):
            IF pcHidden <> HiddenCards THEN Version = Version + 1.
            HiddenCards = pcHidden.
        END SET.

    /* How many clicks have been refused with Cannot, and what the last one was on. */
    DEFINE PUBLIC PROPERTY Refusals AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY RefusedTarget AS DominionTarget NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY RefusedIndex AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The positions in the hand picked so far for a question, as a comma list (empty for none). */
    DEFINE PUBLIC PROPERTY Picks AS CHARACTER NO-UNDO
        GET.
        SET(INPUT pcPicks AS CHARACTER):
            IF pcPicks <> Picks THEN Version = Version + 1.
            Picks = pcPicks.
        END SET.

    /* The reason a click was refused, shown in the hint line until HintUntil, or empty. */
    DEFINE PUBLIC PROPERTY HintText AS CHARACTER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY HintUntil AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* What the notice says, until NoticeUntil. */
    DEFINE PUBLIC PROPERTY NoticeText AS CHARACTER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY NoticeUntil AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    CONSTRUCTOR PUBLIC DominionUi():
        Mode = DominionMode:Table.
        ReturnMode = DominionMode:Table.
        Viewing = DominionViewing:Trash.
        Choices = NEW DominionChoices().
        HoverTarget = DominionTarget:Nothing.
        mFace[1] = DominionFace:You.
        mFace[2] = DominionFace:Greedy.
        mFace[3] = DominionFace:Cautious.
        mFace[4] = DominionFace:Scheming.
    END CONSTRUCTOR.

    /* Forgets what belonged to the game that was: the picks, the viewed seat and what Follow had seen. */
    METHOD PUBLIC VOID ForgetGame():
        mFollowed = 0.
        mAsked = ?.
        mHeldUntil = 0.
        mAnsweredAt = -100000.
        mReadyAt = 0.
        NoticeUntil = 0.
        Picks = "".
        HiddenCards = "".
        ViewedSeat = 1.
    END METHOD.

    /* Keeps the screen state in step with the game, and is called before every frame. The picks are dropped when the question changes. The
       view goes to the player whose turn it is, or to the human who is being asked something, each time that changes (so a click on a plate
       stays until then). A finished game shows the end screen, and a game started again leaves it. The computer players wait while any screen
       but the table is on show. While HoldView holds the view it does not move, and the computer players wait. A finished game is rated. */
    METHOD PUBLIC VOID Follow(INPUT poGame AS DominionGame):
        VAR DominionWorld world = poGame:World.
        VAR INTEGER seat.
        VAR INTEGER seen.
        IF world:Pending <> mAsked THEN
        DO:
            mAsked = world:Pending.
            Picks = "".
            IF VALID-OBJECT(mAsked) AND NowMs - mAnsweredAt < 5000 THEN mReadyAt = NowMs + 400.
        END.
        NoteMoats(poGame).
        IF world:PlayerCount > 0 AND world:ActiveSeat > 0 AND NowMs >= mHeldUntil THEN
        DO:
            seat = world:ActiveSeat.
            IF VALID-OBJECT(world:Pending) THEN
                IF poGame:IsHuman(world:Pending:Seat) THEN seat = world:Pending:Seat.
            seen = world:ActiveSeat * 10 + seat.
            IF seen <> mFollowed THEN
            DO:
                mFollowed = seen.
                ViewedSeat = seat.
            END.
        END.
        IF world:GameOver THEN Choices:Rate(poGame).
        IF Mode = DominionMode:Table AND world:GameOver THEN Mode = DominionMode:End.
        ELSE IF Mode = DominionMode:End AND NOT world:GameOver THEN Mode = DominionMode:Table.
        poGame:Held = (Mode <> DominionMode:Table OR NowMs < mHeldUntil).
    END METHOD.

    /* The human has answered a question. */
    METHOD PUBLIC VOID Answered():
        mAnsweredAt = NowMs.
    END METHOD.

    /* False for the moment after a question that followed another has come up. A clock that has gone back (a new game) ends the wait. */
    METHOD PUBLIC LOGICAL AskReady():
        RETURN NowMs >= mReadyAt OR mReadyAt - NowMs > 400.
    END METHOD.

    /* True while the notice is on show. */
    METHOD PUBLIC LOGICAL HasNotice():
        RETURN NoticeText > "" AND NowMs < NoticeUntil.
    END METHOD.

    /* Says who among the others has just shown a Moat. */
    METHOD PRIVATE VOID NoteMoats(INPUT poGame AS DominionGame):
        VAR DominionEvents events = poGame:World:Events.
        VAR INTEGER number.
        VAR CHARACTER who.
        IF poGame:World <> mNoticed THEN
        DO:
            mNoticed = poGame:World.
            mNoticedUpTo = events:Latest.
        END.
        DO number = MAXIMUM(mNoticedUpTo + 1, events:Oldest) TO events:Latest:
            IF events:DeedOf(number) <> DominionDeed:Blocked THEN NEXT.
            IF poGame:IsHuman(events:SeatOf(number)) THEN NEXT.
            who = CAPS(poGame:World:PlayerAt(events:SeatOf(number)):PlayerName).
            IF NOT HasNotice() THEN mShowed = "".
            IF LOOKUP(who, mShowed) = 0 THEN mShowed = mShowed + (IF LENGTH(mShowed) = 0 THEN "" ELSE ",") + who.
            NoticeText = REPLACE(mShowed, ",", " AND ") + (IF NUM-ENTRIES(mShowed) > 1 THEN " SHOWED MOATS" ELSE " SHOWED A MOAT").
            NoticeUntil = NowMs + 3000.
            Version = Version + 1.
        END.
        mNoticedUpTo = events:Latest.
    END METHOD.

    /* Keeps the view on a seat until a clock time, for the cards that are being dealt to it. */
    METHOD PUBLIC VOID HoldView(INPUT piSeat AS INTEGER, INPUT piUntilMs AS INTEGER):
        ViewedSeat = piSeat.
        mHeldUntil = piUntilMs.
        mFollowed = 0.
    END METHOD.

    /* A click on a thing has been refused: the screen shakes it. */
    METHOD PUBLIC VOID Cannot(INPUT poTarget AS DominionTarget, INPUT piIndex AS INTEGER):
        Refusals = Refusals + 1.
        RefusedTarget = poTarget.
        RefusedIndex = piIndex.
    END METHOD.

    /* The face a seat has on its plate. */
    METHOD PUBLIC DominionFace FaceOf(INPUT piSeat AS INTEGER):
        IF piSeat < 1 OR piSeat > 4 THEN UNDO, THROW NEW GridException("There is no seat " + STRING(piSeat)).
        RETURN mFace[piSeat].
    END METHOD.

    METHOD PUBLIC VOID SetFace(INPUT piSeat AS INTEGER, INPUT poFace AS DominionFace):
        IF piSeat < 1 OR piSeat > 4 THEN UNDO, THROW NEW GridException("There is no seat " + STRING(piSeat)).
        mFace[piSeat] = poFace.
        Version = Version + 1.
    END METHOD.

    /* The pointer is over a thing (or over nothing: DominionTarget:Nothing). The time it came to rest there is kept, so the zoom card can wait. A pointer that stays on the same thing changes nothing. */
    METHOD PUBLIC VOID Hover(INPUT poTarget AS DominionTarget, INPUT piIndex AS INTEGER):
        IF poTarget = HoverTarget AND piIndex = HoverIndex THEN RETURN.
        HoverTarget = poTarget.
        HoverIndex = piIndex.
        HoverSince = NowMs.
        Version = Version + 1.
    END METHOD.

    /* Shows a message in the hint line for piMs milliseconds from now. */
    METHOD PUBLIC VOID Say(INPUT pcText AS CHARACTER, INPUT piMs AS INTEGER):
        Hints = Hints + 1.
        HintText = pcText.
        HintUntil = NowMs + piMs.
        Version = Version + 1.
    END METHOD.

    /* Something that only changes the screen was pressed: a chip, a page's button, a pick. */
    METHOD PUBLIC VOID Click():
        Clicks = Clicks + 1.
    END METHOD.

    /* Shows the zoom card of what the pointer is over without waiting (a right click). */
    METHOD PUBLIC VOID ZoomNow():
        HoverSince = NowMs - 250.
        Version = Version + 1.
    END METHOD.

    /* True while a message is on show. */
    METHOD PUBLIC LOGICAL HasHint():
        RETURN HintText > "" AND NowMs < HintUntil.
    END METHOD.

    /* True for the first 50 ms of a zoom card, while it comes in as a chessboard. Never with the animations off. */
    METHOD PUBLIC LOGICAL ZoomFading():
        RETURN Choices:Animation <> DominionAnimation:Off AND ZoomShows() AND NowMs - HoverSince < 300.
    END METHOD.

    /* True when the pointer has rested on a card long enough (250 ms) for its zoom card to show. */
    METHOD PUBLIC LOGICAL ZoomShows():
        RETURN (HoverTarget = DominionTarget:HandCard OR HoverTarget = DominionTarget:SupplyPile OR HoverTarget = DominionTarget:InPlayCard
                OR HoverTarget = DominionTarget:Trash OR HoverTarget = DominionTarget:Prophecy OR HoverTarget = DominionTarget:Event) AND NowMs - HoverSince >= 250.
    END METHOD.

END CLASS.
