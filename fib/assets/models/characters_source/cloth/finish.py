"""Acabat de les malles de roba: oclusió, desgast, parets amagades i pes de la malla."""
import bpy
import numpy as np
from mathutils import Vector

import drape as d
import glb_edit as ge

AO_DISTANCE = 0.22


def _hemisphere(count):
    """Direccions repartides segons el cosinus al voltant de +Z."""
    k = np.arange(count) + 0.5
    r, phi = np.sqrt(k / count), k * 2.399963
    return np.stack([r * np.cos(phi), r * np.sin(phi), np.sqrt(1.0 - k / count)], axis=1)


def occlusion(pos, normal, solids, rays=40, offset=0.004):
    """Fracció de cel que veu cada vèrtex (0 tapat, 1 lliure)."""
    dirs = _hemisphere(rays)
    out = np.empty(len(pos))
    rng = np.random.default_rng(7)
    turn = rng.uniform(0, 2 * np.pi, len(pos))
    for i, (p, n) in enumerate(zip(pos, normal)):
        t = np.cross(n, (0.0, 1.0, 0.0) if abs(n[1]) < 0.9 else (1.0, 0.0, 0.0))
        t /= max(np.linalg.norm(t), 1e-9)
        b = np.cross(n, t)
        c, s = np.cos(turn[i]), np.sin(turn[i])
        world = (dirs[:, :1] * c - dirs[:, 1:2] * s) * t + (dirs[:, :1] * s + dirs[:, 1:2] * c) * b + dirs[:, 2:] * n
        origin = Vector(p + n * offset)
        seen = 0.0
        for w in world:
            free = 1.0
            for bvh in solids:
                hit = bvh.ray_cast(origin, Vector(w), AO_DISTANCE)
                if hit[0] is not None:
                    free = min(free, (hit[3] / AO_DISTANCE) ** 1.5)
            seen += free
        out[i] = seen / rays
    return out


def convexity(pos, tris):
    """Desgast de 0 a 1 (0,5 neutre): alt a la cresta dels plecs i costures, baix als
    solcs. Es resta la curvatura ampla: si no, el pit i l'espatlla sortien «gastats»."""
    first, t, same = d.weld(pos, tris)
    p = pos[first]
    edges, degree = d.neighbours(t, len(p))
    n = ge.vertex_normals(p, t)
    far = p
    for _ in range(3):
        far = d.laplacian(far, edges, degree, 0.6)
    c = d.laplacian(((p - far) * n).sum(axis=1), edges, degree, 0.4)
    broad = c
    for _ in range(25):
        broad = d.laplacian(broad, edges, degree, 0.7)
    c = c - broad
    limit = np.percentile(np.abs(c), 80)
    return np.clip(0.5 + 0.16 * c / max(limit, 1e-7), 0.0, 1.0)[same]


def rim_distance(pos, tris):
    """Distància de cada vèrtex a la vora oberta més propera (metres, fins a 10 cm)."""
    first, t, same = d.weld(pos, tris)
    p = pos[first]
    edges, _g = d.neighbours(t, len(p))
    span = np.linalg.norm(p[edges[:, 0]] - p[edges[:, 1]], axis=1)
    out = np.full(len(p), 0.10)
    out[d.boundary(t)] = 0.0
    for _ in range(60):
        old = out.copy()
        np.minimum.at(out, edges[:, 0], out[edges[:, 1]] + span)
        np.minimum.at(out, edges[:, 1], out[edges[:, 0]] + span)
        if np.abs(old - out).max() < 1e-6:
            break
    return out[same]


def refine(pos, uv, tris, rounds):
    """Divideix cada triangle en quatre."""
    for _ in range(rounds):
        e = np.concatenate([tris[:, [0, 1]], tris[:, [1, 2]], tris[:, [2, 0]]])
        u, inv = np.unique(np.sort(e, axis=1), axis=0, return_inverse=True)
        mid = len(pos) + inv.reshape(-1).reshape(3, -1).T
        pos = np.concatenate([pos, pos[u].mean(axis=1)])
        uv = np.concatenate([uv, uv[u].mean(axis=1)])
        a, b, c = tris.T
        x, y, z = mid.T
        tris = np.concatenate([np.stack(k, axis=1) for k in ((a, x, z), (x, b, y), (z, y, c), (x, y, z))])
    return pos, uv, tris


def decimate(pos, uv, tris, limit):
    """Redueix la malla fins a `limit` triangles i conserva la UV."""
    _u, first, same = np.unique(np.round(pos, 5), axis=0, return_index=True, return_inverse=True)
    same = same.reshape(-1)
    t = same[tris]
    ok = (t[:, 0] != t[:, 1]) & (t[:, 1] != t[:, 2]) & (t[:, 0] != t[:, 2])
    t, corner = t[ok], tris[ok]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    me = bpy.data.meshes.new("m")
    me.from_pydata([tuple(p) for p in pos[first]], [], [tuple(int(i) for i in f) for f in t])
    layer = me.uv_layers.new(name="uv")
    if len(me.loops) != len(t) * 3:
        raise RuntimeError("cares repetides")
    layer.data.foreach_set("uv", uv[corner].reshape(-1).astype("f"))
    obj = bpy.data.objects.new("m", me)
    bpy.context.collection.objects.link(obj)
    if len(t) > limit:
        mod = obj.modifiers.new("d", "DECIMATE")
        mod.ratio = limit / len(t)
        mod.use_collapse_triangulate = True
    ev = obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    ev.calc_loop_triangles()
    p = np.empty(len(ev.vertices) * 3)
    ev.vertices.foreach_get("co", p)
    luv = np.empty(len(ev.loops) * 2)
    ev.uv_layers[0].data.foreach_get("uv", luv)
    lv = np.empty(len(ev.loops), int)
    ev.loops.foreach_get("vertex_index", lv)
    lt = np.empty(len(ev.loop_triangles) * 3, int)
    ev.loop_triangles.foreach_get("loops", lt)
    key = np.concatenate([lv[:, None].astype(float), np.round(luv.reshape(-1, 2), 5)], axis=1)
    _k, head, idx = np.unique(key, axis=0, return_index=True, return_inverse=True)
    return p.reshape(-1, 3)[lv[head]], luv.reshape(-1, 2)[head], idx.reshape(-1)[lt].reshape(-1, 3)


def cache_order(tris):
    """Ordena vèrtexs i triangles per l'ordre d'aparició (millor per a la memòria de la GPU)."""
    order = np.unique(tris.ravel(), return_index=True)
    vs = order[0][np.argsort(order[1])]
    remap = np.empty(tris.max() + 1, int)
    remap[vs] = np.arange(len(vs))
    return vs, remap[tris]

