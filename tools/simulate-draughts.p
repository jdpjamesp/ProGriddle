/* Plays the adaptive draughts computer against a stand-in human of fixed strength with no window, to
   check that the computer's level settles where the human wins about half the games. From the
   repository root:

     _progres -b -T "%TEMP%\ProGriddle" -p tools/simulate-draughts.p -param "humanLevel|games|seed"

   For example "60|30|1" plays 30 games against a human who plays at level 60. It prints one line per
   game: the number, the side the human had, the result, the half moves, the seconds and the level the
   computer will play at next. Not a test (it takes minutes). */
PROPATH = "src,tests," + PROPATH.
RUN tools/simulate-draughts-run.p.
