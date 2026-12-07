/* The playing half of brain-arena.p. */
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

VAR INTEGER games = 200.
VAR CHARACTER players = "0,25,50,75,100".
VAR CHARACTER kingdom = "Cellar,Moat,Village,Woodcutter,Workshop,Smithy,Militia,Remodel,Market,CouncilRoom".
VAR INTEGER pairing.
VAR INTEGER number.
VAR DECIMAL won.

FUNCTION MakeBrain RETURNS IBrain (INPUT pcPlayer AS CHARACTER, INPUT poDice AS IRandom):
    VAR CHARACTER wanted.
    IF pcPlayer BEGINS "money" THEN
    DO:
        wanted = REPLACE(SUBSTRING(pcPlayer, 7), "+", ",").
        RETURN NEW BigMoneyBrain(wanted).
    END.
    RETURN NEW SkilledBrain(INTEGER(pcPlayer), poDice).
END FUNCTION.

/* 1 when the first player wins, 0.5 for a shared win, 0 when the second does. */
FUNCTION PlayGame RETURNS DECIMAL (INPUT pcFirst AS CHARACTER, INPUT pcSecond AS CHARACTER, INPUT piSeed AS INTEGER):
    VAR SeededRandom dice.
    VAR DominionGame game.
    VAR INTEGER seatOfFirst.
    VAR INTEGER mine.
    VAR INTEGER theirs.
    VAR DECIMAL points.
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
    game:Begin((IF kingdom = "random" THEN "" ELSE kingdom)).
    game:StepUntilHuman(20000).
    mine = Scoring:RankOf(game:World, seatOfFirst).
    theirs = Scoring:RankOf(game:World, 3 - seatOfFirst).
    points = (IF mine < theirs THEN 1 ELSE IF mine = theirs THEN 0.5 ELSE 0).
    game:Dispose().
    RETURN points.
END FUNCTION.

IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 1 AND ENTRY(1, SESSION:PARAMETER, "|") > "" THEN games = INTEGER(ENTRY(1, SESSION:PARAMETER, "|")).
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 2 THEN players = ENTRY(2, SESSION:PARAMETER, "|").
IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 3 THEN kingdom = ENTRY(3, SESSION:PARAMETER, "|").

DO pairing = 1 TO NUM-ENTRIES(players) - 1:
    won = 0.
    ETIME(TRUE).
    DO number = 1 TO games:
        won = won + PlayGame(ENTRY(pairing + 1, players), ENTRY(pairing, players), number).
    END.
    MESSAGE SUBSTITUTE("&1 against &2: wins &3% of &4 games (&5 s)", ENTRY(pairing + 1, players), ENTRY(pairing, players),
                       ROUND(100 * won / games, 1), games, ROUND(ETIME / 1000, 0)).
END.
