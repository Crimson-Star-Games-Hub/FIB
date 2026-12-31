"""Formes de cara i trets dels personatges com a shape keys dels GLB base.

  python face_shapes.py            # amb el Python de Blender (cal numpy)

Cada forma és una cara sencera (celles, ulls, nas, pòmuls, boca, mandíbula i
orelles), no només una mandíbula més ampla. A sobre hi ha els **trets**
(`Trait*`), que admeten pesos negatius i positius: amb uns quants a l'atzar no hi
ha dues persones iguals encara que comparteixin forma. `TraitAge` és l'edat.

Totes porten les diferències de normals: sense elles, la llum seguia dibuixant
la cara antiga i totes semblaven la mateixa. El camp de deformació és una funció
de la posició, així que celles, pestanyes i barbes es mouen amb la pell, i
s'esvaeix a la línia dels cabells perquè els pentinats continuïn encaixant.

Es pot tornar a executar: substitueix les formes que hi hagi.
"""
import os

import numpy as np

import glb_edit as ge

CHARACTERS = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "characters"))
MESHES = ("Body", "Eyebrows", "Eyelashes", "BeardScruffy", "BeardFull", "BeardMoustache",
          "BeardGoatee", "BeardLong", "BeardMutton")
# Alçades respecte al centre dels ulls (metres): punta del nas, base, boca i mentó.
LANDMARKS = {"male": (-0.036, -0.050, -0.068, -0.104), "female": (-0.026, -0.040, -0.057, -0.088)}
EYE_X = 0.029

# Valors en metres, excepte els acabats en `_w`, que són proporcions.
SHAPES = {
    "FaceOval": dict(jaw_w=-0.07, face_len=0.004, cheekbone=0.0015, nose_w=-0.08, lips=0.0008, eye_open=0.0006),
    "FaceRound": dict(jaw_w=0.10, chin_w=0.10, face_len=-0.009, cheek_full=0.0060, nose_w=0.24, nose_len=-0.003,
                      nose_fwd=-0.003, tip_up=0.003, bridge=-0.002, brow_ridge=-0.002, brow_drop=-0.002,
                      lips=0.0010, eye_open=0.0010, double_chin=0.007),
    "FaceSquare": dict(jaw_w=0.15, jaw_drop=0.010, chin_w=0.30, chin_fwd=0.004, brow_ridge=0.0045, brow_drop=0.0025,
                       nose_w=0.16, bridge=0.001, lips=-0.0010, mouth_w=0.10, eye_open=-0.0008, cheek_full=-0.001),
    "FaceSharp": dict(jaw_w=-0.12, chin_w=-0.19, chin_down=0.006, chin_fwd=0.005, cheekbone=0.004, cheek_full=-0.005,
                      nose_w=-0.20, nose_len=0.004, nose_fwd=0.004, tip_up=0.001, brow_tilt=0.003, eye_tilt=0.0018,
                      lips=-0.0006, temple=-0.03),
    "FaceLong": dict(face_len=0.016, jaw_w=-0.08, nose_len=0.009, nose_w=-0.06, nose_fwd=0.002, bridge=0.002,
                     cheek_full=-0.004, brow_drop=-0.001, eye_tilt=-0.0014, ear_size=0.10, chin_down=0.003, lid=0.0012),
    "FaceDiamond": dict(cheekbone=0.0062, jaw_w=-0.10, chin_w=-0.13, temple=-0.06, cheek_full=-0.003, nose_w=0.10,
                        bridge=-0.0015, eye_tilt=0.0026, lips=0.0018, brow_tilt=0.0015),
    "FaceAquiline": dict(bridge=0.0075, nose_fwd=0.006, nose_len=0.006, nose_w=-0.04, tip_up=-0.003, brow_ridge=0.004,
                         brow_drop=0.002, chin_fwd=-0.004, lips=-0.0008, jaw_w=-0.04, eye_deep=0.002, eye_open=-0.0006),
    "FaceGaunt": dict(cheek_full=-0.0115, cheekbone=0.0045, eye_deep=0.0045, temple=-0.07, jaw_w=-0.05, chin_w=-0.05,
                      nose_w=-0.06, nose_len=0.003, brow_ridge=0.0025, lips=-0.0012, ear_out=0.006, neck_w=-0.08),
    "FaceBroad": dict(cheek_full=0.0040, cheekbone=0.004, jaw_w=0.12, jaw_drop=0.004, nose_w=0.42, nose_fwd=0.002,
                      bridge=-0.002, lips=0.0030, mouth_w=0.16, brow_ridge=0.003, face_len=0.002, neck_w=0.06,
                      double_chin=0.004, chin_w=0.10),
    "FaceSoft": dict(chin_fwd=-0.007, chin_down=-0.003, jaw_w=-0.04, tip_up=0.0055, nose_len=-0.004, nose_w=0.04,
                     bridge=-0.0035, eye_open=0.0018, brow_drop=-0.003, brow_ridge=-0.003, lips=0.0016,
                     cheek_full=0.003, mouth_w=-0.08, ear_out=0.003),
}
TRAITS = {
    "TraitNose": dict(nose_w=0.24, nose_fwd=0.004, nose_len=0.004, bridge=0.0025),
    "TraitNoseTip": dict(tip_up=0.005, bridge=-0.004, nose_len=-0.002),
    "TraitBrow": dict(brow_ridge=0.0045, brow_drop=0.0035, eye_deep=0.0015, temple=-0.02),
    "TraitEyes": dict(eye_open=0.0016, eye_tilt=0.0022, lid=-0.0010),
    "TraitMouth": dict(mouth_w=0.14, lips=0.0022, corner=-0.0015),
    "TraitJaw": dict(jaw_w=0.10, chin_w=0.16, chin_down=0.005, chin_fwd=0.004),
    "TraitCheeks": dict(cheek_full=0.006, cheekbone=-0.002, double_chin=0.003),
    "TraitEars": dict(ear_out=0.009, ear_size=0.12),
    # Cap cara és simètrica: es tomba el nas, una cella puja i la boca cau d'un costat.
    "TraitSkew": dict(skew=1.0),
    "TraitAge": dict(jowl=0.007, cheek_full=-0.005, eye_deep=0.0032, nose_len=0.0035, tip_up=-0.0025, ear_size=0.10,
                     lid=0.0018, lips=-0.0014, corner=-0.0028, temple=-0.035, double_chin=0.004, brow_drop=0.0015),
}


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def bell(x, center, radius):
    return np.exp(-((x - center) / radius) ** 2)


def displace(pos, eye, gender, p):
    """Desplaçament de cada punt per als paràmetres `p`."""
    tip, base, mouth, chin = LANDMARKS[gender]
    k = lambda name: p.get(name, 0.0)
    x, y, z = pos[:, 0], pos[:, 1] - eye[1], pos[:, 2] - eye[2]
    ax, side = np.abs(x), np.sign(x)
    d = np.zeros_like(pos)
    out = np.stack([x / 0.070, (y + 0.02) / 0.115, (z + 0.055) / 0.080], axis=1)
    out /= np.maximum(np.linalg.norm(out, axis=1, keepdims=True), 1e-6)
    front = smooth(-0.075, -0.015, z)
    face = smooth(-0.115, -0.050, z)
    under = smooth(chin - 0.050, chin - 0.010, y)

    # Mandíbula, mentó i llargada.
    jaw = smooth(-0.012, mouth, y) * under * face
    d[:, 0] += x * k("jaw_w") * jaw
    d[:, 1] -= k("jaw_drop") * bell(ax, 0.056, 0.020) * bell(y, mouth - 0.012, 0.024) * face
    tipc = bell(ax, 0.0, 0.026) * bell(y, chin, 0.020) * front
    d[:, 0] += x * k("chin_w") * bell(y, chin, 0.022) * bell(ax, 0.012, 0.026) * front
    d[:, 1] -= k("chin_down") * tipc
    d[:, 2] += k("chin_fwd") * tipc
    d[:, 1] -= k("face_len") * np.clip((-y - 0.008) / (-chin - 0.008), 0.0, 1.0) * under * face
    d += out * (k("double_chin") * bell(ax, 0.0, 0.034) * bell(y, chin - 0.016, 0.016) * smooth(-0.085, -0.03, z))[:, None]
    d[:, 0] += x * k("neck_w") * smooth(chin, chin - 0.03, y) * smooth(chin - 0.10, chin - 0.05, y)
    sag = bell(ax, 0.044, 0.015) * bell(y, mouth - 0.022, 0.016) * face
    d[:, 1] -= k("jowl") * sag
    d += out * (k("jowl") * 0.55 * sag)[:, None]

    # Galtes, pòmuls i temples.
    d += out * (k("cheek_full") * bell(ax, 0.043, 0.019) * bell(y, (base + mouth) * 0.5, 0.023) * face)[:, None]
    d += out * (k("cheekbone") * bell(ax, 0.052, 0.017) * bell(y, -0.022, 0.013) * face)[:, None]
    d[:, 0] += x * k("temple") * bell(y, 0.022, 0.022) * smooth(0.035, 0.055, ax) * smooth(-0.07, -0.02, z)

    # Nas.
    ahead = smooth(0.010, 0.026, z)
    ntip = bell(ax, 0.0, 0.016) * bell(y, tip, 0.016) * ahead
    d[:, 1] -= k("nose_len") * bell(ax, 0.0, 0.019) * bell(y, (tip + base) * 0.5, 0.016) * ahead
    d[:, 2] += k("nose_fwd") * ntip
    d[:, 0] += x * k("nose_w") * bell(ax, 0.013, 0.012) * bell(y, (tip + base) * 0.5 - 0.002, 0.013) * smooth(0.004, 0.018, z)
    d[:, 0] += x * k("nose_w") * 0.5 * bell(ax, 0.006, 0.010) * bell(y, tip * 0.4, 0.014) * ahead
    d[:, 2] += k("bridge") * bell(ax, 0.0, 0.010) * bell(y, tip * 0.42, 0.014) * smooth(0.006, 0.018, z)
    d[:, 1] += k("tip_up") * ntip
    d[:, 2] += k("tip_up") * 0.3 * bell(ax, 0.0, 0.014) * bell(y, base, 0.008) * ahead

    # Celles i ulls.
    ridge = bell(ax, 0.024, 0.026) * bell(y, 0.014, 0.010) * front
    d[:, 2] += k("brow_ridge") * ridge
    brow = bell(ax, 0.030, 0.026) * bell(y, 0.013, 0.009) * front
    d[:, 1] -= k("brow_drop") * brow
    d[:, 1] += k("brow_tilt") * np.clip((ax - 0.028) / 0.020, -1.0, 1.0) * brow
    lid = bell(ax, EYE_X, 0.013) * front
    d[:, 1] += k("eye_open") * lid * (bell(y, 0.0075, 0.0055) - 0.5 * bell(y, -0.0075, 0.005))
    d[:, 1] -= k("lid") * lid * bell(y, 0.0095, 0.0045)
    d[:, 1] += k("eye_tilt") * np.clip((ax - EYE_X) / 0.014, -1.2, 1.2) * bell(ax, EYE_X, 0.022) * bell(y, 0.0, 0.012) * front
    d -= out * (k("eye_deep") * bell(ax, EYE_X - 0.003, 0.016) * bell(y, -0.017, 0.007) * front)[:, None]
    d -= out * (k("eye_deep") * 0.6 * bell(ax, 0.016, 0.007) * bell(y, 0.006, 0.010) * front)[:, None]

    # Boca.
    lips = bell(ax, 0.0, 0.021) * smooth(-0.005, 0.010, z)
    rel = (y - mouth) / 0.008
    d[:, 1] += k("lips") * np.clip(rel, -1.2, 1.2) * bell(y, mouth, 0.012) * lips
    d[:, 2] += k("lips") * 1.1 * bell(y, mouth, 0.009) * lips
    d[:, 0] += x * k("mouth_w") * bell(y, mouth, 0.013) * bell(ax, 0.018, 0.018) * front
    d[:, 1] += k("corner") * bell(ax, 0.026, 0.009) * bell(y, mouth, 0.010) * front

    # Orelles, sense el crani del voltant: la pell sortiria entre els cabells.
    ear = smooth(0.064, 0.074, ax) * smooth(-0.130, -0.110, z) * smooth(-0.020, -0.040, z) * smooth(0.052, 0.036, np.abs(y + 0.014))
    d[:, 0] += side * k("ear_out") * ear * np.clip((-z - 0.045) / 0.06, 0.0, 1.0)
    d[:, 1] += k("ear_size") * (y - 0.002) * ear
    d[:, 2] += k("ear_size") * (z + 0.055) * ear

    # Asimetria.
    s = k("skew")
    if s:
        d[:, 0] += s * 0.0026 * bell(ax, 0.0, 0.018) * bell(y, tip, 0.020) * ahead
        d[:, 1] += s * 0.0020 * side * brow
        d[:, 1] += s * 0.0018 * np.clip(x / 0.022, -1.0, 1.0) * bell(y, mouth, 0.016) * front
        d[:, 0] += s * 0.0030 * bell(ax, 0.0, 0.040) * smooth(mouth, chin, y) * under * front
        d[:, 1] += s * 0.0009 * side * lid * bell(y, 0.006, 0.007)

    # Els cabells no es deformen: res no es mou de la línia de naixement enllà.
    d *= (1.0 - smooth(0.040, 0.066, y))[:, None]
    d[y < chin - 0.11] = 0.0
    d[np.abs(d).max(axis=1) < 2e-6] = 0.0
    return d


def inject(gender):
    path = os.path.join(CHARACTERS, "base_%s.glb" % gender)
    j, b = ge.load_glb(path)
    nodes, chunks = ge.mesh_nodes(j), [bytes(b)]
    eyes = ge.read(j, b, j["meshes"][nodes["Eyes"]["mesh"]]["primitives"][0]["attributes"]["POSITION"]).astype(float)
    eye = (eyes.min(axis=0) + eyes.max(axis=0)) * 0.5
    keys = {**SHAPES, **TRAITS}
    for name in MESHES:
        if name not in nodes:
            continue
        mesh = j["meshes"][nodes[name]["mesh"]]
        prim = mesh["primitives"][0]
        pos = ge.read(j, b, prim["attributes"]["POSITION"]).astype(float)
        tris = ge.read(j, b, prim["indices"]).reshape(-1, 3).astype(int)
        flat = ge.vertex_normals(pos, tris)
        names = mesh.setdefault("extras", {}).get("targetNames", [])
        kept = [i for i, n in enumerate(names) if not n.startswith(("Face", "Trait"))]
        targets = [prim["targets"][i] for i in kept]
        # Godot demana les mateixes matrius a totes les shape keys d'una malla.
        for t in targets:
            if "NORMAL" not in t and name == "Body":
                delta = ge.read_target(j, b, t["POSITION"])
                t["NORMAL"] = ge.add_sparse(j, chunks, np.zeros_like(delta))
        for p in keys.values():
            delta = displace(pos, eye, gender, p)
            target = {"POSITION": ge.add_sparse(j, chunks, delta)}
            turn = ge.vertex_normals(pos + delta, tris) - flat if name == "Body" else np.zeros_like(delta)
            target["NORMAL"] = ge.add_sparse(j, chunks, turn, 1e-4)
            targets.append(target)
        prim["targets"] = targets
        mesh["extras"]["targetNames"] = [names[i] for i in kept] + list(keys)
        mesh["weights"] = [0.0] * len(targets)
    ge.save_glb(path, j, ge.compact(j, b"".join(chunks)))
    print("CARES", gender, "%d formes, %d trets" % (len(SHAPES), len(TRAITS)))


if __name__ == "__main__":
    for g in LANDMARKS:
        inject(g)
