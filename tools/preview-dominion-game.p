/* The body of tools/preview-dominion.p (the composition root for the preview): deals a seeded game for 2 to 4 computer players, plays it move by move, and writes every log line and the final scores to the file named in the parameter. */
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

VAR CHARACTER seedText.
VAR CHARACTER reportFile.
VAR INTEGER seed.
VAR INTEGER players.
VAR INTEGER seen.
VAR INTEGER fresh.
VAR INTEGER moves.
VAR INTEGER i.
VAR DominionGame game.
VAR DominionLog log.

seedText = (IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 1 THEN ENTRY(1, SESSION:PARAMETER, "|") ELSE "1").
seed = INTEGER(seedText).
players = (IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 2 THEN INTEGER(ENTRY(2, SESSION:PARAMETER, "|")) ELSE 2).
reportFile = (IF NUM-ENTRIES(SESSION:PARAMETER, "|") >= 3 THEN ENTRY(3, SESSION:PARAMETER, "|") ELSE "build/dominion-game.txt").

game = NEW DominionGame(NEW SeededRandom(seed)).
game:AddPlayer("Ann", NEW BigMoneyBrain("Smithy,Militia")).
game:AddPlayer("Bob", NEW BigMoneyBrain("Market,Moat,Workshop")).
IF players > 2 THEN game:AddPlayer("Cat", NEW BigMoneyBrain("Village,Remodel,Cellar")).
IF players > 3 THEN game:AddPlayer("Dan", NEW BigMoneyBrain("CouncilRoom,Woodcutter")).
game:Begin("").
log = game:World:GameLog.

OUTPUT TO VALUE(reportFile).
PUT UNFORMATTED "Dominion, seed " + STRING(seed) + ", " + STRING(players) + " players" SKIP.
PUT UNFORMATTED "Kingdom:".
DO i = 8 TO game:World:SupplyTotal:
    PUT UNFORMATTED " " + CardInfo:Title(game:World:SupplyCardAt(i)).
END.
PUT UNFORMATTED SKIP(1).

seen = 0.
DO WHILE TRUE:
    fresh = log:Version - seen.
    DO i = fresh TO 1 BY -1:
        PUT UNFORMATTED log:LineAt(i) SKIP.
    END.
    seen = log:Version.
    IF NOT game:Step() THEN LEAVE.
    moves = moves + 1.
END.

PUT UNFORMATTED SKIP(1) "Game over after " + STRING(moves) + " moves" SKIP.
DO i = 1 TO players:
    PUT UNFORMATTED game:World:PlayerAt(i):PlayerName + ": " + STRING(Scoring:ScoreOf(game:World, i)) + " points in "
                    + STRING(game:World:PlayerAt(i):Turns) + " turns, place " + STRING(Scoring:RankOf(game:World, i)) SKIP.
END.
OUTPUT CLOSE.
