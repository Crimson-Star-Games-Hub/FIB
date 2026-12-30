"""Materials procedurals de les armes, pensats per coure's a textura.

Cada material calcula color, rugositat, metall, relleu (metres) i emissió a
partir de la posició a l'objecte i de dues màscares geomètriques: `edge` (arestes
convexes, on salta l'acabat) i `cavity` (racons, on s'acumula la brutícia).
`output_mode` connecta el resultat que toca coure a cada passada.
"""
import bpy



class Graph:
    """Embolcall mínim per escriure nodes com si fossin expressions."""

    def __init__(self, nt):
        self.nt = nt
        self.position = self.new("ShaderNodeNewGeometry").outputs["Position"]

    def new(self, kind, **props):
        node = self.nt.nodes.new(kind)
        for k, v in props.items():
            setattr(node, k, v)
        return node

    def link(self, value, socket):
        if isinstance(value, bpy.types.NodeSocket):
            self.nt.links.new(value, socket)
        elif isinstance(value, (tuple, list)) and socket.type == "RGBA":
            socket.default_value = (*value[:3], 1.0)
        else:
            socket.default_value = value

    def math(self, op, a, b=0.0, clamp=False):
        n = self.new("ShaderNodeMath", operation=op, use_clamp=clamp)
        self.link(a, n.inputs[0])
        self.link(b, n.inputs[1])
        return n.outputs[0]

    def add(self, a, b):
        return self.math("ADD", a, b)

    def mul(self, a, b):
        return self.math("MULTIPLY", a, b)

    def inv(self, a):
        return self.math("SUBTRACT", 1.0, a, True)

    def maxi(self, a, b):
        return self.math("MAXIMUM", a, b)

    def step(self, x, lo, hi, a=0.0, b=1.0):
        n = self.new("ShaderNodeMapRange", interpolation_type="SMOOTHSTEP", clamp=True)
        for v, name in ((x, "Value"), (lo, "From Min"), (hi, "From Max"), (a, "To Min"), (b, "To Max")):
            self.link(v, n.inputs[name])
        return n.outputs[0]

    def coords(self, scale=(1, 1, 1), rot=(0, 0, 0)):
        n = self.new("ShaderNodeMapping")
        self.link(self.position, n.inputs["Vector"])
        n.inputs["Scale"].default_value = scale
        n.inputs["Rotation"].default_value = rot
        return n.outputs[0]

    def noise(self, scale, detail=4.0, vec=None, rough=0.55, distort=0.0):
        n = self.new("ShaderNodeTexNoise")
        self.link(vec if vec is not None else self.position, n.inputs["Vector"])
        n.inputs["Scale"].default_value = scale
        n.inputs["Detail"].default_value = detail
        n.inputs["Roughness"].default_value = rough
        n.inputs["Distortion"].default_value = distort
        return n.outputs[0]

    def voronoi(self, scale, feature="F1", vec=None):
        n = self.new("ShaderNodeTexVoronoi", feature=feature)
        self.link(vec if vec is not None else self.position, n.inputs["Vector"])
        n.inputs["Scale"].default_value = scale
        return n.outputs["Distance"]

    def mix(self, fac, a, b):
        n = self.new("ShaderNodeMix", data_type="RGBA")
        sockets = [s for s in n.inputs if s.enabled]
        self.link(fac, sockets[0])
        self.link(a, sockets[1])
        self.link(b, sockets[2])
        return next(s for s in n.outputs if s.enabled)

    def lerp(self, fac, a, b):
        return self.step_linear(fac, a, b)

    def step_linear(self, fac, a, b):
        n = self.new("ShaderNodeMapRange", clamp=True)
        self.link(fac, n.inputs["Value"])
        self.link(a, n.inputs["To Min"])
        self.link(b, n.inputs["To Max"])
        return n.outputs[0]

    def axis(self, i):
        n = self.new("ShaderNodeSeparateXYZ")
        self.link(self.position, n.inputs[0])
        return n.outputs[i]

    def ao(self, distance, inside=False, samples=12):
        n = self.new("ShaderNodeAmbientOcclusion", inside=inside, samples=samples)
        n.inputs["Distance"].default_value = distance
        return n.outputs["AO"]

    # Màscares comunes.
    def edge(self, width=0.0014, noise_scale=420.0, amount=1.0):
        """Desgast d'arestes trencat amb soroll perquè no sigui un contorn net."""
        e = self.step(self.ao(width, True), 0.97, 0.62)
        n = self.noise(noise_scale, 5.0)
        big = self.noise(55.0, 3.0)
        k = self.mul(e, self.step(self.add(n, self.mul(big, 0.8)), 0.62, 1.05))
        return self.math("MULTIPLY", k, amount, True)

    def cavity(self, distance=0.010):
        return self.step(self.ao(distance), 0.85, 0.35)

    def scratches(self, amount=0.5):
        """Ratllades fines en dues direccions, només a clapes."""
        out = None
        for rot, scale in (((0.5, 0.2, 0.3), (2600, 60, 2600)), ((-0.35, 0.6, 1.2), (60, 2300, 2300))):
            n = self.noise(1.0, 2.0, self.coords(scale, rot))
            m = self.step(n, 0.70, 0.76)
            out = m if out is None else self.maxi(out, m)
        patch = self.step(self.noise(70.0, 3.0), 0.50, 0.64)
        return self.mul(self.mul(out, patch), amount)


# --- Famílies de material -----------------------------------------------------
# Cada funció retorna (color, rugositat, metall, relleu en metres, emissió).

def _metal(g, base, worn, rough, rough_worn, wear=1.0, brushed=None, pits=0.0, rust=0.0, dirt=0.55):
    edge = g.edge(amount=wear)
    scr = g.scratches(0.6 * wear)
    bare = g.math("ADD", edge, scr, True)
    mottled = g.noise(38.0, 5.0)
    col = g.mix(g.step(mottled, 0.3, 0.75), [c * 0.80 for c in base], [min(1, c * 1.18) for c in base])
    col = g.mix(bare, col, worn)
    ro = g.add(g.lerp(bare, rough, rough_worn), g.step(g.noise(160.0, 6.0), 0.3, 0.7, -0.07, 0.09))
    # Rastre de dits i oli: canvia la brillantor, no el color.
    ro = g.add(ro, g.step(g.noise(24.0, 2.0, distort=1.2), 0.45, 0.62, 0.0, 0.10))
    h = g.mul(g.noise(900.0, 3.0), 0.000012)
    h = g.add(h, g.mul(scr, -0.00004))
    if brushed:
        h = g.add(h, g.mul(g.noise(1.0, 3.0, g.coords(brushed)), 0.000022))
    met = 1.0
    if pits > 0.0:
        p = g.mul(g.step(g.voronoi(520.0), 0.30, 0.05), g.step(g.noise(48.0, 3.0), 0.48, 0.66))
        h = g.add(h, g.mul(p, -0.00022 * pits))
        col = g.mix(g.mul(p, 0.7), col, [c * 0.35 for c in base])
    cav = g.cavity()
    if rust > 0.0:
        n = g.noise(46.0, 9.0, rough=0.68, distort=0.6)
        m = g.step(g.add(n, g.mul(cav, 0.22)), 0.74 - 0.34 * rust, 0.86 - 0.34 * rust)
        fine = g.noise(330.0, 6.0, rough=0.7)
        rc = g.mix(g.step(fine, 0.32, 0.68), (0.060, 0.022, 0.010), (0.30, 0.115, 0.035))
        rc = g.mix(g.step(g.noise(110.0, 3.0), 0.55, 0.72), rc, (0.13, 0.062, 0.034))
        col = g.mix(m, col, rc)
        ro = g.lerp(m, ro, 0.88)
        met = g.lerp(m, 1.0, 0.08)
        h = g.add(h, g.mul(g.mul(m, fine), 0.00022))
    d = g.mul(cav, g.step(g.noise(120.0, 4.0), 0.25, 0.7, 0.4, 1.0))
    col = g.mix(g.mul(d, dirt), col, (0.022, 0.017, 0.012))
    ro = g.lerp(g.mul(d, dirt), ro, 0.85)
    met = g.lerp(g.mul(d, dirt), met, 0.25)
    return col, ro, met, h, None


def blued(g):
    return _metal(g, (0.085, 0.095, 0.115), (0.46, 0.45, 0.43), 0.34, 0.30, brushed=(1500, 30, 1500))


def blued_dark(g):
    return _metal(g, (0.055, 0.060, 0.068), (0.40, 0.39, 0.37), 0.46, 0.34, pits=0.4)


def steel(g):
    return _metal(g, (0.40, 0.40, 0.39), (0.60, 0.59, 0.57), 0.36, 0.26, brushed=(1500, 50, 1500))


def steel_dark(g):
    return _metal(g, (0.19, 0.19, 0.19), (0.50, 0.49, 0.47), 0.42, 0.32, pits=0.5)


def galvanized(g):
    col, ro, met, h, e = _metal(g, (0.38, 0.39, 0.39), (0.55, 0.55, 0.54), 0.50, 0.36, pits=0.4, rust=0.42)
    spangle = g.step(g.voronoi(210.0), 0.1, 0.6)
    return g.mix(g.mul(spangle, 0.22), col, (0.24, 0.25, 0.26)), ro, met, h, e


def rusty(g):
    return _metal(g, (0.17, 0.155, 0.145), (0.42, 0.38, 0.34), 0.50, 0.40, pits=1.0, rust=0.66)


def rebar(g):
    return _metal(g, (0.150, 0.125, 0.110), (0.40, 0.35, 0.31), 0.55, 0.42, pits=1.0, rust=0.98)


def rusty_barrel(g):
    return _metal(g, (0.105, 0.098, 0.096), (0.44, 0.41, 0.38), 0.44, 0.34, pits=0.8, rust=0.40,
                  brushed=(1400, 30, 1400))


def weld_mat(g):
    col, ro, met, h, e = _metal(g, (0.26, 0.23, 0.20), (0.5, 0.48, 0.44), 0.48, 0.34, rust=0.45)
    heat = g.step(g.noise(180.0, 2.0), 0.4, 0.65)
    return g.mix(g.mul(heat, 0.35), col, (0.16, 0.11, 0.17)), ro, met, h, e


def brass(g):
    col, ro, met, h, e = _metal(g, (0.62, 0.40, 0.14), (0.86, 0.62, 0.27), 0.34, 0.22, wear=0.8, dirt=0.75)
    tarnish = g.step(g.noise(62.0, 6.0), 0.46, 0.72)
    return g.mix(g.mul(tarnish, 0.55), col, (0.24, 0.14, 0.055)), g.add(ro, g.mul(tarnish, 0.14)), met, h, e


def copper(g):
    col, ro, met, h, e = _metal(g, (0.66, 0.27, 0.13), (0.92, 0.50, 0.32), 0.32, 0.22, wear=0.9, dirt=0.6)
    heat = g.step(g.noise(40.0, 4.0), 0.50, 0.72)
    col = g.mix(g.mul(heat, 0.8), col, (0.20, 0.085, 0.060))
    patina = g.mul(g.cavity(0.006), g.step(g.noise(90.0, 5.0), 0.50, 0.68))
    return g.mix(g.mul(patina, 0.6), col, (0.14, 0.27, 0.20)), g.add(ro, g.mul(patina, 0.4)), \
        g.lerp(patina, met, 0.2), h, e


def _wood(g, axis, dark, light, rough, checker=False, varnish=1.0, grime=0.55):
    """Fusta amb la fibra al llarg d'un eix (0 = X, 1 = Y, 2 = Z)."""
    along = [150.0, 150.0, 150.0]
    along[axis] = 9.0
    warp = g.noise(1.0, 3.0, g.coords([a * 0.25 for a in along]))
    vec = g.new("ShaderNodeVectorMath", operation="ADD")
    g.link(g.coords(along), vec.inputs[0])
    g.link(g.mul(warp, 3.0), vec.inputs[1])
    grain = g.noise(1.0, 5.0, vec.outputs[0], 0.6)
    fibre = [1700.0, 1700.0, 1700.0]
    fibre[axis] = 34.0
    pores = g.step(g.noise(1.0, 2.0, g.coords(fibre)), 0.60, 0.74)
    col = g.mix(g.step(grain, 0.34, 0.66), dark, light)
    col = g.mix(g.mul(pores, 0.65), col, [c * 0.30 for c in dark])
    edge = g.edge(0.0026, 260.0)
    col = g.mix(g.mul(edge, 0.70), col, [min(1.0, c * 1.45 + 0.03) for c in light])
    ro = g.add(rough, g.step(g.noise(60.0, 4.0), 0.35, 0.65, -0.06, 0.12))
    ro = g.lerp(edge, ro, 0.78)
    h = g.add(g.mul(grain, 0.00006 / varnish), g.mul(pores, -0.00007 / varnish))
    dent = g.step(g.voronoi(75.0), 0.16, 0.02)
    dent = g.mul(dent, g.step(g.noise(30.0), 0.50, 0.60))
    h = g.add(h, g.mul(dent, -0.0004))
    if checker:
        # Quadrillat de debò: dues famílies de ranures en diagonal al pla YZ.
        grooves = None
        for sgn in (1.0, -1.0):
            d = g.add(g.mul(g.axis(1), 0.82), g.mul(g.axis(2), 0.57 * sgn))
            tri = g.math("PINGPONG", g.mul(d, 1.0 / 0.0017), 0.5)
            line = g.step(tri, 0.17, 0.02)
            grooves = line if grooves is None else g.maxi(grooves, line)
        h = g.add(h, g.mul(grooves, -0.00038))
        col = g.mix(g.mul(grooves, 0.72), col, (0.018, 0.010, 0.006))
        ro = g.add(ro, g.mul(grooves, 0.15))
    d = g.mul(g.cavity(0.012), grime)
    col = g.mix(d, col, (0.018, 0.012, 0.008))
    return col, ro, 0.0, h, None


def walnut(g):
    return _wood(g, 2, (0.060, 0.026, 0.012), (0.180, 0.082, 0.036), 0.42)


def walnut_checker(g):
    return _wood(g, 2, (0.055, 0.024, 0.011), (0.150, 0.068, 0.030), 0.52, checker=True)


def walnut_y(g):
    return _wood(g, 1, (0.070, 0.030, 0.013), (0.215, 0.098, 0.042), 0.44)


def walnut_y_checker(g):
    return _wood(g, 1, (0.060, 0.026, 0.012), (0.170, 0.078, 0.034), 0.54, checker=True)


def pine_rough(g):
    return _wood(g, 2, (0.190, 0.098, 0.042), (0.420, 0.255, 0.125), 0.74, varnish=0.55, grime=0.8)


def sawn_wood(g):
    return _wood(g, 0, (0.230, 0.130, 0.062), (0.440, 0.285, 0.155), 0.88, varnish=0.4)


def ash_bat(g):
    """Freixe envernissat, gastat i tacat a la zona de cop."""
    col, ro, met, h, e = _wood(g, 2, (0.250, 0.128, 0.048), (0.500, 0.300, 0.135), 0.40, varnish=1.2, grime=0.5)
    z = g.axis(2)
    hit = g.step(z, 0.40, 0.56)
    worn = g.mul(g.step(g.noise(42.0, 7.0, rough=0.66), 0.45, 0.60), hit)
    col = g.mix(g.mul(worn, 0.75), col, (0.300, 0.205, 0.120))
    ro = g.lerp(worn, ro, 0.82)
    grime = g.mul(g.step(g.noise(26.0, 6.0), 0.48, 0.70), 0.62)
    col = g.mix(grime, col, (0.075, 0.042, 0.020))
    stain = g.mul(g.step(g.noise(21.0, 8.0, rough=0.62, distort=1.4), 0.55, 0.61), hit)
    col = g.mix(g.mul(stain, 0.88), col, (0.052, 0.008, 0.006))
    ro = g.lerp(stain, ro, 0.52)
    return col, ro, met, h, e


def _fabric(g, dark, light, rough, weave, fray=0.5):
    fine = g.noise(300.0, 5.0)
    col = g.mix(g.step(g.noise(42.0, 5.0), 0.32, 0.70), dark, light)
    h = g.mul(fine, 0.00005)
    if weave > 0:
        lines = None
        for d in ((0.6, 0.6, 1.0), (1.0, -0.7, -0.25)):
            s = g.add(g.add(g.mul(g.axis(0), d[0]), g.mul(g.axis(1), d[1])), g.mul(g.axis(2), d[2]))
            t = g.math("PINGPONG", g.mul(s, weave), 0.5)
            lines = t if lines is None else g.maxi(lines, t)
        h = g.add(h, g.mul(lines, 0.00026))
        col = g.mix(g.step(lines, 0.42, 0.20, 0.0, 0.45), col, [c * 0.4 for c in dark])
    edge = g.edge(0.0012, 300.0)
    col = g.mix(g.mul(edge, fray), col, [min(1, c * 1.7 + 0.02) for c in light])
    col = g.mix(g.mul(g.cavity(0.006), 0.75), col, [c * 0.25 for c in dark])
    ro = g.add(rough, g.step(fine, 0.3, 0.7, -0.05, 0.05))
    return col, ro, 0.0, h, None


def cloth_tape(g):
    return _fabric(g, (0.030, 0.028, 0.026), (0.072, 0.067, 0.060), 0.90, 900.0)


def canvas_tape(g):
    return _fabric(g, (0.215, 0.170, 0.110), (0.410, 0.345, 0.240), 0.94, 760.0, 0.3)


def rope(g):
    return _fabric(g, (0.150, 0.095, 0.046), (0.370, 0.270, 0.150), 0.95, 1000.0, 0.4)


def leather(g):
    crease = g.step(g.voronoi(330.0, "DISTANCE_TO_EDGE"), 0.10, 0.0)
    col = g.mix(g.step(g.noise(50.0, 6.0), 0.32, 0.70), (0.040, 0.016, 0.009), (0.135, 0.058, 0.028))
    edge = g.edge(0.0018, 260.0)
    col = g.mix(g.mul(edge, 0.8), col, (0.300, 0.165, 0.090))
    col = g.mix(g.mul(crease, 0.45), col, (0.018, 0.008, 0.005))
    col = g.mix(g.mul(g.cavity(0.007), 0.7), col, (0.010, 0.006, 0.004))
    ro = g.add(0.56, g.step(g.noise(110.0, 5.0), 0.3, 0.7, -0.10, 0.14))
    h = g.add(g.mul(crease, -0.00009), g.mul(g.noise(700.0, 3.0), 0.00003))
    return col, ro, 0.0, h, None


def rubber(g):
    col = g.mix(g.step(g.noise(60.0, 5.0), 0.3, 0.7), (0.014, 0.014, 0.015), (0.034, 0.033, 0.032))
    edge = g.edge(0.0016)
    col = g.mix(g.mul(edge, 0.6), col, (0.095, 0.090, 0.084))
    col = g.mix(g.mul(g.cavity(), 0.5), col, (0.060, 0.050, 0.040))
    return col, g.add(0.74, g.step(g.noise(140.0), 0.3, 0.7, -0.08, 0.10)), 0.0, \
        g.mul(g.noise(1100.0, 2.0), 0.00003), None


def _paint(g, color, chip=1.0, region=None, rust=0.7, worn=0.0):
    """Pintura saltada: a sota hi ha acer nu a les vores i rovell a les clapes."""
    edge = g.step(g.ao(0.0030, True), 0.96, 0.66)
    n = g.noise(95.0, 9.0, rough=0.70)
    big = g.noise(24.0, 4.0)
    k = g.add(g.add(g.mul(n, 0.75), g.mul(big, 0.42)), g.mul(edge, 0.24 * chip))
    k = g.add(k, worn)
    chips = g.step(k, 0.725, 0.745)
    if region is not None:
        chips = g.maxi(chips, region)
    steel_c = g.mix(g.step(g.noise(210.0, 5.0), 0.35, 0.65), (0.20, 0.19, 0.185), (0.42, 0.41, 0.39))
    r = g.step(g.add(g.noise(60.0, 8.0, rough=0.7), 0.0), 0.60 - 0.22 * rust, 0.74 - 0.22 * rust)
    rc = g.mix(g.step(g.noise(340.0, 5.0), 0.35, 0.65), (0.055, 0.021, 0.010), (0.270, 0.105, 0.036))
    under = g.mix(r, steel_c, rc)
    col = g.mix(g.step(g.noise(36.0, 6.0), 0.3, 0.72), [c * 0.62 for c in color], color)
    # Vel d'òxid que tenyeix la pintura al voltant de les saltades.
    halo = g.step(k, 0.62, 0.725)
    col = g.mix(g.mul(halo, 0.38), col, (0.115, 0.045, 0.020))
    col = g.mix(chips, col, under)
    ro = g.lerp(chips, g.step(g.noise(75.0, 5.0), 0.3, 0.7, 0.42, 0.62), g.lerp(r, 0.42, 0.88))
    met = g.mul(chips, g.inv(r))
    h = g.add(g.mul(chips, -0.00013), g.mul(g.mul(chips, g.noise(330.0, 5.0)), 0.00012))
    h = g.add(h, g.mul(g.noise(480.0, 3.0), 0.00003))
    d = g.mul(g.cavity(), 0.55)
    return g.mix(d, col, (0.020, 0.015, 0.010)), ro, met, h, None


def paint_crowbar(g):
    """Vermell només al cos: els dos extrems de treball són acer nu."""
    z = g.axis(2)
    wob = g.mul(g.noise(120.0, 4.0), 0.030)
    ends = g.maxi(g.step(g.add(z, wob), 0.128, 0.116), g.step(g.add(z, wob), 0.700, 0.712))
    return _paint(g, (0.300, 0.026, 0.018), region=ends, rust=0.95, worn=0.055)


def paint_black(g):
    return _paint(g, (0.030, 0.031, 0.034), chip=0.85, rust=0.25)


def paint_green(g):
    return _paint(g, (0.052, 0.082, 0.062), chip=1.0, rust=0.5)


def ceramic(g):
    col = g.mix(g.step(g.noise(30.0, 4.0), 0.3, 0.7), (0.46, 0.40, 0.31), (0.66, 0.61, 0.51))
    crack = g.mul(g.step(g.voronoi(95.0, "DISTANCE_TO_EDGE"), 0.016, 0.0), 0.55)
    col = g.mix(crack, col, (0.13, 0.095, 0.060))
    col = g.mix(g.mul(g.cavity(0.007), 0.85), col, (0.075, 0.052, 0.032))
    return col, g.step(g.noise(50.0, 4.0), 0.3, 0.7, 0.18, 0.36), 0.0, g.mul(crack, -0.00006), None


def black(g):
    return (0.006, 0.006, 0.006), 0.9, 0.0, 0.0, None


def plasma(g):
    """Descàrrega dins del tub: filaments clars sobre blau fred."""
    n = g.noise(1.0, 5.0, g.coords((150, 22, 150)), 0.6, 1.6)
    fil = g.step(g.math("ABSOLUTE", g.math("SUBTRACT", n, 0.5)), 0.060, 0.0)
    em = g.mix(fil, (0.020, 0.200, 0.360), (0.620, 0.930, 1.000))
    return (0.05, 0.16, 0.22), 0.12, 0.0, 0.0, em


def dial(g):
    n = g.noise(90.0, 3.0)
    em = g.mix(g.step(n, 0.3, 0.7), (0.62, 0.30, 0.070), (0.88, 0.50, 0.150))
    return (0.34, 0.20, 0.070), 0.25, 0.0, 0.0, em


def parkerized(g):
    """Fosfatat militar: gris fosc i mat, amb l'acer clar a les arestes."""
    return _metal(g, (0.070, 0.072, 0.070), (0.42, 0.41, 0.39), 0.58, 0.36, pits=0.3, rust=0.18)


def blade_steel(g):
    """Full d'acer amb ratllades d'esmolar i punts d'òxid."""
    return _metal(g, (0.34, 0.34, 0.33), (0.66, 0.65, 0.63), 0.32, 0.20, wear=1.0, brushed=(40, 2600, 1800),
                  pits=0.5, rust=0.34, dirt=0.35)


def polished(g):
    return _metal(g, (0.48, 0.48, 0.48), (0.74, 0.73, 0.71), 0.20, 0.16, wear=0.7, brushed=(60, 1800, 1800),
                  dirt=0.3)


def hamon(g):
    """Tall temperat: més clar i mat que la resta de la full."""
    return _metal(g, (0.66, 0.66, 0.65), (0.80, 0.79, 0.77), 0.40, 0.24, wear=0.4, brushed=(60, 1800, 1800), dirt=0.15)


def polymer(g):
    """Plàstic negre amb gra fi, gastat a les vores."""
    col = g.mix(g.step(g.noise(48.0, 5.0), 0.3, 0.7), (0.016, 0.016, 0.017), (0.030, 0.030, 0.031))
    edge = g.edge(0.0013, 380.0)
    col = g.mix(g.mul(edge, 0.55), col, (0.110, 0.108, 0.104))
    col = g.mix(g.mul(g.scratches(0.5), 0.6), col, (0.075, 0.074, 0.072))
    col = g.mix(g.mul(g.cavity(), 0.45), col, (0.055, 0.046, 0.036))
    ro = g.lerp(edge, g.add(0.58, g.step(g.noise(90.0, 4.0), 0.3, 0.7, -0.08, 0.10)), 0.42)
    return col, ro, 0.0, g.mul(g.voronoi(1500.0), 0.00006), None


def wood_ak(g):
    """Fusta laminada vermellosa, envernissada, dels fusells de l'est."""
    return _wood(g, 1, (0.115, 0.036, 0.012), (0.330, 0.125, 0.042), 0.36, varnish=1.3, grime=0.65)


def wood_ak_z(g):
    return _wood(g, 2, (0.115, 0.036, 0.012), (0.320, 0.120, 0.040), 0.40, varnish=1.3, grime=0.65)


def beech(g):
    return _wood(g, 1, (0.150, 0.070, 0.028), (0.330, 0.175, 0.078), 0.46, grime=0.7)


def cord(g):
    return _fabric(g, (0.012, 0.014, 0.022), (0.040, 0.045, 0.062), 0.82, 1100.0, 0.35)


def rayskin(g):
    """Pell de ratlla sota la corda: grans clars i brutícia als racons."""
    v = g.voronoi(900.0)
    col = g.mix(g.step(v, 0.15, 0.5), (0.62, 0.58, 0.48), (0.24, 0.20, 0.15))
    return col, 0.55, 0.0, g.mul(v, -0.0003), None


def paint_yellow(g):
    return _paint(g, (0.560, 0.330, 0.018), chip=0.5, rust=0.0, worn=-0.05)


def paint_red(g):
    return _paint(g, (0.340, 0.024, 0.016), chip=0.5, rust=0.0, worn=-0.05)


def glass(g):
    col = g.mix(g.step(g.noise(20.0, 3.0), 0.3, 0.7), (0.010, 0.016, 0.030), (0.030, 0.022, 0.045))
    return col, g.step(g.noise(70.0, 5.0), 0.45, 0.75, 0.05, 0.22), 0.0, 0.0, None


BUILDERS = {
    "parkerized": parkerized, "blade_steel": blade_steel, "polished": polished, "hamon": hamon, "polymer": polymer,
    "wood_ak": wood_ak, "wood_ak_z": wood_ak_z, "beech": beech, "cord": cord, "rayskin": rayskin,
    "paint_yellow": paint_yellow, "paint_red": paint_red, "glass": glass,
    "blued": blued, "blued_dark": blued_dark, "steel": steel, "steel_dark": steel_dark,
    "galvanized": galvanized, "rusty": rusty, "rebar": rebar, "rusty_barrel": rusty_barrel, "weld": weld_mat,
    "brass": brass, "copper": copper, "walnut": walnut, "walnut_checker": walnut_checker,
    "walnut_y": walnut_y, "walnut_y_checker": walnut_y_checker, "pine_rough": pine_rough,
    "sawn_wood": sawn_wood, "ash_bat": ash_bat, "cloth_tape": cloth_tape,
    "canvas_tape": canvas_tape, "rope": rope, "leather": leather, "rubber": rubber,
    "paint_crowbar": paint_crowbar, "paint_black": paint_black, "paint_green": paint_green,
    "ceramic": ceramic, "black": black, "plasma": plasma, "dial": dial,
}


def make_material(name):
    mat = bpy.data.materials.get(name)
    if mat is not None:
        return mat
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    g = Graph(nt)
    col, ro, met, h, em = BUILDERS[name](g)
    out = g.new("ShaderNodeOutputMaterial")
    out.name = "Out"
    # Normal: relleu fi més les arestes arrodonides de tota la peça.
    bevel = g.new("ShaderNodeBevel", samples=6)
    bevel.inputs["Radius"].default_value = 0.00035
    bump = g.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value = 1.0
    bump.inputs["Distance"].default_value = 1.0
    g.link(h, bump.inputs["Height"])
    g.link(bevel.outputs[0], bump.inputs["Normal"])
    bsdf = g.new("ShaderNodeBsdfPrincipled")
    bsdf.name = "Render"
    g.link(col, bsdf.inputs["Base Color"])
    g.link(ro, bsdf.inputs["Roughness"])
    g.link(met, bsdf.inputs["Metallic"])
    g.link(bump.outputs[0], bsdf.inputs["Normal"])
    if em is not None:
        g.link(em, bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = 2.0
    orm = g.new("ShaderNodeCombineColor")
    g.link(g.ao(0.045, samples=16), orm.inputs[0])
    g.link(ro, orm.inputs[1])
    g.link(met, orm.inputs[2])
    for label, value in (("albedo", col), ("orm", orm.outputs[0]),
                         ("emission", em if em is not None else (0.0, 0.0, 0.0))):
        e = g.new("ShaderNodeEmission")
        e.name = label
        g.link(value, e.inputs["Color"])
    return mat


def output_mode(mat, mode):
    nt = mat.node_tree
    node = nt.nodes["Render" if mode in ("render", "normal") else mode]
    nt.links.new(node.outputs[0], nt.nodes["Out"].inputs["Surface"])
