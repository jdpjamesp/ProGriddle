/* The plain numbers of the rules, and the size of each pile for 2, 3 and 4 players. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionRulesTests:

    @Test.
    METHOD PUBLIC VOID TheNumbersOfTheRules():
        Assert:Equals(5, DominionRules:HandSize()).
        Assert:Equals(7, DominionRules:StarterCoppers()).
        Assert:Equals(3, DominionRules:StarterEstates()).
        Assert:Equals(10, DominionRules:KingdomSize()).
        Assert:Equals(2, DominionRules:MinPlayers()).
        Assert:Equals(4, DominionRules:MaxPlayers()).
        Assert:Equals(3, DominionRules:EmptyPilesToEnd()).
        Assert:Equals(3, DominionRules:MilitiaLimit()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CopperIsSixtyLessTheStartingDecks():
        Assert:Equals(46, DominionRules:PileSize(INTEGER(CardKind:Copper), 2)).
        Assert:Equals(32, DominionRules:PileSize(INTEGER(CardKind:Copper), 4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SilverAndGoldDoNotDependOnThePlayers():
        Assert:Equals(40, DominionRules:PileSize(INTEGER(CardKind:Silver), 3)).
        Assert:Equals(30, DominionRules:PileSize(INTEGER(CardKind:Gold), 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID VictoryPilesAreEightForTwoPlayersAndTwelveAfter():
        Assert:Equals(8, DominionRules:PileSize(INTEGER(CardKind:Province), 2)).
        Assert:Equals(12, DominionRules:PileSize(INTEGER(CardKind:Province), 3)).
        Assert:Equals(12, DominionRules:PileSize(INTEGER(CardKind:Estate), 4)).
        Assert:Equals(12, DominionRules:PileSize(INTEGER(CardKind:Duchy), 4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CursesAreTenForEachPlayerAfterTheFirst():
        Assert:Equals(10, DominionRules:PileSize(INTEGER(CardKind:Curse), 2)).
        Assert:Equals(20, DominionRules:PileSize(INTEGER(CardKind:Curse), 3)).
        Assert:Equals(30, DominionRules:PileSize(INTEGER(CardKind:Curse), 4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AKingdomPileIsTen():
        Assert:Equals(10, DominionRules:PileSize(INTEGER(CardKind:Smithy), 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANumberOfPlayersOutsideTwoToFourThrows():
        VAR LOGICAL refused.
        DO ON ERROR UNDO, THROW:
            DominionRules:PileSize(INTEGER(CardKind:Gold), 5).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

END CLASS.
