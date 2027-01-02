"""Els patrons de tela: quina part del cos cobreixen, com cauen i on s'agafen."""
import numpy as np

import drape as d


def _measures(body):
    return body.joint["neck_01"][1], body.joint["thigh_l"][1], body.joint["spine_03"][1]


def _top_region(body, hem, sleeve):
    neck, hip, _chest = _measures(body)
    pos = body.pos
    fore = body.limb_t(pos, "lowerarm", "hand")
    upper = body.limb_t(pos, "upperarm", "lowerarm")
    arm = body.part_weight(body.joints, body.weights, d.ARM)
    hand = body.part_weight(body.joints, body.weights, d.HAND)
    if sleeve <= 1.0:
        on_arm = (arm > 0.5) & (upper < sleeve) & (fore < 0.0 if sleeve < 1.0 else True)
    else:
        on_arm = (arm > 0.5) & (fore < sleeve - 1.0) & (hand < 0.7)
    collar = neck + 0.020 + 0.25 * np.clip(-pos[:, 2], -0.1, 0.1)
    return on_arm | ((arm <= 0.5) & (pos[:, 1] > hip - hem) & (pos[:, 1] < collar))


def _top_pin(body, hem_pin, cuff_pin, hem):
    neck, hip, _chest = _measures(body)

    def pin(pos):
        w = np.zeros(len(pos))
        fore = body.limb_t(pos, "lowerarm", "hand")
        w[pos[:, 1] > neck - 0.012 - 0.3 * np.clip(pos[:, 2], 0.0, 0.1)] = 1.0
        arm = np.abs(pos[:, 0]) > body.joint["upperarm_l"][0] + 0.06
        if cuff_pin:
            w[arm & (fore > 0.90)] = cuff_pin
        if hem_pin:
            w[~arm & (pos[:, 1] < hip - hem + 0.05)] = hem_pin
        return w
    return pin


def _top(body, *, hem=0.045, sleeve=1.97, gap=0.014, hem_pin=0.0, cuff_pin=0.9, relax=40, skirt=0.0, flare=0.12, **sim):
    neck, hip, _chest = _measures(body)
    region = _top_region(body, hem, sleeve)
    # A sota hi ha els pantalons i la seva cintura.
    below = lambda p: 0.012 * (1.0 - d.smooth(hip + 0.08, hip + 0.18, p[:, 1])) * (np.abs(p[:, 0]) < 0.24)
    pattern = d.Pattern(body, region, lambda p: gap + below(p), relax)
    if skirt:
        pattern.add_skirt(skirt, flare)
    taut = lambda p: d.smooth(neck - 0.17, neck - 0.06, p[:, 1]) * d.smooth(body.joint["upperarm_l"][0] + 0.07, 0.10, np.abs(p[:, 0]))
    return pattern, _top_pin(body, hem_pin, cuff_pin, hem), dict(sim, bulk=below, taut=taut)


def _bottom(body, *, gap=0.007, ankle_pin=0.5, relax=25, low=0.085, flare=0.0, **sim):
    _neck, hip, _chest = _measures(body)
    waist = body.joint["pelvis"][1] + (0.085 if body.gender == "male" else 0.105)
    pos = body.pos
    arm = body.part_weight(body.joints, body.weights, d.ARM + ("clavicle_",))
    # Els peus del cos acaben dins de la sabata: el camal hi cau a sobre.
    region = (arm < 0.3) & (pos[:, 1] < waist + 0.012) & (pos[:, 1] > low)

    def room(p):
        down = 1.0 - d.smooth(hip - 0.45, hip - 0.05, p[:, 1])
        return gap * d.smooth(waist + 0.01, waist - 0.10, p[:, 1]) + 0.004 + flare * down
    pattern = d.Pattern(body, region, room, relax)

    def pin(p):
        w = np.zeros(len(p))
        w[p[:, 1] > waist - 0.030] = 1.0
        w[p[:, 1] < low + 0.030] = ankle_pin
        return w
    return pattern, pin, sim


def _sleeveless(body, *, hem=0.05, gap=0.012, drop=0.055, armhole=0.30, hem_pin=0.0, relax=40, **sim):
    """Peça sense mànigues: escot rodó i sisa a l'espatlla."""
    neck, hip, _chest = _measures(body)
    pos = body.pos
    arm = body.part_weight(body.joints, body.weights, d.ARM)
    front = np.clip(pos[:, 2] / 0.08, -0.6, 1.0)
    collar = neck - 0.005 - drop * front * d.smooth(0.095, 0.03, np.abs(pos[:, 0]))
    region = (arm < armhole) & (pos[:, 1] > hip - hem) & (pos[:, 1] < collar + 0.25 * np.clip(-pos[:, 2], 0, 0.1))
    below = lambda p: 0.012 * (1.0 - d.smooth(hip + 0.08, hip + 0.18, p[:, 1]))
    pattern = d.Pattern(body, region, lambda p: gap + below(p), relax)

    def pin(p):
        w = np.where(p[:, 1] > neck - 0.095, 1.0, 0.0)
        if hem_pin:
            w[p[:, 1] < hip - hem + 0.05] = hem_pin
        return w
    return pattern, pin, dict(sim, bulk=below)


def _skirt(body, *, length=0.60, flare=0.16, gap=0.012, relax=25, **sim):
    _neck, hip, _chest = _measures(body)
    waist = body.joint["pelvis"][1] + (0.085 if body.gender == "male" else 0.105)
    pos = body.pos
    arm = body.part_weight(body.joints, body.weights, d.ARM + ("clavicle_",))
    region = (arm < 0.3) & (pos[:, 1] < waist + 0.012) & (pos[:, 1] > hip - 0.03)
    pattern = d.Pattern(body, region, gap, relax)
    pattern.add_skirt(length, flare)
    return pattern, lambda p: np.where(p[:, 1] > waist - 0.030, 1.0, 0.0), sim


def _overalls(body, **sim):
    """Pantalons amb pitet."""
    pattern, pin, sim = _bottom(body, **sim)
    chest = body.joint["spine_03"][1] + 0.135
    waist = body.joint["pelvis"][1] + 0.085
    pos = body.pos
    arm = body.part_weight(body.joints, body.weights, d.ARM + ("clavicle_",))
    wide = 0.17 - 0.055 * d.smooth(waist, chest, pos[:, 1])
    bib = (arm < 0.3) & (pos[:, 1] < chest) & (pos[:, 1] > 0.085) & (
        (pos[:, 1] < waist + 0.012) | ((np.abs(pos[:, 0]) < wide) & (pos[:, 2] > 0.02)))
    hip = body.joint["thigh_l"][1]
    pattern = d.Pattern(body, bib, lambda p: 0.017 + 0.010 * d.smooth(waist - 0.06, waist + 0.02, p[:, 1])
                        + 0.010 * (1.0 - d.smooth(hip - 0.45, hip - 0.05, p[:, 1])), 25)

    def hold(p):
        w = pin(p)
        w[p[:, 1] > waist - 0.03] = 0.0
        w[(p[:, 1] > waist - 0.03) & (p[:, 1] < waist + 0.012) & (p[:, 2] < 0.04)] = 1.0
        w[p[:, 1] > chest - 0.035] = 1.0
        return w
    return pattern, hold, sim


# grow: quanta tela sobra; bend: gruix del teixit; gap: aire entre el cos i la roba.
KINDS = {
    "top_light": lambda b: _top(b, grow=0.075, settle=30, bend=0.15, stiff=9.0, mass=0.2),
    "top_knit": lambda b: _top(b, gap=0.017, hem_pin=0.6, grow=0.075, settle=30, bend=1.6, stiff=7.0, mass=0.35),
    "top_heavy": lambda b: _top(b, gap=0.021, hem_pin=0.35, grow=0.060, settle=30, bend=4.0, stiff=18.0, mass=0.5),
    "top_biker": lambda b: _top(b, gap=0.020, hem=0.030, hem_pin=0.85, cuff_pin=0.95, grow=0.050, settle=30, bend=2.2, stiff=22.0, mass=0.5),
    "top_coat": lambda b: _top(b, gap=0.021, skirt=0.62, own=False, grow=0.045, settle=34, bend=2.5, stiff=16.0, mass=0.45),
    "top_tank": lambda b: _sleeveless(b, gap=0.008, armhole=0.30, grow=0.060, settle=28, bend=0.15, stiff=9.0, mass=0.2),
    "top_vest": lambda b: _sleeveless(b, hem=0.02, gap=0.019, drop=0.015, armhole=0.31, hem_pin=0.4, grow=0.03, settle=22, bend=6.0, stiff=18.0, mass=0.4),
    "top_hoodie": lambda b: _top(b, gap=0.020, hem=0.06, hem_pin=0.6, grow=0.085, settle=30, bend=1.0, stiff=8.0, mass=0.35),
    "top_trench": lambda b: _top(b, gap=0.022, skirt=0.50, flare=0.09, own=False, grow=0.05, settle=34, bend=2.0, stiff=16.0, mass=0.45),
    "bottom_skirt": lambda b: _skirt(b, grow=0.05, settle=34, bend=0.8, stiff=12.0, mass=0.35, own=False),
    "bottom_overalls": lambda b: _overalls(b, gap=0.017, flare=0.010, grow=0.075, settle=30, bend=0.8, stiff=12.0, mass=0.35),
    "bottom_tucked": lambda b: _bottom(b, gap=0.016, low=0.30, ankle_pin=0.95, flare=0.012, grow=0.10, settle=30, bend=0.7, stiff=12.0, mass=0.35),
    "bottom_jeans": lambda b: _bottom(b, gap=0.007, grow=0.065, settle=26, bend=1.6, stiff=16.0, mass=0.4),
    "bottom_loose": lambda b: _bottom(b, gap=0.017, flare=0.010, grow=0.085, settle=30, bend=0.7, stiff=12.0, mass=0.35),
}
