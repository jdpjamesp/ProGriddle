/* Paints every Dominion card, at table size and at zoom size, onto a sheet in the colour of the desk and writes two BMP files, with no
   window and no keyboard, so the cards can be compared with the designer's previews from a script. It sets the PROPATH (a program that
   names classes cannot do it before its own USING statements) and runs tools/preview-dominion-cards-draw.p. From the repository root:

     _progres -b -T "%TEMP%\ProGriddle" -p tools/preview-dominion-cards.p -param "scale|prefix"

   scale is the whole number each pixel is shown at (the default is 2) and prefix starts the file names (the default is
   build/dominion-cards, which gives build/dominion-cards-table.bmp and build/dominion-cards-zoom.bmp). */
PROPATH = "src,tests," + PROPATH.
RUN tools/preview-dominion-cards-draw.p.
