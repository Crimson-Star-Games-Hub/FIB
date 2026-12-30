"""Peces que es repeteixen a les armes de foc reals.

Cada funció treballa amb el contracte de `weapon_lib`: X = amplada, +Y = cap on
apunta i Z = amunt. Els perfils laterals es donen en (y, z).
"""
import math

from mathutils import Vector

from weapon_lib import (
    prism, box, rect, ngon, lathe, tube, spline, Loft, cut, orient, screw, place, _rings,
)


def side(name, points, half, mat, bevel=0.001, segs=2, seg=5):
    """Peça plana de perfil lateral, centrada en X."""
    return prism(name, points, "x", -half, half, mat, bevel, segs, seg)


def plate(name, points, sx, x0, x1, mat, bevel=0.0006, seg=5):
    """Planxa enganxada a un costat, de `x0` a `x1` cap enfora."""
    lo, hi = sorted((sx * x0, sx * x1))
    return prism(name, points, "x", lo, hi, mat, bevel, seg=seg)


def barrel(y0, y1, z, r, bore, mat, r0=None, depth=0.05, x=0.0, segs=32, crown=0.0008):
    """Canó amb ànima foradada; `r0` és el radi a la recambra."""
    r0 = r if r0 is None else r0
    return lathe("barrel", [(0, y0), (r0, y0), (r0, y0 + (y1 - y0) * 0.12), (r, y0 + (y1 - y0) * 0.30),
                            (r, y1 - crown), (r - crown, y1), (bore + crown, y1), (bore, y1 - crown),
                            (bore, y1 - depth), (0, y1 - depth)], mat, (x, 0, z), segs=segs)


def rod(y0, y1, z, r, mat, x=0.0, segs=24, c=0.0006):
    return lathe("rod", [(0, y0), (r - c, y0), (r, y0 + c), (r, y1 - c), (r - c, y1), (0, y1)], mat, (x, 0, z),
                 segs=segs)


def pin(sx, x, y, z, r, mat="steel", segs=18):
    return orient(lathe("pin", [(0, -0.004), (r, -0.004), (r, 0.0005), (r * 0.7, 0.0009), (0, 0.0009)], mat,
                        axis="z", segs=segs), (sx * x, y, z), (sx, 0, 0))


def pins(x, points, mat="steel"):
    for y, z, r in points:
        for sx in (-1, 1):
            pin(sx, x, y, z, r, mat)


def trigger(y, z, mat="steel", h=0.026, w=0.0034, curve=0.007):
    """Gallet corbat: neix a (y, z) i baixa `h`."""
    pts = spline([(0, y, z + 0.004), (0, y - curve * 0.35, z - h * 0.35), (0, y - curve * 0.15, z - h * 0.72),
                  (0, y + curve * 0.75, z - h)], 6)
    n = len(pts)
    return tube("trigger", pts, [w * (1.05 - 0.45 * i / (n - 1)) for i in range(n)], mat, segs=12, flat=0.75)


def guard(points, mat, r=0.0058, flat=0.24, per=7):
    """Guardamà de passamà doblegat pels punts (y, z)."""
    return tube("guard", spline([(0, y, z) for y, z in points], per), r, mat, segs=12, flat=flat)


def serrations(sx, x, y0, n, pitch, z, h, mat, depth=0.0018, width=0.0016, rot=0.0):
    """Ganivets per a `cut`: ranures d'agafar la corredora."""
    return [box("serr", (depth, width, h), (sx * x, y0 + k * pitch, z), mat, rot=(rot, 0, 0)) for k in range(n)]


def rail(y0, y1, z, mat, w=0.0105, h=0.0052, pitch=0.0100):
    """Rail d'accessoris dentat."""
    base = prism("rail", [(-w * 0.72, z - 0.002), (w * 0.72, z - 0.002), (w * 0.72, z + h * 0.35),
                          (w, z + h * 0.62), (w * 0.80, z + h), (-w * 0.80, z + h), (-w, z + h * 0.62),
                          (-w * 0.72, z + h * 0.35)], "y", y0, y1, mat, bevel=0.0003)
    n = int((y1 - y0 - 0.006) / pitch)
    return cut(base, *[box("slot", (w * 3, pitch * 0.5, h), (0, y0 + 0.008 + k * pitch, z + h * 0.80), mat)
                       for k in range(n)])


def magazine(path, hw, hd, mat, base="same", ribs=0, power=5.0, n=36):
    """Carregador corbat. `path` són centres (y, z) de dalt a baix."""
    body = Loft([((0, y, z), hw, hd, power) for y, z in path], per=5)
    body.mesh("mag", mat, n=n, bevel=0.0008)
    for k in range(ribs):
        off = (k - (ribs - 1) * 0.5) * hd * 0.52
        for sx in (-1, 1):
            pts = []
            for i in range(3, len(body.f) - 3):
                c, u, v, _t = body.f[i]
                pts.append(c + u * sx * hw * 0.99 + v * off)
            tube("rib", pts, 0.0021, mat, segs=8, flat=0.6)
    c, u, v, t = body.f[-1]
    m = mat if base == "same" else base
    foot = Loft([(c - t * 0.002, hw * 1.10, hd * 1.05, power), (c + t * 0.0025, hw * 1.12, hd * 1.07, power),
                 (c + t * 0.0060, hw * 1.10, hd * 1.05, power)], per=2)
    foot.mesh("foot", m, n=n, bevel=0.0007)
    return body


def grip(sections, mat, n=36, bevel=0.0010, per=7):
    """Empunyadura per seccions (y, z, mig ample, mig fons, exponent)."""
    g = Loft([((0, y, z), hu, hv, e) for y, z, hu, hv, e in sections], per=per)
    g.mesh("grip", mat, n=n, bevel=bevel)
    return g


def stock(sections, mat, plate_mat=None, thick=0.006, n=40, per=8):
    """Culata de fusta per seccions (y, z, mig ample, mig alt, exponent), cap enrere."""
    s = Loft([((0, y, z), hu, hv, e) for y, z, hu, hv, e in sections], per=per)
    s.mesh("stock", mat, n=n, bevel=0.0010)
    if plate_mat:
        c, u, v, t = s.f[-1]
        hu, hv, e = s.hu[-1], s.hv[-1], s.e[-1]
        Loft([(c - t * 0.001, hu * 1.01, hv * 1.01, e), (c + t * thick * 0.5, hu * 1.02, hv * 1.02, e),
              (c + t * thick, hu * 0.98, hv * 0.985, e)], per=3).mesh("butt", plate_mat, n=n, bevel=0.0012)
        for k in (-0.62, 0.62):
            screw(c + v * hv * k + t * thick, t, 0.0036, "steel", spin=30 + 50 * k)
    return s


def band(y0, y1, z, hw, hh, mat, power=2.6, t=0.0016):
    """Abraçadora que envolta canó i fusta."""
    return Loft([((0, y0, z), hw, hh, power), ((0, (y0 + y1) / 2, z), hw + t, hh + t, power),
                 ((0, y1, z), hw, hh, power)], per=4).mesh("band", mat, n=40, bevel=0.0006)


def hooded_sight(y, z, r, mat, depth=0.014):
    """Punt de mira protegit per un túnel."""
    ring = lathe("hood", [(r - 0.0016, -depth / 2), (r, -depth / 2), (r, depth / 2), (r - 0.0016, depth / 2),
                          (r - 0.0016, -depth / 2)], mat, (0, y, z), segs=28)
    lathe("post", [(0, -r), (0.0014, -r), (0.0010, r * 0.10), (0, r * 0.12)], mat, (0, y, z), axis="z", segs=12)
    return ring


def slotted_hider(y0, y1, z, r, bore, mat, slots=5):
    """Apagaflames de gàbia."""
    h = lathe("hider", [(0, y0), (r * 0.9, y0), (r, y0 + 0.002), (r, y1 - 0.001), (r - 0.001, y1), (bore, y1),
                        (bore, y0 + 0.006), (0, y0 + 0.006)], mat, (0, 0, z), segs=36)
    cutters = []
    for k in range(slots):
        a = math.tau * k / slots + math.pi / 2
        c = box("s", (r * 0.42, (y1 - y0) * 0.58, r), (0, 0, 0), mat)
        place(c, (0, 0, r))
        place(c, (0, 0, 0), (0, math.degrees(a), 0))
        place(c, (0, y0 + (y1 - y0) * 0.55, z))
        cutters.append(c)
    return cut(h, *cutters)


def _dense(stations, per):
    """Suavitza el contorn d'una full amb Catmull-Rom entre estacions."""
    if per < 2:
        return stations
    out = []
    for i in range(len(stations) - 1):
        a, b = stations[max(i - 1, 0)], stations[i]
        c, d = stations[i + 1], stations[min(i + 2, len(stations) - 1)]
        for k in range(per):
            t = k / per
            out.append(tuple(0.5 * (2 * q + (r - p) * t + (2 * p - 5 * q + 4 * r - s) * t * t
                                    + (3 * q - p - 3 * r + s) * t ** 3) for p, q, r, s in zip(a, b, c, d)))
    return out + [stations[-1]]


def blade(name, stations, mat, edge=0.42, edge_mat=None, per=1):
    """Full esmolat. Estacions (z, y del llom, y del tall, gruix).

    El tall mira cap a +Y; el pla de l'esmolat comença a `edge` de l'amplada i
    pot dur un altre material.
    """
    body, sharp_rings = [], []
    for z, spine, sharp, t in _dense(stations, per):
        k = sharp - (sharp - spine) * edge
        h = t * 0.5
        body.append([Vector((-h, spine, z)), Vector((h, spine, z)), Vector((h, k, z)), Vector((-h, k, z))])
        sharp_rings.append([Vector((-h, k, z)), Vector((h, k, z)), Vector((0.00015, sharp, z)),
                            Vector((-0.00015, sharp, z))])
    _rings(name, body, mat, limit=20.0)
    _rings(name + "_tall", sharp_rings, edge_mat or mat, limit=20.0)
