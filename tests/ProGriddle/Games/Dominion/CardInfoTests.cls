/* The facts about each card: titles, costs, types, coins, points and rules text. */
USING OpenEdge.Core.*.
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardInfoTests:

    @Test.
    METHOD PUBLIC VOID TheKingdomCardsAreTheOnesAfterTheSevenFixedOnes():
        Assert:Equals(7, CardInfo:FirstKingdom()).
        Assert:Equals(55, CardInfo:LastKingdom()).
        Assert:IsTrue(CardInfo:IsKingdomCard(INTEGER(CardKind:Cellar))).
        Assert:IsTrue(CardInfo:IsKingdomCard(INTEGER(CardKind:CouncilRoom))).
        Assert:IsFalse(CardInfo:IsKingdomCard(INTEGER(CardKind:Curse))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TitlesAreTheCardNames():
        Assert:Equals("Copper", CardInfo:Title(INTEGER(CardKind:Copper))).
        Assert:Equals("Council Room", CardInfo:Title(INTEGER(CardKind:CouncilRoom))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID CostsAreFromZeroToEight():
        Assert:Equals(0, CardInfo:Cost(INTEGER(CardKind:Copper))).
        Assert:Equals(0, CardInfo:Cost(INTEGER(CardKind:Curse))).
        Assert:Equals(2, CardInfo:Cost(INTEGER(CardKind:Estate))).
        Assert:Equals(3, CardInfo:Cost(INTEGER(CardKind:Silver))).
        Assert:Equals(4, CardInfo:Cost(INTEGER(CardKind:Smithy))).
        Assert:Equals(5, CardInfo:Cost(INTEGER(CardKind:Market))).
        Assert:Equals(6, CardInfo:Cost(INTEGER(CardKind:Gold))).
        Assert:Equals(8, CardInfo:Cost(INTEGER(CardKind:Province))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryCardHasAMainType():
        Assert:IsTrue(CardInfo:TypeOf(INTEGER(CardKind:Gold)) = CardType:TreasureCard).
        Assert:IsTrue(CardInfo:TypeOf(INTEGER(CardKind:Duchy)) = CardType:VictoryCard).
        Assert:IsTrue(CardInfo:TypeOf(INTEGER(CardKind:Curse)) = CardType:CurseCard).
        Assert:IsTrue(CardInfo:TypeOf(INTEGER(CardKind:Village)) = CardType:ActionCard).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TreasureAndActionAreToldApart():
        Assert:IsTrue(CardInfo:IsTreasure(INTEGER(CardKind:Silver))).
        Assert:IsFalse(CardInfo:IsTreasure(INTEGER(CardKind:Smithy))).
        Assert:IsTrue(CardInfo:IsAction(INTEGER(CardKind:Smithy))).
        Assert:IsFalse(CardInfo:IsAction(INTEGER(CardKind:Estate))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID MilitiaIsAnAttackAndMoatTheReaction():
        Assert:IsTrue(CardInfo:IsAttack(INTEGER(CardKind:Militia))).
        Assert:IsFalse(CardInfo:IsAttack(INTEGER(CardKind:Moat))).
        Assert:IsTrue(CardInfo:IsReaction(INTEGER(CardKind:Moat))).
        Assert:IsFalse(CardInfo:IsReaction(INTEGER(CardKind:Militia))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TreasuresAreWorthCoins():
        Assert:Equals(1, CardInfo:Coins(INTEGER(CardKind:Copper))).
        Assert:Equals(2, CardInfo:Coins(INTEGER(CardKind:Silver))).
        Assert:Equals(3, CardInfo:Coins(INTEGER(CardKind:Gold))).
        Assert:Equals(0, CardInfo:Coins(INTEGER(CardKind:Estate))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID VictoryCardsAreWorthPointsAndACurseLosesOne():
        Assert:Equals(1, CardInfo:Points(INTEGER(CardKind:Estate))).
        Assert:Equals(3, CardInfo:Points(INTEGER(CardKind:Duchy))).
        Assert:Equals(6, CardInfo:Points(INTEGER(CardKind:Province))).
        Assert:Equals(-1, CardInfo:Points(INTEGER(CardKind:Curse))).
        Assert:Equals(0, CardInfo:Points(INTEGER(CardKind:Gold))).
    END METHOD.

    /* Lines a rules text takes on a zoom card: words wrapped at 18 letters, one paragraph at a time, and one blank line between the plus lines and the rest. */
    METHOD PRIVATE INTEGER LinesFor(INPUT pcText AS CHARACTER):
        VAR INTEGER p.
        VAR INTEGER w.
        VAR INTEGER used.
        VAR INTEGER wrapped.
        VAR CHARACTER para.
        VAR CHARACTER oneWord.
        DO p = 1 TO NUM-ENTRIES(pcText, "|"):
            para = ENTRY(p, pcText, "|").
            used = 0.
            wrapped = wrapped + 1.
            DO w = 1 TO NUM-ENTRIES(para, " "):
                oneWord = ENTRY(w, para, " ").
                IF used = 0 THEN used = LENGTH(oneWord).
                ELSE IF used + 1 + LENGTH(oneWord) <= 18 THEN used = used + 1 + LENGTH(oneWord).
                ELSE ASSIGN wrapped = wrapped + 1
                            used = LENGTH(oneWord).
            END.
        END.
        IF NUM-ENTRIES(pcText, "|") > 1 THEN wrapped = wrapped + 1.
        RETURN wrapped.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryRulesTextFitsTheSixLinesOfEighteenLettersOfAZoomCard():
        VAR INTEGER i.
        DO i = 0 TO CardInfo:LastKingdom():
            Assert:IsTrue(LinesFor(CardInfo:RulesText(i)) <= 6).
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NoLineOfAZoomCardRunsOffItsEdges():
        VAR INTEGER card.
        VAR INTEGER i.
        VAR CHARACTER ruleLines.
        DO card = 0 TO CardInfo:LastKingdom():
            ruleLines = CardPainter:RulesLines(CardInfo:RulesText(card)).
            Assert:IsTrue(NUM-ENTRIES(ruleLines, "|") <= 7).
            DO i = 1 TO NUM-ENTRIES(ruleLines, "|"):
                Assert:IsTrue(LENGTH(ENTRY(i, ruleLines, "|")) <= 20).
            END.
        END.
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TheFrameRowIsTheMostSpecificTypeAndTheWordIsItsName():
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Militia)) = DominionRow:Attack).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Moat)) = DominionRow:Reaction).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Market)) = DominionRow:Action).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Silver)) = DominionRow:Treasure).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Duchy)) = DominionRow:Victory).
        Assert:IsTrue(CardInfo:FrameRow(INTEGER(CardKind:Curse)) = DominionRow:Curse).
        Assert:Equals("ATTACK", CardInfo:FrameWord(INTEGER(CardKind:Militia))).
        Assert:Equals("TREASURE", CardInfo:FrameWord(INTEGER(CardKind:Copper))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID TypeNamesListEveryTypeOfACard():
        Assert:Equals("TREASURE", CardInfo:TypeNames(INTEGER(CardKind:Gold))).
        Assert:Equals("VICTORY", CardInfo:TypeNames(INTEGER(CardKind:Province))).
        Assert:Equals("CURSE", CardInfo:TypeNames(INTEGER(CardKind:Curse))).
        Assert:Equals("ACTION", CardInfo:TypeNames(INTEGER(CardKind:Village))).
        Assert:Equals("ACTION,ATTACK", CardInfo:TypeNames(INTEGER(CardKind:Militia))).
        Assert:Equals("ACTION,REACTION", CardInfo:TypeNames(INTEGER(CardKind:Moat))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryCardHasAGlanceLineOfTokensWithAnOptionalIcon():
        VAR INTEGER i.
        VAR INTEGER k.
        VAR CHARACTER glance.
        DO i = 0 TO CardInfo:LastKingdom():
            glance = CardInfo:Glance(i).
            Assert:IsTrue(NUM-ENTRIES(glance) >= 1 AND NUM-ENTRIES(glance) <= 4).
            DO k = 1 TO NUM-ENTRIES(glance):
                Assert:Equals(2, NUM-ENTRIES(ENTRY(k, glance), ":")).
            END.
        END.
        Assert:Equals("+1:card,+2:action", CardInfo:Glance(INTEGER(CardKind:Village))).
        Assert:Equals("TRASH:,+2:", CardInfo:Glance(INTEGER(CardKind:Remodel))).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID EveryCardHasRulesText():
        VAR INTEGER i.
        DO i = 0 TO CardInfo:LastKingdom():
            Assert:IsTrue(LENGTH(CardInfo:RulesText(i)) > 0).
        END.
        Assert:Equals("+3 Cards", CardInfo:RulesText(INTEGER(CardKind:Smithy))).
        Assert:IsTrue(INDEX(CardInfo:RulesText(INTEGER(CardKind:Market)), "|") > 0).
    END METHOD.

    @Test.
    METHOD PUBLIC VOID NoneOfTheFirstCardsCostsDebt():
        VAR INTEGER card.
        DO card = INTEGER(CardKind:Copper) TO INTEGER(CardKind:Adventurer):
            Assert:Equals(0, CardInfo:Debt(card)).
        END.
    END METHOD.

END CLASS.
