/* The last 128 things that happened to the cards, numbered from 1 in the order they happened, so that a screen can ask for the ones it has not
   seen yet. Each has what was done, the seat it was done by, the card and a place (the position in the hand or in play, as the deed needs). The
   rules only add to it, and nothing in them reads it. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionEvents FINAL:

    VAR PRIVATE INTEGER[128] mDeed.
    VAR PRIVATE INTEGER[128] mSeat.
    VAR PRIVATE INTEGER[128] mCard.
    VAR PRIVATE INTEGER[128] mPlace.

    /* The number of the newest event, 0 when nothing has happened. */
    DEFINE PUBLIC PROPERTY Latest AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The number of the oldest event still kept. */
    DEFINE PUBLIC PROPERTY Oldest AS INTEGER NO-UNDO
        GET():
            RETURN MAXIMUM(1, Latest - 127).
        END GET.

    METHOD PUBLIC VOID Add(INPUT poDeed AS DominionDeed, INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER, INPUT piPlace AS INTEGER):
        VAR INTEGER slot.
        Latest = Latest + 1.
        slot = Slot(Latest).
        mDeed[slot] = INTEGER(poDeed).
        mSeat[slot] = piSeat.
        mCard[slot] = piCard.
        mPlace[slot] = piPlace.
    END METHOD.

    METHOD PUBLIC DominionDeed DeedOf(INPUT piNumber AS INTEGER):
        RequireKept(piNumber).
        RETURN DominionDeed:GetEnum(mDeed[Slot(piNumber)]).
    END METHOD.

    METHOD PUBLIC INTEGER SeatOf(INPUT piNumber AS INTEGER):
        RequireKept(piNumber).
        RETURN mSeat[Slot(piNumber)].
    END METHOD.

    METHOD PUBLIC INTEGER CardOf(INPUT piNumber AS INTEGER):
        RequireKept(piNumber).
        RETURN mCard[Slot(piNumber)].
    END METHOD.

    METHOD PUBLIC INTEGER PlaceOf(INPUT piNumber AS INTEGER):
        RequireKept(piNumber).
        RETURN mPlace[Slot(piNumber)].
    END METHOD.

    METHOD PRIVATE INTEGER Slot(INPUT piNumber AS INTEGER):
        RETURN ((piNumber - 1) MODULO 128) + 1.
    END METHOD.

    METHOD PRIVATE VOID RequireKept(INPUT piNumber AS INTEGER):
        IF piNumber < Oldest OR piNumber > Latest THEN UNDO, THROW NEW GridException("No event " + STRING(piNumber) + " is kept").
    END METHOD.

END CLASS.
