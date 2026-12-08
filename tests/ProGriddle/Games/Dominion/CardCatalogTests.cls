/* The catalog: every action card has an effect, the cards that are not actions have none, and only attacks have an attack part. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardCatalogTests:

    @Test.
    METHOD PUBLIC VOID EveryActionCardHasAnEffect():
        VAR INTEGER i.
        DO i = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
            IF CardInfo:HasInstructions(i) THEN Assert:IsTrue(VALID-OBJECT(CardCatalog:EffectFor(i))).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ATreasureHasNoEffectToPlay():
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            CardCatalog:EffectFor(INTEGER(CardKind:Copper)).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACardThatIsNotAnAttackHasNoAttackEffect():
        VAR LOGICAL refused.
        Assert:IsTrue(VALID-OBJECT(CardCatalog:AttackFor(INTEGER(CardKind:Militia)))).
        DO ON ERROR UNDO, THROW:
            CardCatalog:AttackFor(INTEGER(CardKind:Smithy)).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryCardThatCardInfoCallsAnAttackHasAnAttackEffect():
        VAR INTEGER i.
        DO i = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
            IF CardInfo:IsAttack(i) THEN Assert:IsTrue(VALID-OBJECT(CardCatalog:AttackFor(i))).
        END.
    END METHOD.

END CLASS.
