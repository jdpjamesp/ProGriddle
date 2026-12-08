/* Artist: +1 action, then +1 card for each card you have exactly one copy of in play (itself included). */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ArtistEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER single.
        VAR CardZone played = poWorld:PlayerAt(poWorld:ActiveSeat):Played.
        poWorld:Actions = poWorld:Actions + 1.
        DO i = 1 TO played:Total:
            IF played:CountOf(played:CardAt(i)) = 1 THEN single = single + 1.
        END.
        poWorld:DrawCards(poWorld:ActiveSeat, single).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
    END METHOD.

END CLASS.
