/* Test helper (not a test class, the name does not end in Tests): builds a table by hand. Table gives a world of players named P1, P2 and so on with no brain, empty decks and hands, 17 piles (7 fixed and the first 10 kingdom cards, full size; a test that wants a later card adds its pile), seat 1 active in the action phase with 1 action and 1 buy, and a random source that always says 0. Fill puts the named cards in a zone, the first name at the bottom. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionScene FINAL:

    METHOD PUBLIC STATIC DominionWorld Table(INPUT piPlayers AS INTEGER):
        VAR INTEGER i.
        VAR DominionWorld world = NEW DominionWorld(NEW ScriptedRandom("0")).
        DO i = 1 TO piPlayers:
            world:AddPlayer("P" + STRING(i)).
        END.
        DO i = INTEGER(CardKind:Copper) TO INTEGER(CardKind:CouncilRoom):
            world:AddPile(i, DominionRules:PileSize(i, MAXIMUM(piPlayers, 2))).
        END.
        world:ActiveSeat = 1.
        world:Phase = TurnPhase:Acting.
        world:Actions = 1.
        world:Buys = 1.
        world:Coins = 0.
        RETURN world.
    END METHOD.

    /* The card number of a card named as text, such as "Smithy". */
    METHOD PUBLIC STATIC INTEGER Card(INPUT pcName AS CHARACTER):
        RETURN INTEGER(CardKind:GetEnum(pcName)).
    END METHOD.

    /* Empties a zone and puts the named cards in it (a comma list, empty for none). */
    METHOD PUBLIC STATIC VOID Fill(INPUT poZone AS CardZone, INPUT pcCards AS CHARACTER):
        VAR INTEGER i.
        poZone:RemoveAll().
        IF LENGTH(pcCards) = 0 THEN RETURN.
        DO i = 1 TO NUM-ENTRIES(pcCards):
            poZone:AddCard(Card(ENTRY(i, pcCards))).
        END.
    END METHOD.

END CLASS.
