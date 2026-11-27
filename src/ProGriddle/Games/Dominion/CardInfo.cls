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
        RETURN INTEGER(CardKind:CouncilRoom).
    END METHOD.

    /* True for a kingdom card (one of the ten picked for a game), false for the seven fixed cards. */
    METHOD PUBLIC STATIC LOGICAL IsKingdomCard(INPUT piCard AS INTEGER):
        RETURN piCard >= FirstKingdom() AND piCard <= LastKingdom().
    END METHOD.

    /* The name shown on the card. */
    METHOD PUBLIC STATIC CHARACTER Title(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:CouncilRoom THEN RETURN "Council Room".
            OTHERWISE RETURN STRING(CardKind:GetEnum(piCard)).
        END CASE.
    END METHOD.

    /* What the card costs to buy, 0 to 8 coins. */
    METHOD PUBLIC STATIC INTEGER Cost(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper OR WHEN CardKind:Curse THEN RETURN 0.
            WHEN CardKind:Estate OR WHEN CardKind:Cellar OR WHEN CardKind:Moat THEN RETURN 2.
            WHEN CardKind:Silver OR WHEN CardKind:Village OR WHEN CardKind:Woodcutter OR WHEN CardKind:Workshop THEN RETURN 3.
            WHEN CardKind:Smithy OR WHEN CardKind:Militia OR WHEN CardKind:Remodel THEN RETURN 4.
            WHEN CardKind:Duchy OR WHEN CardKind:Market OR WHEN CardKind:CouncilRoom THEN RETURN 5.
            WHEN CardKind:Gold THEN RETURN 6.
            WHEN CardKind:Province THEN RETURN 8.
            OTHERWISE UNDO, THROW NEW GridException("No cost for card " + STRING(piCard)).
        END CASE.
    END METHOD.

    /* The main type, which decides the frame. */
    METHOD PUBLIC STATIC CardType TypeOf(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Copper OR WHEN CardKind:Silver OR WHEN CardKind:Gold THEN RETURN CardType:TreasureCard.
            WHEN CardKind:Estate OR WHEN CardKind:Duchy OR WHEN CardKind:Province THEN RETURN CardType:VictoryCard.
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
        RETURN piCard = INTEGER(CardKind:Militia).
    END METHOD.

    /* True for an action that is also a reaction (it can be revealed from the hand when another player attacks). */
    METHOD PUBLIC STATIC LOGICAL IsReaction(INPUT piCard AS INTEGER):
        RETURN piCard = INTEGER(CardKind:Moat).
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

    /* The victory points a card is worth at the end of the game (a curse is minus 1), 0 for any other card. */
    METHOD PUBLIC STATIC INTEGER Points(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Estate THEN RETURN 1.
            WHEN CardKind:Duchy THEN RETURN 3.
            WHEN CardKind:Province THEN RETURN 6.
            WHEN CardKind:Curse THEN RETURN -1.
            OTHERWISE RETURN 0.
        END CASE.
    END METHOD.

    /* The tone row of the card's frame: the most specific type wins, so an attack has the Attack frame and a reaction the Reaction frame,
       whatever else they are. */
    METHOD PUBLIC STATIC DominionRow FrameRow(INPUT piCard AS INTEGER):
        IF IsAttack(piCard) THEN RETURN DominionRow:Attack.
        IF IsReaction(piCard) THEN RETURN DominionRow:Reaction.
        CASE TypeOf(piCard):
            WHEN CardType:TreasureCard THEN RETURN DominionRow:Treasure.
            WHEN CardType:VictoryCard THEN RETURN DominionRow:Victory.
            WHEN CardType:CurseCard THEN RETURN DominionRow:Curse.
            OTHERWISE RETURN DominionRow:Action.
        END CASE.
    END METHOD.

    /* The word of the card's frame type on a table card: TREASURE, VICTORY, ACTION, ATTACK, REACTION or CURSE. */
    METHOD PUBLIC STATIC CHARACTER FrameWord(INPUT piCard AS INTEGER):
        RETURN CAPS(STRING(FrameRow(piCard))).
    END METHOD.

    /* Every type of the card, in the order the zoom card shows them, as a comma list of the type names: "TREASURE", "VICTORY", "CURSE", "ACTION", "ACTION,ATTACK" or "ACTION,REACTION". */
    METHOD PUBLIC STATIC CHARACTER TypeNames(INPUT piCard AS INTEGER):
        CASE TypeOf(piCard):
            WHEN CardType:TreasureCard THEN RETURN "TREASURE".
            WHEN CardType:VictoryCard THEN RETURN "VICTORY".
            WHEN CardType:CurseCard THEN RETURN "CURSE".
            OTHERWISE RETURN "ACTION" + (IF IsAttack(piCard) THEN ",ATTACK" ELSE IF IsReaction(piCard) THEN ",REACTION" ELSE "").
        END CASE.
    END METHOD.

    /* What the card does, as the short line on a table card: a comma list of tokens, each "text:icon" with the icon one of coin, vp, card, action or buy, or empty for a word. For example "+1:card,+2:action" or "TRASH:,+2:". */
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
            OTHERWISE UNDO, THROW NEW GridException("No rules text for card " + STRING(piCard)).
        END CASE.
    END METHOD.

END CLASS.
