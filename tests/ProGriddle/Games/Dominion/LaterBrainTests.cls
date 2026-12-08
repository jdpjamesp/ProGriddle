/* The computer players with the later cards: a sensible answer to each question, and whole games in kingdoms made of the new cards. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.LaterBrainTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE BigMoneyBrain mBrain.

    @Setup.
    METHOD PUBLIC VOID SetUp():
        VAR INTEGER card.
        mWorld = DominionScene:Table(2).
        DO card = INTEGER(CardKind:Gardens) TO CardInfo:LastKingdom():
            mWorld:AddPile(card, 10).
        END.
        mBrain = NEW BigMoneyBrain("").
    END METHOD.

    /* Plays the first card of the hand and gives the brain's answer to what it asks. */
    METHOD PRIVATE CHARACTER AnswerAfter(INPUT pcHand AS CHARACTER):
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, pcHand).
        Turn:PlayAction(mWorld, 1).
        RETURN mBrain:Answer(mWorld).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AThroneRoomDoublesTheStrongestAction():
        Assert:Equals("2", AnswerAfter("ThroneRoom,Village,Witch,Gold")).
    END METHOD.

    /* not the dearest: two Smithies beat two Mines */
    @Test.
    METHOD PUBLIC VOID AThroneRoomPrefersCardsToPrice():
        Assert:Equals("2", AnswerAfter("ThroneRoom,Mine,Smithy")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AMineUpgradesASilverBeforeACopperAndLeavesAGold():
        Assert:Equals("2", AnswerAfter("Mine,Copper,Silver")).
        Turn:Choose(mWorld, "2").
        Assert:Equals(STRING(DominionScene:Card("Gold")), mBrain:Answer(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AChapelTakesTheClutter():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold,Gold,Gold").
        Assert:Equals("1,2,4", AnswerAfter("Chapel,Curse,Estate,Gold,Copper")).
    END METHOD.

    /* the 5 coins in hand can still buy something good, so they stay */
    @Test.
    METHOD PUBLIC VOID AChapelKeepsFiveCoinsInHand():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold,Gold,Gold").
        Assert:Equals("", AnswerAfter("Chapel,Copper,Copper,Silver,Copper")).
        Assert:Equals("", mBrain:ChapelPicks(mWorld, 1, 4)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AChapelTakesThreeCoppersAndAnEstate():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold,Gold,Gold").
        Assert:Equals("4,1,2,3", AnswerAfter("Chapel,Copper,Copper,Copper,Estate")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ASpyKeepsItsOwnGoodCardAndBinsTheirs():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Gold,Copper").
        DominionScene:Fill(mWorld:PlayerAt(2):Deck, "Gold").
        Assert:Equals("2", AnswerAfter("Spy")).
        Turn:Choose(mWorld, "2").
        Assert:Equals("1", mBrain:Answer(mWorld)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AThiefTakesTheBetterTreasure():
        DominionScene:Fill(mWorld:PlayerAt(2):Deck, "Copper,Gold").
        /* the Gold is on top, so it is shown first */
        Assert:Equals("1", AnswerAfter("Thief")).
        Turn:Choose(mWorld, "1").
        Assert:Equals("1", mBrain:Answer(mWorld)).
    END METHOD.

    /* Four skilled players, each game in a kingdom of ten later and first cards, played to the end: no answer or play may be refused. */
    @Test.
    METHOD PUBLIC VOID WholeGamesWithTheNewCardsReachTheEnd():
        PlayThrough("Gardens,Feast,ThroneRoom,Witch,Library,Bureaucrat,Thief,Spy,Mine,Moneylender", 100).
        PlayThrough("Festival,Laboratory,Chapel,Adventurer,ThroneRoom,Witch,Moat,Thief,Spy,Library", 0).
        PlayThrough("Chapel,Feast,ThroneRoom,Bureaucrat,Gardens,Mine,Moat,Militia,Remodel,Workshop", 40).
    END METHOD.

    METHOD PRIVATE VOID PlayThrough(INPUT pcKingdom AS CHARACTER, INPUT piSkill AS INTEGER):
        VAR INTEGER seat.
        VAR INTEGER moves.
        VAR INTEGER pickedAt.
        VAR INTEGER card.
        VAR DominionWorld world.
        VAR SkilledBrain brain.
        VAR SeededRandom dice = NEW SeededRandom(7 + piSkill).
        world = NEW DominionWorld(dice).
        DO seat = 1 TO 4:
            world:AddPlayer("P" + STRING(seat)).
        END.
        brain = NEW SkilledBrain(piSkill, dice).
        DominionSetup:Start(world, pcKingdom).
        DO WHILE NOT world:GameOver AND moves < 6000:
            moves = moves + 1.
            IF VALID-OBJECT(world:Pending) THEN Turn:Choose(world, brain:Answer(world)).
            ELSE IF world:Phase = TurnPhase:Acting THEN
            DO:
                pickedAt = brain:ChooseAction(world).
                IF pickedAt > 0 THEN Turn:PlayAction(world, pickedAt).
                ELSE Turn:EndActions(world).
            END.
            ELSE
            DO:
                Turn:PlayAllTreasures(world).
                card = (IF world:Buys > 0 THEN brain:ChooseBuy(world) ELSE ?).
                IF card = ? THEN Turn:EndTurn(world).
                ELSE Turn:Buy(world, card).
            END.
        END.
        Assert:IsTrue(world:GameOver, pcKingdom).
        Assert:Equals(0, world:Aside:Total).
        Assert:Equals(0, world:Replays:Total).
    END METHOD.

END CLASS.
