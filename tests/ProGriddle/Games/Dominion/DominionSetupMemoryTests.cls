/* The setup screen remembers its choices in the settings, and the human can type a name there. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionSetupMemoryTests:

    VAR PRIVATE ISettings mSettings.
    VAR PRIVATE DominionGame mGame.
    VAR PRIVATE DominionUi mUi.
    VAR PRIVATE DominionInput mInput.

    @Setup.
    METHOD PUBLIC VOID BuildSetupScreen():
        mSettings = NEW MemorySettings().
        mGame = NEW DominionGame(NEW ScriptedRandom("0")).
        mUi = NEW DominionUi().
        mUi:Choices:UseSettings(mSettings).
        mUi:Mode = DominionMode:Setup.
        mInput = NEW DominionInput(mGame, mUi).
    END METHOD.

    /* The choices as a later run of the game would find them. */
    METHOD PRIVATE DominionChoices Later():
        VAR DominionChoices found = NEW DominionChoices().
        found:UseSettings(mSettings).
        RETURN found.
    END METHOD.

    METHOD PRIVATE VOID ClickName():
        VAR DominionBox box = DominionPages:NameBox().
        mInput:PrimaryAction(box:X + 2, box:Y + 2).
    END METHOD.

    /* Types the keys of a comma list, as the window names them. */
    METHOD PRIVATE VOID Press(INPUT pcKeys AS CHARACTER):
        VAR INTEGER i.
        DO i = 1 TO NUM-ENTRIES(pcKeys):
            Assert:IsTrue(mInput:HandleKey(ENTRY(i, pcKeys))).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NothingSavedGivesTheUsualChoices():
        VAR DominionChoices found = Later().
        Assert:Equals(1, found:Opponents).
        Assert:IsTrue(found:Pace = DominionPace:Normal).
        Assert:IsTrue(found:Animation = DominionAnimation:Full).
        Assert:IsTrue(found:Kingdom = DominionKingdom:FirstGame).
        Assert:IsTrue(found:LevelOf(2) = DominionLevel:Easy).
        Assert:Equals("You", found:PlayerName).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryChoiceIsFoundAgain():
        VAR DominionChoices found.
        mUi:Choices:Opponents = 3.
        mUi:Choices:SetLevel(2, DominionLevel:Hard).
        mUi:Choices:SetLevel(4, DominionLevel:Medium).
        mUi:Choices:Pace = DominionPace:Fast.
        mUi:Choices:Animation = DominionAnimation:Short.
        mUi:Choices:ChooseKingdom(DominionKingdom:HardTimes, ?).
        mUi:Choices:SetPlayerName("James").
        found = Later().
        Assert:Equals(3, found:Opponents).
        Assert:IsTrue(found:LevelOf(2) = DominionLevel:Hard).
        Assert:IsTrue(found:LevelOf(3) = DominionLevel:Medium).
        Assert:IsTrue(found:LevelOf(4) = DominionLevel:Medium).
        Assert:IsTrue(found:Pace = DominionPace:Fast).
        Assert:IsTrue(found:Animation = DominionAnimation:Short).
        Assert:IsTrue(found:Kingdom = DominionKingdom:HardTimes).
        Assert:Equals("James", found:PlayerName).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ARandomKingdomComesBackWithTheSameTen():
        VAR CHARACTER drawn.
        mUi:Choices:ChooseKingdom(DominionKingdom:RandomTen, NEW SeededRandom(7)).
        drawn = mUi:Choices:KingdomList().
        Assert:IsTrue(Later():Kingdom = DominionKingdom:RandomTen).
        Assert:Equals(drawn, Later():KingdomList()).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID DamagedSettingsAreIgnored():
        VAR DominionChoices found.
        mSettings:SetInteger("dominion.setup.opponents", 9).
        mSettings:SetInteger("dominion.setup.level2", 0).
        mSettings:SetInteger("dominion.setup.pace", -1).
        mSettings:SetInteger("dominion.setup.animation", 7).
        mSettings:SetInteger("dominion.setup.kingdom", INTEGER(DominionKingdom:RandomTen)).
        mSettings:SetString("dominion.setup.drawn", "Cellar,Cellar,Nonsense").
        mSettings:SetString("dominion.name", "Radomir").
        found = Later().
        Assert:Equals(1, found:Opponents).
        Assert:IsTrue(found:LevelOf(2) = DominionLevel:Easy).
        Assert:IsTrue(found:Pace = DominionPace:Normal).
        Assert:IsTrue(found:Animation = DominionAnimation:Full).
        Assert:IsTrue(found:Kingdom = DominionKingdom:FirstGame).
        Assert:Equals("You", found:PlayerName).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANameThatWouldBeMistakenIsRefused():
        Assert:Equals("", mUi:Choices:NameRefusal("James")).
        Assert:Equals("", mUi:Choices:NameRefusal("Rad")).
        Assert:IsTrue(LENGTH(mUi:Choices:NameRefusal("radomir")) > 0).
        Assert:IsTrue(LENGTH(mUi:Choices:NameRefusal("Dominique 2")) > 0).
        Assert:IsTrue(LENGTH(mUi:Choices:NameRefusal("Valdomiro")) > 0).
        Assert:IsTrue(LENGTH(mUi:Choices:NameRefusal("You Know")) > 0).
        Assert:IsTrue(LENGTH(mUi:Choices:NameRefusal("Thirteen Long")) > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID AnEmptyNameMeansYou():
        mUi:Choices:SetPlayerName("James").
        mUi:Choices:SetPlayerName("   ").
        Assert:Equals("You", mUi:Choices:PlayerName).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANameIsTypedOnTheSetupScreen():
        ClickName().
        Assert:IsTrue(mUi:EditingName).
        /* letters that are also keys of the screen, such as D and H, go into the name */
        Press("D,H,Space,Space,J,O,Back,OemMinus,B,D2").
        Assert:Equals("Dh J-B2", mUi:NameDraft).
        Press("Return").
        Assert:IsFalse(mUi:EditingName).
        Assert:Equals("Dh J-B2", mUi:Choices:PlayerName).
        Assert:IsTrue(mUi:Mode = DominionMode:Setup).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ShiftGivesACapitalInTheMiddle():
        ClickName().
        Press("M,C").
        mInput:ShiftDown = TRUE.
        Press("ShiftKey,D").
        mInput:ShiftDown = FALSE.
        Assert:IsTrue(COMPARE(mUi:NameDraft, "=", "McD", "CASE-SENSITIVE")).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EscapeKeepsTheOldName():
        mUi:Choices:SetPlayerName("James").
        ClickName().
        Assert:Equals("James", mUi:NameDraft).
        Press("Back,Escape").
        Assert:IsFalse(mUi:EditingName).
        Assert:Equals("James", mUi:Choices:PlayerName).
        Assert:IsTrue(mUi:Mode = DominionMode:Setup).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ATakenNameStaysOpenAndSaysWhy():
        ClickName().
        Press("R,A,D,O,M,I,R,Return").
        Assert:IsTrue(mUi:EditingName).
        Assert:IsTrue(mUi:HasHint()).
        Assert:Equals("You", mUi:Choices:PlayerName).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ClickingElsewhereKeepsWhatWasTyped():
        VAR DominionBox box = DominionPages:PaceChip(3).
        ClickName().
        Press("A,N,N").
        mInput:PrimaryAction(box:X + 2, box:Y + 2).
        Assert:IsFalse(mUi:EditingName).
        Assert:Equals("Ann", mUi:Choices:PlayerName).
        Assert:IsTrue(mUi:Choices:Pace = DominionPace:Fast).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ANameStopsAtTwelveCharacters():
        ClickName().
        Press("A,B,C,D,E,F,G,H,I,J,K,L,M,N").
        Assert:Equals(12, DominionRules:NameLength()).
        Assert:Equals(DominionRules:NameLength(), LENGTH(mUi:NameDraft)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheGameSeatsTheTypedName():
        mUi:Choices:SetPlayerName("James").
        mUi:Choices:Apply(mGame, mUi, "").
        Assert:Equals("James", mGame:World:PlayerAt(1):PlayerName).
        mGame:Dispose().
    END METHOD.

END CLASS.
