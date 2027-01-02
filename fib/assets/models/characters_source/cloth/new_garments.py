"""Peces de roba noves, des del patró i sense textura pròpia.

  blender -b --factory-startup --python cloth/new_garments.py -- <genere> <peça> <carpeta_npz>

La tela surt de `simulate.py`; aquí se li fan la UV en metres, les vores amb
gruix i els afegits (butxaques, cinturó, caputxa, botons) amb les làmines de
`gear/gear_kit.py`. Els materials són els `FAB_*` de `CharacterFabrics`.
"""
import math
import os
import sys
import time

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "gear"), os.path.dirname(HERE)]

import drape as d  # noqa: E402
import finish as f  # noqa: E402
import glb_edit as ge  # noqa: E402
from build_gear import empty_glb, finish, save  # noqa: E402
from gear_kit import Gear, Rig  # noqa: E402

SKIN_GAP = 0.007
LIP = 0.0045           # Gruix que ensenyen les vores.


def limb_uv(body, pos, tris, dense):
    """UV en metres per a cada cantonada de triangle: tors i membres per separat."""
    parts = [("spine_01", None, 0.15)]
    for s in "lr":
        parts += [("upperarm_" + s, "hand_" + s, 0.055), ("thigh_" + s, "foot_" + s, 0.085)]
    share = np.zeros((len(pos), len(parts)))
    for k, n in enumerate(body.bones):
        for p, (a, _b, _r) in enumerate(parts):
            if p and n.endswith(a[-2:]) and n.startswith(("upperarm", "lowerarm", "hand") if a[0] == "u" else ("thigh", "calf", "foot")):
                share[:, p] += dense[:, k]
    share[:, 0] = 1.0 - share[:, 1:].sum(axis=1)
    owner = share[tris].sum(axis=1).argmax(axis=1)
    uv = np.zeros((len(tris), 3, 2))
    for p, (a, b, r) in enumerate(parts):
        mine = np.nonzero(owner == p)[0]
        if not len(mine):
            continue
        q = pos[tris[mine]]
        if b is None:
            ang, run = np.arctan2(q[..., 0], q[..., 2]), q[..., 1]
        else:
            o, axis = body.joint[a], body.joint[b] - body.joint[a]
            axis = axis / np.linalg.norm(axis)
            u = np.cross(axis, [0.0, 0.0, 1.0]) if a[0] == "u" else np.cross(axis, [1.0, 0, 0])
            u /= np.linalg.norm(u)
            v = np.cross(axis, u)
            e = q - o
            ang, run = np.arctan2(e @ v, e @ u), e @ axis
        ang = ang[:, :1] + (ang - ang[:, :1] + math.pi) % (2 * math.pi) - math.pi
        uv[mine] = np.stack([ang * r, run], axis=2)
    return uv


def lips(pos, tris, normal, dense):
    """Doblega les vores obertes cap endins perquè la tela tingui gruix."""
    e = np.concatenate([tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]])
    key = np.sort(e, axis=1)
    _u, first, count = np.unique(key, axis=0, return_index=True, return_counts=True)
    rim = e[first[count == 1]]
    who = np.unique(rim)
    edges, degree = d.neighbours(tris, len(pos))
    mean = np.zeros_like(pos)
    np.add.at(mean, edges[:, 0], pos[edges[:, 1]])
    np.add.at(mean, edges[:, 1], pos[edges[:, 0]])
    inward = mean / np.maximum(degree, 1)[:, None] - pos
    inward /= np.maximum(np.linalg.norm(inward, axis=1, keepdims=True), 1e-9)
    a = pos[who] - normal[who] * LIP
    b = pos[who] - normal[who] * LIP + inward[who] * 0.014
    at = np.full((2, len(pos)), -1)
    at[0, who], at[1, who] = len(pos) + np.arange(len(who)), len(pos) + len(who) + np.arange(len(who))
    x, y = rim[:, 0], rim[:, 1]
    new = [np.stack([y, x, at[0, x]], 1), np.stack([y, at[0, x], at[0, y]], 1),
           np.stack([at[0, y], at[0, x], at[1, x]], 1), np.stack([at[0, y], at[1, x], at[1, y]], 1)]
    return np.concatenate([pos, a, b]), np.concatenate([tris] + new), np.concatenate([dense, dense[who], dense[who]])


def clean_rims(pos, tris, times=40):
    """Allisa les vores obertes: el patró es talla per triangles i surten dentades."""
    e = np.sort(np.concatenate([tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]]), axis=1)
    u, count = np.unique(e, axis=0, return_counts=True)
    rim = u[count == 1]
    degree = np.bincount(rim.ravel(), minlength=len(pos))
    out = pos
    fixed = np.nonzero(degree != 2)[0]
    for _ in range(times):      # Endavant i endarrere: la vora no s'encongeix.
        out = d.laplacian(d.laplacian(out, rim, degree, 0.5, fixed), rim, degree, -0.52, fixed)
    # La tela del costat acompanya la vora.
    edges, near = d.neighbours(tris, len(pos))
    move, fixed = out - pos, np.nonzero(degree > 0)[0]
    for _ in range(12):
        move = d.laplacian(move, edges, near, 0.9, fixed)
    return pos + move


def span_chest(body, pos, tris, times=45):
    """La tela passa per sobre del pit sense marcar-ne el relleu petit."""
    y = body.joint["spine_03"][1]
    keep = (np.abs(pos[:, 1] - y) < 0.17) & (np.abs(pos[:, 0]) < 0.19) & (pos[:, 2] > 0.0)
    edges, degree = d.neighbours(tris, len(pos))
    out, fixed = pos, np.nonzero(~keep)[0]
    for _ in range(6):
        out = d.laplacian(out, edges, degree, 0.6, fixed)
    for _ in range(times):
        out = d.laplacian(d.laplacian(out, edges, degree, 0.6, fixed), edges, degree, -0.61, fixed)
    return out


def hug_armholes(body, pos, tris, limit=0.013):
    """A les peces sense mànigues, la sisa no fa punta sota l'aixella."""
    skin = body.pose(body.pos, body.joints, body.weights)
    trunk = body.part_weight(body.joints, body.weights, ("spine_", "pelvis", "clavicle_")) > 0.7
    bvh = d.tree(skin, body.tris[trunk[body.tris].all(axis=1)])
    y = body.joint["spine_03"][1]
    pull = d.smooth(y - 0.16, y - 0.06, pos[:, 1]) * d.smooth(0.09, 0.13, np.abs(pos[:, 0]))
    out = pos.copy()
    for i in np.nonzero(pull > 0.01)[0]:
        q, _n, _t, far = bvh.find_nearest(d.Vector(pos[i]))
        if far > limit:
            out[i] += (np.array(q) - pos[i]) * (1.0 - limit / far) * pull[i]
    edges, degree = d.neighbours(tris, len(pos))
    move, fixed = out - pos, np.nonzero(pull <= 0.01)[0]
    for _ in range(4):
        move = d.laplacian(move, edges, degree, 0.5, fixed)
    return pos + move


def cloth(gear, npz, mat, budget, puff=None, bare=False):
    """Afegeix la tela simulada a `gear` i en retorna la superfície en repòs."""
    body = d.Body(gear)
    k = np.load(npz)
    tris, posed = k["tris"], k["sim"]
    bones = len(body.bones)
    dense = np.zeros((len(posed), bones))
    np.add.at(dense, (np.arange(len(posed))[:, None], k["joints"]), k["weights"])
    posed = clean_rims(posed, tris)
    skin = d.tree(body.pose(body.skin, body.joints, body.weights), body.tris)
    posed = span_chest(body, d.push_out(posed, skin, SKIN_GAP), tris)
    # Allisar encongeix una mica: es torna a treure de sota la pell ja aplanada.
    posed = d.push_out(posed, d.tree(body.pose(body.pos, body.joints, body.weights), body.tris), SKIN_GAP)
    if bare:
        posed = hug_armholes(body, posed, tris)
    if puff:
        posed = posed + ge.vertex_normals(posed, tris) * puff(k["rest"])[:, None]
    small, _uv, st = f.decimate(posed, np.zeros((len(posed), 2)), tris, budget)
    first, st, _same = d.weld(small, st)
    small = small[first]
    jo, we = d.nearest_weights(small, posed, tris, k["joints"], k["weights"], bones)
    rest = body.unpose(small, jo, we)
    surface = (rest, st, jo, we)
    dn = np.zeros((len(rest), bones))
    np.add.at(dn, (np.arange(len(rest))[:, None], jo), we)
    pos, st, dn = lips(rest, st, ge.vertex_normals(rest, st), dn)
    corner = limb_uv(body, pos, st, dn)
    flat = np.concatenate([st.reshape(-1, 1), np.round(corner.reshape(-1, 2), 4)], axis=1)
    _u, keep, same = np.unique(flat, axis=0, return_index=True, return_inverse=True)
    who = st.reshape(-1)[keep]
    part = dict(mat=mat, pos=pos[who], uv=corner.reshape(-1, 2)[keep], tris=same.reshape(-1, 3), w=dn[who], hard=False)
    return surface, part


# --- Afegits ----------------------------------------------------------------
def buttons(g, mat, spots, off=0.003, size=0.006):
    g.rivets(mat, g.rig.torso, spots, off, size, "skin")


def placket(g, mat, low, high, half=4.0):
    g.sheet(mat, g.rig.torso, [(low, -half, half), (high, -half, half)], 0.001, 0.003, 4, 18, bind="skin", corner=0, hard=False)


def thigh_pocket(g, mat):
    for s in "lr":
        frame = g.rig.limbs["thigh_" + s]
        g.sheet(mat, frame, [(0.38, 52, 118), (0.70, 54, 116)], 0.002, 0.014, 6, 7, lambda x, y: 0.002 * math.sin(y * 70), "skin", 0.010, False, 0.007)
        g.sheet(mat, frame, [(0.34, 50, 120), (0.46, 51, 119)], 0.016, 0.004, 6, 3, None, "skin", 0.006, False)


def boots(g):
    """Canya de bota amb cordons, per damunt de la sabata."""
    for s in "lr":
        frame, bind = g.body.limbs["calf_" + s], {"calf_" + s: 1.0}
        g.sheet("leather_dark", frame, [(0.33, -180, 180), (0.66, -180, 180), (1.0, -180, 180)], 0.018, 0.005, 22, 9,
                lambda x, y: 0.0016 * math.sin(y * 90 + math.sin(x * 30)), bind, 0)
        g.sheet("leather_dark", frame, [(0.31, -180, 180), (0.36, -180, 180)], 0.021, 0.007, 22, 3, None, bind, 0)
        for k in range(9):
            g.tube("webbing", [frame.at(a, 0.41 + 0.063 * k + 0.018 * (a / 24), 0.027) for a in (-24, -12, 0, 12, 24)], 0.0026, 5, bind)


def waist_belt(g, mat, buckle, h, tall=0.040, off=0.014):
    dh = tall / (g.rig.neck - g.rig.hip) / 2
    g.sheet(mat, g.rig.torso, [(h - dh, -180, 180), (h + dh, -180, 180)], off, 0.004, 40, 3, None, "skin", 0)
    g.plate_row(buckle, g.rig.torso, 0, h, 0.050, tall * 1.25, off + 0.004, 0.005, nu=4, nv=4, corner=0.006, bind="skin")


def tank(g):
    pass


def vest(g):
    placket(g, "oilskin", 0.0, 0.90, 2.6)
    g.tube("steel", [g.rig.torso.at(0, h, 0.006) for h in np.linspace(0.02, 0.89, 24)], 0.0028, 6, "skin")
    for s in (-1, 1):
        lo, hi = sorted((s * 14, s * 46))
        g.sheet("oilskin", g.rig.torso, [(0.10, lo, hi), (0.26, lo, hi)], 0.0, 0.007, 7, 5, None, "skin", 0.010, False, 0.004)


def hoodie(g):
    n = g.body.collar
    bind = {"spine_03": 0.8, "neck_01": 0.2}
    # Caputxa caiguda: un plec gruixut al clatell que s'aprima cap al pit.
    for k, (h, r, off) in enumerate(((0.006, 0.030, 0.026), (0.034, 0.019, 0.016))):
        path, size = [], []
        for i in range(37):
            a = -168 + 336 * i / 36
            rear = 0.5 - 0.5 * math.cos(math.radians(a))
            path.append(n.at(a + 180 * 0, h - 0.050 * (1 - rear) + 0.012 * rear - 0.012 * k * (1 - rear), off * (0.45 + 0.75 * rear)))
            size.append(r * (0.42 + 0.75 * rear))
        g.tube("cotton", path, lambda t, z=size: float(np.interp(t, np.linspace(0, 1, len(z)), z)) * (1 + 0.05 * math.sin(t * 37)), 12, bind, 0.8)
    g.sheet("cotton", g.rig.torso, [(0.06, -44, 44), (0.20, -40, 40), (0.31, -26, 26)], 0.001, 0.006, 12, 7, None, "skin", 0.010, False, 0.004)
    for s in (-1, 1):
        g.tube("webbing", [g.rig.torso.at(s * (10 + 1.5 * math.sin(k)), 0.90 - 0.026 * k, 0.006) for k in range(10)], 0.0026, 5, "skin")


def trench(g):
    t = g.rig.torso
    waist_belt(g, "oilskin", "brass", 0.24, 0.046)
    placket(g, "oilskin", 0.02, 0.62, 5.0)
    # Solapes i coll alçat.
    for s in (-1, 1):
        rows = [(0.50, s * 3, s * 7), (0.72, s * 6, s * 34), (0.80, s * 9, s * 30), (0.93, s * 14, s * 30)]
        rows = [(h, *sorted((a, b))) for h, a, b in rows]
        g.sheet("oilskin", t, rows, 0.004, 0.004, 8, 10, None, "skin", 0.004, False)
        lo, hi = sorted((s * 34, s * 62))
        g.sheet("oilskin", t, [(-0.06, lo, hi), (0.05, lo + 3, hi + 3)], 0.003, 0.005, 6, 4, None, "skin", 0.004, False)
    g.sheet("oilskin", g.body.collar, [(-0.030, 32, 328), (0.040, 26, 334), (0.062, 34, 326)], 0.022, 0.005, 40, 7,
            lambda x, y: 0.003 * math.sin(x * 25), {"spine_03": 0.6, "neck_01": 0.4}, 0.008, False)
    buttons(g, "brass", [(a, h) for a in (-13, 13) for h in (0.34, 0.45, 0.56)], 0.004, 0.0075)


def zipper(g, points, radius=0.0026, mat="steel", tab=True):
    """Cremallera: les dents són el gruix que puja i baixa al llarg del cordó."""
    points = np.array(points, float)
    run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(points, axis=0), axis=1))])
    at = np.linspace(0, run[-1], max(int(run[-1] / 0.0042), 4))
    path = [np.array([np.interp(q, run, points[:, k]) for k in range(3)]) for q in at]
    count = len(path) - 1
    g.tube(mat, path, lambda q: radius * (1.0 if int(round(q * count)) % 2 else 0.62), 5, "skin")
    if tab:
        a, out = path[-1], np.array([0.0, 0.0, 0.004])
        g.tube(mat, [a + out * 0.4, a + out + [0, -0.007, 0], a + out * 1.2 + [0, -0.030, 0]], lambda q: 0.0022 + 0.0024 * q, 6, "skin", flat=0.45)


def biker(g):
    """Caçadora de cuir: canesú, cremalleres, coll alçat, muscleres i cintura cenyida."""
    t, over, mat = g.rig.torso, g.rig.over, "leather_navy"
    put = lambda frame, rows, off, thick, nu, nv, corner=0.006, relief=None, **kw: g.sheet(
        mat, frame, rows, off, thick, nu, nv, relief, kw.pop("bind", "skin"), corner, False, kw.pop("bevel", 0.0016), **kw)
    pair = lambda s, rows: [(h, *sorted((s * a, s * b))) for h, a, b in rows]
    # Tapeta doble i cremallera central.
    for s in (-1, 1):
        put(t, pair(s, [(0.0, 1.5, 11), (0.45, 1.5, 11), (0.90, 1.8, 13)]), 0.0015, 0.0032, 2, 13, 0.002)
    zipper(g, [t.at(0, h, 0.0035, False) for h in np.linspace(-0.01, 0.91, 40)], 0.0034)
    for s in (-1, 1):
        # Canesú del davant, costura de pit i butxaques.
        put(t, pair(s, [(0.735, 16, 52), (0.82, 17, 44), (0.89, 19, 36)]), 0.0012, 0.0026, 9, 7, 0.004)
        put(t, pair(s, [(0.10, 17, 50), (0.20, 17, 62), (0.30, 17, 60)]), 0.0012, 0.0026, 10, 7, 0.012)
        low, high = np.array([44 * s, 0.125]), np.array([30 * s, 0.285])
        zipper(g, [t.at(*(low + (high - low) * q), 0.0048, False) for q in np.linspace(0, 1, 12)], 0.0026)
        put(t, [(h, 180 + a, 180 + b) for h, a, b in pair(s, [(0.06, 30, 52), (0.45, 36, 60), (0.71, 30, 58)])], 0.0010, 0.0022, 7, 14, 0.004)
        # Muscleres amb fermall.
        lo, hi = sorted((s * 0.066, s * 0.100))
        put(over, [(lo, 62, 128), (hi, 62, 128)], 0.0030, 0.0036, 10, 3, 0.008)
        g.rivets("steel", over, [(68, s * 0.083)], 0.0064, 0.0055, "skin")
    low, high = np.array([-43, 0.575]), np.array([-20, 0.665])
    zipper(g, [t.at(*(low + (high - low) * q), 0.0022, False) for q in np.linspace(0, 1, 12)], 0.0028)
    put(t, [(0.72, 128, 232), (0.82, 138, 222), (0.90, 148, 212)], 0.0012, 0.0028, 20, 6, 0.004)
    # Cintura i sivelles dels costats.
    put(t, [(-0.045, 2, 358), (0.050, 2, 358)], 0.0030, 0.0042, 34, 2, 0.006)
    for s in (-1, 1):
        put(t, pair(s, [(-0.008, 62, 112), (0.022, 62, 112)]), 0.0078, 0.0030, 9, 1, 0.006)
        g.buckle("steel", t, s * 74, 0.007, 0.024, 0.028, 0.0110, "skin", 0.0018)
    for s in "lr":
        arm, fore = g.rig.limbs["upperarm_" + s], g.rig.limbs["forearm_" + s]
        # Reforç encoixinat al bíceps, colzera i puny amb cremallera.
        ribs = lambda x, y: 0.0040 * abs(math.sin(y * math.pi / 0.020)) ** 0.5
        put(arm, [(0.16, -52, 52), (0.60, -50, 50)], 0.0005, 0.0024, 6, 19, 0.010, ribs)
        put(fore, [(-0.10, 128, 232), (0.06, 118, 242), (0.22, 130, 230)], 0.0010, 0.0026, 9, 8, 0.016)
        put(fore, [(0.865, -180, 180), (1.085, -180, 180)], 0.0022, 0.0036, 20, 3, 0.0)
        zipper(g, [fore.at(-118, h, 0.0066, False) for h in np.linspace(0.60, 0.97, 16)], 0.0024)
    # Coll: peu dret i fulla que cau.
    bind = {"spine_03": 0.6, "neck_01": 0.4}
    g.sheet(mat, g.body.collar, [(-0.034, 9, 351), (0.008, 12, 348), (0.046, 20, 340)], 0.0200, 0.0052, 32, 5,
            lambda x, y: 0.0022 * math.sin(x * 31 + y * 40), bind, 0.014, False, 0.0022, flare=0.006)
    g.sheet(mat, g.body.collar, [(0.030, 16, 344), (0.052, 19, 341)], 0.0245, 0.0042, 32, 2, None, bind, 0.006, False, 0.0020)
    g.rivets("steel", g.body.collar, [(18, 0.012)], 0.0265, 0.0055, bind)


def skirt(g):
    waist_belt(g, "leather", "brass", 0.135, 0.034)
    boots(g)


def overalls(g):
    t = g.rig.torso
    chest = [(0.42, -17, 17), (0.56, -16, 16)]
    g.sheet("denim", t, chest, 0.002, 0.004, 8, 6, None, "skin", 0.010, False)
    for s in (-1, 1):
        lo, hi = sorted((s * 0.082, s * 0.114))
        g.sheet("denim", g.body.over, [(lo, 22, 200), (hi, 22, 200)], 0.020, 0.004, 26, 3, None, "skin", 0, False)
        g.rivets("brass", g.body.over, [(s * 0 + 26, s * 0.098)], 0.025, 0.008, "skin")


def tucked(g):
    waist_belt(g, "webbing", "steel", 0.135, 0.036)
    thigh_pocket(g, "canvas")
    boots(g)


# peça: (patró, teixit, triangles de la tela, afegits, encoixinat)
GARMENTS = {
    "top_tank": ("top_tank", "cotton", 7000, tank, None),
    "top_vest": ("top_vest", "oilskin", 9000, vest, lambda p: 0.011 * np.abs(np.sin(p[:, 1] * math.pi / 0.062)) ** 0.6),
    "top_hoodie": ("top_hoodie", "cotton", 11000, hoodie, None),
    "top_trench": ("top_trench", "oilskin", 13000, trench, None),
    "top_leather": ("top_biker", "leather_navy", 9000, biker, None),
    "bottom_skirt": ("bottom_skirt", "wool", 8000, skirt, None),
    "bottom_overalls": ("bottom_overalls", "denim", 11000, overalls, None),
    "bottom_tucked": ("bottom_tucked", "canvas", 9000, tucked, None),
}


def main(gender, name, folder):
    start = time.time()
    kind, mat, budget, extras, puff = GARMENTS[name]
    surface, part = cloth(gender, os.path.join(folder, "%s_%s.npz" % (gender, kind)), mat, budget, puff, name in ("top_tank", "top_vest"))
    gear = Gear(Rig(gender, surface))
    gear.body = Rig(gender)
    gear.parts.append(part)
    extras(gear)
    groups = finish(gear, 32, gear.body.body, True)
    j, b, mesh = empty_glb(gender, name)
    save(j, b, mesh, groups, os.path.join(d.CHARACTERS, "garments", gender, name + ".glb"))
    print("ROBA NOVA %s %s: %d triangles, %.0f s" % (gender, name, sum(len(k["tris"]) for k in groups.values()), time.time() - start), flush=True)


if __name__ == "__main__":
    main(*sys.argv[sys.argv.index("--") + 1:][:3])
