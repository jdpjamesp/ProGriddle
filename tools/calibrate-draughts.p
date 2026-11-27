/* Measures how many hundredths of a man the adaptive computer gives away per move at each level, with the same measure the player
   profile uses for the player's moves (DraughtsSearch:MoveLoss, 3 half moves deep, 2500 positions). It plays the computer against itself
   at each level and prints the average. The table it prints is what DraughtsProfile:LevelForLoss is built from. From the repository root:

     _progres -b -T "%TEMP%\ProGriddle" -p tools/calibrate-draughts.p -param "gamesPerLevel|seed"

   For example "3|1". It takes several minutes. Not a test. */
PROPATH = "src,tests," + PROPATH.
RUN tools/calibrate-draughts-run.p.
