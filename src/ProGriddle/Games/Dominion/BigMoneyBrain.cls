/* The simplest computer player (an IBrain): buy money and points by how much it has, and nothing else, except for the action cards it is told to want (one of each, bought with 3 to 5 coins before the late game). It plays any action card it holds, the ones that give more actions first. Its answers are the sensible ones: reveal a Moat, gain the best card it can, and give up its worst cards first. It reads the world and never changes it. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.BigMoneyBrain FINAL IMPLEMENTS IBrain:

    VAR PRIVATE CHARACTER mWanted.

    /* pcWanted is the action cards to buy one of each, a comma list of names such as "Smithy,Militia", or empty to buy none (pure Big Money). */
    CONSTRUCTOR PUBLIC BigMoneyBrain(INPUT pcWanted AS CHARACTER):
        mWanted = pcWanted.
    END CONSTRUCTOR.

    METHOD PUBLIC INTEGER ChooseAction(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER rank.
        VAR INTEGER bestRank = 99.
        VAR INTEGER bestAt = 0.
        VAR CardZone hand = poWorld:PlayerAt(poWorld:ActiveSeat):Hand.
        DO i = 1 TO hand:Total:
            IF CardInfo:IsAction(hand:CardAt(i)) THEN
            DO:
                rank = ActionRank(hand:CardAt(i)).
                IF rank < bestRank THEN
                    ASSIGN bestRank = rank
                           bestAt = i.
            END.
        END.
        RETURN bestAt.
    END METHOD.

    METHOD PUBLIC INTEGER ChooseBuy(INPUT poWorld AS DominionWorld):
        VAR INTEGER coins = poWorld:Coins.
        VAR INTEGER golds = poWorld:PlayerAt(poWorld:ActiveSeat):OwnedCount(INTEGER(CardKind:Gold)).
        VAR INTEGER provincesLeft = poWorld:PileCount(INTEGER(CardKind:Province)).
        VAR INTEGER wanted.
        IF coins >= 8 AND golds > 0 THEN RETURN InStock(poWorld, INTEGER(CardKind:Province)).
        IF coins >= 6 THEN RETURN InStock(poWorld, (IF provincesLeft <= 3 THEN INTEGER(CardKind:Duchy) ELSE INTEGER(CardKind:Gold))).
        IF coins >= 3 AND provincesLeft > 4 THEN
        DO:
            wanted = WantedAction(poWorld, coins).
            IF wanted <> ? THEN RETURN wanted.
        END.
        IF coins >= 5 THEN RETURN InStock(poWorld, (IF provincesLeft <= 5 THEN INTEGER(CardKind:Duchy) ELSE INTEGER(CardKind:Silver))).
        IF coins >= 3 THEN RETURN InStock(poWorld, (IF provincesLeft <= 2 THEN INTEGER(CardKind:Estate) ELSE INTEGER(CardKind:Silver))).
        IF coins = 2 AND provincesLeft <= 3 THEN RETURN InStock(poWorld, INTEGER(CardKind:Estate)).
        RETURN ?.
    END METHOD.

    METHOD PUBLIC CHARACTER Answer(INPUT poWorld AS DominionWorld):
        VAR PendingChoice asked = poWorld:Pending.
        CASE asked:Kind:
            WHEN ChoiceKind:PickOption THEN RETURN "1".
            WHEN ChoiceKind:PickFromSupply THEN RETURN STRING(BestGain(poWorld, asked:Allowance)).
            OTHERWISE RETURN WorstCards(poWorld, asked).
        END CASE.
    END METHOD.

    /* The card, or unknown when its pile is empty. */
    METHOD PRIVATE INTEGER InStock(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        IF poWorld:PileCount(piCard) > 0 THEN RETURN piCard.
        RETURN ?.
    END METHOD.

    /* The first wanted action card that the player has none of yet, costs no more than the coins, and has a pile. */
    METHOD PRIVATE INTEGER WantedAction(INPUT poWorld AS DominionWorld, INPUT piCoins AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER card.
        IF LENGTH(TRIM(mWanted)) = 0 THEN RETURN ?.
        DO i = 1 TO NUM-ENTRIES(mWanted):
            card = INTEGER(CardKind:GetEnum(TRIM(ENTRY(i, mWanted)))).
            IF CardInfo:Cost(card) <= piCoins AND poWorld:PileCount(card) > 0
               AND poWorld:PlayerAt(poWorld:ActiveSeat):OwnedCount(card) < 1 THEN RETURN card.
        END.
        RETURN ?.
    END METHOD.

    /* Which action to play first: the ones that give more actions, so the rest can still be played. */
    METHOD PRIVATE INTEGER ActionRank(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Village THEN RETURN 1.
            WHEN CardKind:Market THEN RETURN 2.
            WHEN CardKind:Cellar THEN RETURN 3.
            OTHERWISE RETURN 4.
        END CASE.
    END METHOD.

    /* How much the player wants to keep a card: curses and victory cards the least, then copper, actions, silver and gold. */
    METHOD PRIVATE INTEGER Worth(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Curse THEN RETURN 0.
            WHEN CardKind:Estate OR WHEN CardKind:Duchy OR WHEN CardKind:Province THEN RETURN 1.
            WHEN CardKind:Copper THEN RETURN 2.
            WHEN CardKind:Silver THEN RETURN 4.
            WHEN CardKind:Gold THEN RETURN 5.
            OTHERWISE RETURN 3.
        END CASE.
    END METHOD.

    /* The best card a gain can take costing at most piAllowance: a Province, then Gold, Silver, Copper, Estate, then whatever pile has a card. */
    METHOD PRIVATE INTEGER BestGain(INPUT poWorld AS DominionWorld, INPUT piAllowance AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER card.
        DO i = 1 TO 5:
            CASE i:
                WHEN 1 THEN card = INTEGER(CardKind:Province).
                WHEN 2 THEN card = INTEGER(CardKind:Gold).
                WHEN 3 THEN card = INTEGER(CardKind:Silver).
                WHEN 4 THEN card = INTEGER(CardKind:Copper).
                OTHERWISE card = INTEGER(CardKind:Estate).
            END CASE.
            IF poWorld:PileCount(card) > 0 AND CardInfo:Cost(card) <= piAllowance THEN RETURN card.
        END.
        DO i = 1 TO poWorld:SupplyTotal:
            IF poWorld:PileCount(poWorld:SupplyCardAt(i)) > 0 AND CardInfo:Cost(poWorld:SupplyCardAt(i)) <= piAllowance THEN RETURN poWorld:SupplyCardAt(i).
        END.
        UNDO, THROW NEW GridException("There is nothing to gain").
    END METHOD.

    /* The hand positions to give up: the fewest allowed, the worst cards first, and when more are allowed also any card worth no more than a victory card. */
    METHOD PRIVATE CHARACTER WorstCards(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER k.
        VAR INTEGER i.
        VAR INTEGER best.
        VAR INTEGER bestWorth.
        VAR CHARACTER picks = "".
        VAR CardZone hand = poWorld:PlayerAt(poAsked:Seat):Hand.
        DO k = 1 TO poAsked:MaxPicks:
            best = 0.
            bestWorth = 99.
            DO i = 1 TO hand:Total:
                IF LOOKUP(STRING(i), picks) = 0 AND Worth(hand:CardAt(i)) < bestWorth THEN
                    ASSIGN best = i
                           bestWorth = Worth(hand:CardAt(i)).
            END.
            IF best = 0 THEN LEAVE.
            IF k > poAsked:MinPicks AND bestWorth > 1 THEN LEAVE.
            picks = picks + (IF picks = "" THEN "" ELSE ",") + STRING(best).
        END.
        RETURN picks.
    END METHOD.

END CLASS.
