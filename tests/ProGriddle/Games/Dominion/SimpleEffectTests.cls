/* The action cards that ask nothing: Village, Woodcutter, Smithy, Market and Council Room, and Moat's draw. Each has an effect class, and each Answer refuses because it is never asked. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SimpleEffectTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(3).
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Copper,Copper,Copper,Copper,Copper,Silver,Gold").
        DominionScene:Fill(mWorld:PlayerAt(2):Deck, "Copper,Copper").
        DominionScene:Fill(mWorld:PlayerAt(3):Deck, "Copper,Copper").
    END METHOD.

    METHOD PRIVATE VOID PlayOne(INPUT pcCard AS CHARACTER):
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, pcCard).
        Turn:PlayAction(mWorld, 1).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID VillageDrawsACardAndGivesTwoActions():
        PlayOne("Village").
        Assert:Equals(1, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(2, mWorld:Actions).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WoodcutterGivesABuyAndTwoCoins():
        PlayOne("Woodcutter").
        Assert:Equals(2, mWorld:Buys).
        Assert:Equals(2, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID SmithyDrawsThreeCards():
        PlayOne("Smithy").
        Assert:Equals(3, mWorld:PlayerAt(1):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MoatDrawsTwoCards():
        PlayOne("Moat").
        Assert:Equals(2, mWorld:PlayerAt(1):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MarketGivesACardAnActionABuyAndACoin():
        PlayOne("Market").
        Assert:Equals(1, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(1, mWorld:Actions).
        Assert:Equals(2, mWorld:Buys).
        Assert:Equals(1, mWorld:Coins).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CouncilRoomDrawsFourGivesABuyAndEveryOtherPlayerDrawsOne():
        PlayOne("CouncilRoom").
        Assert:Equals(4, mWorld:PlayerAt(1):Hand:Total).
        Assert:Equals(2, mWorld:Buys).
        Assert:Equals(1, mWorld:PlayerAt(2):Hand:Total).
        Assert:Equals(1, mWorld:PlayerAt(3):Hand:Total).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACardThatAsksNothingRefusesAnAnswer():
        VAR LOGICAL refused.
        VAR PendingChoice q = NEW PendingChoice(ChoiceKind:PickOption, 1, INTEGER(CardKind:Smithy), 1, 1, 1, 2, "x").
        DO ON ERROR UNDO, THROW:
            NEW SmithyEffect():Answer(mWorld, q, "1").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        refused = FALSE.
        DO ON ERROR UNDO, THROW:
            NEW VillageEffect():Answer(mWorld, q, "1").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        refused = FALSE.
        DO ON ERROR UNDO, THROW:
            NEW WoodcutterEffect():Answer(mWorld, q, "1").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        refused = FALSE.
        DO ON ERROR UNDO, THROW:
            NEW MarketEffect():Answer(mWorld, q, "1").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
        refused = FALSE.
        DO ON ERROR UNDO, THROW:
            NEW CouncilRoomEffect():Answer(mWorld, q, "1").
            CATCH e AS GridException:
                refused = TRUE.
            END CATCH.
        END.
        Assert:IsTrue(refused).
    END METHOD.

END CLASS.
