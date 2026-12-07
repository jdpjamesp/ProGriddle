/* Plays computer players against each other with no screen and says who wins, so their strengths are measured rather than guessed.

   _progres -b -p tools/brain-arena.p -param "games|player,player,...|kingdom"

   The kingdom is ten card names (the first ten cards when left out) or "random", a different ten each game.

   A player is a skill from 0 to 100 (SkilledBrain), "money" (BigMoneyBrain that buys no actions) or "money+Smithy+Militia" (with actions).
   For each pair of neighbouring players in the list (the first against the second, the second against the third, and so on) it plays the
   games with seeds 1, 2, 3 and so on, taking turns at the first seat, and prints the share each side won. A shared win counts half. */
PROPATH = "src,tools," + PROPATH.
RUN brain-arena-run.p.
QUIT.
