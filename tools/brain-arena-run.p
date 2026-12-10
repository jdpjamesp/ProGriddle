/* The playing half of brain-arena.p. */
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

VAR INTEGER games = 200.
VAR CHARACTER players = "0,25,50,75,100".
VAR CHARACTER kingdom = "Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom".
VAR INTEGER pairing.
VAR INTEGER number.
VAR DECIMAL won.
VAR CHARACTER events = "".
VAR CHARACTER prophecy = "".

FUNCTION MakeBrain RETURNS IBrain (INPUT pcPlayer AS CHARACTER, INPUT poDice AS IRandom):
    VAR CHARACTER wanted.
    VAR SkilledBrain skilled.
    IF pcPlayer BEGINS "money" THEN
    DO:
        wanted = REPLACE(SUBSTRING(pcPlayer, 7), "+", ",").
        RETURN NEW BigMoneyBrain(wanted).
    END.
    skilled = NEW SkilledBrain(INTEGER(TRIM(pcPlayer, "-")), poDice).
    skilled:RisingWise = INDEX(pcPlayer, "-") = 0.
    RETURN skilled.
END FUNCTION.

/* piHowMany different names of a comma list, drawn from the dice. */
FUNCTION Drawn RETURNS CHARACTER (INPUT pcPool AS CHARACTER, INPUT piHowMany AS INTEGER, INPUT poDice AS IRandom):
    VAR CHARACTER chosen = "".
    VAR CHARACTER candidate.
    DO WHILE NUM-ENTRIES(chosen) < MINIMUM(NUM-ENTRIES(pcPool), piHowMany):
        candidate = ENTRY(poDice:NextInt(NUM-ENTRIES(pcPool)) + 1, pcPool).
        IF LOOKUP(candidate, chosen) = 0 THEN chosen = chosen + (IF chosen = "" THEN "" ELSE ",") + candidate.
    END.
    RETURN chosen.
END FUNCTION.

FUNCTION RisingPool RETURNS CHARACTER ():
    VAR CHARACTER pool = "".
    VAR INTEGER card.
    DO card = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
        IF CardInfo:SetOf(card) = CardSet:RisingSunSet THEN pool = pool + (IF pool = "" THEN "" ELSE ",") + STRING(CardKind:GetEnum(card)).
    END.
    RETURN pool.
END FUNCTION.

/* 1 when the first player wins, 0.5 for a shared win, 0 when the second does. */
FUNCTION PlayGame RETURNS DECIMAL (INPUT pcFirst AS CHARACTER, INPUT pcSecond AS CHARACTER, INPUT piSeed AS INTEGER):
    VAR SeededRandom dice.
    VAR DominionGame game.
    VAR INTEGER seatOfFirst.
    VAR INTEGER mine.
    VAR INTEGER theirs.
    VAR DECIMAL points.
    VAR CHARACTER owned.
    VAR INTEGER card.
    dice = NEW SeededRandom(piSeed * 7919).
    game = NEW DominionGame(dice).
    seatOfFirst = 1 + piSeed MODULO 2.
    IF seatOfFirst = 1 THEN
    DO:
        game:AddPlayer("A", MakeBrain(pcFirst, dice)).
        game:AddPlayer("B", MakeBrain(pcSecond, dice)).
    END.
    ELSE
    DO:
        game:AddPlayer("B", MakeBrain(pcSecond, dice)).
        game:AddPlayer("A", MakeBrain(pcFirst, dice)).
    END.
    IF events = "two" THEN game:WantedEvents = Drawn(EventInfo:Built(), 2, dice).
    ELSE game:WantedEvents = REPLACE(events, "+", ",").
    IF kingdom = "rising" THEN game:Begin(Drawn(RisingPool(), 10, dice)).
    ELSE game:Begin((IF kingdom = "random" THEN "" ELSE kingdom)).
    IF prophecy > "" THEN game:World:UseProphecy(ProphecyKind:GetEnum(prophecy), 0).
    DO ON ERROR UNDO, THROW:
        game:StepUntilHuman(20000).
        CATCH stuck AS Progress.Lang.Error:
            /* say which game it was and what was going on, then count it as shared */
            MESSAGE SUBSTITUTE("Game &1 (&2, &3) did not finish: &4", piSeed, game:World:Prophecy, game:WantedEvents, stuck:GetMessage(1)).
            DO mine = 1 TO 2:
                owned = "".
                DO theirs = 1 TO game:World:SupplyTotal:
                    card = game:World:SupplyCardAt(theirs).
                    IF game:World:PlayerAt(mine):OwnedCount(card) > 0 THEN
                        owned = owned + " " + STRING(CardKind:GetEnum(card)) + "x" + STRING(game:World:PlayerAt(mine):OwnedCount(card)).
                END.
                MESSAGE SUBSTITUTE("    &1 Debt &2, owns&3", game:World:PlayerAt(mine):PlayerName, game:World:PlayerAt(mine):Debt, owned).
            END.
            owned = "".
            DO theirs = 1 TO game:World:SupplyTotal:
                card = game:World:SupplyCardAt(theirs).
                owned = owned + " " + STRING(CardKind:GetEnum(card)) + "=" + STRING(game:World:PileCount(card)).
            END.
            MESSAGE "    piles" owned.
            MESSAGE "    turns" game:World:PlayerAt(1):Turns game:World:PlayerAt(2):Turns "phase" STRING(game:World:Phase) "coins" game:World:Coins.
            game:Dispose().
            RETURN 0.5.
        END CATCH.
    END.
    mine = Scoring:RankOf(game:World, seatOfFirst).
    theirs = Scoring:RankOf(game:World, 3 - seatOfFirst).
    points = (IF mine < theirs THEN 1 ELSE IF mine = theirs THEN 0.5 ELSE 0).
    game:Dispose().
    RETURN points.
END FUNCTION.

IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 1 AND ENTRY(1, SESSION:PARAMETER, "|") > "" THEN games = INTEGER(ENTRY(1, SESSION:PARAMETER, "|")).
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 2 THEN players = ENTRY(2, SESSION:PARAMETER, "|").
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 3 THEN kingdom = ENTRY(3, SESSION:PARAMETER, "|").
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 4 THEN events = ENTRY(4, SESSION:PARAMETER, "|").
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 5 THEN prophecy = ENTRY(5, SESSION:PARAMETER, "|").

DO pairing = 1 TO NUM-ENTRIES(players) - 1:
    won = 0.
    ETIME(TRUE).
    DO number = 1 TO games:
        won = won + PlayGame(ENTRY(pairing + 1, players), ENTRY(pairing, players), number).
    END.
    MESSAGE SUBSTITUTE("&1 against &2: wins &3% of &4 games (&5 s)", ENTRY(pairing + 1, players), ENTRY(pairing, players),
                       ROUND(100 * won / games, 1), games, ROUND(ETIME / 1000, 0)).
END.
