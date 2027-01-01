"""Ajudants dels dos kits d'hospital: el genèric (`HOS_`) i el de Terrassa (`HUT_`)."""
import bmesh

from ciutats_parts import *  # noqa: F401,F403
from ciutats_parts import P  # noqa: F401
from kit_lib import text as words  # noqa: F401
from kit_modulos import SEAMLESS, _loosen  # noqa: F401
from mz_parts import PLANKG, SHEET, bars, boxes, lights, pierced, prism, ruin_windows, sills  # noqa: F401

CON, COND = "MAT_KcHutConcrete", "MAT_KcHutConcreteDark"
ALU, PANEL, BLUE, SHELL = "MAT_KcHutAlu", "MAT_KcHutPanel", "MAT_KcHutBlue", "MAT_KcHutShell"
FROST = "MAT_KcGlassFrost"
LETTER = "Barlow-SemiBold.ttf"


def unworn(obj, face="s"):
    """Separa les cares d'una peça que arriba a la junta amb el mòdul del costat: així el desgast de cantell no la dibuixa.

    `_loosen` desa cap on mira cada cara, i aquestes malles surten sense orientar: primer s'orienten. La paret foradada
    no té darrere; si queda del revés, es gira sencera."""
    axis, side = {"s": (1, -1), "n": (1, 1), "e": (0, 1), "w": (0, -1)}[face]
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    front = max(side * v.co[axis] for v in bm.verts)
    if sum(side * q.normal[axis] * q.calc_area() for q in bm.faces if all(side * v.co[axis] > front - 1e-4 for v in q.verts)) < 0:
        bmesh.ops.reverse_faces(bm, faces=bm.faces)
    bm.to_mesh(obj.data)
    bm.free()
    _loosen(obj)


def plain(face, rows, mat):
    """Caixes que arriben fins a la junta amb el mòdul del costat: cantells nets i sense desgast."""
    boxes(face, rows, mat)
    unworn(P[-1], face)


def spall(u, o, z, r, seed, mat=COND):
    """Recobriment saltat: clap rugós i dues barres rovellades al descobert."""
    rng = Random(seed)
    pts = [(u + r * rng.uniform(0.7, 1.15) * cos(tau * i / 9), z + r * 0.6 * rng.uniform(0.7, 1.15) * sin(tau * i / 9)) for i in range(9)]
    add(flat("s", pts, o - 0.03, o + 0.007, mat))
    bars([[place("s", u - r * 0.75, o + 0.012, z + q * r), place("s", u + r * 0.75, o + 0.016, z + q * r + 0.015)] for q in (-0.2, 0.2)], 0.018, RUST)


def door_leaf(u, o, w, h, hinge):
    """Fulla de porta de vestíbul: marc d'alumini, vidre, barra d'empènyer i sòcol d'acer."""
    boxes("s", [(u + s * (w / 2 - 0.045), o, h / 2, 0.09, 0.05, h) for s in (-1, 1)]
          + [(u, o, z, w - 0.18, 0.05, t) for z, t in ((h - 0.05, 0.10), (0.06, 0.12))], ALU)
    f("s", u, o - 0.004, h / 2, w - 0.17, 0.016, h - 0.2, GLASS, 0.0)
    f("s", u, o + 0.014, 0.26, w - 0.17, 0.03, 0.30, STEEL, 0.0)
    f("s", u, o + 0.016, 1.42, w - 0.17, 0.02, 0.10, FROST, 0.0)
    x = u - hinge * (w / 2 - 0.16)
    pipe([place("s", x, o + 0.02, 0.85), place("s", x, o + 0.085, 0.88), place("s", x, o + 0.085, 1.62), place("s", x, o + 0.02, 1.65)], 0.016, STEEL, 0.03, 8, 2)


def planter(x, y, seed):
    """Jardinera de formigó amb mates seques."""
    add(L.box((2.0, 0.80, 0.52), (x, y, 0.26), mat_name=CON, bevel=0.03, segs=1))
    add(L.box((1.78, 0.58, 0.04), (x, y, 0.515), mat_name="MAT_KcEarth", bevel=0.0))
    rng = Random(seed)
    for i in range(16):
        q, a = (x + rng.uniform(-0.75, 0.75), y + rng.uniform(-0.2, 0.2)), rng.random() * tau
        r, t = rng.uniform(0.10, 0.28), rng.uniform(0.25, 0.70)
        pipe([(*q, 0.50), (q[0] + r * 0.3 * cos(a), q[1] + r * 0.3 * sin(a), 0.52 + t * 0.6), (q[0] + r * cos(a), q[1] + r * sin(a), 0.52 + t)], 0.011, "MAT_KcDryLeaf", 0.05, 4, 2, 0.003)
    solid((2.0, 0.80, 0.6), (x, y, 0.3))
