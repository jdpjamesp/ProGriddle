/* Merchant: +1 Card, +1 Action, and the first time you play a Silver this turn, +1 Coin. Each Merchant played before that Silver adds a Coin, and one played after it adds nothing. Asks no question. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.MerchantEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        IF poWorld:SilversPlayed = 0 THEN poWorld:MerchantBonus = poWorld:MerchantBonus + 1.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        UNDO, THROW NEW GridException("Merchant asks no question").
    END METHOD.

END CLASS.
