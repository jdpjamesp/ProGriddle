/* The game log: newest line first, the limit of 40 lines, and the version counter. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionLogTests:

    @Test.
    METHOD PUBLIC VOID LinesAreCountedBackFromTheNewest():
        VAR DominionLog log = NEW DominionLog().
        log:AddLine("one").
        log:AddLine("two").
        Assert:Equals(2, log:Total).
        Assert:Equals("two", log:LineAt(1)).
        Assert:Equals("one", log:LineAt(2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID VersionGoesUpWithEveryLineEvenPastTheLimit():
        VAR DominionLog log = NEW DominionLog().
        VAR INTEGER i.
        DO i = 1 TO 45:
            log:AddLine("line " + STRING(i)).
        END.
        Assert:Equals(45, log:Version).
        Assert:Equals(40, log:Total).
        Assert:Equals("line 45", log:LineAt(1)).
        Assert:Equals("line 6", log:LineAt(40)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ALineThatIsNotThereThrows():
        VAR DominionLog log = NEW DominionLog().
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            log:LineAt(1).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

END CLASS.
