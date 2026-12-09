/* The kinds of question a card can put to a player: PickFromHand (choose some of the cards in hand), PickFromSupply (choose a pile to gain a card from) and PickOption (choose option 1 or 2, such as revealing a reaction or not) and PickFromDiscard (choose a card number from the discard pile). */
ENUM ProGriddle.Games.Dominion.ChoiceKind:

    DEFINE ENUM PickFromHand = 0
                PickFromSupply
                PickOption
                PickFromDiscard.

END ENUM.
