/* What each Prophecy is called and says. The text comes in lines of at most 34 letters, separated by a vertical bar. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ProphecyInfo FINAL:

    /* The Prophecies a game may be dealt: the ones whose rules are in. */
    METHOD PUBLIC STATIC CHARACTER Built():
        RETURN "ApproachingArmy,BidingTime,Bureaucracy,DivineWind,Enlightenment,FlourishingTrade,GoodHarvest,GreatLeader,Growth,HarshWinter,KindEmperor,Panic,Progress,RapidExpansion,Sickness".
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
            WHEN ProphecyKind:DivineWind THEN RETURN "At the last Sun, all the kingdom|piles go and ten new ones are|dealt.".
            WHEN ProphecyKind:Enlightenment THEN RETURN "Treasures are also Actions. In|your Action phase one gives|+1 Card, +1 Action instead.".
            WHEN ProphecyKind:FlourishingTrade THEN RETURN "Cards cost 1 less. You may use|Action plays as Buys.".
            WHEN ProphecyKind:Growth THEN RETURN "When you gain a Treasure, gain|a cheaper card.".
            WHEN ProphecyKind:HarshWinter THEN RETURN "A card gained on your turn: take|the Debt on its pile, else put|2 Debt there.".
            WHEN ProphecyKind:Panic THEN RETURN "A Treasure gives +2 Buys, and|goes back to its pile when it|leaves play.".
            OTHERWISE RETURN "".
        END CASE.
    END METHOD.

END CLASS.
