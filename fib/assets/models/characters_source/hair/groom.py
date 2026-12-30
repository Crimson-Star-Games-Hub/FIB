"""Simulador de pentinat: del crani a targetes de cabell.

Tot és en metres i en els eixos del GLB (Y amunt, +Z cap endavant). Cada ble és
una corba que surt del crani, segueix la direcció de la pinta i la gravetat, i
no pot travessar ni el cap, ni les orelles ni les espatlles.
"""
import math

import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

from hair_atlas import CAP_START, COLUMNS, STRAND_ROWS

# Vora natural del cabell: (azimut des del front, elevació) en graus.
HAIRLINE = {
    "female": [(0, 31), (28, 31), (46, 29), (60, 19), (72, 1), (79, -9), (87, 3), (104, 4),
               (117, -17), (135, -38), (180, -45)],
    "male": [(0, 31), (22, 32), (42, 35), (56, 25), (69, 6), (78, -14), (86, 4), (104, 5),
             (117, -14), (135, -36), (180, -42)],
}
CLOTH_GAP = 0.020      # Gruix de roba que el cabell llarg ha de salvar.
CAP_OFFSET = 0.0012
# El·lipsoide que tapa cada orella: mig alt, mig ample, x de la vora i del cim.
EAR_SHAPE = (0.052, 0.046, 0.074, 0.0965)
# Una fila d'un ble sobra si queda a menys d'aquesta distància (m) de la recta
# entre les veïnes i la llum hi gira menys que aquest cosinus.
STRAIGHT_ERROR = 0.0014
STRAIGHT_TURN = 0.94
STRAIGHT_SPAN = 5


def useful_rows(pts, outs):
    """Files que calen per dibuixar la corba: fora les dels trams rectes."""
    rows, a, last = [0], 0, len(pts) - 1
    while a < last:
        b = a + 1
        while b < last and b + 1 - a <= STRAIGHT_SPAN and outs[a].dot(outs[b + 1]) > STRAIGHT_TURN:
            step = b + 1 - a
            if any((pts[a].lerp(pts[b + 1], k / step) - pts[a + k]).length > STRAIGHT_ERROR for k in range(1, step)):
                break
            b += 1
        rows.append(b)
        a = b
    return rows


def smooth(a, b, x):
    t = min(max((x - a) / (b - a), 0.0), 1.0)
    return t * t * (3.0 - 2.0 * t)


class Head:
    """Cos de referència: crani, vora del cabell i col·lisions."""

    def __init__(self, gender, verts, tris):
        self.gender = gender
        self.top = float(verts[:, 1].max())
        self.center = Vector((0.0, self.top - 0.095, 0.045))
        keep = (verts[tris][:, :, 1].max(axis=1) > self.top - 0.80)
        self.tris = tris[keep]
        self.verts = verts
        # Les orelles fan nusos: es treuen de la col·lisió i, als pentinats que
        # les tapen, se substitueixen per un bony suau (`cover_ears`).
        c = verts[self.tris].mean(axis=1)
        ear = (np.abs(c[:, 0]) > 0.0745) & (c[:, 1] > self.top - 0.165) & (c[:, 1] < self.top - 0.080)
        self.bvh = BVHTree.FromPolygons([Vector(v) for v in verts], [tuple(t) for t in self.tris[~ear]])
        self.skin = BVHTree.FromPolygons([Vector(v) for v in verts], [tuple(t) for t in self.tris])
        self.cover_ears = False
        table = HAIRLINE[gender]
        self._az = [a for a, _ in table]
        self._el = [e for _, e in table]

    def angles(self, p):
        d = Vector(p) - self.center
        az = math.degrees(math.atan2(d.x, d.z))
        return az, math.degrees(math.atan2(d.y, math.hypot(d.x, d.z)))

    def inside_hairline(self, az, el):
        """Graus per damunt de la vora del cabell (negatiu = pell)."""
        # Petites irregularitats: una vora natural no és mai una línia neta.
        rough = 1.3 * math.sin(az * 0.31 + 1.0) + 0.8 * math.sin(az * 0.83 + 0.4)
        return el - float(np.interp(abs(az), self._az, self._el)) - rough

    def surface(self, az, el):
        a, e = math.radians(az), math.radians(el)
        d = Vector((math.sin(a) * math.cos(e), math.sin(e), math.cos(a) * math.cos(e)))
        hit = self.bvh.ray_cast(self.center + d * 0.30, -d)
        return (hit[0], hit[1]) if hit[0] is not None else (None, None)

    def ear_distance(self, p):
        """0 al centre de l'orella, 1 a la vora de l'el·lipsoide que la tapa."""
        if abs(p.x) < 0.045:
            return 9.0
        return math.hypot((p.y - self.top + 0.124) / EAR_SHAPE[0], (p.z - 0.034) / EAR_SHAPE[1])

    def over_ears(self, p, away, extra):
        """Aparta el punt cap al costat fins a passar per sobre de l'orella."""
        r = self.ear_distance(p) if self.cover_ears else 9.0
        if r < 1.0:
            least = EAR_SHAPE[2] + (EAR_SHAPE[3] - EAR_SHAPE[2]) * (1.0 - r * r) + extra
            p.x = math.copysign(max(abs(p.x), least), p.x)
            away = (away * r + Vector((math.copysign(1.0, p.x), 0.0, 0.0)) * (1.0 - r * r) * 2.0).normalized()
        return p, away

    def push(self, p, gap):
        """Treu `p` del cos fins a `gap`; retorna punt, normal i distància."""
        if self.cover_ears and self.ear_distance(p) < 0.85:
            # Sota l'el·lipsoide de l'orella la malla té un forat: pla lateral.
            n = Vector((math.copysign(1.0, p.x), 0.0, 0.0))
            dist = abs(p.x) - EAR_SHAPE[2]
            return (p + n * (gap - dist) if dist < gap else p), n, dist
        q, n, _i, _d = self.bvh.find_nearest(p)
        off = p - q
        dist = off.dot(n)
        away = off.normalized() if dist > 0.002 else n
        if dist < gap:
            p = q + n * gap
        return p, away, dist


class Groom:
    """Acumula targetes i en treu les matrius de la malla."""

    def __init__(self, head, seed):
        self.head = head
        self.rng = np.random.default_rng(seed)
        self.pos, self.nrm, self.uv, self.col, self.idx = [], [], [], [], []
        # Punt de la pell d'on surt cada vèrtex: les formes de cara el mouen.
        self.org = []

    # --- Arrels -----------------------------------------------------------
    def roots(self, count, keep=None, margin=0.5):
        """Punts repartits per igual pel cuir cabellut, de baix a dalt."""
        out = []
        total = int(count * 1.75)
        for i in range(total):
            y = 1.0 - 2.0 * (i + 0.5) / total
            el = math.degrees(math.asin(y)) + self.rng.uniform(-1.5, 1.5)
            az = (i * 137.50776 + self.rng.uniform(-3, 3)) % 360.0 - 180.0
            if self.head.inside_hairline(az, el) < margin or (keep and not keep(az, el)):
                continue
            p, n = self.head.surface(az, el)
            if p is not None and not (self.head.cover_ears and self.head.ear_distance(p) < 0.80):
                out.append((az, el, p, n))
        out.sort(key=lambda r: r[1])
        return out

    # --- Corbes -----------------------------------------------------------
    def grow(self, root, normal, length, segs, flow, gap, stiffness=0.55, lift=0.35, hug=0.0,
             stop=None, face_open=0.0, shoulders=True):
        """Fa créixer una corba. `flow(p, t)` és la direcció de la pinta;
        `gap(t)`, l'altura sobre la pell; `hug`, quant s'hi enganxa."""
        head = self.head
        step = length / segs
        want = flow(root, 0.0)
        d = (want.normalized() - normal * want.normalized().dot(normal))
        d = (d.normalized() if d.length > 1e-4 else want.normalized()) + normal * lift
        d.normalize()
        p = root + normal * 0.0004
        pts, outs = [p.copy()], [normal.copy()]
        for i in range(segs):
            t = (i + 1) / segs
            _q, away, dist = head.push(p, 0.0)
            want = flow(p, t).normalized()
            if dist < 0.03:
                want = want - away * want.dot(away) * (1.0 - smooth(0.012, 0.03, dist))
            d = (d * (1.0 - stiffness) + want * stiffness)
            if d.length < 1e-5:
                break
            d.normalize()
            if shoulders and p.y < head.top - 0.20:
                # A les espatlles es reparteix cap al pit o cap a l'esquena.
                want = Vector((-p.x * 4.0 * smooth(0.085, 0.135, abs(p.x)), -1.0,
                               (0.9 if p.z > 0.045 else -0.9) * smooth(0.05, 0.10, abs(p.x))
                               * smooth(0.05, 0.02, dist)))
                d = (d * 0.6 + want.normalized() * 0.4).normalized()
            p = p + d * step
            h = gap(t)
            if shoulders:
                h = max(h, CLOTH_GAP * smooth(0.185, 0.235, head.top - p.y))
            p, away, dist = head.push(p, h)
            if hug > 0.0 and dist > h and p.y > head.top - 0.19:
                p = p - away * (dist - h) * hug
            p, away = head.over_ears(p, away, h * 0.35)
            # El cabell no tapa la cara: s'obre cap als costats.
            if face_open > 0.0 and p.z > 0.075 and p.y < head.top - 0.055:
                side = 1.0 if p.x >= 0 else -1.0
                if abs(p.x) < face_open:
                    p.x += (side * face_open - p.x) * 0.6
            if stop and stop(p):
                pts.append(p.copy()); outs.append(away.copy())
                break
            if p.y < head.top - 0.17:
                # Sobre el pit la llum no ha de canviar de cop respecte del cap.
                away = (outs[-1] * 0.82 + away * 0.18).normalized()
            pts.append(p.copy()); outs.append(away.copy())
        for _ in range(2):
            pts = [pts[0]] + [pts[i - 1] * 0.25 + pts[i] * 0.5 + pts[i + 1] * 0.25
                              for i in range(1, len(pts) - 1)] + [pts[-1]]
        return pts, outs

    def crosses_face(self, pts):
        """Cert si la corba passa per davant dels ulls, el nas o la boca."""
        top = self.head.top
        return any(p.z > 0.080 and abs(p.x) < 0.056 and top - 0.21 < p.y < top - 0.075 for p in pts)

    # --- Targetes ---------------------------------------------------------
    def card(self, pts, outs, width, column, depth=1.0, roll=0.0, root_dark=0.55, taper=0.7,
             v_range=(0.0, 1.0), soft=0.65, curve=0.45):
        """Cinta de dos vèrtexs d'ample. `depth`: 0 capa interior, 1 exterior."""
        if len(pts) < 2:
            return
        base = len(self.pos)
        n = len(pts)
        flip = self.rng.random() < 0.5
        u0, u1 = (column + 0.02) / COLUMNS, (column + 0.98) / COLUMNS
        if flip:
            u0, u1 = u1, u0
        tone = float(self.rng.uniform(0.0, 1.0))
        cr, sr = math.cos(roll), math.sin(roll)
        rows = useful_rows(pts, outs)
        for i in rows:
            t = i / (n - 1)
            tan = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)])
            tan.normalize()
            out = outs[i] - tan * outs[i].dot(tan)
            out = out.normalized() if out.length > 1e-4 else tan.orthogonal().normalized()
            side = tan.cross(out)
            side, face = side * cr + out * sr, out * cr - side * sr
            w = width * 0.5 * (0.62 + 0.38 * smooth(0.0, 0.25, t)) * (1.0 - (1.0 - taper) * t * t)
            dark = (0.55 + 0.45 * depth) * (root_dark + (1.0 - root_dark) * smooth(0.0, 0.40, t))
            v = (v_range[0] + (v_range[1] - v_range[0]) * t) * STRAND_ROWS
            for s, u in ((-1.0, u0), (1.0, u1)):
                self.pos.append(tuple(pts[i] + side * (s * w)))
                self.org.append(tuple(pts[0]))
                self.nrm.append(tuple((face * soft + outs[i] * (1.0 - soft) + side * (s * curve)).normalized()))
                self.uv.append((u, min(max(v, 0.002), STRAND_ROWS - 0.004)))
                self.col.append((dark, tone, t, 1.0))
        for i in range(len(rows) - 1):
            a = base + i * 2
            self.idx += [a, a + 1, a + 3, a, a + 3, a + 2]

    def column(self, depth):
        """Dens a sota, desfilat a sobre."""
        r = self.rng.random()
        if depth < 0.45:
            return int(self.rng.integers(0, 2))
        if depth > 0.9 and r < 0.30:
            return 4
        return int(self.rng.choice([0, 1, 2, 3], p=[0.25, 0.32, 0.30, 0.13]))

    # --- Volums auxiliars ---------------------------------------------------
    def cap(self, offset=CAP_OFFSET, dark=0.50, margin=-2.5, keep=None):
        """Casquet pintat sobre el crani: tapa la pell entre blens i fa que la
        vora del cabell comenci amb pèls solts."""
        head = self.head
        v = head.verts
        near = head.tris[(v[head.tris][:, :, 1].min(axis=1) > head.top - 0.20)]
        for tri in near:
            corners = [Vector(v[i]) for i in tri]
            mids = [(corners[0] + corners[1]) / 2, (corners[1] + corners[2]) / 2, (corners[2] + corners[0]) / 2]
            face = (corners[1] - corners[0]).cross(corners[2] - corners[0])
            for sub in ((corners[0], mids[0], mids[2]), (mids[0], corners[1], mids[1]),
                        (mids[2], mids[1], corners[2]), (mids[0], mids[1], mids[2])):
                ang = [head.angles(c) for c in sub]
                over = [head.inside_hairline(a, e) - margin for a, e in ang]
                if max(over) <= 0.0 or (keep and not keep(*ang[0])):
                    continue
                # Les orelles sobresurten del crani: no porten casquet.
                if any(abs(c.x) > 0.077 and c.y < head.top - 0.085 for c in sub):
                    continue
                base = len(self.pos)
                ref = ang[0][0]
                for c, (az, _el), o in zip(sub, ang, over):
                    az = ref + (az - ref + 180.0) % 360.0 - 180.0
                    # Radial i no per cara: els triangles veïns no se separen.
                    n = (c - head.center).normalized()
                    self.pos.append(tuple(c + n * offset))
                    self.org.append(tuple(c))
                    self.nrm.append(tuple((n * 2.0 + face.normalized()).normalized()))
                    self.uv.append((az / 360.0 * 9.0, CAP_START + 0.225 * (1.0 - math.exp(-max(o, 0.0) / 14.0))))
                    self.col.append((dark, 0.5, 0.0, 1.0))
                self.idx += [base, base + 1, base + 2]

    def tube(self, path, radius, column=0, sides=7, dark=0.9, turns=4.0):
        """Tub cobert de brins al llarg del camí (trenes i base dels monyos)."""
        base = len(self.pos)
        n = len(path)
        ref = Vector((0.0, 0.0, -1.0))
        total = 0.0
        tone = float(self.rng.uniform(0.2, 0.8))
        for i in range(n):
            tan = (path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized()
            if i:
                total += (path[i] - path[i - 1]).length
            ref = (ref - tan * ref.dot(tan))
            ref = ref.normalized() if ref.length > 1e-3 else tan.orthogonal().normalized()
            bi = tan.cross(ref)
            r = radius(i / (n - 1))
            for k in range(sides + 1):
                a = 2.0 * math.pi * k / sides
                o = ref * math.cos(a) + bi * math.sin(a)
                self.pos.append(tuple(path[i] + o * r))
                self.org.append(tuple(path[i]))
                self.nrm.append(tuple(o))
                saw = abs((k / sides * 2.0) % 2.0 - 1.0)
                v = 0.10 + 0.45 * abs((total * turns) % 2.0 - 1.0)
                self.uv.append(((column + 0.14 + 0.72 * saw) / COLUMNS, v * STRAND_ROWS))
                self.col.append((dark, tone, 0.5, 1.0))
        for i in range(n - 1):
            for k in range(sides):
                a = base + i * (sides + 1) + k
                b = a + sides + 1
                self.idx += [a, b, a + 1, a + 1, b, b + 1]

    def arrays(self):
        return (np.array(self.pos, np.float32), np.array(self.nrm, np.float32), np.array(self.uv, np.float32),
                np.array(self.col, np.float32), np.array(self.idx, np.uint32), np.array(self.org, np.float64))
