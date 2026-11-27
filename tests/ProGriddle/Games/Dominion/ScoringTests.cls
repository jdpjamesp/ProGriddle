/* Scores and ranks: points from every zone, the curse, and the tie break on fewer turns. */
USING OpenEdge.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ScoringTests:

    VAR PRIVATE DominionWorld mWorld.

    @Setup.
    METHOD PUBLIC VOID BuildWorld():
        mWorld = DominionScene:Table(3).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID ScoreOfAddsTheVictoryCardsInEveryZoneAndTakesOffCurses():
        DominionScene:Fill(mWorld:PlayerAt(1):Deck, "Estate,Copper").
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Duchy").
        DominionScene:Fill(mWorld:PlayerAt(1):Discard, "Province,Curse").
        DominionScene:Fill(mWorld:PlayerAt(1):Played, "Estate").
        Assert:Equals(10, Scoring:ScoreOf(mWorld, 1)).
        Assert:Equals(0, Scoring:ScoreOf(mWorld, 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheHighestScoreRanksFirst():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Estate").
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Province").
        DominionScene:Fill(mWorld:PlayerAt(3):Hand, "Curse").
        Assert:Equals(2, Scoring:RankOf(mWorld, 1)).
        Assert:Equals(1, Scoring:RankOf(mWorld, 2)).
        Assert:Equals(3, Scoring:RankOf(mWorld, 3)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID WithTheSameScoreTheFewerTurnsWins():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Province").
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Province").
        mWorld:PlayerAt(1):Turns = 10.
        mWorld:PlayerAt(2):Turns = 9.
        Assert:Equals(2, Scoring:RankOf(mWorld, 1)).
        Assert:Equals(1, Scoring:RankOf(mWorld, 2)).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID PlayersLevelOnScoreAndTurnsShareTheWin():
        DominionScene:Fill(mWorld:PlayerAt(1):Hand, "Province").
        DominionScene:Fill(mWorld:PlayerAt(2):Hand, "Province").
        mWorld:PlayerAt(1):Turns = 9.
        mWorld:PlayerAt(2):Turns = 9.
        Assert:Equals(1, Scoring:RankOf(mWorld, 1)).
        Assert:Equals(1, Scoring:RankOf(mWorld, 2)).
    END METHOD.

END CLASS.
