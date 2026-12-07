/* The later attacks (Witch, Bureaucrat, Spy and Thief), and the world's moves they need: onto the deck, off it, and out of the trash. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.LaterAttackTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mMe.
    VAR PRIVATE DominionPlayer mOther.

    @Setup.
    METHOD PUBLIC VOID SetUp():
        VAR INTEGER card.
        mWorld = DominionScene:Table(2).
        DO card = INTEGER(CardKind:Gardens) TO CardInfo:LastKingdom():
            mWorld:AddPile(card, 10).
        END.
        mMe = mWorld:PlayerAt(1).
        mOther = mWorld:PlayerAt(2).
    END METHOD.

    METHOD PRIVATE VOID Play(INPUT pcHand AS CHARACTER):
        DominionScene:Fill(mMe:Hand, pcHand).
        Turn:PlayAction(mWorld, 1).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WitchDrawsTwoAndCursesTheOthers():
        DominionScene:Fill(mMe:Deck, "Copper,Copper").
        Play("Witch").
        Assert:Equals(2, mMe:Hand:Total).
        Assert:Equals(1, mOther:Discard:CountOf(DominionScene:Card("Curse"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMoatStopsTheWitch():
        DominionScene:Fill(mOther:Hand, "Moat").
        Play("Witch").
        Assert:Equals(2, AttackFlow:VictimSeat(mWorld)).
        Turn:Choose(mWorld, "1").
        Assert:Equals(0, mOther:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BureaucratPutsASilverOnYourDeckAndTheirVictoryCardOnTheirs():
        DominionScene:Fill(mOther:Hand, "Copper,Estate,Estate").
        Play("Bureaucrat").
        Assert:Equals(DominionScene:Card("Silver"), mMe:Deck:CardAt(mMe:Deck:Total)).
        Assert:Equals(DominionScene:Card("Estate"), mOther:Deck:CardAt(mOther:Deck:Total)).
        Assert:Equals(2, mOther:Hand:Total).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BureaucratLetsThemChooseBetweenDifferentVictoryCards():
        DominionScene:Fill(mOther:Hand, "Estate,Duchy,Copper").
        Play("Bureaucrat").
        Assert:Equals(2, mWorld:Pending:Seat).
        Assert:IsTrue(mWorld:Pending:Filter = CardFilter:VictoryCards).
        Turn:Choose(mWorld, "2").
        Assert:Equals(DominionScene:Card("Duchy"), mOther:Deck:CardAt(1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SpyShowsEachTopCardAndYouChoose():
        DominionScene:Fill(mMe:Deck, "Estate,Copper").
        DominionScene:Fill(mOther:Deck, "Gold").
        Play("Spy").
        Assert:Equals(1, mWorld:Actions).
        Assert:Equals(1, mMe:Hand:Total).
        /* my own: the Estate goes */
        Assert:Equals(STRING(DominionScene:Card("Estate")), mWorld:Pending:Shown).
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mMe:Discard:CountOf(DominionScene:Card("Estate"))).
        /* theirs: the question is mine, and their Gold goes */
        Assert:Equals(1, mWorld:Pending:Seat).
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mOther:Discard:CountOf(DominionScene:Card("Gold"))).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThiefTakesTheOnlyTreasureAndMayKeepIt():
        DominionScene:Fill(mOther:Deck, "Estate,Gold").
        Play("Thief").
        Assert:Equals(2, mWorld:Pending:Stage).
        Assert:Equals(1, mWorld:TrashPile:CountOf(DominionScene:Card("Gold"))).
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mMe:Discard:CountOf(DominionScene:Card("Gold"))).
        Assert:Equals(0, mWorld:TrashPile:Total).
        Assert:Equals(1, mOther:Discard:CountOf(DominionScene:Card("Estate"))).
        Assert:Equals(0, mWorld:Aside:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThiefChoosesBetweenTwoTreasures():
        DominionScene:Fill(mOther:Deck, "Silver,Copper").
        Play("Thief").
        Assert:Equals(1, mWorld:Pending:Stage).
        Turn:Choose(mWorld, "2").
        Assert:Equals(1, mWorld:TrashPile:CountOf(DominionScene:Card("Silver"))).
        Turn:Choose(mWorld, "2").
        Assert:Equals(1, mWorld:TrashPile:Total).
        Assert:Equals(1, mOther:Discard:CountOf(DominionScene:Card("Copper"))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThiefDiscardsCardsThatAreNotTreasures():
        DominionScene:Fill(mOther:Deck, "Estate,Duchy").
        Play("Thief").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
        Assert:Equals(2, mOther:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheWorldMovesCardsToAndFromTheDeckAndTheTrash():
        Assert:IsFalse(mWorld:RefillDeck(1)).
        DominionScene:Fill(mMe:Discard, "Copper").
        Assert:IsTrue(mWorld:RefillDeck(1)).
        Assert:IsTrue(mWorld:GainToDeck(1, DominionScene:Card("Gold"))).
        Assert:Equals(DominionScene:Card("Gold"), mMe:Deck:CardAt(2)).
        DominionScene:Fill(mMe:Hand, "Estate").
        Assert:Equals(DominionScene:Card("Estate"), mWorld:PutOnDeck(1, 1)).
        Assert:Equals(3, mMe:Deck:Total).
        mWorld:TrashLoose(1, DominionScene:Card("Silver")).
        Assert:IsFalse(mWorld:GainFromTrash(1, DominionScene:Card("Gold"))).
        Assert:IsTrue(mWorld:GainFromTrash(1, DominionScene:Card("Silver"))).
        Assert:Equals(0, mWorld:TrashPile:Total).
        DominionScene:Fill(mMe:Hand, "Copper,Estate,Smithy").
        Assert:Equals(1, mWorld:CountInHand(1, CardFilter:ActionCards)).
        Assert:IsTrue(mWorld:AnyGainableOf(3, CardFilter:TreasureCards)).
        Assert:IsFalse(mWorld:AnyGainableOf(1, CardFilter:ActionCards)).
        Assert:IsTrue(CardInfo:Matches(DominionScene:Card("Gardens"), CardFilter:VictoryCards)).
    END METHOD.

END CLASS.
