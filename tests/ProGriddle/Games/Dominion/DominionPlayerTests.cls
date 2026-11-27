/* A player: name, brain (or none for the human), four zones, and counting the cards owned. */
USING OpenEdge.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionPlayerTests:

    @Test.
    METHOD PUBLIC VOID APlayerHasANameAndNoTurnsYet():
        VAR DominionPlayer p = NEW DominionPlayer("Ann").
        Assert:Equals("Ann", p:PlayerName).
        Assert:Equals(0, p:Turns).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TurnsCanBeCounted():
        VAR DominionPlayer p = NEW DominionPlayer("Ann").
        p:Turns = p:Turns + 1.
        Assert:Equals(1, p:Turns).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OwnedCountAndOwnedTotalAddUpAllFourZones():
        VAR DominionPlayer p = NEW DominionPlayer("Ann").
        DominionScene:Fill(p:Deck, "Copper,Estate").
        DominionScene:Fill(p:Hand, "Copper").
        DominionScene:Fill(p:Discard, "Copper,Gold").
        DominionScene:Fill(p:Played, "Copper").
        Assert:Equals(4, p:OwnedCount(INTEGER(CardKind:Copper))).
        Assert:Equals(1, p:OwnedCount(INTEGER(CardKind:Gold))).
        Assert:Equals(6, p:OwnedTotal()).
    END METHOD.

END CLASS.
