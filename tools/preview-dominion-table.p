/* Paints the Dominion table screen into a BMP file with no window and no keyboard, so the look can be compared with the designer's previews
   from a script. It sets the PROPATH (a program that names classes cannot do it before its own USING statements) and runs
   tools/preview-dominion-table-draw.p. From the repository root:

     _progres -b -T "%TEMP%\ProGriddle" -p tools/preview-dominion-table.p -param "scenario|file.bmp|scale"

   scenario is action (your turn, action phase, Village and Smithy in play), buy (the treasures played, the piles you can afford lit),
   opponent (looking at a computer player), zoom (the zoom card of a pile), late (a game in its last turns), cellar, militia, react and gain (the dialogs), and title, setup, details, help, paused, viewer and end, and later, spy, thief, throne and mine (the later cards), random (a drawn kingdom on the setup screen), naming (a name being typed there), rising (the setup screen for Rising Sun), debt (a Rising Sun table with Debt owed), shadows (Shadow cards waiting in the deck), prophecy (an Omen kingdom with the Approaching Army), prophecyzoom (its zoomed card), springforward (the setup screen of Spring Forward), events, eventzoom and oneevent (a Rising Sun table with Events), winter and trade (Debt on piles under Harsh Winter, the cheaper tag under Flourishing Trade), risingtitle, risingend, risingcards and risingcards2 (the two tabs of Cards in Supply), kitsune (its choose-two dialog), sickness1 (the Sickness question), sickness (discarding for the Sickness Prophecy), lasting (cards left in play), boat (the cards page with the Riverboat card), eastward (the Heading East setup), and moving, banner, dealing, winner, puff, rolling, closing and glint (a moment of each animation), and fxsun, fxwake, fxowing, fxpaying, fxwind, fxbought and fxleap (Rising Sun's animations, a fourth entry of the parameter saying how many milliseconds in)
   (the other screens); the default file is
   build/dominion-table.bmp and the default scale is 2. */
PROPATH = "src,tests," + PROPATH.
RUN tools/preview-dominion-table-draw.p.
