/* The later kingdom cards that are not attacks: what each does, what it asks, and a Throne Room playing others twice. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.LaterCardTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mMe.

    @Setup.
    METHOD PUBLIC VOID SetUp():
        VAR INTEGER card.
        mWorld = DominionScene:Table(2).
        DO card = INTEGER(CardKind:Gardens) TO CardInfo:LastKingdom():
            mWorld:AddPile(card, 10).
        END.
        mMe = mWorld:PlayerAt(1).
    END METHOD.

    /* Puts the hand in place (the first card is the one played) and plays it. */
    METHOD PRIVATE VOID Play(INPUT pcHand AS CHARACTER):
        DominionScene:Fill(mMe:Hand, pcHand).
        Turn:PlayAction(mWorld, 1).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID LaboratoryDrawsTwoAndGivesAnAction():
        DominionScene:Fill(mMe:Deck, "Copper,Copper,Copper").
        Play("Laboratory").
        Assert:Equals(2, mMe:Hand:Total).
        Assert:Equals(1, mWorld:Actions).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FestivalGivesActionsABuyAndCoins():
        Play("Festival").
        Assert:Equals(2, mWorld:Actions).
        Assert:Equals(2, mWorld:Buys).
        Assert:Equals(2, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChapelTrashesUpToFour():
        Play("Chapel,Estate,Copper,Estate,Copper,Copper").
        Assert:Equals(4, mWorld:Pending:MaxPicks).
        Turn:Choose(mWorld, "1,3").
        Assert:Equals(2, mWorld:TrashPile:CountOf(DominionScene:Card("Estate"))).
        Assert:Equals(3, mMe:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MoneylenderTradesACopperForThreeCoins():
        Play("Moneylender,Estate,Copper").
        Assert:IsTrue(mWorld:Pending:Filter = CardFilter:CopperCards).
        Assert:IsFalse(mWorld:Pending:Allows(DominionScene:Card("Estate"))).
        Assert:IsTrue(Picks:Problem(mWorld, mWorld:Pending, "1") > "").
        Turn:Choose(mWorld, "2").
        Assert:Equals(3, mWorld:Coins).
        Assert:Equals(1, mWorld:TrashPile:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MoneylenderAsksNothingWithoutACopper():
        Play("Moneylender,Estate").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(0, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MineTurnsASilverIntoAGoldInTheHand():
        Play("Mine,Silver").
        Turn:Choose(mWorld, "1").
        Assert:Equals(6, mWorld:Pending:Allowance).
        Assert:IsTrue(Picks:Problem(mWorld, mWorld:Pending, STRING(DominionScene:Card("Duchy"))) > "").
        Turn:Choose(mWorld, STRING(DominionScene:Card("Gold"))).
        Assert:Equals(1, mMe:Hand:CountOf(DominionScene:Card("Gold"))).
        Assert:Equals(1, mWorld:TrashPile:CountOf(DominionScene:Card("Silver"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AdventurerFindsTwoTreasuresAndDiscardsTheRest():
        DominionScene:Fill(mMe:Deck, "Gold,Estate,Copper,Estate").
        Play("Adventurer").
        Assert:Equals(2, mMe:Hand:Total).
        Assert:Equals(2, mMe:Discard:CountOf(DominionScene:Card("Estate"))).
        Assert:Equals(0, mWorld:Aside:Total).
        Assert:Equals(0, mMe:Deck:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID FeastTrashesItselfAndGains():
        Play("Feast").
        Assert:Equals(1, mWorld:TrashPile:CountOf(DominionScene:Card("Feast"))).
        Assert:Equals(0, mMe:Played:Total).
        Assert:Equals(5, mWorld:Pending:Allowance).
        Turn:Choose(mWorld, STRING(DominionScene:Card("Market"))).
        Assert:Equals(1, mMe:Discard:CountOf(DominionScene:Card("Market"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThroneRoomPlaysAnActionTwice():
        DominionScene:Fill(mMe:Deck, "Copper,Copper,Copper,Copper,Copper,Copper").
        Play("ThroneRoom,Estate,Smithy").
        Assert:IsTrue(mWorld:Pending:Filter = CardFilter:ActionCards).
        Turn:Choose(mWorld, "2").
        Assert:Equals(7, mMe:Hand:Total).
        Assert:Equals(0, mWorld:Replays:Total).
        Assert:Equals(2, mMe:Played:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThroneRoomOnAThroneRoomPlaysTwoActionsTwice():
        Play("ThroneRoom,ThroneRoom,Festival,Woodcutter").
        Turn:Choose(mWorld, "1").
        /* the second Throne Room, first time: the Festival twice */
        Turn:Choose(mWorld, "1").
        Assert:Equals(4, mWorld:Coins).
        /* and its second time: the Woodcutter twice */
        Assert:IsTrue(VALID-OBJECT(mWorld:Pending)).
        Turn:Choose(mWorld, "1").
        Assert:Equals(8, mWorld:Coins).
        Assert:Equals(0, mWorld:Replays:Total).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThroneRoomOnAFeastGainsTwiceAndTrashesItOnce():
        Play("ThroneRoom,Feast").
        Turn:Choose(mWorld, "1").
        Turn:Choose(mWorld, STRING(DominionScene:Card("Silver"))).
        Turn:Choose(mWorld, STRING(DominionScene:Card("Silver"))).
        Assert:Equals(2, mMe:Discard:CountOf(DominionScene:Card("Silver"))).
        Assert:Equals(1, mWorld:TrashPile:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID LibraryDrawsToSevenAndMaySetActionsAside():
        DominionScene:Fill(mMe:Deck, "Copper,Copper,Copper,Copper,Copper,Copper,Smithy,Village").
        Play("Library,Estate").
        Assert:Equals(STRING(DominionScene:Card("Village")), mWorld:Pending:Shown).
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mWorld:Aside:Total).
        Turn:Choose(mWorld, "2").
        Assert:Equals(7, mMe:Hand:Total).
        Assert:Equals(1, mMe:Hand:CountOf(DominionScene:Card("Smithy"))).
        Assert:Equals(1, mMe:Discard:CountOf(DominionScene:Card("Village"))).
        Assert:Equals(0, mWorld:Aside:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GardensAreWorthAPointForEveryTenCards():
        VAR INTEGER i.
        DominionScene:Fill(mMe:Deck, "Gardens,Gardens").
        Assert:Equals(0, Scoring:ScoreOf(mWorld, 1)).
        DO i = 1 TO 23:
            mMe:Discard:AddCard(DominionScene:Card("Copper")).
        END.
        Assert:Equals(4, Scoring:ScoreOf(mWorld, 1)).
        Assert:Equals(8, DominionRules:PileSize(DominionScene:Card("Gardens"), 2)).
        Assert:Equals(12, DominionRules:PileSize(DominionScene:Card("Gardens"), 4)).
    END METHOD.

END CLASS.
