"""Equipament dels cotxes de la reserva: fars, para-xocs, rodes, interior, baixos i desgast."""
import os
from math import cos, pi, radians, sin, tau

import bpy
from mathutils import Matrix, Vector, noise

import mansion_builder_lib as L
from furn_lib import P, add, ball, bar, box, cushion, cyl, group, merge, pipe, ring
from pilot_car import loft
from res_cotxes_lib import (AMBER, CHROME, DARK, GLASS, INK, IRON, LENS, PAINT, RUBBER, SEAT, STEEL, TAIL, WHITE, Shell, bead, boolean,
                            grow, prism, quarter, rounded, sweep, turn)


class Car(Shell):
    """Carrosseria amb tot el que s'hi munta."""

    # --- Equipament exterior ---
    def headlamp(self, x, z, r, out=0.02, mat=LENS, rim=CHROME, back=0.12, side="F"):
        y = self.on(side, x, z)[0].y
        s = 1 if side == "F" else -1
        loc, rot = (x, y + s * out, z), (-s * pi / 2, 0, 0)
        turn([(r * 0.35, -back), (r * 0.80, -back * 0.72), (r * 1.06, -back * 0.30), (r * 1.10, -0.010), (r * 0.9, -0.012)], self.paint, loc, rot, 20, 60)
        turn([(r * 0.95, -0.03), (r * 1.10, -0.018), (r * 1.14, -0.006), (r * 1.13, 0.006), (r * 1.06, 0.016), (r * 0.96, 0.012), (r * 0.93, 0.0)], rim, loc, rot, 22)
        turn([(0, -0.03), (r * 0.95, -0.03), (r * 0.95, 0.002), (r * 0.80, 0.012), (r * 0.45, 0.021), (0, 0.024)], mat, loc, rot, 20, 60)

    def bumper(self, front, z, half, mat=CHROME, h=0.11, d=0.045, wrap=0.45, gap=0.05, riders=(), n=9, power=3.2):
        """Para-xocs que segueix la planta del morro o de la cua."""
        s = 1 if front else -1
        end = self.y1 if front else self.y0
        sweep_ = self.k.get("nose" if front else "tail", (0.10, 0))[0]
        pts = []
        q = quarter(power, n)
        plan = [(half * c, end + s * (gap - wrap * (1 - t))) for c, t in q] + [(-half * c, end + s * (gap - wrap * (1 - t))) for c, t in reversed(q[:-1])]
        for x, y in plan:
            pts.append(Vector((x, y - s * sweep_ * 0.55 * (x / half) ** 2, z)))
        sec = [(-h / 2, -0.012), (-h * 0.47, d * 0.45), (-h * 0.28, d * 0.92), (0, d), (h * 0.28, d * 0.92), (h * 0.47, d * 0.45), (h / 2, -0.012), (h * 0.2, -0.004), (-h * 0.2, -0.004)]
        rings = []
        for i, p in enumerate(pts):
            t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
            nn = Vector((t.y, -t.x, 0))
            if nn.dot(p - Vector((0, end - s * 0.8, z))) < 0:
                nn = -nn
            rings.append([p + nn * b + Vector((0, 0, a)) for a, b in sec])
        obj = loft(rings, "ParaXocs", mat)
        L._shade(obj, 40.0)
        add(obj)
        for x in riders:
            for sx in (-1, 1):
                k = min(pts, key=lambda q_: abs(q_.x - sx * x))
                cushion((0.045, 0.055, h * 1.75), (sx * x, k.y + s * d * 0.8, z + h * 0.12), mat, 0.0, r=0.02, wrinkle=0, n=4)
        for sx in (-1, 1):
            bar((sx * half * 0.55, end - s * 0.22, z), (sx * half * 0.55, end + s * (gap - sweep_ * 0.15), z), 0.05, 0.012, IRON)

    def plate(self, front, z, text="MU·4387", w=0.42, lift=0.02, y=None, mount=True):
        side = "F" if front else "B"
        s = 1 if front else -1
        y = (self.on(side, 0, z)[0].y + s * lift) if y is None else y
        box((w + 0.022, 0.008, 0.122), (0, y - s * 0.004, z), IRON, 0.003)
        box((w, 0.008, 0.102), (0, y + s * 0.0005, z), WHITE, 0.003)
        if mount:
            for x in (-0.12, 0.12):
                bar((x, y - s * 0.09, z), (x, y - s * 0.002, z), 0.02, 0.01, IRON)
        self.text(side, text, 0, z - 0.002, 0.095, INK, 0.0018, flat=y + s * 0.0045)

    def handle(self, y, z, kind="pull", mat=CHROME, sides="LR"):
        for side in sides:
            s = 1 if side == "R" else -1
            x = self.on(side, y, z)[0].x
            if kind == "pull":
                pipe([(x - s * 0.004, y + 0.06, z), (x + s * 0.028, y + 0.05, z), (x + s * 0.030, y - 0.05, z - 0.003), (x - s * 0.004, y - 0.06, z)], 0.008, mat, 0.02, 8, 3)
            elif kind == "lever":
                turn([(0, -0.004), (0.017, -0.004), (0.016, 0.012), (0.010, 0.03), (0, 0.032)], mat, (x, y, z), (0, s * pi / 2, 0), 14)
                pipe([(x + s * 0.026, y, z), (x + s * 0.034, y - 0.05, z + 0.002), (x + s * 0.028, y - 0.115, z - 0.006)], 0.0085, mat, 0.03, 8, 3, 0.006)
            else:
                self.patch(side, [(y + 0.075, z + 0.02), (y - 0.075, z + 0.02), (y - 0.075, z - 0.02), (y + 0.075, z - 0.02)], 0.004, 0.012, DARK, 0.012, 3, 2)
                self.patch(side, [(y + 0.045, z + 0.014), (y - 0.062, z + 0.014), (y - 0.062, z - 0.002), (y + 0.045, z - 0.002)], 0.014, 0.012, mat, 0.005, 3, 2)

    def mirror(self, y, z, side="LR", mat=CHROME, round_=False, fender=False):
        for d in side:
            s = 1 if d == "R" else -1
            p = self.on("T" if fender else d, s * fender if fender else y, y if fender else z)[0]
            top = Vector((p.x + s * (0.03 if fender else 0.10), y + 0.01, p.z + (0.16 if fender else 0.07)))
            pipe([p - Vector((s * 0.01, 0, 0.01)), p + Vector((s * (0.0 if fender else 0.05), 0, 0.03)), top], 0.007, mat, 0.03, 8, 3)
            with group(top, (0, 0, s * 0.12)):
                if round_:
                    turn([(0, 0.0), (0.060, 0.0), (0.064, 0.006), (0.055, 0.024), (0.028, 0.040), (0, 0.044)], mat, (s * 0.02, -0.01, 0.03), (-pi / 2, 0, 0), 20)
                    turn([(0, 0.0), (0.054, 0.0), (0, 0.003)], STEEL, (s * 0.02, -0.0115, 0.03), (pi / 2, 0, 0), 20)
                else:
                    cushion((0.17, 0.06, 0.105), (s * 0.055, 0.0, 0.035), mat, 0.1, r=0.028, wrinkle=0, n=5)
                    box((0.145, 0.004, 0.080), (s * 0.055, -0.0305, 0.035), STEEL, 0.002)

    def wipers(self, n=2, half=0.42):
        z = self.belt - 0.012
        for i in range(n):
            x = -half + i * half * 1.05
            pts = [self.on("F", x + 0.40 * t, z + 0.02 + 0.10 * t) for t in (0, 0.5, 1)]
            pts = [p + n_ * 0.010 for p, n_ in pts]
            pipe([pts[0] - Vector((0, 0, 0.05)), pts[0], pts[1]], 0.005, IRON, 0.02, 6, 2)
            pipe([pts[0].lerp(pts[1], 0.4), pts[1], pts[2]], 0.004, RUBBER, 0.02, 5, 2)

    # --- Rodes ---
    def wheels(self, style="cap", flat=(), bare=(), skip=(), half=None, wide=0.085, white=False, rim=STEEL):
        for i, (s, y) in enumerate(((-1, self.axles[0]), (1, self.axles[0]), (-1, self.axles[1]), (1, self.axles[1]))):
            if i in skip:
                continue
            x = half if half else self.on("L", y, self.wr * 2 + 0.10)[0].x * -1 - wide - 0.025
            wheel(s * x, y, self.wr, wide, style, i in flat, i in bare, white, None, "MAT_CarSteel" if i in bare else rim)

    # --- Interior ---
    def cabin_fit(self, dash_y, seats=("L", "R"), rear=None, seat_y=0.0, seat=SEAT, bench=False, rests=False, lower=0.0, wheel_=True, dash=DARK, cards=(-1, 1)):
        z, w = self.floor, self.width(seat_y) - 0.10
        ya, yb = self.cr(self.belt) + 0.04, self.cf(self.belt) - 0.05
        box((2 * w - 0.02, yb - ya, 0.012), (0, 0.5 * (ya + yb), z + 0.004), DARK, 0.003)
        top = self.belt - lower
        dash_y = min(dash_y, self.cf(self.belt) - (self.cab or {}).get("bow", 0.05) - 0.20)
        narrow = self.ch(self.belt) - 0.06 - 0.28 / (self.cab or {}).get("n", 5.0)
        cushion((2 * min(w, narrow), 0.30, 0.17), (0, dash_y, top - 0.09), dash, 0.05, (-0.12, 0, 0), 0.05, 0, 6)
        cushion((0.36, 0.16, 0.10), (-w * 0.5, dash_y - 0.08, top + 0.0), dash, 0.05, (-0.25, 0, 0), 0.03, 0, 5)
        for dx in (-0.075, 0.075):
            turn([(0, 0), (0.048, 0), (0.050, 0.006), (0.044, 0.008), (0.042, 0.003), (0, 0.003)], STEEL, (-w * 0.5 + dx, dash_y - 0.158, top - 0.018), (pi / 2 - 0.25, 0, 0), 18)
        if wheel_:
            c = Vector((-w * 0.5, dash_y - 0.31, top - 0.045))
            tilt = radians(62)
            ring(0.185, 0.0125, c, DARK, (tilt, 0, 0), 30, 7)
            turn([(0, -0.02), (0.045, -0.015), (0.05, 0.0), (0.035, 0.014), (0, 0.016)], CHROME, c - Vector((0, -0.012, 0.006)), (tilt, 0, 0), 16)
            for a in (0.2, pi - 0.2, -pi / 2):
                e = c + Vector((cos(a) * 0.182, sin(a) * 0.182 * cos(tilt), sin(a) * 0.182 * sin(tilt)))
                bar(c - Vector((0, -0.010, 0.006)), e, 0.022, 0.007, STEEL)
            bar(c - Vector((0, -0.01, 0.005)), (c.x, dash_y - 0.02, top - 0.14), 0.045, 0.045, DARK, 0.01)
        pipe([(0.02, dash_y - 0.42, z), (0.02, dash_y - 0.42, z + 0.16), (0.015, dash_y - 0.50, z + 0.30)], 0.008, STEEL, 0.05, 8, 3)
        ball(0.024, (0.015, dash_y - 0.505, z + 0.32), DARK, segs=10)
        h = max(0.40, top - z - 0.17)
        if bench:
            self.sofa(0, seat_y, 2 * w - 0.08, h, seat, 2)
        else:
            for s in seats:
                self.sofa(w * 0.51 * (-1 if s == "L" else 1), seat_y, 0.50, h, seat, 1, rests)
        if rear is not None:
            self.sofa(0, rear, 2 * min(w, self.ch(self.belt) - 0.04) - 0.10, h, seat, 2)
        for s in cards:
            box((0.018, (yb - ya) * 0.62, top - z - 0.28), (s * (self.width(seat_y) - 0.082), 0.5 * (ya + yb) + 0.1, 0.5 * (top + z) - 0.03), seat, 0.007)

    def sofa(self, x, y, w, h, mat, parts=1, rest=False):
        z = self.floor
        with group((x, y, z)):
            box((w * 0.9, 0.44, 0.10), (0, 0.03, 0.055), DARK, 0.02)
            cushion((w, 0.52, 0.15), (0, 0.02, 0.165), mat, 0.25, (0.10, 0, 0), 0.05, 0.005, 6 + 2 * parts, seed=x + y, sag=0.02)
            with group((0, -0.20, 0.14), (0.22, 0, 0)):
                cushion((w, 0.13, h), (0, -0.03, h / 2), mat, 0.05, (0, 0, 0), 0.05, 0.005, 6 + parts, seed=y)
                for i in range(parts):
                    ww = w / parts
                    cushion((ww * 0.76, 0.07, h * 0.74), (-w / 2 + ww * (i + 0.5), 0.025, h * 0.49), mat, 0.3, (0, 0, 0), 0.03, 0.004, 5, seed=i)
                if rest:
                    for s in (-0.06, 0.06):
                        cyl(0.006, 0.12, (s, -0.03, h + 0.04), STEEL, segs=6)
                    cushion((0.27, 0.09, 0.16), (0, -0.025, h + 0.12), mat, 0.15, r=0.04, wrinkle=0.002, n=5)


def wheel(x, y, r, wide, style="cap", flat=False, bare=False, white=False, z=None, rim_mat=STEEL):
    """Roda: `style` cap (tapaboques), disc (tapa sencera), alloy (radis) o slots."""
    s = 1 if x > 0 else -1
    i0 = len(P)
    rr = r * (0.70 if style == "alloy" else 0.62)
    rim = [(0, 0.030), (rr * 0.28, 0.040), (rr * 0.42, 0.028), (rr * 0.72, 0.006), (rr * 0.86, 0.020), (rr * 0.93, wide * 0.80), (rr * 1.01, wide * 0.90),
           (rr * 1.03, wide * 0.78), (rr * 0.93, wide * 0.45), (rr * 0.93, -wide * 0.8), (0, -wide * 0.7)]
    with group((x, y, 0), (0, 0, 0 if s > 0 else pi)):
        rot = (0, pi / 2, 0)
        c = (0, 0, r - (0.028 if flat else 0.0) if not bare else r)
        if style == "alloy":
            turn(rim[5:-1] + [(rr * 0.9, -wide * 0.5), (rr * 0.86, wide * 0.3)], STEEL, c, rot, 28)
            turn([(0, -0.03), (rr * 0.92, -0.03), (rr * 0.92, -0.045), (0, -0.05)], DARK, c, rot, 20)
            for i in range(5):
                a = tau * i / 5 + 0.3
                u, v = cos(a), sin(a)
                rings = []
                for t, ww, h in ((0.06, 0.034, 0.045), (0.35, 0.030, 0.050), (0.7, 0.024, 0.048), (0.93, 0.034, 0.060)):
                    q = Vector((0, u, v)) * rr * t + Vector(c)
                    side = Vector((0, -v, u)) * ww
                    rings.append([q + side + Vector((h - 0.03, 0, 0)), q + side * 0.55 + Vector((h, 0, 0)), q - side * 0.55 + Vector((h, 0, 0)), q - side + Vector((h - 0.03, 0, 0))])
                add(loft(rings, "Radi", STEEL))
            turn([(0, 0.03), (0.045, 0.03), (0.042, 0.056), (0.03, 0.064), (0, 0.065)], CHROME, c, rot, 18)
        else:
            turn(rim, rim_mat, c, rot, 24)
            if style == "disc":
                turn([(rr * 0.94, wide * 0.6), (rr * 0.97, wide * 0.86), (rr * 0.90, wide * 0.94), (rr * 0.66, wide * 0.82), (rr * 0.60, wide * 0.94), (rr * 0.40, wide * 1.10), (rr * 0.18, wide * 1.20), (0, wide * 1.22)], CHROME, c, rot, 28)
            elif not bare:
                turn([(rr * 0.52, 0.015), (rr * 0.52, 0.032), (rr * 0.44, 0.048), (rr * 0.25, 0.062), (0, 0.066)], CHROME, c, rot, 20)
            if style == "slots" or bare or style == "cap":
                for i in range(8):
                    a = tau * i / 8
                    box((0.010, 0.022, 0.040), Vector(c) + Vector((0.0085, cos(a) * rr * 0.72, sin(a) * rr * 0.72)), DARK, 0.0, (a, 0, 0))
            if bare:
                for i in range(4):
                    a = tau * i / 4 + 0.4
                    cyl(0.009, 0.02, Vector(c) + Vector((0.040, cos(a) * rr * 0.27, sin(a) * rr * 0.27)), IRON, rot, 6)
        if not bare:
            prof = [(rr * 0.99, wide * 0.80), (rr * 1.10, wide * 1.02), (r * 0.84, wide * 1.10), (r * 0.94, wide * 0.94), (r * 0.985, wide * 0.68), (r, wide * 0.34), (r * 0.970, wide * 0.27), (r, wide * 0.20),
                    (r, -wide * 0.34), (r * 0.96, -wide * 0.90), (r * 0.84, -wide * 1.08), (rr * 0.98, -wide * 0.80)]
            tyre = turn(prof, RUBBER, c, rot, 26)
            tyres = [tyre]
            if white:
                tyres.append(turn([(rr * 1.09, wide * 0.99), (rr * 1.12, wide * 1.05), (r * 0.83, wide * 1.125), (r * 0.86, wide * 1.06)], WHITE, c, rot, 26))
            bpy.context.view_layer.update()
            for t in tyres:
                m = t.matrix_world.copy()
                inv = m.inverted()
                for v in t.data.vertices:
                    p = m @ v.co
                    if flat and p.z < 0.11:
                        k = (0.11 - p.z) / 0.14
                        p.x += p.x * 0.5 * k
                        p.y += p.y * 0.10 * k
                    p.z = max(p.z, 0.0)
                    v.co = inv @ p
    if z is not None:
        bpy.context.view_layer.update()
        for o in P[i0:]:
            o.matrix_world = Matrix.Translation((0, 0, z)) @ o.matrix_world


# --- Desgast ------------------------------------------------------------------

def dent(objs, hits=(), wave=0.010):
    """Abonyecs: `hits` = [(centre, radi, empenta)] i soroll suau."""
    bpy.context.view_layer.update()
    for obj in objs:
        if obj.name.startswith("Text") or (min(obj.dimensions) < 0.0095 and obj.data.materials[0].name in (WHITE, IRON)):
            continue  # la matrícula queda plana, o el rètol s'enfonsaria
        world = obj.matrix_world.copy()
        inv = world.inverted()
        for v in obj.data.vertices:
            p = world @ v.co
            q = p + noise.noise_vector(p * 2.6) * wave
            for c, r, push in hits:
                k = max(0.0, 1 - (p - Vector(c)).length / r)
                k = k * k * (3 - 2 * k)
                q += Vector(push) * k * (1 + 0.45 * noise.noise(p * 7))
            v.co = inv @ q
        obj.data.update()


def engine(y, z, w=0.5):
    """Motor de quatre cilindres amb filtre, bateria, radiador i manegues."""
    with group((0, y, z)):
        cushion((0.30, 0.52, 0.30), (0, -0.05, 0.0), "MAT_FnSootSteel", 0, r=0.03, wrinkle=0.003, n=6)
        cushion((0.17, 0.46, 0.08), (0.02, -0.05, 0.19), "MAT_FnRust", 0.05, r=0.025, wrinkle=0, n=6)
        for i in range(4):
            pipe([(-0.07, -0.21 + 0.10 * i, 0.16), (-0.16, -0.21 + 0.10 * i, 0.20), (-0.22, -0.1, 0.05)], 0.008, RUBBER, 0.05, 6, 3)
        turn([(0, 0), (0.12, 0), (0.125, 0.01), (0.125, 0.065), (0.115, 0.075), (0.02, 0.08), (0.012, 0.095), (0, 0.095)], DARK, (0.17, -0.06, 0.20), segs=24)
        cushion((0.16, 0.24, 0.18), (w * 0.72, 0.12, 0.03), "MAT_FnBakelite", 0, r=0.01, wrinkle=0, n=4)
        for dy in (0.05, 0.19):
            cyl(0.010, 0.03, (w * 0.72, dy, 0.13), "MAT_FnZinc", segs=8)
        box((w * 1.5, 0.05, 0.34), (0, 0.36, 0.0), IRON, 0.008)
        for i in range(9):
            box((w * 1.42, 0.058, 0.006), (0, 0.36, -0.14 + i * 0.034), DARK, 0.001)
        turn([(0, 0), (0.05, 0.0), (0.055, 0.02), (0, 0.03)], CHROME, (0.1, 0.36, 0.17), segs=12)
        pipe([(0.12, 0.33, 0.12), (0.14, 0.22, 0.17), (0.05, 0.16, 0.14)], 0.02, RUBBER, 0.06, 8, 3)
        for i in range(4):
            with group((0, 0.265, 0.02), (0, i * pi / 2 + 0.4, 0)):
                box((0.06, 0.006, 0.13), (0, 0, 0.08), "MAT_FnZinc", 0.002, (0, 0, 0.5))
        pipe([(-0.17, 0.14, -0.05), (-0.23, 0.12, 0.02), (-0.23, -0.30, 0.0), (-0.18, -0.4, -0.2)], 0.022, "MAT_FnRust", 0.05, 8, 3)


def underbody(car, rich=False):
    """Eixos, escapament i, si es veu de sota, bastidor, dipòsit i transmissió."""
    fa, ra = car.axles
    z, w = car.wr, car.width(0)
    pipe([(-w + 0.1, fa, z), (w - 0.1, fa, z)], 0.028, IRON, 0, 8, 1)
    pipe([(-w + 0.1, ra, z), (w - 0.1, ra, z)], 0.035, IRON, 0, 8, 1)
    pipe([(-0.36, fa - 0.5, car.sill(0) - 0.012), (-0.36, ra + 0.6, car.sill(0) - 0.015), (-0.42, ra + 0.2, z + 0.10), (-0.44, ra - 0.35, car.sill(car.y0 + 0.3) - 0.01), (-0.44, car.y0 - 0.02, car.sill(car.y0 + 0.3) - 0.02)], 0.021, "MAT_FnRust", 0.12, 10, 4)
    if not rich:
        return
    b = car.sill(0)
    ball(0.115, (0, ra, z), IRON, (1, 1.1, 1), 18)
    pipe([(0, ra, z), (0, fa - 0.55, b + 0.02)], 0.030, IRON, 0, 12, 1)
    cushion((0.30, 0.60, 0.16), (0, fa - 0.28, b - 0.01), "MAT_FnSootSteel", 0, r=0.05, wrinkle=0.004, n=6)
    cushion((0.24, 0.34, 0.13), (0, fa + 0.12, b - 0.01), "MAT_FnSootSteel", 0, r=0.03, wrinkle=0.003, n=5)
    cushion((0.15, 0.48, 0.10), (-0.36, 0.0, b - 0.02), "MAT_FnRust", 0, r=0.045, wrinkle=0.002, n=6)
    cushion((0.78, 0.42, 0.16), (0.08, ra - 0.55, b + 0.05), IRON, 0.05, r=0.05, wrinkle=0.004, n=8)
    for s in (-1, 1):
        for a, c in ((car.y1 - 0.25, fa - 0.9), (ra + 0.75, car.y0 + 0.25)):
            bar((s * 0.40, a, b + 0.03), (s * 0.40, c, b + 0.03), 0.07, 0.09, IRON, 0.008)
        bar((s * 0.62, fa - 0.42, b - 0.004), (s * 0.62, ra + 0.42, b - 0.004), 0.09, 0.05, car.paint, 0.008)
        for i in range(3):
            pipe([(s * 0.50, ra + 0.55 - i * 0.12, b - 0.0), (s * 0.50, ra, z - 0.05 - i * 0.012), (s * 0.50, ra - 0.55 + i * 0.12, b + 0.03)], 0.012, IRON, 0.3, 6, 4)
        turn([(0, -0.02), (0.13, -0.02), (0.13, 0.03), (0, 0.03)], "MAT_FnRust", (s * (w - 0.23), ra, z), (0, pi / 2, 0), 20)
    for y in (0.35, -0.35):
        box((1.16, 0.06, 0.05), (0, y, b - 0.004), IRON, 0.008)


# Materials que es poden unificar quan un cotxe en fa servir massa: cada un és una crida de dibuix.
SPARE = (("MAT_Iron", "MAT_Charcoal"), ("MAT_FnBakelite", "MAT_Charcoal"), ("MAT_FnRust", "MAT_Charcoal"), ("MAT_RvPlasticRed", "MAT_CarTail"),
         ("MAT_FnSootSteel", "MAT_Charcoal"), ("MAT_FnZinc", "MAT_RvGalvanized"), ("MAT_RvCarpetGrey", "MAT_Charcoal"), ("MAT_FnBookTan", "MAT_CarSeat"),
         ("MAT_FnBookGreen", "MAT_RvCanvasOlive"), ("MAT_RvPlasticBlack", "MAT_Rubber"))


LIMIT = 29500


def triangles(objs):
    return sum(len(q.vertices) - 2 for o in objs for q in o.data.polygons)


def slim(limit):
    """Si el cotxe passa del pressupost, alleugereix la xapa, on hi ha els triangles dels talls."""
    for small, floor in ((1500, 0.62), (200, 0.5)):  # primer la xapa; si no n'hi ha prou, la resta
        over = triangles(P) - limit
        picked = [o for o in P if triangles([o]) > small and not o.name.startswith(("Text", "Anella", "Tira"))]
        if over <= 0 or not picked:
            return
        for o in picked:
            mod = o.modifiers.new("Alleuger", "DECIMATE")
            mod.ratio = max(floor, 1 - over / triangles(picked))
        for o in picked:
            L._apply_mods(o)


def made(fn):
    """Embolcall de cada cotxe: malles netes i, amb COTXES_TRIS, on van els triangles."""
    def run():
        fn()
        for a, b in SPARE:
            if len({m.name for o in P for m in o.data.materials}) <= 16:
                break
            merge({a: b})
        slim(LIMIT)
        count = {}
        for o in P:
            o.data.validate()
            key = o.name.split(".")[0] + "/" + o.data.materials[0].name
            count[key] = count.get(key, 0) + sum(len(q.vertices) - 2 for q in o.data.polygons)
        if os.environ.get("COTXES_TRIS"):
            print("RESERVA  ", sorted(count.items(), key=lambda q: -q[1])[:14])
    return run

