class_name CharacterStyleLibrary
extends RefCounted
## Perfils d'aspecte centralitzats dels personatges modulars (Fase E).
##
## Decideix de manera estable (per rol i zona) el gènere, el to de pell, el
## pentinat, el to de cabell, la barba i el conjunt de roba de cada NPC, i
## també l'aspecte del jugador a la pantalla de personatge.
##
## Regles de gènere:
##   - Els homes només fan servir pentinats masculins (curt, curt ondulat,
##     militar, afro, curt escombrat, cresta o undercut) i poden portar barba
##     curta o plena; mai no reben bob, cabell llarg, recollit, coa ni trena.
##   - Les dones fan servir pentinats femenins (afro, llarg, bob, bob clàssic,
##     coa, trena, recollit, bob ondulat, bob amb serrell, monyo trenat o
##     llarg ondulat) i mai no porten barba.
##   - Les pells són conjunts diferents per a homes i dones
##     (`assets/models/characters/skins/{male,female}/`), amb rostres propis.
##   - Rols fixos: el Doctor Garcia és un home amb bata de metge; l'Alcalde és
##     un home amb tall militar i caçadora de cuir blau fosc; tots els seus
##     guardaespatlles (Carlos inclòs) van amb uniforme militar camuflat.

const GENDER_MALE := &"home"
const GENDER_FEMALE := &"dona"

## Ordre dels nodes de cabell dins les bases GLB (coincideix amb build_characters.py).
const HAIR_NODE_NAMES: Array[String] = [
	"HairShort", "HairShortAlt", "HairMilitary", "HairAfro",
	"HairLong", "HairBob", "HairBobSilver", "HairPonytail", "HairBraid",
	"HairSwept", "HairCrest", "HairUndercut",
	"HairUpdo", "HairWavyBob", "HairBangsBob", "HairBraidBun", "HairHazel",
]
const MALE_HAIR_STYLES: Array[int] = [0, 1, 2, 3, 9, 10, 11]
const FEMALE_HAIR_STYLES: Array[int] = [3, 4, 5, 6, 7, 8, 12, 13, 14, 15, 16]
const BEARD_NONE := 0
const BEARD_SCRUFFY := 1
const BEARD_FULL := 2
const BEARD_NODE_NAMES: Array[String] = ["BeardScruffy", "BeardFull"]

## Edat del personatge: 0 jove, 1 adult, 2 gran (pell envellida amb arrugues,
## i cabell/barba blancs o grisos per defecte en els perfils).
const AGE_YOUNG := 0
const AGE_ADULT := 1
const AGE_OLD := 2
const AGE_NAMES: Array[String] = ["Jove", "Adult", "Gran"]

## Formes de cara: índex = posició a `FACE_NODE_NAMES` (shape keys del GLB).
## L'índex 0 (ovalada) també té morph target propi.
const FACE_SHAPES: Array[StringName] = [
	&"ovalada", &"rodona", &"quadrada", &"punxaguda", &"allargada", &"diamant",
]
const FACE_SHAPE_NAMES: Array[String] = [
	"Ovalada", "Rodona", "Quadrada", "Punxaguda", "Allargada", "Diamant",
]
const FACE_NODE_NAMES: Array[String] = [
	"FaceOval", "FaceRound", "FaceSquare", "FaceSharp", "FaceLong", "FaceDiamond",
]

## Cicatrius facials (0 cap, 1 galta, 2 cella, 3 barbeta).
const SCAR_NONE := 0
const SCAR_CHEEK := 1
const SCAR_BROW := 2
const SCAR_CHIN := 3
const SCAR_NAMES: Array[String] = ["Cap", "Galta", "Cella", "Barbeta"]

## Noms visibles per a la creació de personatge.
const SKIN_TONE_NAMES: Array[String] = [
	"Molt clara", "Clara", "Oliva", "Morena", "Fosca", "Molt fosca",
]
const HAIR_TONE_NAMES: Array[String] = [
	"Blanc", "Castany", "Negre", "Ros", "Pèl-roig", "Gris",
]
const HAIR_STYLE_NAMES: Array[String] = [
	"Curt", "Curt ondulat", "Militar", "Afro", "Llarg",
	"Bob", "Bob clàssic", "Coleta", "Trena",
	"Curt escombrat", "Cresta", "Undercut",
	"Recollit", "Bob ondulat", "Bob amb serrell", "Monyo trenat",
	"Llarg ondulat",
]
const BEARD_NAMES: Array[String] = ["Cap", "Curta", "Plena"]

## Ponderació dels tons de pell per als personatges genèrics: el to 0 (pell
## blanca/clara) és el més comú perquè som a Múrcia (índex = to, valor = pes).
const SKIN_TONE_WEIGHTS: Array[float] = [0.46, 0.24, 0.14, 0.08, 0.05, 0.03]

## Perfils fixos per rol. Els rols sense perfil hereten el gènere del model
## (`female_hint`) i un conjunt determinista de `ClothingLibrary`.
const ROLE_PROFILES := {
	"doctor_garcia": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 0, "hair_tone": 2,
		"beard_style": BEARD_FULL, "top": &"bata_metge", "bottom": &"pantalons_grisos",
		"age": AGE_ADULT, "face_shape": 0, "scar": SCAR_NONE,
	},
	"metge": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 0, "hair_tone": 2,
		"beard_style": BEARD_FULL, "top": &"bata_metge", "bottom": &"pantalons_grisos",
		"age": AGE_ADULT, "face_shape": 0, "scar": SCAR_NONE,
	},
	"infermera": {
		"gender": GENDER_FEMALE, "skin_tone": 0, "hair_style": 7, "hair_tone": 1,
		"beard_style": BEARD_NONE, "top": &"bata_metge", "bottom": &"pantalons_grisos",
		"age": AGE_ADULT, "face_shape": 1, "scar": SCAR_NONE,
	},
	# L'Alcalde i en Carlos són veterans: cabell blanc/gris, arrugues i caràcter.
	"alcalde": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 2, "hair_tone": 0,
		"beard_style": BEARD_NONE, "top": &"jaqueta_cuir_blava", "bottom": &"pantalons_negres",
		"age": AGE_OLD, "face_shape": 3, "scar": SCAR_NONE,
	},
	"carlos": {
		"gender": GENDER_MALE, "skin_tone": 3, "hair_style": 2, "hair_tone": 5,
		"beard_style": BEARD_SCRUFFY, "beard_tone": 5, "top": &"jaqueta_militar",
		"bottom": &"pantalons_militars", "age": AGE_OLD, "face_shape": 2, "scar": SCAR_CHEEK,
	},
	"guarda_vip": {
		"gender": GENDER_MALE, "skin_tone": 0, "hair_style": 2, "hair_tone": 2,
		"beard_style": BEARD_NONE, "top": &"jaqueta_militar", "bottom": &"pantalons_militars",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_NONE,
	},
	"guarda_despatx": {
		"gender": GENDER_MALE, "skin_tone": 4, "hair_style": 2, "hair_tone": 2,
		"beard_style": BEARD_NONE, "top": &"jaqueta_militar", "bottom": &"pantalons_militars",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_NONE,
	},
	"guarda": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 2, "hair_tone": 1,
		"beard_style": BEARD_NONE, "top": &"jaqueta_militar", "bottom": &"pantalons_militars",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_NONE,
	},
	"vip_magnat": {
		"gender": GENDER_MALE, "skin_tone": 4, "hair_style": 0, "hair_tone": 2,
		"beard_style": BEARD_NONE, "top": &"americana_negra", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 0, "scar": SCAR_NONE,
	},
	"vip_directora": {
		"gender": GENDER_FEMALE, "skin_tone": 1, "hair_style": 6, "hair_tone": 1,
		"beard_style": BEARD_NONE, "top": &"jaqueta_marro", "bottom": &"pantalons_grisos",
		"age": AGE_ADULT, "face_shape": 0, "scar": SCAR_NONE,
	},
	"mutant": {
		"gender": GENDER_MALE, "skin_tone": 4, "hair_style": 3, "hair_tone": 2,
		"beard_style": BEARD_FULL, "top": &"camiseta_estripada", "bottom": &"texans_estripats",
		"age": AGE_ADULT, "face_shape": 3, "scar": SCAR_BROW,
	},
	"captaire": {
		"gender": GENDER_MALE, "skin_tone": 2, "hair_style": 1, "hair_tone": 2,
		"beard_style": BEARD_FULL, "top": &"camisa_estripada", "bottom": &"texans_estripats",
		"age": AGE_OLD, "face_shape": 1, "scar": SCAR_CHIN,
	},
	# La Pilar: veïna gran d'El Raso, cabell blanc recollit i arrugues.
	"pilar": {
		"gender": GENDER_FEMALE, "skin_tone": 0, "hair_style": 12, "hair_tone": 0,
		"beard_style": BEARD_NONE, "age": AGE_OLD, "face_shape": 1, "scar": SCAR_NONE,
	},
	# Paco, l'únic amo de la casa ranchera dels afores: pagès gran, blanc de
	# cabell i de barba, rostre quadrat i camisa de feina amb pantalons de camp.
	"raso_rancher": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 0, "hair_tone": 0,
		"beard_style": BEARD_FULL, "beard_tone": 0, "top": &"camisa_grisa",
		"bottom": &"pantalons_feina", "age": AGE_OLD, "face_shape": 2,
		"scar": SCAR_NONE,
	},
	# Camp dels Vàndalos: quatre perfils diferenciats (vigilant, líder, brètol i químic).
	"vandalo_guarda": {
		"gender": GENDER_MALE, "skin_tone": 3, "hair_style": 2, "hair_tone": 1,
		"beard_style": BEARD_SCRUFFY, "top": &"jaqueta_cuir_blava", "bottom": &"texans_negres",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_CHEEK,
	},
	"vandalo_lider": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 0, "hair_tone": 2,
		"beard_style": BEARD_FULL, "top": &"abric_desgastat", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 3, "scar": SCAR_BROW,
	},
	"vandalo_bruto": {
		"gender": GENDER_MALE, "skin_tone": 4, "hair_style": 3, "hair_tone": 2,
		"beard_style": BEARD_FULL, "top": &"camiseta_estripada", "bottom": &"texans_estripats",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_NONE,
	},
	"vandalo_quimic": {
		"gender": GENDER_MALE, "skin_tone": 2, "hair_style": 1, "hair_tone": 1,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_estripada", "bottom": &"texans_estripats",
		"age": AGE_ADULT, "face_shape": 5, "scar": SCAR_NONE,
	},
	# Ciudad Caos · El Arrabal: mercader, posadera, curandera i veïnat.
	"arrabal_mercader": {
		"gender": GENDER_MALE, "skin_tone": 2, "hair_style": 0, "hair_tone": 2,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_grisa", "bottom": &"pantalons_foscos",
		"age": AGE_ADULT, "face_shape": 1, "scar": SCAR_NONE,
	},
	"arrabal_posadera": {
		"gender": GENDER_FEMALE, "skin_tone": 1, "hair_style": 12, "hair_tone": 1,
		"beard_style": BEARD_NONE, "top": &"camiseta_blanca", "bottom": &"pantalons_foscos",
		"age": AGE_ADULT, "face_shape": 1, "scar": SCAR_NONE,
	},
	"arrabal_curandera": {
		"gender": GENDER_FEMALE, "skin_tone": 2, "hair_style": 15, "hair_tone": 5,
		"beard_style": BEARD_NONE, "top": &"camiseta_blanca", "bottom": &"pantalons_grisos",
		"age": AGE_OLD, "face_shape": 0, "scar": SCAR_CHEEK,
	},
	"arrabal_vecino": {
		"gender": GENDER_MALE, "skin_tone": 0, "hair_style": 1, "hair_tone": 1,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_estripada", "bottom": &"texans_gastats",
		"age": AGE_ADULT, "face_shape": 4, "scar": SCAR_NONE,
	},
	"arrabal_vecina": {
		"gender": GENDER_FEMALE, "skin_tone": 0, "hair_style": 13, "hair_tone": 2,
		"beard_style": BEARD_NONE, "top": &"jaqueta_marro", "bottom": &"pantalons_bruts",
		"age": AGE_ADULT, "face_shape": 1, "scar": SCAR_NONE,
	},
	# Ciudad Caos · El Casco Viejo i els seus interiors (Fase 2).
	"casco_terraliure": {
		"gender": GENDER_FEMALE, "skin_tone": 1, "hair_style": 11, "hair_tone": 0,
		"beard_style": BEARD_NONE, "top": &"jaqueta_marro", "bottom": &"pantalons_foscos",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_CHEEK,
	},
	"casco_predicador": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 1, "hair_tone": 1,
		"beard_style": BEARD_FULL, "top": &"abric_desgastat", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 3, "scar": SCAR_NONE,
	},
	"casco_vecina": {
		"gender": GENDER_FEMALE, "skin_tone": 2, "hair_style": 13, "hair_tone": 5,
		"beard_style": BEARD_NONE, "top": &"camisa_grisa", "bottom": &"pantalons_negres",
		"age": AGE_OLD, "face_shape": 1, "scar": SCAR_NONE,
	},
	"casco_hermana": {
		"gender": GENDER_FEMALE, "skin_tone": 0, "hair_style": 12, "hair_tone": 1,
		"beard_style": BEARD_NONE, "top": &"camiseta_blanca", "bottom": &"pantalons_grisos",
		"age": AGE_ADULT, "face_shape": 1, "scar": SCAR_NONE,
	},
	"casco_mayoral": {
		"gender": GENDER_MALE, "skin_tone": 2, "hair_style": 0, "hair_tone": 1,
		"beard_style": BEARD_SCRUFFY, "top": &"abric_desgastat", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 4, "scar": SCAR_CHEEK,
	},
	"casco_cautivo": {
		"gender": GENDER_MALE, "skin_tone": 0, "hair_style": 1, "hair_tone": 2,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_estripada", "bottom": &"texans_estripats",
		"age": AGE_ADULT, "face_shape": 5, "scar": SCAR_NONE,
	},
	# Ciudad Caos · El Ensanche i l'Embaixada de la CdE (Fase 3).
	"ensanche_cambista": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 0, "hair_tone": 2,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_grisa", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_NONE,
	},
	"ensanche_tecnico": {
		"gender": GENDER_FEMALE, "skin_tone": 2, "hair_style": 12, "hair_tone": 2,
		"beard_style": BEARD_NONE, "top": &"bata_metge", "bottom": &"pantalons_grisos",
		"age": AGE_ADULT, "face_shape": 1, "scar": SCAR_NONE,
	},
	"ensanche_obrero": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 1, "hair_tone": 1,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_rustica", "bottom": &"pantalons_feina",
		"age": AGE_ADULT, "face_shape": 4, "scar": SCAR_NONE,
	},
	"ensanche_guardia": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 2, "hair_tone": 1,
		"beard_style": BEARD_NONE, "top": &"jaqueta_cuir_blava", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 3, "scar": SCAR_NONE,
	},
	"embajada_cde": {
		"gender": GENDER_FEMALE, "skin_tone": 0, "hair_style": 12, "hair_tone": 0,
		"beard_style": BEARD_NONE, "top": &"jaqueta_marro", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_NONE,
	},
	# Ciudad Caos · La Estación (Fase 4).
	"estacion_corralero": {
		"gender": GENDER_MALE, "skin_tone": 2, "hair_style": 1, "hair_tone": 1,
		"beard_style": BEARD_FULL, "top": &"abric_desgastat", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 4, "scar": SCAR_CHEEK,
	},
	"estacion_horda": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 2, "hair_tone": 1,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_estripada", "bottom": &"pantalons_bruts",
		"age": AGE_ADULT, "face_shape": 5, "scar": SCAR_BROW,
	},
	"estacion_traficante": {
		"gender": GENDER_FEMALE, "skin_tone": 2, "hair_style": 14, "hair_tone": 2,
		"beard_style": BEARD_NONE, "top": &"jaqueta_marro", "bottom": &"pantalons_foscos",
		"age": AGE_ADULT, "face_shape": 1, "scar": SCAR_NONE,
	},
	"estacion_terraliure": {
		"gender": GENDER_FEMALE, "skin_tone": 1, "hair_style": 11, "hair_tone": 1,
		"beard_style": BEARD_NONE, "top": &"camisa_grisa", "bottom": &"pantalons_negres",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_NONE,
	},
	"estacion_mecanico": {
		"gender": GENDER_MALE, "skin_tone": 1, "hair_style": 0, "hair_tone": 2,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_rustica", "bottom": &"pantalons_feina",
		"age": AGE_ADULT, "face_shape": 3, "scar": SCAR_NONE,
	},
	"estacion_prisionero": {
		"gender": GENDER_MALE, "skin_tone": 0, "hair_style": 1, "hair_tone": 2,
		"beard_style": BEARD_SCRUFFY, "top": &"camisa_estripada", "bottom": &"texans_estripats",
		"age": AGE_ADULT, "face_shape": 2, "scar": SCAR_CHEEK,
	},
}

static func normalize_gender(value: String) -> StringName:
	match value.strip_edges().to_lower():
		"dona", "female", "f", "woman":
			return GENDER_FEMALE
		_:
			return GENDER_MALE


static func allowed_hair_styles(gender: StringName) -> Array[int]:
	if normalize_gender(String(gender)) == GENDER_FEMALE:
		return FEMALE_HAIR_STYLES
	return MALE_HAIR_STYLES


static func default_hair_style(gender: StringName) -> int:
	if normalize_gender(String(gender)) == GENDER_FEMALE:
		return 4
	return 0


static func sanitize_hair_style(value: int, gender: StringName) -> int:
	var styles := allowed_hair_styles(gender)
	if styles.has(value):
		return value
	return default_hair_style(gender)


static func sanitize_age(value: int) -> int:
	return clampi(value, AGE_YOUNG, AGE_OLD)


static func sanitize_face_shape(value: int) -> int:
	return posmod(value, FACE_SHAPES.size())


static func sanitize_scar(value: int) -> int:
	return clampi(value, SCAR_NONE, SCAR_NAMES.size() - 1)


static func sanitize_beard(value: int, gender: StringName) -> int:
	if normalize_gender(String(gender)) == GENDER_FEMALE:
		return BEARD_NONE
	return clampi(value, BEARD_NONE, BEARD_FULL)


static func sanitize_hair_tone(value: int) -> int:
	return posmod(value, CharacterMaterialLibrary.HAIR_TONES.size())


static func sanitize_skin_tone(value: int) -> int:
	return posmod(value, CharacterMaterialLibrary.SKIN_TONES.size())


## Aspecte inicial raonable per a la pantalla de creació.
static func default_appearance(gender: StringName) -> Dictionary:
	var g := normalize_gender(String(gender))
	return {
		"gender": g,
		"skin_tone": 0,
		"hair_style": default_hair_style(g),
		"hair_tone": 1,
		"beard_style": BEARD_NONE,
		"beard_tone": 1,
		"face_shape": 0,
		"age": AGE_ADULT,
		"scar": SCAR_NONE,
	}


## Normalitza un diccionari d'aspecte (creació, NPC, guardat) i garanteix que
## el pentinat i la barba siguin coherents amb el gènere.
static func sanitize_appearance(profile: Dictionary, gender: StringName) -> Dictionary:
	var g := normalize_gender(String(gender))
	var base := default_appearance(g)
	var skin := sanitize_skin_tone(int(profile.get("skin_tone", base["skin_tone"])))
	var hair_style := sanitize_hair_style(int(profile.get("hair_style", base["hair_style"])), g)
	var hair_tone := sanitize_hair_tone(int(profile.get("hair_tone", base["hair_tone"])))
	var beard_style := sanitize_beard(int(profile.get("beard_style", base["beard_style"])), g)
	var beard_raw := int(profile.get("beard_tone", hair_tone))
	var beard_tone := sanitize_hair_tone(beard_raw)
	return {
		"gender": g,
		"skin_tone": skin,
		"hair_style": hair_style,
		"hair_tone": hair_tone,
		"beard_style": beard_style,
		"beard_tone": beard_tone,
		"face_shape": sanitize_face_shape(int(profile.get("face_shape", base["face_shape"]))),
		"age": sanitize_age(int(profile.get("age", base["age"]))),
		"scar": sanitize_scar(int(profile.get("scar", base["scar"]))),
	}


static func _pick_hair(seed: int, gender: StringName) -> int:
	var styles := allowed_hair_styles(gender)
	return styles[absi(seed) % styles.size()]


static func _pick_beard(seed: int) -> int:
	var r := absi(seed) % 8
	if r == 0:
		return BEARD_FULL
	if r <= 2:
		return BEARD_SCRUFFY
	return BEARD_NONE


static func _pick_age(seed: int) -> int:
	var r := absi(seed) % 10
	if r <= 1:
		return AGE_OLD
	if r == 2:
		return AGE_YOUNG
	return AGE_ADULT


static func _pick_scar(seed: int, gender: StringName) -> int:
	var threshold := 9 if normalize_gender(String(gender)) == GENDER_MALE else 4
	var r := absi(seed) % 100
	if r < threshold:
		return SCAR_CHEEK + (absi(seed) / 7) % 3
	return SCAR_NONE


static func _old_hair_tone(seed: int) -> int:
	# 0 = blanc, 5 = gris (vegeu CharacterMaterialLibrary.HAIR_TONES).
	return 5 if absi(seed) % 4 == 0 else 0


## Tria un to de pell ponderat (0 = pell clara/blanca, el més freqüent).
static func pick_weighted_skin(roll: float) -> int:
	var r := clampf(roll, 0.0, 0.99999)
	var acc := 0.0
	for i in range(SKIN_TONE_WEIGHTS.size()):
		acc += float(SKIN_TONE_WEIGHTS[i])
		if r < acc:
			return i
	return SKIN_TONE_WEIGHTS.size() - 1


## Perfil d'un **Habitant del Raso** genèric. Tot (gènere, to de pell,
## pentinat, to de cabell, barba i roba post-apocalíptica) surt d'un RNG
## determinista a partir de `seed`, de manera que el mateix habitant té la
## mateixa cara i la mateixa roba a l'església i al carrer.
static func habitant_profile(seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = absi(seed) + 1
	var gender := GENDER_FEMALE if rng.randf() < 0.5 else GENDER_MALE
	var skin_tone := pick_weighted_skin(rng.randf())
	var age_roll := rng.randf()
	var age := AGE_ADULT
	if age_roll < 0.20:
		age = AGE_OLD
	elif age_roll < 0.32:
		age = AGE_YOUNG
	var styles := allowed_hair_styles(gender)
	var hair_style := styles[rng.randi_range(0, styles.size() - 1)]
	var hair_tone := rng.randi_range(1, 4)
	if age == AGE_OLD:
		hair_tone = 0 if rng.randf() < 0.72 else 5
	var face_shape := rng.randi_range(0, FACE_SHAPES.size() - 1)
	var scar := SCAR_NONE
	var scar_roll := rng.randf()
	var scar_limit := 0.10 if gender == GENDER_MALE else 0.04
	if scar_roll < scar_limit:
		scar = SCAR_CHEEK + rng.randi_range(0, 2)
	var beard_style := BEARD_NONE
	if gender == GENDER_MALE:
		var beard_roll := rng.randf()
		if beard_roll < 0.18:
			beard_style = BEARD_FULL
		elif beard_roll < 0.50:
			beard_style = BEARD_SCRUFFY
	var tops := ClothingLibrary.POST_APOCALYPTIC_TOPS
	var bottoms := ClothingLibrary.POST_APOCALYPTIC_BOTTOMS
	var top_id: StringName = tops[rng.randi_range(0, tops.size() - 1)]
	var bottom_id: StringName = bottoms[rng.randi_range(0, bottoms.size() - 1)]
	return {
		"gender": gender,
		"skin_tone": skin_tone,
		"hair_style": hair_style,
		"hair_tone": hair_tone,
		"beard_style": beard_style,
		"beard_tone": hair_tone,
		"face_shape": face_shape,
		"age": age,
		"scar": scar,
		"top": top_id,
		"bottom": bottom_id,
	}


static func _guard_profile(role: String) -> Dictionary:
	var h := absi(role.hash())
	var tone := pick_weighted_skin(float(h % 1000) / 1000.0)
	var tone_base := ROLE_PROFILES["guarda"] as Dictionary
	var p := tone_base.duplicate()
	p["skin_tone"] = tone
	p["hair_tone"] = 1 + (h / 7) % 4
	p["beard_style"] = _pick_beard(h / 3)
	p["age"] = _pick_age(h / 19)
	if int(p["age"]) == AGE_OLD:
		p["hair_tone"] = _old_hair_tone(h / 11)
	p["face_shape"] = absi(h / 23) % FACE_SHAPES.size()
	p["scar"] = _pick_scar(h / 31, GENDER_MALE)
	return p


## Cert si el rol té un perfil d'aspecte definit a `ROLE_PROFILES`.
static func has_role_profile(role: String) -> bool:
	return ROLE_PROFILES.has(role.strip_edges().to_lower())


## Perfil complet d'aspecte per a un rol d'NPC.
## Retorna: gender, skin_tone, hair_style, hair_tone, beard_style, beard_tone,
## face_shape, age, scar, top, bottom.
static func profile_for(role: String, zone: String = "", female_hint: bool = false) -> Dictionary:
	var r := role.strip_edges().to_lower()
	var gender := GENDER_FEMALE if female_hint else GENDER_MALE
	var base: Dictionary = {}
	if ROLE_PROFILES.has(r):
		base = ROLE_PROFILES[r] as Dictionary
	elif r.begins_with("guarda") or r == "sargento":
		base = _guard_profile(r)
	if base.has("gender"):
		gender = normalize_gender(String(base["gender"]))
	var h := absi(("%s|%s|%s" % [r, zone, str(gender)]).hash())
	var outfit_role := "raso_veina" if r == "pilar" else r
	var outfit := ClothingLibrary.default_outfit(outfit_role, zone)
	var skin_count := CharacterMaterialLibrary.SKIN_TONES.size()
	var hair_tone_count := CharacterMaterialLibrary.HAIR_TONES.size()
	var age := sanitize_age(int(base.get("age", _pick_age(h / 19))))
	var hair_style := sanitize_hair_style(int(base.get("hair_style", _pick_hair(h / 5, gender))), gender)
	var hair_tone := 0
	if base.has("hair_tone"):
		hair_tone = posmod(int(base["hair_tone"]), hair_tone_count)
	elif age == AGE_OLD:
		hair_tone = _old_hair_tone(h / 11)
	else:
		hair_tone = 1 + absi(h / 11) % maxi(hair_tone_count - 2, 1)
	var beard_style := sanitize_beard(int(base.get("beard_style", BEARD_NONE)), gender)
	if gender == GENDER_MALE and not base.has("beard_style"):
		beard_style = _pick_beard(h / 13)
	var beard_tone := posmod(int(base.get("beard_tone", hair_tone)), hair_tone_count)
	var skin_tone := int(base.get("skin_tone", -1))
	if skin_tone < 0:
		skin_tone = pick_weighted_skin(float(h % 1000) / 1000.0)
	var face_shape := sanitize_face_shape(int(base.get("face_shape", absi(h / 23) % FACE_SHAPES.size())))
	var scar := sanitize_scar(int(base.get("scar", _pick_scar(h / 31, gender))))
	return {
		"gender": gender,
		"skin_tone": posmod(skin_tone, skin_count),
		"hair_style": hair_style,
		"hair_tone": hair_tone,
		"beard_style": beard_style,
		"beard_tone": beard_tone,
		"face_shape": face_shape,
		"age": age,
		"scar": scar,
		"top": StringName(base.get("top", outfit.get("top", &""))),
		"bottom": StringName(base.get("bottom", outfit.get("bottom", &""))),
	}


## Aspecte estable del jugador a partir del seu gènere i del nom/origen.
static func player_profile(gender: StringName, seed_text: String) -> Dictionary:
	var g := normalize_gender(String(gender))
	var h := absi(seed_text.hash())
	var beard := BEARD_NONE
	if g == GENDER_MALE:
		var r := (h / 17) % 6
		if r == 0:
			beard = BEARD_FULL
		elif r <= 2:
			beard = BEARD_SCRUFFY
	var hair_tone := (h / 11) % CharacterMaterialLibrary.HAIR_TONES.size()
	return {
		"gender": g,
		"skin_tone": h % CharacterMaterialLibrary.SKIN_TONES.size(),
		"hair_style": _pick_hair(h / 5, g),
		"hair_tone": hair_tone,
		"beard_style": beard,
		"beard_tone": hair_tone,
		"face_shape": absi(h / 23) % FACE_SHAPES.size(),
		"age": AGE_ADULT,
		"scar": _pick_scar(h / 31, g),
	}


## Cert si el rol és un guardaespatlles o guàrdia de l'Alcalde amb uniforme militar.
static func is_alcalde_guard(role: String) -> bool:
	var r := role.strip_edges().to_lower()
	return r == "carlos" or r.begins_with("guarda")
