/* The sound bank: the made sounds of a game, kept by cue number (the integer of a cue enum, 1 to 64), freed together. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Engine.SoundBankTests:

    VAR PRIVATE SoundBank mBank.

    @Setup.
    METHOD PUBLIC VOID BuildBank():
        mBank = NEW SoundBank().
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID ReleaseBank():
        IF VALID-OBJECT(mBank) THEN mBank:Dispose().
        mBank = ?.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ADefinedSoundHasItsRecipesLengthAndAnAddress():
        mBank:Define(3, "440:100,n:50", 80).
        Assert:IsTrue(mBank:Has(3)).
        Assert:Equals(1, mBank:Count).
        Assert:Equals(1653, mBank:SizeOf(3)).
        Assert:IsTrue(mBank:PointerOf(3) <> 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACueThatWasNeverDefinedIsNotThere():
        Assert:IsFalse(mBank:Has(5)).
        Assert:IsFalse(mBank:Has(0)).
        Assert:IsFalse(mBank:Has(65)).
        Assert:IsFalse(mBank:Has(?)).
        Assert:Equals(0, mBank:Count).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DefiningACueAgainReplacesItsSound():
        mBank:Define(2, "440:100", 80).
        mBank:Define(2, "440:200", 80).
        Assert:Equals(1, mBank:Count).
        Assert:Equals(2205, mBank:SizeOf(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DisposeFreesEverythingAndCanBeCalledAgain():
        mBank:Define(1, "440:100", 80).
        mBank:Define(2, "n:100", 80).
        mBank:Dispose().
        Assert:Equals(0, mBank:Count).
        Assert:IsFalse(mBank:Has(1)).
        mBank:Dispose().
        /* and it is usable again afterwards */
        mBank:Define(1, "440:100", 80).
        Assert:IsTrue(mBank:Has(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABadCueNumberAnUnknownCueOrABadRecipeThrowsGridException():
        VAR INTEGER thrown.
        DO ON ERROR UNDO, THROW:
            mBank:Define(0, "440:100", 80).
            CATCH e1 AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mBank:Define(65, "440:100", 80).
            CATCH e2 AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mBank:Define(1, "nonsense", 80).
            CATCH e3 AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mBank:SizeOf(7).
            CATCH e4 AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mBank:PointerOf(7).
            CATCH e5 AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        Assert:Equals(5, thrown).
        Assert:Equals(0, mBank:Count).
    END METHOD.

    /* A sound of piBytes bytes of silence in a WAV file. */
    METHOD PRIVATE CHARACTER SilentWave(INPUT piRate AS INTEGER, INPUT piBytes AS INTEGER):
        VAR MEMPTR mFile.
        VAR CHARACTER path.
        path = SESSION:TEMP-DIRECTORY + "progriddle-bank-test-" + STRING(piRate) + ".wav".
        SET-SIZE(mFile) = 44 + piBytes.
        PUT-STRING(mFile, 1, 4) = "RIFF".
        PUT-LONG(mFile, 5) = 36 + piBytes.
        PUT-STRING(mFile, 9, 4) = "WAVE".
        PUT-STRING(mFile, 13, 4) = "fmt ".
        PUT-LONG(mFile, 17) = 16.
        PUT-SHORT(mFile, 21) = 1.
        PUT-SHORT(mFile, 23) = 1.
        PUT-LONG(mFile, 25) = piRate.
        PUT-LONG(mFile, 29) = piRate * 2.
        PUT-SHORT(mFile, 33) = 2.
        PUT-SHORT(mFile, 35) = 16.
        PUT-STRING(mFile, 37, 4) = "data".
        PUT-LONG(mFile, 41) = piBytes.
        COPY-LOB FROM mFile TO FILE path.
        RETURN path.
        FINALLY:
            SET-SIZE(mFile) = 0.
        END FINALLY.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AWaveFileSetsTheFormatOfTheBank():
        Assert:Equals(11025, mBank:SampleRate).
        Assert:Equals(8, mBank:SampleBits).
        mBank:LoadWave(1, SilentWave(44100, 200)).
        mBank:LoadWave(2, SilentWave(44100, 100)).
        Assert:Equals(44100, mBank:SampleRate).
        Assert:Equals(16, mBank:SampleBits).
        Assert:Equals(200, mBank:SizeOf(1)).
        Assert:Equals(2, mBank:Count).
        mBank:Dispose().
        Assert:Equals(11025, mBank:SampleRate).
        Assert:Equals(8, mBank:SampleBits).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SoundsOfTwoFormatsCannotShareABank():
        VAR INTEGER thrown.
        mBank:LoadWave(1, SilentWave(44100, 200)).
        DO ON ERROR UNDO, THROW:
            mBank:Define(2, "440:100", 80).
            CATCH eDefine AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            mBank:LoadWave(1, SilentWave(22050, 100)).
            mBank:LoadWave(2, SilentWave(44100, 100)).
            CATCH eLoad AS GridException:
                thrown = thrown + 1.
            END CATCH.
        END.
        Assert:Equals(2, thrown).
        /* the only sound of a bank may be replaced by one of another format */
        Assert:Equals(22050, mBank:SampleRate).
        Assert:Equals(1, mBank:Count).
    END METHOD.

END CLASS.
