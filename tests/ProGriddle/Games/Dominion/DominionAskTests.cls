/* What each question asks of the screen: which dialog opens, where its buttons are, what they say and when they may be used. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionAskTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.

    @Setup.
    METHOD PUBLIC VOID BuildGame():
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mGame:AddPlayer("You", ?).
        mGame:AddPlayer("Bot", NEW BigMoneyBrain("")).
        mGame:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
        DominionScene:Fill(mGame:World:PlayerAt(1):Hand, "Estate,Copper,Silver,Village,Gold").
        mUi = NEW DominionUi().
    END METHOD.

    METHOD PRIVATE VOID Ask(INPUT poKind AS ChoiceKind, INPUT piSeat AS INTEGER, INPUT poSource AS CardKind, INPUT piMin AS INTEGER, INPUT piMax AS INTEGER):
        mGame:World:ClearAsk().
        mGame:World:Ask(poKind, piSeat, INTEGER(poSource), 1, piMin, piMax, 4, "x").
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheDialogFollowsTheKindOfQuestionAndOnlyAHumanGetsOne():
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:NoDialog).
        Ask(ChoiceKind:PickFromHand, 1, CardKind:Cellar, 0, 5).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:FromHand).
        Ask(ChoiceKind:PickFromSupply, 1, CardKind:Workshop, 1, 1).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:FromSupply).
        Ask(ChoiceKind:PickOption, 1, CardKind:Moat, 1, 1).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:React).
        Ask(ChoiceKind:PickOption, 1, CardKind:Village, 1, 1).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:Option).
        Ask(ChoiceKind:PickFromHand, 2, CardKind:Militia, 1, 1).
        Assert:IsTrue(DominionAsk:DialogOf(mGame) = DominionDialog:NoDialog).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ACellarLetsYouDiscardAnyNumberOrNone():
        Ask(ChoiceKind:PickFromHand, 1, CardKind:Cellar, 0, 5).
        Assert:Equals("DISCARD 0, DRAW 0", DominionAsk:ConfirmLabel(mGame, mUi)).
        Assert:Equals("NONE", DominionAsk:SkipLabel(mGame)).
        mUi:Picks = "1,2".
        Assert:Equals("DISCARD 2, DRAW 2", DominionAsk:ConfirmLabel(mGame, mUi)).
        Assert:IsTrue(DominionAsk:ConfirmEnabled(mGame, mUi)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ADiscardOfAnExactNumberWaitsForItAndSaysHowManyMore():
        Ask(ChoiceKind:PickFromHand, 1, CardKind:Militia, 2, 2).
        mUi:Picks = "1".
        Assert:IsFalse(DominionAsk:ConfirmEnabled(mGame, mUi)).
        Assert:Equals("PICK 1 MORE", DominionAsk:MoreWanted(mGame, mUi)).
        Assert:Equals("", DominionAsk:SkipLabel(mGame)).
        mUi:Picks = "1,2".
        Assert:IsTrue(DominionAsk:ConfirmEnabled(mGame, mUi)).
        Assert:Equals("DISCARD 2", DominionAsk:ConfirmLabel(mGame, mUi)).
        Assert:Equals("", DominionAsk:MoreWanted(mGame, mUi)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARemodelNamesTheCardItWillTrash():
        Ask(ChoiceKind:PickFromHand, 1, CardKind:Remodel, 1, 1).
        Assert:Equals("TRASH A CARD", DominionAsk:ConfirmLabel(mGame, mUi)).
        mUi:Picks = "3".
        Assert:Equals("TRASH SILVER", DominionAsk:ConfirmLabel(mGame, mUi)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ChangeAndRiceBrokerSayThatTheyTrash():
        Ask(ChoiceKind:PickFromHand, 1, CardKind:Change, 1, 1).
        Assert:Equals("TRASH A CARD", DominionAsk:ConfirmLabel(mGame, mUi)).
        Ask(ChoiceKind:PickFromHand, 1, CardKind:RiceBroker, 1, 1).
        mUi:Picks = "3".
        Assert:Equals("TRASH SILVER", DominionAsk:ConfirmLabel(mGame, mUi)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AReactionIsShowOrNo():
        Ask(ChoiceKind:PickOption, 1, CardKind:Moat, 1, 1).
        Assert:Equals("SHOW MOAT", DominionAsk:ConfirmLabel(mGame, mUi)).
        Assert:Equals("NO", DominionAsk:SkipLabel(mGame)).
        Assert:IsTrue(DominionAsk:ConfirmEnabled(mGame, mUi)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ButtonBoxesHoldTheirOwnPixelsAndADialogWithoutAButtonHasNone():
        VAR DominionBox box = DominionAsk:ButtonBox(DominionDialog:FromHand, DominionButton:Confirm).
        Assert:Equals(296, box:X).
        Assert:Equals(336, box:Y).
        Assert:Equals(160, box:Wide).
        Assert:Equals(24, box:High).
        Assert:IsTrue(box:Holds(296, 336)).
        Assert:IsTrue(box:Holds(455, 359)).
        Assert:IsFalse(box:Holds(456, 336)).
        Assert:IsFalse(box:Holds(296, 360)).
        Assert:IsFalse(VALID-OBJECT(DominionAsk:ButtonBox(DominionDialog:React, DominionButton:Undo))).
        Assert:IsFalse(VALID-OBJECT(DominionAsk:ButtonBox(DominionDialog:FromSupply, DominionButton:Confirm))).
    END METHOD.

END CLASS.
