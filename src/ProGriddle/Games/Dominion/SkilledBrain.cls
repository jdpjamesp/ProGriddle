/* A computer player (an IBrain) with a strength from 0 to 100. At 100 it plays a sound game: money first, a few drawing and attacking cards in
   proportion to the size of its deck, victory cards at the right time, and never ending the game while it is behind. Where there is no Militia or
   Smithy to open with it takes one Chapel and thins its deck, and late in the game a big deck makes it buy Gardens. Below that it slips, the
   more often the lower it is: instead of the sound buy it takes any card it can pay for (or nothing), and now and then it plays whatever
   action comes first in its hand. At 0 that is about two buys in three. Its answers to cards' questions are those of BigMoneyBrain. The slips
   come from the random source given; at 100 it uses none. It reads the world and never changes it.
   In a Rising Sun game it also buys Events and makes use of the Prophecy (RisingSense), unless RisingWise is switched off, which is for
   measuring what that is worth. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SkilledBrain FINAL IMPLEMENTS IBrain:

    VAR PRIVATE IRandom mDice.
    VAR PRIVATE BigMoneyBrain mAnswers.

    DEFINE PUBLIC PROPERTY Skill AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY RisingWise AS LOGICAL NO-UNDO INITIAL TRUE
        GET.
        SET.

    CONSTRUCTOR PUBLIC SkilledBrain(INPUT piSkill AS INTEGER, INPUT poDice AS IRandom):
        IF piSkill < 0 OR piSkill > 100 THEN UNDO, THROW NEW GridException("A skill is 0 to 100, not " + STRING(piSkill)).
        IF NOT VALID-OBJECT(poDice) THEN UNDO, THROW NEW GridException("A skilled player needs a random source").
        Skill = piSkill.
        mDice = poDice.
        mAnswers = NEW BigMoneyBrain("").
    END CONSTRUCTOR.

    /* The chance in a hundred that a buy is a slip. */
    METHOD PUBLIC INTEGER SlipChance():
        RETURN INTEGER(TRUNCATE((100 - Skill) * 65 / 100, 0)).
    END METHOD.

    METHOD PUBLIC INTEGER ChooseAction(INPUT poWorld AS DominionWorld):
        VAR CardZone hand = poWorld:PlayerAt(poWorld:ActiveSeat):Hand.
        VAR INTEGER i.
        VAR INTEGER rank.
        VAR INTEGER bestRank = 99.
        VAR INTEGER bestAt = 0.
        VAR INTEGER card.
        IF Slips(3) THEN
            DO i = 1 TO poWorld:ReachTotal(poWorld:ActiveSeat):
                IF CardInfo:IsAction(poWorld:CardInReach(poWorld:ActiveSeat, i)) AND NOT mAnswers:WouldWaste(poWorld, poWorld:CardInReach(poWorld:ActiveSeat, i)) THEN RETURN i.
            END.
        DO i = 1 TO poWorld:ReachTotal(poWorld:ActiveSeat):
            card = poWorld:CardInReach(poWorld:ActiveSeat, i).
            IF CardInfo:IsAction(card) AND NOT mAnswers:WouldWaste(poWorld, card) THEN
            DO:
                rank = PlayRank(hand, card).
                /* a Chapel goes before the lesser actions when it would trash two cards or more, and after everything when not */
                IF card = INTEGER(CardKind:Chapel) THEN
                    rank = (IF NUM-ENTRIES(mAnswers:ChapelPicks(poWorld, poWorld:ActiveSeat, 4)) >= 2 THEN 7 ELSE 25).
                IF rank < bestRank THEN
                    ASSIGN bestRank = rank
                           bestAt = i.
            END.
        END.
        RETURN bestAt.
    END METHOD.

    METHOD PUBLIC INTEGER ChooseBuy(INPUT poWorld AS DominionWorld):
        VAR INTEGER wanted.
        IF Slips(1) THEN RETURN AnyAffordable(poWorld).
        wanted = SoundBuy(poWorld).
        IF wanted <> ? AND LosesByEnding(poWorld, wanted) THEN
        DO:
            /* take something that leaves the game going */
            wanted = FirstOf(poWorld, "Duchy,Gold,Silver,Estate").
            IF wanted <> ? AND LosesByEnding(poWorld, wanted) THEN wanted = ?.
        END.
        RETURN wanted.
    END METHOD.

    METHOD PUBLIC INTEGER ChooseEvent(INPUT poWorld AS DominionWorld):
        IF NOT RisingWise OR poWorld:EventTotal = 0 THEN RETURN ?.
        IF Slips(1) THEN RETURN ?.
        RETURN RisingSense:ChooseEvent(poWorld, SoundBuy(poWorld)).
    END METHOD.

    METHOD PUBLIC CHARACTER Answer(INPUT poWorld AS DominionWorld):
        RETURN mAnswers:Answer(poWorld).
    END METHOD.

    /* True when this choice is to be a slip. piPer divides the chance: playing cards is slipped less often than buying them. */
    METHOD PRIVATE LOGICAL Slips(INPUT piPer AS INTEGER):
        VAR INTEGER chance = TRUNCATE(SlipChance() / piPer, 0).
        IF chance < 1 THEN RETURN FALSE.
        RETURN mDice:NextInt(100) < chance.
    END METHOD.

    /* Any card it can pay for but a Curse, or nothing, all as likely. */
    METHOD PRIVATE INTEGER AnyAffordable(INPUT poWorld AS DominionWorld):
        VAR INTEGER[100] found.
        VAR INTEGER howMany.
        VAR INTEGER i.
        VAR INTEGER card.
        VAR INTEGER pick.
        DO i = 1 TO poWorld:SupplyTotal:
            card = poWorld:SupplyCardAt(i).
            IF card <> INTEGER(CardKind:Curse) AND poWorld:PileCount(card) > 0 AND poWorld:CostsUpTo(card, poWorld:Coins) THEN
            DO:
                howMany = howMany + 1.
                found[howMany] = card.
            END.
        END.
        pick = mDice:NextInt(howMany + 1).
        IF pick = howMany THEN RETURN ?.
        RETURN found[pick + 1].
    END METHOD.

    /* The card a sound player buys now, or unknown for none. */
    METHOD PRIVATE INTEGER SoundBuy(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        VAR INTEGER coins = poWorld:Coins.
        VAR INTEGER provincesLeft = poWorld:PileCount(INTEGER(CardKind:Province)).
        /* a few cards that use up the action: one, and one more for every 18 cards owned */
        VAR LOGICAL roomForMore.
        roomForMore = Terminals(who) < 1 + TRUNCATE(who:OwnedTotal() / 18, 0).
        IF RisingWise THEN
        DO:
            /* cards cost 1 less, so the coins go that much further */
            IF poWorld:ProphecyActive(ProphecyKind:FlourishingTrade) THEN coins = coins + 1.
            /* every Action gives one back, so more of them can be held */
            IF poWorld:ProphecyActive(ProphecyKind:GreatLeader) THEN roomForMore = Terminals(who) < 4 + TRUNCATE(who:OwnedTotal() / 18, 0).
        END.
        IF who:Turns > 40 THEN RETURN ToEndIt(poWorld).
        /* under Panic the Treasures leave the deck as they are spent, and with none left nothing more is ever bought: a Copper is free */
        IF poWorld:ProphecyActive(ProphecyKind:Panic) AND poWorld:Coins < 3 AND mAnswers:Treasures(poWorld, poWorld:ActiveSeat) < 5
           AND InStock(poWorld, "Copper") THEN
            RETURN INTEGER(CardKind:Copper).
        IF OpensWithChapel(poWorld) THEN RETURN INTEGER(CardKind:Chapel).
        IF TakesGardens(poWorld) THEN RETURN INTEGER(CardKind:Gardens).
        /* an Artist costs only Debt: it is taken when the coins in hand pay most of it */
        IF NOT mAnswers:NoDebtNow(poWorld, poWorld:ActiveSeat) AND coins >= 5 AND coins < 8 AND provincesLeft > 4 AND who:OwnedCount(INTEGER(CardKind:Artist)) < 2 AND InStock(poWorld, "Artist") THEN
            RETURN INTEGER(CardKind:Artist).
        /* one Samurai early pays for the rest of the game */
        IF coins >= 6 AND coins < 8 AND provincesLeft > 5 AND who:OwnedCount(INTEGER(CardKind:Samurai)) < 1 AND InStock(poWorld, "Samurai") THEN
            RETURN INTEGER(CardKind:Samurai).
        IF coins >= 4 AND coins < 6 AND provincesLeft > 5 AND who:OwnedCount(INTEGER(CardKind:Daimyo)) < 1 AND who:OwnedCount(INTEGER(CardKind:Kitsune)) > 0
           AND InStock(poWorld, "Daimyo") THEN
            RETURN INTEGER(CardKind:Daimyo).
        /* a Mountain Shrine costs only Debt too */
        IF NOT mAnswers:NoDebtNow(poWorld, poWorld:ActiveSeat) AND coins >= 4 AND coins < 6 AND provincesLeft > 4 AND who:OwnedCount(INTEGER(CardKind:MountainShrine)) < 1 AND InStock(poWorld, "MountainShrine") THEN
            RETURN INTEGER(CardKind:MountainShrine).
        IF coins = 7 AND provincesLeft > 4 AND who:OwnedCount(INTEGER(CardKind:Rice)) < 2 AND InStock(poWorld, "Rice") THEN
            RETURN INTEGER(CardKind:Rice).
        IF coins >= 8 THEN
        DO:
            /* a Province too early, with nothing but Copper to pay for the next one, clogs the deck */
            IF who:OwnedCount(INTEGER(CardKind:Gold)) = 0 AND who:OwnedCount(INTEGER(CardKind:Silver)) < 3 AND provincesLeft > 6 THEN
                RETURN FirstOf(poWorld, "Gold,Province").
            RETURN FirstOf(poWorld, "Province,Duchy,Gold").
        END.
        IF coins >= 6 THEN RETURN FirstOf(poWorld, (IF provincesLeft <= 4 THEN "Duchy,Gold" ELSE "Gold,Silver")).
        /* a Witch comes before anything else of its price while there are Curses to hand out */
        IF coins = 5 AND provincesLeft > 4 AND who:OwnedCount(INTEGER(CardKind:Witch)) < 2 AND InStock(poWorld, "Witch")
           AND poWorld:PileCount(INTEGER(CardKind:Curse)) > 0 THEN RETURN INTEGER(CardKind:Witch).
        IF coins = 5 THEN
        DO:
            IF provincesLeft <= 4 THEN RETURN FirstOf(poWorld, "Duchy,Silver").
            IF who:OwnedCount(INTEGER(CardKind:Kitsune)) < 2 AND InStock(poWorld, "Kitsune") THEN RETURN INTEGER(CardKind:Kitsune).
            IF who:OwnedCount(INTEGER(CardKind:TeaHouse)) < 4 AND InStock(poWorld, "TeaHouse") THEN RETURN INTEGER(CardKind:TeaHouse).
            IF who:OwnedCount(INTEGER(CardKind:Laboratory)) < 6 AND InStock(poWorld, "Laboratory") THEN RETURN INTEGER(CardKind:Laboratory).
            IF who:OwnedCount(INTEGER(CardKind:Market)) < 6 AND InStock(poWorld, "Market") THEN RETURN INTEGER(CardKind:Market).
            IF roomForMore AND InStock(poWorld, "CouncilRoom") THEN RETURN INTEGER(CardKind:CouncilRoom).
            IF roomForMore AND who:OwnedCount(INTEGER(CardKind:ImperialEnvoy)) < 2 AND InStock(poWorld, "ImperialEnvoy") THEN RETURN INTEGER(CardKind:ImperialEnvoy).
            IF who:OwnedCount(INTEGER(CardKind:GoldMine)) < 1 AND InStock(poWorld, "GoldMine") THEN RETURN INTEGER(CardKind:GoldMine).
            IF who:OwnedCount(INTEGER(CardKind:Litter)) < 2 AND InStock(poWorld, "Litter") THEN RETURN INTEGER(CardKind:Litter).
            IF roomForMore AND who:OwnedCount(INTEGER(CardKind:Ronin)) < 2 AND InStock(poWorld, "Ronin") THEN RETURN INTEGER(CardKind:Ronin).
            IF who:OwnedCount(INTEGER(CardKind:Tanuki)) < 1 AND InStock(poWorld, "Tanuki") THEN RETURN INTEGER(CardKind:Tanuki).
            RETURN FirstOf(poWorld, "Silver").
        END.
        IF coins = 4 THEN
        DO:
            IF roomForMore AND provincesLeft > 3 THEN
            DO:
                IF who:OwnedCount(INTEGER(CardKind:Militia)) < 1 AND InStock(poWorld, "Militia") THEN RETURN INTEGER(CardKind:Militia).
                IF who:OwnedCount(INTEGER(CardKind:Ninja)) < 1 AND InStock(poWorld, "Ninja") THEN RETURN INTEGER(CardKind:Ninja).
                IF who:OwnedCount(INTEGER(CardKind:Smithy)) < 2 AND InStock(poWorld, "Smithy") THEN RETURN INTEGER(CardKind:Smithy).
            END.
            IF who:OwnedCount(INTEGER(CardKind:Poet)) < 3 AND InStock(poWorld, "Poet") THEN RETURN INTEGER(CardKind:Poet).
            IF who:OwnedCount(INTEGER(CardKind:RiverShrine)) < 1 AND provincesLeft > 5 AND InStock(poWorld, "RiverShrine") THEN RETURN INTEGER(CardKind:RiverShrine).
            IF who:OwnedCount(INTEGER(CardKind:RusticVillage)) < 2 AND InStock(poWorld, "RusticVillage") THEN RETURN INTEGER(CardKind:RusticVillage).
            IF who:OwnedCount(INTEGER(CardKind:Alley)) < 2 AND InStock(poWorld, "Alley") THEN RETURN INTEGER(CardKind:Alley).
            RETURN FirstOf(poWorld, "Silver").
        END.
        IF coins = 3 AND provincesLeft > 4 AND who:OwnedCount(INTEGER(CardKind:Riverboat)) < 1 AND InStock(poWorld, "Riverboat") THEN
            RETURN INTEGER(CardKind:Riverboat).
        IF coins = 3 AND provincesLeft > 4 AND who:OwnedCount(INTEGER(CardKind:RootCellar)) < 1 AND InStock(poWorld, "RootCellar") THEN
            RETURN INTEGER(CardKind:RootCellar).
        IF coins = 3 THEN RETURN FirstOf(poWorld, (IF provincesLeft <= 2 THEN "Estate,Silver" ELSE "Silver")).
        IF coins = 2 AND provincesLeft <= 3 THEN RETURN FirstOf(poWorld, "Estate").
        IF coins = 2 AND who:OwnedCount(INTEGER(CardKind:SnakeWitch)) < 2 AND InStock(poWorld, "SnakeWitch")
           AND poWorld:PileCount(INTEGER(CardKind:Curse)) > 0 THEN RETURN INTEGER(CardKind:SnakeWitch).
        IF coins = 2 AND who:OwnedCount(INTEGER(CardKind:Fishmonger)) < 2 AND InStock(poWorld, "Fishmonger") THEN RETURN INTEGER(CardKind:Fishmonger).
        RETURN ?.
    END METHOD.

    /* For a game that has gone on far too long, as one can when the money has drained away: points if they can be paid for, and otherwise
       whatever brings a pile nearest to empty, so that three empty piles end it. */
    METHOD PRIVATE INTEGER ToEndIt(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER card.
        VAR INTEGER best = ?.
        VAR INTEGER fewest = 1000.
        best = FirstOf(poWorld, "Province,Duchy").
        IF best <> ? THEN RETURN best.
        DO i = 1 TO poWorld:SupplyTotal:
            card = poWorld:SupplyCardAt(i).
            IF poWorld:PileCount(card) > 0 AND poWorld:PileCount(card) < fewest AND poWorld:CostsUpTo(card, poWorld:Coins) THEN
                ASSIGN best = card
                       fewest = poWorld:PileCount(card).
        END.
        RETURN best.
    END METHOD.

    /* One Chapel in the first three turns, unless a Militia or a Smithy is there to open with: the Chapel would get in its way. */
    METHOD PRIVATE LOGICAL OpensWithChapel(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        RETURN poWorld:Coins >= 2 AND poWorld:Coins <= 4 AND who:Turns <= 3 AND InStock(poWorld, "Chapel")
               AND who:OwnedCount(INTEGER(CardKind:Chapel)) = 0
               AND poWorld:PileCount(INTEGER(CardKind:Militia)) = 0 AND poWorld:PileCount(INTEGER(CardKind:Smithy)) = 0.
    END METHOD.

    /* Gardens below the price of a Province: with 4 or 5 coins once they are worth having, and with more only at the very end, when the deck is
       so big that they match a Duchy. */
    METHOD PRIVATE LOGICAL TakesGardens(INPUT poWorld AS DominionWorld):
        IF poWorld:Coins < 4 OR poWorld:Coins >= 8 OR NOT mAnswers:WantsGardens(poWorld, poWorld:ActiveSeat) THEN RETURN FALSE.
        IF poWorld:Coins < 6 THEN RETURN TRUE.
        RETURN poWorld:PileCount(INTEGER(CardKind:Province)) <= 4 AND poWorld:PlayerAt(poWorld:ActiveSeat):OwnedTotal() >= 30.
    END METHOD.

    METHOD PRIVATE LOGICAL InStock(INPUT poWorld AS DominionWorld, INPUT pcCard AS CHARACTER):
        RETURN poWorld:PileCount(INTEGER(CardKind:GetEnum(pcCard))) > 0.
    END METHOD.

    /* The first of a list of card names that is in stock and can be paid for, or unknown. */
    METHOD PRIVATE INTEGER FirstOf(INPUT poWorld AS DominionWorld, INPUT pcCards AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER card.
        DO i = 1 TO NUM-ENTRIES(pcCards):
            card = INTEGER(CardKind:GetEnum(ENTRY(i, pcCards))).
            IF poWorld:PileCount(card) > 0 AND poWorld:CostsUpTo(card, poWorld:Coins) THEN RETURN card.
        END.
        RETURN ?.
    END METHOD.

    METHOD PRIVATE INTEGER ActionsIn(INPUT poHand AS CardZone):
        VAR INTEGER i.
        VAR INTEGER found.
        DO i = 1 TO poHand:Total:
            IF CardInfo:IsAction(poHand:CardAt(i)) THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* The cards owned that use up the one action and give none back. A Chapel is left out: there is only ever one, bought to thin the deck. */
    METHOD PRIVATE INTEGER Terminals(INPUT poPlayer AS DominionPlayer):
        RETURN poPlayer:OwnedCount(INTEGER(CardKind:Smithy)) + poPlayer:OwnedCount(INTEGER(CardKind:Militia))
             + poPlayer:OwnedCount(INTEGER(CardKind:CouncilRoom)) + poPlayer:OwnedCount(INTEGER(CardKind:Moat))
             + poPlayer:OwnedCount(INTEGER(CardKind:Woodcutter)) + poPlayer:OwnedCount(INTEGER(CardKind:Workshop))
             + poPlayer:OwnedCount(INTEGER(CardKind:Remodel)) + poPlayer:OwnedCount(INTEGER(CardKind:Witch))
             + poPlayer:OwnedCount(INTEGER(CardKind:Bureaucrat)) + poPlayer:OwnedCount(INTEGER(CardKind:Thief))
             + poPlayer:OwnedCount(INTEGER(CardKind:Moneylender)) + poPlayer:OwnedCount(INTEGER(CardKind:Mine))
             + poPlayer:OwnedCount(INTEGER(CardKind:Library))
             + poPlayer:OwnedCount(INTEGER(CardKind:Feast)) + poPlayer:OwnedCount(INTEGER(CardKind:Adventurer))
             + poPlayer:OwnedCount(INTEGER(CardKind:ImperialEnvoy)) + poPlayer:OwnedCount(INTEGER(CardKind:Craftsman))
             + poPlayer:OwnedCount(INTEGER(CardKind:Change)) + poPlayer:OwnedCount(INTEGER(CardKind:Ninja))
             + poPlayer:OwnedCount(INTEGER(CardKind:Ronin)) + poPlayer:OwnedCount(INTEGER(CardKind:Tanuki))
             + poPlayer:OwnedCount(INTEGER(CardKind:RiverShrine)) + poPlayer:OwnedCount(INTEGER(CardKind:MountainShrine))
             + poPlayer:OwnedCount(INTEGER(CardKind:Samurai)) + poPlayer:OwnedCount(INTEGER(CardKind:Riverboat)).
    END METHOD.

    /* True when buying the card would end the game with another player ahead. */
    METHOD PRIVATE LOGICAL LosesByEnding(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        VAR INTEGER mine.
        VAR INTEGER seat.
        IF poWorld:PileCount(piCard) <> 1 THEN RETURN FALSE.
        IF piCard <> INTEGER(CardKind:Province) AND poWorld:EmptyPiles() < DominionRules:EmptyPilesToEnd() - 1 THEN RETURN FALSE.
        mine = Scoring:ScoreOf(poWorld, poWorld:ActiveSeat) + CardInfo:Points(piCard).
        DO seat = 1 TO poWorld:PlayerCount:
            IF seat <> poWorld:ActiveSeat AND Scoring:ScoreOf(poWorld, seat) > mine THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

    /* Which action to play first: those that give actions back, then a Throne Room when there is something for it, then the strongest of the
       others. */
    METHOD PRIVATE INTEGER PlayRank(INPUT poHand AS CardZone, INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Village OR WHEN CardKind:Festival OR WHEN CardKind:Litter THEN RETURN 1.
            WHEN CardKind:Laboratory OR WHEN CardKind:Market OR WHEN CardKind:Spy OR WHEN CardKind:GoldMine OR WHEN CardKind:RootCellar THEN RETURN 2.
            /* the Artist after the others, when there is most in play to count */
            WHEN CardKind:RiceBroker OR WHEN CardKind:Aristocrat THEN RETURN 3.
            WHEN CardKind:Artist THEN RETURN 4.
            WHEN CardKind:ImperialEnvoy OR WHEN CardKind:Ronin THEN RETURN 8.
            WHEN CardKind:RusticVillage OR WHEN CardKind:Daimyo THEN RETURN 1.
            WHEN CardKind:Harbinger OR WHEN CardKind:Merchant OR WHEN CardKind:Poacher THEN RETURN 2.
            WHEN CardKind:Artisan THEN RETURN 7.
            WHEN CardKind:Samurai THEN RETURN 4.
            WHEN CardKind:Riverboat THEN RETURN 13.
            WHEN CardKind:Alley OR WHEN CardKind:SnakeWitch OR WHEN CardKind:TeaHouse OR WHEN CardKind:Poet THEN RETURN 2.
            WHEN CardKind:Kitsune THEN RETURN 5.
            WHEN CardKind:RiverShrine OR WHEN CardKind:MountainShrine THEN RETURN 12.
            WHEN CardKind:Ninja THEN RETURN 6.
            WHEN CardKind:Tanuki THEN RETURN 15.
            WHEN CardKind:Fishmonger THEN RETURN 14.
            WHEN CardKind:Craftsman OR WHEN CardKind:Change THEN RETURN 15.
            WHEN CardKind:Cellar THEN RETURN 3.
            WHEN CardKind:ThroneRoom THEN RETURN (IF ActionsIn(poHand) > 1 THEN 4 ELSE 30).
            WHEN CardKind:Witch THEN RETURN 5.
            WHEN CardKind:Militia THEN RETURN 6.
            WHEN CardKind:CouncilRoom THEN RETURN 7.
            WHEN CardKind:Smithy THEN RETURN 8.
            WHEN CardKind:Library THEN RETURN 9.
            WHEN CardKind:Moat THEN RETURN 10.
            WHEN CardKind:Adventurer THEN RETURN 11.
            WHEN CardKind:Mine OR WHEN CardKind:Moneylender THEN RETURN 12.
            WHEN CardKind:Bureaucrat OR WHEN CardKind:Thief THEN RETURN 13.
            WHEN CardKind:Woodcutter THEN RETURN 14.
            WHEN CardKind:Workshop OR WHEN CardKind:Feast THEN RETURN 15.
            OTHERWISE RETURN 20.
        END CASE.
    END METHOD.

END CLASS.
