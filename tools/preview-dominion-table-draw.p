/* The drawing half of preview-dominion-table.p: sets a table up for a scenario, paints it with DominionPainter and writes the canvas as a
   24 bit BMP. */
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

VAR CHARACTER scenario.
VAR CHARACTER bmpFile.
VAR INTEGER scale.
VAR DominionGame game.
VAR DominionUi ui.
VAR DominionPainter painter.
VAR DominionRecordingRenderer renderer.
VAR MEMPTR bmp.
VAR INTEGER wide.
VAR INTEGER high.
VAR INTEGER x.
VAR INTEGER y.
VAR INTEGER pos.
VAR INTEGER colour.
VAR INTEGER i.

PROCEDURE FillZone:
    DEFINE INPUT PARAMETER poZone AS CardZone NO-UNDO.
    DEFINE INPUT PARAMETER pcCards AS CHARACTER NO-UNDO.
    VAR INTEGER n.
    poZone:RemoveAll().
    IF LENGTH(pcCards) = 0 THEN RETURN.
    DO n = 1 TO NUM-ENTRIES(pcCards):
        poZone:AddCard(INTEGER(CardKind:GetEnum(ENTRY(n, pcCards)))).
    END.
END PROCEDURE.

scenario = (IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 1 AND ENTRY(1, SESSION:PARAMETER, "|") > "" THEN ENTRY(1, SESSION:PARAMETER, "|") ELSE "action").
bmpFile = (IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 2 THEN ENTRY(2, SESSION:PARAMETER, "|") ELSE "build/dominion-table.bmp").
scale = (IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 3 THEN INTEGER(ENTRY(3, SESSION:PARAMETER, "|")) ELSE 2).

DO ON ERROR UNDO, THROW:
    game = NEW DominionGame(NEW SeededRandom(7)).
    game:AddPlayer("You", ?).
    game:AddPlayer("Dominique", NEW BigMoneyBrain("Smithy,Militia")).
    game:AddPlayer("Valdomiro", NEW BigMoneyBrain("Market,Moat")).
    game:AddPlayer("Radomir", NEW BigMoneyBrain("Village,Remodel")).
    game:Begin("Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom").
    game:StepUntilHuman(2000).
    ui = NEW DominionUi().
    ui:SoundOn = TRUE.
    ui:SetFace(2, DominionFace:Cautious).
    ui:SetFace(3, DominionFace:Greedy).
    ui:SetFace(4, DominionFace:Scheming).
    /* a still picture, except for the scenarios that are about movement */
    ui:Choices:Animation = DominionAnimation:Off.
    renderer = NEW DominionRecordingRenderer().
    ETIME(TRUE).
    painter = NEW DominionPainter(renderer, game, ui).
    MESSAGE "Painter built in" ETIME "ms".

    CASE scenario:
        WHEN "fxsun" OR WHEN "fxwake" OR WHEN "fxowing" OR WHEN "fxpaying" OR WHEN "fxwind" OR WHEN "fxbought" OR WHEN "fxleap" THEN DO:
            ui:Choices:Opponents = 2.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Choices:Apply(game, ui, "TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Ninja,Alley,Rice,Artist").
            ui:Choices:Animation = DominionAnimation:Full.
            game:World:ActiveSeat = 1.
            game:World:Phase = TurnPhase:Buying.
            game:World:Buys = 2.
            game:World:Coins = 5.
            game:World:UseProphecy((IF scenario = "fxwind" THEN ProphecyKind:DivineWind ELSE ProphecyKind:GoodHarvest),
                                   (IF scenario = "fxwake" OR scenario = "fxwind" THEN 1 ELSE 4)).
            game:World:AddEvent(EventKind:Foresight).
            game:World:AddEvent(EventKind:Gather).
            RUN FillZone(game:World:PlayerAt(1):Hand, "Kitsune,Copper,Copper,Estate").
            RUN FillZone(game:World:PlayerAt(1):Deck, "Copper,Copper,Copper,Estate,Copper,Silver").
            IF scenario = "fxpaying" THEN game:World:TakeDebt(1, 4).
            painter:Render(renderer:LastGrid, game).
            game:Tick(3000).
            painter:Render(renderer:LastGrid, game).
            CASE scenario:
                WHEN "fxsun" OR WHEN "fxwake" OR WHEN "fxwind" THEN Prophecies:TakeSun(game:World).
                WHEN "fxowing" THEN game:World:TakeDebt(1, 4).
                WHEN "fxpaying" THEN Turn:PayDebt(game:World).
                WHEN "fxbought" THEN Turn:BuyEvent(game:World, EventKind:Foresight).
                WHEN "fxleap" THEN game:World:PlayerAt(1):Deck:AddCard(INTEGER(CardKind:Ninja)).
            END CASE.
            painter:Render(renderer:LastGrid, game).
            game:Tick(INTEGER(ENTRY(4, SESSION:PARAMETER, "|"))).
        END.
        WHEN "action" THEN DO:
            RUN FillZone(game:World:PlayerAt(1):Hand, "Militia,Market,Copper,Copper,Silver,Estate,Gold").
            RUN FillZone(game:World:PlayerAt(1):Played, "Village,Smithy").
            game:World:Phase = TurnPhase:Acting.
            game:World:Actions = 1.
        END.
        WHEN "moving" THEN DO:
            ui:Choices:Animation = DominionAnimation:Full.
            painter:Render(renderer:LastGrid, game).
            game:Tick(2000).
            painter:Render(renderer:LastGrid, game).
            RUN FillZone(game:World:PlayerAt(1):Hand, "Smithy,Copper,Copper,Estate").
            game:World:Phase = TurnPhase:Acting.
            game:World:Actions = 1.
            Turn:PlayAction(game:World, 1).
            game:World:GainCard(1, INTEGER(CardKind:Gold)).
            painter:Render(renderer:LastGrid, game).
            game:Tick(100).
        END.
        WHEN "banner" OR WHEN "dealing" THEN DO:
            ui:Choices:Animation = DominionAnimation:Full.
            IF scenario = "dealing" THEN ui:Mode = DominionMode:Title.
            painter:Render(renderer:LastGrid, game).
            game:Tick(300).
        END.
        WHEN "puff" OR WHEN "rolling" OR WHEN "closing" THEN DO:
            RUN FillZone(game:World:PlayerAt(1):Hand, "Estate,Militia,Market,Copper,Copper,Silver,Gold").
            game:World:Phase = TurnPhase:Acting.
            game:World:Actions = 1.
            ui:Choices:Animation = DominionAnimation:Full.
            painter:Render(renderer:LastGrid, game).
            game:Tick(2000).
            painter:Render(renderer:LastGrid, game).
            CASE scenario:
                WHEN "puff" THEN game:World:GainCard(1, INTEGER(CardKind:Curse)).
                WHEN "rolling" THEN ASSIGN game:World:Actions = 2
                                           game:World:Coins = 3.
                WHEN "closing" THEN game:World:TrashFromHand(1, 1).
            END CASE.
            painter:Render(renderer:LastGrid, game).
            game:Tick((IF scenario = "puff" THEN 200 ELSE 50)).
        END.
        WHEN "glint" THEN DO:
            ui:Choices:Animation = DominionAnimation:Full.
            ui:Mode = DominionMode:Title.
            painter:Render(renderer:LastGrid, game).
            game:Tick(4200).
        END.
        WHEN "buy" THEN DO:
            RUN FillZone(game:World:PlayerAt(1):Hand, "Copper,Copper,Silver,Estate,Gold,Copper").
            Turn:PlayAllTreasures(game:World).
            Turn:Buy(game:World, INTEGER(CardKind:Silver)).
        END.
        WHEN "opponent" THEN DO:
            ui:ViewedSeat = 3.
            RUN FillZone(game:World:PlayerAt(3):Played, "Market,Militia").
        END.
        WHEN "zoom" THEN DO:
            RUN FillZone(game:World:PlayerAt(1):Hand, "Militia,Market,Copper,Copper,Silver").
            game:World:Phase = TurnPhase:Acting.
            ui:Hover(DominionTarget:SupplyPile, INTEGER(CardKind:Smithy)).
            game:Tick(300).
        END.
        WHEN "cellar" THEN DO:
            RUN FillZone(game:World:PlayerAt(1):Hand, "Estate,Estate,Copper,Silver,Village").
            game:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Cellar), 1, 0, 5, 0, "DISCARD ANY NUMBER OF CARDS, THEN DRAW THAT MANY").
            ui:Picks = "1,2".
        END.
        WHEN "militia" THEN DO:
            game:World:ActiveSeat = 2.
            RUN FillZone(game:World:PlayerAt(1):Hand, "Estate,Estate,Copper,Silver,Village").
            game:World:AttackCard = INTEGER(CardKind:Militia).
            game:World:Ask(ChoiceKind:PickFromHand, 1, INTEGER(CardKind:Militia), 2, 2, 2, 0, "DISCARD DOWN TO 3 CARDS").
            ui:Picks = "1".
        END.
        WHEN "react" THEN DO:
            game:World:ActiveSeat = 3.
            game:World:AttackCard = INTEGER(CardKind:Militia).
            game:World:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Moat), 1, 1, 1, 2, "REVEAL MOAT TO BLOCK THE ATTACK?").
        END.
        WHEN "gain" THEN DO:
            RUN FillZone(game:World:PlayerAt(1):Hand, "Copper,Copper,Estate,Silver").
            game:World:Ask(ChoiceKind:PickFromSupply, 1, INTEGER(CardKind:Workshop), 1, 1, 1, 4, "GAIN A CARD COSTING UP TO 4").
            ui:Hover(DominionTarget:SupplyPile, INTEGER(CardKind:Smithy)).
        END.
        WHEN "later" OR WHEN "spy" OR WHEN "thief" OR WHEN "throne" OR WHEN "mine" THEN DO:
            ui:Choices:ChooseKingdom(DominionKingdom:HardTimes, ?).
            ui:Choices:Opponents = 3.
            ui:Choices:Apply(game, ui, (IF scenario = "mine" OR scenario = "throne" THEN "Chapel,Village,Feast,Moneylender,ThroneRoom,CouncilRoom,Laboratory,Market,Mine,Adventurer" ELSE "")).
            game:World:ActiveSeat = 1.
            game:World:Phase = TurnPhase:Acting.
            game:World:Actions = 1.
            RUN FillZone(game:World:PlayerAt(1):Hand, "Witch,Spy,Library,Copper,Estate").
            CASE scenario:
                WHEN "spy" THEN DO:
                    /* the second of three has shown a Moat, and the first one's card is up */
                    game:World:AttackCursor = 1.
                    ui:Follow(game).
                    game:World:Events:Add(DominionDeed:Blocked, 3, INTEGER(CardKind:Moat), 0).
                    game:World:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Spy), 2, 1, 1, 2, "DISCARD DOMINIQUE'S TOP CARD?").
                    game:World:Pending:Shown = STRING(INTEGER(CardKind:Gardens)).
                END.
                WHEN "thief" THEN DO:
                    game:World:AttackCursor = 1.
                    game:World:Ask(ChoiceKind:PickOption, 1, INTEGER(CardKind:Thief), 1, 1, 1, 2, "WHICH TREASURE IS TRASHED?").
                    game:World:Pending:Shown = STRING(INTEGER(CardKind:Gold)) + "," + STRING(INTEGER(CardKind:Silver)).
                END.
                WHEN "throne" THEN DO:
                    RUN FillZone(game:World:PlayerAt(1):Hand, "ThroneRoom,Laboratory,Copper,Adventurer,Estate").
                    Turn:PlayAction(game:World, 1).
                    ui:Picks = "1".
                END.
                WHEN "mine" THEN DO:
                    RUN FillZone(game:World:PlayerAt(1):Hand, "Mine,Silver,Copper,Estate").
                    Turn:PlayAction(game:World, 1).
                    Turn:Choose(game:World, "1").
                END.
            END CASE.
        END.
        WHEN "rising" THEN DO:
            ui:Mode = DominionMode:Setup.
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
        END.
        WHEN "debt" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Choices:Apply(game, ui, "").
            game:World:ActiveSeat = 1.
            game:World:Phase = TurnPhase:Buying.
            game:World:Coins = 3.
            game:World:PlayerAt(1):Debt = 5.
            game:World:PlayerAt(3):Debt = 8.
            RUN FillZone(game:World:PlayerAt(1):Hand, "Artist,Change,RiceBroker,Estate").
            RUN FillZone(game:World:PlayerAt(1):Played, "Rice,Copper,Silver").
        END.
        WHEN "shadows" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Choices:Apply(game, ui, "Alley,Fishmonger,SnakeWitch,Ninja,Ronin,Tanuki,Litter,Rice,Artist,Change").
            game:World:ActiveSeat = 1.
            game:World:Phase = TurnPhase:Acting.
            game:World:Actions = 1.
            RUN FillZone(game:World:PlayerAt(1):Hand, "SnakeWitch,Copper,Copper,Estate,Silver").
            RUN FillZone(game:World:PlayerAt(1):Deck, "Ninja,Alley,Copper,Estate").
            ui:Hover(DominionTarget:HandCard, 7).
            ui:ZoomNow().
        END.
        WHEN "prophecy" OR WHEN "prophecyzoom" OR WHEN "kitsune" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Choices:Apply(game, ui, "TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Ninja,Alley,Rice,Artist").
            game:World:ActiveSeat = 1.
            game:World:Phase = TurnPhase:Acting.
            game:World:Actions = 1.
            game:World:UseProphecy(ProphecyKind:ApproachingArmy, 5).
            IF game:World:KingdomTotal() = 10 THEN DominionSetup:ArmyArrives(game:World).
            RUN FillZone(game:World:PlayerAt(1):Hand, "Kitsune,Copper,Copper,Estate,Silver").
            IF scenario = "prophecyzoom" THEN DO:
                ui:Hover(DominionTarget:Prophecy, 0).
                ui:ZoomNow().
            END.
            IF scenario = "kitsune" THEN DO:
                Turn:PlayAction(game:World, 1).
                ui:Follow(game).
                ui:Picks = "3".
            END.
        END.
        WHEN "winter" OR WHEN "trade" THEN DO:
            ui:Choices:Opponents = 2.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Choices:Apply(game, ui, "TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Ninja,Alley,Rice,Artist").
            game:World:ActiveSeat = 1.
            game:World:Phase = TurnPhase:Buying.
            game:World:Buys = 1.
            game:World:Coins = 5.
            game:World:UseProphecy((IF scenario = "winter" THEN ProphecyKind:HarshWinter ELSE ProphecyKind:FlourishingTrade), 0).
            IF scenario = "winter" THEN DO:
                game:World:GainCard(1, INTEGER(CardKind:Silver)).
                game:World:GainCard(1, INTEGER(CardKind:TeaHouse)).
            END.
            RUN FillZone(game:World:PlayerAt(1):Hand, "Kitsune,Copper,Copper,Estate,Silver").
        END.
        WHEN "events" OR WHEN "eventzoom" OR WHEN "oneevent" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Choices:Apply(game, ui, "TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Ninja,Alley,Rice,Artist").
            game:World:ActiveSeat = 1.
            game:World:Phase = TurnPhase:Buying.
            game:World:Buys = 1.
            game:World:Coins = 3.
            IF scenario <> "oneevent" THEN game:World:UseProphecy(ProphecyKind:GoodHarvest, 5).
            game:World:AddEvent(EventKind:Kintsugi).
            IF scenario <> "oneevent" THEN game:World:AddEvent(EventKind:Gather).
            RUN FillZone(game:World:PlayerAt(1):Hand, "Kitsune,Copper,Copper,Estate,Silver").
            IF scenario = "eventzoom" THEN DO:
                ui:Hover(DominionTarget:Event, 1).
                ui:ZoomNow().
            END.
        END.
        WHEN "sickness" OR WHEN "sickness1" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Choices:Apply(game, ui, "TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Ninja,Alley,Rice,Artist").
            game:World:ActiveSeat = 1.
            game:World:Phase = TurnPhase:Acting.
            game:World:UseProphecy(ProphecyKind:Sickness, 0).
            RUN FillZone(game:World:PlayerAt(1):Hand, "Kitsune,Copper,Copper,Estate,Silver").
            SicknessEffect:Offer(game:World).
            IF scenario = "sickness" THEN Turn:Choose(game:World, "2").
            ui:Follow(game).
        END.
        WHEN "lasting" OR WHEN "boat" OR WHEN "eastward" OR WHEN "springforward" OR WHEN "risingcards" OR WHEN "risingcards2" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            IF scenario = "springforward" THEN DO:
                ui:Mode = DominionMode:Setup.
                ui:Choices:ChooseKingdom(DominionKingdom:SpringForward, NEW SeededRandom(11)).
            END.
            ELSE IF scenario = "risingcards" OR scenario = "risingcards2" THEN DO:
                ui:Choices:ChooseKingdom(DominionKingdom:HeadingEast, NEW SeededRandom(11)).
                ui:Mode = DominionMode:Details.
                ui:ReturnMode = DominionMode:Setup.
                ui:DetailsTab = (IF scenario = "risingcards" THEN 1 ELSE 2).
            END.
            ELSE IF scenario = "eastward" THEN DO:
                ui:Mode = DominionMode:Setup.
                ui:Choices:ChooseKingdom(DominionKingdom:HeadingEast, NEW SeededRandom(11)).
            END.
            ELSE DO:
                game:WantedProphecy = INTEGER(ProphecyKind:RapidExpansion).
                game:WantedBoat = INTEGER(CardKind:TeaHouse).
                ui:Choices:Apply(game, ui, "Samurai,Riverboat,Daimyo,Poet,Alley,Litter,Rice,Artist,Change,Ninja").
                game:WantedProphecy = INTEGER(ProphecyKind:RapidExpansion).
                game:World:UseProphecy(ProphecyKind:RapidExpansion, 3).
                game:World:ActiveSeat = 1.
                game:World:Phase = TurnPhase:Acting.
                game:World:Actions = 1.
                RUN FillZone(game:World:PlayerAt(1):Played, "Samurai,Riverboat,Daimyo").
                game:World:PlayerAt(1):Held = 1.
                RUN FillZone(game:World:PlayerAt(1):Hand, "Daimyo,Riverboat,Samurai,Copper,Estate").
                IF scenario = "boat" THEN DO:
                    ui:Mode = DominionMode:Details.
                    ui:ReturnMode = DominionMode:Table.
                END.
            END.
        END.
        WHEN "naming" THEN DO:
            ui:Mode = DominionMode:Setup.
            ui:EditingName = TRUE.
            ui:NameDraft = "James".
        END.
        WHEN "random" THEN DO:
            ui:Mode = DominionMode:Setup.
            ui:Choices:ChooseKingdom(DominionKingdom:RandomTen, NEW SeededRandom(11)).
        END.
        WHEN "title" OR WHEN "setup" OR WHEN "details" OR WHEN "help" OR WHEN "paused" THEN DO:
            ui:Mode = DominionMode:GetEnum(scenario).
            ui:Choices:Opponents = 3.
        END.
        WHEN "adaptive" THEN DO:
            ui:Mode = DominionMode:Setup.
            ui:Choices:Opponents = 3.
            ui:Choices:Adaptive = TRUE.
        END.
        WHEN "rated" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:Apply(game, ui, "").
            DO i = 1 TO 6:
                game:World:GainCard(1, INTEGER(CardKind:Province)).
            END.
            game:World:GameOver = TRUE.
        END.
        WHEN "viewer" THEN DO:
            ui:Viewing = DominionViewing:Owned.
            ui:ViewerSeat = 2.
            ui:Mode = DominionMode:Viewer.
        END.
        WHEN "end" OR WHEN "winner" THEN DO:
            IF scenario = "winner" THEN ui:Choices:Animation = DominionAnimation:Full.
            game:World:GainCard(2, INTEGER(CardKind:Province)).
            game:World:GainCard(2, INTEGER(CardKind:Province)).
            game:World:GainCard(3, INTEGER(CardKind:Duchy)).
            game:World:GainCard(4, INTEGER(CardKind:Curse)).
            game:World:GameOver = TRUE.
        END.
        WHEN "risingtitle" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Mode = DominionMode:Title.
        END.
        WHEN "risingend" THEN DO:
            ui:Choices:Opponents = 3.
            ui:Choices:ChooseVariant(DominionVariant:RisingSun, NEW SeededRandom(11)).
            ui:Choices:Apply(game, ui, "TeaHouse,RusticVillage,Poet,RiverShrine,MountainShrine,Kitsune,Ninja,Alley,Rice,Artist").
            game:World:UseProphecy(ProphecyKind:HarshWinter, 1).
            game:World:ActiveSeat = 2.
            game:World:PlayerAt(2):Turns = 11.
            game:World:RemoveSun().
            game:World:PlayerAt(3):Debt = 3.
            game:World:GainCard(2, INTEGER(CardKind:Province)).
            game:World:GainCard(3, INTEGER(CardKind:Duchy)).
            game:World:GameOver = TRUE.
        END.
        WHEN "late" THEN DO:
            DO i = 1 TO 6:
                game:World:GainCard(2, INTEGER(CardKind:Province)).
            END.
            DO i = 1 TO 9:
                game:World:GainCard(3, INTEGER(CardKind:Cellar)).
            END.
            RUN FillZone(game:World:PlayerAt(1):Hand, "Province,Duchy,Estate,Gold,Gold,Silver,Silver,Curse").
            game:World:Phase = TurnPhase:Buying.
            game:World:Coins = 6.
        END.
    END CASE.
    IF scenario = "winner" THEN DO:
        painter:Render(renderer:LastGrid, game).
        game:Tick(700).
    END.

    ETIME(TRUE).
    painter:Render(renderer:LastGrid, game).
    MESSAGE "First frame in" ETIME "ms".
    ETIME(TRUE).
    painter:Render(renderer:LastGrid, game).
    MESSAGE "A frame in" ETIME "ms".
    IF OS-GETENV("DOMINION_PROFILE") = "1" THEN DO:
        PROFILER:ENABLED = TRUE.
        PROFILER:PROFILING = TRUE.
        PROFILER:FILE-NAME = "build/dominion-prof.out".
        DO i = 1 TO 5:
            painter:Render(renderer:LastGrid, game).
        END.
        PROFILER:PROFILING = FALSE.
        PROFILER:WRITE-DATA().
        PROFILER:ENABLED = FALSE.
    END.

    wide = painter:Canvas:Width * scale.
    high = painter:Canvas:Height * scale.
    SET-SIZE(bmp) = 54 + wide * 3 * high.
    PUT-STRING(bmp, 1, 2) = "BM".
    PUT-LONG(bmp, 3) = 54 + wide * 3 * high.
    PUT-LONG(bmp, 11) = 54.
    PUT-LONG(bmp, 15) = 40.
    PUT-LONG(bmp, 19) = wide.
    PUT-LONG(bmp, 23) = high.
    PUT-SHORT(bmp, 27) = 1.
    PUT-SHORT(bmp, 29) = 24.
    pos = 55.
    DO y = high - 1 TO 0 BY -1:
        DO x = 0 TO wide - 1:
            colour = painter:Canvas:ColourAt(INTEGER(TRUNCATE(x / scale, 0)), INTEGER(TRUNCATE(y / scale, 0))).
            PUT-BYTE(bmp, pos) = colour MODULO 256.
            PUT-BYTE(bmp, pos + 1) = INTEGER(TRUNCATE(colour / 256, 0)) MODULO 256.
            PUT-BYTE(bmp, pos + 2) = INTEGER(TRUNCATE(colour / 65536, 0)).
            pos = pos + 3.
        END.
    END.
    COPY-LOB FROM bmp TO FILE bmpFile.
    MESSAGE "Wrote" bmpFile "(" wide "x" high ")".

    CATCH eAny AS Progress.Lang.Error:
        MESSAGE "Preview failed:" eAny:GetMessage(1).
    END CATCH.
    FINALLY:
        SET-SIZE(bmp) = 0.
        IF VALID-OBJECT(painter) THEN painter:Dispose().
    END FINALLY.
END.
