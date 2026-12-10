/* The question Growth asks of a player who gained a Treasure: which cheaper card to gain. Turn:Settle asks it. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.GrowthEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        poWorld:GainCard(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
    END METHOD.

END CLASS.
