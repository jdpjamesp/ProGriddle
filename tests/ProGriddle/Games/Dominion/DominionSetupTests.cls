/* Setting a game up: the piles, the starting decks and hands, the kingdom (given or random), the first player and the first turn. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionSetupTests:

    VAR PRIVATE CHARACTER mKingdom = "Smithy,Village,Market,Cellar,Moat,Woodcutter,Workshop,Militia,Remodel,CouncilRoom".

    METHOD PRIVATE DominionWorld NewWorld(INPUT piPlayers AS INTEGER, INPUT pcDice AS CHARACTER):
        VAR INTEGER i.
        VAR DominionWorld world = NEW DominionWorld(NEW ScriptedRandom(pcDice)).
        DO i = 1 TO piPlayers:
            world:AddPlayer("P" + STRING(i)).
        END.
        RETURN world.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheSevenFixedPilesComeFirstThenTheTenKingdomPilesCheapestFirst():
        VAR DominionWorld world = NewWorld(2, "0").
        DominionSetup:Start(world, mKingdom).
        Assert:Equals(17, world:SupplyTotal).
        Assert:Equals(INTEGER(CardKind:Copper), world:SupplyCardAt(1)).
        Assert:Equals(INTEGER(CardKind:Curse), world:SupplyCardAt(7)).
        Assert:Equals(INTEGER(CardKind:Cellar), world:SupplyCardAt(8)).
        Assert:Equals(INTEGER(CardKind:Moat), world:SupplyCardAt(9)).
        Assert:Equals(INTEGER(CardKind:Smithy), world:SupplyCardAt(13)).
        Assert:Equals(INTEGER(CardKind:CouncilRoom), world:SupplyCardAt(17)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PileSizesFollowThePlayerCount():
        VAR DominionWorld two = NewWorld(2, "0").
        VAR DominionWorld four = NewWorld(4, "0").
        DominionSetup:Start(two, mKingdom).
        DominionSetup:Start(four, mKingdom).
        Assert:Equals(46, two:PileCount(INTEGER(CardKind:Copper))).
        Assert:Equals(8, two:PileCount(INTEGER(CardKind:Province))).
        Assert:Equals(32, four:PileCount(INTEGER(CardKind:Copper))).
        Assert:Equals(12, four:PileCount(INTEGER(CardKind:Province))).
        Assert:Equals(30, four:PileCount(INTEGER(CardKind:Curse))).
        Assert:Equals(10, four:PileCount(INTEGER(CardKind:Smithy))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryPlayerStartsWithSevenCoppersAndThreeEstatesAndAHandOfFive():
        VAR DominionWorld world = NewWorld(3, "0").
        VAR INTEGER seat.
        DominionSetup:Start(world, mKingdom).
        DO seat = 1 TO 3:
            Assert:Equals(5, world:PlayerAt(seat):Hand:Total).
            Assert:Equals(5, world:PlayerAt(seat):Deck:Total).
            Assert:Equals(7, world:PlayerAt(seat):OwnedCount(INTEGER(CardKind:Copper))).
            Assert:Equals(3, world:PlayerAt(seat):OwnedCount(INTEGER(CardKind:Estate))).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheFirstPlayerComesFromTheRandomSourceAndTheirTurnBegins():
        VAR DominionWorld world = NewWorld(2, "1").
        DominionSetup:Start(world, mKingdom).
        Assert:Equals(2, world:ActiveSeat).
        Assert:Equals(1, world:PlayerAt(2):Turns).
        Assert:Equals(0, world:PlayerAt(1):Turns).
        Assert:Equals(1, world:Buys).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEmptyKingdomPicksTenDifferentCardsAtRandom():
        VAR DominionWorld world = NewWorld(2, "3,1,4,1,5").
        VAR INTEGER i.
        VAR INTEGER j.
        DominionSetup:Start(world, "").
        Assert:Equals(17, world:SupplyTotal).
        DO i = 8 TO 17:
            Assert:IsTrue(CardInfo:IsKingdomCard(world:SupplyCardAt(i))).
            DO j = 8 TO i - 1:
                Assert:IsTrue(world:SupplyCardAt(i) <> world:SupplyCardAt(j)).
            END.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AKingdomOfTheWrongSizeOrWithAFixedCardOrAPlayerAloneIsRefused():
        VAR LOGICAL badSize.
        VAR LOGICAL badFixed.
        VAR LOGICAL badAlone.
        VAR DominionWorld world = NewWorld(2, "0").
        VAR DominionWorld solo = NewWorld(1, "0").
        DO ON ERROR UNDO, THROW:
            DominionSetup:Start(world, "Smithy,Village").
            CATCH e AS GridException:
                badSize = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            DominionSetup:Start(NewWorld(2, "0"), "Gold,Village,Market,Cellar,Moat,Woodcutter,Workshop,Militia,Remodel,CouncilRoom").
            CATCH e AS GridException:
                badFixed = TRUE.
            END CATCH.
        END.
        DO ON ERROR UNDO, THROW:
            DominionSetup:Start(solo, mKingdom).
            CATCH e AS GridException:
                badAlone = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(badSize).
        Assert:IsTrue(badFixed).
        Assert:IsTrue(badAlone).
    END METHOD.

END CLASS.
