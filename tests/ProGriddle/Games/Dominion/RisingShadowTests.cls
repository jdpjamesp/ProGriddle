/* The Shadow cards, which go to the bottom of a shuffled deck and can be played from it, and Snake Witch. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingShadowTests:

    VAR PRIVATE DominionWorld mWorld.
    VAR PRIVATE DominionPlayer mWho.
    VAR PRIVATE DominionPlayer mOther.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        VAR INTEGER card.
        mWorld = DominionScene:Table(2).
        DO card = INTEGER(CardKind:Alley) TO INTEGER(CardKind:SnakeWitch):
            mWorld:AddPile(card, 10).
        END.
        mWho = mWorld:PlayerAt(1).
        mOther = mWorld:PlayerAt(2).
        DominionScene:Fill(mWho:Deck, "Copper,Copper,Copper,Copper,Copper,Copper,Copper,Copper").
    END METHOD.

    METHOD PRIVATE VOID PlayFirst(INPUT pcHand AS CHARACTER):
        DominionScene:Fill(mWho:Hand, pcHand).
        Turn:PlayAction(mWorld, 1).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AShuffleLeavesTheShadowCardsAtTheBottom():
        VAR INTEGER i.
        mWho:Deck:RemoveAll().
        DominionScene:Fill(mWho:Discard, "Copper,Alley,Estate,Copper,Ninja,Copper,Silver").
        Assert:IsTrue(mWorld:RefillDeck(1)).
        DO i = 1 TO 2:
            Assert:IsTrue(CardInfo:IsShadow(mWho:Deck:CardAt(i))).
        END.
        DO i = 3 TO 7:
            Assert:IsFalse(CardInfo:IsShadow(mWho:Deck:CardAt(i))).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheShadowCardsInTheDeckFollowTheHandInWhatCanBeReached():
        DominionScene:Fill(mWho:Deck, "Ninja,Copper,Fishmonger").
        DominionScene:Fill(mWho:Hand, "Estate,Copper").
        Assert:Equals(2, mWorld:ShadowsInDeck(1)).
        Assert:Equals(4, mWorld:ReachTotal(1)).
        Assert:Equals(INTEGER(CardKind:Estate), mWorld:CardInReach(1, 1)).
        Assert:Equals(INTEGER(CardKind:Fishmonger), mWorld:CardInReach(1, 3)).
        Assert:Equals(INTEGER(CardKind:Ninja), mWorld:CardInReach(1, 4)).
        Assert:Equals(INTEGER(CardKind:Ninja), mWorld:TakeInReach(1, 4)).
        Assert:Equals(2, mWho:Deck:Total).
        Assert:Equals(INTEGER(CardKind:Estate), mWorld:TakeInReach(1, 1)).
        Assert:Equals(1, mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AShadowCardIsPlayedFromTheDeckLikeAnyAction():
        DominionScene:Fill(mWho:Deck, "Fishmonger,Copper").
        DominionScene:Fill(mWho:Hand, "Estate").
        mWorld:Actions = 1.
        Assert:IsTrue(Turn:HasActionToPlay(mWorld)).
        Turn:PlayAction(mWorld, 2).
        Assert:Equals(1, mWho:Played:CountOf(INTEGER(CardKind:Fishmonger))).
        Assert:Equals(1, mWho:Deck:Total).
        Assert:Equals(1, mWorld:Coins).
        Assert:Equals(2, mWorld:Buys).
        Assert:Equals(0, mWorld:Actions).
        Assert:IsTrue(mWorld:Phase = TurnPhase:Buying).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AlleyDrawsGivesAnActionAndDiscardsFromTheHandOnly():
        VAR LOGICAL refused.
        DominionScene:Fill(mWho:Deck, "Ninja,Copper").
        PlayFirst("Alley,Estate").
        Assert:Equals(2, mWho:Hand:Total).
        Assert:Equals(1, mWorld:Actions).
        DO ON ERROR UNDO, THROW:
            Turn:Choose(mWorld, "3").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        Turn:Choose(mWorld, "1").
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Estate))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RoninDrawsUpToSeven():
        PlayFirst("Ronin,Estate,Estate").
        Assert:Equals(DominionRules:RoninHand(), mWho:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACardReturnedToItsPileCanBeBoughtAgain():
        mWorld:ReturnToPile(INTEGER(CardKind:Ronin)).
        Assert:Equals(11, mWorld:PileCount(INTEGER(CardKind:Ronin))).
        Assert:IsTrue(CardPainter:TypeIcon("SHADOW") = DominionSprite:IconScroll).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TanukiTradesACardForOneCostingUpToTwoMore():
        PlayFirst("Tanuki,Estate").
        Turn:Choose(mWorld, "1").
        Assert:Equals(4, mWorld:Pending:Allowance).
        Assert:Equals(INTEGER(CardKind:Tanuki), mWorld:Pending:Source).
        Turn:Choose(mWorld, STRING(INTEGER(CardKind:Alley))).
        Assert:Equals(1, mWho:Discard:CountOf(INTEGER(CardKind:Alley))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NinjaDrawsAndMakesTheOthersDiscardToThree():
        DominionScene:Fill(mOther:Hand, "Copper,Copper,Copper,Estate,Estate").
        PlayFirst("Ninja").
        Assert:Equals(1, mWho:Hand:Total).
        Assert:Equals(2, mWorld:Pending:Seat).
        Turn:Choose(mWorld, "4,5").
        Assert:Equals(3, mOther:Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SnakeWitchWithNoTwoAlikeMayReturnItselfToCurseTheOthers():
        DominionScene:Fill(mOther:Hand, "Copper").
        PlayFirst("SnakeWitch,Estate").
        Assert:Equals(INTEGER(CardKind:SnakeWitch), mWorld:Pending:Source).
        Turn:Choose(mWorld, "1").
        Assert:Equals(0, mWho:Played:CountOf(INTEGER(CardKind:SnakeWitch))).
        Assert:Equals(11, mWorld:PileCount(INTEGER(CardKind:SnakeWitch))).
        Assert:Equals(1, mOther:Discard:CountOf(INTEGER(CardKind:Curse))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SnakeWitchKeptStaysInPlayAndCursesNobody():
        PlayFirst("SnakeWitch,Estate").
        Turn:Choose(mWorld, "2").
        Assert:Equals(1, mWho:Played:CountOf(INTEGER(CardKind:SnakeWitch))).
        Assert:Equals(0, mOther:Discard:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SnakeWitchWithTwoAlikeAsksNothing():
        DominionScene:Fill(mWho:Deck, "Estate").
        PlayFirst("SnakeWitch,Estate").
        Assert:IsFalse(VALID-OBJECT(mWorld:Pending)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ThroneRoomCanPlayAShadowCardFromTheDeckTwice():
        DominionScene:Fill(mWho:Deck, "Fishmonger,Copper").
        PlayFirst("ThroneRoom").
        Assert:IsTrue(mWorld:Pending:FromDeckToo).
        Turn:Choose(mWorld, "1").
        Assert:Equals(2, mWorld:Coins).
        Assert:Equals(1, mWho:Played:CountOf(INTEGER(CardKind:Fishmonger))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheShadowCardsSayWhatTheyAre():
        Assert:IsTrue(CardInfo:IsShadow(INTEGER(CardKind:Tanuki))).
        Assert:IsFalse(CardInfo:IsShadow(INTEGER(CardKind:SnakeWitch))).
        Assert:Equals("ACTION,ATTACK,SHADOW", CardInfo:TypeNames(INTEGER(CardKind:Ninja))).
        Assert:Equals("SHADOW", CardInfo:FrameWord(INTEGER(CardKind:Alley))).
        Assert:Equals("ATTACK", CardInfo:FrameWord(INTEGER(CardKind:SnakeWitch))).
        Assert:Equals("Snake Witch", CardInfo:Title(INTEGER(CardKind:SnakeWitch))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AClickOnAShadowCardInTheDeckPlaysIt():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(3)).
        VAR DominionUi ui = NEW DominionUi().
        VAR DominionInput clicks = NEW DominionInput(game, ui).
        VAR DominionWorld world.
        ui:Choices:Animation = DominionAnimation:Off.
        ui:Choices:Apply(game, ui, "Alley,Fishmonger,Ninja,Ronin,Tanuki,SnakeWitch,Litter,Rice,Artist,Change").
        world = game:World.
        world:ActiveSeat = 1.
        world:Phase = TurnPhase:Acting.
        world:Actions = 1.
        DominionScene:Fill(world:PlayerAt(1):Hand, "Estate,Copper").
        DominionScene:Fill(world:PlayerAt(1):Deck, "Fishmonger,Copper").
        ui:Follow(game).
        clicks:PrimaryAction(DominionLayout:HandCardX(3, 3) + 3, DominionLayout:HandY() + 20).
        Assert:Equals(1, world:PlayerAt(1):Played:CountOf(INTEGER(CardKind:Fishmonger))).
        game:Dispose().
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheComputersPlayAWholeGameWithShadowCards():
        VAR DominionGame game = NEW DominionGame(NEW SeededRandom(11)).
        VAR INTEGER moves.
        VAR INTEGER seat.
        VAR INTEGER shadows.
        game:AddPlayer("P1", NEW SkilledBrain(90, game:World:Dice)).
        game:AddPlayer("P2", NEW SkilledBrain(55, game:World:Dice)).
        game:Begin("Alley,Fishmonger,Ninja,Ronin,Tanuki,SnakeWitch,Litter,Rice,Artist,Change").
        DO WHILE game:Step() AND moves < 6000:
            moves = moves + 1.
        END.
        Assert:IsTrue(game:IsOver).
        DO seat = 1 TO 2:
            shadows = shadows + game:World:PlayerAt(seat):OwnedCount(INTEGER(CardKind:Alley))
                      + game:World:PlayerAt(seat):OwnedCount(INTEGER(CardKind:Ronin))
                      + game:World:PlayerAt(seat):OwnedCount(INTEGER(CardKind:Ninja)).
        END.
        Assert:IsTrue(shadows > 0).
        game:Dispose().
    END METHOD.

END CLASS.
