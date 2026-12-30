"""Tanca les mans del jugador sobre cada arma i en desa la postura.

Per a cada arma col·loca el palmell contra l'empunyadura i plega cada dit, falange
a falange, fins que toca la malla real de l'arma. L'índex busca el gallet i el
polze, l'altra banda. El resultat és una taula: el joc no hi fa cap càlcul.

Ús (Blender 5.x, sense finestra):
  blender -b --factory-startup --python build_weapon_grips.py -- [arma...] [--preview=DIR]

Sense armes, les refà totes i desa ../hero_extra/weapon_grips.json. Eixos de les
taules d'aquí: Blender (y endavant, z amunt); el JSON surt en eixos de Godot.
"""
import json
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Quaternion, Vector
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
WEAPONS_DIR = os.path.normpath(os.path.join(HERE, "..", "hero_extra"))
CHARACTERS = os.path.normpath(os.path.join(HERE, "..", "characters"))
OUT = os.path.join(WEAPONS_DIR, "weapon_grips.json")

FINGERS = ("index", "middle", "ring", "pinky")
PALM_PRESS = 0.0020      # el palmell s'aixafa una mica contra l'arma
FINGER_PRESS = 0.0008
CURL_LIMITS = np.radians([82.0, 100.0, 62.0])
# Mà de suport d'una pistola (radians): quant s'obre la mà cap enfora i quant creua
# l'empunyadura. Els dits han de mirar endavant, en línia amb l'avantbraç: si miren
# enfora i avall, el canell queda doblegat més de 90 graus.
SUPPORT_YAW = 0.0
SUPPORT_SKEW = 0.15
# Quant creua en diagonal el guardamà la mà esquerra: amb menys, els dits queden
# de través i el canell es doblega cap enfora.
FORE_SKEW = math.radians(48)
# Mà esquerra al carregador (radians): cap endins i cap amunt, perquè l'avantbraç hi
# arriba de baix i de l'esquerra.
MAG_YAW = 0.35
MAG_SKEW = 0.35
PULL_DEGREES = (2.0, 9.0, 7.0)
CURL_SPEED = np.array([0.9, 1.0, 0.62])
# Escala i gir que `weapon_viewmodel.gd` dona al model (MELEE_SCALE,
# THROW_MODEL_SCALE i BLADE_SPIN): la mà es tanca sobre l'arma tal com es veu.
MELEE = 0.85
THROW = 0.82


def gun(file, top, low, trig, left=None, mag=None, **kw):
    """Arma amb puny: dos punts (y, z) de l'eix del puny i el gallet."""
    return dict(file=file, top=top, low=low, trig=trig, left=left, mag=mag, **kw)


def fore(y, **kw):
    return dict(kind="fore", y=y, **kw)


def wrap(**kw):
    return dict(kind="wrap", **kw)


def club(file, right, left=None, scale=MELEE, spin=0.0):
    return dict(file=file, club=right, left=left, scale=scale, spin=spin, trig=None, mag=None)


GRIPS = {
    "pistola_plom": gun("PistolaPlom", (-.013, -.030), (-.0235, -.070), (.0480, .0010), wrap(), (-.030, -.110)),
    "pistola_casolana": gun("PistolaCasolana", (-.022, -.030), (-.0325, -.070), (.0420, .0010), wrap(), (-.035, -.105)),
    "glock_17": gun("Glock17", (-.011, -.030), (-.0215, -.070), (.0530, -.0010), wrap(), (-.025, -.100)),
    "colt_1911": gun("Colt1911", (-.010, -.030), (-.018, -.070), (.0480, .0010), wrap(), (-.022, -.098)),
    "colt_python": gun("ColtPython", (-.017, -.034), (-.0295, -.072), (.0380, .0010), wrap(), (.045, .030)),
    "taser_x26": gun("TaserX26", (-.0115, -.030), (-.0195, -.070), (.0510, .0000), wrap(), (.130, .040)),
    "uzi": gun("Uzi", (-.002, -.034), (-.001, -.074), (.0510, .0020), fore(.125), (.000, -.190)),
    "mp5": gun("MP5", (-.0075, -.032), (-.0165, -.072), (.0490, .0000), fore(.235), (.135, -.165)),
    "ak47": gun("AK47", (-.0195, -.034), (-.034, -.074), (.0410, .0000), fore(.275), (.150, -.120)),
    "m4a1": gun("M4A1", (-.0175, -.032), (-.031, -.072), (.0410, .0020), fore(.265), (.125, -.130)),
    "cetme_c": gun("CetmeC", (-.016, -.034), (-.0305, -.074), (.0450, -.0030), fore(.290), (.125, -.110)),
    "dragunov_svd": gun("DragunovSVD", (-.018, -.032), (-.034, -.072), (.0410, .0020), fore(.300), (.123, -.060)),
    "arc_voltage": gun("ArcVoltage", (-.0375, -.030), (-.051, -.070), None, fore(.150), (.100, .000)),
    "mauser_m43": gun("MauserM43", (-.040, .018), (-.085, -.006), (.0340, .0040), fore(.250), (.020, .085), wrist=True),
    "winchester_94": gun("Winchester94", (-.042, .026), (-.088, .012), (.0340, .0030), fore(.240), (.080, .045), wrist=True),
    "remington_870": gun("Remington870", (-.040, .026), (-.070, -.006), (.0400, .0050), fore(.330), (.110, .030), wrist=True),
    "escopeta_rovell": gun("EscopetaRovell", (-.050, -.010), (-.080, -.040), (.0360, .0040), fore(.170), (.060, .060), wrist=True),
    "barra_ferro": club("BarraFerro", .100),
    "bat_violencia": club("BatViolencia", .100),
    "quitapenas": club("Quitapenas", .120, scale=THROW),
    "matxet": club("Matxet", .058, spin=0.95),
    "katana": club("Katana", .185, .070, spin=0.85),
}

# Armes sense carregador extraïble: la mà hi porta la munició entre el polze i
# l'índex. Peça de HE_Municio, on entra a l'arma, per on s'agafa la peça i el seu
# mig gruix, cap on van els dits i cap on mira el palmell.
# La mà ve sempre de l'esquerra i de sota: per dalt, el braç taparia l'arma.
BELOW = ((.25, .65, .72), (.75, -.60, .28))
SIDE = ((.45, .55, .70), (.80, -.55, -.10))
LOADS = {
    "pistola_casolana": ("Cartutx9", (.004, .022, .066), (0, 0, 0), .0049, *SIDE),
    "escopeta_rovell": ("CartutxPostes", (-.0158, -.008, .048), (0, -.012, 0), .0098, *BELOW),
    "mauser_m43": ("Pinta", (.0, .100, .112), (0, -.004, .012), .0058, *SIDE),
    "winchester_94": ("Cartutx3030", (.010, .085, .022), (0, -.010, 0), .0056, *BELOW),
    "remington_870": ("CartutxPostes", (.0, .105, .016), (0, -.012, 0), .0098, *BELOW),
    "colt_python": ("CarregadorRapid", (-.0370, -.008, .0320), (0, -.0295, 0), .0080, *BELOW),
}
# Cartutx del Taser: és un carregador, però petit i es treu amb la mateixa pinça.
TASER_HOLD = (None, None, (0, .110, .039), .0165, *BELOW)

# Mà que acciona el forrellat o la maneta: costat, on l'agafa, mig gruix i cap on van
# els dits i el palmell. La postura es desa a `rack`, respecte de l'arma tancada.
RIGHT_BELOW = ((-.50, .80, .20), (.10, -.20, 1))
LEFT_BELOW = ((.45, .80, .25), (0, -.20, 1))
RACKS = {
    "ak47": ("r", (.030, .139, .0600), .0055, *RIGHT_BELOW),
    "dragunov_svd": ("r", (.030, .155, .0625), .0045, *RIGHT_BELOW),
    "mauser_m43": ("r", (.0385, .019, .0210), .0100, *RIGHT_BELOW),
    "mp5": ("l", (-.030, .2955, .0865), .0065, *LEFT_BELOW),
    "cetme_c": ("l", (-.038, .386, .0905), .0075, *LEFT_BELOW),
    "uzi": ("l", (0, .090, .0950), .0120, *SIDE),
}


def unit(v):
    v = np.asarray(v, float)
    return v / max(np.linalg.norm(v), 1e-12)


def rot(axis, angle):
    x, y, z = unit(axis)
    c, s, t = math.cos(angle), math.sin(angle), 1 - math.cos(angle)
    return np.array([[t*x*x+c, t*x*y-s*z, t*x*z+s*y], [t*x*y+s*z, t*y*y+c, t*y*z-s*x],
                     [t*x*z-s*y, t*y*z+s*x, t*z*z+c]])


class Hand:
    """Mà amb pell lineal calculada a mà: articulacions en espai de repòs."""

    def __init__(self, arms, rig, side):
        self.side = side
        self.bones = ["hand_" + side] + ["%s_%02d_%s" % (f, i, side)
                                         for f in ("thumb",) + FINGERS for i in (1, 2, 3)]
        self.idx = {b: i for i, b in enumerate(self.bones)}
        self.head = {b: np.array(rig.data.bones[b].head_local) for b in self.bones}
        self.tail = {b: np.array(rig.data.bones[b].tail_local) for b in self.bones}
        names = {g.index: g.name for g in arms.vertex_groups}
        co, w = [], []
        remap = {}
        fore_name = "lowerarm_" + side
        for v in arms.data.vertices:
            row = np.zeros(len(self.bones))
            total = 0.0
            for g in v.groups:
                n = names[g.group]
                if n in self.idx:
                    row[self.idx[n]] += g.weight
                    total += g.weight
                elif n == fore_name:
                    row[0] += g.weight
            if total > 0.15:
                remap[v.index] = len(co)
                co.append(v.co[:])
                w.append(row / row.sum())
        self.co = np.array(co)
        self.w = np.array(w)
        self.faces = [[remap[i] for i in p.vertices] for p in arms.data.polygons
                      if all(i in remap for i in p.vertices)]
        self.dom = self.w.argmax(axis=1)
        # Marc del palmell: f cap als dits, a del dit petit a l'índex, n enfora del palmell.
        W, M = self.head[self.bones[0]], self.head["middle_01_" + side]
        self.wrist = W
        f = unit(M - W)
        a = self.head["index_01_" + side] - self.head["pinky_01_" + side]
        a = unit(a - f * a.dot(f))
        n = np.cross(a, f) if side == "r" else np.cross(f, a)
        self.frame = np.stack([f, a, n], axis=1)
        self.palm = W + (M - W) * 0.80
        self.axes = {}
        for finger in FINGERS:
            d = unit(self.head["%s_02_%s" % (finger, side)] - self.head["%s_01_%s" % (finger, side)])
            self.axes[finger] = unit(np.cross(d, n))
        self.n, self.f, self.a = n, f, a
        self.delta = {b: np.eye(3) for b in self.bones}

    def chain(self, finger):
        return ["%s_%02d_%s" % (finger, i, self.side) for i in (1, 2, 3)]

    def bend(self, finger, rots):
        """Rotacions locals (eixos de repòs) acumulades de la base a la punta."""
        acc = np.eye(3)
        for b, r in zip(self.chain(finger), rots):
            acc = acc @ r
            self.delta[b] = acc

    def joints(self):
        """Transformacions rígides (R, t) de cada os, amb la mà en repòs."""
        out = [(np.eye(3), np.zeros(3))]
        for finger in ("thumb",) + FINGERS:
            pos = None
            for k, b in enumerate(self.chain(finger)):
                if k == 0:
                    pos = self.head[b]
                else:
                    pr = self.delta[self.chain(finger)[k-1]]
                    pos = pos + pr @ (self.head[b] - self.head[self.chain(finger)[k-1]])
                out.append((self.delta[b], pos - self.delta[b] @ self.head[b]))
        return out

    def posed(self, sel=None):
        co = self.co if sel is None else self.co[sel]
        w = self.w if sel is None else self.w[sel]
        out = np.zeros_like(co)
        for i, (r, t) in enumerate(self.joints()):
            m = w[:, i] > 0
            if m.any():
                out[m] += w[m, i:i+1] * (co[m] @ r.T + t)
        return out

    def point(self, bone, p):
        r, t = self.joints()[self.idx[bone]]
        return r @ p + t


class Placement:
    def __init__(self, hand, f, a, n, target):
        self.R = np.stack([f, a, n], axis=1) @ hand.frame.T
        self.pos = target - self.R @ hand.palm
        self.hand = hand

    def world(self, pts):
        return pts @ self.R.T + self.pos


PROBES = [Vector(d).normalized() for d in ((1, .13, .21), (-1, .17, .11), (.12, .09, 1), (.07, -.15, -1), (.1, 1, .05))]


def inside(tree, p):
    """Prop d'una aresta la normal més propera enganya: es confirma amb raigs."""
    votes = 0
    for d in PROBES:
        _l, nor, _i, _d = tree.ray_cast(p, d, 0.4)
        if nor is not None:
            votes += 1 if nor.dot(d) > 0 else -1
    return votes > 0


def depth(tree, pts):
    """Penetració de cada punt (positiva a dins)."""
    out = np.empty(len(pts))
    for i, p in enumerate(pts):
        loc, nor, _i, dist = tree.find_nearest(Vector(p), 0.06)
        if loc is None:
            out[i] = -0.06
        else:
            v = Vector(p)
            out[i] = dist if (v - loc).dot(nor) < 0 and inside(tree, v) else -dist
    return out


def close_finger(hand, place, tree, finger):
    base = hand.idx["%s_01_%s" % (finger, hand.side)]
    sel = [np.where(hand.dom == base + k)[0][::2] for k in range(3)]
    every = np.concatenate(sel)
    owner = np.concatenate([np.full(len(s), k) for k, s in enumerate(sel)])
    axis = hand.axes[finger]
    ang = np.radians([-14.0, -10.0, -4.0])
    moving = [True] * 3
    step = math.radians(2.5)
    for _ in range(60):
        if not any(moving):
            break
        trial = ang.copy()
        for k in range(3):
            if moving[k]:
                trial[k] = min(ang[k] + step * CURL_SPEED[k], CURL_LIMITS[k])
        hand.bend(finger, [rot(axis, t) for t in trial])
        d = depth(tree, place.world(hand.posed(every)))
        # Una falange que ja no pot moure cap articulació seva no atura les altres.
        hit = [any(moving[:k + 1]) and d[owner == k].max(initial=-1) > FINGER_PRESS for k in range(3)]
        if any(hit):
            last = max(k for k in range(3) if hit[k])
            for k in range(last + 1):
                moving[k] = False
            hand.bend(finger, [rot(axis, t) for t in ang])
            continue
        if np.allclose(trial, ang):
            break
        ang = trial
    hand.bend(finger, [rot(axis, t) for t in ang])
    return ang


def search(cost, x0, steps, lo, hi, rounds=5):
    x, best = np.array(x0, float), None
    best = cost(x)
    steps = np.array(steps, float)
    for _ in range(rounds):
        improved = True
        while improved:
            improved = False
            for i in range(len(x)):
                for s in (1, -1):
                    y = x.copy()
                    y[i] = np.clip(y[i] + s * steps[i], lo[i], hi[i])
                    c = cost(y)
                    if c < best - 1e-9:
                        x, best, improved = y, c, True
        steps = steps * 0.5
    return x, best


def aim_index(hand, place, tree, target):
    """El tou de l'índex al gallet, sense travessar el guardamà."""
    chain = hand.chain("index")
    axis = hand.axes["index"]
    sel = np.where(np.isin(hand.dom, [hand.idx[b] for b in chain]))[0][::3]
    pad = hand.head[chain[2]] * 0.35 + hand.tail[chain[2]] * 0.65 + hand.n * 0.007

    def pose(x):
        hand.bend("index", [rot(hand.n, x[3]) @ rot(axis, x[0]), rot(axis, x[1]), rot(axis, x[2])])

    def cost(x):
        pose(x)
        tip = place.world(hand.point(chain[2], pad)[None])[0]
        pen = np.clip(depth(tree, place.world(hand.posed(sel))) - 0.001, 0, None)
        return np.sum((tip - target) ** 2) * 1e4 + (pen ** 2).sum() * 3e4 + 0.02 * x[3] ** 2

    lim = np.radians
    # Uns quants inicis: el guardamà fa mínims locals on el dit queda a fora.
    tries = [search(cost, lim(x0), lim([16, 16, 10, 8]), lim([-20, -8, -4, -16]), lim([80, 95, 55, 16]))
             for x0 in ([20, 25, 12, 0], [50, 45, 20, 0], [35, 70, 30, 6], [5, 45, 25, -10])]
    x, _c = min(tries, key=lambda t: t[1])
    pose(x)
    return x


def place_thumb(hand, place, tree, target):
    chain = hand.chain("thumb")
    d = unit(hand.head[chain[2]] - hand.head[chain[1]])
    flex = unit(np.cross(d, hand.n))          # cap al palmell
    side_axis = unit(np.cross(d, flex))
    sel = np.where(np.isin(hand.dom, [hand.idx[b] for b in chain]))[0][::3]
    pad = hand.head[chain[2]] * 0.4 + hand.tail[chain[2]] * 0.6
    inward = unit(hand.a * -1.0)

    def pose(x):
        hand.bend("thumb", [rot(flex, x[0]) @ rot(side_axis, x[1]) @ rot(d, x[2]),
                            rot(unit(flex * 0.5 + side_axis * 0.5), x[3]),
                            rot(unit(flex * 0.5 + side_axis * 0.5), x[4])])

    def cost(x):
        pose(x)
        tip = place.world(hand.point(chain[2], pad)[None])[0]
        dep = depth(tree, place.world(hand.posed(sel)))
        pen = np.clip(dep - 0.001, 0, None)
        gap = max(0.0, -dep.max())
        return (np.sum((tip - target) ** 2) * 1e4 + (pen ** 2).sum() * 3e4 + gap * 40
                + 0.15 * np.sum(np.square(x)))

    lim = np.radians
    x, _c = search(cost, [0, 0, 0, 0, 0], lim([16, 16, 12, 12, 12]),
                   lim([-30, -45, -35, -35, -35]), lim([55, 45, 35, 45, 55]))
    pose(x)
    return x


def weapon_mesh(row):
    bpy.ops.import_scene.gltf(filepath=os.path.join(WEAPONS_DIR, "HE_%s.glb" % row["file"]))
    vs, fs = [], []
    m = rot((0, 0, 1), row.get("spin", 0.0)) * row.get("scale", 1.0)
    for o in list(bpy.context.selected_objects):
        if o.type == "MESH":
            b = len(vs)
            vs += [m @ np.array(o.matrix_world @ v.co) for v in o.data.vertices]
            fs += [[b + i for i in p.vertices] for p in o.data.polygons]
        bpy.data.objects.remove(o)
    return vs, fs


def tree_of(*meshes):
    vs, fs = [], []
    for v, f in meshes:
        b = len(vs)
        vs += [Vector(p) for p in v]
        fs += [[b + i for i in p] for p in f]
    return BVHTree.FromPolygons(vs, fs)


def settle(hand, place, tree, n):
    """Arrima el palmell a l'arma al llarg de la seva normal fins que hi pressiona."""
    # Només la franja on descansa el mànec: el tou del polze és tou i s'hi adapta.
    palm = np.where((hand.dom == 0) & (hand.w[:, hand.idx["thumb_01_" + hand.side]] < 0.12))[0]
    along = (hand.co[palm] - hand.palm) @ hand.f
    palm = palm[(along > -0.022) & (along < 0.030)]
    base = place.pos.copy()
    # Primer contacte des de fora, encara que la malla sigui oberta i no tingui «dins».
    for off in np.arange(-0.09, 0.03, 0.001):
        place.pos = base + n * off
        if depth(tree, place.world(hand.co[palm])).max() > -0.0008:
            break
    place.pos = base + n * (off + PALM_PRESS)


def solve(hand, tree, f, a, n, center, thumb, trig=None, fingers=FINGERS):
    hand.delta = {b: np.eye(3) for b in hand.bones}
    place = Placement(hand, f, a, n, center)
    settle(hand, place, tree, n)
    for finger in fingers:
        if finger == "index" and trig is not None:
            aim_index(hand, place, tree, trig)
        else:
            close_finger(hand, place, tree, finger)
    place_thumb(hand, place, tree, thumb(place))
    return place


def frame_from(a, n, skew=0.0, right=True):
    """Marc (f, a, n) ortogonal; `skew` creua el mànec en diagonal pel palmell."""
    a = unit(a)
    n = unit(np.asarray(n, float) - a * np.dot(n, a))
    r = rot(n, skew)
    a = r @ a
    f = np.cross(n, a) if right else np.cross(a, n)
    return f, a, n


def solve_right(row, hand, tree):
    if "club" in row:
        s = row["scale"]
        c = np.array([0, 0, row["club"] * s])
        f, a, n = frame_from((0, 0, 1), (-1, 0.15, 0), math.radians(-10))
        return solve(hand, tree, f, a, n, c, lambda p: c + np.array([-.020, .012, .030]))
    top, low = (np.array([0, *p]) for p in (row["top"], row["low"]))
    g = unit(top - low)
    if row.get("wrist"):   # coll de culata: els dits hi creuen en diagonal
        # El canell ha de venir de darrere i de baix, no de sobre: taparia la mira.
        n = np.array([-math.cos(.30), math.sin(.30), 0])
        f, a, n = frame_from((0, .30, 1), n)
        thumb = lambda p: top + np.array([-.020, .030, .016])
    else:
        n = np.array([-math.cos(.50), math.sin(.50), 0])
        f, a, n = frame_from(g, n, math.radians(-6))
        thumb = lambda p: top + g * 0.036 + np.array([-.020, .022, 0])
    trig = None if row["trig"] is None else np.array([0, row["trig"][0] + .004, row["trig"][1]])
    return solve(hand, tree, f, a, n, top, thumb, trig)


def solve_left(row, hand, tree, right, place, meshes):
    spec = row["left"]
    if "club" in row:
        s = row["scale"]
        c = np.array([0, 0, spec * s])
        f, a, n = frame_from((0, 0, 1), (1, 0.15, 0), math.radians(10), right=False)
        return solve(hand, tree, f, a, n, c, lambda p: c + np.array([.020, .012, .030]))
    if spec["kind"] == "fore":
        # Uns quants raigs: el guardamà pot tenir ranures just a la vertical.
        hits = [tree.ray_cast(Vector((x, spec["y"] + dy, -.3)), Vector((0, 0, 1)))[0]
                for x in (0, .004, -.004) for dy in (0, .008, -.008)]
        c = np.array([0, spec["y"], min(h.z for h in hits if h is not None) + 0.012])
        n = np.array([-math.sin(.22), 0, math.cos(.22)])
        f, a, n = frame_from((0, 1, 0), n, FORE_SKEW, right=False)
        return solve(hand, tree, f, a, n, c, lambda p: c + np.array([-.034, .030, .026]))
    # Mà de suport d'una pistola: embolcalla els dits de la dreta.
    both = tree_of(*meshes, (place.world(right.posed()), right.faces))
    top, low = (np.array([0, *p]) for p in (row["top"], row["low"]))
    g = unit(top - low)
    c = top - g * 0.010 + np.array([0, .022, 0])
    n = np.array([math.cos(SUPPORT_YAW), math.sin(SUPPORT_YAW), 0])
    f, a, n = frame_from(g, n, SUPPORT_SKEW, right=False)
    return solve(hand, both, f, a, n, c, lambda p: top + g * 0.040 + np.array([-.026, .050, 0]))


# --- Sortida en eixos de Godot (x, z, -y) -----------------------------------

C = np.array([[1, 0, 0], [0, 0, 1], [0, -1, 0]], float)


def solve_magazine(row, hand, tree):
    """Mà esquerra al carregador (o a la finestra de càrrega) per a la recàrrega."""
    c = np.array([0, *row["mag"]])
    f, a, n = frame_from((0, .15, 1), (math.cos(MAG_YAW), -math.sin(MAG_YAW), 0), MAG_SKEW, right=False)
    return solve(hand, tree, f, a, n, c, lambda p: c + np.array([-.020, .010, .040]))


def solve_load(spec, hand, tree, fold=False):
    """Pinça de polze i índex sobre una peça petita."""
    _piece, _at, hold, r, f, n = spec
    hold, f = np.array(hold, float), unit(f)
    n = unit(np.asarray(n, float) - f * np.dot(n, f))
    a = np.cross(n, f) if hand.side == "l" else np.cross(f, n)
    hand.delta = {b: np.eye(3) for b in hand.bones}
    place = Placement(hand, f, a, n, hold - f * .048 - n * .040 - a * .012)
    x = aim_index(hand, place, tree, hold + n * r)
    for finger, more in (("middle", 1.12), ("ring", 1.25), ("pinky", 1.35)):
        # Al costat d'una arma els altres dits es pleguen del tot: la travessarien.
        curl = CURL_LIMITS * .94 if fold else np.minimum(x[:3] * more + .10, CURL_LIMITS)
        hand.bend(finger, [rot(hand.axes[finger], t) for t in curl])
    place_thumb(hand, place, tree, hold - n * (r + .007))
    return place


def ammo_trees():
    bpy.ops.object.select_all(action="DESELECT")
    bpy.ops.import_scene.gltf(filepath=os.path.join(WEAPONS_DIR, "HE_Municio.glb"))
    out, raw = {}, {}
    for o in list(bpy.context.selected_objects):
        if o.type == "MESH":
            raw[o.name] = ([np.array(o.matrix_world @ v.co) for v in o.data.vertices],
                           [list(p.vertices) for p in o.data.polygons])
            out[o.name] = tree_of(raw[o.name])
        bpy.data.objects.remove(o)
    return out, raw


def godot_quat(r):
    from mathutils import Matrix
    q = Matrix((C @ r @ C.T).tolist()).to_quaternion()
    return [round(x, 5) for x in (q.x, q.y, q.z, q.w)]


def godot_vec(v):
    return [round(float(x), 5) for x in C @ np.asarray(v, float)]


def record(hand, place):
    return {
        "pos": godot_vec(place.R @ hand.wrist + place.pos),
        "rot": godot_quat(place.R),
        "fingers": {b[:-2]: godot_quat(hand.delta[b]) for b in hand.bones[1:]},
    }


def preview(name, folder, weapon, hands):
    scene = bpy.context.scene
    for o in list(bpy.data.objects):
        if o.name.startswith("PV"):
            bpy.data.objects.remove(o)
    for k, (vs, fs, col) in enumerate([(*weapon, (.25, .27, .32, 1))] + [
            (p.world(h.posed()), h.faces, (.85, .55, .42, 1)) for h, p in hands]):
        me = bpy.data.meshes.new("PV")
        me.from_pydata([tuple(v) for v in vs], [], fs)
        for poly in me.polygons:
            poly.use_smooth = k > 0
        ob = bpy.data.objects.new("PV%d" % k, me)
        ob.color = col
        scene.collection.objects.link(ob)
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.color_type = "OBJECT"
    scene.display.shading.show_cavity = True
    scene.render.resolution_x, scene.render.resolution_y = 520, 420
    cam = bpy.data.objects.get("Cam") or bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    if cam.name not in scene.collection.objects:
        scene.collection.objects.link(cam)
    scene.camera = cam
    cam.data.type = "ORTHO"
    allv = np.concatenate([p.world(h.posed()) for h, p in hands])
    lo, hi = allv.min(0), allv.max(0)
    mid = (lo + hi) / 2
    cam.data.ortho_scale = max(np.linalg.norm(hi - lo) * 1.05, 0.2)
    for v, d in (("dreta", (1, -.25, .15)), ("esquerra", (-1, -.25, .15)), ("davant", (-.5, 1, .1)),
                 ("sota", (.35, .2, -1))):
        d = Vector(d).normalized()
        cam.location = Vector(mid) + d * 2
        cam.rotation_euler = d.to_track_quat("Z", "Y").to_euler()
        scene.render.filepath = os.path.join(folder, "%s_%s.png" % (name, v))
        bpy.ops.render.render(write_still=True)


def main():
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    folder = next((a.split("=", 1)[1] for a in args if a.startswith("--preview=")), "")
    out_path = next((a.split("=", 1)[1] for a in args if a.startswith("--out=")), OUT)
    ids = [a for a in args if not a.startswith("--")] or list(GRIPS)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=os.path.join(CHARACTERS, "fp_arms_male.glb"))
    arms = next(o for o in bpy.data.objects if o.type == "MESH" and o.name.startswith("Arms"))
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    right, left = Hand(arms, rig, "r"), Hand(arms, rig, "l")
    arms.hide_render = True
    trees, ammo = ammo_trees()
    data = {}
    for key in ids:
        row = GRIPS[key]
        mesh = weapon_mesh(row)
        tree = tree_of(mesh)
        p = solve_right(row, right, tree)
        entry = {"right": record(right, p)}
        if row["trig"] is not None:   # l'índex prement el gallet
            axis = right.axes["index"]
            pull = np.eye(3)
            squeezed = {}
            for b, deg in zip(right.chain("index"), PULL_DEGREES):
                pull = pull @ rot(axis, math.radians(deg))
                squeezed[b[:-2]] = godot_quat(right.delta[b] @ pull)
            entry["pull"] = squeezed
        hands = [(right, p)]
        if row["left"] is not None:
            q = solve_left(row, left, tree, right, p, [mesh])
            entry["left"] = record(left, q)
            hands.append((left, q))
        if key in LOADS:   # munició solta: la postura és respecte de la peça
            spec = LOADS[key]
            q = solve_load(spec, left, trees[spec[0]])
            entry["load"] = record(left, q) | {"piece": spec[0], "at": godot_vec(spec[1])}
            if folder:
                preview(key + "_load", folder, ammo[spec[0]], [(left, q)])
        elif key == "taser_x26":
            entry["mag"] = record(left, solve_load(TASER_HOLD, left, tree))
        elif row["mag"]:
            entry["mag"] = record(left, solve_magazine(row, left, tree))
        if key in RACKS:
            side, at, r, f, n = RACKS[key]
            hand = right if side == "r" else left
            q = solve_load((None, None, at, r, f, n), hand, tree, fold=True)
            entry["rack"] = record(hand, q) | {"hand": side, "at": godot_vec(at)}
            if folder:
                preview(key + "_rack", folder, mesh, [(hand, q)])
        data[key] = entry
        print("[grips]", key, flush=True)
        if folder:
            preview(key, folder, mesh, hands)
    with open(out_path, "w", encoding="utf-8", newline="\n") as fh:
        json.dump(data, fh, separators=(",", ":"), sort_keys=True)


main()
