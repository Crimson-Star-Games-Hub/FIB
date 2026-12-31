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


def smooth(a, b, x):
    return d.smooth(a, b, np.asarray(x, float))


def unit(v):
    return v / max(np.linalg.norm(v), 1e-9)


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
                f.meters = lambda a, h, hard=True, f=f: (math.radians(a) * 0.06, h * f.length)
                self.limbs[name + "_" + s] = f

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

    def add(self, mat, pos, uv, tris, bind, hard=True):
        pos, tris = np.array(pos, float), np.array(tris, int)
        self.parts.append(dict(mat=mat, pos=pos, uv=np.array(uv, float), tris=tris, w=self._weights(pos, bind), hard=hard))

    # --- Làmines -----------------------------------------------------------
    def grid(self, mat, point, s, t, bind, closed=False, uv=None, flip=False, hard=True):
        """Malla de `point(i, j)` -> (posició, uv)."""
        pos, uvs, tris = [], [], []
        for j in range(t):
            for i in range(s):
                p, q = point(i, j)
                pos.append(p); uvs.append(q)
        for j in range(t - 1):
            for i in range(s - 1):
                a = j * s + i
                quad = [(a, a + 1, a + s + 1), (a, a + s + 1, a + s)]
                tris += [(x, z, y) for x, y, z in quad] if flip else quad
        self.add(mat, pos, uvs, tris, bind, hard)

    def sheet(self, mat, frame, rows, off=0.028, thick=0.004, nu=14, nv=10, relief=None, bind="trunk", corner=0.02, hard=True,
              bevel=BEVEL, turn=0.0):
        """Placa de vora arrodonida. `rows`: (alçada, angle esquerre, angle dret)
        de baix a dalt; `relief(x, y)` en metres hi afegeix gruix; `turn` gira
        el dibuix de la textura."""
        rows = np.array(rows, float)
        k = np.linspace(0, 1, len(rows))
        body_t = np.linspace(0, 1, nv)
        height = abs(frame.meters(0, rows[-1, 0])[1] - frame.meters(0, rows[0, 0])[1])
        e_t = min(bevel / max(height, 1e-4), 0.25)
        ts = np.concatenate([[0, 0], np.clip(body_t, e_t, 1 - e_t), [1, 1]])
        lift_t = np.concatenate([[0, 0.55], np.ones(nv), [0.55, 0]])
        out = {}

        def edges(t):
            h, a0, a1 = (float(np.interp(t, k, rows[:, c])) for c in range(3))
            per = abs(frame.meters(1.0, h)[0]) or 1e-4
            near = min(t, 1 - t) * height
            if corner > 0 and near < corner:
                cut = (corner - math.sqrt(max(corner ** 2 - (corner - near) ** 2, 0.0))) / per
                cut = min(cut, abs(a1 - a0) * 0.45)
                a0, a1 = a0 + cut, a1 - cut
            return h, a0, a1, per

        def point(i, j):
            h, a0, a1, per = edges(ts[j])
            e_s = min(bevel / max(abs(a1 - a0) * per, 1e-4), 0.3)
            ss = np.concatenate([[0, 0], np.clip(np.linspace(0, 1, nu), e_s, 1 - e_s), [1, 1]])
            lift_s = np.concatenate([[0, 0.55], np.ones(nu), [0.55, 0]])
            a = a0 + (a1 - a0) * ss[i]
            x, y = frame.meters(a, h)
            up = min(lift_s[i], lift_t[j])
            extra = relief(x, y) if relief is not None and up >= 1.0 else 0.0
            c, z = math.cos(turn), math.sin(turn)
            return frame.at(a, h, off + thick * up + extra, hard), (x * c - y * z, x * z + y * c)
        self.grid(mat, point, nu + 4, nv + 4, bind, flip=self._flips(frame))
        return out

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

    def rivets(self, mat, frame, spots, off, size=0.0045, bind="trunk"):
        """Reblons: cúpules de 12 triangles."""
        for a, h in spots:
            c = frame.at(a, h, off)
            n = unit(frame.at(a, h, off + 0.01) - c)
            u = unit(np.cross(n, [0.3, 0.9, 0.2]))
            v = np.cross(n, u)
            ring = lambda r, z: [c + (u * math.cos(q) + v * math.sin(q)) * r + n * z for q in [math.tau * k / 6 for k in range(6)]]
            pos = ring(size, 0.0) + ring(size * 0.7, size * 0.55) + [c + n * size * 0.75]
            tris = []
            for k in range(6):
                m = (k + 1) % 6
                tris += [(k, m, 6 + m), (k, 6 + m, 6 + k), (6 + k, 6 + m, 12)]
            self.add(mat, pos, [(p @ u, p @ v) for p in pos], tris, bind)

    def tube(self, mat, path, radius, sides=8, bind="trunk", flat=1.0):
        path = [np.array(p, float) for p in path]
        ref, total, rings = np.array([0.13, 0.2, 0.97]), 0.0, []
        for i, p in enumerate(path):
            tan = unit(path[min(i + 1, len(path) - 1)] - path[max(i - 1, 0)])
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
        self.grid(mat, point, sides + 1, len(profile), bind or {"head": 1.0})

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
        self.grid(mat, point, nu, len(rows), bind or {"head": 1.0}, flip=False)
