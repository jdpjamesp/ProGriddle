/* What each card is: its title, cost, main type, whether it is an action, attack or reaction, what it is worth in coins or points, and its rules text. Held as plain facts per card so a new card is one more line in each method here, one effect class and one test. A card is passed as INTEGER(CardKind:Name). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardInfo FINAL:

    /* The first and the last kingdom card as card numbers. */
    METHOD PUBLIC STATIC INTEGER FirstKingdom():
        RETURN INTEGER(CardKind:Cellar).
    END METHOD.

    METHOD PUBLIC STATIC INTEGER LastKingdom():
        RETURN INTEGER(CardKind:Poacher).
    END METHOD.

    /* Which box the card comes from. A game of the first set deals its random kingdom from ClassicSet only. */
    METHOD PUBLIC STATIC CardSet SetOf(INPUT piCard AS INTEGER):
        IF piCard < FirstKingdom() THEN RETURN CardSet:BasicSet.
        IF piCard <= INTEGER(CardKind:Adventurer) THEN RETURN CardSet:ClassicSet.
        IF piCard <= INTEGER(CardKind:Daimyo) THEN RETURN CardSet:RisingSunSet.
        RETURN CardSet:BaseExtraSet.
    END METHOD.

    /* True for a kingdom card (one of those a game picks ten of), false for the seven fixed cards. */
    METHOD PUBLIC STATIC LOGICAL IsKingdomCard(INPUT piCard AS INTEGER):
        RETURN piCard >= FirstKingdom() AND piCard <= LastKingdom().
    END METHOD.

    /* The name shown on the card. */
    METHOD PUBLIC STATIC CHARACTER Title(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:CouncilRoom THEN RETURN "Council Room".
            WHEN CardKind:ThroneRoom THEN RETURN "Throne Room".
            WHEN CardKind:RootCellar THEN RETURN "Root Cellar".
            WHEN CardKind:ImperialEnvoy THEN RETURN "Imperial Envoy".
            WHEN CardKind:GoldMine THEN RETURN "Gold Mine".
            WHEN CardKind:RiceBroker THEN RETURN "Rice Broker".
            WHEN CardKind:SnakeWitch THEN RETURN "Snake Witch".
            WHEN CardKind:TeaHouse THEN RETURN "Tea House".
            WHEN CardKind:RusticVillage THEN RETURN "Rustic Village".
            WHEN CardKind:RiverShrine THEN RETURN "River Shrine".
            WHEN CardKind:MountainShrine THEN RETURN "Mountain Shrine".
            WHEN CardKind:KindEmperorAsk THEN RETURN "Kind Emperor".
            WHEN CardKind:SicknessAsk THEN RETURN "Sickness".
            WHEN CardKind:GrowthAsk THEN RETURN "Growth".
            WHEN CardKind:EventAsk THEN RETURN "Event".
            OTHERWISE RETURN STRING(CardKind:GetEnum(piCard)).
        END CASE.
    END METHOD.

    /* The title for a table card, which has room for 12 letters. */
    METHOD PUBLIC STATIC CHARACTER ShortTitle(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:ImperialEnvoy THEN RETURN "Imp. Envoy".
            WHEN CardKind:RusticVillage THEN RETURN "Rustic Vill.".
            WHEN CardKind:MountainShrine THEN RETURN "Mt. Shrine".
        END CASE.
        RETURN CardInfo:Title(piCard).
    END METHOD.

    /* What the card costs to buy in coins, 0 to 8. A card may cost Debt as well or instead: see Debt. */
    METHOD PUBLIC STATIC INTEGER Cost(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper OR WHEN CardKind:Curse OR WHEN CardKind:Artist THEN RETURN 0.
            WHEN CardKind:RootCellar OR WHEN CardKind:Craftsman OR WHEN CardKind:Aristocrat THEN RETURN 3.
            WHEN CardKind:Change OR WHEN CardKind:Alley OR WHEN CardKind:Ninja THEN RETURN 4.
            WHEN CardKind:Fishmonger OR WHEN CardKind:SnakeWitch THEN RETURN 2.
            WHEN CardKind:RusticVillage OR WHEN CardKind:Poet OR WHEN CardKind:RiverShrine THEN RETURN 4.
            WHEN CardKind:TeaHouse OR WHEN CardKind:Kitsune THEN RETURN 5.
            WHEN CardKind:MountainShrine THEN RETURN 0.
            WHEN CardKind:Ronin OR WHEN CardKind:Tanuki THEN RETURN 5.
            WHEN CardKind:Litter OR WHEN CardKind:ImperialEnvoy OR WHEN CardKind:GoldMine OR WHEN CardKind:RiceBroker THEN RETURN 5.
            WHEN CardKind:Samurai OR WHEN CardKind:Artisan THEN RETURN 6.
            WHEN CardKind:Harbinger OR WHEN CardKind:Merchant THEN RETURN 3.
            WHEN CardKind:Poacher THEN RETURN 4.
            WHEN CardKind:Riverboat THEN RETURN 3.
            WHEN CardKind:Daimyo THEN RETURN 0.
            WHEN CardKind:Rice THEN RETURN 7.
            WHEN CardKind:Estate OR WHEN CardKind:Cellar OR WHEN CardKind:Moat OR WHEN CardKind:Chapel THEN RETURN 2.
            WHEN CardKind:Silver OR WHEN CardKind:Village OR WHEN CardKind:Woodcutter OR WHEN CardKind:Workshop THEN RETURN 3.
            WHEN CardKind:Smithy OR WHEN CardKind:Militia OR WHEN CardKind:Remodel OR WHEN CardKind:Gardens OR WHEN CardKind:Feast OR
            WHEN CardKind:ThroneRoom OR WHEN CardKind:Bureaucrat OR WHEN CardKind:Thief OR WHEN CardKind:Spy OR WHEN CardKind:Moneylender THEN RETURN 4.
            WHEN CardKind:Duchy OR WHEN CardKind:Market OR WHEN CardKind:CouncilRoom OR WHEN CardKind:Witch OR WHEN CardKind:Library OR
            WHEN CardKind:Mine OR WHEN CardKind:Festival OR WHEN CardKind:Laboratory THEN RETURN 5.
            WHEN CardKind:Gold OR WHEN CardKind:Adventurer THEN RETURN 6.
            WHEN CardKind:Province THEN RETURN 8.
            OTHERWISE UNDO, THROW NEW GridException("No cost for card " + STRING(piCard)).
        END CASE.
    END METHOD.

    /* The Debt in the card's cost, 0 for most cards. */
    METHOD PUBLIC STATIC INTEGER Debt(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Artist THEN RETURN 8.
            WHEN CardKind:Daimyo THEN RETURN 6.
            WHEN CardKind:MountainShrine THEN RETURN 5.
            OTHERWISE RETURN 0.
        END CASE.
    END METHOD.

    /* The main type, which decides the frame. */
    METHOD PUBLIC STATIC CardType TypeOf(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper OR WHEN CardKind:Silver OR WHEN CardKind:Gold OR WHEN CardKind:Rice THEN RETURN CardType:TreasureCard.
            WHEN CardKind:Estate OR WHEN CardKind:Duchy OR WHEN CardKind:Province OR WHEN CardKind:Gardens THEN RETURN CardType:VictoryCard.
            WHEN CardKind:Curse THEN RETURN CardType:CurseCard.
            OTHERWISE RETURN CardType:ActionCard.
        END CASE.
    END METHOD.

    METHOD PUBLIC STATIC LOGICAL IsTreasure(INPUT piCard AS INTEGER):
        RETURN TypeOf(piCard) = CardType:TreasureCard.
    END METHOD.

    METHOD PUBLIC STATIC LOGICAL IsAction(INPUT piCard AS INTEGER):
        RETURN TypeOf(piCard) = CardType:ActionCard.
    END METHOD.

    /* True for an action that is also an attack on the other players. */
    METHOD PUBLIC STATIC LOGICAL IsAttack(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Militia OR WHEN CardKind:Witch OR WHEN CardKind:Bureaucrat OR WHEN CardKind:Thief OR WHEN CardKind:Spy OR WHEN CardKind:Ninja OR WHEN CardKind:SnakeWitch
            OR WHEN CardKind:Kitsune OR WHEN CardKind:Samurai THEN RETURN TRUE.
            OTHERWISE RETURN FALSE.
        END CASE.
    END METHOD.

    /* True for a card that still does something after the turn it is played in. */
    METHOD PUBLIC STATIC LOGICAL IsDuration(INPUT piCard AS INTEGER):
        RETURN piCard = INTEGER(CardKind:Samurai) OR piCard = INTEGER(CardKind:Riverboat).
    END METHOD.

    /* True for a card that plays other cards again: a Daimyo never replays one of these. */
    METHOD PUBLIC STATIC LOGICAL IsCommand(INPUT piCard AS INTEGER):
        RETURN piCard = INTEGER(CardKind:Daimyo).
    END METHOD.

    /* True for a card that goes to the bottom of a shuffled deck and may be played from it. */
    METHOD PUBLIC STATIC LOGICAL IsShadow(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Alley OR WHEN CardKind:Fishmonger OR WHEN CardKind:Ninja OR WHEN CardKind:Ronin OR WHEN CardKind:Tanuki THEN RETURN TRUE.
            OTHERWISE RETURN FALSE.
        END CASE.
    END METHOD.

    /* True for a card that takes a Sun off the Prophecy when it is played. */
    METHOD PUBLIC STATIC LOGICAL IsOmen(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:TeaHouse OR WHEN CardKind:RusticVillage OR WHEN CardKind:Poet OR WHEN CardKind:RiverShrine OR WHEN CardKind:MountainShrine
            OR WHEN CardKind:Kitsune THEN RETURN TRUE.
            OTHERWISE RETURN FALSE.
        END CASE.
    END METHOD.

    /* True for an action that is also a reaction (it can be revealed from the hand when another player attacks). */
    METHOD PUBLIC STATIC LOGICAL IsReaction(INPUT piCard AS INTEGER):
        RETURN piCard = INTEGER(CardKind:Moat).
    END METHOD.

    /* True when a question narrowed by the filter lets the card be picked. */
    METHOD PUBLIC STATIC LOGICAL Matches(INPUT piCard AS INTEGER, INPUT poFilter AS CardFilter):
        CASE poFilter:
            WHEN CardFilter:TreasureCards THEN RETURN IsTreasure(piCard).
            WHEN CardFilter:ActionCards THEN RETURN IsAction(piCard).
            WHEN CardFilter:VictoryCards THEN RETURN TypeOf(piCard) = CardType:VictoryCard.
            WHEN CardFilter:CopperCards THEN RETURN piCard = INTEGER(CardKind:Copper).
            WHEN CardFilter:PeacefulActions THEN RETURN IsAction(piCard) AND NOT IsAttack(piCard).
            WHEN CardFilter:ActionOrTreasure THEN RETURN IsAction(piCard) OR IsTreasure(piCard).
            OTHERWISE RETURN TRUE.
        END CASE.
    END METHOD.

    /* The coins a treasure is worth, 0 for any other card. */
    METHOD PUBLIC STATIC INTEGER Coins(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper THEN RETURN 1.
            WHEN CardKind:Silver THEN RETURN 2.
            WHEN CardKind:Gold THEN RETURN 3.
            OTHERWISE RETURN 0.
        END CASE.
    END METHOD.

    /* True when playing the card does more than give its coins: every action, and a treasure with words of its own. */
    METHOD PUBLIC STATIC LOGICAL HasInstructions(INPUT piCard AS INTEGER):
        RETURN IsAction(piCard) OR piCard = INTEGER(CardKind:Rice).
    END METHOD.

    /* The victory points a card is worth at the end of the game (a curse is minus 1), 0 for any other card. Gardens is 0 here because its worth depends on how many cards its owner has: see Scoring. */
    METHOD PUBLIC STATIC INTEGER Points(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Estate THEN RETURN 1.
            WHEN CardKind:Duchy THEN RETURN 3.
            WHEN CardKind:Province THEN RETURN 6.
            WHEN CardKind:Curse THEN RETURN -1.
            OTHERWISE RETURN 0.
        END CASE.
    END METHOD.

    /* The tone row of the card's frame: the most specific type wins. A duration card comes first (it stays on the table, so the frame must
       say so), then attack, reaction, shadow, omen and command, then the plain types. */
    METHOD PUBLIC STATIC DominionRow FrameRow(INPUT piCard AS INTEGER):
        IF IsDuration(piCard) THEN RETURN DominionRow:Duration.
        IF IsAttack(piCard) THEN RETURN DominionRow:Attack.
        IF IsReaction(piCard) THEN RETURN DominionRow:Reaction.
        IF IsShadow(piCard) THEN RETURN DominionRow:Shadow.
        IF IsOmen(piCard) THEN RETURN DominionRow:Omen.
        IF IsCommand(piCard) THEN RETURN DominionRow:Command.
        CASE TypeOf(piCard):
            WHEN CardType:TreasureCard THEN RETURN DominionRow:Treasure.
            WHEN CardType:VictoryCard THEN RETURN DominionRow:Victory.
            WHEN CardType:CurseCard THEN RETURN DominionRow:Curse.
            OTHERWISE RETURN DominionRow:Action.
        END CASE.
    END METHOD.

    /* The word of the card's frame type on a table card: the name of its frame's row, in capitals. */
    METHOD PUBLIC STATIC CHARACTER FrameWord(INPUT piCard AS INTEGER):
        RETURN CAPS(STRING(FrameRow(piCard))).
    END METHOD.

    /* Every type of the card, in the order the zoom card shows them, as a comma list of the type names: "TREASURE", "VICTORY", "CURSE", "ACTION", "ACTION,ATTACK" or "ACTION,REACTION". */
    METHOD PUBLIC STATIC CHARACTER TypeNames(INPUT piCard AS INTEGER):
        CASE TypeOf(piCard):
            WHEN CardType:TreasureCard THEN RETURN "TREASURE".
            WHEN CardType:VictoryCard THEN RETURN "VICTORY".
            WHEN CardType:CurseCard THEN RETURN "CURSE".
            OTHERWISE RETURN "ACTION" + (IF IsDuration(piCard) THEN ",DURATION" ELSE "") + (IF IsCommand(piCard) THEN ",COMMAND" ELSE "") + (IF IsAttack(piCard) THEN ",ATTACK" ELSE IF IsReaction(piCard) THEN ",REACTION" ELSE "") + (IF IsShadow(piCard) THEN ",SHADOW" ELSE "") + (IF IsOmen(piCard) THEN ",OMEN" ELSE "").
        END CASE.
    END METHOD.

    /* What the card does, as the short line on a table card: a comma list of tokens, each "text:icon" with the icon one of coin, vp, card, action, buy or debt, or empty for a word. For example "+1:card,+2:action" or "TRASH:,+2:". */
    METHOD PUBLIC STATIC CHARACTER Glance(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper THEN RETURN "+1:coin".
            WHEN CardKind:Silver THEN RETURN "+2:coin".
            WHEN CardKind:Gold THEN RETURN "+3:coin".
            WHEN CardKind:Estate THEN RETURN "1:vp".
            WHEN CardKind:Duchy THEN RETURN "3:vp".
            WHEN CardKind:Province THEN RETURN "6:vp".
            WHEN CardKind:Curse THEN RETURN "-1:vp".
            WHEN CardKind:Cellar THEN RETURN "+1:action,SWAP:".
            WHEN CardKind:Moat THEN RETURN "+2:card,SAFE:".
            WHEN CardKind:Village THEN RETURN "+1:card,+2:action".
            WHEN CardKind:Woodcutter THEN RETURN "+1:buy,+2:coin".
            WHEN CardKind:Workshop THEN RETURN "GAIN:,4:coin".
            WHEN CardKind:Smithy THEN RETURN "+3:card".
            WHEN CardKind:Militia THEN RETURN "+2:coin,HIT:".
            WHEN CardKind:Remodel THEN RETURN "TRASH:,+2:".
            WHEN CardKind:Market THEN RETURN "+1:card,+1:action,+1:buy,+1:coin".
            WHEN CardKind:CouncilRoom THEN RETURN "+4:card,+1:buy".
            WHEN CardKind:Gardens THEN RETURN "1:vp,PER 10:".
            WHEN CardKind:Feast THEN RETURN "GAIN:,5:coin".
            WHEN CardKind:ThroneRoom THEN RETURN "PLAY:,TWICE:".
            WHEN CardKind:Witch THEN RETURN "+2:card,CURSE:".
            WHEN CardKind:Library THEN RETURN "UP:,7:card".
            WHEN CardKind:Bureaucrat THEN RETURN "SILVER:,HIT:".
            WHEN CardKind:Thief THEN RETURN "STEAL:".
            WHEN CardKind:Spy THEN RETURN "+1:card,+1:action,SPY:".
            WHEN CardKind:Mine THEN RETURN "UP:,+3:coin".
            WHEN CardKind:Moneylender THEN RETURN "TRASH:,+3:coin".
            WHEN CardKind:Festival THEN RETURN "+2:action,+1:buy,+2:coin".
            WHEN CardKind:Laboratory THEN RETURN "+2:card,+1:action".
            WHEN CardKind:Chapel THEN RETURN "TRASH:,4:card".
            WHEN CardKind:Adventurer THEN RETURN "FIND:,2:coin".
            WHEN CardKind:Litter THEN RETURN "+2:card,+2:action,+1:debt".
            WHEN CardKind:RootCellar THEN RETURN "+3:card,+1:action,+3:debt".
            WHEN CardKind:ImperialEnvoy THEN RETURN "+5:card,+1:buy,+2:debt".
            WHEN CardKind:Craftsman THEN RETURN "+2:debt,GAIN:,5:coin".
            WHEN CardKind:GoldMine THEN RETURN "+1:card,+1:action,+1:buy,GOLD:".
            WHEN CardKind:Change THEN RETURN "SWAP:,+3:coin".
            WHEN CardKind:Artist THEN RETURN "+1:action,DRAW:".
            WHEN CardKind:Rice THEN RETURN "+1:buy,TYPES:".
            WHEN CardKind:RiceBroker THEN RETURN "+1:action,TRASH:".
            WHEN CardKind:Aristocrat THEN RETURN "+3:,?:".
            WHEN CardKind:Alley THEN RETURN "+1:card,+1:action,-1:card".
            WHEN CardKind:Fishmonger THEN RETURN "+1:buy,+1:coin".
            WHEN CardKind:Ninja THEN RETURN "+1:card,HIT:".
            WHEN CardKind:Samurai THEN RETURN "HIT:,+1:coin".
            WHEN CardKind:Riverboat THEN RETURN "LATER:".
            WHEN CardKind:Daimyo THEN RETURN "+1:card,TWICE:".
            WHEN CardKind:Ronin THEN RETURN "UP:,7:card".
            WHEN CardKind:Tanuki THEN RETURN "TRASH:,+2:".
            WHEN CardKind:SnakeWitch THEN RETURN "+1:card,+1:action,CURSE:".
            WHEN CardKind:TeaHouse THEN RETURN "+1:card,+1:action,+2:coin".
            WHEN CardKind:RusticVillage THEN RETURN "+1:card,+2:action".
            WHEN CardKind:Poet THEN RETURN "+1:card,+1:action,PEEK:".
            WHEN CardKind:RiverShrine THEN RETURN "TRASH:,2:card".
            WHEN CardKind:MountainShrine THEN RETURN "+2:coin,TRASH:".
            WHEN CardKind:Kitsune THEN RETURN "PICK:,TWO:".
            WHEN CardKind:Artisan THEN RETURN "GAIN:,5:coin".
            WHEN CardKind:Harbinger THEN RETURN "+1:card,+1:action,DECK:".
            WHEN CardKind:Merchant THEN RETURN "+1:card,+1:action,SILVER:".
            WHEN CardKind:Poacher THEN RETURN "+1:card,+1:action,+1:coin".
            OTHERWISE UNDO, THROW NEW GridException("No glance line for card " + STRING(piCard)).
        END CASE.
    END METHOD.

    /* The rules text, one paragraph per entry, separated by a vertical bar. */
    METHOD PUBLIC STATIC CHARACTER RulesText(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper THEN RETURN "+1 Coin".
            WHEN CardKind:Silver THEN RETURN "+2 Coins".
            WHEN CardKind:Gold THEN RETURN "+3 Coins".
            WHEN CardKind:Estate THEN RETURN "1 Victory Point".
            WHEN CardKind:Duchy THEN RETURN "3 Victory Points".
            WHEN CardKind:Province THEN RETURN "6 Victory Points".
            WHEN CardKind:Curse THEN RETURN "-1 Victory Point".
            WHEN CardKind:Cellar THEN RETURN "+1 Action|Discard any number of cards, then draw that many.".
            WHEN CardKind:Moat THEN RETURN "+2 Cards|When attacked, you may show this from your hand to be safe.".
            WHEN CardKind:Village THEN RETURN "+1 Card|+2 Actions".
            WHEN CardKind:Woodcutter THEN RETURN "+1 Buy|+2 Coins".
            WHEN CardKind:Workshop THEN RETURN "Gain a card costing up to 4 Coins.".
            WHEN CardKind:Smithy THEN RETURN "+3 Cards".
            WHEN CardKind:Militia THEN RETURN "+2 Coins|Each other player discards down to 3 cards in hand.".
            WHEN CardKind:Remodel THEN RETURN "Trash a card from your hand. Gain a card costing up to 2 more than it.".
            WHEN CardKind:Market THEN RETURN "+1 Card|+1 Action|+1 Buy|+1 Coin".
            WHEN CardKind:CouncilRoom THEN RETURN "+4 Cards|+1 Buy|Each other player draws a card.".
            WHEN CardKind:Gardens THEN RETURN "Worth 1 Victory Point for every 10 cards you have, rounded down.".
            WHEN CardKind:Feast THEN RETURN "Trash this card. Gain a card costing up to 5 Coins.".
            WHEN CardKind:ThroneRoom THEN RETURN "You may play an Action card from your hand twice.".
            WHEN CardKind:Witch THEN RETURN "+2 Cards|Each other player gains a Curse.".
            WHEN CardKind:Library THEN RETURN "Draw until you have 7 cards. You may set aside Actions drawn; discard them after.".
            WHEN CardKind:Bureaucrat THEN RETURN "Gain a Silver onto your deck. Others put a Victory card from hand onto theirs.".
            WHEN CardKind:Thief THEN RETURN "Others reveal their top 2 cards. Trash a Treasure of each, which you may keep.".
            WHEN CardKind:Spy THEN RETURN "+1 Card|+1 Action|Each player shows a top card; you bin or keep it.".
            WHEN CardKind:Mine THEN RETURN "You may trash a Treasure from your hand. Gain one costing up to 3 more, into your hand.".
            WHEN CardKind:Moneylender THEN RETURN "You may trash a Copper from your hand for +3 Coins.".
            WHEN CardKind:Festival THEN RETURN "+2 Actions|+1 Buy|+2 Coins".
            WHEN CardKind:Laboratory THEN RETURN "+2 Cards|+1 Action".
            WHEN CardKind:Chapel THEN RETURN "Trash up to 4 cards from your hand.".
            WHEN CardKind:Adventurer THEN RETURN "Reveal cards until you find 2 Treasures. Keep those, discard the rest.".
            WHEN CardKind:Litter THEN RETURN "+2 Cards|+2 Actions|+1 Debt".
            WHEN CardKind:RootCellar THEN RETURN "+3 Cards|+1 Action|+3 Debt".
            WHEN CardKind:ImperialEnvoy THEN RETURN "+5 Cards|+1 Buy|+2 Debt".
            WHEN CardKind:Craftsman THEN RETURN "+2 Debt|Gain a card costing up to 5 Coins.".
            WHEN CardKind:GoldMine THEN RETURN "+1 Card|+1 Action|+1 Buy|May gain a Gold and get 4 Debt.".
            WHEN CardKind:Change THEN RETURN "In Debt: +3 Coins.|Else trash a card, gain a dearer one, owe the difference.".
            WHEN CardKind:Artist THEN RETURN "+1 Action|+1 Card for each card you have exactly one of in play.".
            WHEN CardKind:Rice THEN RETURN "+1 Buy|+1 Coin for each different type you have in play.".
            WHEN CardKind:RiceBroker THEN RETURN "+1 Action|Trash a card. Treasure: +2 Cards. Action: +5 Cards.".
            WHEN CardKind:Aristocrat THEN RETURN "Aristocrats out:|1 or 5: +3 Actions|2 or 6: +3 Cards|3 or 7: +3 Coins|4 or 8: +3 Buys".
            WHEN CardKind:Alley THEN RETURN "+1 Card|+1 Action|Discard a card.|Playable from your deck.".
            WHEN CardKind:Fishmonger THEN RETURN "+1 Buy|+1 Coin|Playable from your deck.".
            WHEN CardKind:Samurai THEN RETURN "Others keep only 3.|+1 Coin at each of your turns.|Stays in play.".
            WHEN CardKind:Riverboat THEN RETURN "Next turn, play the set aside card.|It stays there.".
            WHEN CardKind:Daimyo THEN RETURN "+1 Card, +1 Action|Your next Action (not Command) plays again.".
            WHEN CardKind:Ninja THEN RETURN "+1 Card|Others discard down to 3 cards.|Playable from your deck.".
            WHEN CardKind:Ronin THEN RETURN "Draw until you have 7 cards.|Playable from your deck.".
            WHEN CardKind:Tanuki THEN RETURN "Trash a card. Gain one costing up to 2 more.|Playable from your deck.".
            WHEN CardKind:SnakeWitch THEN RETURN "+1 Card|+1 Action|No pairs in hand? May return this to curse others.".
            WHEN CardKind:TeaHouse THEN RETURN "+1 Sun|+1 Card|+1 Action|+2 Coins".
            WHEN CardKind:RusticVillage THEN RETURN "+1 Sun|+1 Card|+2 Actions|May discard 2 cards for +1 Card.".
            WHEN CardKind:Poet THEN RETURN "+1 Sun, +1 Card|+1 Action|Take your top card if it costs 3 or less.".
            WHEN CardKind:RiverShrine THEN RETURN "+1 Sun|Trash up to 2.|No gain in Buy phase: gain up to 4 at Clean-up.".
            WHEN CardKind:MountainShrine THEN RETURN "+1 Sun, +2 Coins|May trash a card.|An Action in the trash: +2 Cards.".
            WHEN CardKind:Kitsune THEN RETURN "+1 Sun. Pick two:|+2 Actions|+2 Coins|Others get a Curse|Gain a Silver".
            WHEN CardKind:Artisan THEN RETURN "Gain a card to your hand costing up to 5 Coins.|Put a card from hand on your deck.".
            WHEN CardKind:Harbinger THEN RETURN "+1 Card|+1 Action|A card of your discard pile may go on your deck.".
            WHEN CardKind:Merchant THEN RETURN "+1 Card|+1 Action|The first time you play a Silver this turn, +1 Coin.".
            WHEN CardKind:Poacher THEN RETURN "+1 Card|+1 Action|+1 Coin|Discard a card per empty Supply pile.".
            OTHERWISE UNDO, THROW NEW GridException("No rules text for card " + STRING(piCard)).
        END CASE.
    END METHOD.

END CLASS.
