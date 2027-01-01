"""Mòduls que encaixen: per muntar edificis transitables i carrers a mida.

REGLES DE LA GRAELLA (coordenades de Godot, amb y amunt)
--------------------------------------------------------
- Tram (`BAY`) de 4,0 m, planta (`STOREY`) de 3,2 m i paret (`THICK`) de 0,30 m.
- **Parets** (`KC_ModMur*`, `KC_ModPersiana`): l'origen és al mig de la base, al pla
  de FORA. La paret va de x = -2 a x = +2, d'y = 0 a y = 3,2 i cap endins fins a
  z = -0,30. Els caps són plans, sense bisell: dos trams de costat no fan junta.
  Un edifici de `n` × `m` trams centrat a C té les parets de davant a C.z + 2m amb
  gir 0, les de darrere a C.z - 2m amb gir 180, les de llevant a C.x + 2n amb gir 90
  i les de ponent a C.x - 2n amb gir -90. Les plantes es repeteixen cada 3,2 m.
- **Pilar de cantonada**: l'origen és a l'aresta de fora. Amb gir 0 va a la
  cantonada de davant i ponent (x mínima, z màxima); a les altres, 90, 180 i -90
  en sentit antihorari vist de dalt. Tapa la trobada de les dues parets.
- **Forjats** (`KC_ModForjat*`, `KC_ModCoberta`): cobreixen una casella de 4 × 4. L'origen
  és al mig de la vora de davant i la casella va cap enrere (z = 0 a -4). Es posen a
  l'alçada de la planta: el paviment queda 2 cm per sobre i el gruix, per sota.
- **Escala**: ocupa una casella, puja una planta sencera i s'hi entra per davant a
  l'esquerra. A la planta de dalt, a la mateixa casella, hi va `KC_ModForjatEscala`.
- **Coronament**: `KC_ModAmpit` es posa com una paret, damunt de l'última planta, o bé
  `KC_ModTeulada` (de la façana al carener, 4 m), `KC_ModCarener` a la línia del
  carener (1,5 m més amunt) i `KC_ModTester` (8 m) als costats.
- **Voreres**: l'origen és al mig de la cara de fora de la vorada i van 2 m cap
  enrere. La cantonada té l'origen al vèrtex de fora i ocupa x = 0..2, z = 0..-2.
- **Tàpies i murs**: com les parets. La tàpia porta el pilar al cap esquerre: l'última
  de la filera es tanca amb una reixa o amb una altra tàpia girada.
"""
from city_parts import *  # noqa: F401,F403
import bmesh

BAY, STOREY, THICK = 4.0, 3.2, 0.30
HALF = BAY / 2
LINING, SKIRT = "MAT_RuinPlaster", "MAT_KcPlanksGrey"
SPLIT = 0.18  # gruix de la fulla de fora; la resta és el revestiment de dins
RISE = 1.5    # pujada de la teulada en un tram de fondària

_plain_masks = L.vertex_masks
# Començaments de nom de les peces que es posen de costat; altres kits n'hi afegeixen.
SEAMLESS = ["KC_Mod"]


def _even_masks(obj, edge_scale=1.0):
    """Als mòduls, la brutícia i el to del vèrtex no poden dependre de x: el cap d'una
    peça ha de lligar amb el començament de la següent."""
    _plain_masks(obj, edge_scale)
    if not obj.name.startswith(tuple(SEAMLESS)):
        return
    attr = obj.data.color_attributes["Col"].data
    top = max(v.co.z for v in obj.data.vertices)
    for v in obj.data.vertices:
        r, _g, _b, a = attr[v.index].color
        low = max(0.0, 1.0 - max(0.0, v.co.z) / (max(top, 0.5) * 0.24))
        attr[v.index].color = (r, 0.19 + low * 0.5, 0.5, a)


L.vertex_masks = _even_masks


def _loosen(obj, test=lambda q: True, drop=None):
    """Separa les cares que compleixen `test` (el desgast d'aresta no hi arriba) i esborra
    les de `drop`."""
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    # Una cara solta no té ni dins ni fora: es desa cap on mira perquè `L.join` ho respecti
    bm.normal_update()
    facing = bm.faces.layers.float_vector.new(L.FACING)
    for q in bm.faces:
        q[facing] = q.normal
    if drop:
        bmesh.ops.delete(bm, geom=[q for q in bm.faces if drop(q)], context="FACES")
    for q in [q for q in bm.faces if test(q)]:
        bmesh.ops.split(bm, geom=[q])
    bm.to_mesh(obj.data)
    bm.free()
    return obj


def slab(size, loc, mat):
    """Caixa de cantells nets que no agafa desgast: per a peces que es toquen."""
    return add(_loosen(L.box(size, loc, mat_name=mat, bevel=0.0)))


def shell(holes=(), z1=STOREY, u0=-HALF, u1=HALF, lining=LINING, skirting=True):
    """Paret de dues fulles: arrebossat a fora i guix a dins, amb els forats de debò."""
    for o0, o1, mat, hidden in ((-SPLIT, 0.0, WALL, -SPLIT), (-THICK, -SPLIT, lining, -SPLIT)):
        obj = wall("s", u0, u1, 0.0, z1, o0, o1, mat, holes, bevel=0.0)

        def edge(q, k, v):
            return all(abs(p.co[k] - v) < 1e-4 for p in q.verts)
        _loosen(obj, lambda q: edge(q, 0, u0) or edge(q, 0, u1) or edge(q, 2, 0.0) or edge(q, 2, z1), lambda q: edge(q, 1, -hidden))
        kit_bevel(obj)
        L._shade(obj, 32.0)
        add(obj)
    if skirting:
        cuts = sorted([(h[0] - h[2] / 2, h[0] + h[2] / 2) for h in holes if h[1] - h[3] / 2 < 0.05])
        x = u0
        for a, b in cuts + [(u1, u1)]:
            if a - x > 0.02:
                slab((a - x, 0.02, 0.11), ((a + x) / 2, THICK + 0.009, 0.075), SKIRT)
            x = b


def kit_bevel(obj, width=0.012):
    import kit_lib
    kit_lib._fast_bevel(obj, width, 1)


def band(mat=CONCRETE, z=STOREY - 0.24, u0=-HALF, u1=HALF):
    """Faixa del forjat a la façana: amaga la junta entre plantes."""
    moulding("s", u0, u1, 0.0, z, ((0.028, 0.0), (0.035, 0.012), (0.035, 0.20), (0.0, 0.215)), mat)


def casing(u, z, w, h, sill=True, mat=JOINERY, foot=False):
    """Bastiment de fusta que folra el forat i tapetes per dins."""
    t = 0.045
    for s in (-1, 1):
        f("s", u + s * (w / 2 - t / 2 + 0.004), -THICK / 2 - 0.05, z, t, 0.16, h, mat, 0.004)
        f("s", u + s * (w / 2 + 0.035), -THICK - 0.012, z + 0.02, 0.09, 0.026, h + 0.05, mat, 0.004)
    f("s", u, -THICK / 2 - 0.05, z + h / 2 - t / 2 + 0.004, w - 2 * t, 0.156, t, mat, 0.004)
    f("s", u, -THICK - 0.014, z + h / 2 + 0.085, w + 0.20, 0.030, 0.09, mat, 0.004)
    if sill:
        f("s", u, 0.01, z - h / 2 - 0.035, w + 0.20, 0.18, 0.08, CONCRETE, 0.012)
        f("s", u, -THICK - 0.02, z - h / 2 - 0.012, w + 0.24, 0.12, 0.035, mat, 0.006)


def piers(holes, h=STOREY):
    """Col·lisions de la paret deixant lliures els forats que arriben a terra."""
    x = -HALF
    for u, z, w, hh in sorted(holes):
        a, b = u - w / 2, u + w / 2
        if z - hh / 2 > 0.3:
            continue
        solid((a - x, THICK, h), ((a + x) / 2, THICK / 2, h / 2))
        solid((w, THICK, h - (z + hh / 2)), (u, THICK / 2, (h + z + hh / 2) / 2))
        x = b
    solid((HALF - x, THICK, h), ((HALF + x) / 2, THICK / 2, h / 2))


@asset("KC_ModMur", "Mòdul · paret llisa", "modul", "comu", budget=2500)
def mur():
    shell()
    band()
    piers([])


@asset("KC_ModMurFinestra", "Mòdul · paret amb finestra", "modul", "comu", budget=2500)
def mur_finestra():
    hole = (0.0, 1.70, 1.40, 1.45)
    shell([hole])
    band()
    u, z, w, h = hole
    casing(*hole)
    # Dues fulles vidriades; a la de la dreta li falta el vidre de dalt.
    for s in (-1, 1):
        c, half = s * (w / 4 - 0.018), w / 2 - 0.055
        for e in (-1, 1):
            f("s", c + e * (half / 2 - 0.025), -0.20, z, 0.05, 0.045, h - 0.10, JOINERY, 0.004)
        for zz in (z - h / 2 + 0.078, z + 0.10, z + h / 2 - 0.078):
            f("s", c, -0.20, zz, half - 0.10, 0.04, 0.05, JOINERY, 0.004)
        f("s", c, -0.20, z - 0.27, half - 0.10, 0.006, 0.70, "MAT_CarGlass", 0.0)
        if s < 0:
            f("s", c, -0.20, z + 0.375, half - 0.10, 0.006, 0.50, "MAT_CarGlass", 0.0)
        else:
            add(flat("s", [(c - 0.25, z + 0.13), (c + 0.02, z + 0.13), (c - 0.12, z + 0.24), (c - 0.25, z + 0.46)], -0.203, -0.197, "MAT_CarGlass"))
    piers([])
    anchor("light", (0, 0.6, 1.9), 180)


@asset("KC_ModMurPorta", "Mòdul · paret amb porta", "modul", "comu", budget=2500)
def mur_porta():
    hole = (0.0, 1.16, 1.24, 2.32)
    shell([hole])
    band()
    casing(*hole, sill=False)
    for s in (-1, 1):
        f("s", s * 0.725, 0.0, 1.18, 0.20, 0.07, 2.36, CONCRETE, 0.012)
    f("s", 0, 0.006, 2.446, 1.80, 0.09, 0.24, CONCRETE, 0.015)
    f("s", 0, 0.02, 0.012, 1.34, 0.50, 0.045, STONE, 0.010)
    # Tarja amb barrots sobre el llindar i número de la casa
    f("s", 1.10, 0.012, 2.0, 0.22, 0.02, 0.15, "MAT_KcSignBlue", 0.003)
    text("14", (1.10, -0.021, 1.955), 0.085, "MAT_KcSignWhite", 0.006)
    wall_lamp("s", -1.15, 0.0, 2.35)
    piers([hole])
    anchor("door", (0, 0, 0), 0, 1.15, 2.27)


@asset("KC_ModMurBotiga", "Mòdul · paret amb aparador obert", "modul", "comu", budget=2500)
def mur_botiga():
    hole = (0.0, 1.32, 3.10, 2.64)
    shell([hole])
    band()
    for s in (-1, 1):
        f("s", s * 1.505, -0.08, 1.32, 0.10, 0.10, 2.63, "MAT_KcMetalGrey", 0.006)
        f("s", s * 1.65, 0.0, 1.33, 0.21, 0.08, 2.66, CONCRETE, 0.012)
    f("s", 0, -0.10, 2.545, 2.92, 0.17, 0.18, "MAT_KcMetalGrey", 0.012)
    add(blind("s", 0, -0.07, 2.47, 2.90, 0.34, "MAT_KcMetalGrey", 0.085))
    f("s", 0, 0.01, 0.014, 3.4, 0.42, 0.05, STONE, 0.010)
    signboard("s", 0, 0.0, 2.80, 2.7, 0.27, "COMESTIBLES", size=0.15)
    # Aparador baix a la meitat esquerra: l'altra és el pas
    f("s", -0.72, -0.13, 0.36, 1.46, 0.12, 0.64, "MAT_KcTileGreen", 0.010)
    f("s", -0.72, -0.13, 0.70, 1.50, 0.20, 0.06, STONE, 0.010)
    f("s", 0.02, -0.13, 1.61, 0.05, 0.05, 1.76, "MAT_KcMetalGrey", 0.004)
    f("s", -0.72, -0.13, 1.60, 1.42, 0.006, 1.72, "MAT_CarGlass", 0.0)
    piers([hole])
    solid((1.5, 0.2, 2.45), (-0.72, 0.13, 1.25))
    anchor("door", (0.76, 0, 0), 0, 1.4, 2.4)
    anchor("sign", (0, -0.08, 2.80))


@asset("KC_ModMurBalco", "Mòdul · paret amb balcó", "modul", "comu", budget=2500)
def mur_balco():
    hole = (0.0, 1.19, 1.30, 2.34)
    shell([hole])
    band()
    casing(*hole, sill=False)
    for s in (-1, 1):
        f("s", s * 0.755, 0.0, 1.21, 0.20, 0.07, 2.38, CONCRETE, 0.012)
    f("s", 0, 0.006, 2.474, 1.86, 0.09, 0.22, CONCRETE, 0.015)
    # Fulles de llibret obertes cap endins, contra els brancals
    for s in (-1, 1):
        f("w" if s > 0 else "e", 0.60, s * (0.66 if s < 0 else -0.66) - 0.0, 1.18, 0.56, 0.035, 2.20, JOINERY, 0.005)
        for zz in (0.62, 1.68):
            f("w" if s > 0 else "e", 0.60, (-0.66 if s < 0 else -0.66) + 0.022, zz, 0.40, 0.016, 0.86, JOINERY, 0.006)
    balcony("s", 0, 0.0, 0.02, 2.30, 0.80, CONCRETE, gap=0.135)
    pot(-0.85, -0.55, 0.02, 0.12)
    piers([hole])
    anchor("balcony", (0, 0, 0.02), 0, 1.2, 2.3)


def _fall(seed, extra=0.0):
    rng = Random(seed)
    us = [-HALF + BAY * i / 18 for i in range(19)]
    hs = {}
    for i, u in enumerate(us):
        t = i / 18
        h = 3.2 if t < 0.16 else 3.2 - 2.75 * ((t - 0.16) / 0.84) ** 0.8 + rng.uniform(-0.16, 0.16) + extra
        hs[round(u, 4)] = min(3.2, max(0.12, round(h / 0.075) * 0.075)) - 0.1
    return (lambda u: hs[min(hs, key=lambda k: abs(k - u))]), us[1:-1]


@asset("KC_ModMurTrencat", "Mòdul · paret esfondrada", "ruina", "comu", budget=2500)
def mur_trencat():
    for o0, o1, mat, extra in ((-0.10, 0.0, WALL, 0.0), (-0.235, -0.10, "MAT_RuinBrick", 0.09), (-THICK, -0.235, LINING, -0.12)):
        top, marks = _fall(6, extra)
        obj = wall("s", -HALF, HALF, 0.0, 0.1, o0, o1, mat, (), top, 0.0, marks)
        _loosen(obj, lambda q: all(abs(p.co.x + HALF) < 1e-4 for p in q.verts) or all(abs(p.co.z) < 1e-4 for p in q.verts))
        add(obj)
    moulding("s", -HALF, -1.35, 0.0, STOREY - 0.24, ((0.028, 0.0), (0.035, 0.012), (0.035, 0.20), (0.0, 0.215)), CONCRETE)
    rng = Random(8)
    debris(1.25, -0.45, 0.80, 0.30, 5, 6, ("MAT_RuinBrick", "MAT_RuinPlaster"), -0.05, collide=False)
    debris(1.0, 0.85, 0.75, 0.26, 9, 4, ("MAT_RuinBrick", "MAT_RuinPlaster"), -0.05, collide=False)
    for i in range(9):
        box((0.25, 0.12, 0.065), (rng.uniform(-0.3, 1.9), rng.choice((-1, 1)) * rng.uniform(0.3, 1.1) - 0.1, 0.045), "MAT_RuinBrick", 0.004,
            (rng.uniform(-.2, .2), 0, rng.random() * 3), 1)
    for a, b, h in ((-2.0, -0.7, 2.6), (-0.7, 0.6, 1.5), (0.6, 2.0, 0.6)):
        solid((b - a, THICK, h), ((a + b) / 2, THICK / 2, h / 2))


@asset("KC_ModPilar", "Mòdul · pilar de cantonada", "modul", "comu", prop=True, budget=800)
def pilar():
    a, b = -0.045, 0.40
    add(_loosen(L.box((b - a, b - a, STOREY), ((a + b) / 2, (a + b) / 2, STOREY / 2), mat_name=CONCRETE, bevel=0.0),
                lambda q: abs(q.normal.z) > 0.9))
    c = (a + b) / 2
    kit_bevel(P[-1], 0.02)
    L._shade(P[-1], 32.0)
    box((b - a + 0.05, b - a + 0.05, 0.30), (c, c, 0.151), TRIM, 0.015)
    box((b - a + 0.03, b - a + 0.03, 0.10), (c, c, STOREY - 0.31), CONCRETE, 0.012)
    solid((b - a, b - a, STOREY), (c, c, STOREY / 2))


# --- Forjats i escala ---------------------------------------------------------

GAP = 0.003  # mitja junta: així el cantell queda amagat dins la paret
TOP, BOTTOM = 0.02, -0.23


def _ribs(y0, y1, xs=(-1.5, -0.5, 0.5, 1.5)):
    for x in xs:
        slab((0.16, y1 - y0, 0.07), (x, (y0 + y1) / 2, BOTTOM + 0.012), LINING)


@asset("KC_ModForjat", "Mòdul · forjat de 4 × 4", "modul", "comu", budget=1200)
def forjat():
    w = BAY - 2 * GAP
    slab((w, w, 0.19), (0, HALF, -0.10), CONCRETE)
    slab((w, w, 0.025), (0, HALF, TOP - 0.0125), "MAT_CivicTerrazzo")
    slab((w, w, 0.03), (0, HALF, BOTTOM + 0.034), LINING)
    _ribs(0.32, 3.68)
    solid((BAY, BAY, 0.25), (0, HALF, TOP - 0.125))


@asset("KC_ModCoberta", "Mòdul · terrat pla de 4 × 4", "modul", "comu", budget=1600)
def coberta():
    w = BAY - 2 * GAP
    slab((w, w, 0.19), (0, HALF, -0.10), CONCRETE)
    slab((w, w, 0.03), (0, HALF, TOP - 0.015), ASPHALT)
    slab((w, w, 0.03), (0, HALF, BOTTOM + 0.034), LINING)
    _ribs(0.32, 3.68)
    # Solapes de la tela asfàltica i un respirador
    for x in (-1.0, 0.0, 1.0):
        slab((0.12, w - 0.02, 0.008), (x, HALF, TOP + 0.004), "MAT_Charcoal")
    turn([(0.10, 0), (0.10, 0.03), (0.055, 0.05), (0.055, 0.42), (0, 0.42)], ZINC, (0.6, 2.6, TOP), segs=12)
    turn([(0, 0.46), (0.12, 0.44), (0.12, 0.47), (0, 0.54)], ZINC, (0.6, 2.6, TOP), segs=12)
    box((0.02, 0.10, 0.10), (0.6, 2.6, TOP + 0.44), ZINC, 0.0)
    solid((BAY, BAY, 0.25), (0, HALF, TOP - 0.125))


def _plate(cells, n, z0, z1, mat, rng_seed, jitter):
    """Placa feta amb les caselles `cells` d'una graella n × n; el trencat, irregular."""
    rng = Random(rng_seed)
    size = (BAY - 2 * GAP) / n
    bm, verts = bmesh.new(), {}
    moved = {}

    def at(i, j, z):
        inside = 0 < i < n and 0 < j < n
        broken = inside and not all((a, b) in cells for a in (i - 1, i) for b in (j - 1, j))
        if (i, j) not in moved:
            moved[(i, j)] = (rng.uniform(-jitter, jitter), rng.uniform(-jitter, jitter)) if broken else (0, 0)
        if (i, j, z) not in verts:
            dx, dy = moved[(i, j)]
            k = 1.0 if z == z1 else 0.6
            verts[(i, j, z)] = bm.verts.new((-HALF + GAP + i * size + dx * k, GAP + j * size + dy * k, z))
        return verts[(i, j, z)]
    for i, j in sorted(cells):
        q = ((i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1))
        bm.faces.new([at(a, b, z1) for a, b in q])
        bm.faces.new([at(a, b, z0) for a, b in reversed(q)])
        for near, a, b in (((i, j - 1), q[0], q[1]), ((i + 1, j), q[1], q[2]), ((i, j + 1), q[2], q[3]), ((i - 1, j), q[3], q[0])):
            if near not in cells:
                bm.faces.new((at(*a, z0), at(*b, z0), at(*b, z1), at(*a, z1)))
    obj = new_object(bm, "Placa", mat)
    L._shade(obj, 25.0)
    return add(_loosen(obj))


@asset("KC_ModForjatTrencat", "Mòdul · forjat esfondrat", "ruina", "comu", budget=2500)
def forjat_trencat():
    n = 8
    hole = {(4, 2), (5, 2), (3, 3), (4, 3), (5, 3), (6, 3), (3, 4), (4, 4), (5, 4), (6, 4), (7, 4), (4, 5), (5, 5), (6, 5), (7, 5), (6, 6), (7, 6), (7, 3)}
    every = {(i, j) for i in range(n) for j in range(n)}
    ring_ = {(i + a, j + b) for i, j in hole for a in (-1, 0, 1) for b in (-1, 0, 1)}
    _plate(every - hole, n, -0.195, -0.005, CONCRETE, 3, 0.11)
    _plate(every - (ring_ - {(2, 2), (6, 7), (3, 6), (2, 5)}), n, -0.0049, TOP, "MAT_CivicTerrazzo", 4, 0.13)
    _plate(every - hole - {(2, 4), (3, 5), (5, 6)}, n, BOTTOM + 0.019, -0.1951, LINING, 5, 0.12)
    _ribs(0.32, 3.68, (-1.5,))
    _ribs(0.32, 1.25, (-0.5, 0.5, 1.5))
    slab((0.16, 0.7, 0.07), (-0.5, 3.3, BOTTOM + 0.012), LINING)
    rng = Random(12)
    for i in range(7):
        x = -0.35 + i * 0.31
        y = 1.1 + 0.25 * (i in (0, 1, 6))
        bend = rng.uniform(0.35, 0.75)
        pipe([(x, y, -0.10), (x + 0.02, y + bend * 0.6, -0.12), (x + rng.uniform(-.12, .12), y + bend, -0.16 - rng.uniform(0.1, 0.45))], 0.008, RUST, 0.12, 5, 2)
    for i in range(4):
        y = 1.75 + i * 0.32
        pipe([(-0.55, y, -0.09), (-0.2, y + 0.03, -0.12), (0.05 + rng.uniform(0, .25), y + rng.uniform(-.1, .1), -0.3 - rng.random() * 0.2)], 0.008, RUST, 0.12, 5, 2)
    for size, loc in (((1.45, BAY, 0.25), (-1.275, HALF)), ((2.55, 1.0, 0.25), (0.725, 0.5)), ((1.5, 0.55, 0.25), (0.2, 3.72))):
        solid(size, (*loc, TOP - 0.125))


WELL = (-1.30, 1.30, 0.62, 3.66)


@asset("KC_ModForjatEscala", "Mòdul · forjat amb forat d'escala", "modul", "comu", budget=2500)
def forjat_escala():
    x0, x1, y0, y1 = WELL
    e = HALF - GAP
    parts = (((x0 + e), 4.0 - 2 * GAP, (x0 - e) / 2, HALF), ((e - x1), 4.0 - 2 * GAP, (x1 + e) / 2, HALF),
             (x1 - x0, y0 - GAP, 0.0, (y0 + GAP) / 2), (x1 - x0, 4.0 - GAP - y1, 0.0, (y1 + 4.0 - GAP) / 2))
    for w, d, x, y in parts:
        slab((w, d, 0.19), (x, y, -0.10), CONCRETE)
        slab((w, d, 0.025), (x, y, TOP - 0.0125), "MAT_CivicTerrazzo")
        slab((w, d, 0.03), (x, y, BOTTOM + 0.034), LINING)
        solid((w, d, 0.25), (x, y, TOP - 0.125))
    _ribs(0.32, 3.68, (-1.62, 1.62))
    # Barana: l'arribada de l'escala és davant a la dreta, i queda lliure
    for a, b in (((x0 - 0.06, y0 - 0.06), (x0 - 0.06, y1 + 0.06)), ((x0 - 0.06, y0 - 0.06), (0.0, y0 - 0.06))):
        railing(P, a, b, TOP, IRON, 0.95, 0.15, 1.6)
    solid((0.08, y1 - y0, 1.0), (x0 - 0.06, (y0 + y1) / 2, TOP + 0.5))
    solid((-x0, 0.08, 1.0), (x0 / 2, y0 - 0.06, TOP + 0.5))


@asset("KC_ModEscala", "Mòdul · escala de dos trams", "modul", "comu", budget=4000)
def escala():
    n, run = 9, 0.265
    rise = STOREY / (2 * n)
    y0, w = 0.66, 1.18
    yl = y0 + run * (n - 1)
    mid = STOREY / 2

    def flight(x, start, sign, base):
        """Llosa inclinada i esglaons en un sol perfil dentat."""
        prof = []
        for i in range(n - 1):
            y = start + sign * run * i
            prof += [(y, base + rise * i + (0.0 if i else 0.0)), (y, base + rise * (i + 1))]
        end = start + sign * run * (n - 1)
        prof += [(end, base + rise * (n - 1)), (end, base + rise * (n - 1) - 0.20), (start + sign * 0.12, max(base - 0.12, 0.0))]
        add(loft([[(xx, y, z) for y, z in prof] for xx in (x - w / 2, x + w / 2)], "Tram", CONCRETE))
        for i in range(n - 1):
            y = start + sign * run * (i + 0.5)
            z = base + rise * (i + 1)
            box((w + 0.03, run + 0.025, 0.035), (x, y - sign * 0.012, z + 0.0155), STONE, 0.008, segs=1)
            # Dues capses per graó: mig graó és prou baix per pujar-lo caminant
            for k in (0, 1):
                hh = 0.10
                solid((w, run / 2, hh), (x, y + sign * run * (k * 0.5 - 0.25), z + (k * 0.5 - 0.25) * rise + 0.033 - hh / 2))

        def rail(xx):
            a, b = (xx, start + sign * 0.10, base + rise), (xx, end - sign * 0.02, base + rise * (n - 1) + 0.03)
            up = Vector((0, 0, 0.92))
            add(bar3(Vector(a) + up, Vector(b) + up, 0.055, 0.04, JOINERY, 0.008))
            m = 8
            for i in range(m + 1):
                q = Vector(a).lerp(Vector(b), i / m)
                add(bar3(q - Vector((0, 0, 0.05)), q + up, 0.03 if i in (0, m) else 0.016, 0.03 if i in (0, m) else 0.016, IRON, 0.0))
        return rail
    left = flight(-0.65, y0, 1, 0.0)
    right = flight(0.65, yl, -1, mid)
    left(-0.10)
    right(0.10)
    # Replà i últim graó, a ras del forjat de dalt
    yb = 3.70
    box((2.52, yb - yl, 0.20), (0, (yl + yb) / 2, mid - 0.10), CONCRETE, 0.01)
    box((2.55, yb - yl + 0.02, 0.035), (0, (yl + yb) / 2 - 0.012, mid + 0.0155), STONE, 0.008, segs=1)
    solid((2.52, yb - yl, 0.20), (0, (yl + yb) / 2, mid - 0.07))
    for x in (-1.12, 1.12):
        box((0.16, 0.16, mid - 0.2), (x, 3.52, (mid - 0.2) / 2 + 0.002), CONCRETE, 0.012)
        solid((0.16, 0.16, mid - 0.2), (x, 3.52, (mid - 0.2) / 2))
    solid((0.10, yl - y0, 0.9), (0.0, (y0 + yl) / 2, 2.5))
    box((1.16, 0.10, 0.22), (0.65, 0.665, STOREY - 0.115), CONCRETE, 0.008)
    anchor("climb", (-0.65, y0, 0.0), 0, w, STOREY)


# --- Coronaments --------------------------------------------------------------

@asset("KC_ModAmpit", "Mòdul · ampit de terrat", "modul", "comu", budget=800)
def ampit():
    h = 0.95
    obj = wall("s", -HALF, HALF, 0.0, h, -0.24, 0.0, WALL, bevel=0.0)
    add(_loosen(obj, lambda q: abs(q.normal.x) > 0.9 or abs(q.normal.z) > 0.9))
    moulding("s", -HALF, HALF, 0.0, 0.0, ((0.05, 0.0), (0.12, 0.06), (0.14, 0.13), (0.10, 0.16), (0.0, 0.17)), CONCRETE)
    ring_ = [(0.05, h - 0.01), (0.06, h + 0.06), (-0.12, h + 0.095), (-0.30, h + 0.06), (-0.29, h - 0.01)]
    add(loft([[place("s", u, o, z) for o, z in ring_] for u in (-HALF, HALF)], "Cavallet", CONCRETE))
    f("s", 0.9, -0.255, 0.16, 0.22, 0.05, 0.22, ZINC, 0.006)
    solid((BAY, 0.24, h + 0.09), (0, 0.12, (h + 0.09) / 2))


@asset("KC_ModTeulada", "Mòdul · vessant de teula", "modul", "comu", budget=2500)
def teulada():
    slope = RISE / BAY
    lift = 0.16
    e, r = (-0.42, lift - 0.42 * slope), (BAY - 0.002, lift + RISE)
    tiles(P, (-HALF, e[0], e[1]), (HALF, e[0], e[1]), (-HALF, r[0], r[1]), (HALF, r[0], r[1]), 7, 0.0, True, False)
    for i in range(5):
        x = -1.6 + i * 0.8
        add(bar3((x, e[0] + 0.03, e[1] - 0.155), (x, r[0], r[1] - 0.155), 0.10, 0.13, TIMBER, 0.0))
    f("s", 0, -0.15, 0.03, BAY - 0.004, 0.14, 0.05, TIMBER, 0.0)
    for i in range(4):
        y0, y1 = i, i + 1.0
        z = lift + slope * (i + 0.5)
        solid((BAY, 1.0, 0.45), (0, i + 0.5, z - 0.15))


@asset("KC_ModCarener", "Mòdul · carener de teula", "modul", "comu", prop=True, budget=800)
def carener():
    n = 10
    for i in range(n):
        a = -HALF + BAY * i / n
        rings = []
        for x, r in ((a - 0.03 * (i > 0), 0.165), (a + BAY / n, 0.140)):
            rings.append([(x, r * cos(pi * k / 8), r * 0.85 * sin(pi * k / 8) + 0.10) for k in range(9)])
        obj = add(loft(rings, "Teula", ROOF))
        L._shade(obj, 40.0)
    box((BAY - 0.004, 0.16, 0.16), (0, 0, 0.085), "MAT_KcAdobe", 0.0)
    solid((BAY, 0.3, 0.25), (0, 0, 0.13))


@asset("KC_ModTester", "Mòdul · tester de teulada de 8 m", "modul", "comu", budget=1500)
def tester():
    def top(u):
        return RISE * (1 - abs(u) / 4.0)
    marks = [u * 0.5 for u in range(-7, 8)]
    obj = wall("s", -4.0, 4.0, 0.0, 0.03, -THICK, 0.0, WALL, (), top, 0.0, marks)
    add(_loosen(obj, lambda q: abs(q.normal.z) > 0.8 or abs(q.normal.x) > 0.9))
    turn([(0.0, 0), (0.24, 0), (0.24, 0.05), (0.17, 0.06), (0.17, 0.02), (0, 0.02)], CONCRETE, (0, -0.0, 0.78), (pi / 2, 0, 0), 20)
    for i in range(3):
        f("s", 0, 0.03, 0.69 + i * 0.09, 0.30, 0.03, 0.025, DARK, 0.0)
    for s in (-1, 1):
        for i in range(4):
            u, h = s * (0.5 + i), top(0.5 + i)
            solid((1.0, THICK, h), (u, THICK / 2, h / 2))


@asset("KC_ModTendal", "Mòdul · tendal de botiga", "modul", "comu", prop=True, budget=2500)
def tendal():
    # Lona pròpia: la de `awning` penja prou perquè els braços la travessin
    def cloth(a, b):
        x = (a - 0.5) * 3.6
        return place("s", x, 0.03 + 1.25 * b, 0.80 - 0.50 * b - 0.035 * sin(pi * b) * (0.6 + 0.4 * cos(x * tau / 1.2)))
    sheet(cloth, 18, 6, 0.008, CLOTH)
    sheet(lambda a, b: place("s", (a - 0.5) * 3.6, 1.283 + 0.02 * sin(a * tau * 7) * b, 0.30 - 0.22 * b * (0.8 + 0.2 * cos(a * tau * 9))), 36, 2, 0.006, CLOTH)
    for s in (-1, 1):
        for z0, z1 in ((0.05, 0.27), (0.62, 0.262)):
            pipe([place("s", s * 1.75, 0.0, z0), place("s", s * 1.75, 1.27, z1 - 0.01)], 0.014, IRON, segs=6)
    f("s", 0, 0.03, 0.82, 3.66, 0.07, 0.09, "MAT_KcMetalGrey", 0.008)
    for s in (-1, 1):
        f("s", s * 1.75, 0.012, 0.42, 0.07, 0.024, 0.86, IRON, 0.004)
    f("s", 0, 1.262, 0.268, 3.58, 0.03, 0.03, IRON, 0.004)
    solid((3.66, 0.08, 0.10), (0, -0.03, 0.82))


# --- Carrer -------------------------------------------------------------------

DEEP, HIGH = 2.0, 0.12


def _kerb(x0, x1, stones=4, seed=0):
    rng = Random(seed)
    for i in range(stones):
        a, b = x0 + (x1 - x0) * i / stones, x0 + (x1 - x0) * (i + 1) / stones
        g0, g1 = 0.002 if i == 0 else 0.004, 0.002 if i == stones - 1 else 0.004
        box((b - a - g0 - g1, 0.16, HIGH + 0.10), ((a + g0 + b - g1) / 2, 0.08, HIGH / 2 - 0.05 + rng.uniform(-0.002, 0.002)), STONE_DARK, 0.016)


def _flags(x0, x1, y0, y1, nx, ny, seed, broken=0.0):
    """Lloses soltes sobre un llit de morter; `broken`, la part trencada o que falta."""
    rng = Random(seed)
    w, d = (x1 - x0) / nx, (y1 - y0) / ny
    for j in range(ny):
        for i in range(nx):
            c = (x0 + w * (i + 0.5), y0 + d * (j + 0.5))
            fate = rng.random() if broken and 0 < i < nx - 1 else 1.0
            if fate < broken * 0.4:
                continue
            if fate < broken:
                # Partida en dos trossos enfonsats de manera desigual
                cut = rng.uniform(0.35, 0.65)
                skew = rng.uniform(-0.16, 0.16)
                for s, (a0, a1) in ((-1, (0.0, cut)), (1, (cut, 1.0))):
                    g = 0.012
                    pts = [(-0.5 + a0 + (skew if a0 else 0) * -1, -0.5), (-0.5 + a1 + (skew if a1 < 1 else 0) * -1, -0.5),
                           (-0.5 + a1 + (skew if a1 < 1 else 0), 0.5), (-0.5 + a0 + (skew if a0 else 0), 0.5)]
                    add(L.prism_xy([(x * (w - g), y * (d - g)) for x, y in pts], -0.03, 0.03, TRIM, 0.004, (c[0], c[1], HIGH - 0.040 + rng.uniform(-0.012, 0.012)),
                                   (rng.uniform(-.05, .05), rng.uniform(-.05, .05), 0)))
                continue
            tilt = 0.012 if broken else 0.003
            add(L.box((w - 0.008, d - 0.008, 0.06), (*c, HIGH - 0.032 + rng.uniform(-0.002, 0.002)), (rng.uniform(-tilt, tilt), rng.uniform(-tilt, tilt), 0), TRIM, 0.007, 1))


def _bed(mat="MAT_KcConcreteStained", top=HIGH - 0.016):
    slab((BAY - 0.002, DEEP - 0.17, top + 0.10), (0, 0.16 + (DEEP - 0.17) / 2, (top - 0.10) / 2), mat)
    solid((BAY, DEEP, HIGH), (0, DEEP / 2, HIGH / 2))


@asset("KC_ModVorera", "Mòdul · vorera amb vorada", "modul", "comu", prop=True, budget=2500)
def vorera():
    _kerb(-HALF, HALF, 4, 1)
    _bed()
    _flags(-HALF, HALF, 0.165, DEEP - 0.01, 8, 4, 2)


@asset("KC_ModVoreraTrencada", "Mòdul · vorera malmesa", "modul", "comu", prop=True, budget=3000)
def vorera_trencada():
    _kerb(-HALF, HALF, 4, 5)
    _bed("MAT_KcEarth", HIGH - 0.05)
    _flags(-HALF, HALF, 0.165, DEEP - 0.01, 8, 4, 7, 0.42)
    rng = Random(4)
    for i in range(14):
        x, y = rng.uniform(-1.5, 1.5), rng.uniform(0.3, 1.8)
        s = rng.uniform(0.04, 0.09)
        add(chunk(rng, (s, s, s * 0.6), TRIM, (x, y, HIGH - 0.035)))
    for i in range(7):
        x, y = rng.uniform(-1.6, 1.6), rng.choice((0.17, 0.62, 1.08, 1.53)) + rng.uniform(-.02, .02)
        for k in range(5):
            a = rng.random() * tau
            pipe([(x, y, HIGH - 0.04), (x + 0.03 * cos(a), y + 0.03 * sin(a), HIGH + 0.06), (x + 0.10 * cos(a), y + 0.10 * sin(a), HIGH + rng.uniform(0.06, 0.17))], 0.005, "MAT_KcDryLeaf", 0.03, 3, 1, 0.001)


@asset("KC_ModVoreraCantonada", "Mòdul · cantonada de vorera", "modul", "comu", prop=True, budget=2500)
def vorera_cantonada():
    # Un quart de rodona amb el centre a la cantonada de dins (2, 2)
    n = 8

    def wedge(r0, r1, a0, a1, z0, z1, mat, bevel=0.007, gap=0.004):
        pts = []
        for r, aa in ((r1, (a0, (a0 + a1) / 2, a1)), (r0, (a1, (a0 + a1) / 2, a0))):
            g = gap / max(r, 0.04)
            for k, a in enumerate(aa):
                a = a + (g if a == a0 else -g if a == a1 else 0)
                q = (DEEP - (r - gap * (1 if r == r1 else -1)) * cos(a), DEEP - (r - gap * (1 if r == r1 else -1)) * sin(a))
                pts.append(q)
        add(L.prism_xy(pts, z0, z1, mat, bevel))
    for i in range(n):
        a0, a1 = pi / 2 * i / n, pi / 2 * (i + 1) / n
        wedge(DEEP - 0.16, DEEP, a0, a1, -0.10, HIGH, STONE_DARK, 0.014)
    for r0, r1, m in ((1.38, 1.835, 7), (0.92, 1.375, 5), (0.46, 0.915, 3), (0.06, 0.455, 2)):
        for i in range(m):
            wedge(r0, r1, pi / 2 * i / m, pi / 2 * (i + 1) / m, HIGH - 0.06, HIGH - 0.002, TRIM, 0.006)
    pts = [(DEEP, DEEP)] + [(DEEP - 1.85 * cos(pi / 2 * i / 8), DEEP - 1.85 * sin(pi / 2 * i / 8)) for i in range(9)]
    add(L.prism_xy(pts, -0.10, HIGH - 0.016, "MAT_KcConcreteStained", 0.0))
    solid((1.4, 1.4, HIGH), (1.3, 1.3, HIGH / 2))
    solid((0.6, 0.85, HIGH), (0.36, 1.57, HIGH / 2))
    solid((0.85, 0.6, HIGH), (1.57, 0.36, HIGH / 2))


@asset("KC_ModMurContencio", "Mòdul · mur de contenció", "modul", "comu", budget=2500)
def mur_contencio():
    h, rng = 2.4, Random(3)
    prof = [(0.0, 0.0), (-0.16, h), (-0.60, h), (-0.60, 0.0)]
    n = 10
    obj = add(loft([[place("s", -HALF + BAY * i / n, o + (0.012 * sin(i * 2.4) if 0 < i < n and o > -0.3 else 0), z) for o, z in prof] for i in range(n + 1)], "Mur", "MAT_KcRubblework"))
    _loosen(obj, lambda q: abs(q.normal.x) > 0.9)
    # Paredat de pedra en filades desiguals; el morter queda enfonsat
    z = 0.0
    for hh in (0.42, 0.36, 0.40, 0.31, 0.35, 0.28, 0.28):
        cuts = [-HALF]
        while HALF - cuts[-1] > 1.05:
            cuts.append(cuts[-1] + rng.uniform(0.42, 0.88))
        cuts.append(HALF)
        for a, b in zip(cuts, cuts[1:]):
            zc = z + hh / 2
            mat = STONE_DARK if rng.random() < 0.62 else STONE
            add(L.box((b - a - 0.022, 0.14, hh - 0.022), place("s", (a + b) / 2, -0.16 * zc / h - 0.03 + rng.uniform(-0.012, 0.014), zc),
                      (-0.066 + rng.uniform(-.015, .015), 0, rng.uniform(-.012, .012)), mat, 0.022, 1))
        z += hh
    for i in range(4):
        box((0.992, 0.56, 0.13), (-1.5 + i, 0.37, h + 0.055), STONE, 0.02, (0, 0, 0), 1)
    for u in (-1.0, 1.0):
        turn([(0.032, 0), (0.05, 0), (0.05, 0.22), (0.032, 0.22)], "MAT_KcCastIron", place("s", u, 0.10, 0.55), (-pi / 2, 0, 0), 12)
    solid((BAY, 0.60, h + 0.11), (0, 0.32, (h + 0.11) / 2))


def _pier(x, h=2.35, w=0.42):
    box((w, w, h), (x, 0.11, h / 2), WALL, 0.02, segs=1)
    box((w + 0.05, w + 0.05, 0.28), (x, 0.11, 0.141), TRIM, 0.015, segs=1)
    box((w + 0.12, w + 0.12, 0.08), (x, 0.11, h + 0.036), CONCRETE, 0.015, segs=1)
    add(L.frustum(w + 0.02, w + 0.02, 0.06, 0.06, h + 0.07, h + 0.24, CONCRETE, (x, 0.11, 0), 0.01))
    solid((w, w, h + 0.2), (x, 0.11, (h + 0.2) / 2))


@asset("KC_ModTapia", "Mòdul · tàpia de pati", "modul", "comu", budget=2500)
def tapia():
    h = 1.95
    obj = wall("s", -HALF, HALF, 0.0, h, -0.22, 0.0, WALL, bevel=0.0)
    add(_loosen(obj, lambda q: abs(q.normal.x) > 0.9 or abs(q.normal.z) > 0.9))
    _pier(-HALF)
    moulding("s", -HALF, HALF, 0.0, 0.0, ((0.03, 0.0), (0.03, 0.26), (0.0, 0.28)), TRIM)
    n = 12
    for i in range(n):
        a = -HALF + BAY * i / n
        rings = [[(x, 0.11 + r * cos(pi * k / 6), h - 0.02 + r * 0.62 * sin(pi * k / 6)) for k in range(7)]
                 for x, r in ((a - 0.02 * (i > 0), 0.19), (a + BAY / n, 0.165))]
        L._shade(add(loft(rings, "Teula", ROOF)), 40.0)
    solid((BAY, 0.22, h + 0.1), (0, 0.11, (h + 0.1) / 2))


@asset("KC_ModTapiaReixa", "Mòdul · reixa de pati", "modul", "comu", budget=3000)
def tapia_reixa():
    for x in (-1.79, 1.79):
        _pier(x)
    f("s", 0, -0.11, 0.012, 3.16, 0.34, 0.05, STONE, 0.01)

    def leaf_(sign, angle):
        w, hh = 1.52, 1.95
        with group((sign * 1.55, 0.11, 0.07), (0, 0, angle)):
            for x in (0.0, w):
                box((0.05, 0.05, hh - (0.0 if x == 0 else 0.12)), (-sign * x, 0, hh / 2 - (0 if x == 0 else 0.06)), IRON, 0.006, segs=1)
            for z in (0.05, 0.62, hh - 0.22):
                box((w, 0.03, 0.05), (-sign * w / 2, 0, z), IRON, 0.004, segs=1)
            m = 9
            for i in range(1, m):
                x = -sign * w * i / m
                box((0.02, 0.02, hh - 0.12), (x, 0, hh / 2), IRON, 0.0)
                turn([(0, 0), (0.022, 0.02), (0.012, 0.06), (0, 0.13)], IRON, (x, 0, hh - 0.07), segs=6)
            box((w - 0.05, 0.008, 0.55), (-sign * w / 2, 0.018, 0.335), PAINT, 0.0)
    leaf_(-1, radians(68))
    leaf_(1, radians(-4))
    solid((1.5, 0.08, 2.0), (0.78, 0.11, 1.0))
    solid((0.08, 1.4, 2.0), (-1.27, 0.80, 1.0))
    anchor("door", (0, 0.11, 0), 0, 3.0, 2.0)


@asset("KC_ModPersiana", "Mòdul · paret amb porta de magatzem", "modul", "comu", budget=2500)
def persiana():
    hole = (0.0, 1.38, 3.0, 2.76)
    shell([hole])
    band()
    for s in (-1, 1):
        f("s", s * 1.60, 0.0, 1.39, 0.21, 0.08, 2.78, CONCRETE, 0.012)
        f("s", s * 1.455, -0.13, 1.38, 0.09, 0.11, 2.75, "MAT_KcMetalGrey", 0.005)
    # Planxa de lames corbes, calaix, travesser i pany
    prof, n = [], 24
    for i in range(n):
        z = 2.56 - 2.50 * i / n
        prof += [(-0.140, z), (-0.108, z - 2.50 / n * 0.45)]
    ring_ = prof + [(-0.140, 0.06), (-0.165, 0.06), (-0.165, 2.56)]
    add(_loosen(loft([[place("s", u, o, z) for o, z in ring_] for u in (-1.42, 1.42)], "Lames", PAINT)))
    f("s", 0, -0.12, 2.66, 2.84, 0.24, 0.21, PAINT, 0.02)
    f("s", 0, -0.125, 0.06, 2.84, 0.07, 0.11, "MAT_KcMetalGrey", 0.008)
    for x in (-0.75, 0.75):
        pipe([(x - 0.09, 0.095, 0.20), (x - 0.09, 0.05, 0.20), (x + 0.09, 0.05, 0.20), (x + 0.09, 0.095, 0.20)], 0.009, IRON, 0.02, 6, 2)
    f("s", 0, -0.02, 0.012, 3.3, 0.40, 0.045, STONE, 0.010)
    f("s", 1.852, 0.014, 1.75, 0.24, 0.022, 0.34, "MAT_KcSignWhite", 0.004)
    ring(0.075, 0.013, (1.852, -0.028, 1.80), "MAT_KcSignRed", (pi / 2, 0, 0), 16, 5)
    text("VADO", (1.852, -0.026, 1.63), 0.05, DARK, 0.004)
    piers([])
    anchor("door", (0, 0, 0), 0, 2.9, 2.6)
