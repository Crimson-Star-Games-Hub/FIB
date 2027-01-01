"""Hospital Universitari de Terrassa: placa, tòtem i bandera de Terra Lliure, amb les textures de `paint_hut.py`."""
from hospital_parts import *  # noqa: F401,F403
from hospital_parts import P  # noqa: F401


@asset("HUT_Placa", "Hospital · placa de paret amb el nom", "carrer", "terrassa", prop=True, budget=600)
def placa():
    """Placa esmaltada de 3,20 × 0,80 m, en català i amb el castellà petit a sota; l'origen és a la paret, a la vora de baix. Pengeu-la en un pany llis."""
    w, h = 3.2, 0.8
    for s in (-1, 1):
        for z in (0.16, h - 0.16):
            f("s", s * 1.2, 0.02, z, 0.10, 0.06, 0.10, STEEL, 0.0)
    f("s", 0, 0.055, h / 2, w + 0.02, 0.03, h + 0.02, ALU, 0.004)
    boxes("s", [(0, 0.068, z, w + 0.06, 0.05, 0.03) for z in (-0.005, h + 0.005)] + [(s * (w / 2 + 0.015), 0.068, h / 2, 0.03, 0.05, h - 0.02) for s in (-1, 1)], ALU)
    picture(w, h, (0, -0.076, h / 2), "MAT_KcHutPlaca")
    solid((w, 0.09, h), (0, -0.045, h / 2))


@asset("HUT_Totem", "Hospital · tòtem del recinte", "carrer", "terrassa", prop=True, budget=1500)
def totem():
    """Monòlit de 3,5 m per a l'accés: nom i direccions en català i castellà a la cara de davant (Urgències, dreta; Entrada i Consultes, endavant; Hospitalització i Aparcament, esquerra). El darrere és xapa llisa."""
    w, h, z0 = 1.6, 3.2, 0.30
    add(L.box((2.1, 0.9, 0.16), (0, 0, 0.06), mat_name=COND, bevel=0.02, segs=1))
    add(L.box((w - 0.12, 0.16, 0.30), (0, 0, 0.26), mat_name=STEEL, bevel=0.0))
    add(L.box((w + 0.02, 0.24, h + 0.02), (0, 0, z0 + h / 2), mat_name=BLUE, bevel=0.012, segs=1))
    for s in (-1, 1):
        add(L.box((0.07, 0.29, h + 0.06), (s * (w / 2 + 0.03), 0, z0 + h / 2), mat_name=ALU, bevel=0.01, segs=1))
    add(L.box((w + 0.16, 0.31, 0.05), (0, 0, z0 + h + 0.04), mat_name=ALU, bevel=0.01, segs=1))
    boxes("n", [(0, 0.125, z0 + h * q, w - 0.02, 0.02, 0.03) for q in (0.33, 0.66)], ALU)
    picture(w, h, (0, -0.1275, z0 + h / 2), "MAT_KcHutTotem")
    solid((w + 0.1, 0.3, h + 0.3), (0, 0, (h + 0.3) / 2))
    solid((2.1, 0.9, 0.12), (0, 0, 0.06))


def painted_cloth(fn, nu, nv, mat, thick=0.008):
    """Tela com `sheet()`, amb UV pròpies perquè el dibuix pintat la segueixi: `fn(a, b)`, `a` del pal al vol i `b` de dalt a baix."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    rows = [[bm.verts.new(fn(i / nu, k / nv)) for i in range(nu + 1)] for k in range(nv + 1)]
    for k in range(nv):
        for i in range(nu):
            q = bm.faces.new((rows[k + 1][i], rows[k + 1][i + 1], rows[k][i + 1], rows[k][i]))
            for loop, (a, b) in zip(q.loops, ((i, k + 1), (i + 1, k + 1), (i + 1, k), (i, k))):
                loop[uv].uv = (a / nu, 1 - b / nv)
    obj = new_object(bm, "Bandera", mat)
    mod = obj.modifiers.new("Gruix", "SOLIDIFY")
    mod.thickness, mod.offset = thick, 0.0
    L._apply_mods(obj)
    L._shade(obj, 70.0)
    return add(obj)


def flag(x, y, top, w=3.0, h=2.4):
    """Bandera de Terra Lliure clavada a un pal que passa per (x, y); voleia cap a +X i `FlagWind` la mou."""
    def fn(a, b):
        amp = 0.17 * a ** 0.8
        return (x + 0.07 + a * w * 0.965, y + amp * sin(a * 7.0 + b + 0.6), top - h * b - 0.20 * a * a + 0.03 * sin(a * 5 + b * 3) * a)
    painted_cloth(fn, 24, 14, "MAT_KcClothTerraLliure")
    for q in (0.02, 0.5, 0.98):
        turn([(0.04, -0.03), (0.07, -0.03), (0.07, 0.03), (0.04, 0.03), (0.04, -0.03)], STEEL, (x, y, top - h * q), segs=10)


@asset("HUT_Bandera", "Bandera de Terra Lliure amb màstil", "carrer", "terrassa", prop=True, budget=6000)
def bandera():
    """Pal d'acer de 9 m sobre un dau de formigó; la bandera (3,0 × 2,4 m, groga amb l'emblema vermell) voleia cap a +X i el vent del joc la mou."""
    H = 9.0
    box((1.5, 1.5, 0.18), (0, 0, 0.09), COND, 0.02)
    box((0.9, 0.9, 0.42), (0, 0, 0.38), CON, 0.03)
    turn([(0, 0.58), (0.14, 0.58), (0.14, 0.76), (0.075, 0.80), (0.066, 3.3), (0.042, H), (0, H)], STEEL, segs=14)
    turn([(0, 0), (0.08, 0.02), (0.10, 0.09), (0.07, 0.16), (0, 0.19)], "MAT_Rust", (0, 0, H - 0.01), segs=12)
    flag(0, 0, H - 0.22)
    cable((-0.05, 0, H - 0.05), (-0.10, 0, 1.45), 0.02, 0.007, "MAT_KcClothWhite", 8)
    box((0.03, 0.03, 0.24), (-0.10, 0, 1.42), STEEL, 0.004)
    solid((1.5, 1.5, 0.18), (0, 0, 0.09))
    solid((0.9, 0.9, 0.42), (0, 0, 0.38))
    solid((0.2, 0.2, H - 0.6), (0, 0, 0.6 + (H - 0.6) / 2))


@asset("HUT_BanderaTerrat", "Bandera de Terra Lliure per a terrats", "carrer", "terrassa", prop=True, budget=5000)
def bandera_terrat():
    """La mateixa bandera en un tub de 5 m falcat amb sacs: per a terrats, cobertes o barricades."""
    H = 5.0
    turn([(0, 0), (0.045, 0), (0.038, H), (0, H)], "MAT_Rust", segs=10)
    flag(0, 0, H - 0.1)
    bars([[(0.6 * cos(a), 0.6 * sin(a), 0.05), (0, 0, 1.5)] for a in (0.5, 2.6, 4.7)], 0.05, STEEL)
    rng = Random(2)
    for i in range(7):
        a = tau * i / 6
        r, z = (0.42, 0.11) if i < 6 else (0.0, 0.11)
        add(chunk(rng, (0.52, 0.30, 0.20), "MAT_KcSandbag", (r * cos(a), r * sin(a), z), rough=0.02))
    solid((1.3, 1.3, 0.3), (0, 0, 0.15))
    solid((0.15, 0.15, H), (0, 0, H / 2))
