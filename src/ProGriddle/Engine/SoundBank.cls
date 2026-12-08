/* The sound bank: the made sounds of a game, kept by cue number (the integer of a cue enum, 1 to 64). Define makes a sound from
   a recipe with ToneSynth and keeps it, and LoadWave keeps the sound of a WAV file. All the sounds of a bank have one format (the
   rate and the bits of SampleRate and SampleBits, set by the first sound), because a player opens its voices for one. A player reads a sound through PointerOf and SizeOf, so nothing is copied. The bank owns
   the memory: Dispose frees every sound (a destructor does it as a safety net), and the owner of the bank calls Dispose. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.SoundBank FINAL:

    VAR PRIVATE ToneSynth mSynth.
    VAR PRIVATE MEMPTR[64] mData.
    VAR PRIVATE LOGICAL[64] mHeld.

    /* How many sounds the bank holds. */
    DEFINE PUBLIC PROPERTY Count AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The samples a second of the sounds held, ToneSynth's while there are none. */
    DEFINE PUBLIC PROPERTY SampleRate AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The bits of a sample of the sounds held, 8 or 16, and 8 while there are none. */
    DEFINE PUBLIC PROPERTY SampleBits AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    CONSTRUCTOR PUBLIC SoundBank():
        mSynth = NEW ToneSynth().
        SampleRate = ToneSynth:SampleRate().
        SampleBits = 8.
    END CONSTRUCTOR.

    DESTRUCTOR PUBLIC SoundBank():
        Dispose().
    END DESTRUCTOR.

    /* Makes the sound of a recipe (see ToneSynth) at a volume of 0 to 100 percent and keeps it as cue piCue, replacing and freeing
       the one that was there. Throws GridException for a cue outside 1 to 64 or a recipe or volume ToneSynth refuses (the old
       sound is kept then). */
    METHOD PUBLIC VOID Define(INPUT piCue AS INTEGER, INPUT pcRecipe AS CHARACTER, INPUT piVolume AS INTEGER):
        VAR MEMPTR mNew.
        IF piCue = ? OR piCue < 1 OR piCue > 64 THEN UNDO, THROW NEW GridException("A cue number is 1 to 64, not " + STRING(piCue)).
        mSynth:Make(pcRecipe, piVolume, OUTPUT mNew).
        Keep(piCue, mNew, ToneSynth:SampleRate(), 8).
        FINALLY:
            SET-SIZE(mNew) = 0.
        END FINALLY.
    END METHOD.

    /* Keeps the sound of a WAV file (see WaveFile) as cue piCue, replacing the one that was there. Throws GridException for a cue
       outside 1 to 64, a file WaveFile refuses, or a format unlike that of the other sounds held (the old sound is kept then). */
    METHOD PUBLIC VOID LoadWave(INPUT piCue AS INTEGER, INPUT pcPath AS CHARACTER):
        VAR MEMPTR mNew.
        VAR INTEGER rate.
        VAR INTEGER depth.
        IF piCue = ? OR piCue < 1 OR piCue > 64 THEN UNDO, THROW NEW GridException("A cue number is 1 to 64, not " + STRING(piCue)).
        WaveFile:Read(pcPath, OUTPUT mNew, OUTPUT rate, OUTPUT depth).
        Keep(piCue, mNew, rate, depth).
        FINALLY:
            SET-SIZE(mNew) = 0.
        END FINALLY.
    END METHOD.

    /* True when a sound is kept for the cue. Not a number from 1 to 64, or unknown, is just false. */
    METHOD PUBLIC LOGICAL Has(INPUT piCue AS INTEGER):
        IF piCue = ? OR piCue < 1 OR piCue > 64 THEN RETURN FALSE.
        RETURN mHeld[piCue].
    END METHOD.

    /* The number of bytes of a cue's sound (one a sample at 8 bits, two at 16). Throws GridException when there is none. */
    METHOD PUBLIC INTEGER SizeOf(INPUT piCue AS INTEGER):
        MustHave(piCue).
        RETURN INTEGER(GET-SIZE(mData[piCue])).
    END METHOD.

    /* The address of a cue's sound, valid until the cue is defined again or the bank is disposed. Throws GridException when there is none. */
    METHOD PUBLIC INT64 PointerOf(INPUT piCue AS INTEGER):
        MustHave(piCue).
        RETURN GET-POINTER-VALUE(mData[piCue]).
    END METHOD.

    /* Frees every sound. Safe to call more than once, and the bank can be filled again. */
    METHOD PUBLIC VOID Dispose():
        VAR INTEGER i.
        DO i = 1 TO 64:
            IF mHeld[i] THEN SET-SIZE(mData[i]) = 0.
            mHeld[i] = FALSE.
        END.
        Count = 0.
        SampleRate = ToneSynth:SampleRate().
        SampleBits = 8.
    END METHOD.

    /* Keeps a copy of a sound's samples. The first sound sets the bank's format, and so may one that replaces the only sound. */
    METHOD PRIVATE VOID Keep(INPUT piCue AS INTEGER, INPUT pmSound AS MEMPTR, INPUT piRate AS INTEGER, INPUT piBits AS INTEGER):
        VAR INTEGER others = Count.
        IF mHeld[piCue] THEN others = others - 1.
        IF others > 0 AND (piRate <> SampleRate OR piBits <> SampleBits) THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("The sounds of a bank have one format: &1 Hz &2 bit cannot join &3 Hz &4 bit", piRate, piBits, SampleRate, SampleBits)).
        IF mHeld[piCue] THEN SET-SIZE(mData[piCue]) = 0.
        ELSE ASSIGN
            mHeld[piCue] = TRUE
            Count = Count + 1.
        SET-SIZE(mData[piCue]) = GET-SIZE(pmSound).
        COPY-LOB FROM pmSound TO mData[piCue].
        SampleRate = piRate.
        SampleBits = piBits.
    END METHOD.

    METHOD PRIVATE VOID MustHave(INPUT piCue AS INTEGER):
        IF NOT Has(piCue) THEN UNDO, THROW NEW GridException("There is no sound for cue " + STRING(piCue)).
    END METHOD.

END CLASS.
