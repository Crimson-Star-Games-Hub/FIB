"""Eines per fer armadures i barrets a mida del cos.

Tot es construeix amb làmines embolicades: una làmina viu en un `Frame` (tors,
espatlla, braç, cama, cap o coll), que diu a quina distància de l'eix hi ha el
cos en cada direcció. Així la mateixa recepta serveix per a home i dona i cap
placa no travessa el cos. Angles en graus: 0 és endavant (o amunt, als braços).
"""
import math
import os
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.join(HERE, "..", "cloth"), os.path.dirname(HERE)]

import drape as d  # noqa: E402
import glb_edit as ge  # noqa: E402

NA, NH = 120, 56      # Mostres d'angle i d'alçada de cada marc.
BEVEL = 0.0035
CLOTH_ROOM = 0.005
TROUSER_FLARE = 0.012
SHIRT_TAIL = {"male": 0.0, "female": 0.026}
BACK = (-0.08, 0.85)   # De les anques a les escàpules (alçada del tors).
EDGE_REACH = 0.10     # Fins on es desa la distància a la vora (com al shader).
HARD = ("steel", "rust", "painted", "car_paint", "brass", "enamel", "corrugated", "polymer")


def smooth(a, b, x):
    return d.smooth(a, b, np.asarray(x, float))


def unit(v):
    return v / max(np.linalg.norm(v), 1e-9)


def outward(pos, tris):
    """Cares d'un cos de revolució o d'una ala, cap a fora: girades, l'ombra surt negra."""
    a, b, c = (pos[tris[:, k]] - pos.mean(axis=0) for k in range(3))
    return tris if np.einsum("ij,ij->", a, np.cross(b, c)) >= 0 else tris[:, ::-1]


class Frame:
    """Coordenades (angle, alçada) al voltant d'un eix, amb el radi del cos."""

    def __init__(self, bvh, center, axis, front, low, high, limit, closed=True, blur=3, outside=False):
        self.center, self.axis, self.front = center, unit(axis), unit(front)
        self.side = np.cross(self.axis, self.front)
        self.low, self.high = low, high
        self.angles = np.linspace(-180.0, 180.0, NA, endpoint=False)
        self.heights = np.linspace(low, high, NH)
        raw = np.full((NH, NA), np.nan)
        for i, h in enumerate(self.heights):
            c = self.origin(h)
            for k, a in enumerate(self.angles):
                v = self.ray(a, h)
                if outside:
                    hit = bvh.ray_cast(d.Vector(c + v * limit * 3), d.Vector(-v))
                    raw[i, k] = limit * 3 - hit[3] if hit[0] is not None else np.nan
                else:
                    hit = bvh.ray_cast(d.Vector(c), d.Vector(v))
                    raw[i, k] = min(hit[3], limit) if hit[0] is not None else np.nan
        for i in range(NH):         # Direccions sense cos: el valor de la fila, o de la d'abans.
            row = raw[i]
            if np.isnan(row).all():
                continue
            row[np.isnan(row)] = np.nanmin(row)
        good = np.nonzero(~np.isnan(raw).any(axis=1))[0]
        if not len(good):       # Una peça de roba no cobreix tot el cos.
            raw, good = np.zeros((NH, NA)), np.arange(NH)
        raw = raw[good[np.abs(good[None, :] - np.arange(NH)[:, None]).argmin(axis=1)]]
        self.soft = self._envelope(raw, blur, 2)
        self.hard = self._envelope(raw, blur * 2, 6)

    def mirror(self):
        """Canvia el sentit de gir dels angles."""
        self.side = -self.side
        self.soft = np.roll(self.soft[:, ::-1], 1, 1)
        self.hard = np.roll(self.hard[:, ::-1], 1, 1)

    @staticmethod
    def _envelope(raw, blur, times):
        """Superfície llisa que no entra mai al cos."""
        out = raw.copy()
        for _ in range(times):
            for _ in range(blur):
                out = (np.roll(out, 1, 1) + 2 * out + np.roll(out, -1, 1)) / 4
                pad = np.vstack([out[:1], out, out[-1:]])
                out = (pad[:-2] + 2 * out + pad[2:]) / 4
            out = np.maximum(out, raw - 0.001)
        return out

    def origin(self, h):
        return self.center(h) if callable(self.center) else self.center + self.axis * h

    def ray(self, a, _h):
        t = math.radians(a)
        return self.front * math.cos(t) + self.side * math.sin(t)

    def radius(self, a, h, hard):
        field = self.hard if hard else self.soft
        x = ((np.asarray(a, float) + 180.0) % 360.0) / 360.0 * NA
        y = np.clip((np.asarray(h, float) - self.low) / (self.high - self.low), 0, 1) * (NH - 1)
        x0, y0 = np.floor(x).astype(int) % NA, np.minimum(np.floor(y).astype(int), NH - 2)
        fx, fy = x - np.floor(x), y - y0
        x1 = (x0 + 1) % NA
        return ((field[y0, x0] * (1 - fx) + field[y0, x1] * fx) * (1 - fy)
                + (field[y0 + 1, x0] * (1 - fx) + field[y0 + 1, x1] * fx) * fy)

    def at(self, a, h, off, hard=True):
        r = float(self.radius(a, h, hard)) + off
        return self.origin(h) + self.ray(a, h) * r

    def meters(self, a, h, hard=True):
        """Posició desenrotllada en metres."""
        return math.radians(a) * float(self.radius(a, h, hard)), h


class Dome(Frame):
    """Cap: l'alçada és l'elevació en graus vista des del centre del crani."""

    def __init__(self, bvh, center):
        super().__init__(bvh, center, np.array([0.0, 1, 0]), np.array([0.0, 0, 1]), -80.0, 90.0, 0.16, blur=2, outside=True)

    def origin(self, _h):
        return self.center

    def ray(self, a, h):
        t, e = math.radians(a), math.radians(h)
        return (self.front * math.cos(t) + self.side * math.sin(t)) * math.cos(e) + self.axis * math.sin(e)

    def meters(self, a, h, hard=True):
        return math.radians(a) * 0.105 * max(math.cos(math.radians(h)), 0.35), math.radians(h) * 0.105


class Rig:
    """Marcs i articulacions d'un cos."""

    def __init__(self, gender, surface=None):
        self.gender, self.body = gender, d.Body(gender)
        if surface:       # Sobre una peça de roba en lloc de sobre el cos.
            self.body.pos, self.body.tris, self.body.joints, self.body.weights = surface
        b, j = self.body, self.body.joint
        self.hip, self.neck = j["thigh_l"][1], j["neck_01"][1]
        self.top = float(b.skin[:, 1].max())
        bvh = d.tree(b.pos, b.tris)
        arm = b.part_weight(b.joints, b.weights, d.ARM) > 0.5
        trunk = d.tree(b.pos, b.tris[~arm[b.tris].any(axis=1)])
        up, front = np.array([0.0, 1, 0]), np.array([0.0, 0, 1])
        mid = lambda h: np.array([0.0, self.y(h), 0.012])
        wide = j["upperarm_l"][0]
        self.torso = Frame(trunk, mid, up, front, -0.35, 0.98, wide + 0.005)
        self.torso.meters = lambda a, h, hard=True: (math.radians(a) * 0.15, self.y(h))
        # Eix d'esquerra a dreta, per a tirants i coses que passen per l'espatlla.
        level = self.neck - 0.17
        # Sense cap ni coll: si no, els tirants pujarien fins a l'orella.
        above = b.part_weight(b.joints, b.weights, ("head", "neck_")) > 0.35
        yoke = d.tree(b.pos, b.tris[~(arm | above)[b.tris].any(axis=1)])
        self.over = Frame(yoke, np.array([0.0, level, 0.0]), np.array([1.0, 0, 0]), front, -0.13, 0.13, 0.22, blur=1)
        self.over.mirror()
        # Botons, butxaques i plecs de la roba de sota.
        self._bridge_back(self.torso)
        # El jersei per fora dels pantalons s'eixampla sobre els malucs.
        self.torso.hard += SHIRT_TAIL[gender] * smooth(0.14, -0.06, self.torso.heights)[:, None]
        self.torso.soft += CLOTH_ROOM
        self.torso.hard += CLOTH_ROOM
        face = b.part_weight(b.joints, b.weights, ("head",)) > 0.5
        self.head = Dome(d.tree(b.skin, b.tris[face[b.tris].all(axis=1)]), np.array([0.0, self.top - 0.095, 0.045]))
        n = j["neck_01"]
        self.collar = Frame(bvh, np.array([0.0, n[1], n[2] + 0.020]), np.array([0.0, 1, 0.18]), front, -0.05, 0.085, 0.105)
        self.limbs = {}
        for s in "lr":
            sign = 1.0 if s == "l" else -1.0
            for name, a, b_, limit, ref in (("upperarm", "upperarm", "lowerarm", 0.085, up), ("forearm", "lowerarm", "hand", 0.070, up),
                                            ("thigh", "thigh", "calf", 0.115, front), ("calf", "calf", "foot", 0.090, front)):
                p, q = j["%s_%s" % (a, s)], j["%s_%s" % (b_, s)]
                axis = q - p
                ref_ = ref - unit(axis) * (ref @ unit(axis))
                f = Frame(bvh, lambda h, p=p, ax=axis: p + ax * h, axis, ref_, -0.30 if name == "upperarm" else -0.12, 1.0, limit)
                # L'angle positiu és sempre cap al davant (braços) o cap a fora (cames).
                want = front if name in ("upperarm", "forearm") else np.array([sign, 0, 0])
                if f.side @ want < 0:
                    f.mirror()
                f.length = float(np.linalg.norm(axis))
                if name == "calf":      # El camal s'eixampla cap a baix.
                    flare = TROUSER_FLARE * smooth(0.3, 0.8, f.heights)[:, None]
                    f.soft, f.hard = f.soft + flare, f.hard + flare
                f.meters = lambda a, h, hard=True, f=f: (math.radians(a) * 0.06, h * f.length)
                self.limbs[name + "_" + s] = f

    @staticmethod
    def _bridge_back(torso):
        """La roba penja recta de les escàpules a les anques, i una placa també:
        cap de les dues no entra a la ronyonada."""
        rows = np.nonzero((torso.heights > BACK[0]) & (torso.heights < BACK[1]))[0]
        h = torso.heights[rows]
        for k, a in enumerate(torso.angles):
            much = float(smooth(85, 125, abs(a)))
            if much <= 0:
                continue
            r = torso.hard[rows, k]
            hull = []       # Embolcall convex per fora del perfil.
            for q in zip(h, r):
                while len(hull) > 1 and (hull[-1][1] - hull[-2][1]) * (q[0] - hull[-2][0]) <= (q[1] - hull[-2][1]) * (hull[-1][0] - hull[-2][0]):
                    hull.pop()
                hull.append(q)
            torso.hard[rows, k] = r + (np.interp(h, *zip(*hull)) - r) * much

    def y(self, h):
        """Alçada del tors: 0 a l'articulació de la cuixa, 1 a la base del coll."""
        return self.hip + (self.neck - self.hip) * h


class Gear:
    """Acumula làmines per material."""

    def __init__(self, rig):
        self.rig, self.parts = rig, []
        self.rng = np.random.default_rng(7)

    # --- Ossos -------------------------------------------------------------
    def _weights(self, pos, bind):
        bones = self.rig.body.bones
        w = np.zeros((len(pos), len(bones)))
        if bind == "trunk":
            j, y = self.rig.body.joint, pos[:, 1]
            stops = ["pelvis", "spine_01", "spine_02", "spine_03"]
            ys = [j["pelvis"][1] + 0.03, j["spine_01"][1] + 0.02, j["spine_02"][1] + 0.03, j["spine_03"][1] + 0.05]
            at = np.interp(y, ys, [0, 1, 2, 3])
            for k, n in enumerate(stops):
                w[:, bones.index(n)] = np.clip(1.0 - np.abs(at - k), 0, 1)
        elif bind == "skin":
            b = self.rig.body
            jo, we = d.nearest_weights(pos, b.pos, b.tris, b.joints, b.weights, len(bones))
            np.add.at(w, (np.arange(len(pos))[:, None], jo), we)
        else:
            for n, v in bind.items():
                w[:, bones.index(n)] = v
        return w / w.sum(axis=1, keepdims=True)

    def add(self, mat, pos, uv, tris, bind, hard=True, edge=None, flat=False):
        """`edge`: proximitat a la vora (UV2); `flat`: cantells vius, sense suavitzar."""
        pos, tris = np.array(pos, float), np.array(tris, int)
        edge = np.zeros((len(pos), 2)) if edge is None else np.array(edge, float)
        self.parts.append(dict(mat=mat, pos=pos, uv=np.array(uv, float), tris=tris, w=self._weights(pos, bind), hard=hard, edge=edge, flat=flat))

    # --- Làmines -----------------------------------------------------------
    def grid(self, mat, point, s, t, bind, closed=False, uv=None, flip=False, hard=True):
        """Malla de `point(i, j)` -> (posició, uv[, proximitat a la vora]).
        `flip=None`: les cares es giren soles cap a fora."""
        pos, uvs, edge, tris = [], [], [], []
        for j in range(t):
            for i in range(s):
                p, q, *e = point(i, j)
                pos.append(p); uvs.append(q); edge.append(e[0] if e else (0.0, 0.0))
        for j in range(t - 1):
            for i in range(s - 1):
                a = j * s + i
                quad = [(a, a + 1, a + s + 1), (a, a + s + 1, a + s)]
                tris += [(x, z, y) for x, y, z in quad] if flip else quad
        if flip is None:
            tris = outward(np.array(pos, float), np.array(tris))
        self.add(mat, pos, uvs, tris, bind, hard, edge)

    def sheet(self, mat, frame, rows, off=0.028, thick=0.004, nu=14, nv=10, relief=None, bind="trunk", corner=0.02, hard=True,
              bevel=None, turn=0.0, scoop=0.0, arch=0.0, flare=0.0):
        """Placa de vora arrodonida. `rows`: (alçada, angle esquerre, angle dret)
        de baix a dalt; `relief(x, y)` en metres hi afegeix gruix; `turn` gira
        el dibuix de la textura; `scoop` abaixa el mig de la vora de dalt (escot)
        i `arch` el de la de baix; `flare` separa la vora de baix. Retorna `edges(t)` per a `hem`."""
        bevel = bevel or (0.0016 if mat in HARD else BEVEL)
        rows = np.array(rows, float)
        k = np.linspace(0, 1, len(rows))
        height = abs(frame.meters(0, rows[-1, 0])[1] - frame.meters(0, rows[0, 0])[1])

        def spread(n, length):
            """Passos d'una vora a l'altra: cantell, bisell i la resta plana. Les
            corretges (`n` <= 1) es fan amb quatre files."""
            e = min(bevel / max(length, 1e-4), 0.2)
            if n <= 1:
                return np.array([0, e, 1 - e, 1])
            return np.concatenate([[0, 0], np.linspace(e, 1 - e, n + 2), [1, 1]])
        rise = lambda n: np.array([0, 1, 1, 0]) if n <= 1 else np.concatenate([[0, 0.62], np.ones(n + 2), [0.62, 0]])
        ts, lift_t, lift_s = spread(nv, height), rise(nv), rise(nu)

        def edges(t):
            h, a0, a1 = (float(np.interp(t, k, rows[:, c])) for c in range(3))
            per = abs(frame.meters(1.0, h)[0]) or 1e-4
            near = min(t, 1 - t) * height
            if corner > 0 and near < corner:
                cut = (corner - math.sqrt(max(corner ** 2 - (corner - near) ** 2, 0.0))) / per
                cut = min(cut, abs(a1 - a0) * 0.45)
                a0, a1 = a0 + cut, a1 - cut
            return h, a0, a1, per

        def place(t, s):
            """(angle, alçada) del punt, amb els escots."""
            h, a0, a1, per = edges(t)
            mid = 1.0 - (2.0 * s - 1.0) ** 2
            return a0 + (a1 - a0) * s, h - scoop * mid * t ** 3 + arch * mid * (1 - t) ** 3, abs(a1 - a0), per

        def point(i, j):
            _h, a0, a1, per = edges(ts[j])
            s = spread(nu, abs(a1 - a0) * per)[i]
            a, h, wide, per = place(ts[j], s)
            x, y = frame.meters(a, h)
            up = min(lift_s[i], lift_t[j])
            extra = relief(x, y) if relief is not None and up >= 1.0 else 0.0
            c, z = math.cos(turn), math.sin(turn)
            side = min(s, 1 - s) * wide * per if wide < 355 else EDGE_REACH
            rim = (side, min(ts[j], 1 - ts[j]) * height)
            return (frame.at(a, h, off + flare * (1 - ts[j]) + thick * up + extra, hard), (x * c - y * z, x * z + y * c),
                    tuple(1.0 - min(q / EDGE_REACH, 1.0) for q in rim))
        self.grid(mat, point, len(lift_s), len(ts), bind, flip=self._flips(frame))
        return place

    def hem(self, mat, frame, place, off, radius=0.004, bind="trunk", sides=5, step=12, inset=0.0, hard=True):
        """Cordó, vora enrotllada o filferro que ressegueix el contorn d'una placa."""
        q = np.linspace(inset, 1 - inset, step)
        lap = [(inset, s) for s in q] + [(t, 1 - inset) for t in q[1:]] + [(1 - inset, s) for s in q[::-1][1:]] + [(t, inset) for t in q[::-1][1:]]
        path = []
        for t, s in lap:
            a, h, _w, _p = place(min(max(t, 1e-4), 1 - 1e-4), s)
            path.append(frame.at(a, h, off, hard))
        self.tube(mat, path, radius, sides, bind, closed=True)

    @staticmethod
    def _flips(frame):
        """Cert si (angle, alçada) giren al revés vistos des de fora."""
        if isinstance(frame, Dome):
            return False
        v = np.cross(frame.side, frame.axis)
        return bool(v @ frame.front < 0)

    def plate_row(self, mat, frame, a, h, w, tall, off, thick, **kw):
        """Rectangle de `w` × `tall` metres centrat a (a, h)."""
        per = abs(frame.meters(1.0, h)[0]) or 1e-4
        up = tall / max(abs(frame.meters(0, h + 0.01)[1] - frame.meters(0, h)[1]) * 100, 1e-6)
        da = w * 0.5 / per
        self.sheet(mat, frame, [(h - up / 2, a - da, a + da), (h + up / 2, a - da, a + da)], off, thick, **kw)

    def _axes(self, frame, a, h, off, spin=0.0):
        c = frame.at(a, h, off)
        n = unit(frame.at(a, h, off + 0.01) - c)
        u = unit(np.cross(n, [0.3, 0.9, 0.2]))
        v = np.cross(n, u)
        return c, n, u * math.cos(spin) + v * math.sin(spin), v * math.cos(spin) - u * math.sin(spin)

    def rivets(self, mat, frame, spots, off, size=0.0045, bind="trunk"):
        """Reblons: cúpules de 18 triangles."""
        for a, h in spots:
            c, n, u, v = self._axes(frame, a, h, off)
            ring = lambda r, z: [c + (u * math.cos(q) + v * math.sin(q)) * r + n * z for q in [math.tau * k / 6 for k in range(6)]]
            pos = ring(size, -0.001) + ring(size * 0.72, size * 0.55) + [c + n * size * 0.74]
            tris = []
            for k in range(6):
                m = (k + 1) % 6
                tris += [(k, m, 6 + m), (k, 6 + m, 6 + k), (6 + k, 6 + m, 12)]
            self.add(mat, pos, [(p @ u, p @ v) for p in pos], tris, bind)

    def bolts(self, mat, frame, spots, off, size=0.0062, bind="trunk", washer="steel"):
        """Cargols de cap hexagonal amb volandera, cadascun girat a la seva."""
        for a, h in spots:
            c, n, u, v = self._axes(frame, a, h, off, float(self.rng.uniform(0, 1)))
            for name, r, low, high, sides in ((washer, size * 1.65, -0.001, 0.0012, 9), (mat, size, 0.0012, 0.0012 + size * 0.75, 6)):
                if name is None:
                    continue
                pos, tris = [], []
                at = lambda q, rr, z: c + (u * math.cos(q) + v * math.sin(q)) * rr + n * z
                for k in range(sides):
                    q0, q1 = math.tau * k / sides, math.tau * (k + 1) / sides
                    i = len(pos)
                    pos += [at(q0, r, low), at(q1, r, low), at(q1, r, high), at(q0, r, high)]
                    tris += [(i, i + 1, i + 2), (i, i + 2, i + 3)]
                    i = len(pos)
                    pos += [at(q0, r, high), at(q1, r, high), c + n * (high + 0.0004)]
                    tris.append((i, i + 1, i + 2))
                self.add(name, pos, [(p @ u, p @ v) for p in pos], tris, bind, flat=True)

    def blocks(self, mat, frame, cells, off, tall, bind="trunk", taper=0.10):
        """Tacs de cantell viu: cada cel·la són quatre cantonades (angle, alçada)."""
        for cell in cells:
            cell = np.array(cell, float)
            mid = cell.mean(axis=0)
            low = [frame.at(a, h, off) for a, h in cell]
            top = [frame.at(a, h, off + tall) for a, h in mid + (cell - mid) * (1 - taper)]
            flat = [frame.meters(a, h) for a, h in cell]
            out = frame.at(*mid, off + tall) - frame.at(*mid, off)
            if np.cross(top[1] - top[0], top[2] - top[0]) @ out < 0:
                low, top, flat = low[::-1], top[::-1], flat[::-1]
            pos, uv, tris, edge = list(top), list(flat), [(0, 1, 2), (0, 2, 3)], [(0.985, 0.0)] * 4
            for k in range(4):
                m, i = (k + 1) % 4, len(pos)
                pos += [low[k], low[m], top[m], top[k]]
                uv += [flat[k], flat[m], (flat[m][0], flat[m][1] + tall), (flat[k][0], flat[k][1] + tall)]
                edge += [(0.0, 0.0)] * 4
                tris += [(i, i + 1, i + 2), (i, i + 2, i + 3)]
            self.add(mat, pos, uv, tris, bind, edge=edge, flat=True)

    def buckle(self, mat, frame, a, h, wide, tall, off, bind="trunk", wire=0.0022):
        """Sivella de debò: marc de filferro, passador i pua."""
        per = abs(frame.meters(1.0, h)[0]) or 1e-4
        up = (frame.meters(0, h + 0.01)[1] - frame.meters(0, h)[1]) * 100
        da, dh, r = wide / 2 / per, tall / 2 / up, 0.28
        ring = [(-1, -1 + r), (-1, 1 - r), (-1 + r, 1), (1 - r, 1), (1, 1 - r), (1, -1 + r), (1 - r, -1), (-1 + r, -1)]
        self.tube(mat, [frame.at(a + x * da, h + y * dh, off + wire) for x, y in ring], wire, 6, bind, closed=True)
        self.tube(mat, [frame.at(a - 0.15 * da, h + y * dh, off + wire) for y in (-1, 0, 1)], wire * 0.9, 5, bind)
        self.tube(mat, [frame.at(a + x * da, h, off + wire * z) for x, z in ((-0.2, 2.2), (0.4, 2.7), (1.05, 2.2))], wire * 0.75, 5, bind)

    def tube(self, mat, path, radius, sides=8, bind="trunk", flat=1.0, closed=False):
        path = [np.array(p, float) for p in path]
        if closed:      # Es tanca sobre el primer punt.
            path = path if np.linalg.norm(path[0] - path[-1]) < 1e-5 else path + [path[0]]
        ref, total, rings = np.array([0.13, 0.2, 0.97]), 0.0, []
        for i, p in enumerate(path):
            last = len(path) - 1
            tan = unit(path[1] - path[-2]) if closed and i in (0, last) else unit(path[min(i + 1, last)] - path[max(i - 1, 0)])
            if i:
                total += np.linalg.norm(p - path[i - 1])
            ref = unit(ref - tan * (ref @ tan))
            bi = np.cross(tan, ref)
            r = radius(i / (len(path) - 1)) if callable(radius) else radius
            rings.append((p, ref.copy(), bi, r, total))

        def point(i, j):
            p, a, b, r, run = rings[j]
            q = math.tau * i / sides
            return p + (a * math.cos(q) * flat + b * math.sin(q)) * r, (q * r, run)
        self.grid(mat, point, sides + 1, len(path), bind)

    def lathe(self, mat, center, axis, profile, sides=20, bind=None):
        """Volta un perfil [(radi, alçada)] al voltant d'un eix (lents, filtres)."""
        axis = unit(np.array(axis, float))
        u = unit(np.cross(axis, [0.31, 0.9, 0.12]))
        v = np.cross(axis, u)
        run = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(np.array(profile), axis=0), axis=1))])

        def point(i, j):
            q, (r, z) = math.tau * i / sides, profile[j]
            return center + (u * math.cos(q) + v * math.sin(q)) * r + axis * z, (q * 0.03, run[j])
        self.grid(mat, point, sides + 1, len(profile), bind or {"head": 1.0}, flip=None)

    def brim(self, mat, rim, shape, nu=48, nv=5, thick=0.003, bind=None):
        """Ala de barret: `rim(q)` és el punt on neix i `shape(q, t)`, el
        desplaçament (enfora, amunt) a la fracció `t` de l'ala."""
        rows = [(t, 0) for t in np.linspace(0, 1, nv)] + [(t, 1) for t in np.linspace(1, 0, nv)]

        def point(i, j):
            q = math.tau * i / (nu - 1) - math.pi
            t, under = rows[j]
            out, up = shape(q, t)
            v = np.array([math.sin(q), 0.0, math.cos(q)])
            p = rim(q) + v * out + np.array([0, up - under * thick, 0])
            return p, (q * 0.13, out)
        self.grid(mat, point, nu, len(rows), bind or {"head": 1.0}, flip=None)
