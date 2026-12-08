/* What Dominion sounds like: a WAV file for each DominionCue, made by tools/gen-dominion-sounds.py into the Sounds folder next to this class
   and found on the PROPATH. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionSounds FINAL:

    /* Loads every sound into the bank. Throws GridException for a file that is missing. */
    METHOD PUBLIC STATIC VOID Fill(INPUT poBank AS SoundBank):
        VAR INTEGER cue.
        VAR CHARACTER wanted.
        VAR CHARACTER found.
        IF NOT VALID-OBJECT(poBank) THEN UNDO, THROW NEW GridException("The Dominion sounds need a bank").
        DO cue = INTEGER(DominionCue:CardPlayA) TO INTEGER(DominionCue:Lose):
            wanted = "ProGriddle/Games/Dominion/Sounds/" + STRING(DominionCue:GetEnum(cue)) + ".wav".
            found = SEARCH(wanted).
            IF found = ? THEN UNDO, THROW NEW GridException("A sound of Dominion is missing: " + wanted).
            poBank:LoadWave(cue, found).
        END.
    END METHOD.

END CLASS.
