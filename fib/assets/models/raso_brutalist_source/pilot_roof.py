"""Teulades de teula, bigues i xemeneies de les cases d'El Raso."""
from math import pi, sin

import bmesh

import mansion_builder_lib as L
from mansion_builder_lib import bar3, box
from pilot_car import loft, new_object
from pilot_props import tube

TILE, TIMBER = "MAT_RoofTile", "MAT_PoleWood"
PITCH = 0.31
WAVE = (0.0, 0.055, 0.055)


def _mix(a, b, t):
    return tuple(a[k] + (b[k] - a[k]) * t for k in range(3))


def tiles(p, eave0, eave1, ridge0, ridge1, courses=5, sag=0.05, soffit=True, rafters=True, seed=0):
    """Vessant de teula àrab entre la línia del ràfec i la del carener.

    Cada filada munta sobre la de sota i el carener cedeix una mica al mig.
    """
    length = sum((eave1[k] - eave0[k]) ** 2 for k in range(3)) ** 0.5
    n = max(1, round(length / PITCH)) * len(WAVE)
    bm = bmesh.new()

    def at(i, v, lift):
        u = i / n
        x, y, z = _mix(_mix(eave0, eave1, u), _mix(ridge0, ridge1, u), v)
        jitter = 0.012 * sin(i // 3 * 2.7 + round(v * courses) * 1.9 + seed)
        return bm.verts.new((x, y, z + WAVE[i % 3] + lift + jitter - sag * sin(pi * u) * (0.3 + 0.7 * v)))

    for c in range(courses):
        low = [at(i, c / courses - (0.02 if c else 0.0), 0.05) for i in range(n + 1)]
        top = [at(i, (c + 1) / courses, 0.0) for i in range(n + 1)]
        lip = [bm.verts.new((v.co.x, v.co.y, v.co.z - 0.055)) for v in low]
        for i in range(n):
            bm.faces.new((low[i], low[i + 1], top[i + 1], top[i]))
            bm.faces.new((lip[i], lip[i + 1], low[i + 1], low[i]))
    obj = new_object(bm, "Teules", TILE)
    if sum(f.normal.z for f in obj.data.polygons) < 0:
        obj.data.flip_normals()
    L._shade(obj, 50.0)
    p.append(obj)
    drop = 0.055 + sag
    if soffit:
        def low_quad(d):
            return [(q[0], q[1], q[2] - d) for q in (eave0, eave1, ridge1, ridge0)]
        p.append(loft([low_quad(drop), low_quad(drop + 0.05)], "Entaulat", TIMBER))
    if rafters:
        count = max(2, round(length / 0.75))
        for i in range(count + 1):
            u = 0.02 + 0.96 * i / count
            a, b = _mix(eave0, eave1, u), _mix(ridge0, ridge1, u)
            q = _mix(a, b, 0.17)
            p.append(bar3((a[0], a[1], a[2] - drop - 0.10), (q[0], q[1], q[2] - drop - 0.10), 0.09, 0.12, TIMBER, 0.0))


def ridge(p, a, b, sag=0.05, r=0.13):
    """Carener de teula, amb la mateixa fletxa que els vessants."""
    n = 6
    p.append(tube([(*_mix(a, b, i / n)[:2], _mix(a, b, i / n)[2] + 0.03 - sag * sin(pi * i / n)) for i in range(n + 1)],
                  r, TILE, 1, 8))


def verge(p, a, b, mat):
    """Vora de morter del tester."""
    p.append(bar3((a[0], a[1], a[2] + 0.0), (b[0], b[1], b[2] + 0.0), 0.15, 0.17, mat, 0.02))


def gable_x(p, x0, x1, y0, y1, z, rise, mat, over=0.35, yr=None, z_back=None, **kw):
    """Teulada a dues aigües amb el carener al llarg de X."""
    yr = (y0 + y1) / 2 if yr is None else yr
    zb = z if z_back is None else z_back
    xa, xb = x0 - 0.22, x1 + 0.22
    r0, r1 = (xa, yr, z + rise), (xb, yr, z + rise)
    front = z - rise / (yr - y0) * over
    back = zb - (z + rise - zb) / (y1 - yr) * over
    tiles(p, (xa, y0 - over, front), (xb, y0 - over, front), r0, r1, **kw)
    tiles(p, (xb, y1 + over, back), (xa, y1 + over, back), r1, r0, **kw)
    ridge(p, r0, r1)
    for x in (xa, xb):
        verge(p, (x, y0 - over, front), (x, yr, z + rise), mat)
        verge(p, (x, yr, z + rise), (x, y1 + over, back), mat)

    def top(base):
        def height(y):
            t = z + rise * (y - y0) / (yr - y0) if y < yr else zb + (z + rise - zb) * (y1 - y) / (y1 - yr)
            return t - base - 0.09
        return height
    return top, yr


def gable_y(p, x0, x1, y0, y1, z, rise, mat, over=0.35, **kw):
    """Teulada a dues aigües amb el tester cap al carrer (carener al llarg de Y)."""
    xr = (x0 + x1) / 2
    ya, yb = y0 - 0.30, y1 + 0.2
    r0, r1 = (xr, ya, z + rise), (xr, yb, z + rise)
    low = z - rise / (xr - x0) * over
    tiles(p, (x0 - over, yb, low), (x0 - over, ya, low), r1, r0, **kw)
    tiles(p, (x1 + over, ya, low), (x1 + over, yb, low), r0, r1, **kw)
    ridge(p, r0, r1)
    for y in (ya, yb):
        for x in (x0 - over, x1 + over):
            verge(p, (x, y, low), (xr, y, z + rise), mat)
    return (lambda base: lambda x: z + rise * (1 - abs(x - xr) / (xr - x0)) - base - 0.09), xr


def hip(p, x0, x1, y0, y1, z, rise, over=0.35):
    """Teulada de pavelló amb un carener curt."""
    a, b, c, d = x0 - over, x1 + over, y0 - over, y1 + over
    half = (d - c) / 2
    ym = (c + d) / 2
    r0, r1 = (a + half * 0.8, ym, z + rise), (b - half * 0.8, ym, z + rise)
    tiles(p, (a, c, z), (b, c, z), r0, r1, 4)
    tiles(p, (b, d, z), (a, d, z), r1, r0, 4)
    tiles(p, (b, c, z), (b, d, z), r1, r1, 4)
    tiles(p, (a, d, z), (a, c, z), r0, r0, 4)
    ridge(p, r0, r1)
    for corner, top in (((a, c, z), r0), ((a, d, z), r0), ((b, c, z), r1), ((b, d, z), r1)):
        ridge(p, corner, top, 0.0, 0.10)


def chimney(p, x, y, z0, z1, mat, w=0.62):
    """Xemeneia de poble: canó arrebossat, colarí i barret de teula."""
    p.append(box((w, w * 0.8, z1 - z0), (x, y, (z0 + z1) / 2), mat_name=mat, bevel=0.03, segs=1))
    p.append(box((w + 0.14, w * 0.8 + 0.14, 0.09), (x, y, z1 - 0.12), mat_name=mat, bevel=0.02, segs=1))
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.append(box((0.09, 0.09, 0.26), (x + sx * (w / 2 - 0.08), y + sy * (w * 0.4 - 0.08), z1 + 0.12), mat_name="MAT_RuinBrick", bevel=0.0))
    for s in (-1, 1):
        p.append(loft([[(x + s * (w / 2 + 0.12), yy, z1 + 0.22), (x, yy, z1 + 0.46), (x, yy, z1 + 0.40), (x + s * (w / 2 + 0.12), yy, z1 + 0.16)]
                       for yy in (y - w * 0.52, y + w * 0.52)], "Barret", TILE))
