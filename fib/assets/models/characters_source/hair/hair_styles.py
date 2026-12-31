"""Els 17 primers pentinats del joc (la resta, a `hair_styles_extra.py`), descrits com a pintes, llargades i gruixos.

L'ordre i els noms són els de `CharacterStyleLibrary.HAIR_NODE_NAMES`.
"""
import math

from mathutils import Vector

from groom import Groom, smooth

DOWN = Vector((0.0, -1.0, 0.0))
BACK = Vector((0.0, -0.25, -1.0))


def _side(x):
    return 1.0 if x >= 0 else -1.0


def _fall(head, root, part, spread=1.0, back=0.0):
    """Cau des de la clenxa `part` cap al costat que toca."""
    s = _side(root.x - part)
    # Al clatell la clenxa es tanca: si no, hi queda un forat fosc.
    spread *= 0.12 + 0.88 * smooth(-0.015, 0.045, root.z)

    def flow(p, _t):
        up = smooth(-0.02, 0.07, p.y - head.center.y)
        return DOWN + Vector((s * spread * up, 0.0, -back * (0.4 + up)))
    return flow


def _toward(target):
    return lambda p, _t: target - p


def _wave(pts, outs, amp, freq, phase, start=0.15, level=None):
    """Ondulació lateral i cap enfora, en fase entre blens veïns. Amb `level`, la
    fase surt de l'alçada i tots els blens fan la mateixa franja."""
    n = len(pts)
    dist = 0.0
    res = []
    for i, p in enumerate(pts):
        if i:
            dist += (p - pts[i - 1]).length
        tan = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
        side = tan.cross(outs[i])
        k = smooth(start, start + 0.35, i / max(n - 1, 1)) * amp
        a = (dist if level is None else level - p.y) * freq * 2.0 * math.pi + phase
        res.append(p + side * (math.sin(a) * k) + outs[i] * ((math.cos(a) * 0.5 + 0.5) * k * 0.8))
    return res


def _strands(g, count, length, flow, thick, width, segs, *, keep=None, wave=None, hug=0.0, lift=0.35,
             stop=None, face_open=0.0, stiffness=0.55, messy=0.05, taper=0.7, end_gap=1.0, flyaways=0.05,
             margin=0.5, root_dark=0.55, edge=(3, 4), bands=False):
    """Pentina una zona del crani. `length`, `thick`: funcions de (az, el)."""
    rng = g.rng
    for az, el, p, n in g.roots(count, keep, margin):
        depth = float(rng.random()) ** 0.8
        full = thick(az, el) * (0.25 + 0.75 * depth)
        base_flow = flow(p, az, el)
        jitter = Vector(rng.normal(0.0, messy, 3))
        fly = rng.random() < flyaways

        def gap(t, full=full):
            rise = smooth(0.0, 0.35, t)
            return 0.0012 + full * rise * (1.0 + (end_gap - 1.0) * t)
        pts, outs = g.grow(p, n, length(az, el) * float(rng.uniform(0.86, 1.08)), segs,
                           lambda q, t, f=base_flow, j=jitter: f(q, t).normalized() + j, gap,
                           stiffness=stiffness, lift=lift, hug=hug, stop=stop, face_open=face_open)
        if face_open > 0.0 and g.crosses_face(pts):
            continue
        if wave:
            amp, freq = wave
            phase = 0.0 if bands else p.x * 38.0 + p.y * 22.0 + float(rng.normal(0.0, 0.38))
            pts = _wave(pts, outs, amp * float(rng.uniform(0.7, 1.2)), freq, phase, level=g.head.top if bands else None)
        column = 5 if fly else g.column(depth)
        wide = width * float(rng.uniform(0.75, 1.25))
        # A la vora els blens són prims i clars: cap arrel no dibuixa un esglaó.
        if g.head.inside_hairline(az, el) < 7.0 and not fly:
            column, wide = int(rng.choice(edge)), wide * 0.65
        g.card(pts, outs, wide, column, 1.0 if fly else depth,
               roll=float(rng.normal(0.0, 0.22)), taper=taper, root_dark=root_dark)


def _hairline_fringe(g, flow, length=0.016, count=230, thick=0.0015):
    """Pèls curts i clars a la vora: treuen l'efecte de casc."""
    head = g.head
    for az, el, p, n in g.roots(2600, lambda a, e: head.inside_hairline(a, e) < 4.5, -1.5):
        if g.rng.random() > count / 260.0:
            continue
        pts, outs = g.grow(p, n, length * float(g.rng.uniform(0.6, 1.4)), 3, flow(p, az, el),
                           lambda t: 0.0006 + thick * t, lift=0.15, hug=0.7)
        g.card(pts, outs, 0.009, int(g.rng.choice([3, 4, 5])), 0.65, root_dark=0.75, taper=0.9,
               v_range=(0.0 if length > 0.012 else 0.62, 1.0))   # Curts: només la punta del ble.


def _buzz(g, keep=None, length=0.007, count=700, dark=0.72):
    """Rapat a màquina: casquet dens i una pelussa de pèls solts a sobre."""
    g.cap(dark=dark, keep=keep)
    for az, el, p, n in g.roots(count, keep, -1.0):
        comb = DOWN + Vector((float(g.rng.normal(0, 0.35)), 0, 0.35 + float(g.rng.normal(0, 0.25))))
        pts, outs = g.grow(p, n, length * float(g.rng.uniform(0.7, 1.4)), 2, lambda q, t, c=comb: c,
                           lambda t: 0.0006 + 0.0016 * t, lift=0.5)
        g.card(pts, outs, 0.007, int(g.rng.choice([4, 5])), 0.38, root_dark=1.0, taper=1.0, soft=0.0, curve=0.1,
               roll=float(g.rng.normal(0, 0.4)), v_range=(0.55, 0.98))


def _swept_edge(part):
    """Els pèls curts del front segueixen la clenxa, no cauen sobre la cara."""
    def flow(p, _az, _el):
        s = _side(p.x - part)
        return lambda q, t: Vector((s * 0.9, 0.35, -0.75))
    return flow


# --- Curts ----------------------------------------------------------------
def short(g):
    part = 0.034
    def flow(p, az, el):
        s = _side(p.x - part)
        top = smooth(24, 48, el) * smooth(150, 90, abs(az))
        return lambda q, t: DOWN * (1.0 - 0.75 * top) + Vector((s * 1.0 * top, 0.55 * top * (1 - t), -0.55 - 0.25 * top))
    g.cap()
    _strands(g, 1050, lambda a, e: 0.018 + 0.046 * smooth(16, 50, e), flow,
             lambda a, e: 0.0035 + 0.0125 * smooth(20, 55, e), 0.013, 5, hug=0.45, lift=0.55, messy=0.07)
    _hairline_fringe(g, flow)


def short_wavy(g):
    def flow(p, az, el):
        front = smooth(100, 30, abs(az))
        return lambda q, t: DOWN + Vector((-0.35 * smooth(20, 60, el), 0, 0.9 * front - 0.35))
    g.cap()
    _strands(g, 1050, lambda a, e: 0.024 + 0.036 * smooth(14, 50, e), flow,
             lambda a, e: 0.005 + 0.013 * smooth(14, 55, e), 0.012, 6, wave=(0.0045, 20.0), hug=0.35,
             lift=0.8, messy=0.22, flyaways=0.09)
    _hairline_fringe(g, flow)


def military(g):
    _buzz(g, length=0.008, count=900)
    _hairline_fringe(g, lambda p, a, e: (lambda q, t: DOWN + Vector((0, 0, 0.3))), length=0.007, count=110)


def swept(g):
    def flow(p, az, el):
        lift = smooth(20, 50, el) * smooth(80, 20, abs(az))
        return lambda q, t: BACK + Vector((0.05 * _side(p.x), 0.9 * lift * (1 - t), 0)) + DOWN * 0.35 * (1 - smooth(10, 40, el))
    g.cap()
    _strands(g, 1050, lambda a, e: 0.026 + 0.058 * smooth(14, 48, e), flow,
             lambda a, e: 0.004 + 0.015 * smooth(16, 50, e), 0.014, 7, hug=0.45, lift=0.55, messy=0.06)
    _hairline_fringe(g, flow)


def crest(g):
    _buzz(g, length=0.006)
    head = g.head
    def ridge(az, el):
        p = head.surface(az, el)[0]
        return p is not None and abs(p.x) < 0.030 and p.y > head.top - 0.075
    def flow(p, az, el):
        fan = Vector((p.x * 9.0, 0.0, (p.z - 0.045) * 2.0 - 0.25))
        return lambda q, t: Vector((0, 1.0, 0)) + fan * (0.4 + t)
    _strands(g, 1500, lambda a, e: 0.036 + 0.026 * smooth(0.03, 0.0, abs(abs(a) - 90) / 1000), flow,
             lambda a, e: 0.001, 0.012, 5, keep=ridge, lift=1.6, messy=0.12, taper=0.45, stiffness=0.35)


def undercut(g):
    high = lambda az, el: el > 26 + 18 * smooth(28, 58, abs(az))
    _buzz(g, length=0.007)
    def flow(p, az, el):
        return lambda q, t: Vector((-0.95, 0.75 * (1 - t) ** 2 - 0.55 * t, -0.55))
    _strands(g, 1500, lambda a, e: 0.075 + 0.045 * smooth(35, 70, e), flow,
             lambda a, e: 0.008 + 0.012 * smooth(35, 60, e), 0.015, 8, keep=high, hug=0.30, lift=0.6, messy=0.06,
             stop=lambda p: p.y < g.head.top - 0.085)


def afro(g):
    rng = g.rng
    size = 0.044 if g.head.gender == "female" else 0.034
    g.cap(dark=0.30)
    # Les closques aguanten el volum quan el LOD treu blens de lluny.
    for shell in (0.34, 0.62):
        g.cap(offset=size * shell, dark=0.24 + shell * 0.25, margin=1.5 + 9.0 * shell)
    for az, el, p, n in g.roots(1500, None, 0.0):
        edge = smooth(0.0, 15.0, g.head.inside_hairline(az, el))
        radial = (p - g.head.center + Vector((0, 0.01, 0))).normalized()
        for _ in range(2):
            level = float(rng.random()) ** 0.55
            out = (radial + n * 0.4 + Vector(rng.normal(0, 0.30, 3))).normalized()
            start = p + radial * (size * edge * 0.85 * level)
            span = 0.020 * (0.55 + 0.45 * edge)
            pts = [start, start + out * span]
            g.card(pts, [radial.copy(), radial.copy()], 0.021, 6 if level < 0.8 else int(rng.choice([6, 7])),
                   0.25 + 0.75 * level, roll=float(rng.uniform(0, 3.14)), root_dark=0.72, taper=1.0, soft=0.15)


# --- Mitjans --------------------------------------------------------------
def _bob(g, part, cut, thick, *, width=0.018, wave=None, curl=0.0, fringe=None, face_open=0.060, count=700,
         back=0.10, segs=10, messy=0.035):
    head = g.head
    def flow(p, az, el):
        base = _fall(head, p, part, 0.9, back)
        if fringe and fringe(p, az, el):
            return lambda q, t: DOWN * (0.15 + t) + Vector((p.x * 3.0, 0, 1.0 - t))
        def bent(q, t):
            v = base(q, t)
            if curl and q.y < cut + 0.045:
                v = v + Vector((-q.x, 0, 0.03 - q.z)).normalized() * curl
            return v
        return bent
    jag = lambda p: p.y < cut + 0.006 * math.sin(p.x * 260.0 + p.z * 190.0)
    brow = head.top - 0.088
    head.cover_ears = True
    def stop(p):
        if fringe and p.z > 0.095 and abs(p.x) < 0.068:
            return p.y < brow + 0.004 * math.sin(p.x * 300.0)
        return jag(p)
    g.cap()
    _strands(g, count, lambda a, e: 0.30, flow, thick, width, segs * 2, wave=wave, hug=0.28, lift=0.22, stop=stop,
             face_open=face_open if not fringe else 0.0, messy=messy, taper=0.92, root_dark=0.70)
    if not fringe:
        _hairline_fringe(g, _swept_edge(part), count=150)


def bob(g):
    _bob(g, 0.030, g.head.top - 0.205, lambda a, e: 0.006 + 0.010 * smooth(-10, 40, e), curl=0.55, back=0.16)


def bob_classic(g):
    _bob(g, -0.022, g.head.top - 0.185, lambda a, e: 0.008 + 0.014 * smooth(-20, 40, e), curl=1.1, back=0.22)


def wavy_bob(g):
    _bob(g, 0.026, g.head.top - 0.225, lambda a, e: 0.009 + 0.014 * smooth(-20, 40, e), wave=(0.0090, 11.5),
         width=0.017, back=0.14, messy=0.08)


def bangs_bob(g):
    _bob(g, 0.0, g.head.top - 0.235, lambda a, e: 0.006 + 0.008 * smooth(-10, 40, e), curl=0.25, back=-0.16,
         fringe=lambda p, az, el: abs(az) < 64 and p.z > 0.050 and el < 72, count=760)


# --- Llargs ---------------------------------------------------------------
def _long(g, part, length, thick, wave, count, face_open, back):
    def flow(p, az, el):
        return _fall(g.head, p, part, 0.9, back)
    g.head.cover_ears = True
    g.cap()
    _strands(g, count, lambda a, e: length * (0.80 + 0.20 * smooth(-30, 60, e)), flow, thick, 0.023, 18, wave=wave,
             hug=0.28, lift=0.22, stiffness=0.65, face_open=face_open, messy=0.035, taper=0.75, root_dark=0.70)
    _hairline_fringe(g, _swept_edge(part), count=150)


def long_straight(g):
    _long(g, 0.0, 0.43, lambda a, e: 0.005 + 0.009 * smooth(-10, 40, e), (0.0035, 6.0), 540, 0.064, 0.16)


def long_wavy(g):
    _long(g, 0.024, 0.40, lambda a, e: 0.008 + 0.014 * smooth(-10, 40, e), (0.0125, 7.5), 560, 0.066, 0.14)


# --- Recollits --------------------------------------------------------------
def _pulled(g, target, thick, count=700):
    """Tot el cabell estirat cap a `target`, per damunt de les orelles."""
    ear = g.head.top - 0.090
    def flow(p, az, el):
        if p.z > 0.02 and p.y > ear and target.y < ear:
            return lambda q, t: Vector((0, -0.10, -1.0)) if q.z > -0.005 else target - q
        return _toward(target)
    near = lambda p: (p - target).length < 0.016
    g.cap(dark=0.80)
    # A tocar de la vora va ben arran i agafa gruix cap enrere.
    rise = lambda a, e: 0.0008 + thick(a, e) * smooth(2.0, 26.0, g.head.inside_hairline(a, e))
    _strands(g, count, lambda a, e: 0.23, flow, rise, 0.015, 14, edge=(1, 2, 3), margin=-0.5, hug=0.60, lift=0.05, stop=near, messy=0.02, taper=0.62,
             stiffness=0.7, flyaways=0.03, root_dark=0.78)
    _hairline_fringe(g, flow, length=0.024, count=130)


def _anchor(g, elevation, gap=0.006):
    """Punt del darrere del crani on es lliga un recollit, i cap on mira."""
    p, n = g.head.surface(180.0, elevation)
    n = Vector((0.0, n.y, n.z)).normalized()
    return Vector((0.0, p.y, p.z)) + n * gap, n


def _tie(g, center, axis, radius):
    a = axis.orthogonal().normalized()
    b = axis.cross(a)
    ring = [center + (a * math.cos(t) + b * math.sin(t)) * radius for t in [2 * math.pi * i / 14 for i in range(15)]]
    g.tube(ring, lambda t: 0.0045, dark=0.35, sides=6)


def ponytail(g):
    target, axis = _anchor(g, 32.0)
    _pulled(g, target, lambda a, e: 0.003 + 0.004 * smooth(0, 50, e))
    _tie(g, target + axis * 0.005, axis, 0.012)
    for i in range(190):
        r = g.rng
        depth = float(r.random()) ** 0.7
        off = Vector((r.normal(0, 0.006), r.normal(0, 0.006), 0))
        start = target + off + axis * 0.002
        spread = Vector((off.x * 9.0, 0, -0.10 + off.y * 7.0))
        pts, outs = g.grow(start, Vector((off.x * 50, 0.35, -1)).normalized(), 0.25 * float(r.uniform(0.75, 1.05)), 12,
                           lambda p, t, s=spread: DOWN + s * (1 - t) + Vector((0, 0.7 * (1 - t) ** 3, -0.9 * (1 - t) ** 3)),
                           lambda t: 0.004 + 0.010 * depth, stiffness=0.40, lift=1.0)
        # La cua és un volum rodó: les normals surten del seu eix.
        outs = [Vector((p.x * 14.0, 0.15, -0.35 + off.y * 60.0)).normalized() for p in pts]
        pts = _wave(pts, outs, 0.004, 7.0, float(r.uniform(0, 1.5)))
        g.card(pts, outs, 0.018, g.column(depth), depth, roll=float(r.normal(0, 0.5)), root_dark=0.7, taper=0.6)


def _braid(g, path, radius, strand, turns):
    """Trena de tres caps al llarg d'un camí."""
    n = len(path)
    for k in range(3):
        line = []
        for i, p in enumerate(path):
            t = i / (n - 1)
            tan = (path[min(i + 1, n - 1)] - path[max(i - 1, 0)]).normalized()
            out = g.head.push(p, 0.0)[1]
            out = (out - tan * out.dot(tan)).normalized()
            side = tan.cross(out)
            a = t * turns * 2 * math.pi + k * 2 * math.pi / 3
            shrink = 1.0 - 0.45 * t
            line.append(p + side * (math.sin(a) * radius * shrink) + out * (math.sin(2 * a) * radius * 0.45 * shrink))
        g.tube(line, lambda t: strand * (1.0 - 0.45 * t), column=k % 2, sides=7, dark=0.95, turns=9.0)
        # Pèls que s'escapen de la trena.
        for i in range(0, n - 5, 3):
            if g.rng.random() < 0.5:
                outs = [g.head.push(q, 0.0)[1] for q in line[i:i + 5]]
                pts = [q + o * strand * (0.8 + 0.12 * j) for j, (q, o) in enumerate(zip(line[i:i + 5], outs))]
                g.card(pts, outs, 0.010, 5, 1.0, roll=float(g.rng.normal(0, 0.6)), root_dark=0.8)


def braid(g):
    head = g.head
    target = Vector((0.0, head.top - 0.155, -0.040))
    _pulled(g, target, lambda a, e: 0.004 + 0.007 * smooth(-10, 50, e))
    path, p = [], target + Vector((0, 0.010, -0.006))
    for i in range(64):
        path.append(p.copy())
        p = head.push(p + Vector((0, -0.0044, -0.0006 if i < 8 else 0.0)), 0.016 + 0.010 * smooth(10, 25, i))[0]
        p.x = 0.0
    _braid(g, path, 0.0125, 0.0098, 5.0)
    _tie(g, path[-1], DOWN, 0.005)
    for i in range(26):
        r = g.rng
        s = Vector((r.normal(0, 0.10), -1, r.normal(0, 0.08)))
        pts, outs = g.grow(path[-1], Vector((0, 0, -1)), 0.040, 4, lambda q, t, s=s: s, lambda t: 0.010, lift=0.1)
        g.card(pts, outs, 0.012, 2, float(r.random()), root_dark=0.8, taper=0.5)


def _bun(g, center, axis, radius, flat, wraps):
    """Monyo: blens que donen voltes sobre un el·lipsoide."""
    a = axis.orthogonal().normalized()
    b = axis.cross(a)
    rng = g.rng
    for i in range(wraps):
        depth = i / wraps
        lat = float(rng.uniform(-0.85, 1.25))
        phase = float(rng.uniform(0, 6.28))
        arc = float(rng.uniform(1.6, 3.2))
        rise = float(rng.uniform(0.15, 0.55))
        size = radius * (0.80 + 0.22 * depth)
        pts, outs = [], []
        for k in range(10):
            t = k / 9
            th = phase + arc * t
            la = min(lat + rise * math.sin(t * math.pi), 1.45)
            d = (a * math.cos(th) + b * math.sin(th)) * math.cos(la) + axis * math.sin(la)
            pts.append(center + (a * d.dot(a) + b * d.dot(b)) * size + axis * d.dot(axis) * size * flat)
            outs.append(d)
        g.card(pts, outs, 0.017, 5 if rng.random() < 0.05 else int(rng.integers(0, 3)), 0.35 + 0.65 * depth,
               roll=float(rng.normal(0, 0.25)), root_dark=0.75, taper=0.8)
    # Nucli fosc perquè no s'hi vegi a través.
    core = [center + axis * (radius * flat * 0.80 * (t / 6 * 2 - 1)) for t in range(7)]
    g.tube(core, lambda t: max(0.001, radius * 0.84 * math.sqrt(max(0.0, 1 - (2 * t - 1) ** 2))), dark=0.35, sides=12)


def updo(g):
    target, axis = _anchor(g, 48.0)
    _pulled(g, target, lambda a, e: 0.006 + 0.013 * smooth(0, 45, e))
    _bun(g, target + axis * 0.016, axis, 0.040, 0.78, 230)


def braid_bun(g):
    target, axis = _anchor(g, 66.0)
    _pulled(g, target, lambda a, e: 0.003 + 0.003 * smooth(0, 50, e))
    center = target + axis * 0.009
    _bun(g, center, axis, 0.026, 0.9, 110)
    a = axis.orthogonal().normalized()
    b = axis.cross(a)
    ring = []
    for i in range(90):
        t = i / 89
        th = t * 2 * math.pi * 1.9
        r = 0.034 - 0.012 * t
        ring.append(center + (a * math.cos(th) + b * math.sin(th)) * r + axis * (-0.006 + 0.026 * t))
    _braid(g, ring, 0.0085, 0.0072, 11.0)


STYLES = [
    ("HairShort", short), ("HairShortAlt", short_wavy), ("HairMilitary", military), ("HairAfro", afro),
    ("HairLong", long_straight), ("HairBob", bob), ("HairBobSilver", bob_classic), ("HairPonytail", ponytail),
    ("HairBraid", braid), ("HairSwept", swept), ("HairCrest", crest), ("HairUndercut", undercut), ("HairUpdo", updo),
    ("HairWavyBob", wavy_bob), ("HairBangsBob", bangs_bob), ("HairBraidBun", braid_bun), ("HairHazel", long_wavy),
]
