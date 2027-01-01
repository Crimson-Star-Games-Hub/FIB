class_name CharacterVariety
extends RefCounted
## Reparteix la varietat entre els NPCs: trets de la cara, complexió, brutícia i
## equipament a la vista. Sempre surt igual per a la mateixa persona.
## `CharacterStyleLibrary` decideix qui és; aquí s'hi afegeix la resta.

## Claus d'aspecte que s'afegeixen a les de `CharacterStyleLibrary`.
const LOOK_KEYS: Array[String] = ["face_traits", "build", "dirt", "ghoul", "wear"]
const GEAR_KEYS: Array[String] = ["armor", "head", "face"]

## Pes de cada complexió (`CharacterBuild.NAMES`): sobren pocs plats a taula.
const BUILD_WEIGHTS: Array[float] = [0.42, 0.22, 0.16, 0.08, 0.12]
## Desgast de la roba de qui en rep de nova (la gent del Tecnat).
const WELL_KEPT := 0.12
const DIRT_MIN := 0.10
const DIRT_MAX := 0.55
const HAT_CHANCE := 0.34
const FACE_CHANCE := 0.14
const STREET_HATS: Array[StringName] = [
	&"gorra_oliva", &"gorra_vermella", &"gorra_llana", &"barret_palla", &"boina", &"barret_feltre",
]
const STREET_HATS_FEMALE: Array[StringName] = [
	&"mocador_cap", &"barret_palla", &"gorra_llana", &"mocador_cap", &"gorra_oliva",
]
const STREET_FACES: Array[StringName] = [&"bufanda", &"mocador_cara", &"ulleres_proteccio"]

## Rols amb equipament o complexió pròpia. Una llista vol dir que se'n tria un
## segons la persona; `&""` és no portar res.
const ROLES := {
	"guarda": {"armor": &"armilla_antibales", "head": [&"casc_militar", &"boina_vermella", &"gorra_oliva"], "build": 2, "dirt": 0.12},
	"guarda_despatx": {"armor": &"armilla_antibales", "head": [&"boina_vermella", &"casc_militar"], "build": 2, "dirt": 0.10},
	"guarda_vip": {"armor": &"armilla_antibales_negra", "head": [&"", &"boina_vermella"], "build": 2, "dirt": 0.05},
	"sargento": {"armor": &"armilla_antibales", "head": &"boina_vermella", "build": 2, "dirt": 0.12},
	"carlos": {"head": &"boina_vermella", "build": 2, "dirt": 0.15},
	"alcalde": {"build": 2, "dirt": 0.0},
	"vip_magnat": {"build": 3, "dirt": 0.0},
	"vip_directora": {"build": 1, "dirt": 0.0},
	"doctor_garcia": {"build": 1, "dirt": 0.05},
	"capella": {"build": 3, "dirt": 0.05},
	"vandalo_guarda": {"armor": &"cuirassa_ferralla", "face": [&"mocador_cara_negre", &""], "build": 2, "dirt": 0.6},
	"vandalo_lider": {"armor": &"cuirassa_cuir", "build": 0, "dirt": 0.4},
	"vandalo_bruto": {"armor": &"armadura_pneumatic", "head": &"casc_ferralla", "build": 3, "dirt": 0.7},
	"vandalo_quimic": {"head": &"mocador_cap", "face": &"ulleres_proteccio", "build": 4, "dirt": 0.6},
	"asamblea_guardia": {"armor": &"armadura_antiavalots", "head": &"casc_antiavalots", "build": 2, "dirt": 0.08},
	"ensanche_obrero": {"head": &"casc_obra"},
	"ensanche_tecnico": {"face": &"ulleres_proteccio", "dirt": 0.05},
	"estacion_corralero": {"armor": &"cuirassa_cuir", "head": &"barret_feltre"},
	"estacion_horda": {"armor": [&"cuirassa_ferralla", &"armadura_pneumatic", &"cuirassa_cuir"],
		"head": [&"casc_ferralla", &"", &"mocador_cap"], "face": [&"", &"mocador_cara", &"mocador_cara_negre"], "dirt": 0.75},
	"estacion_mecanico": {"face": &"ulleres_proteccio", "head": &"gorra_oliva", "dirt": 0.6},
	"estacion_nadia": {"head": &"mocador_cap", "face": &"bufanda"},
	"estacion_prisionero": {"build": 4, "dirt": 0.8},
	"casco_curtidora": {"head": &"mocador_cap"},
	"casco_mayoral": {"head": &"barret_feltre", "build": 2},
	"casco_cautivo": {"build": 4, "dirt": 0.8},
	"arrabal_mercader": {"head": &"boina", "build": 3},
	"arrabal_curandera": {"head": &"mocador_cap", "build": 1},
	"raso_rancher": {"head": &"barret_palla", "build": 3, "dirt": 0.35},
	"mecanic": {"face": &"ulleres_proteccio", "dirt": 0.6},
	"obrer": {"head": &"casc_obra", "build": 2, "dirt": 0.5},
	"captaire": {"head": &"gorra_llana", "face": &"bufanda", "build": 4, "dirt": 0.9},
	"viatger": {"head": &"barret_feltre", "face": &"bufanda"},
	"mutant": {"build": 2, "dirt": 0.8},
	"granada_registradora": {"head": &"mocador_cap", "build": 4, "dirt": 0.0, "ghoul": 1.0, "wear": WELL_KEPT},
	"granada_jardiner": {"head": &"barret_palla", "build": 4, "dirt": 0.1, "ghoul": 1.0, "wear": WELL_KEPT},
	"granada_guarda": {"armor": &"cuirassa_daurada", "head": &"boina", "build": 2, "dirt": 0.0, "wear": WELL_KEPT},
	"granada_angustias": {"head": &"mocador_cap", "build": 1, "dirt": 0.0, "wear": WELL_KEPT},
	"granada_manuela": {"build": 0, "dirt": 0.0, "wear": WELL_KEPT},
	"granada_curro": {"build": 1, "dirt": 0.0, "wear": WELL_KEPT},
	"puerto_salaonera": {"head": &"mocador_cap", "build": 3, "dirt": 0.2},
	"puerto_barquera": {"head": &"gorra_llana", "build": 1, "dirt": 0.2},
	"puerto_canyisser": {"head": &"barret_palla", "build": 4, "dirt": 0.5},
	"puerto_paradista": {"head": &"boina", "build": 3, "dirt": 0.2},
	"president_cde": {"build": 3, "dirt": 0.0, "wear": WELL_KEPT},
	"capitana_presa": {"armor": &"armilla_antibales", "head": &"gorra_oliva", "build": 2, "dirt": 0.3},
	"doctora_vila": {"build": 4, "dirt": 0.1},
	"oficial_illes": {"face": &"mascara_gas", "build": 1, "dirt": 0.0, "wear": WELL_KEPT},
	"cacique_horda": {"armor": &"armadura_pneumatic", "build": 3, "dirt": 0.6},
	"capatas_horda": {"armor": &"cuirassa_cuir", "head": &"barret_feltre", "build": 2, "dirt": 0.5},
	"general_matador": {"armor": &"cuirassa_cuir", "build": 2, "dirt": 0.3},
	"gran_matador": {"armor": &"cuirassa_daurada", "build": 2, "dirt": 0.1},
	"penitent_horda": {"head": &"mocador_cap", "build": 4, "dirt": 0.85},
	"vicari_purgatorio": {"head": &"mocador_cap", "build": 4, "dirt": 0.3},
}
## Rols que comparteixen diverses persones: cadascuna té cara i cabell propis.
const SHARED_ROLES: Array[String] = ["guarda", "guarda_vip", "guarda_despatx", "vandalo_guarda", "asamblea_guardia", "estacion_horda", "granada_guarda"]


## Afegeix al perfil el que hi falta. `person` identifica la persona (no el rol).
static func enrich(profile: Dictionary, role: String, person: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(person) + 101
	var female: bool = profile.get("gender") == CharacterStyleLibrary.GENDER_FEMALE
	var fixed: Dictionary = ROLES.get(role, {})
	var given := profile.duplicate()
	profile["face_traits"] = 1 + absi(person) % CharacterStyleLibrary.FACE_TRAIT_SEEDS
	profile["build"] = _pick_build(rng.randf())
	profile["dirt"] = snappedf(rng.randf_range(DIRT_MIN, DIRT_MAX), 0.05)
	profile["armor"] = &""
	profile["head"] = &""
	profile["face"] = &""
	var hat_roll := rng.randf()
	var face_roll := rng.randf()
	var hats := STREET_HATS_FEMALE if female else STREET_HATS
	var hat := hats[rng.randi_range(0, hats.size() - 1)]
	var wrap := STREET_FACES[rng.randi_range(0, STREET_FACES.size() - 1)]
	# La gent amb rol propi només porta el que diu la seva fitxa.
	if role.is_empty():
		if hat_roll < HAT_CHANCE:
			profile["head"] = hat
		if face_roll < FACE_CHANCE:
			profile["face"] = wrap
	for key: String in fixed:
		var value: Variant = fixed[key]
		profile[key] = value[rng.randi_range(0, value.size() - 1)] if value is Array else value
	profile.merge(given, true)
	return profile


## Cara, pell, cabell i barba propis per a qui comparteix rol amb algú altre.
static func personalise(profile: Dictionary, role: String, person: int) -> Dictionary:
	var r := role.strip_edges().to_lower()
	if not SHARED_ROLES.has(r):
		return profile
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(person) + 7
	profile["skin_tone"] = CharacterStyleLibrary.pick_weighted_skin(rng.randf())
	profile["face_shape"] = rng.randi_range(0, CharacterStyleLibrary.FACE_SHAPES.size() - 1)
	profile["hair_tone"] = rng.randi_range(1, 4)
	profile["beard_style"] = pick_beard(rng.randf())
	profile["beard_tone"] = profile["hair_tone"]
	for key in LOOK_KEYS + GEAR_KEYS:
		profile.erase(key)
	return enrich(profile, r, person)


## Barba segons una tirada 0..1: la meitat dels homes van afaitats.
static func pick_beard(roll: float) -> int:
	var steps: Array = [
		[0.09, CharacterStyleLibrary.BEARD_FULL], [0.15, CharacterStyleLibrary.BEARD_LONG],
		[0.21, CharacterStyleLibrary.BEARD_GOATEE], [0.28, CharacterStyleLibrary.BEARD_MOUSTACHE],
		[0.32, CharacterStyleLibrary.BEARD_MUTTON], [0.50, CharacterStyleLibrary.BEARD_SCRUFFY],
	]
	for step: Array in steps:
		if roll < float(step[0]):
			return step[1]
	return CharacterStyleLibrary.BEARD_NONE


static func _pick_build(roll: float) -> int:
	var sum := 0.0
	for i in range(BUILD_WEIGHTS.size()):
		sum += BUILD_WEIGHTS[i]
		if roll < sum:
			return i
	return CharacterBuild.NORMAL


## Valors nets de les claus d'aspecte per al jugador i les partides desades. Una
## partida antiga no les porta i surt amb la cara neutra de sempre.
static func sanitize(profile: Dictionary) -> Dictionary:
	return {
		"face_traits": clampi(int(profile.get("face_traits", 0)), 0, CharacterStyleLibrary.FACE_TRAIT_SEEDS),
		"build": CharacterBuild.sanitize(int(profile.get("build", CharacterBuild.NORMAL))),
	}


## Opcions de `ModularCharacter.setup()` per a un perfil sencer.
static func setup_options(profile: Dictionary) -> Dictionary:
	var out := {
		"gender": profile["gender"], "beard_tone": int(profile.get("beard_tone", profile.get("hair_tone", 0))),
		"age": int(profile.get("age", CharacterStyleLibrary.AGE_ADULT)), "dirt": float(profile.get("dirt", 0.0)),
		"ghoul": float(profile.get("ghoul", 0.0)), "wear": float(profile.get("wear", 1.0)),
	}
	for key: String in ["skin_tone", "hair_style", "hair_tone", "beard_style", "face_shape", "scar", "face_traits", "build"]:
		out[key] = int(profile.get(key, 0))
	for key: String in ["top", "bottom", "armor", "head", "face"]:
		out[key] = StringName(profile.get(key, &""))
	return out
