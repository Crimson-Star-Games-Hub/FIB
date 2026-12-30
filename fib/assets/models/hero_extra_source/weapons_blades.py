"""Armes de tall. Creixen cap a +Z amb el tall mirant cap a +Y."""
import math

from mathutils import Vector

from weapon_lib import box, lathe, tube, spline, Loft, prism, orient, screw, text, cut
import weapon_parts as P


def matxet():
    """Matxet de canya: full ample cap a la punta i galtes de fusta amb reblons."""
    P.blade("blade", [
        (0.1000, -0.0150, 0.0140, 0.0030), (0.1160, -0.0168, 0.0160, 0.0030), (0.1300, -0.0180, 0.0220, 0.0030), (0.2000, -0.0190, 0.0250, 0.0029),
        (0.3200, -0.0200, 0.0320, 0.0027), (0.4200, -0.0200, 0.0400, 0.0025), (0.4700, -0.0190, 0.0420, 0.0024),
        (0.5050, -0.0150, 0.0390, 0.0023), (0.5300, -0.0060, 0.0310, 0.0022), (0.5450, 0.0060, 0.0210, 0.0020),
        (0.5480, 0.0120, 0.0160, 0.0018)], "blade_steel", edge=0.24, edge_mat="polished", per=5)
    # Espiga que asoma entre les galtes.
    tang = [(-0.0165, 0.0050, 0.006), (0.0190, 0.0000, 0.006), (0.0160, 0.0300, 0.012), (0.0130, 0.0700, 0.02),
            (0.0165, 0.1000, 0.012), (0.0130, 0.1060), (-0.0150, 0.1060), (-0.0165, 0.0800, 0.02), (-0.0135, 0.0400, 0.02)]
    P.side("tang", tang, 0.0012, "blade_steel", bevel=0.0004, seg=6)
    for sx in (-1, 1):
        P.plate("scale", [(y * 0.98, z * 0.985 + 0.0005, r) for y, z, r in
                          [(-0.0160, 0.0050, 0.007), (0.0185, 0.0000, 0.007), (0.0155, 0.0300, 0.012), (0.0125, 0.0700, 0.02),
                           (0.0170, 0.1050, 0.010), (0.0080, 0.1160, 0.006), (-0.0130, 0.1160, 0.006), (-0.0160, 0.0800, 0.02),
                           (-0.0130, 0.0400, 0.02)]], sx, 0.0010, 0.0120, "pine_rough", bevel=0.0046, seg=7)
        for y, z in ((0.0000, 0.0180), (-0.0010, 0.0560), (0.0000, 0.0960)):
            orient(lathe("rivet", [(0, -0.002), (0.0046, -0.002), (0.0046, 0.0006), (0.0036, 0.0014), (0, 0.0016)], "brass",
                         axis="z", segs=24), (sx * 0.0120, y, z), (sx, 0, 0))
    # Cinta de tela a mig puny i fiador de corda.
    h = Loft([((0, 0.0005, 0.0300), 0.0126, 0.0152, 3.0), ((0, -0.0008, 0.0560), 0.0126, 0.0142, 3.0),
              ((0, 0.0000, 0.0860), 0.0126, 0.0152, 3.0)])
    h.wrap("wrap", "cloth_tape", 0.02, 0.98, 4.4, thick=0.0012, wobble=0.10)
    tube("cord", spline([(0.0130, 0.0060, 0.0100), (0.0175, 0.0200, 0.0060), (0.0060, 0.0300, 0.0200), (-0.0100, 0.0290, 0.0330),
                         (-0.0170, 0.0190, 0.0120), (-0.0130, 0.0060, 0.0100)], 8), 0.0019, "rope", segs=9)
    text("ALBACETE", 0.0100, (0.00156, -0.0060, 0.1700), (90, 90, 90), "steel_dark", depth=0.00012)


def katana():
    """Katana: full corbat amb hamon insinuat, tsuba d'acer i empunyadura encordada."""
    n = 22
    st = []
    for i in range(n + 1):
        t = i / n
        z = 0.262 + 0.700 * t
        bow = -0.020 * (1.0 - (2.0 * t - 1.0) ** 2) + 0.004 * t   # curvatura (sori)
        w = 0.0300 - 0.0080 * t
        tip = max(0.0, (t - 0.945) / 0.055)
        spine = bow - w * 0.5 + tip ** 1.2 * w * 0.93
        st.append((z, spine, bow + w * 0.5 - 0.0008 * tip, 0.0070 - 0.0022 * t - 0.0030 * tip))
    P.blade("blade", st, "polished", edge=0.40, edge_mat="hamon")
    # Habaki, tsuba amb finestres i anells.
    b0 = st[0]
    cy = (b0[1] + b0[2]) * 0.5
    prism("habaki", [(-0.0052, cy - 0.0162, 0.002), (0.0052, cy - 0.0162, 0.002), (0.0046, cy + 0.0166, 0.002),
                     (-0.0046, cy + 0.0166, 0.002)], "z", 0.2580, 0.2860, "brass", bevel=0.0008)
    guard = lathe("tsuba", [(0, 0.2510), (0.0350, 0.2510), (0.0385, 0.2520), (0.0385, 0.2560), (0.0350, 0.2570), (0, 0.2570)],
                  "steel_dark", (0, cy, 0), axis="z", segs=56)
    cuts = []
    for k in range(8):
        a = math.tau * (k + 0.5) / 8
        cuts.append(lathe("w", [(0, 0.24), (0.0058, 0.24), (0.0058, 0.27), (0, 0.27)], "steel_dark",
                          (math.cos(a) * 0.0270, cy + math.sin(a) * 0.0270, 0), axis="z", segs=20))
    cut(guard, *cuts)
    for z0, z1, m in ((0.2475, 0.2510, "brass"), (0.2570, 0.2595, "brass")):
        Loft([((0, cy, z0), 0.0125, 0.0190, 2.4), ((0, cy, z1), 0.0125, 0.0190, 2.4)], per=2).mesh("seppa", m, n=36, bevel=0.0005)
    # Puny: pell de ratlla, corda creuada, menuki i pom.
    g = Loft([((0, cy, 0.0060), 0.0122, 0.0172, 2.3), ((0, cy - 0.0010, 0.0700), 0.0112, 0.0156, 2.3),
              ((0, cy - 0.0010, 0.1600), 0.0112, 0.0158, 2.3), ((0, cy, 0.2480), 0.0124, 0.0180, 2.3)], per=9)
    g.mesh("same", "rayskin", n=40)
    turns, steps = 11, 30
    for phase in (0.0, math.pi):
        for sgn in (1, -1):
            pts = []
            for i in range(turns * steps // 2 + 1):
                a = phase + sgn * math.tau * i / steps
                # S'aixeca on es creua amb l'altra corda.
                pts.append(g.at(0.045 + 0.905 * i / (turns * steps // 2), a, 0.0014 + 0.0007 * sgn * math.cos(a * 2)))
            tube("ito", pts, 0.0044, "cord", segs=10, flat=0.30, up=(1, 0, 0))
    for t, m in ((0.0, "steel_dark"), (0.975, "steel_dark")):
        c, u, v, d = g.f[int(t * (len(g.f) - 1))]
        z0 = c.z - (0.0062 if t == 0.0 else 0.0060)
        z1 = c.z + (0.0110 if t == 0.0 else 0.0070)
        Loft([((0, c.y, z0), 0.0118, 0.0168, 2.3), ((0, c.y, z0 + 0.002), 0.0142, 0.0194, 2.3),
              ((0, c.y, z1), 0.0144, 0.0196, 2.3)], per=3).mesh("cap", m, n=40, bevel=0.0010)
    for sx in (-1, 1):
        tube("menuki", spline([g.at(0.52, 0.10 if sx > 0 else math.pi + 0.1, 0.0026), g.at(0.58, 0.0 if sx > 0 else math.pi, 0.0034),
                               g.at(0.64, -0.12 if sx > 0 else math.pi - 0.12, 0.0026)], 6), 0.0030, "brass", segs=10, flat=0.7)
    P.pin(1, 0.0136, cy, 0.2180, 0.0024, "walnut")


