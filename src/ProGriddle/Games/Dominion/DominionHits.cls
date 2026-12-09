/* What is under a pixel of the screen, from the same positions the painter draws at. TargetAt says what kind of thing it is and gives its
   number: the DominionButton, the card of a supply pile, the place in the hand or in play, the seat of a plate (or of a row of the end
   screen), or for the chips of the setup screen the number of opponents, seat * 10 + level, the pace, or the kingdom. Only what can be clicked or looked
   at on the screen that is up is found. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionHits FINAL:

    METHOD PUBLIC STATIC DominionTarget TargetAt(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi, INPUT piX AS INTEGER, INPUT piY AS INTEGER, OUTPUT piIndex AS INTEGER):
        VAR DominionTarget found.
        CASE poUi:Mode:
            WHEN DominionMode:Table THEN RETURN OnTable(poGame, poUi, piX, piY, OUTPUT piIndex).
            WHEN DominionMode:Setup THEN RETURN OnSetup(poUi, piX, piY, OUTPUT piIndex).
            WHEN DominionMode:End THEN RETURN OnEnd(poGame, piX, piY, OUTPUT piIndex).
            OTHERWISE DO:
                IF poUi:Mode = DominionMode:Details AND poUi:Choices:Variant() = DominionVariant:RisingSun THEN
                    DO piIndex = 1 TO 2:
                        IF DominionPages:DetailsTabBox(piIndex):Holds(piX, piY) THEN RETURN DominionTarget:DetailsTab.
                    END.
                found = OnPage(poUi:Mode, DominionVariant:Classic, piX, piY, OUTPUT piIndex).
                /* with no sound device there is no Sound button to press */
                IF found = DominionTarget:Button AND piIndex = INTEGER(DominionButton:Sound) AND poUi:SoundOn = ? THEN RETURN DominionTarget:Nothing.
                RETURN found.
            END.
        END CASE.
    END METHOD.

    /* The seat shown in a row (1 up) of the end screen: best first, and level players in seat order. */
    METHOD PUBLIC STATIC INTEGER EndRowSeat(INPUT poWorld AS DominionWorld, INPUT piRow AS INTEGER):
        VAR INTEGER place.
        VAR INTEGER seat.
        VAR INTEGER shown.
        DO place = 1 TO poWorld:PlayerCount:
            DO seat = 1 TO poWorld:PlayerCount:
                IF Scoring:RankOf(poWorld, seat) = place THEN
                DO:
                    shown = shown + 1.
                    IF shown = piRow THEN RETURN seat.
                END.
            END.
        END.
        RETURN ?.
    END METHOD.

    /* One of the buttons of a screen of its own. */
    METHOD PRIVATE STATIC DominionTarget OnPage(INPUT poMode AS DominionMode, INPUT poVariant AS DominionVariant, INPUT piX AS INTEGER, INPUT piY AS INTEGER, OUTPUT piIndex AS INTEGER):
        VAR INTEGER i.
        VAR DominionBox box.
        DO i = INTEGER(DominionButton:Details) TO INTEGER(DominionButton:Sound):
            box = DominionPages:ButtonBox(poMode, DominionButton:GetEnum(i), poVariant).
            IF VALID-OBJECT(box) THEN
                IF box:Holds(piX, piY) THEN
                DO:
                    piIndex = i.
                    RETURN DominionTarget:Button.
                END.
        END.
        RETURN DominionTarget:Nothing.
    END METHOD.

    /* True when the human to move owes Debt, which is when the button to pay it is there. */
    METHOD PRIVATE STATIC LOGICAL Owes(INPUT poGame AS DominionGame):
        VAR DominionWorld world = poGame:World.
        IF world:GameOver OR NOT poGame:IsHuman(world:ActiveSeat) THEN RETURN FALSE.
        RETURN world:PlayerAt(world:ActiveSeat):Debt > 0.
    END METHOD.

    METHOD PRIVATE STATIC DominionTarget OnSetup(INPUT poUi AS DominionUi, INPUT piX AS INTEGER, INPUT piY AS INTEGER, OUTPUT piIndex AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER seat.
        DO i = 1 TO 3:
            IF DominionPages:OpponentChip(i):Holds(piX, piY) THEN
            DO:
                piIndex = i.
                RETURN DominionTarget:OpponentChip.
            END.
        END.
        IF DominionPages:NameBox():Holds(piX, piY) THEN
        DO:
            piIndex = 1.
            RETURN DominionTarget:NameBox.
        END.
        DO seat = 2 TO poUi:Choices:Opponents + 1:
            DO i = 1 TO 3:
                IF DominionPages:LevelChip(seat, i):Holds(piX, piY) THEN
                DO:
                    piIndex = seat * 10 + i.
                    RETURN DominionTarget:LevelChip.
                END.
            END.
        END.
        DO i = 1 TO 2:
            IF DominionPages:VariantChip(i):Holds(piX, piY) THEN
            DO:
                piIndex = i.
                RETURN DominionTarget:VariantChip.
            END.
        END.
        DO i = 1 TO poUi:Choices:KingdomChips():
            IF DominionPages:KingdomChip(i, poUi:Choices:Variant()):Holds(piX, piY) THEN
            DO:
                piIndex = i.
                RETURN DominionTarget:KingdomChip.
            END.
        END.
        DO i = 1 TO 4:
            IF DominionPages:PaceChip(i):Holds(piX, piY) THEN
            DO:
                piIndex = i.
                RETURN DominionTarget:PaceChip.
            END.
        END.
        IF DominionPages:AdaptChip():Holds(piX, piY) THEN
        DO:
            piIndex = 1.
            RETURN DominionTarget:AdaptChip.
        END.
        DO i = 1 TO 3:
            IF DominionPages:AnimationChip(i):Holds(piX, piY) THEN
            DO:
                piIndex = i.
                RETURN DominionTarget:AnimationChip.
            END.
        END.
        RETURN OnPage(DominionMode:Setup, poUi:Choices:Variant(), piX, piY, OUTPUT piIndex).
    END METHOD.

    METHOD PRIVATE STATIC DominionTarget OnEnd(INPUT poGame AS DominionGame, INPUT piX AS INTEGER, INPUT piY AS INTEGER, OUTPUT piIndex AS INTEGER):
        VAR INTEGER shown.
        DO shown = 1 TO poGame:World:PlayerCount:
            IF piX >= 128 AND piX < 672 AND piY >= 106 + 72 * (shown - 1) AND piY < 170 + 72 * (shown - 1) THEN
            DO:
                piIndex = EndRowSeat(poGame:World, shown).
                RETURN DominionTarget:Plate.
            END.
        END.
        RETURN OnPage(DominionMode:End, DominionVariant:Classic, piX, piY, OUTPUT piIndex).
    END METHOD.

    METHOD PRIVATE STATIC LOGICAL Inside(INPUT piX AS INTEGER, INPUT piY AS INTEGER, INPUT piLeft AS INTEGER, INPUT piTop AS INTEGER, INPUT piWide AS INTEGER, INPUT piHigh AS INTEGER):
        RETURN piX >= piLeft AND piX < piLeft + piWide AND piY >= piTop AND piY < piTop + piHigh.
    END METHOD.

    /* The card of the viewed human's hand under the pixel, the one drawn on top first, with the strip a raised card reaches into. */
    METHOD PRIVATE STATIC INTEGER HandPlace(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi, INPUT piX AS INTEGER, INPUT piY AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER total.
        IF NOT poGame:IsHuman(poUi:ViewedSeat) THEN RETURN 0.
        total = (IF poGame:IsHuman(poUi:ViewedSeat) THEN poGame:World:ReachTotal(poUi:ViewedSeat) ELSE poGame:World:PlayerAt(poUi:ViewedSeat):Hand:Total).
        DO i = total TO 1 BY -1:
            IF Inside(piX, piY, DominionLayout:HandCardX(i, total), DominionLayout:HandY() - 8, 56, 88) THEN RETURN i.
        END.
        RETURN 0.
    END METHOD.

    METHOD PRIVATE STATIC DominionTarget OnTable(INPUT poGame AS DominionGame, INPUT poUi AS DominionUi, INPUT piX AS INTEGER, INPUT piY AS INTEGER, OUTPUT piIndex AS INTEGER):
        VAR DominionWorld world = poGame:World.
        VAR DominionDialog dialog = DominionAsk:DialogOf(poGame).
        VAR DominionBox box.
        VAR INTEGER i.
        VAR INTEGER card.
        VAR INTEGER total.
        IF world:PlayerCount = 0 THEN RETURN DominionTarget:Nothing.
        IF dialog <> DominionDialog:NoDialog AND dialog <> DominionDialog:FromSupply THEN
        DO:
            DO i = INTEGER(DominionButton:Confirm) TO INTEGER(DominionButton:Undo):
                box = DominionAsk:ButtonBoxFor(poGame, DominionButton:GetEnum(i)).
                IF VALID-OBJECT(box) THEN
                    IF box:Holds(piX, piY) THEN
                    DO:
                        piIndex = i.
                        RETURN DominionTarget:Button.
                    END.
            END.
            DO i = INTEGER(DominionButton:Option1) TO INTEGER(DominionButton:Option4):
                box = DominionAsk:ButtonBoxFor(poGame, DominionButton:GetEnum(i)).
                IF VALID-OBJECT(box) THEN
                    IF box:Holds(piX, piY) THEN
                    DO:
                        piIndex = i.
                        RETURN DominionTarget:Button.
                    END.
            END.
            IF dialog = DominionDialog:FromDiscard THEN
                DO i = 1 TO DominionAsk:DiscardKinds(poGame):
                    IF DominionLayout:DiscardChoiceBox(i):Holds(piX, piY) THEN
                    DO:
                        piIndex = DominionAsk:DiscardKindAt(poGame, i).
                        RETURN DominionTarget:DiscardChoice.
                    END.
                END.
            IF dialog <> DominionDialog:FromHand THEN RETURN DominionTarget:Nothing.
            piIndex = HandPlace(poGame, poUi, piX, piY).
            RETURN (IF piIndex > 0 THEN DominionTarget:HandCard ELSE DominionTarget:Nothing).
        END.
        IF Inside(piX, piY, DominionLayout:SideButtonX(), DominionLayout:SupplyButtonY(), 112, 20) THEN piIndex = INTEGER(DominionButton:Details).
        ELSE IF Inside(piX, piY, DominionLayout:SideButtonX(), DominionLayout:HelpButtonY(), 112, 20) THEN piIndex = INTEGER(DominionButton:Help).
        ELSE IF poUi:SoundOn <> ? AND Inside(piX, piY, DominionLayout:SideButtonX(), DominionLayout:SoundButtonY(), 112, 20) THEN piIndex = INTEGER(DominionButton:Sound).
        ELSE IF dialog = DominionDialog:NoDialog AND Inside(piX, piY, DominionLayout:ButtonX(), DominionLayout:AutoPlayY(), 124, 18) THEN piIndex = INTEGER(DominionButton:AutoPlay).
        ELSE IF Inside(piX, piY, DominionLayout:ButtonX(), DominionLayout:MainButtonY(), 124, 19) THEN piIndex = INTEGER(DominionButton:Main).
        ELSE IF dialog = DominionDialog:NoDialog AND Owes(poGame) AND DominionLayout:PayDebtBox():Holds(piX, piY) THEN piIndex = INTEGER(DominionButton:PayDebt).
        ELSE IF NOT poGame:IsHuman(poUi:ViewedSeat) AND Inside(piX, piY, 600, 438, 188, 24) THEN piIndex = INTEGER(DominionButton:BackToHand).
        ELSE piIndex = ?.
        IF piIndex <> ? THEN RETURN DominionTarget:Button.
        DO i = 1 TO world:PlayerCount:
            IF Inside(piX, piY, DominionLayout:PlateX(), DominionLayout:PlateY(i), DominionLayout:PlateWide(), DominionLayout:PlateHigh()) THEN
            DO:
                piIndex = i.
                RETURN DominionTarget:Plate.
            END.
        END.
        DO i = 1 TO world:SupplyTotal:
            card = world:SupplyCardAt(i).
            IF Inside(piX, piY, DominionLayout:PileX(world, card), DominionLayout:PileY(world, card), 56, 80) THEN
            DO:
                piIndex = card.
                RETURN DominionTarget:SupplyPile.
            END.
        END.
        piIndex = 0.
        DO i = 1 TO world:EventTotal:
            IF DominionLayout:EventBox(i, world:Prophecy <> ?):Holds(piX, piY) THEN
            DO:
                piIndex = i.
                RETURN DominionTarget:Event.
            END.
        END.
        IF world:Prophecy <> ? THEN
            IF DominionLayout:ProphecyBox():Holds(piX, piY) THEN RETURN DominionTarget:Prophecy.
        IF Inside(piX, piY, DominionLayout:TrashX(), DominionLayout:TrashY(), 56, 80) THEN RETURN DominionTarget:Trash.
        total = world:PlayerAt(poUi:ViewedSeat):Played:Total.
        DO i = total TO 1 BY -1:
            IF Inside(piX, piY, DominionLayout:InPlayCardX(i, total), DominionLayout:InPlayCardY(), 56, 80) THEN
            DO:
                piIndex = i.
                RETURN DominionTarget:InPlayCard.
            END.
        END.
        IF Inside(piX, piY, DominionLayout:DeckX(), DominionLayout:HandY(), 56, 80) THEN RETURN DominionTarget:DeckPile.
        IF Inside(piX, piY, DominionLayout:DiscardX(), DominionLayout:HandY(), 56, 80) THEN RETURN DominionTarget:DiscardPile.
        piIndex = HandPlace(poGame, poUi, piX, piY).
        RETURN (IF piIndex > 0 THEN DominionTarget:HandCard ELSE DominionTarget:Nothing).
    END METHOD.

END CLASS.
