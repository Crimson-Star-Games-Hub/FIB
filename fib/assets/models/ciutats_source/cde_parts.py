"""Elements que es repeteixen al kit de la Confederació de l'Ebre: plafons prefabricats, canonades, vàlvules, baranes i números.

Llenguatge: formigó amb juntes i forats d'encofrat, acer gris verdós, números d'inventari i
llum blanca. El taronja només marca el que es toca (volants, palanques, topalls) i el blau, l'aigua.
"""
import bmesh

from ciutats_parts import *  # noqa: F401,F403

CON, COND, PATCH, BRICK = "MAT_KcCdeConcrete", "MAT_KcCdeConcreteDark", "MAT_KcCdePatch", "MAT_KcCdeBrick"
GREEN, GREEND, WHITE = "MAT_KcCdeSteel", "MAT_KcCdeSteelDark", "MAT_KcCdeWhite"
WATER, ORANGE, LAMP = "MAT_KcCdeBlue", "MAT_KcCdeOrange", "MAT_KcLampWhite"
BANNER, CANVAS, ZN = "MAT_KcCdeBanner", "MAT_KcCdeCanvas", "MAT_KcCorrugatedZinc"
YAW = {"s": 0.0, "e": pi / 2, "n": pi, "w": -pi / 2}
AXIS = {"x": (0, pi / 2, 0), "y": (pi / 2, 0, 0), "z": (0, 0, 0)}


def words(face, u, o, z, string, h, mat=WHITE, depth=0.012, res=2, squeeze=1.0):
    """Lletres sobre una façana, sense la cara de darrere (no es veu mai); `z` és la base i cada lletra fa uns 0,9·h d'ample."""
    obj = text(string, place(face, u, o + depth / 2 - 0.002, z), h, mat, depth, (pi / 2, 0, YAW[face]), res=max(res, 2), squeeze=squeeze)
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.delete(bm, geom=[q for q in bm.faces if q.normal.z < -0.9], context="FACES")
    bm.to_mesh(obj.data)
    bm.free()
    return obj


# --- Formigó prefabricat -------------------------------------------------------

def tie(face, u, o, z, r=0.032):
    """Forat d'encofrat tapat amb morter fosc."""
    add(flat(face, [(u + r * cos(tau * i / 6), z + r * sin(tau * i / 6)) for i in range(6)], o - 0.01, o + 0.004, DARK, "Forat"))


def absorb(bm):
    """Fon amb un veí els vèrtexs que han quedat al mig d'un pla (feien una taca fosca), sense girar cap triangle."""
    for _ in range(4):
        bm.normal_update()
        inner = [v for v in bm.verts if v.link_faces and not v.is_boundary and all(v.link_faces[0].normal.dot(q.normal) > 0.999 for q in v.link_faces)]
        if not inner:
            return
        for v in inner:
            for e in sorted(v.link_edges, key=lambda q: q.calc_length()) if v.is_valid else ():
                w, ok = e.other_vert(v), True
                for q in v.link_faces:
                    if w not in q.verts:
                        a, b, c = [w.co if p == v else p.co for p in q.verts]
                        ok = ok and (b - a).cross(c - a).dot(q.normal) > 1e-6
                if ok:
                    bmesh.ops.weld_verts(bm, targetmap={v: w})
                    break
    print("AVIS vèrtex interior sense fondre")


def shell(x0, x1, y0, y1, h, holes=None, t=0.3, faces="snew", z0=0.0, mat=CON, collide=True):
    """Com `body()`, però sense vèrtexs al mig de les parets: el to queda igual a tot el plafó i gasta la meitat de triangles."""
    n = len(P)
    body(x0, x1, y0, y1, h, holes, t=t, faces=faces, z0=z0, mat=mat, bevel=0.0, collide=collide)
    for obj in P[n:]:
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bmesh.ops.dissolve_limit(bm, angle_limit=0.02, verts=bm.verts, edges=bm.edges)
        bm.normal_update()
        inner = [v for v in bm.verts if v.link_faces and all(v.link_faces[0].normal.dot(q.normal) > 0.999 for q in v.link_faces)]
        bmesh.ops.dissolve_verts(bm, verts=inner)
        bmesh.ops.triangulate(bm, faces=bm.faces[:])
        absorb(bm)
        bm.to_mesh(obj.data)
        bm.free()
        L._shade(obj, 32.0)


def panel(face, u0, u1, z0, z1, o, mat=CON, t=0.05, gap=0.012, ties=0.36):
    """Plafó prefabricat amb la junta al voltant i quatre forats d'encofrat."""
    f(face, (u0 + u1) / 2, o + t / 2 - 0.02, (z0 + z1) / 2, u1 - u0 - 2 * gap, t + 0.04, z1 - z0 - 2 * gap, mat, 0.014)
    if ties:
        for u in (u0 + ties, u1 - ties):
            for z in (z0 + ties * 0.85, z1 - ties * 0.85):
                tie(face, u, o + t, z)


def plate(face, u, o, z, w, h, mat=GREEN, bolts=True, t=0.016):
    """Planxa de reparació cargolada."""
    f(face, u, o + t / 2, z, w, t, h, mat, 0.004)
    if bolts:
        for a in (-1, 1):
            for b in (-1, 1) if h < w * 1.6 else (-1, 0, 1):
                f(face, u + a * (w / 2 - 0.05), o + t + 0.006, z + b * (h / 2 - 0.05), 0.028, 0.016, 0.028, GREEND, 0.0)


def coping(face, u0, u1, o0, o1, z, h=0.20, over=0.07, mat=CON):
    """Cavallet de formigó a dues aigües que corre de `u0` a `u1`."""
    m = (o0 + o1) / 2
    prof = [(o0 - over, z), (o1 + over, z), (o1 + over, z + h * 0.45), (m + 0.05, z + h), (m - 0.05, z + h), (o0 - over, z + h * 0.45)]
    obj = add(loft([[place(face, u, a, b) for a, b in prof] for u in (u0, u1)], "Cavallet", mat))
    L._shade(obj, 25.0)


def pier(rows, mat=CON, chamfer=0.10, groove=0.022):
    """Pilar de formigó per tongades: `rows` = [(z, mig ample x, mig ample y)]; a cada cota hi ha una junta."""
    def ring_(z, a, b, d=0.0):
        a, b, c = a - d, b - d, chamfer
        return [(-a + c, -b, z), (a - c, -b, z), (a, -b + c, z), (a, b - c, z), (a - c, b, z), (-a + c, b, z), (-a, b - c, z), (-a, -b + c, z)]
    rings = []
    for i, (z, a, b) in enumerate(rows):
        if 0 < i < len(rows) - 1 and groove:
            rings += [ring_(z - 0.022, a, b), ring_(z - 0.012, a, b, groove), ring_(z + 0.012, a, b, groove), ring_(z + 0.022, a, b)]
        else:
            rings.append(ring_(z, a, b))
    obj = add(loft(rings, "Pilar", mat))
    L._shade(obj, 25.0)
    return obj


# --- Llum ------------------------------------------------------------------------

def bulkhead(face, u, o, z, w=0.55, light=True):
    """Aplic estanc de llum blanca amb visera i reixeta."""
    f(face, u, o + 0.05, z, w, 0.10, 0.13, GREEND, 0.012)
    f(face, u, o + 0.115, z - 0.005, w - 0.08, 0.05, 0.085, LAMP, 0.012)
    f(face, u, o + 0.10, z + 0.085, w + 0.06, 0.22, 0.02, GREEN, 0.0)
    for i in (-1, 0, 1):
        f(face, u + i * w * 0.27, o + 0.125, z - 0.005, 0.012, 0.05, 0.105, GREEND, 0.0)
    if light:
        anchor("light", place(face, u, o + 0.45, z - 0.15))


def flood(loc, yaw=0.0, tilt=0.35, s=1.0, mat=GREEN):
    """Focus orientable de llum blanca; la forquilla arrenca a `loc` i puja."""
    x, y, z = loc
    with group(loc, (0, 0, yaw), s):
        for q in (-1, 1):
            bar((q * 0.19, 0, 0.02), (q * 0.19, 0, 0.24), 0.03, 0.02, GREEND, 0)
        bar((-0.20, 0, 0.015), (0.20, 0, 0.015), 0.03, 0.03, GREEND, 0)
        with group((0, 0, 0.22), (tilt, 0, 0)):
            add(loft([[(a * k, y_, b * k) for a, b in ((-0.18, -0.13), (0.18, -0.13), (0.18, 0.13), (-0.18, 0.13))] for y_, k in ((0.15, 0.45), (0.10, 0.75), (-0.08, 1.0), (-0.12, 1.0))], "Focus", mat))
            box((0.31, 0.012, 0.21), (0, -0.122, 0), LAMP, 0.0)
            for i in range(4):
                box((0.02, 0.10, 0.16), (-0.09 + 0.06 * i, 0.13, 0), GREEND, 0.0)


# --- Canonades ---------------------------------------------------------------------

def flange(loc, axis, r, t=0.07, mat=GREEN, bolts=8, grow=0.10, side=0):
    """Brida cargolada centrada a `loc`; l'eix és 'x', 'y' o 'z'. Amb `side` ±1 els cargols només surten cap a aquell costat de l'eix."""
    rot = AXIS[axis]
    cyl(r + grow, t, loc, mat, rot, 20 if r > 0.2 else 12)
    with group(loc, rot):
        for i in range(bolts):
            a = tau * (i + 0.5) / bolts
            s = min(0.045, r * 0.22)
            box((s, s, t + s * (0.7 if side else 1.5)), ((r + grow * 0.52) * cos(a), (r + grow * 0.52) * sin(a), side * s * 0.37), GREEND, 0.0, (0, 0, a))


def run(a, b, r, mat=GREEN, ends=True, segs=20):
    """Tram recte de canonada paral·lel a un eix, amb brida als dos caps (arran del cap, cap endins)."""
    a, b = Vector(a), Vector(b)
    d = b - a
    k = max(range(3), key=lambda i: abs(d[i]))
    cyl(r, d.length, (a + b) / 2, mat, AXIS["xyz"[k]], segs)
    if ends:
        t = 0.05
        for p, s in ((a, 1), (b, -1)):
            flange(p + d.normalized() * s * t / 2, "xyz"[k], r, t, mat)


def handwheel(loc, r=0.16, axis="z", mat=ORANGE):
    """Volant de vàlvula de quatre radis."""
    with group(loc, AXIS[axis]):
        ring(r, r * 0.10, (0, 0, 0), mat, a=14, b=5)
        for i in range(2):
            box((r * 2, r * 0.16, r * 0.10), (0, 0, 0), mat, 0.0, (0, 0, pi / 2 * i + 0.4))
        cyl(r * 0.20, r * 0.35, (0, 0, 0), GREEND, segs=8)


def valve(loc, r, axis="x", mat=GREEN, rise=None):
    """Vàlvula de comporta: cos amb brides, barret i volant taronja a dalt."""
    x, y, z = loc
    h = rise or r * 2.6
    turn([(r * 1.02, -r * 1.3), (r * 1.25, -r * 0.7), (r * 1.32, 0), (r * 1.25, r * 0.7), (r * 1.02, r * 1.3)], mat, loc, AXIS[axis], 16, 60)
    for s in (-1, 1):
        flange([v + (s * r * 1.3 if "xyz"[i] == axis else 0) for i, v in enumerate(loc)], axis, r, 0.05, mat, 4, r * 0.42)
    turn([(r * 0.85, 0), (r * 0.85, r * 1.35), (r * 1.05, r * 1.35), (r * 1.05, r * 1.55), (r * 0.5, r * 1.75), (r * 0.30, r * 2.1), (r * 0.12, r * 2.1), (r * 0.12, h)], mat, loc, segs=12, angle=40)
    handwheel((x, y, z + h), r * 0.95)


def gauge(face, u, o, z, r=0.09, turn_=0.7):
    """Manòmetre d'esfera blanca."""
    p = place(face, u, o, z)
    rot = (pi / 2, 0, YAW[face])
    turn([(0, -0.03), (r * 0.6, -0.03), (r, 0.0), (r, 0.035), (r * 0.9, 0.035), (r * 0.88, 0.022), (0, 0.022)], GREEND, p, rot, 16, 40)
    turn([(0, 0.018), (r * 0.87, 0.018), (r * 0.87, 0.026), (0, 0.026)], WHITE, p, rot, 16, 40)
    a = turn_
    add(bar3(place(face, u - r * 0.2 * cos(a), o + 0.030, z - r * 0.2 * sin(a)), place(face, u + r * 0.7 * cos(a), o + 0.030, z + r * 0.7 * sin(a)), r * 0.10, 0.006, ORANGE, 0.0))


def meter(face, u, o, z, digits="04172", s=1.0):
    """Comptador d'aigua: caixa blava, finestreta amb xifres i rodeta."""
    f(face, u, o + 0.07 * s, z, 0.34 * s, 0.14 * s, 0.26 * s, WATER, 0.02 * s)
    f(face, u, o + 0.143 * s, z + 0.045 * s, 0.26 * s, 0.012 * s, 0.09 * s, GREEND, 0.002)
    for i, d in enumerate(digits):
        f(face, u + (i - 2) * 0.048 * s, o + 0.150 * s, z + 0.045 * s, 0.040 * s, 0.008 * s, 0.070 * s, WHITE, 0.0)
        words(face, u + (i - 2) * 0.048 * s, o + 0.153 * s, z + 0.022 * s, d, 0.046 * s, GREEND, 0.006, 0)
    gauge(face, u - 0.07 * s, o + 0.13 * s, z - 0.065 * s, 0.038 * s, 1.9)


# --- Acer --------------------------------------------------------------------------

def beam(a, b, h, w, mat=GREEN, t=0.03):
    """Biga en doble T entre dos punts (horitzontal o vertical); `h` és el cantell."""
    a, b = Vector(a), Vector(b)
    d = (b - a).normalized()
    up = Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((0, 1, 0))
    side = d.cross(up).normalized()
    up = side.cross(d)
    prof = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, -h / 2 + t), (t / 2, -h / 2 + t), (t / 2, h / 2 - t), (w / 2, h / 2 - t),
            (w / 2, h / 2), (-w / 2, h / 2), (-w / 2, h / 2 - t), (-t / 2, h / 2 - t), (-t / 2, -h / 2 + t), (-w / 2, -h / 2 + t)]
    obj = add(loft([[p + side * u + up * v for u, v in prof] for p in (a, b)], "Biga", mat))
    L._shade(obj, 20.0)
    return obj


def guard(points, z, mat=GREEN, h=1.02, step=1.4, r=0.022, toe=True, close=False):
    """Barana de tub amb passamà, travesser i sòcol, seguint [(x, y)]."""
    pts = [Vector((*p, 0)) for p in points]
    if close:
        pts.append(pts[0])
    done = []
    for a, b in zip(pts, pts[1:]):
        for k, q in ((h, r), (h * 0.52, r * 0.75)):
            add(bar3(a + Vector((0, 0, z + k)), b + Vector((0, 0, z + k)), q * 2, q * 2, mat, q * 0.5 if k == h else 0.0))
        if toe:
            add(bar3(a + Vector((0, 0, z + 0.06)), b + Vector((0, 0, z + 0.06)), 0.012, 0.10, mat, 0.0))
        n = max(1, round((b - a).length / step))
        for i in range(n + 1):
            p = a.lerp(b, i / n)
            if any((p - q).length < 0.05 for q in done):
                continue
            done.append(p)
            add(bar3(p + Vector((0, 0, z - 0.05)), p + Vector((0, 0, z + h)), r * 2, r * 2, mat, 0.0))


def grating(x0, x1, y0, y1, z, mat=GREEND, step=0.24, along="x"):
    """Passera de trànsit: safata fosca amb pletines; la cara de dalt és a `z`."""
    box((x1 - x0, y1 - y0, 0.035), ((x0 + x1) / 2, (y0 + y1) / 2, z - 0.032), COND, 0.0)
    n = max(1, round(((x1 - x0) if along == "x" else (y1 - y0)) / step))
    for i in range(n):
        t = (i + 0.5) / n
        if along == "x":
            box((0.05, y1 - y0 - 0.02, 0.03), (x0 + (x1 - x0) * t, (y0 + y1) / 2, z - 0.015), mat, 0.0)
        else:
            box((x1 - x0 - 0.02, 0.05, 0.03), ((x0 + x1) / 2, y0 + (y1 - y0) * t, z - 0.015), mat, 0.0)


def steel_door(face, u, o, w=1.0, h=2.1, z0=0.0, number=None, mat=GREEN, depth=0.10, link=True):
    """Porta d'acer tancada amb marc, reforços, espiell i número; ancora `door`."""
    f(face, u, o - depth, z0 + h / 2, w, 0.05, h, mat, 0.0)
    for t in (0.20, 0.56):
        f(face, u, o - depth + 0.030, z0 + h * (t + 0.13), w * 0.72, 0.022, h * 0.28, mat, 0.010)
    f(face, u, o - depth + 0.035, z0 + h * 0.90, w * 0.42, 0.03, h * 0.055, GREEND, 0.004)
    for s in (-1, 1):
        f(face, u + s * (w / 2 + 0.035), o + 0.005, z0 + h / 2, 0.09, depth * 2 + 0.07, h, GREEND, 0.006)
        f(face, u - w * 0.44, o - depth + 0.04, z0 + h * (0.5 + s * 0.32), 0.05, 0.04, 0.16, GREEND, 0.0)
    f(face, u, o + 0.005, z0 + h + 0.045, w + 0.16, depth * 2 + 0.07, 0.09, GREEND, 0.006)
    f(face, u + w * 0.38, o - depth + 0.06, z0 + 1.02, 0.035, 0.09, 0.18, ORANGE, 0.004)
    if number:
        words(face, u, o - depth + 0.041, z0 + h * 0.725, number, 0.15, WHITE, 0.006, 1)
    if link:
        anchor("door", place(face, u, o, z0), {"s": 0, "e": 90, "n": 180, "w": -90}[face], w, h)


def strip_window(face, u, z, w, h, o, cols=2, rows=1, depth=0.12, frame=GREEN, glass=GLASS, sill=CON):
    """Finestra d'acer dins d'un forat ja fet; `o` és el pla de façana."""
    window(P, face, u, z, w, h, o - depth, glass, frame, cols, rows, None, 0.0, bar=0.05)
    if sill:
        f(face, u, o + 0.02, z - h / 2 - 0.035, w + 0.14, 0.12 + 0.10, 0.07, sill, 0.0)


def horn_speaker(loc, yaw, s=1.0, mat=GREEN):
    """Botzina de megafonia rectangular-rodona amb el motor al darrere, mirant a `yaw` (0 = -Y)."""
    with group(loc, (radians(8), 0, yaw), s):
        turn([(0.0, -0.10), (0.075, -0.10), (0.085, -0.02), (0.05, 0.02), (0.055, 0.10), (0.10, 0.22), (0.19, 0.33), (0.255, 0.38), (0.265, 0.395), (0.245, 0.392), (0.17, 0.33), (0.08, 0.22), (0.0, 0.18)],
             mat, (0, 0, 0), (pi / 2, 0, 0), 18, 50)
        turn([(0, 0.17), (0.05, 0.19), (0.06, 0.26), (0.0, 0.31)], GREEND, (0, 0, 0), (pi / 2, 0, 0), 10, 50)
        box((0.04, 0.10, 0.12), (0, 0.02, -0.09), GREEND, 0.0)


# --- Superfícies corbes i tela --------------------------------------------------------

def warp(objs, fn, sx=0.25, sz=0.0):
    """Talla les peces en tires i en mou cada vèrtex amb `fn(x, y, z)`: per corbar lletres i emblemes."""
    bpy.context.view_layer.update()
    for obj in objs:
        bm = bmesh.new()
        bm.from_mesh(obj.data)
        bm.transform(obj.matrix_world)
        bmesh.ops.triangulate(bm, faces=bm.faces)
        for k, step in ((0, sx), (2, sz)):
            if not step:
                continue
            lo, hi = min(v.co[k] for v in bm.verts), max(v.co[k] for v in bm.verts)
            n = int(lo / step) - 1
            while n * step < hi:
                n += 1
                if lo < n * step < hi:
                    co, no = Vector((0, 0, 0)), Vector((0, 0, 0))
                    co[k], no[k] = n * step, 1.0
                    bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=co, plane_no=no)
        for v in bm.verts:
            v.co = Vector(fn(*v.co))
        bm.to_mesh(obj.data)
        bm.free()
        obj.matrix_world = Matrix.Identity(4)
        L._shade(obj, 30.0)
    bpy.context.view_layer.update()


def wrap(objs, r, x=0.0, y=0.0, yaw=0.0, step=0.22):
    """Enrotlla peces planes (cara 's', o = gruix) sobre un cilindre de radi `r`, encarades a `yaw`."""
    def fn(px, py, pz):
        a, d = px / r + yaw, r - py
        return (x + d * sin(a), y - d * cos(a), pz)
    warp(objs, fn, step)


def cloth_with_emblem(fn, w, h, r, u=0.5, v=0.5, mat=BANNER, nu=20, nv=14, ink=WHITE, thick=0.05):
    """Tela `fn(a, b)` amb l'emblema aplicat per les dues cares, seguint-ne els plecs."""
    sheet(fn, nu, nv, 0.010, mat)
    n = len(P)
    emblem_cde("s", 0, -thick / 2, 0, r, ink, thick)

    def on(px, py, pz):
        a, b = u + px / w, v - pz / h
        p, e = Vector(fn(a, b)), 0.01
        nrm = (Vector(fn(a + e, b)) - p).cross(Vector(fn(a, b + e)) - p).normalized()
        if nrm.y > 0:
            nrm = -nrm
        return p - nrm * py
    warp(P[n:], on, w / nu, h / nv)
