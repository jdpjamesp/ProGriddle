"""Regenerates dominion-art.md and every dominion-*.png.

Needs Python 3 and Pillow (pip install pillow). From this folder:
    python run_all.py            writes into the parent folder (docs/design)
    python run_all.py some/dir   writes into some/dir
"""
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
os.chdir(HERE)
sys.path.insert(0, HERE)
out = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..'))

import preview
import extra
import check
import preview_rs
import extra_rs

shots = preview.main(out)
st = extra.states(os.path.join(out, 'dominion-states.png'))
extra.screens(os.path.join(out, 'dominion-screens.png'))
extra.effects(os.path.join(out, 'dominion-effects.png'))
extra.sprite_sheet(os.path.join(out, 'dominion-sprites.png'))
extra.picture_sheet(os.path.join(out, 'dominion-pictures.png'))
check.colour_check(os.path.join(out, 'dominion-colour-check.png'),
                   [shots['dominion-preview.png'], shots['dominion-preview-opponent.png'], shots['dominion-preview-details.png']])
shots_rs = preview_rs.main(out)
rs = extra_rs.main(out)
check.colour_check(os.path.join(out, 'dominion-risingsun-colour-check.png'),
                   [shots_rs['dominion-preview-risingsun.png'], shots_rs['dominion-preview-risingsun-awake.png'],
                    shots_rs['dominion-preview-risingsun-eleven.png'], rs['setup']])
bad = check.validate() + check.validate_rs()
print('sprite check:', 'passed' if not bad else bad)
print('palette:', check.count_distinct(), 'distinct colours')
subprocess.check_call([sys.executable, 'doc.py', os.path.join(out, 'dominion-art.md')])
print('written to', out)
