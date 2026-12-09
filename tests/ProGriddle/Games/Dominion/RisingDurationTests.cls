/* Duration and Command cards (Samurai, Riverboat, Daimyo) and the two Prophecies that set cards aside for the next turn. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingDurationTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mWho.
    VAR PRIVATE DominionPlayer mOther.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        VAR INTEGER card.
        mWorld = DominionScene:Table(2).
        DO card = INTEGER(CardKind:Samurai) TO INTEGER(CardKind:Daimyo):
            mWorld:AddPile(card, 10).
        END.
        mWho = mWorld:PlayerAt(1).
        mOther = mWorld:PlayerAt(2).
        DominionScene:Fill(mWho:Deck, "Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper").
        DominionScene:Fill(mOther:Deck, "Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper").
    END METHOD.

    METHOD PRIVATE VOID PlayFirst(INPUT pcHand AS CHARACTER):
        DominionScene:Fill(mWho:Hand, pcHand).
        Turn:PlayAction(mWorld, 1).
    END METHOD.

    /* Ends the turn of seat 1 and the turn of seat 2, so that seat 1 begins again. */
    METHOD PRIVATE VOID ComeRound():
        Turn:EndTurn(mWorld).
        Turn:EndTurn(mWorld).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheNewTypesAreNamed():
        Assert:IsTrue(CardInfo:IsDuration(INTEGER(CardKind:Samurai))).
        Assert:IsTrue(CardInfo:IsDuration(INTEGER(CardKind:Riverboat))).
        Assert:IsTrue(CardInfo:IsCommand(INTEGER(CardKind:Daimyo))).
        Assert:Equals("ACTION,DURATION,ATTACK", CardInfo:TypeNames(INTEGER(CardKind:Samurai))).
        Assert:Equals("ACTION,COMMAND", CardInfo:TypeNames(INTEGER(CardKind:Daimyo))).
        Assert:Equals(6, CardInfo:Debt(INTEGER(CardKind:Daimyo))).
        Assert:Equals(0, CardInfo:Cost(INTEGER(CardKind:Daimyo))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SamuraiAttacksOnceThenStaysAndPaysEveryTurn():
        DominionScene:Fill(mOther:Hand, "Copper,Copper,Copper,Estate,Estate").
        PlayFirst("Samurai").
        Assert:Equals(2, mWorld:Pending:Seat).
        Turn:Choose(mWorld, "4,5").
        Assert:Equals(3, mOther:Hand:Total).
        ComeRound().
        Assert:Equals(1, mWorld:ActiveSeat).
        Assert:Equals(1, mWorld:Coins).
        Assert:Equals(1, mWho:Played:Total).
        Assert:Equals(1, mWho:Held).
        Assert:Equals(1, mWho:Stipends).
        ComeRound().
        Assert:Equals(1, mWorld:Coins).
        Assert:Equals(1, mWho:Played:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AThroneRoomOnASamuraiStaysWithItAndPaysTwice():
        PlayFirst("ThroneRoom,Samurai").
        Turn:Choose(mWorld, "1").
        ComeRound().
        Assert:Equals(2, mWorld:Coins).
        Assert:Equals(2, mWho:Played:Total).
        Assert:Equals(1, mWho:Anchors:Total).
        ComeRound().
        Assert:Equals(2, mWho:Played:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RiverboatPlaysTheSetAsideCardNextTurnAndThenIsDiscarded():
        mWorld:BoatCard = INTEGER(CardKind:Festival).
        PlayFirst("Riverboat").
        Assert:Equals(1, mWho:BoatsDue).
        ComeRound().
        Assert:Equals(3, mWorld:Actions).
        Assert:Equals(2, mWorld:Buys).
        Assert:Equals(2, mWorld:Coins).
        Assert:Equals(1, mWho:Played:Total).
        Assert:Equals(0, mWho:OwnedCount(INTEGER(CardKind:Festival))).
        Assert:Equals(0, mWorld:BoatPlays).
        Turn:EndTurn(mWorld).
        Assert:Equals(0, mWho:Played:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AThroneRoomOnARiverboatStaysForTheTurnAfter():
        mWorld:BoatCard = INTEGER(CardKind:Festival).
        PlayFirst("ThroneRoom,Riverboat").
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mWho:Lingering:Total).
        ComeRound().
        Assert:Equals(4, mWorld:Coins).
        Assert:Equals(2, mWho:Played:Total).
        Turn:EndTurn(mWorld).
        Assert:Equals(0, mWho:Played:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DaimyoReplaysTheNextActionButNeverACommand():
        PlayFirst("Daimyo,Daimyo,Woodcutter").
        Turn:PlayAction(mWorld, mWho:Hand:FindCard(INTEGER(CardKind:Daimyo))).
        Assert:Equals(2, mWorld:Daimyos).
        Turn:PlayAction(mWorld, mWho:Hand:FindCard(INTEGER(CardKind:Woodcutter))).
        Assert:Equals(0, mWorld:Daimyos).
        Assert:Equals(6, mWorld:Coins).
        Assert:Equals(4, mWorld:Buys).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DaimyoReplaysAThroneRoomAfterItHasFinished():
        PlayFirst("Daimyo,ThroneRoom,Woodcutter,Woodcutter").
        Turn:PlayAction(mWorld, mWho:Hand:FindCard(INTEGER(CardKind:ThroneRoom))).
        Turn:Choose(mWorld, STRING(mWho:Hand:FindCard(INTEGER(CardKind:Woodcutter)))).
        /* the first Woodcutter twice, then the Throne Room asks again */
        Assert:Equals(4, mWorld:Coins).
        Turn:Choose(mWorld, STRING(mWho:Hand:FindCard(INTEGER(CardKind:Woodcutter)))).
        Assert:Equals(8, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID BidingTimeKeepsTheHandForTheNextTurn():
        mWorld:UseProphecy(ProphecyKind:BidingTime, 0).
        DominionScene:Fill(mWho:Hand, "Estate,Estate,Gold").
        Turn:EndTurn(mWorld).
        Assert:Equals(3, mWho:Bided:Total).
        Assert:Equals(5, mWho:Hand:Total).
        Assert:Equals(2, mWho:OwnedCount(INTEGER(CardKind:Estate))).
        Assert:Equals(2, Scoring:ScoreOf(mWorld, 1)).
        Turn:EndTurn(mWorld).
        Assert:Equals(0, mWho:Bided:Total).
        Assert:Equals(8, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RapidExpansionPlaysWhatWasGainedAtTheNextTurn():
        mWorld:UseProphecy(ProphecyKind:RapidExpansion, 0).
        mWorld:GainCard(1, INTEGER(CardKind:Silver)).
        mWorld:GainCard(1, INTEGER(CardKind:Estate)).
        Assert:Equals(1, mWho:Coming:Total).
        Assert:Equals(1, mWho:Discard:Total).
        ComeRound().
        Assert:Equals(0, mWho:Coming:Total).
        Assert:Equals(2, mWorld:Coins).
        Assert:Equals(1, mWho:Played:Total).
        Assert:Equals(0, mWorld:Arriving:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARiverboatGameSetsACardAsideAndAnOmenSetAsideBringsAProphecy():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(5)).
        VAR INTEGER aside.
        game:AddPlayer("Ann", ?).
        game:AddPlayer("Ben", ?).
        game:Begin("Riverboat,Cellar,Moat,Village,Woodcutter,Workshop,Militia,Remodel,Smithy,Mine").
        aside = game:World:BoatCard.
        Assert:Equals(5, CardInfo:Cost(aside)).
        Assert:IsTrue(CardInfo:IsAction(aside)).
        Assert:IsFalse(CardInfo:IsDuration(aside)).
        Assert:IsFalse(game:World:InSupply(aside)).
        game:Dispose().
        game = NEW DominionGame(NEW SeededRandom(5)).
        game:AddPlayer("Ann", ?).
        game:AddPlayer("Ben", ?).
        game:WantedBoat = INTEGER(CardKind:TeaHouse).
        game:Begin("Riverboat,Cellar,Moat,Village,Woodcutter,Workshop,Militia,Remodel,Smithy,Mine").
        Assert:Equals(INTEGER(CardKind:TeaHouse), game:World:WantedBoat).
        Assert:IsTrue(game:World:Prophecy <> ?).
        game:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClearPlayedKeepsOnlyWhatStillHasSomethingToDo():
        DominionScene:Fill(mWho:Played, "Village,Samurai,Riverboat,Woodcutter").
        Durations:ClearPlayed(mWorld).
        Assert:Equals(1, mWho:Played:Total).
        Assert:Equals(INTEGER(CardKind:Samurai), mWho:Played:CardAt(1)).
        Assert:Equals(1, mWho:Held).
        Assert:Equals(3, mWho:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID HeadingEastIsDealtWithProgress():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(5)).
        VAR DominionUi ui = NEW DominionUi().
        ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(2)).
        Assert:Equals(3, ui:Choices:KingdomChips()).
        ui:Choices:ChooseKingdom(ui:Choices:KingdomOfChip(1), NEW SeededRandom(2)).
        Assert:IsTrue(ui:Choices:Kingdom = DominionKingdom:HeadingEast).
        Assert:Equals(INTEGER(ProphecyKind:Progress), ui:Choices:FixedProphecy()).
        ui:Choices:Apply(game, ui, "").
        Assert:Equals(INTEGER(ProphecyKind:Progress), game:WantedProphecy).
        Assert:Equals(INTEGER(ProphecyKind:Progress), game:World:WantedProphecy).
        Assert:Equals(INTEGER(ProphecyKind:Progress), game:World:Prophecy).
        Assert:IsTrue(game:World:InSupply(INTEGER(CardKind:Samurai))).
        game:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheComputersPlayWholeGamesWithTheLastingCards():
        VAR DominionGame game.
        VAR INTEGER round.
        VAR INTEGER moves.
        DO round = 1 TO 4:
            game = NEW DominionGame(NEW SeededRandom(round)).
            game:AddPlayer("Ann", NEW SkilledBrain(90, game:World:Dice)).
            game:AddPlayer("Ben", NEW SkilledBrain(60, game:World:Dice)).
            game:WantedProphecy = INTEGER((IF round MODULO 2 = 0 THEN ProphecyKind:RapidExpansion ELSE ProphecyKind:BidingTime)).
            game:WantedBoat = INTEGER((IF round <= 2 THEN CardKind:TeaHouse ELSE CardKind:Witch)).
            game:Begin("Samurai,Riverboat,Daimyo,TeaHouse,Poet,ThroneRoom,Market,Village,Smithy,Remodel").
            DO moves = 1 TO 6000:
                IF NOT game:Step() THEN LEAVE.
            END.
            Assert:IsTrue(game:World:GameOver).
            game:Dispose().
        END.
    END METHOD.

END CLASS.
