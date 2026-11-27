/* What the screen remembers that is not part of the game: which screen it is on, whose cards are on show (the viewed seat), what the pointer is
   over and since when, the cards picked so far for a question, the little message of the hint line (why a click was refused), each player's face,
   and the clock the animations run on. The input changes it, the painter reads it. Version goes up with every change that shows, so a painter
   knows when to draw again. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionUi FINAL:

    VAR PRIVATE DominionFace[4] mFace.

    /* Goes up whenever something the screen shows has changed. */
    DEFINE PUBLIC PROPERTY Version AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Mode AS DominionMode NO-UNDO
        GET.
        SET(INPUT poMode AS DominionMode):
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

    /* The time the animations run on, in milliseconds, which the game's clock advances. */
    DEFINE PUBLIC PROPERTY NowMs AS INTEGER NO-UNDO
        GET.
        SET.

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

    CONSTRUCTOR PUBLIC DominionUi():
        Mode = DominionMode:Table.
        HoverTarget = DominionTarget:Nothing.
        mFace[1] = DominionFace:You.
        mFace[2] = DominionFace:Greedy.
        mFace[3] = DominionFace:Cautious.
        mFace[4] = DominionFace:Scheming.
    END CONSTRUCTOR.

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
        HintText = pcText.
        HintUntil = NowMs + piMs.
        Version = Version + 1.
    END METHOD.

    /* True while a message is on show. */
    METHOD PUBLIC LOGICAL HasHint():
        RETURN HintText > "" AND NowMs < HintUntil.
    END METHOD.

    /* True when the pointer has rested on a card long enough (250 ms) for its zoom card to show. */
    METHOD PUBLIC LOGICAL ZoomShows():
        RETURN (HoverTarget = DominionTarget:HandCard OR HoverTarget = DominionTarget:SupplyPile OR HoverTarget = DominionTarget:InPlayCard
                OR HoverTarget = DominionTarget:Trash) AND NowMs - HoverSince >= 250.
    END METHOD.

END CLASS.
