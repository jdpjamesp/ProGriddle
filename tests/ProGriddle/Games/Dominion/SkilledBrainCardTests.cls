/* When the skilled computer player takes up a Chapel or Gardens, and when it plays the Chapel. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SkilledBrainCardTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE SkilledBrain mBrain.

    @Setup.
    METHOD PUBLIC VOID SetUp():
        mBrain = NEW SkilledBrain(100, NEW ScriptedRandom("0")).
    END METHOD.

    /* A table of two with the seven basic piles and the kingdom piles named, seat 1 buying on its first turn with piCoins to spend. */
    METHOD PRIVATE VOID Deal(INPUT pcKingdom AS CHARACTER, INPUT piProvinces AS INTEGER, INPUT piCoins AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER card.
        mWorld = NEW DominionWorld(NEW ScriptedRandom("0")).
        mWorld:AddPlayer("P1").
        mWorld:AddPlayer("P2").
        DO i = INTEGER(CardKind:Copper) TO INTEGER(CardKind:Curse):
            mWorld:AddPile(i, (IF i = INTEGER(CardKind:Province) THEN piProvinces ELSE 10)).
        END.
        DO i = 1 TO NUM-ENTRIES(pcKingdom):
            card = DominionScene:Card(ENTRY(i, pcKingdom)).
            mWorld:AddPile(card, 10).
        END.
        mWorld:ActiveSeat = 1.
        mWorld:Phase = TurnPhase:Buying.
        mWorld:Actions = 1.
        mWorld:Buys = 1.
        mWorld:Coins = piCoins.
        mWorld:PlayerAt(1):Turns = 1.
    END METHOD.

    /* Gives seat 1 a discard pile of piHowMany Coppers. */
    METHOD PRIVATE VOID Own(INPUT piHowMany AS INTEGER):
        VAR INTEGER i.
        DO i = 1 TO piHowMany:
            mWorld:PlayerAt(1):Discard:AddCard(INTEGER(CardKind:Copper)).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AChapelIsBoughtInTheOpening():
        Deal("Chapel,Village,Market", 8, 3).
        Assert:Equals(DominionScene:Card("Chapel"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID OnlyOneChapelAndNoneLaterOn():
        Deal("Chapel,Village,Market", 8, 3).
        mWorld:PlayerAt(1):Discard:AddCard(DominionScene:Card("Chapel")).
        Assert:Equals(DominionScene:Card("Silver"), mBrain:ChooseBuy(mWorld)).
        mWorld:PlayerAt(1):Discard:RemoveAll().
        mWorld:PlayerAt(1):Turns = 4.
        Assert:Equals(DominionScene:Card("Silver"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    /* a Militia or a Smithy is the better start, and the Chapel would be in its way */
    @Test.
    METHOD PUBLIC VOID NoChapelWhereThereIsABetterOpening():
        Deal("Chapel,Militia", 8, 3).
        Assert:Equals(DominionScene:Card("Silver"), mBrain:ChooseBuy(mWorld)).
        Deal("Chapel,Smithy", 8, 4).
        Assert:Equals(DominionScene:Card("Smithy"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AChapelDoesNotStopItBuyingAnotherAction():
        Deal("Chapel,Militia", 8, 4).
        mWorld:PlayerAt(1):Discard:AddCard(DominionScene:Card("Chapel")).
        Assert:Equals(DominionScene:Card("Militia"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheChapelIsPlayedWhenItHasSomethingToTake():
        Deal("Chapel,Moat", 8, 0).
        mWorld:Phase = TurnPhase:Acting.
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Moat,Chapel,Curse,Estate").
        Assert:Equals(2, mBrain:ChooseAction(mWorld)).
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Chapel,Moat,Gold").
        Assert:Equals(2, mBrain:ChooseAction(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID GardensAreBoughtLateWithABigDeck():
        Deal("Gardens", 6, 4).
        Own(20).
        Assert:Equals(DominionScene:Card("Gardens"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NotWhileTheGameIsYoungOrTheDeckSmall():
        Deal("Gardens", 8, 4).
        Own(20).
        Assert:Equals(DominionScene:Card("Silver"), mBrain:ChooseBuy(mWorld)).
        Deal("Gardens", 6, 4).
        Own(19).
        Assert:Equals(DominionScene:Card("Silver"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    /* near the end, Gardens worth 3 points are as good as a Duchy and cost less */
    @Test.
    METHOD PUBLIC VOID AtTheEndAHugeDeckTakesGardensBeforeADuchy():
        Deal("Gardens", 4, 6).
        Own(30).
        Assert:Equals(DominionScene:Card("Gardens"), mBrain:ChooseBuy(mWorld)).
        Deal("Gardens", 4, 6).
        Own(20).
        Assert:Equals(DominionScene:Card("Duchy"), mBrain:ChooseBuy(mWorld)).
    END METHOD.

    /* a Workshop takes them too, once they are worth having */
    @Test.
    METHOD PUBLIC VOID AGainTakesGardensLateWithABigDeck():
        VAR BigMoneyBrain answers = NEW BigMoneyBrain("").
        Deal("Gardens,Workshop", 6, 0).
        Own(20).
        mWorld:Phase = TurnPhase:Acting.
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Workshop").
        Assert:IsTrue(answers:WantsGardens(mWorld, 1)).
        Turn:PlayAction(mWorld, 1).
        Assert:Equals(STRING(DominionScene:Card("Gardens")), answers:Answer(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEarlyGainLeavesThem():
        Deal("Gardens", 8, 0).
        Own(20).
        Assert:IsFalse(NEW BigMoneyBrain(""):WantsGardens(mWorld, 1)).
    END METHOD.

END CLASS.
