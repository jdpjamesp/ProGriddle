/* Reading a WAV file: mono PCM of 8 or 16 bits, whatever other chunks lie about it, and nothing else of any other kind. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.WaveFileTests:

    VAR PRIVATE CHARACTER mPath.

    @Setup.
    METHOD PUBLIC VOID ChooseFile():
        mPath = SESSION:TEMP-DIRECTORY + "progriddle-wave-test.wav".
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID RemoveFile():
        OS-DELETE VALUE(mPath).
    END METHOD.

    /* A WAV file of piBytes bytes of samples counting up from 1, with a chunk of 3 bytes (and so a padding byte) before the format. */
    METHOD PRIVATE VOID WriteWave(INPUT piFormat AS INTEGER, INPUT piChannels AS INTEGER, INPUT piRate AS INTEGER, INPUT piBits AS INTEGER, INPUT piBytes AS INTEGER):
        VAR MEMPTR mFile.
        VAR INTEGER i.
        SET-SIZE(mFile) = 56 + piBytes.
        PUT-STRING(mFile, 1, 4) = "RIFF".
        PUT-LONG(mFile, 5) = 48 + piBytes.
        PUT-STRING(mFile, 9, 4) = "WAVE".
        PUT-STRING(mFile, 13, 4) = "JUNK".
        PUT-LONG(mFile, 17) = 3.
        PUT-STRING(mFile, 25, 4) = "fmt ".
        PUT-LONG(mFile, 29) = 16.
        PUT-SHORT(mFile, 33) = piFormat.
        PUT-SHORT(mFile, 35) = piChannels.
        PUT-LONG(mFile, 37) = piRate.
        PUT-LONG(mFile, 41) = INTEGER(piRate * piChannels * piBits / 8).
        PUT-SHORT(mFile, 45) = INTEGER(piChannels * piBits / 8).
        PUT-SHORT(mFile, 47) = piBits.
        PUT-STRING(mFile, 49, 4) = "data".
        PUT-LONG(mFile, 53) = piBytes.
        DO i = 1 TO piBytes:
            PUT-BYTE(mFile, 56 + i) = i.
        END.
        COPY-LOB FROM mFile TO FILE mPath.
        FINALLY:
            SET-SIZE(mFile) = 0.
        END FINALLY.
    END METHOD.

    METHOD PRIVATE LOGICAL Refused():
        VAR MEMPTR mSamples.
        VAR INTEGER rate.
        VAR INTEGER depth.
        DO ON ERROR UNDO, THROW:
            WaveFile:Read(mPath, OUTPUT mSamples, OUTPUT rate, OUTPUT depth).
            RETURN FALSE.
            CATCH eRefused AS GridException:
                RETURN TRUE.
            END CATCH.
            FINALLY:
                SET-SIZE(mSamples) = 0.
            END FINALLY.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSamplesAndTheFormatAreRead():
        VAR MEMPTR mSamples.
        VAR INTEGER rate.
        VAR INTEGER depth.
        WriteWave(1, 1, 44100, 16, 6).
        WaveFile:Read(mPath, OUTPUT mSamples, OUTPUT rate, OUTPUT depth).
        Assert:Equals(44100, rate).
        Assert:Equals(16, depth).
        Assert:Equals(6, INTEGER(GET-SIZE(mSamples))).
        Assert:Equals(1, GET-BYTE(mSamples, 1)).
        Assert:Equals(6, GET-BYTE(mSamples, 6)).
        FINALLY:
            SET-SIZE(mSamples) = 0.
        END FINALLY.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID StereoCompressedOrEmptySoundIsRefused():
        WriteWave(1, 2, 44100, 16, 8).
        Assert:IsTrue(Refused()).
        WriteWave(3, 1, 44100, 16, 8).
        Assert:IsTrue(Refused()).
        WriteWave(1, 1, 44100, 24, 6).
        Assert:IsTrue(Refused()).
        WriteWave(1, 1, 44100, 16, 0).
        Assert:IsTrue(Refused()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AFileThatIsNotAWaveOrIsNotThereIsRefused():
        VAR MEMPTR mText.
        OS-DELETE VALUE(mPath).
        Assert:IsTrue(Refused()).
        SET-SIZE(mText) = 40.
        PUT-STRING(mText, 1, 20) = "not a sound at all!!".
        COPY-LOB FROM mText TO FILE mPath.
        Assert:IsTrue(Refused()).
        FINALLY:
            SET-SIZE(mText) = 0.
        END FINALLY.
    END METHOD.

END CLASS.
