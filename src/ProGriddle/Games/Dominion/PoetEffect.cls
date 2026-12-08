/* Poet: +1 Card, +1 Action, then reveal the top card of your deck, and take it if it costs 3 Coins or less. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.PoetEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER card.
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        IF NOT poWorld:RefillDeck(poWorld:ActiveSeat) THEN RETURN.
        card = who:Deck:CardAt(who:Deck:Total).
        poWorld:Say(who:PlayerName + " reveals " + CardInfo:Title(card)).
        IF poWorld:CostsUpTo(card, 3) THEN poWorld:DrawCards(poWorld:ActiveSeat, 1).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
    END METHOD.

END CLASS.
