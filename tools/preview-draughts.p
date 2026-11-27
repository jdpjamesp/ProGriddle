/* Draws a picture of draughts into a BMP file with no window and no keyboard, so that the look can be checked from a script. It sets the
   PROPATH (a program that names classes cannot do it before its own USING statements) and runs tools/preview-draughts-draw.p. From the
   repository root:

     _progres -b -T "%TEMP%\ProGriddle" -p tools/preview-draughts.p -param "scenario|file.bmp"

   The scenarios are start, pick (a piece picked up in the opening), mid (a middle game with kings and a piece picked), won and lost. */
PROPATH = "src,tests," + PROPATH.
RUN tools/preview-draughts-draw.p.
