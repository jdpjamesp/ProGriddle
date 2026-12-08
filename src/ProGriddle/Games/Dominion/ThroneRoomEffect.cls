/* Throne Room: you may play an Action card from your hand twice. It is played once at once, and the second time is left in the world's Replays for Turn:Settle, so that its questions and attacks are finished first. A Throne Room on a Throne Room works the same way. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ThroneRoomEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        IF NOT Turn:HasActionToPlay(poWorld) THEN RETURN.
        poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:ThroneRoom), 1, 0, 1, 0, "PICK AN ACTION TO PLAY TWICE").
        poWorld:Pending:Filter = CardFilter:ActionCards.
        poWorld:Pending:FromDeckToo = TRUE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER card.
        VAR DominionPlayer who = poWorld:PlayerAt(poAsked:Seat).
        IF Picks:Entries(pcPicks) = 0 THEN RETURN.
        card = poWorld:TakeInReach(poAsked:Seat, Picks:PickAt(pcPicks, 1)).
        who:Played:AddCard(card).
        poWorld:Say(who:PlayerName + " plays " + CardInfo:Title(card) + " twice").
        poWorld:Events:Add(DominionDeed:Played, poAsked:Seat, card, who:Played:Total).
        poWorld:Replays:AddCard(card).
        Durations:Replayed(poWorld, INTEGER(CardKind:ThroneRoom), card).
        Turn:Perform(poWorld, card).
    END METHOD.

END CLASS.
