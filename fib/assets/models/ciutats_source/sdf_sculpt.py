"""Escultura per volums fosos: estàtues de bronze, pedra o ferralla amb músculs, pèl i cara.

Cada part (càpsula, el·lipsoide, corda de punts) s'afegeix a un camp de distàncies i es fon amb el que ja hi
ha amb una transició de `k` metres, com el fang; `cut=True` hi buida en lloc d'afegir-hi. Al final el camp es
torna una sola malla. No hi pot haver costures ni boles enganxades, que era el que es veia amb `fuse()`.

    s = Sculpt((-0.5, -1.5, 0), (0.5, 1.0, 1.8), voxel=0.012)
    s.ell((0, 0, 1), (0.3, 0.6, 0.3))                # cos
    s.path([(0.2, 0, 0.9), (0.2, 0, 0.5)], (0.1, 0.06), k=0.05)   # pota
    obj = s.mesh("Lleo", BRONZE, tris=9000)

Mira a -Y, com totes les peces. `mirror=True` a qualsevol part la repeteix a l'altre costat de l'eix X.
"""
import bpy
import bmesh
import numpy as np
from math import cos, pi, sin, tau
from mathutils import Matrix, Vector, noise

FAR = 10.0


def _smin(a, b, k):
    if k <= 1e-5:
        return np.minimum(a, b)
    h = np.maximum(k - np.abs(a - b), 0.0) / k
    return np.minimum(a, b) - h * h * k * 0.25


class Sculpt:
    def __init__(self, low, high, voxel=0.012):
        self.v = voxel
        self.low = np.array(low, dtype=np.float32) - voxel * 4
        size = np.array(high, dtype=np.float32) + voxel * 4 - self.low
        self.n = np.ceil(size / voxel).astype(int)
        self.d = np.full(self.n, FAR, dtype=np.float32)
        self.k = 0.05
        self.M = Matrix.Identity(4)     # tot el que s'hi afegeix passa per aquesta transformació (sense escala)

    # --- Base ------------------------------------------------------------------------------
    def _box(self, low, high, pad):
        a = np.clip(np.floor((np.array(low) - pad - self.low) / self.v).astype(int), 0, self.n)
        b = np.clip(np.ceil((np.array(high) + pad - self.low) / self.v).astype(int) + 1, 0, self.n)
        if np.any(b - a < 1):
            return None, None
        sl = tuple(slice(a[i], b[i]) for i in range(3))
        ax = [self.low[i] + self.v * np.arange(a[i], b[i], dtype=np.float32) for i in range(3)]
        return sl, np.meshgrid(*ax, indexing="ij", sparse=True)

    def _put(self, sl, dist, k, cut):
        old = self.d[sl]
        self.d[sl] = -_smin(-old, dist, k) if cut else _smin(old, dist, k)

    # --- Formes ----------------------------------------------------------------------------
    def ell(self, c, r, rot=None, k=None, cut=False, mirror=False):
        """El·lipsoide de semieixos `r`; `rot` en radians (x, y, z)."""
        k = self.k if k is None else k
        for s in ((1, -1) if mirror else (1,)):
            R = Matrix.Identity(3)
            if rot is not None:
                from mathutils import Euler
                R = Euler((rot[0], rot[1] * s, rot[2] * s)).to_matrix()
            R = self.M.to_3x3() @ R
            cc, big = np.array(self.M @ Vector((c[0] * s, c[1], c[2]))), max(r)
            sl, g = self._box(cc - big, cc + big, k + 3 * self.v)
            if sl is None:
                continue
            p = [g[i] - cc[i] for i in range(3)]
            q = [(p[0] * R[0][i] + p[1] * R[1][i] + p[2] * R[2][i]) for i in range(3)]
            k0 = np.sqrt(sum((q[i] / r[i]) ** 2 for i in range(3)))
            k1 = np.sqrt(sum((q[i] / (r[i] * r[i])) ** 2 for i in range(3))) + 1e-6
            self._put(sl, (k0 * (k0 - 1.0) / k1).astype(np.float32), k, cut)
        return self

    def cap(self, a, b, ra, rb=None, k=None, cut=False, mirror=False, flat=None):
        """Con rodó de `a` a `b`. `flat=(eix, factor)` l'aixafa en aquell eix."""
        return self.path([a, b], (ra, ra if rb is None else rb), k, cut, mirror, 1, flat)

    def path(self, pts, r, k=None, cut=False, mirror=False, smooth=4, flat=None):
        """Corda corba per uns punts; `r`, un radi per punt (o dos: principi i final)."""
        k = self.k if k is None else k
        n = len(pts)
        radii = list(r) if len(r) == n else [r[0] + (r[1] - r[0]) * i / max(1, n - 1) for i in range(n)]
        P = [Vector(p) for p in pts]
        line = []
        for i in range(n - 1):
            p0, p1, p2, p3 = P[max(0, i - 1)], P[i], P[i + 1], P[min(n - 1, i + 2)]
            m = smooth if n > 2 else 1
            for j in range(m):
                t = j / m
                q = 0.5 * ((2 * p1) + (p2 - p0) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t * t + (3 * p1 - p0 - 3 * p2 + p3) * t ** 3) if n > 2 else p1
                line.append((q, radii[i] + (radii[i + 1] - radii[i]) * t))
        line.append((P[-1], radii[-1]))
        for s in ((1, -1) if mirror else (1,)):
            A = np.array([tuple(self.M @ Vector((p.x * s, p.y, p.z))) for p, _ in line])
            big = max(q for _, q in line)
            sl, g = self._box(A.min(0) - big, A.max(0) + big, k + 3 * self.v)
            if sl is None:
                continue
            out = None
            sc = [1.0, 1.0, 1.0]
            if flat:
                sc[flat[0]] = 1.0 / flat[1]
            for i in range(len(line) - 1):
                a, b = A[i], A[i + 1]
                ab = (b - a) * sc
                den = float(ab @ ab) + 1e-9
                w = [(g[j] - a[j]) * sc[j] for j in range(3)]
                t = np.clip((w[0] * ab[0] + w[1] * ab[1] + w[2] * ab[2]) / den, 0.0, 1.0)
                dist = np.sqrt(sum((w[j] - ab[j] * t) ** 2 for j in range(3))) - (line[i][1] + (line[i + 1][1] - line[i][1]) * t)
                out = dist if out is None else np.minimum(out, dist)
            self._put(sl, out.astype(np.float32), k, cut)
        return self

    def plane_cut(self, z):
        """Talla tot el que quedi per sota de z."""
        g = self.low[2] + self.v * np.arange(self.n[2], dtype=np.float32)
        self.d = np.maximum(self.d, (z - g)[None, None, :])
        return self

    def ripple(self, fn, low, high, amp):
        """Relleu fi dins d'una capsa: `fn(x, y, z)` torna -1..1."""
        sl, g = self._box(low, high, 0.0)
        mid, half = (np.array(low) + np.array(high)) / 2, (np.array(high) - np.array(low)) / 2
        fade = 1.0
        for i in range(3):
            fade = fade * np.clip((1.0 - np.abs(g[i] - mid[i]) / half[i]) * 4.0, 0.0, 1.0)
        self.d[sl] += (fn(*g) * amp * fade).astype(np.float32)
        return self

    # --- Consulta i resultat ---------------------------------------------------------------
    def at(self, p):
        q = (np.array(p) - self.low) / self.v
        i = np.clip(np.round(q).astype(int), 1, self.n - 2)
        return float(self.d[tuple(i)])

    def normal(self, p):
        q = np.clip(np.round((np.array(p) - self.low) / self.v).astype(int), 2, self.n - 3)
        g = [self.d[tuple(q + e)] - self.d[tuple(q - e)] for e in np.eye(3, dtype=int) * 2]
        v = Vector([float(x) for x in g])
        return v.normalized() if v.length > 1e-6 else Vector((0, 0, 1))

    def skin(self, origin, direction, reach=2.0):
        """Primer punt de la superfície mirant des d'`origin` cap a `direction`; None si no n'hi ha."""
        p, d, t = Vector(origin), Vector(direction).normalized(), 0.0
        while t < reach:
            q = p + d * t
            h = self.at(q)
            if h < self.v * 0.5:
                return q
            t += max(min(h, 0.1) * 0.8, self.v * 0.5)
        return None

    def mesh(self, name, mat, tris=8000, smooth=2, focus=()):
        """Malla final de `tris` triangles. `focus`: (centre, radi) on se'n gasten més, com les cares."""
        import openvdb
        grid = openvdb.FloatGrid(0.5)
        grid.copyFromArray(np.clip(self.d, -0.5, 0.5).astype(np.float32))
        points, quads = grid.convertToQuads(0.0)
        me = bpy.data.meshes.new(name)
        me.from_pydata((points * self.v + self.low).tolist(), [], quads[:, ::-1].tolist())
        obj = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(obj)
        # Trossos solts diminuts: fora.
        bm = bmesh.new()
        bm.from_mesh(me)
        seen, keep = set(), []
        for v in bm.verts:
            if v in seen:
                continue
            stack, isle = [v], []
            seen.add(v)
            while stack:
                w = stack.pop()
                isle.append(w)
                for e in w.link_edges:
                    o = e.other_vert(w)
                    if o not in seen:
                        seen.add(o)
                        stack.append(o)
            keep.append(isle)
        most = max(len(i) for i in keep)
        bmesh.ops.delete(bm, geom=[v for i in keep if len(i) < most * 0.02 for v in i], context="VERTS")
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
        if bm.calc_volume(signed=True) < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces[:])
        bm.to_mesh(me)
        count = sum(len(f.verts) - 2 for f in bm.faces)
        bm.free()
        bpy.ops.object.select_all(action="DESELECT")
        obj.select_set(True)
        bpy.context.view_layer.objects.active = obj
        shrink = {"ratio": min(1.0, tris / count)}
        if focus:
            group = obj.vertex_groups.new(name="Massa")
            for v in me.vertices:
                near = max(1.0 - max(0.0, (v.co - Vector(c)).length / q - 0.8) / 0.4 for c, q in focus)
                group.add([v.index], 1.0 - 0.85 * min(1.0, max(0.0, near)), "REPLACE")
            shrink.update(vertex_group="Massa", vertex_group_factor=1.0)
        for kind, set_ in (("SMOOTH", {"factor": 0.5, "iterations": smooth}), ("DECIMATE", shrink)):
            if kind == "SMOOTH" and not smooth:
                continue
            md = obj.modifiers.new(kind, kind)
            for key, val in set_.items():
                setattr(md, key, val)
            bpy.ops.object.modifier_apply(modifier=md.name)
        obj.vertex_groups.clear()
        me.materials.clear()
        me.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat))
        for poly in me.polygons:
            poly.use_smooth = True
        return obj
