/* Reads the samples of a WAV file, for sounds that are made ahead of time rather than from a recipe: uncompressed (PCM) mono sound of 8 bits
   (unsigned) or 16 bits (signed, low byte first). A RIFF file is a row of chunks, each a four letter name, a length and that many bytes
   (padded to an even number): the format is in "fmt " and the samples in "data", and any other chunk is passed over. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.WaveFile FINAL:

    /* Reads pcPath. pmSamples is set to the samples (the caller frees it), piRate to the samples a second and piBits to 8 or 16. Throws
       GridException for a file that is not there or is not such a WAV file. */
    METHOD PUBLIC STATIC VOID Read(INPUT pcPath AS CHARACTER, OUTPUT pmSamples AS MEMPTR, OUTPUT piRate AS INTEGER, OUTPUT piBits AS INTEGER):
        VAR MEMPTR mFile.
        VAR INT64 fileSize.
        VAR INT64 chunkAt = 13.
        VAR INT64 chunkSize.
        VAR CHARACTER chunkName.
        VAR LOGICAL usable.
        FILE-INFO:FILE-NAME = pcPath.
        IF FILE-INFO:FULL-PATHNAME = ? THEN UNDO, THROW NEW GridException("There is no sound file " + pcPath).
        COPY-LOB FROM FILE pcPath TO mFile.
        fileSize = GET-SIZE(mFile).
        IF fileSize < 12 THEN UNDO, THROW NEW GridException("Not a WAV file: " + pcPath).
        IF GET-STRING(mFile, 1, 4) <> "RIFF" OR GET-STRING(mFile, 9, 4) <> "WAVE" THEN UNDO, THROW NEW GridException("Not a WAV file: " + pcPath).
        DO WHILE chunkAt + 7 <= fileSize:
            chunkName = GET-STRING(mFile, chunkAt, 4).
            chunkSize = GET-UNSIGNED-LONG(mFile, chunkAt + 4).
            IF chunkAt + 7 + chunkSize > fileSize THEN UNDO, THROW NEW GridException("A WAV file that is cut short: " + pcPath).
            CASE chunkName:
                WHEN "fmt " THEN
                DO:
                    IF chunkSize >= 16 THEN
                        usable = GET-SHORT(mFile, chunkAt + 8) = 1 AND GET-SHORT(mFile, chunkAt + 10) = 1
                                 AND (GET-SHORT(mFile, chunkAt + 22) = 8 OR GET-SHORT(mFile, chunkAt + 22) = 16).
                    IF usable THEN
                    DO:
                        piRate = GET-LONG(mFile, chunkAt + 12).
                        piBits = GET-SHORT(mFile, chunkAt + 22).
                    END.
                END.
                WHEN "data" THEN
                DO:
                    IF NOT usable THEN UNDO, THROW NEW GridException("A sound has to be mono PCM of 8 or 16 bits: " + pcPath).
                    IF chunkSize = 0 THEN UNDO, THROW NEW GridException("A sound with no samples: " + pcPath).
                    SET-SIZE(pmSamples) = 0.
                    COPY-LOB FROM mFile STARTING AT chunkAt + 8 FOR chunkSize TO pmSamples.
                    RETURN.
                END.
            END CASE.
            chunkAt = chunkAt + 8 + chunkSize + chunkSize MODULO 2.
        END.
        UNDO, THROW NEW GridException("A WAV file with no samples: " + pcPath).
        FINALLY:
            SET-SIZE(mFile) = 0.
        END FINALLY.
    END METHOD.

END CLASS.
