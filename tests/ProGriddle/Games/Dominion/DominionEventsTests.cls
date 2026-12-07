/* The record of what happened to the cards: numbered in order, only the last 128 kept, and filled by the rules. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionEventsTests:

    @Test.
    METHOD PUBLIC VOID AnEventKeepsWhatWasAdded():
        VAR DominionEvents events = NEW DominionEvents().
        Assert:Equals(0, events:Latest).
        events:Add(DominionDeed:Gained, 2, 5, 7).
        Assert:Equals(1, events:Latest).
        Assert:Equals(1, events:Oldest).
        Assert:IsTrue(events:DeedOf(1) = DominionDeed:Gained).
        Assert:Equals(2, events:SeatOf(1)).
        Assert:Equals(5, events:CardOf(1)).
        Assert:Equals(7, events:PlaceOf(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OnlyTheLast128AreKept():
        VAR DominionEvents events = NEW DominionEvents().
        VAR INTEGER i.
        VAR LOGICAL refused.
        DO i = 1 TO 130:
            events:Add(DominionDeed:Drew, 1, i, 0).
        END.
        Assert:Equals(130, events:Latest).
        Assert:Equals(3, events:Oldest).
        Assert:Equals(130, events:CardOf(130)).
        Assert:Equals(3, events:CardOf(3)).
        DO ON ERROR UNDO, THROW:
            events:CardOf(2).
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheRulesRecordPlaysDrawsGainsTrashingAndShuffles():
        VAR DominionWorld world = DominionScene:Table(2).
        VAR INTEGER i.
        VAR INTEGER estates.
        DominionScene:Fill(world:PlayerAt(1):Hand, "Smithy,Copper").
        DominionScene:Fill(world:PlayerAt(1):Discard, "Estate,Estate,Estate").
        Turn:PlayAction(world, 1).
        Assert:IsTrue(world:Events:DeedOf(1) = DominionDeed:Played).
        Assert:Equals(1, world:Events:PlaceOf(1)).
        Assert:IsTrue(world:Events:DeedOf(2) = DominionDeed:Shuffled).
        Assert:IsTrue(world:Events:DeedOf(3) = DominionDeed:Drew).
        Assert:Equals(2, world:Events:PlaceOf(3)).
        Assert:Equals(5, world:Events:Latest).
        world:TrashFromHand(1, 1).
        Assert:IsTrue(world:Events:DeedOf(6) = DominionDeed:Trashed).
        Assert:Equals(DominionScene:Card("Copper"), world:Events:CardOf(6)).
        estates = world:PileCount(DominionScene:Card("Estate")).
        DO i = 1 TO estates:
            world:GainCard(2, DominionScene:Card("Estate")).
        END.
        Assert:IsTrue(world:Events:DeedOf(world:Events:Latest) = DominionDeed:PileRanOut).
        Assert:IsTrue(world:Events:DeedOf(world:Events:Latest - 1) = DominionDeed:Gained).
    END METHOD.

END CLASS.
