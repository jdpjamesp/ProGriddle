/* Finds the effect of an action card (EffectFor) and the attack part of an attack card (AttackFor). The one place that knows which effect class belongs to which card, so the turn code never names a card. Effects hold no state, so a new one is made on each call. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardCatalog FINAL:

    /* The effect of a card with instructions. Throws GridException for a card that has none (a plain treasure, a victory card or a curse). */
    METHOD PUBLIC STATIC ICardEffect EffectFor(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Cellar THEN RETURN NEW CellarEffect().
            WHEN CardKind:Moat THEN RETURN NEW MoatEffect().
            WHEN CardKind:Village THEN RETURN NEW VillageEffect().
            WHEN CardKind:Woodcutter THEN RETURN NEW WoodcutterEffect().
            WHEN CardKind:Workshop THEN RETURN NEW WorkshopEffect().
            WHEN CardKind:Smithy THEN RETURN NEW SmithyEffect().
            WHEN CardKind:Militia THEN RETURN NEW MilitiaEffect().
            WHEN CardKind:Remodel THEN RETURN NEW RemodelEffect().
            WHEN CardKind:Market THEN RETURN NEW MarketEffect().
            WHEN CardKind:CouncilRoom THEN RETURN NEW CouncilRoomEffect().
            WHEN CardKind:Feast THEN RETURN NEW FeastEffect().
            WHEN CardKind:ThroneRoom THEN RETURN NEW ThroneRoomEffect().
            WHEN CardKind:Witch THEN RETURN NEW WitchEffect().
            WHEN CardKind:Library THEN RETURN NEW LibraryEffect().
            WHEN CardKind:Bureaucrat THEN RETURN NEW BureaucratEffect().
            WHEN CardKind:Thief THEN RETURN NEW ThiefEffect().
            WHEN CardKind:Spy THEN RETURN NEW SpyEffect().
            WHEN CardKind:Mine THEN RETURN NEW MineEffect().
            WHEN CardKind:Moneylender THEN RETURN NEW MoneylenderEffect().
            WHEN CardKind:Festival THEN RETURN NEW FestivalEffect().
            WHEN CardKind:Artisan THEN RETURN NEW ArtisanEffect().
            WHEN CardKind:Harbinger THEN RETURN NEW HarbingerEffect().
            WHEN CardKind:Merchant THEN RETURN NEW MerchantEffect().
            WHEN CardKind:Poacher THEN RETURN NEW PoacherEffect().
            WHEN CardKind:Laboratory THEN RETURN NEW LaboratoryEffect().
            WHEN CardKind:Chapel THEN RETURN NEW ChapelEffect().
            WHEN CardKind:Adventurer THEN RETURN NEW AdventurerEffect().
            WHEN CardKind:Litter THEN RETURN NEW LitterEffect().
            WHEN CardKind:RootCellar THEN RETURN NEW RootCellarEffect().
            WHEN CardKind:ImperialEnvoy THEN RETURN NEW ImperialEnvoyEffect().
            WHEN CardKind:Craftsman THEN RETURN NEW CraftsmanEffect().
            WHEN CardKind:GoldMine THEN RETURN NEW GoldMineEffect().
            WHEN CardKind:Change THEN RETURN NEW ChangeEffect().
            WHEN CardKind:Artist THEN RETURN NEW ArtistEffect().
            WHEN CardKind:Rice THEN RETURN NEW RiceEffect().
            WHEN CardKind:RiceBroker THEN RETURN NEW RiceBrokerEffect().
            WHEN CardKind:Aristocrat THEN RETURN NEW AristocratEffect().
            WHEN CardKind:Alley THEN RETURN NEW AlleyEffect().
            WHEN CardKind:Fishmonger THEN RETURN NEW FishmongerEffect().
            WHEN CardKind:Ninja THEN RETURN NEW NinjaEffect().
            WHEN CardKind:Ronin THEN RETURN NEW RoninEffect().
            WHEN CardKind:Tanuki THEN RETURN NEW RemodelEffect(piCard).
            WHEN CardKind:TeaHouse THEN RETURN NEW TeaHouseEffect().
            WHEN CardKind:RusticVillage THEN RETURN NEW RusticVillageEffect().
            WHEN CardKind:Poet THEN RETURN NEW PoetEffect().
            WHEN CardKind:RiverShrine THEN RETURN NEW RiverShrineEffect().
            WHEN CardKind:MountainShrine THEN RETURN NEW MountainShrineEffect().
            WHEN CardKind:Kitsune THEN RETURN NEW KitsuneEffect().
            WHEN CardKind:Samurai THEN RETURN NEW SamuraiEffect().
            WHEN CardKind:Riverboat THEN RETURN NEW RiverboatEffect().
            WHEN CardKind:Daimyo THEN RETURN NEW DaimyoEffect().
            WHEN CardKind:KindEmperorAsk THEN RETURN NEW KindEmperorEffect().
            WHEN CardKind:SicknessAsk THEN RETURN NEW SicknessEffect().
            WHEN CardKind:GrowthAsk THEN RETURN NEW GrowthEffect().
            WHEN CardKind:EventAsk THEN RETURN NEW EventEffect().
            WHEN CardKind:SnakeWitch THEN RETURN NEW SnakeWitchEffect().
            OTHERWISE UNDO, THROW NEW GridException(CardInfo:Title(piCard) + " has no effect to play").
        END CASE.
    END METHOD.

    /* The attack part of an attack card. Throws GridException for a card that is not an attack. */
    METHOD PUBLIC STATIC IAttackEffect AttackFor(INPUT piCard AS INTEGER):
        CASE CardKind:GetEnum(piCard):
            WHEN CardKind:Militia THEN RETURN NEW MilitiaEffect().
            WHEN CardKind:Witch THEN RETURN NEW WitchEffect().
            WHEN CardKind:Bureaucrat THEN RETURN NEW BureaucratEffect().
            WHEN CardKind:Thief THEN RETURN NEW ThiefEffect().
            WHEN CardKind:Spy THEN RETURN NEW SpyEffect().
            WHEN CardKind:Ninja THEN RETURN NEW NinjaEffect().
            WHEN CardKind:SnakeWitch THEN RETURN NEW SnakeWitchEffect().
            WHEN CardKind:Kitsune THEN RETURN NEW KitsuneEffect().
            WHEN CardKind:Samurai THEN RETURN NEW SamuraiEffect().
            OTHERWISE UNDO, THROW NEW GridException(CardInfo:Title(piCard) + " is not an attack").
        END CASE.
    END METHOD.

END CLASS.
