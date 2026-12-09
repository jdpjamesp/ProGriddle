/* What each Event is called, costs and says. The text comes in parts separated by a vertical bar. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.EventInfo FINAL:

    /* The Events a game may be dealt: the ones whose rules are in. */
    METHOD PUBLIC STATIC CHARACTER Built():
        RETURN "Amass,Asceticism,Continue,Credit,Foresight,Gather,Kintsugi,Practice,ReceiveTribute,SeaTrade".
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER Title(INPUT poEvent AS EventKind):
        CASE poEvent:
            WHEN EventKind:ReceiveTribute THEN RETURN "Receive Tribute".
            WHEN EventKind:SeaTrade THEN RETURN "Sea Trade".
            OTHERWISE RETURN STRING(poEvent).
        END CASE.
    END METHOD.

    /* The coins in the cost. */
    METHOD PUBLIC STATIC INTEGER Cost(INPUT poEvent AS EventKind):
        CASE poEvent:
            WHEN EventKind:Amass OR WHEN EventKind:Asceticism OR WHEN EventKind:Credit OR WHEN EventKind:Foresight THEN RETURN 2.
            WHEN EventKind:Kintsugi OR WHEN EventKind:Practice THEN RETURN 3.
            WHEN EventKind:SeaTrade THEN RETURN 4.
            WHEN EventKind:ReceiveTribute THEN RETURN 5.
            WHEN EventKind:Gather THEN RETURN 7.
            WHEN EventKind:Continue THEN RETURN 0.
            OTHERWISE RETURN 0.
        END CASE.
    END METHOD.

    /* The Debt in the cost. */
    METHOD PUBLIC STATIC INTEGER Debt(INPUT poEvent AS EventKind):
        IF poEvent = EventKind:Continue THEN RETURN 8.
        RETURN 0.
    END METHOD.

    /* What the Event does in two short lines (of at most 12 letters, separated by a vertical bar), for the table size card. */
    METHOD PUBLIC STATIC CHARACTER Glance(INPUT poEvent AS EventKind):
        CASE poEvent:
            WHEN EventKind:Amass THEN RETURN "GAIN AN|ACTION".
            WHEN EventKind:Asceticism THEN RETURN "PAY COINS TO|TRASH CARDS".
            WHEN EventKind:Continue THEN RETURN "GAIN AND|PLAY ACTION".
            WHEN EventKind:Credit THEN RETURN "GAIN ACTION|OR TREASURE".
            WHEN EventKind:Foresight THEN RETURN "SET ASIDE|AN ACTION".
            WHEN EventKind:Gather THEN RETURN "GAIN A 3, 4|AND A 5".
            WHEN EventKind:Kintsugi THEN RETURN "TRASH, GAIN|DEARER".
            WHEN EventKind:Practice THEN RETURN "PLAY ACTION|TWICE".
            WHEN EventKind:ReceiveTribute THEN RETURN "GAIN THREE|ACTIONS".
            WHEN EventKind:SeaTrade THEN RETURN "DRAW AND|TRASH".
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER RulesText(INPUT poEvent AS EventKind):
        CASE poEvent:
            WHEN EventKind:Amass THEN RETURN "If you have no Actions in play, gain an Action costing up to 5.".
            WHEN EventKind:Asceticism THEN RETURN "Pay any number of Coins to trash that many cards from your hand.".
            WHEN EventKind:Continue THEN RETURN "Once a turn: gain a non-Attack Action costing up to 4. Return to your Action phase and play it. +1 Action and +1 Buy.".
            WHEN EventKind:Credit THEN RETURN "Gain an Action or Treasure costing up to 8. Take Debt equal to its cost.".
            WHEN EventKind:Foresight THEN RETURN "Reveal cards from your deck until an Action. Set it aside and discard the rest. It goes into your hand at end of turn.".
            WHEN EventKind:Gather THEN RETURN "Gain a card costing exactly 3, one costing exactly 4 and one costing exactly 5.".
            WHEN EventKind:Kintsugi THEN RETURN "Trash a card from your hand. If you have gained a Gold this game, gain a card costing up to 2 more.".
            WHEN EventKind:Practice THEN RETURN "You may play an Action from your hand twice.".
            WHEN EventKind:ReceiveTribute THEN RETURN "If you gained 3 cards this turn, gain up to 3 differently named Actions you have none of in play.".
            WHEN EventKind:SeaTrade THEN RETURN "+1 Card per Action you have in play. Trash up to that many cards from your hand.".
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

END CLASS.
