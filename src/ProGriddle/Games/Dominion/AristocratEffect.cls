/* Aristocrat: what it gives depends on how many Aristocrats you have in play: 1 or 5 +3 actions, 2 or 6 +3 cards, 3 or 7 +3 coins, 4 or 8 +3 buys. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.AristocratEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        CASE poWorld:PlayerAt(poWorld:ActiveSeat):Played:CountOf(INTEGER(CardKind:Aristocrat)):
            WHEN 1 OR WHEN 5 THEN poWorld:Actions = poWorld:Actions + 3.
            WHEN 2 OR WHEN 6 THEN poWorld:DrawCards(poWorld:ActiveSeat, 3).
            WHEN 3 OR WHEN 7 THEN poWorld:Coins = poWorld:Coins + 3.
            WHEN 4 OR WHEN 8 THEN poWorld:Buys = poWorld:Buys + 3.
        END CASE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
    END METHOD.

END CLASS.
