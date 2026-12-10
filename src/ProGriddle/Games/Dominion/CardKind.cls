/* Every card of the game, one name each. A card in a pile, a hand or a supply is held as INTEGER(CardKind:Smithy) and read back with CardKind:GetEnum(n). The seven fixed cards come first, then the kingdom cards in the order they were added (CardInfo:FirstKingdom and CardInfo:LastKingdom say where they start and end). */
ENUM ProGriddle.Games.Dominion.CardKind:

    DEFINE ENUM Copper = 0
                Silver
                Gold
                Estate
                Duchy
                Province
                Curse
                Cellar
                Moat
                Village
                Woodcutter
                Workshop
                Smithy
                Militia
                Remodel
                Market
                CouncilRoom
                Gardens
                Feast
                ThroneRoom
                Witch
                Library
                Bureaucrat
                Thief
                Spy
                Mine
                Moneylender
                Festival
                Laboratory
                Chapel
                Adventurer
                Litter
                RootCellar
                ImperialEnvoy
                Craftsman
                GoldMine
                Change
                Artist
                Rice
                RiceBroker
                Aristocrat
                Alley
                Fishmonger
                Ninja
                Ronin
                Tanuki
                SnakeWitch
                TeaHouse
                RusticVillage
                Poet
                RiverShrine
                MountainShrine
                Kitsune
                Samurai
                Riverboat
                Daimyo
                Artisan
                Harbinger
                Merchant
                Poacher
                KindEmperorAsk = 80
                SicknessAsk
                EventAsk
                GrowthAsk.

END ENUM.
