"""Simula un patró i en desa el resultat (el fa servir `build_cloth.py`).

  blender -b --factory-startup --python cloth/simulate.py -- <genere> <tipus> <fitxer.npz>
"""
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.dirname(HERE)]

import numpy as np  # noqa: E402

import drape  # noqa: E402
import patterns  # noqa: E402

gender, kind, out = sys.argv[sys.argv.index("--") + 1:][:3]
start = time.time()
body = drape.Body(gender)
pattern, pin, sim = patterns.KINDS[kind](body)
rest, fallen, tris, joints, weights = drape.simulate(body, pattern, pin, **sim)
np.savez(out, rest=rest, sim=fallen, tris=tris, joints=joints, weights=weights,
         body=body.pose(body.pos, body.joints, body.weights), btris=body.tris)
print("TELA %s %s: %d punts, %.0f s" % (gender, kind, len(rest), time.time() - start), flush=True)
