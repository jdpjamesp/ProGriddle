/* The simplest computer player (an IBrain): buy money and points by how much it has, and nothing else, except for the action cards it is told to want (one of each, bought with 3 to 5 coins before the late game). It plays any action card it holds, the ones that give more actions first. Its answers to cards' questions are the sensible ones: reveal a Moat, gain the best card it can, give up its worst cards first, take the better of two treasures, and so on for each card that asks. It reads the world and never changes it. */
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
            WHEN ChoiceKind:PickOption THEN RETURN YesOrNo(poWorld, asked).
            WHEN ChoiceKind:PickFromSupply THEN RETURN STRING(BestGain(poWorld, asked)).
            OTHERWISE RETURN FromHand(poWorld, asked).
        END CASE.
    END METHOD.

    /* The hand positions to answer with. */
    METHOD PRIVATE CHARACTER FromHand(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        CASE CardKind:GetEnum(poAsked:Source):
            WHEN CardKind:ThroneRoom THEN RETURN BestAction(poWorld, poAsked).
            WHEN CardKind:Mine THEN RETURN TreasureToUpgrade(poWorld, poAsked).
            WHEN CardKind:Moneylender THEN RETURN FirstAllowed(poWorld, poAsked).
            WHEN CardKind:Chapel THEN RETURN Clutter(poWorld, poAsked).
            OTHERWISE RETURN WorstCards(poWorld, poAsked).
        END CASE.
    END METHOD.

    /* The option to take: 1 is yes. */
    METHOD PRIVATE CHARACTER YesOrNo(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER card.
        CASE CardKind:GetEnum(poAsked:Source):
            /* an Action it will have no action to play is only in the way */
            WHEN CardKind:Library THEN RETURN (IF poWorld:Actions < 1 THEN "1" ELSE "2").
            /* my own bad card goes, another player's bad card stays */
            WHEN CardKind:Spy THEN
            DO:
                card = INTEGER(poAsked:Shown).
                RETURN (IF (Worth(card) <= 2) = (poAsked:Stage = 1) THEN "1" ELSE "2").
            END.
            WHEN CardKind:Thief THEN
            DO:
                IF poAsked:Stage = 1 THEN
                    RETURN (IF CardInfo:Cost(INTEGER(ENTRY(1, poAsked:Shown))) >= CardInfo:Cost(INTEGER(ENTRY(2, poAsked:Shown))) THEN "1" ELSE "2").
                RETURN (IF INTEGER(poAsked:Shown) = INTEGER(CardKind:Copper) THEN "2" ELSE "1").
            END.
            OTHERWISE RETURN "1".
        END CASE.
    END METHOD.

    /* The hand position of the first card the question allows, or empty. */
    METHOD PRIVATE CHARACTER FirstAllowed(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR CardZone hand = poWorld:PlayerAt(poAsked:Seat):Hand.
        DO i = 1 TO hand:Total:
            IF poAsked:Allows(hand:CardAt(i)) THEN RETURN STRING(i).
        END.
        RETURN "".
    END METHOD.

    /* The dearest action in hand, for a Throne Room. */
    METHOD PRIVATE CHARACTER BestAction(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR INTEGER bestAt.
        VAR INTEGER bestCost = -1.
        VAR CardZone hand = poWorld:PlayerAt(poAsked:Seat):Hand.
        DO i = 1 TO hand:Total:
            IF poAsked:Allows(hand:CardAt(i)) AND CardInfo:Cost(hand:CardAt(i)) > bestCost THEN
                ASSIGN bestAt = i
                       bestCost = CardInfo:Cost(hand:CardAt(i)).
        END.
        RETURN (IF bestAt = 0 THEN "" ELSE STRING(bestAt)).
    END METHOD.

    /* For a Mine: a Silver (into a Gold), else a Copper (into a Silver). A Gold is left alone. */
    METHOD PRIVATE CHARACTER TreasureToUpgrade(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR CardZone hand = poWorld:PlayerAt(poAsked:Seat):Hand.
        VAR INTEGER pickedAt = hand:FindCard(INTEGER(CardKind:Silver)).
        IF pickedAt = 0 OR poWorld:PileCount(INTEGER(CardKind:Gold)) = 0 THEN pickedAt = hand:FindCard(INTEGER(CardKind:Copper)).
        RETURN (IF pickedAt = 0 THEN "" ELSE STRING(pickedAt)).
    END METHOD.

    /* For a Chapel: every Curse, Estates while the game is young, and Coppers while enough money is left without them. */
    METHOD PRIVATE CHARACTER Clutter(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR INTEGER card.
        VAR INTEGER taken.
        VAR INTEGER money.
        VAR LOGICAL goes.
        VAR CHARACTER picks = "".
        VAR DominionPlayer who = poWorld:PlayerAt(poAsked:Seat).
        money = who:OwnedCount(INTEGER(CardKind:Copper)) + 2 * who:OwnedCount(INTEGER(CardKind:Silver)) + 3 * who:OwnedCount(INTEGER(CardKind:Gold)).
        DO i = 1 TO who:Hand:Total:
            IF taken >= poAsked:MaxPicks THEN LEAVE.
            card = who:Hand:CardAt(i).
            goes = card = INTEGER(CardKind:Curse)
                   OR (card = INTEGER(CardKind:Estate) AND poWorld:PileCount(INTEGER(CardKind:Province)) > 4)
                   OR (card = INTEGER(CardKind:Copper) AND money > 6).
            IF NOT goes THEN NEXT.
            IF card = INTEGER(CardKind:Copper) THEN money = money - 1.
            picks = picks + (IF picks = "" THEN "" ELSE ",") + STRING(i).
            taken = taken + 1.
        END.
        RETURN picks.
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
            WHEN CardKind:Festival OR WHEN CardKind:Laboratory OR WHEN CardKind:Spy THEN RETURN 2.
            WHEN CardKind:ThroneRoom THEN RETURN 3.
            OTHERWISE RETURN 4.
        END CASE.
    END METHOD.

    /* How much the player wants to keep a card: curses and victory cards the least, then copper, actions, silver and gold. */
    METHOD PRIVATE INTEGER Worth(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Curse THEN RETURN 0.
            WHEN CardKind:Estate OR WHEN CardKind:Duchy OR WHEN CardKind:Province OR WHEN CardKind:Gardens THEN RETURN 1.
            WHEN CardKind:Copper THEN RETURN 2.
            WHEN CardKind:Silver THEN RETURN 4.
            WHEN CardKind:Gold THEN RETURN 5.
            OTHERWISE RETURN 3.
        END CASE.
    END METHOD.

    /* The best card the question lets a gain take: a Province, then Gold, then with 5 to spend a Witch, Laboratory or Market, then Silver,
       Copper, Estate, then whatever pile has a card. */
    METHOD PRIVATE INTEGER BestGain(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR INTEGER card.
        DO i = 1 TO 8:
            CASE i:
                WHEN 1 THEN card = INTEGER(CardKind:Province).
                WHEN 2 THEN card = INTEGER(CardKind:Gold).
                WHEN 3 THEN card = INTEGER(CardKind:Witch).
                WHEN 4 THEN card = INTEGER(CardKind:Laboratory).
                WHEN 5 THEN card = INTEGER(CardKind:Market).
                WHEN 6 THEN card = INTEGER(CardKind:Silver).
                WHEN 7 THEN card = INTEGER(CardKind:Copper).
                OTHERWISE card = INTEGER(CardKind:Estate).
            END CASE.
            IF Gainable(poWorld, poAsked, card) THEN RETURN card.
        END.
        DO i = 1 TO poWorld:SupplyTotal:
            IF Gainable(poWorld, poAsked, poWorld:SupplyCardAt(i)) THEN RETURN poWorld:SupplyCardAt(i).
        END.
        UNDO, THROW NEW GridException("There is nothing to gain").
    END METHOD.

    METHOD PRIVATE LOGICAL Gainable(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT piCard AS INTEGER):
        RETURN poWorld:PileCount(piCard) > 0 AND CardInfo:Cost(piCard) <= poAsked:Allowance AND poAsked:Allows(piCard).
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
                IF LOOKUP(STRING(i), picks) = 0 AND poAsked:Allows(hand:CardAt(i)) AND Worth(hand:CardAt(i)) < bestWorth THEN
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
