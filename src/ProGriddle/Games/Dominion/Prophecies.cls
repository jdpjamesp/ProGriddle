/* The moments of a turn at which a Prophecy may act. Each does nothing unless that Prophecy has come true. What happens when a card is
   gained is in DominionWorld, where every gain passes. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.Prophecies FINAL:

    /* An Omen takes a Sun off the Prophecy. */
    METHOD PUBLIC STATIC VOID TakeSun(INPUT poWorld AS DominionWorld):
        IF poWorld:Prophecy = ? OR poWorld:Suns < 1 THEN RETURN.
        poWorld:RemoveSun().
        poWorld:Events:Add(DominionDeed:SunTaken, poWorld:ActiveSeat, 0, poWorld:Suns).
        IF poWorld:Suns > 0 THEN RETURN.
        poWorld:Events:Add(DominionDeed:ProphecyWoke, poWorld:ActiveSeat, 0, 0).
        poWorld:Say("Prophecy: " + ProphecyInfo:Title(ProphecyKind:GetEnum(poWorld:Prophecy))).
        IF poWorld:ProphecyActive(ProphecyKind:KindEmperor) THEN KindEmperorEffect:Offer(poWorld).
        IF poWorld:ProphecyActive(ProphecyKind:DivineWind) THEN
        DO:
            DominionSetup:NewKingdom(poWorld).
            poWorld:Events:Add(DominionDeed:KingdomSwept, poWorld:ActiveSeat, 0, 0).
        END.
    END METHOD.

    METHOD PUBLIC STATIC VOID TurnBegins(INPUT poWorld AS DominionWorld):
        IF poWorld:ProphecyActive(ProphecyKind:KindEmperor) THEN KindEmperorEffect:Offer(poWorld).
        IF poWorld:ProphecyActive(ProphecyKind:Sickness) THEN SicknessEffect:Offer(poWorld).
    END METHOD.

    METHOD PUBLIC STATIC VOID AfterPlay(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        IF poWorld:ProphecyActive(ProphecyKind:GreatLeader) AND CardInfo:IsAction(piCard) THEN poWorld:Actions = poWorld:Actions + 1.
        IF poWorld:ProphecyActive(ProphecyKind:ApproachingArmy) AND CardInfo:IsAttack(piCard) THEN poWorld:Coins = poWorld:Coins + 1.
    END METHOD.

    /* A treasure is about to do its work, and is already in play. */
    METHOD PUBLIC STATIC VOID BeforeTreasure(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        IF poWorld:ProphecyActive(ProphecyKind:Panic) THEN poWorld:Buys = poWorld:Buys + 2.
        IF NOT poWorld:ProphecyActive(ProphecyKind:GoodHarvest) THEN RETURN.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Played:CountOf(piCard) <> 1 THEN RETURN.
        poWorld:Buys = poWorld:Buys + 1.
        poWorld:Coins = poWorld:Coins + 1.
    END METHOD.

END CLASS.
