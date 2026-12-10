/* The sound of Dominion: a file for every cue, each thing that happens heard once and in time with its animation, and the switch. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionSoundTests:

    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionCues mCues.

    @Setup.
    METHOD PUBLIC VOID DealAGame():
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mUi = NEW DominionUi().
        mUi:Choices:Apply(mGame, mUi, "Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,Witch").
        mGame:World:ActiveSeat = 1.
        mGame:World:Phase = TurnPhase:Acting.
        mGame:World:Actions = 1.
        mCues = NEW DominionCues(mUi).
        /* the opening deal is heard and done with */
        HearAll().
    END METHOD.

    @TearDown.
    METHOD PUBLIC VOID EndTheGame():
        IF VALID-OBJECT(mGame) THEN mGame:Dispose().
    END METHOD.

    /* The names of the cues of one poll, with "Rising." before one from Rising Sun's set. */
    METHOD PRIVATE CHARACTER Heard():
        VAR CHARACTER numbers = mCues:Poll(mGame).
        VAR CHARACTER names.
        VAR INTEGER i.
        VAR INTEGER number.
        VAR CHARACTER prefix.
        DO i = 1 TO NUM-ENTRIES(numbers):
            number = INTEGER(ENTRY(i, numbers)).
            prefix = "".
            IF number > DominionSounds:RisingOffset() THEN
                ASSIGN prefix = "Rising."
                       number = number - DominionSounds:RisingOffset().
            names = names + (IF i = 1 THEN "" ELSE ",") + prefix + STRING(DominionCue:GetEnum(number)).
        END.
        RETURN names.
    END METHOD.

    /* Everything due in the next three seconds, in the order it comes. The computer players are held still. */
    METHOD PRIVATE CHARACTER HearAll():
        VAR CHARACTER soFar.
        VAR CHARACTER latest.
        VAR INTEGER i.
        mGame:Held = TRUE.
        DO i = 0 TO 100:
            latest = Heard().
            IF LENGTH(latest) > 0 THEN soFar = soFar + (IF LENGTH(soFar) = 0 THEN "" ELSE ",") + latest.
            mGame:Tick(30).
        END.
        RETURN soFar.
    END METHOD.

    METHOD PRIVATE VOID Happened(INPUT poDeed AS DominionDeed, INPUT piSeat AS INTEGER, INPUT poCard AS CardKind):
        mGame:World:Events:Add(poDeed, piSeat, INTEGER(poCard), 1).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryCueHasASoundAndTheBankFills():
        VAR SoundBank bank = NEW SoundBank().
        DominionSounds:Fill(bank).
        /* the classic set, then Rising Sun's, which has the moments of its own as well */
        Assert:Equals(INTEGER(DominionCue:Lose) + INTEGER(DominionCue:ShadowPlay), bank:Count).
        Assert:Equals(44100, bank:SampleRate).
        Assert:Equals(16, bank:SampleBits).
        FINALLY:
            bank:Dispose().
        END FINALLY.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID RisingSunIsHeardFromItsOwnSet():
        mUi:Choices:ChooseVariant(DominionVariant:RisingSun, NEW ScriptedRandom("0")).
        Happened(DominionDeed:Played, 1, CardKind:Smithy).
        Assert:Equals("Rising.CardPlayA", HearAll()).
        Happened(DominionDeed:Played, 1, CardKind:Ninja).
        Assert:Equals("Rising.Attack", HearAll()).
        Happened(DominionDeed:Played, 1, CardKind:Fishmonger).
        Assert:Equals("Rising.ShadowPlay", HearAll()).
        mUi:Click().
        Assert:Equals("Rising.Click", Heard()).
    END METHOD.

    /* The Sun, the Prophecy, Debt, Events and the Divine Wind. The last Sun is only heard as the Prophecy waking. */
    @Test.
    METHOD PUBLIC VOID TheMomentsOfRisingSunAreHeard():
        mGame:World:Events:Add(DominionDeed:SunTaken, 1, 0, 3).
        Assert:Equals("Rising.SunTaken", HearAll()).
        mGame:World:Events:Add(DominionDeed:SunTaken, 1, 0, 0).
        mGame:World:Events:Add(DominionDeed:ProphecyWoke, 1, 0, 0).
        Assert:Equals("Rising.ProphecyWakes", HearAll()).
        mGame:World:Events:Add(DominionDeed:KingdomSwept, 1, 0, 0).
        Assert:Equals("Rising.DivineWind", HearAll()).
        mGame:World:Events:Add(DominionDeed:EventBought, 1, 0, 0).
        mGame:World:Events:Add(DominionDeed:DebtTaken, 1, 0, 4).
        Assert:Equals("Rising.EventBought,Rising.DebtTaken", HearAll()).
        mGame:World:Events:Add(DominionDeed:DebtPaid, 1, 0, 4).
        Assert:Equals("Rising.DebtPaid", HearAll()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheRulesRecordSunsAndDebt():
        VAR DominionWorld world = mGame:World.
        VAR DominionEvents events = world:Events.
        VAR INTEGER before.
        world:UseProphecy(ProphecyKind:DivineWind, 2).
        before = events:Latest.
        Prophecies:TakeSun(world).
        Assert:IsTrue(events:DeedOf(before + 1) = DominionDeed:SunTaken).
        Assert:Equals(1, events:PlaceOf(before + 1)).
        before = events:Latest.
        Prophecies:TakeSun(world).
        Assert:IsTrue(events:DeedOf(before + 2) = DominionDeed:ProphecyWoke).
        Assert:IsTrue(events:DeedOf(events:Latest) = DominionDeed:KingdomSwept).
        before = events:Latest.
        world:TakeDebt(1, 3).
        Assert:IsTrue(events:DeedOf(before + 1) = DominionDeed:DebtTaken).
        world:Coins = 2.
        before = events:Latest.
        Turn:PayDebt(world).
        Assert:IsTrue(events:DeedOf(before + 1) = DominionDeed:DebtPaid).
        Assert:Equals(2, events:PlaceOf(before + 1)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NothingNewIsSilent():
        Assert:Equals("", Heard()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheOpeningDealIsHeard():
        VAR DominionCues fresh = NEW DominionCues(mUi).
        Assert:IsTrue(LENGTH(fresh:Poll(mGame)) > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CardsPlayedHaveTheirOwnSounds():
        Happened(DominionDeed:Played, 1, CardKind:Smithy).
        Assert:Equals("CardPlayA", Heard()).
        Happened(DominionDeed:Played, 1, CardKind:Village).
        Assert:Equals("CardPlayB", HearAll()).
        Happened(DominionDeed:Played, 1, CardKind:Militia).
        Assert:Equals("Attack", HearAll()).
        Happened(DominionDeed:Played, 1, CardKind:Copper).
        Happened(DominionDeed:Played, 1, CardKind:Copper).
        Happened(DominionDeed:Played, 1, CardKind:Silver).
        Assert:Equals("CoinA,CoinB,CoinA", HearAll()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ABuyAGainAndACurseDiffer():
        Happened(DominionDeed:Gained, 1, CardKind:Silver).
        Happened(DominionDeed:Bought, 1, CardKind:Silver).
        Assert:Equals("Buy", HearAll()).
        Happened(DominionDeed:Gained, 1, CardKind:Silver).
        Assert:Equals("Gain", HearAll()).
        Happened(DominionDeed:Gained, 2, CardKind:Curse).
        Assert:Equals("Curse", HearAll()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheNewHandFollowsTheDiscardOneCardAtATime():
        VAR INTEGER i.
        Happened(DominionDeed:Discarded, 1, CardKind:Copper).
        DO i = 1 TO 5:
            Happened(DominionDeed:Drew, 1, CardKind:Copper).
        END.
        Assert:Equals("Discard", Heard()).
        /* the variations go on from the five of the opening deal */
        Assert:Equals("DrawC,DrawA,DrawB,DrawC,DrawA", HearAll()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ComputersDrawAndShuffleUnheard():
        Happened(DominionDeed:Drew, 2, CardKind:Copper).
        Happened(DominionDeed:Shuffled, 2, CardKind:Copper).
        Happened(DominionDeed:TurnBegan, 2, CardKind:Copper).
        Assert:Equals("", HearAll()).
        Happened(DominionDeed:Shuffled, 1, CardKind:Copper).
        Happened(DominionDeed:TurnBegan, 1, CardKind:Copper).
        Assert:Equals("Shuffle,YourTurn", HearAll()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TrashMoatAndAnEmptyPileAreHeard():
        Happened(DominionDeed:Trashed, 1, CardKind:Copper).
        Happened(DominionDeed:Blocked, 2, CardKind:Moat).
        Happened(DominionDeed:PileRanOut, 1, CardKind:Village).
        Assert:Equals("Trash,Blocked,PileOut", HearAll()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARefusalAndAClickAreHeard():
        mUi:Say("NO", 2000).
        Assert:Equals(1, mUi:Hints).
        Assert:Equals("Refused", Heard()).
        mUi:Click().
        Assert:Equals(1, mUi:Clicks).
        Assert:Equals("Click", Heard()).
    END METHOD.

    /* two computer players to the end, listening all the way */
    @Test.
    METHOD PUBLIC VOID AWholeGameCanBeListenedTo():
        VAR DominionGame played = NEW DominionGame(NEW SeededRandom(5)).
        VAR DominionCues listening = NEW DominionCues(mUi).
        VAR INTEGER ticks.
        VAR INTEGER heardSounds.
        played:AddPlayer("Ann", NEW SkilledBrain(90, played:World:Dice)).
        played:AddPlayer("Ben", NEW SkilledBrain(90, played:World:Dice)).
        played:PaceMs = 30.
        played:Begin("Cellar,Moat,Village,Militia,Workshop,Smithy,Witch,Remodel,Market,Chapel").
        DO ticks = 1 TO 6000 WHILE NOT played:World:GameOver:
            played:Tick(30).
            heardSounds = heardSounds + NUM-ENTRIES(listening:Poll(played)).
        END.
        Assert:IsTrue(played:World:GameOver).
        Assert:IsTrue(heardSounds > 50).
        FINALLY:
            played:Dispose().
        END FINALLY.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheEndIsHeardOnce():
        mGame:World:GameOver = TRUE.
        Assert:IsTrue(LOOKUP(HearAll(), "Win,Lose") > 0).
        Assert:Equals("", HearAll()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EachCueIsItsOwnGroup():
        Assert:Equals(INTEGER(DominionCue:Buy), mCues:GroupOf(INTEGER(DominionCue:Buy))).
    END METHOD.

    /* The rules record what the sounds need. */
    @Test.
    METHOD PUBLIC VOID BuyingAndEndingATurnAreRecorded():
        VAR DominionEvents events = mGame:World:Events.
        VAR INTEGER before.
        mGame:World:Buys = 1.
        mGame:World:Coins = 3.
        before = events:Latest.
        Turn:Buy(mGame:World, INTEGER(CardKind:Silver)).
        Assert:IsTrue(events:DeedOf(before + 1) = DominionDeed:Gained).
        Assert:IsTrue(events:DeedOf(before + 2) = DominionDeed:Bought).
        before = events:Latest.
        Turn:EndTurn(mGame:World).
        Assert:IsTrue(events:DeedOf(before + 1) = DominionDeed:Discarded).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheMKeysCommandSwitchesTheSound():
        VAR RecordingSoundPlayer player = NEW RecordingSoundPlayer().
        VAR ISettings settings = NEW MemorySettings().
        VAR DominionInput controls = NEW DominionInput(mGame, mUi, player, settings).
        VAR DominionBox box.
        Assert:Equals("Sound:M", controls:CommandNames).
        Assert:IsTrue(mUi:SoundOn).
        Assert:IsFalse(controls:HandleKey("M")).
        controls:Perform("Sound").
        Assert:IsTrue(player:Muted).
        Assert:IsFalse(mUi:SoundOn).
        Assert:IsFalse(settings:GetLogical("sound.on", TRUE)).
        Assert:Equals("Sound off", controls:TakeNotice()).
        /* and the button of the pause menu does the same */
        mUi:Mode = DominionMode:Paused.
        box = DominionPages:ButtonBox(DominionMode:Paused, DominionButton:Sound).
        controls:PrimaryAction(box:X + 2, box:Y + 2).
        Assert:IsFalse(player:Muted).
        Assert:IsTrue(mUi:SoundOn).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheTableHasASoundButtonToo():
        VAR RecordingSoundPlayer player = NEW RecordingSoundPlayer().
        VAR DominionInput controls = NEW DominionInput(mGame, mUi, player, NEW MemorySettings()).
        VAR INTEGER x = DominionLayout:SideButtonX() + 2.
        VAR INTEGER y = DominionLayout:SoundButtonY() + 2.
        mUi:Mode = DominionMode:Table.
        controls:PrimaryAction(x, y).
        Assert:IsTrue(player:Muted).
        Assert:IsFalse(mUi:SoundOn).
        controls:PrimaryAction(x, y).
        Assert:IsFalse(player:Muted).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithNoSoundDeviceThereIsNoSwitch():
        VAR DominionInput controls = NEW DominionInput(mGame, mUi).
        VAR INTEGER found.
        VAR DominionBox box = DominionPages:ButtonBox(DominionMode:Paused, DominionButton:Sound).
        Assert:Equals("", controls:CommandNames).
        Assert:IsTrue(mUi:SoundOn = ?).
        mUi:Mode = DominionMode:Paused.
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, box:X + 2, box:Y + 2, OUTPUT found) = DominionTarget:Nothing).
        mUi:Mode = DominionMode:Table.
        Assert:IsTrue(DominionHits:TargetAt(mGame, mUi, DominionLayout:SideButtonX() + 2, DominionLayout:SoundButtonY() + 2, OUTPUT found) = DominionTarget:Nothing).
    END METHOD.

END CLASS.
