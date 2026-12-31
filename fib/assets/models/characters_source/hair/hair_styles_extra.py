"""Pentinats afegits als 17 primers: rastes, trenes arrapades, melenes, clenxes
d'època, monyos i cabells curts nous. Mateixes eines i mateix atles."""
import math

from mathutils import Vector

import hair_styles as h
from groom import smooth

DOWN, BACK = h.DOWN, h.BACK


def _sides(az, el, low=24.0, high=40.0):
    """Cert a la part rapada: temples i clatell fins a l'alçada de la corona."""
    return el < low + (high - low) * smooth(30, 60, abs(az))


# --- Homes ------------------------------------------------------------------
def shaved(g):
    """Rapat al zero: només l'ombra del cabell i algun pèl."""
    h._buzz(g, length=0.0030, count=1100, dark=0.62)


def balding(g):
    """Entrades: corona pelada i ferradura de cabell curt."""
    keep = lambda a, e: e < 14 + 22 * smooth(75, 125, abs(a)) and abs(a) > 48
    def flow(p, az, el):
        return lambda q, t: DOWN + Vector((0, 0, -0.8))
    g.cap(dark=0.62, keep=keep)
    h._strands(g, 1500, lambda a, e: 0.020 + 0.010 * smooth(0, 25, e), flow, lambda a, e: 0.006, 0.011, 4, keep=keep,
               hug=0.45, lift=0.6, messy=0.12, flyaways=0.10)
    # Quatre pèls pentinats a sobre, que no enganyen ningú.
    for i in range(46):
        el = float(g.rng.uniform(46, 74))
        p, n = g.head.surface(float(g.rng.uniform(60, 95)), el)
        pts, outs = g.grow(p, n, 0.115, 9, lambda q, t: Vector((-1.0, 0.25 - 0.6 * t, -0.15)), lambda t: 0.0012, hug=0.9, lift=0.05)
        g.card(pts, outs, 0.010, 5, 0.9, root_dark=0.9)


def dreads(g):
    """Rastes: cordons gruixuts que cauen fins a les espatlles."""
    head, rng = g.head, g.rng
    head.cover_ears = True
    g.cap(dark=0.34)
    for az, el, p, n in g.roots(118, None, 1.0):
        radius = float(rng.uniform(0.0048, 0.0070))
        flow = h._fall(head, p, 0.0, 0.8, 0.35)
        layer = 0.006 + 0.016 * float(rng.random())
        jitter = Vector(rng.normal(0, 0.10, 3))
        length = float(rng.uniform(0.19, 0.27)) + 0.05 * smooth(20, 70, el)
        pts, outs = g.grow(p, n, length, 11, lambda q, t, f=flow, j=jitter: f(q, t).normalized() + j,
                           lambda t, r=layer: 0.004 + r * smooth(0, 0.3, t), lift=1.0, hug=0.15, face_open=0.068)
        if g.crosses_face(pts):
            continue
        lumps = float(rng.uniform(0, 6))
        g.tube(pts, lambda t, r=radius, k=lumps: r * (0.75 + 0.25 * smooth(0, 0.15, t)) * (1 + 0.12 * math.sin(t * 26 + k)) * (1.0 - 0.55 * smooth(0.86, 1.0, t)),
               column=int(rng.integers(0, 2)), sides=5, dark=0.62 + 0.38 * layer / 0.022, turns=11.0)


def cornrows(g):
    """Trenes arrapades al crani, del front al clatell."""
    head = g.head
    g.cap(dark=0.42)
    for row in range(-5, 6):
        x = row * 0.0128
        path = []
        for i in range(34):
            # Meridià que passa pel front, el cim i el clatell, desplaçat de costat.
            a = math.radians(56 + i * 172.0 / 33)
            d = Vector((x / 0.075, math.sin(a), math.cos(a) * 1.15)).normalized()
            az, el = math.degrees(math.atan2(d.x, d.z)), math.degrees(math.asin(d.y))
            if head.inside_hairline(az, el) < 0.5:
                continue
            p, n = head.surface(az, el)
            if p is not None:
                path.append(p + n * 0.0022)
        if len(path) < 8:
            continue
        last = path[-1]
        for k in range(9):
            last = head.push(last + Vector((0, -0.0075, -0.0012)), 0.007)[0]
            path.append(last)
        h._braid(g, path, 0.0042, 0.0036, 13.0)
    h._hairline_fringe(g, lambda p, a, e: (lambda q, t: BACK), length=0.010, count=110)


def mullet(g):
    def flow(p, az, el):
        back = smooth(95, 140, abs(az))
        front = smooth(70, 20, abs(az)) * smooth(20, 45, el)
        return lambda q, t: DOWN * (0.7 + 0.5 * back) + Vector((0.5 * h._side(p.x) * front, 0.6 * front * (1 - t), -0.75 + 0.6 * back))
    g.cap()
    length = lambda a, e: 0.022 + 0.035 * smooth(16, 50, e) + 0.150 * smooth(100, 150, abs(a)) * smooth(60, 25, e)
    h._strands(g, 1050, length, flow, lambda a, e: 0.004 + 0.012 * smooth(10, 50, e), 0.014, 9, wave=(0.0040, 11.0),
               hug=0.35, lift=0.5, messy=0.10, flyaways=0.08)
    h._hairline_fringe(g, flow)


def curtains(g):
    """Cortina: clenxa al mig i flocs fins a la galta."""
    head = g.head
    def flow(p, az, el):
        s = h._side(p.x)
        front = smooth(85, 35, abs(az))
        return lambda q, t: DOWN * (0.35 + 0.9 * t) + Vector((s * (1.1 - 0.9 * t) * (0.4 + 0.6 * front), 0.35 * (1 - t), 0.35 * front - 0.35))
    g.cap()
    h._strands(g, 950, lambda a, e: 0.026 + 0.078 * smooth(18, 52, e) * smooth(170, 90, abs(a)) + 0.03 * smooth(20, 60, e), flow,
               lambda a, e: 0.004 + 0.014 * smooth(18, 55, e), 0.015, 9, wave=(0.0030, 9.0), hug=0.35, lift=0.55,
               messy=0.06, face_open=0.052, stop=lambda p: p.y < head.top - 0.150)
    h._hairline_fringe(g, h._swept_edge(0.0))


def slick_part(g):
    """Clenxa de brillantina: pla, enganxat i cap al costat, com als cartells d'abans."""
    part = 0.036
    def flow(p, az, el):
        s = h._side(p.x - part)
        top = smooth(20, 45, el)
        return lambda q, t: Vector((s * 1.1 * top, 0.12 * top * (1 - t) - 0.55 * (1 - top), -0.80))
    g.cap(dark=0.62)
    h._strands(g, 1050, lambda a, e: 0.030 + 0.070 * smooth(14, 45, e), flow, lambda a, e: 0.0022 + 0.0065 * smooth(20, 55, e),
               0.016, 8, hug=0.75, lift=0.18, messy=0.018, flyaways=0.02, taper=0.85, root_dark=0.62)
    h._hairline_fringe(g, flow, length=0.020)


def curly_top(g):
    """Rissos a dalt i costats degradats."""
    rng = g.rng
    h._buzz(g, length=0.006, count=600)
    keep = lambda a, e: not _sides(a, e, 22, 42)
    for az, el, p, n in g.roots(1050, keep, 0.0):
        level = float(rng.random()) ** 0.6
        size = 0.006 + 0.020 * level
        radial = (n + Vector(rng.normal(0, 0.45, 3))).normalized()
        side = radial.orthogonal().normalized()
        other = radial.cross(side)
        turn, spin = float(rng.uniform(0, 6.28)), float(rng.choice([-1, 1]))
        start = p + radial * size * 0.35
        pts, outs = [], []
        for k in range(7):
            t = k / 6
            a = turn + spin * t * 4.4
            pts.append(start + radial * (size * t) + (side * math.cos(a) + other * math.sin(a)) * (0.0062 * (0.4 + 0.6 * t)))
            outs.append((n * 0.7 + side * math.cos(a) * 0.5 + other * math.sin(a) * 0.5).normalized())
        g.card(pts, outs, 0.0085, int(rng.choice([1, 2, 3])), 0.25 + 0.75 * level, root_dark=0.45, taper=0.8)


def man_bun(g):
    target, axis = h._anchor(g, 52.0)
    h._pulled(g, target, lambda a, e: 0.004 + 0.006 * smooth(0, 50, e))
    h._tie(g, target + axis * 0.004, axis, 0.011)
    h._bun(g, target + axis * 0.018, axis, 0.024, 0.85, 120)
    _loose(g, target, 26, 0.055)


def rough_long(g):
    """Melena d'home: fins a les espatlles, bruta i despentinada."""
    head = g.head
    head.cover_ears = True
    def flow(p, az, el):
        return h._fall(head, p, 0.018, 0.85, 0.28)
    g.cap()
    h._strands(g, 620, lambda a, e: 0.245 + 0.05 * smooth(-20, 60, e), flow, lambda a, e: 0.007 + 0.014 * smooth(-10, 40, e),
               0.020, 14, wave=(0.0080, 6.5), hug=0.24, lift=0.35, face_open=0.066, messy=0.13, taper=0.55, flyaways=0.10,
               root_dark=0.60)
    h._hairline_fringe(g, h._swept_edge(0.018), count=150)


# --- Dones ------------------------------------------------------------------
def _loose(g, center, count, length):
    """Flocs que s'escapen d'un recollit."""
    for _ in range(count):
        d = Vector(g.rng.normal(0, 1, 3)).normalized()
        d.z = -abs(d.z)
        pts, outs = g.grow(center + d * 0.012, d, length * float(g.rng.uniform(0.5, 1.2)), 6,
                           lambda q, t, v=d: v * (1 - t) + DOWN * (0.3 + t), lambda t: 0.004, lift=0.8)
        g.card(pts, outs, 0.010, int(g.rng.choice([4, 5])), 0.9, root_dark=0.8, taper=0.5)


def pixie(g):
    part = 0.036
    def flow(p, az, el):
        s = h._side(p.x - part)
        front = smooth(95, 40, abs(az)) * smooth(18, 42, el)
        return lambda q, t: DOWN * (0.55 + 0.4 * t) + Vector((s * (0.25 + 1.0 * front), 0.35 * front * (1 - t), 0.45 * front - 0.40))
    g.cap()
    h._strands(g, 1050, lambda a, e: 0.024 + 0.052 * smooth(16, 52, e), flow, lambda a, e: 0.0035 + 0.0125 * smooth(14, 55, e),
               0.013, 7, hug=0.45, lift=0.45, messy=0.08, taper=0.5, flyaways=0.07,
               stop=lambda p: p.z > 0.09 and p.y < g.head.top - 0.078)
    h._hairline_fringe(g, h._swept_edge(part))


def side_shave(g):
    """Un costat rapat i l'altre fins a l'espatlla."""
    head = g.head
    shaved_side = lambda a, e: a > 28 and e < 44
    h._buzz(g, length=0.006, count=800, keep=lambda a, e: a > 20 and e < 52)
    long = lambda a, e: not shaved_side(a, e)
    g.cap(keep=lambda a, e: not (a > 26 and e < 46))
    def flow(p, az, el):
        base = h._fall(head, p, 0.034, 1.0, 0.18)
        top = smooth(20, 50, el)
        return lambda q, t: base(q, t) + Vector((-1.2 * top * (1 - t), 0.25 * top * (1 - t), 0.0))
    head.cover_ears = False
    h._strands(g, 820, lambda a, e: 0.24 + 0.05 * smooth(0, 60, e), flow, lambda a, e: 0.006 + 0.013 * smooth(0, 45, e), 0.021, 14,
               keep=long, wave=(0.0060, 7.0), hug=0.26, lift=0.35, face_open=0.064, messy=0.05, root_dark=0.62,
               stop=lambda p: p.x > 0.055 and p.y < head.top - 0.075)
    h._hairline_fringe(g, h._swept_edge(0.034), count=140)


def twin_braids(g):
    """Dues trenes que cauen per davant de les espatlles."""
    head = g.head
    ends = {s: Vector((s * 0.070, head.top - 0.165, 0.000)) for s in (-1, 1)}
    def flow(p, az, el):
        goal = ends[1 if p.x >= 0 else -1]
        return lambda q, t: goal - q if q.y < head.top - 0.10 or q.z < 0.02 else Vector((goal.x * 6 - q.x * 3, -0.35, -1.0))
    g.cap(dark=0.72)
    near = lambda p: min((p - e).length for e in ends.values()) < 0.018
    rise = lambda a, e: 0.0010 + 0.0055 * smooth(2.0, 26.0, head.inside_hairline(a, e))
    h._strands(g, 760, lambda a, e: 0.24, flow, rise, 0.015, 15, edge=(1, 2, 3), margin=-0.5, hug=0.55, lift=0.05, stop=near,
               messy=0.02, taper=0.62, stiffness=0.7, flyaways=0.03, root_dark=0.75)
    for s, start in ends.items():
        path, p = [], start.copy()
        for i in range(52):
            path.append(p.copy())
            pull = Vector((-s * 0.0006, -0.0046, 0.0024 * smooth(4, 26, i)))
            p = head.push(p + pull, 0.014 + 0.012 * smooth(6, 22, i))[0]
        h._braid(g, path, 0.0100, 0.0080, 4.6)
        h._tie(g, path[-1], DOWN, 0.0045)
        for _ in range(16):
            v = Vector((g.rng.normal(0, 0.10), -1, g.rng.normal(0, 0.10)))
            pts, outs = g.grow(path[-1], Vector((0, 0, 1)), 0.034, 4, lambda q, t, v=v: v, lambda t: 0.012, lift=0.1)
            g.card(pts, outs, 0.010, 2, float(g.rng.random()), root_dark=0.8, taper=0.5)
    h._hairline_fringe(g, h._swept_edge(0.0), length=0.022, count=130)


def space_buns(g):
    """Dos monyos a dalt."""
    head = g.head
    knots = {}
    for s in (-1, 1):
        p, n = head.surface(s * 128.0, 50.0)
        knots[s] = (p + n * 0.006, n)
    def flow(p, az, el):
        goal = knots[1 if p.x >= 0 else -1][0]
        return lambda q, t: goal - q
    g.cap(dark=0.78)
    near = lambda p: min((p - k[0]).length for k in knots.values()) < 0.016
    rise = lambda a, e: 0.0008 + 0.0045 * smooth(2.0, 26.0, head.inside_hairline(a, e))
    h._strands(g, 760, lambda a, e: 0.20, flow, rise, 0.015, 13, edge=(1, 2, 3), margin=-0.5, hug=0.60, lift=0.05, stop=near,
               messy=0.02, taper=0.62, stiffness=0.7, flyaways=0.03, root_dark=0.78)
    for p, n in knots.values():
        h._bun(g, p + n * 0.012, n, 0.028, 0.85, 95)
        _loose(g, p + n * 0.012, 10, 0.045)
    h._hairline_fringe(g, flow, length=0.024, count=130)


def curly_long(g):
    """Cabell rissat amb molt volum fins a l'espatlla."""
    head = g.head
    head.cover_ears = True
    def flow(p, az, el):
        base = h._fall(head, p, 0.020, 1.3, 0.22)
        return lambda q, t: base(q, t) + Vector((h._side(p.x) * 0.35, 0.0, 0.0))
    g.cap(dark=0.40)
    h._strands(g, 640, lambda a, e: 0.215 + 0.05 * smooth(-20, 60, e), flow, lambda a, e: 0.014 + 0.026 * smooth(-20, 45, e), 0.018, 24,
               wave=(0.0105, 27.0), hug=0.10, lift=0.9, face_open=0.078, messy=0.10, taper=0.8, flyaways=0.12, root_dark=0.50)
    h._hairline_fringe(g, h._swept_edge(0.020), count=150)


def deco_wave(g):
    """Ondes a l'aigua dels anys vint: arran del cap i en franges."""
    head, part = g.head, 0.032
    head.cover_ears = True
    def flow(p, az, el):
        base = h._fall(head, p, part, 1.0, 0.10)
        def bent(q, t):
            v = base(q, t)
            if q.y < head.top - 0.150:
                v = v + Vector((-q.x, 0, 0.03 - q.z)).normalized() * 1.4
            return v
        return bent
    g.cap(dark=0.62)
    h._strands(g, 820, lambda a, e: 0.29, flow, lambda a, e: 0.0045 + 0.0060 * smooth(-10, 40, e), 0.016, 26, wave=(0.0085, 27.0), bands=True, hug=0.55, lift=0.15,
               stiffness=0.5, face_open=0.056, messy=0.018, taper=0.92, root_dark=0.72, flyaways=0.015,
               stop=lambda p: p.y < head.top - 0.182)
    h._hairline_fringe(g, h._swept_edge(part), count=150)


def messy_bun(g):
    target, axis = h._anchor(g, 60.0)
    h._pulled(g, target, lambda a, e: 0.007 + 0.010 * smooth(0, 45, e), count=620)
    h._bun(g, target + axis * 0.020, axis, 0.036, 0.85, 150)
    _loose(g, target + axis * 0.02, 46, 0.075)
    # Flocs a les temples.
    for s in (-1, 1):
        for _ in range(12):
            p, n = g.head.surface(s * float(g.rng.uniform(56, 66)), float(g.rng.uniform(22, 32)))
            pts, outs = g.grow(p, n, 0.13 * float(g.rng.uniform(0.7, 1.1)), 9,
                               lambda q, t, s=s: DOWN + Vector((s * 0.45 * (1 - t), 0, -0.05)), lambda t: 0.005, lift=0.6, face_open=0.066)
            pts = h._wave(pts, outs, 0.005, 12.0, float(g.rng.uniform(0, 1)))
            g.card(pts, outs, 0.008, 4, 0.95, root_dark=0.8, taper=0.5)


STYLES = [
    ("HairShaved", shaved), ("HairBalding", balding), ("HairDreads", dreads), ("HairCornrows", cornrows),
    ("HairMullet", mullet), ("HairCurtains", curtains), ("HairSlickPart", slick_part), ("HairCurlyTop", curly_top),
    ("HairManBun", man_bun), ("HairRoughLong", rough_long),
    ("HairPixie", pixie), ("HairSideShave", side_shave), ("HairTwinBraids", twin_braids), ("HairSpaceBuns", space_buns),
    ("HairCurlyLong", curly_long), ("HairDecoWave", deco_wave), ("HairMessyBun", messy_bun),
]
