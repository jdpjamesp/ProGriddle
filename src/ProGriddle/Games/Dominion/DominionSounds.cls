/* What Dominion sounds like: a WAV file for each DominionCue, made by tools/gen-dominion-sounds.py into the Sounds folder next to this class
   and found on the PROPATH. The classic set is in Sounds and Rising Sun's own in Sounds/Rising, at the cue's number plus RisingOffset. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionSounds FINAL:

    /* How far above its cue a Rising Sun sound sits in the bank. */
    METHOD PUBLIC STATIC INTEGER RisingOffset():
        RETURN 30.
    END METHOD.

    /* Loads every sound of both sets into the bank. Throws GridException for a file that is missing. */
    METHOD PUBLIC STATIC VOID Fill(INPUT poBank AS SoundBank):
        VAR INTEGER cue.
        IF NOT VALID-OBJECT(poBank) THEN UNDO, THROW NEW GridException("The Dominion sounds need a bank").
        DO cue = INTEGER(DominionCue:CardPlayA) TO INTEGER(DominionCue:Lose):
            Load(poBank, cue, "ProGriddle/Games/Dominion/Sounds/" + STRING(DominionCue:GetEnum(cue)) + ".wav").
        END.
        DO cue = INTEGER(DominionCue:CardPlayA) TO INTEGER(DominionCue:ShadowPlay):
            Load(poBank, cue + RisingOffset(), "ProGriddle/Games/Dominion/Sounds/Rising/" + STRING(DominionCue:GetEnum(cue)) + ".wav").
        END.
    END METHOD.

    METHOD PRIVATE STATIC VOID Load(INPUT poBank AS SoundBank, INPUT piNumber AS INTEGER, INPUT pcWanted AS CHARACTER):
        VAR CHARACTER found = SEARCH(pcWanted).
        IF found = ? THEN UNDO, THROW NEW GridException("A sound of Dominion is missing: " + pcWanted).
        poBank:LoadWave(piNumber, found).
    END METHOD.

END CLASS.
