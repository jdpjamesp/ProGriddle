/* Rice: a treasure worth +1 buy and 1 coin for each different type among the cards you have in play (Action, Attack, Treasure and so on). */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RiceEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER j.
        VAR CHARACTER types.
        VAR CHARACTER found = "".
        VAR CardZone played = poWorld:PlayerAt(poWorld:ActiveSeat):Played.
        DO i = 1 TO played:Total:
            types = CardInfo:TypeNames(played:CardAt(i)).
            DO j = 1 TO NUM-ENTRIES(types):
                IF LOOKUP(ENTRY(j, types), found) = 0 THEN found = found + (IF LENGTH(found) = 0 THEN "" ELSE ",") + ENTRY(j, types).
            END.
            IF poWorld:IsAction(played:CardAt(i)) AND LOOKUP("Action", found) = 0 THEN found = found + (IF LENGTH(found) = 0 THEN "" ELSE ",") + "Action".
        END.
        poWorld:Buys = poWorld:Buys + 1.
        poWorld:Coins = poWorld:Coins + (IF LENGTH(found) = 0 THEN 0 ELSE NUM-ENTRIES(found)).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
    END METHOD.

END CLASS.
