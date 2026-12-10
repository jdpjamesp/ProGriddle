/* The simplest computer player (an IBrain): buy money and points by how much it has, and nothing else, except for the action cards it is told to want (one of each, bought with 3 to 5 coins before the late game). It plays any action card it holds, the ones that give more actions first. Its answers to cards' questions are the sensible ones: reveal a Moat, gain the best card it can, give up its worst cards first, take the better of two treasures, thin the deck with a Chapel without leaving it short of money, double the strongest action with a Throne Room, and so on for each card that asks. It reads the world and never changes it. */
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
        VAR INTEGER card.
        DO i = 1 TO poWorld:ReachTotal(poWorld:ActiveSeat):
            card = poWorld:CardInReach(poWorld:ActiveSeat, i).
            IF CardInfo:IsAction(card) AND NOT WouldWaste(poWorld, card) THEN
            DO:
                rank = ActionRank(card).
                IF rank < bestRank THEN
                    ASSIGN bestRank = rank
                           bestAt = i.
            END.
        END.
        RETURN bestAt.
    END METHOD.

    /* True for a card better left in hand. A card that takes Debt, when it would leave more than 4 owing: played on and on, the Debt is never
       paid off and nothing can be bought again (and none at all when NoDebtNow). And a card that would eat what little deck there is: some cards must trash one, and playing them
       on and on leaves nothing to win with. */
    METHOD PUBLIC LOGICAL WouldWaste(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        VAR INTEGER takes = DebtOfPlaying(piCard).
        /* a Riverboat plays its passenger next turn, Debt and all */
        IF piCard = INTEGER(CardKind:Riverboat) AND poWorld:BoatCard <> ? THEN takes = DebtOfPlaying(poWorld:BoatCard).
        IF takes > 0 AND (poWorld:PlayerAt(poWorld:ActiveSeat):Debt + takes > 4 OR NoDebtNow(poWorld, poWorld:ActiveSeat)) THEN RETURN TRUE.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):OwnedTotal() >= 8 THEN RETURN FALSE.
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:RiceBroker OR WHEN CardKind:Change OR WHEN CardKind:Remodel OR WHEN CardKind:Tanuki THEN RETURN TRUE.
            OTHERWISE RETURN FALSE.
        END CASE.
    END METHOD.

    METHOD PRIVATE INTEGER DebtOfPlaying(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:RootCellar THEN RETURN 3.
            WHEN CardKind:Craftsman OR WHEN CardKind:ImperialEnvoy THEN RETURN 2.
            WHEN CardKind:Litter THEN RETURN 1.
            OTHERWISE RETURN 0.
        END CASE.
    END METHOD.

    /* The Copper, Silver and Gold a player owns. */
    METHOD PUBLIC INTEGER Treasures(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR DominionPlayer who = poWorld:PlayerAt(piSeat).
        RETURN who:OwnedCount(INTEGER(CardKind:Copper)) + who:OwnedCount(INTEGER(CardKind:Silver)) + who:OwnedCount(INTEGER(CardKind:Gold)).
    END METHOD.

    /* True when Debt may never be paid off: there is no Treasure to pay it with, or the Prophecy is Panic, under which every Treasure goes
       back to its pile once spent. */
    METHOD PUBLIC LOGICAL NoDebtNow(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        IF poWorld:Prophecy <> ? THEN
            IF poWorld:Prophecy = INTEGER(ProphecyKind:Panic) THEN RETURN TRUE.
        RETURN Treasures(poWorld, piSeat) = 0.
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

    /* This player knows nothing of Events. */
    METHOD PUBLIC INTEGER ChooseEvent(INPUT poWorld AS DominionWorld):
        RETURN ?.
    END METHOD.

    METHOD PUBLIC CHARACTER Answer(INPUT poWorld AS DominionWorld):
        VAR PendingChoice asked = poWorld:Pending.
        CASE asked:Kind:
            WHEN ChoiceKind:PickOption THEN
            DO:
                IF asked:Source = INTEGER(CardKind:Kitsune) THEN RETURN KitsunePicks(poWorld).
                RETURN YesOrNo(poWorld, asked).
            END.
            WHEN ChoiceKind:PickFromSupply THEN RETURN STRING(BestGain(poWorld, asked)).
            WHEN ChoiceKind:PickFromDiscard THEN RETURN BestFromDiscard(poWorld, asked).
            OTHERWISE RETURN FromHand(poWorld, asked).
        END CASE.
    END METHOD.

    /* The hand positions to answer with. */
    METHOD PRIVATE CHARACTER FromHand(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        CASE CardKind:GetEnum(poAsked:Source):
            WHEN CardKind:ThroneRoom THEN RETURN BestDouble(poWorld, poAsked).
            WHEN CardKind:EventAsk THEN RETURN EventPicks(poWorld, poAsked).
            WHEN CardKind:Mine THEN RETURN TreasureToUpgrade(poWorld, poAsked).
            WHEN CardKind:Moneylender THEN RETURN FirstAllowed(poWorld, poAsked).
            WHEN CardKind:Chapel THEN RETURN ChapelPicks(poWorld, poAsked:Seat, poAsked:MaxPicks).
            WHEN CardKind:RiceBroker THEN RETURN BrokerPick(poWorld, poAsked).
            WHEN CardKind:RiverShrine OR WHEN CardKind:MountainShrine THEN RETURN ChapelPicks(poWorld, poAsked:Seat, poAsked:MaxPicks).
            WHEN CardKind:RusticVillage THEN RETURN TwoDeadCards(poWorld, poAsked:Seat).
            WHEN CardKind:Artisan THEN RETURN DeadActionOrWorst(poWorld, poAsked).
            OTHERWISE RETURN WorstCards(poWorld, poAsked).
        END CASE.
    END METHOD.

    /* The cards of the hand an Event asks for. The stage of its question is the Event's number times ten plus the step. */
    METHOD PRIVATE CHARACTER EventPicks(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        CASE EventKind:GetEnum(INTEGER(TRUNCATE(poAsked:Stage / 10, 0))):
            WHEN EventKind:Practice THEN RETURN BestDouble(poWorld, poAsked).
            WHEN EventKind:Kintsugi THEN RETURN RisingSense:KintsugiPick(poWorld, poAsked:Seat).
            WHEN EventKind:Asceticism OR WHEN EventKind:SeaTrade THEN RETURN ChapelPicks(poWorld, poAsked:Seat, poAsked:MaxPicks).
            OTHERWISE RETURN WorstCards(poWorld, poAsked).
        END CASE.
    END METHOD.

    /* For a Harbinger: the card of the discard pile that is worth most, or none when everything in it is a victory card or a Curse. */
    METHOD PRIVATE CHARACTER BestFromDiscard(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR INTEGER best = ?.
        VAR INTEGER bestWorth = 1.
        VAR CardZone pile = poWorld:PlayerAt(poAsked:Seat):Discard.
        DO i = 1 TO pile:Total:
            IF Worth(pile:CardAt(i)) > bestWorth THEN
                ASSIGN best = pile:CardAt(i)
                       bestWorth = Worth(pile:CardAt(i)).
        END.
        RETURN (IF best = ? THEN "" ELSE STRING(best)).
    END METHOD.

    /* For an Artisan: an action that cannot be played this turn goes back on the deck for the next, otherwise the card worth least. */
    METHOD PRIVATE CHARACTER DeadActionOrWorst(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR CardZone hand = poWorld:PlayerAt(poAsked:Seat):Hand.
        IF poWorld:Actions < 1 THEN
            DO i = 1 TO hand:Total:
                IF CardInfo:IsAction(hand:CardAt(i)) THEN RETURN STRING(i).
            END.
        RETURN WorstCards(poWorld, poAsked).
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
            /* three cards are better lost than a Curse gained, while there are Curses */
            WHEN CardKind:SicknessAsk THEN RETURN (IF poWorld:PileCount(INTEGER(CardKind:Curse)) > 0 THEN "2" ELSE "1").
            WHEN CardKind:SnakeWitch THEN RETURN (IF poWorld:PileCount(INTEGER(CardKind:Curse)) > 0 THEN "1" ELSE "2").
            /* a Gold early on is worth the Debt, but not on top of Debt already owed */
            WHEN CardKind:GoldMine THEN
                RETURN (IF NOT NoDebtNow(poWorld, poAsked:Seat) AND poWorld:PlayerAt(poAsked:Seat):Debt = 0 AND poWorld:PileCount(INTEGER(CardKind:Province)) > 4
                           AND poWorld:PlayerAt(poAsked:Seat):OwnedCount(INTEGER(CardKind:Gold)) < 3 THEN "1" ELSE "2").
            OTHERWISE RETURN "1".
        END CASE.
    END METHOD.

    /* For a Kitsune: the Curse while there are any, with Actions when there are cards waiting for them and Coins when not. */
    METHOD PRIVATE CHARACTER KitsunePicks(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER waiting.
        VAR CardZone hand = poWorld:PlayerAt(poWorld:ActiveSeat):Hand.
        DO i = 1 TO hand:Total:
            IF CardInfo:IsAction(hand:CardAt(i)) THEN waiting = waiting + 1.
        END.
        IF waiting > poWorld:Actions THEN RETURN (IF poWorld:PileCount(INTEGER(CardKind:Curse)) > 0 THEN "1,3" ELSE "1,2").
        RETURN (IF poWorld:PileCount(INTEGER(CardKind:Curse)) > 0 THEN "2,3" ELSE "2,4").
    END METHOD.

    /* Two cards that are no use in hand, for a Rustic Village to swap, or empty. */
    METHOD PRIVATE CHARACTER TwoDeadCards(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR INTEGER i.
        VAR CHARACTER picks = "".
        VAR CardZone hand = poWorld:PlayerAt(piSeat):Hand.
        DO i = 1 TO hand:Total:
            IF Worth(hand:CardAt(i)) <= 1 THEN picks = picks + (IF picks = "" THEN "" ELSE ",") + STRING(i).
            IF NUM-ENTRIES(picks) = 2 THEN RETURN picks.
        END.
        RETURN "".
    END METHOD.

    /* For a Rice Broker: an Action that will not get played (+5 cards), else a Copper (+2), else the worst card. */
    METHOD PRIVATE CHARACTER BrokerPick(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR INTEGER actions.
        VAR INTEGER spare.
        VAR INTEGER copper.
        VAR CardZone hand = poWorld:PlayerAt(poAsked:Seat):Hand.
        DO i = 1 TO hand:Total:
            IF CardInfo:IsAction(hand:CardAt(i)) THEN
                ASSIGN actions = actions + 1
                       spare = i.
        END.
        IF actions > poWorld:Actions THEN RETURN STRING(spare).
        copper = hand:FindCard(INTEGER(CardKind:Copper)).
        IF copper > 0 THEN RETURN STRING(copper).
        RETURN WorstCards(poWorld, poAsked).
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

    /* The action a Throne Room does most with, when played twice: the ones that curse and draw first. The dearest is not always the one. */
    METHOD PRIVATE CHARACTER BestDouble(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR INTEGER rank.
        VAR INTEGER bestAt.
        VAR INTEGER bestRank = 99.
        VAR INTEGER card.
        DO i = 1 TO poWorld:ReachTotal(poAsked:Seat):
            card = poWorld:CardInReach(poAsked:Seat, i).
            IF NOT poAsked:Allows(card) OR WouldWaste(poWorld, card) THEN NEXT.
            rank = DoubleRank(card).
            IF rank < bestRank THEN
                ASSIGN bestRank = rank
                       bestAt = i.
        END.
        RETURN (IF bestAt = 0 THEN "" ELSE STRING(bestAt)).
    END METHOD.

    METHOD PRIVATE INTEGER DoubleRank(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Witch THEN RETURN 1.
            WHEN CardKind:CouncilRoom THEN RETURN 2.
            WHEN CardKind:Smithy THEN RETURN 3.
            WHEN CardKind:Laboratory THEN RETURN 4.
            WHEN CardKind:Festival THEN RETURN 5.
            WHEN CardKind:Market THEN RETURN 6.
            WHEN CardKind:Militia THEN RETURN 7.
            WHEN CardKind:Adventurer THEN RETURN 8.
            WHEN CardKind:Village THEN RETURN 9.
            /* a second Chapel often has to trash cards worth keeping */
            WHEN CardKind:Chapel THEN RETURN 30.
            OTHERWISE RETURN 20.
        END CASE.
    END METHOD.

    /* For a Mine: a Silver (into a Gold), else a Copper (into a Silver). A Gold is left alone. */
    METHOD PRIVATE CHARACTER TreasureToUpgrade(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR CardZone hand = poWorld:PlayerAt(poAsked:Seat):Hand.
        VAR INTEGER pickedAt = hand:FindCard(INTEGER(CardKind:Silver)).
        IF pickedAt = 0 OR poWorld:PileCount(INTEGER(CardKind:Gold)) = 0 THEN pickedAt = hand:FindCard(INTEGER(CardKind:Copper)).
        RETURN (IF pickedAt = 0 THEN "" ELSE STRING(pickedAt)).
    END METHOD.

    /* The hand positions a Chapel trashes, at most piMax of them: every Curse and, while the game is young, the Estates, and then Coppers as long
       as the deck keeps more than 6 coins of treasure. When the hand has 5 coins or more, those are kept to buy with, unless three cards are
       going anyway. Empty when there is nothing to trash. */
    METHOD PUBLIC CHARACTER ChapelPicks(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER, INPUT piMax AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER card.
        VAR INTEGER taken.
        VAR INTEGER money.
        VAR INTEGER inHand.
        VAR INTEGER keep.
        VAR CHARACTER picks = "".
        VAR DominionPlayer who = poWorld:PlayerAt(piSeat).
        money = who:OwnedCount(INTEGER(CardKind:Copper)) + 2 * who:OwnedCount(INTEGER(CardKind:Silver)) + 3 * who:OwnedCount(INTEGER(CardKind:Gold)).
        DO i = 1 TO who:Hand:Total:
            card = who:Hand:CardAt(i).
            inHand = inHand + CardInfo:Coins(card).
            IF taken < piMax AND (card = INTEGER(CardKind:Curse)
               OR (card = INTEGER(CardKind:Estate) AND poWorld:PileCount(INTEGER(CardKind:Province)) > 4)) THEN
                ASSIGN picks = picks + (IF taken = 0 THEN "" ELSE ",") + STRING(i)
                       taken = taken + 1.
        END.
        keep = (IF inHand >= 5 AND taken < 3 THEN 5 ELSE 0).
        DO i = 1 TO who:Hand:Total:
            IF taken >= piMax OR money <= 6 OR inHand - 1 < keep THEN LEAVE.
            IF who:Hand:CardAt(i) <> INTEGER(CardKind:Copper) THEN NEXT.
            ASSIGN picks = picks + (IF taken = 0 THEN "" ELSE ",") + STRING(i)
                   taken = taken + 1
                   money = money - 1
                   inHand = inHand - 1.
        END.
        RETURN picks.
    END METHOD.

    /* True when a Gardens is worth taking: the game is well on and the deck is big enough for it to score 2 or more. */
    METHOD PUBLIC LOGICAL WantsGardens(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        RETURN poWorld:PileCount(INTEGER(CardKind:Gardens)) > 0 AND poWorld:PileCount(INTEGER(CardKind:Province)) <= 6
               AND poWorld:PlayerAt(piSeat):OwnedTotal() >= 20.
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
            IF poWorld:CostsUpTo(card, piCoins) AND poWorld:PileCount(card) > 0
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
            WHEN CardKind:Litter THEN RETURN 1.
            WHEN CardKind:RusticVillage OR WHEN CardKind:Daimyo THEN RETURN 1.
            WHEN CardKind:Alley OR WHEN CardKind:SnakeWitch OR WHEN CardKind:TeaHouse OR WHEN CardKind:Poet THEN RETURN 2.
            WHEN CardKind:Harbinger OR WHEN CardKind:Merchant OR WHEN CardKind:Poacher THEN RETURN 2.
            WHEN CardKind:Artist OR WHEN CardKind:Aristocrat OR WHEN CardKind:GoldMine OR WHEN CardKind:RootCellar OR WHEN CardKind:RiceBroker THEN RETURN 2.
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
            WHEN CardKind:Gold OR WHEN CardKind:Rice THEN RETURN 5.
            OTHERWISE RETURN 3.
        END CASE.
    END METHOD.

    /* The best card the question lets a gain take: a Province, then Gold, then with 5 to spend a Witch, Laboratory or Market, then late in the
       game a Gardens, then Silver, Copper, Estate, then whatever pile has a card. */
    METHOD PRIVATE INTEGER BestGain(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR INTEGER card.
        DO i = 1 TO 9:
            /* an Action, when that is what is asked for and none of the favourites will do */
            IF i = 8 THEN
            DO:
                card = FavouriteAction(poWorld, poAsked).
                IF card <> ? THEN RETURN card.
            END.
            CASE i:
                WHEN 1 THEN card = INTEGER(CardKind:Province).
                WHEN 2 THEN card = INTEGER(CardKind:Gold).
                WHEN 3 THEN card = INTEGER(CardKind:Witch).
                WHEN 4 THEN card = INTEGER(CardKind:Laboratory).
                WHEN 5 THEN card = INTEGER(CardKind:Market).
                WHEN 6 THEN card = INTEGER(CardKind:Gardens).
                WHEN 7 THEN card = INTEGER(CardKind:Silver).
                WHEN 8 THEN card = INTEGER(CardKind:Copper).
                OTHERWISE card = INTEGER(CardKind:Estate).
            END CASE.
            IF card = INTEGER(CardKind:Gardens) AND NOT WantsGardens(poWorld, poAsked:Seat) THEN NEXT.
            /* a Change into a Province early would be paid for over many turns */
            IF card = INTEGER(CardKind:Province) AND poAsked:Source = INTEGER(CardKind:Change)
               AND poWorld:PileCount(card) > 4 THEN NEXT.
            IF Gainable(poWorld, poAsked, card) THEN RETURN card.
        END.
        DO i = 1 TO poWorld:SupplyTotal:
            IF Gainable(poWorld, poAsked, poWorld:SupplyCardAt(i)) THEN RETURN poWorld:SupplyCardAt(i).
        END.
        UNDO, THROW NEW GridException("There is nothing to gain").
    END METHOD.

    /* The first of the better Actions the question lets a gain take, those that give an action back first, or unknown. */
    METHOD PRIVATE INTEGER FavouriteAction(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice):
        VAR INTEGER i.
        VAR INTEGER card.
        VAR CHARACTER favourites = "Samurai,Kitsune,TeaHouse,Festival,Poet,Alley,RusticVillage,Village,Smithy,Militia,Ninja,CouncilRoom,ImperialEnvoy,Artisan".
        DO i = 1 TO NUM-ENTRIES(favourites):
            card = INTEGER(CardKind:GetEnum(ENTRY(i, favourites))).
            IF Gainable(poWorld, poAsked, card) THEN RETURN card.
        END.
        RETURN ?.
    END METHOD.

    METHOD PRIVATE LOGICAL Gainable(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT piCard AS INTEGER):
        RETURN poWorld:Choosable(poAsked, piCard).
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
