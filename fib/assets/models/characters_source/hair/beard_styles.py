"""Les barbes del joc: on creixen, cap on es pentinen i com són de llargues.

L'ordre i els noms són els de `CharacterStyleLibrary.BEARD_NODE_NAMES`. Tot es
mesura en metres des del cim del cap (`d`), perquè la cara no té una altra
referència fixa.
"""
import math

import numpy as np
from mathutils import Vector

from groom import Groom, smooth
from hair_atlas import CAP_START

# Vora de dalt i de baix segons com d'endavant és el punt: patilla, galta,
# comissura i bigoti; coll, mandíbula i sota la barbeta.
TOP_LINE = ([0.045, 0.064, 0.078, 0.100, 0.125, 0.142, 0.156], [0.104, 0.112, 0.146, 0.164, 0.169, 0.164, 0.1575])
LOW_LINE = ([0.030, 0.050, 0.080, 0.110, 0.150], [0.176, 0.200, 0.226, 0.242, 0.250])
# Límit del darrere segons l'alçada: davant de l'orella i, a sota, la mandíbula.
BACK_LINE = ([0.150, 0.172], [0.052, 0.036])
# Boca: alçada del centre, mig ample i mig alt, llavis inclosos.
MOUTH = (0.1850, 0.0275, 0.0105)
SHELL_OFFSET = 0.0010
SHELL_MARGIN = 0.0015
SHELL_REPEAT = 24.0    # Repeticions de la textura per metre de pell.
EDGE_SCALE = 0.0055    # Distància (m) en què la vora passa de pèls solts a densa.


def inside_beard(head, p):
    """Metres cap endins de la zona de barba (negatiu = pell neta)."""
    x, d, z = abs(p.x), head.top - p.y, p.z
    m = min((d - float(np.interp(z, *TOP_LINE))) * 0.8, float(np.interp(z, *LOW_LINE)) - d, z - float(np.interp(d, *BACK_LINE)))
    if z > 0.11:
        high, wide, tall = MOUTH
        m = min(m, (math.hypot(x / wide, (d - high) / tall) - 1.0) * tall)
    return m + 0.0010 * math.sin(p.x * 410.0 + p.y * 230.0) + 0.0006 * math.sin(p.y * 900.0 + p.z * 700.0)


def _outside(head, p):
    """Cert si `p` es veu des de fora: la boca per dins i els plecs no fan barba."""
    out = Vector((p.x * 1.4, 0.0, p.z - 0.03)).normalized()
    if p.y < head.top - 0.205:
        out = (out + Vector((0.0, -1.2, 0.0))).normalized()
    hit = head.bvh.ray_cast(p + out * 0.06, -out)
    return hit[0] is not None and (hit[0] - p).length < 0.002


def _jaw(head):
    """Triangles de la meitat de baix de la cara."""
    v = head.verts[head.tris]
    return head.tris[(v[:, :, 1].min(axis=1) > head.top - 0.27) & (v[:, :, 1].max(axis=1) < head.top - 0.10)
                     & (v[:, :, 2].min(axis=1) > 0.02)]


def _roots(g, count, margin, keep=None):
    """Punts repartits sobre la pell de la barba: (punt, normal)."""
    head, rng = g.head, g.rng
    v = head.verts[_jaw(head)]
    area = np.linalg.norm(np.cross(v[:, 1] - v[:, 0], v[:, 2] - v[:, 0]), axis=1)
    cum = np.cumsum(area / area.sum())
    out, tries = [], 0
    spacing = 0.60 * math.sqrt(0.030 / count)
    while len(out) < count and tries < count * 30:
        tries += 1
        a, b, c = v[min(int(np.searchsorted(cum, rng.random())), len(v) - 1)]
        r, s = math.sqrt(rng.random()), rng.random()
        p = Vector(a * (1 - r) + b * (r * (1 - s)) + c * (r * s))
        if inside_beard(head, p) < margin or (keep and not keep(p)) or not _outside(head, p):
            continue
        if any((p - q[0]).length < spacing for q in out[-60:]):
            continue
        out.append((p, head.bvh.find_nearest(p)[1]))
    return out


def _comb(head, p):
    """El bigoti s'obre cap als costats; la resta baixa cap a la barbeta."""
    d = head.top - p.y
    if d < MOUTH[0] and abs(p.x) < 0.040 and p.z > 0.12:
        side = 1.0 if p.x >= 0 else -1.0
        return Vector((side * (0.25 + 22.0 * abs(p.x)), -0.75, 0.0)), True
    return Vector((-p.x * 3.0, -1.0, 0.35)), False


def _grow(g, count, length, thick, width, segs, columns, *, messy=0.16, margin=0.0006, dark=0.75, moustache=1.0, keep=None, lip_max=0.013):
    head, rng = g.head, g.rng
    for p, n in _roots(g, count, margin, keep):
        comb, lip = _comb(head, p)
        depth = float(rng.random())
        inner = smooth(0.0, 0.012, inside_beard(head, p))
        long = length(head.top - p.y, p) * (0.45 + 0.55 * inner) * float(rng.uniform(0.75, 1.2))
        if lip:
            long = min(long, lip_max) * moustache
        if n.y < -0.55:
            # Sota la barbeta el pèl és curt i va endavant: només dona gruix.
            long = min(long, 0.011)
            comb = Vector((-p.x * 3.0, -0.6, 1.0))
        jitter = Vector(rng.normal(0.0, messy, 3))
        rise = thick * (0.35 + 0.65 * depth) * (0.35 + 0.65 * inner) * (0.55 if lip else 1.0)
        pts, outs = g.grow(p, n, long, segs, lambda q, t, c=comb, j=jitter: c.normalized() + j,
                           lambda t, r=rise: 0.0008 + r * smooth(0.0, 0.7, t), lift=0.35, shoulders=False)
        # Cap pèl no baixa per davant dels llavis.
        high, wide, tall = MOUTH
        if any(q.z > 0.12 and math.hypot(q.x / wide, (head.top - q.y - high) / tall) < 0.72 for q in pts):
            continue
        edge = inside_beard(head, p) < 0.004
        g.card(pts, outs, width * float(rng.uniform(0.75, 1.25)) * (0.7 if edge else 1.0),
               int(rng.choice([4, 5] if edge else columns)), 0.55 + 0.45 * depth, roll=float(rng.normal(0.0, 0.30)),
               root_dark=dark, taper=0.75, soft=0.35, curve=0.30)


def _shell(g, dark, density=1.0, keep=None):
    """La pell mateixa, repetida un pèl per sobre i pintada amb el casquet."""
    head = g.head
    tris = _jaw(head)
    normal = {}
    for tri in tris:
        a, b, c = (Vector(head.verts[i]) for i in tri)
        for i in tri:
            normal[i] = normal.get(i, Vector()) + (b - a).cross(c - a)
    for tri in tris:
        corners = [Vector(head.verts[i]) for i in tri]
        inner = [inside_beard(head, c) + SHELL_MARGIN for c in corners]
        if max(inner) <= 0.0 or (keep and not keep(sum(corners, Vector()) / 3.0)) or not _outside(head, sum(corners, Vector()) / 3.0):
            continue
        base = len(g.pos)
        for i, c, m in zip(tri, corners, inner):
            n = normal[i].normalized()
            p = c + n * SHELL_OFFSET
            g.pos.append(tuple(p))
            g.org.append(tuple(c))
            g.nrm.append(tuple(n))
            # Amplada desenrotllada: els brins fan la mateixa mida a tota la cara.
            u = math.atan2(c.x, max(c.z - 0.02, 0.01)) * 0.085 * SHELL_REPEAT
            g.uv.append((u, CAP_START + 0.225 * density * (1.0 - math.exp(-max(m, 0.0) / EDGE_SCALE))))
            g.col.append((dark, 0.5, 0.0, 1.0))
        g.idx += [base, base + 1, base + 2]


def scruffy(g):
    """Curta: ombra densa i pèls de mig centímetre."""
    _shell(g, 0.88, 0.24)
    _grow(g, 620, lambda d, p: 0.0070, 0.0020, 0.0070, 2, [4, 4, 5], messy=0.22, dark=0.95)


def full(g):
    """Plena: curta a la patilla, tres centímetres i mig a la barbeta."""
    def length(d, p):
        chin = smooth(0.060, 0.010, abs(p.x)) * smooth(0.198, 0.222, d)
        return 0.010 + 0.012 * smooth(0.150, 0.212, d) + 0.014 * chin
    _shell(g, 0.72)
    _grow(g, 420, length, 0.0045, 0.0125, 3, [1, 2, 3], messy=0.07, dark=0.80)
    _grow(g, 420, length, 0.0095, 0.0115, 3, [2, 3, 3, 4], messy=0.10, dark=0.88)


def _lip(head):
    """Zona del bigoti."""
    return lambda p: head.top - p.y < MOUTH[0] + 0.002 and abs(p.x) < 0.036 and p.z > 0.115


def _goatee(head):
    """Zona de la pera: mentó i la mosca de sota el llavi."""
    return lambda p: head.top - p.y > MOUTH[0] - 0.004 and abs(p.x) < 0.024 + 0.10 * max(head.top - p.y - 0.205, 0.0) and p.z > 0.085


def moustache(g):
    """Bigoti gros amb les puntes caigudes, i la resta afaitada."""
    head = g.head
    _shell(g, 0.62, 0.8, _lip(head))
    _grow(g, 330, lambda d, p: 0.024, 0.0060, 0.0085, 4, [1, 2, 3], messy=0.06, dark=0.75, keep=_lip(head), lip_max=0.024)
    _grow(g, 230, lambda d, p: 0.020, 0.0095, 0.0080, 4, [2, 3, 4], messy=0.09, dark=0.85, keep=_lip(head), lip_max=0.021)


def goatee(g):
    head = g.head
    lip, chin = _lip(head), _goatee(head)
    both = lambda p: lip(p) or chin(p)
    _shell(g, 0.70, 0.9, both)
    length = lambda d, p: 0.012 + 0.024 * smooth(0.196, 0.222, d) * smooth(0.030, 0.006, abs(p.x))
    _grow(g, 400, length, 0.0060, 0.0100, 4, [1, 2, 3], messy=0.07, dark=0.78, keep=both)
    _grow(g, 260, length, 0.0100, 0.0095, 4, [2, 3, 4], messy=0.10, dark=0.86, keep=both)


def long_beard(g):
    """Fins al pit, de qui fa anys que no troba cap barber."""
    def length(d, p):
        chin = smooth(0.070, 0.012, abs(p.x)) * smooth(0.185, 0.220, d)
        return 0.014 + 0.026 * smooth(0.150, 0.212, d) + 0.075 * chin
    _shell(g, 0.66)
    _grow(g, 440, length, 0.0080, 0.0150, 7, [0, 1, 2], messy=0.07, dark=0.66, moustache=1.3)
    _grow(g, 420, length, 0.0170, 0.0135, 7, [1, 2, 3, 4], messy=0.11, dark=0.82, moustache=1.3)


def mutton(g):
    """Patilles amples unides al bigoti, amb el mentó net."""
    head, lip = g.head, _lip(g.head)
    keep = lambda p: lip(p) or abs(p.x) > 0.034
    length = lambda d, p: 0.013 + 0.012 * smooth(0.140, 0.200, d)
    _shell(g, 0.70, 0.95, keep)
    _grow(g, 430, length, 0.0065, 0.0120, 3, [1, 2, 3], messy=0.09, dark=0.78, keep=keep)
    _grow(g, 330, length, 0.0115, 0.0110, 3, [2, 3, 4], messy=0.13, dark=0.86, keep=keep)


BEARDS = [("BeardScruffy", scruffy), ("BeardFull", full), ("BeardMoustache", moustache), ("BeardGoatee", goatee),
          ("BeardLong", long_beard), ("BeardMutton", mutton)]


def build(head, name):
    index = [n for n, _ in BEARDS].index(name)
    groom = Groom(head, 300 + index)
    head.cover_ears = False
    BEARDS[index][1](groom)
    return groom.arrays()
