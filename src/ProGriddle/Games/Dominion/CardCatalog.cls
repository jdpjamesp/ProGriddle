/* Finds the effect of an action card (EffectFor) and the attack part of an attack card (AttackFor). The one place that knows which effect class belongs to which card, so the turn code never names a card. Effects hold no state, so a new one is made on each call. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardCatalog FINAL:

    /* The effect of an action card. Throws GridException for a card that has none (a treasure, a victory card or a curse). */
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
            WHEN CardKind:Laboratory THEN RETURN NEW LaboratoryEffect().
            WHEN CardKind:Chapel THEN RETURN NEW ChapelEffect().
            WHEN CardKind:Adventurer THEN RETURN NEW AdventurerEffect().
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
            OTHERWISE UNDO, THROW NEW GridException(CardInfo:Title(piCard) + " is not an attack").
        END CASE.
    END METHOD.

END CLASS.
