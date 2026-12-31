"""Peces compartides del kit de Zaragoza, segona part: aigua i maquinària del riu, i gènere numerat (sacs, caixes, tauletes)."""
from zgz_parts import *  # noqa: F401,F403
from zgz_parts import CORNICE, STRING  # noqa: F401


# --- Aigua i maquinària del riu -------------------------------------------------------

RIVER = "MAT_KcGlassWaterShallow"                                    # aigua de riu, verda i fosca


def nappe(face, u, w, pts, mat=RIVER):
    """Làmina d'aigua que cau: `pts` = [(enfora, alçada, gruix)] seguint el corrent."""
    obj = add(loft([[place(face, u - w / 2, o, z), place(face, u + w / 2, o, z), place(face, u + w / 2, o, z - t), place(face, u - w / 2, o, z - t)] for o, z, t in pts], "Lamina", mat))
    L._shade(obj, 60.0)
    return obj


def gear(loc, axis, r, t, teeth=14, mat=GREEND, hub=STEEL):
    """Roda dentada amb botó central."""
    pts = []
    for i in range(teeth):
        for k, q in ((0.0, 0.84), (0.28, 0.84), (0.36, 1.0), (0.72, 1.0), (0.80, 0.84)):
            a = tau * (i + k) / teeth
            pts.append((r * q * cos(a), r * q * sin(a)))
    with group(loc, AXIS[axis]):
        add(loft([[(a, b, z) for a, b in pts] for z in (-t / 2, t / 2)], "Engranatge", mat))
        cyl(r * 0.28, t * 1.7, (0, 0, 0), hub, segs=10)


def rack(face, u, o, z0, z1, w=0.16, pitch=0.17, mat=GREEND, side=1):
    """Cremallera vertical: barra i dents cap al costat `side` de la façana."""
    f(face, u, o, (z0 + z1) / 2, w, 0.12, z1 - z0, mat, 0.0)
    n = int((z1 - z0) / pitch)
    many(face, [(u + side * (w / 2 + 0.03), o, z0 + pitch * (i + 0.5), 0.07, 0.10, pitch * 0.5) for i in range(n)], STEEL)


def level_rule(face, u, o, z0, z1, marks=True):
    """Regla de nivell esmaltada amb ratlles cada 25 cm i xifra a cada metre."""
    f(face, u, o - 0.026, (z0 + z1) / 2, 0.30, 0.10, z1 - z0, WHITE, 0.0)
    n = int((z1 - z0) / 0.25)
    many(face, [(u - (0.06 if i % 4 else 0.0), o + 0.026, z0 + 0.25 * i, 0.14 if i % 4 else 0.28, 0.014, 0.03) for i in range(1, n)], GREEND)
    if marks:
        for m in range(int(z0) + 1, int(z1) + 1):
            if m + 0.2 < z1:
                words(face, u + 0.05, o + 0.022, m + 0.05, str(m), 0.13, WATER, 0.012)


def bollard(x, y, z, s=1.0, mat=GREEND):
    """Noray de fosa per amarrar."""
    turn([(0, 0), (0.24 * s, 0), (0.24 * s, 0.05 * s), (0.14 * s, 0.10 * s), (0.12 * s, 0.34 * s), (0.22 * s, 0.40 * s), (0.22 * s, 0.48 * s), (0.10 * s, 0.54 * s), (0, 0.54 * s)], mat, (x, y, z), segs=12)


def quay_lamp(x, y, z, h=3.6, yaw=0.0):
    """Fanal de riba de la CdE: pal quadrat i pantalla recta de llum blanca."""
    with group((x, y, z), (0, 0, yaw)):
        box((0.34, 0.34, 0.16), (0, 0, 0.08), CON, 0.0)
        box((0.11, 0.11, h), (0, 0, h / 2), GREEN, 0.0)
        box((0.16, 0.95, 0.10), (0, -0.40, h + 0.02), GREEN, 0.0)
        box((0.10, 0.62, 0.03), (0, -0.50, h - 0.04), LAMP, 0.0)
    solid((0.25, 0.25, h), (x, y, z + h / 2))
    d = Vector((0.5 * sin(yaw), -0.5 * cos(yaw), 0))
    anchor("light", (x + d.x, y + d.y, z + h - 0.25))


def stair_run(axis, a0, a1, b0, b1, z0, z1, mat=CON, nose=None, solids=True):
    """Escala massissa: puja de `a0` (z0) a `a1` (z1) al llarg de l'eix; `b0`..`b1` és l'ample. Col·lisió a cada dos graons."""
    n = max(1, round(abs(z1 - z0) / 0.17))
    d, h = (a1 - a0) / n, (z1 - z0) / n
    for i in range(n):
        c, top = a0 + d * (i + 0.5), z0 + h * (i + 1)
        size, loc = (abs(d) + 0.01, abs(b1 - b0), top), (c, (b0 + b1) / 2, top / 2)
        if axis == "y":
            size, loc = (size[1], size[0], size[2]), (loc[1], loc[0], loc[2])
        box(size, loc, mat, 0.0)
        if nose:
            e = c - d * 0.36
            s2, l2 = (abs(d) * 0.24, abs(b1 - b0) - 0.04, 0.02), (e, (b0 + b1) / 2, top + 0.004)
            if axis == "y":
                s2, l2 = (s2[1], s2[0], s2[2]), (l2[1], l2[0], l2[2])
            box(s2, l2, nose, 0.0)
        if solids and i % 2:
            solid((size[0] * (2 if axis == "x" else 1), size[1] * (2 if axis == "y" else 1), top - h * 0.5), (loc[0] - (d / 2 if axis == "x" else 0), loc[1] - (d / 2 if axis == "y" else 0), (top - h * 0.5) / 2))
    if solids and n % 2:
        solid(size, loc)
    return n


# --- Gènere i mobles d'ús comú ---------------------------------------------------------

def bag(x, y, z, yaw=0.0, mat="MAT_KcSandbag", s=1.0):
    """Sac de ració ple i ajagut: 0,62 × 0,38 × 0,18 m."""
    rows = []
    for u, k in ((-0.31, 0.62), (-0.20, 1.0), (0.20, 1.0), (0.31, 0.62)):
        rows.append([(u * s, 0.19 * s * k * cos(tau * i / 6), 0.09 * s + 0.095 * s * k * sin(tau * i / 6)) for i in range(6)])
    with group((x, y, z), (0, 0, yaw)):
        L._shade(add(loft(rows, "Sac", mat)), 60.0)


def bags(x, y, z, cols, layers, yaw=0.0, mat="MAT_KcSandbag"):
    """Pila de sacs a trencajunt sobre palet, de 1,3 m de llarg."""
    with group((x, y, z), (0, 0, yaw)):
        many_top([(0, k * 0.5, 1.30, 0.12) for k in (-1, 0, 1)], 0.0, 0.10, TIMBER)
        many_top([(-0.54 + 0.27 * k, 0, 0.18, 1.12) for k in range(5)], 0.10, 0.03, WOOD)
        for k in range(layers):
            for i in range(cols):
                for s in (-1, 1):
                    bag(s * 0.32 + (0.03 if k % 2 else -0.03), -0.38 + 0.38 * i, 0.13 + 0.165 * k, 0.05 * s * (1 if (i + k) % 2 else -1), mat)


def ration_box(x, y, z, yaw=0.0, number="", mat=WOOD, w=0.60, d=0.40, h=0.34):
    """Caixa de racions amb llistons i número estergit."""
    with group((x, y, z), (0, 0, yaw)):
        box((w, d, h), (0, 0, h / 2), mat, 0)
        for face, o in (("s", d / 2), ("n", d / 2)):
            many(face, [(q * (w / 2 - 0.04), o + 0.008, h / 2, 0.07, 0.03, h) for q in (-1, 1)] + [(0, o + 0.006, q, w - 0.1, 0.02, 0.05) for q in (0.04, h - 0.04)], TIMBER)
        if number:
            words("s", 0, d / 2 + 0.002, h / 2 - 0.05, number, 0.11, GREEND, 0.006, 1)


def number_tag(face, u, o, z, number, h=0.22, board=GREEN, w=None):
    """Tauleta esmaltada amb un número gran."""
    w = w or 0.72 * h * max(1, len(number)) + 0.16
    f(face, u, o + 0.012, z, w, 0.03, h + 0.14, board, 0.0)
    words(face, u, o + 0.024, z - h / 2, number, h, WHITE, 0.012)


def roller(face, u, o, z0, w, h, up=0.0, mat=GREEN, number=None):
    """Persiana d'acer de lames en una malla; `up` diu quina part és recollida."""
    b = z0 + h * up
    n = max(2, round((h * (1 - up)) / 0.16))
    p = (h * (1 - up)) / n
    pts = []
    for i in range(n):
        pts += [(o, b + p * i), (o + 0.045, b + p * (i + 0.35)), (o + 0.045, b + p * (i + 0.75)), (o, b + p * (i + 0.98))]
    pts += [(o - 0.05, b + h * (1 - up)), (o - 0.05, b)]
    L._shade(add(loft([[place(face, u + s * w / 2, a, c) for a, c in pts] for s in (-1, 1)], "Persiana", mat)), 25.0)
    f(face, u, o + 0.02, b + 0.03, w, 0.09, 0.07, GREEND, 0.0)
    if number:
        words(face, u, o + 0.045, b + h * (1 - up) * 0.42, number, min(0.62, h * 0.24), WHITE, 0.012)
