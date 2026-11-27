/* Plays a whole game of Dominion between computer players with no window and no keyboard, and writes the log and the final scores to a text file, so the rules and the computer players can be checked from a script. It sets the PROPATH (a program that names classes cannot do it before its own USING statements) and runs tools/preview-dominion-game.p. From the repository root:

     _progres -b -T "%TEMP%\ProGriddle" -p tools/preview-dominion.p -param "seed|players|file.txt"

   seed is any whole number, players is 2 to 4, and the file is the report (the default is build/dominion-game.txt). */
PROPATH = "src,tests," + PROPATH.
RUN tools/preview-dominion-game.p.
