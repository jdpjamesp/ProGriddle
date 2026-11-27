/* Cellar: +1 Action, then discard any number of cards and draw as many. */
USING OpenEdge.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CellarEffectTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(2).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Cellar,Estate,Estate,Copper").
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold,Silver,Silver").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayGivesAnActionAndAsksWhichCardsToDiscardNoneBeingAllowed():
        Turn:PlayAction(mWorld, 1).
        Assert:Equals(1, mWorld:Actions).
        Assert:IsTrue(mWorld:Pending:Kind = ChoiceKind:PickFromHand).
        Assert:Equals(0, mWorld:Pending:MinPicks).
        Assert:Equals(3, mWorld:Pending:MaxPicks).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnswerDiscardsTheChosenCardsAndDrawsAsManyNew():
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, "1,2").
        Assert:Equals(2, mWorld:PlayerAt(1):Discard:Total).
        Assert:Equals(3, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(INTEGER(CardKind:Silver), mWorld:PlayerAt(1):Hand:CardAt(2)).
        Assert:Equals(INTEGER(CardKind:Silver), mWorld:PlayerAt(1):Hand:CardAt(3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DiscardingNothingIsAllowed():
        Turn:PlayAction(mWorld, 1).
        Turn:Choose(mWorld, "").
        Assert:Equals(3, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(0, mWorld:PlayerAt(1):Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithNothingElseInHandNothingIsAsked():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Cellar").
        Turn:PlayAction(mWorld, 1).
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

END CLASS.
