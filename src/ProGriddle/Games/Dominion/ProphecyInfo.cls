/* What each Prophecy is called and says. The text comes in lines of at most 34 letters, separated by a vertical bar. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ProphecyInfo FINAL:

    /* The Prophecies a game may be dealt: the ones whose rules are in. */
    METHOD PUBLIC STATIC CHARACTER Built():
        RETURN "ApproachingArmy,BidingTime,Bureaucracy,GoodHarvest,GreatLeader,KindEmperor,Progress,RapidExpansion,Sickness".
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER Title(INPUT poProphecy AS ProphecyKind):
        CASE poProphecy:
            WHEN ProphecyKind:ApproachingArmy THEN RETURN "Approaching Army".
            WHEN ProphecyKind:BidingTime THEN RETURN "Biding Time".
            WHEN ProphecyKind:DivineWind THEN RETURN "Divine Wind".
            WHEN ProphecyKind:FlourishingTrade THEN RETURN "Flourishing Trade".
            WHEN ProphecyKind:GoodHarvest THEN RETURN "Good Harvest".
            WHEN ProphecyKind:GreatLeader THEN RETURN "Great Leader".
            WHEN ProphecyKind:HarshWinter THEN RETURN "Harsh Winter".
            WHEN ProphecyKind:KindEmperor THEN RETURN "Kind Emperor".
            WHEN ProphecyKind:RapidExpansion THEN RETURN "Rapid Expansion".
            OTHERWISE RETURN STRING(poProphecy).
        END CASE.
    END METHOD.

    METHOD PUBLIC STATIC CHARACTER RulesText(INPUT poProphecy AS ProphecyKind):
        CASE poProphecy:
            WHEN ProphecyKind:ApproachingArmy THEN RETURN "After you play an Attack,|+1 Coin.|One more Attack pile is dealt.".
            WHEN ProphecyKind:BidingTime THEN RETURN "At Clean-up your hand is set|aside. It comes back at the start|of your next turn.".
            WHEN ProphecyKind:RapidExpansion THEN RETURN "A gained Action or Treasure is set|aside, and played at the start of|your next turn.".
            WHEN ProphecyKind:Bureaucracy THEN RETURN "When you gain a card that does|not cost 0, gain a Copper.".
            WHEN ProphecyKind:GoodHarvest THEN RETURN "The first time you play each|Treasure each turn, first|+1 Buy and +1 Coin.".
            WHEN ProphecyKind:GreatLeader THEN RETURN "After each Action card you play,|+1 Action.".
            WHEN ProphecyKind:KindEmperor THEN RETURN "At the start of your turn, and|at the last Sun, gain an Action|into your hand.".
            WHEN ProphecyKind:Progress THEN RETURN "When you gain a card, put it|onto your deck.".
            WHEN ProphecyKind:Sickness THEN RETURN "At the start of your turn: gain|a Curse onto your deck, or|discard 3 cards.".
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

END CLASS.
