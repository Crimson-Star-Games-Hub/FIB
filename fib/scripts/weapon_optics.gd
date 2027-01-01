class_name WeaponOptics
extends RefCounted
## Mires de les armes: quants augments té cada una, què deixa veure, on es colla i
## com s'hi apunta. Una sola taula: la modificació (materials, habilitat i
## avantatges) és a `WeaponModCatalog`, el model a `weapons_optics.py`, el vidre a
## `ScopeView` i la retícula a `ScopeReticle`.
##
## Cada arma només porta una mira (`slot` = `SLOT` a la modificació). Les que es
## treuen es desen a l'armari de mires (`OpticRack`).

const SLOT := &"optic"

## Què ensenya la mira a més d'acostar.
const PLAIN := 0
const NIGHT := 1
const THERMAL := 2

## - `piece`: peça de `HE_Mires.glb`. - `axis`: alçada de l'eix òptic sobre la base.
## - `zooms`: augments que es poden triar; només 1 = visor obert, sense tub.
## - `reach`: fins on arriba un tret apuntat amb ella (metres).
## - `eye`: distància de la base de la mira a l'ull en apuntar.
const OPTICS := {
	&"mira_punt_vermell": {
		"piece": "PuntVermell", "axis": 0.034, "zooms": [1.0], "vision": PLAIN,
		"reticle": &"punt", "reach": 0.0, "eye": 0.20,
	},
	&"mira_telescopica": {
		"piece": "Telescopica", "axis": 0.042, "zooms": [4.0], "vision": PLAIN,
		"reticle": &"creu", "reach": 180.0, "eye": 0.17,
	},
	&"mira_variable": {
		"piece": "Variable", "axis": 0.046, "zooms": [3.0, 6.0, 12.0], "vision": PLAIN,
		"reticle": &"mil", "reach": 300.0, "eye": 0.19, "rangefinder": true,
	},
	&"mira_nocturna": {
		"piece": "Nocturna", "axis": 0.048, "zooms": [2.0, 4.0], "vision": NIGHT,
		"reticle": &"creu_llum", "reach": 200.0, "eye": 0.18,
	},
	&"mira_termica": {
		"piece": "Termica", "axis": 0.046, "zooms": [2.0, 5.0], "vision": THERMAL,
		"reticle": &"digital", "reach": 200.0, "eye": 0.17,
	},
	# De fàbrica al Dragunov: ja és al model (peça `Optic`) i no es pot fabricar.
	&"pso_1": {
		"label": "PSO-1", "piece": "", "axis": 0.0, "zooms": [4.0], "vision": PLAIN,
		"reticle": &"pso", "reach": 180.0, "eye": 0.14,
	},
}

## Mira que porta l'arma tal com surt de fàbrica i centre del seu ocular.
const FACTORY := {&"dragunov_svd": &"pso_1"}
const FACTORY_PIECE := "Optic"
const FACTORY_AXIS := {&"dragunov_svd": Vector3(-0.004, 0.128, 0.0)}

## On es colla la brida: a sobre de la caixa, en coordenades del model (Godot).
const MOUNTS := {
	&"uzi": Vector3(0.0, 0.0830, -0.035),
	&"mp5": Vector3(0.0, 0.0815, -0.110),
	&"ak47": Vector3(0.0, 0.0900, -0.045),
	&"m4a1": Vector3(0.0, 0.0955, -0.100),
	&"remington_870": Vector3(0.0, 0.0830, -0.090),
	&"cetme_c": Vector3(0.0, 0.0830, -0.100),
	&"mauser_m43": Vector3(0.0, 0.0860, -0.090),
	&"winchester_94": Vector3(0.0, 0.0850, -0.075),
	&"dragunov_svd": Vector3(0.0, 0.0880, -0.085),
}

## Metres de més entre l'ull i la mira: el diòptric del darrere no ha de quedar
## enganxat a la càmera.
const EYE_EXTRA := {&"mp5": 0.16, &"cetme_c": 0.12}

const MODEL_ASSET := "HE_Mires"
const NODE_NAME := "Mira"

static var _pieces: Dictionary = {}


## Id de la mira que porta aquesta arma (la muntada o la de fàbrica), o buit.
static func of(weapon: ItemDef) -> StringName:
	if weapon == null:
		return &""
	var fitted := mounted(weapon)
	return fitted if not fitted.is_empty() else StringName(FACTORY.get(weapon.model_id(), &""))


## Id de la mira que s'hi ha muntat al banc, o buit.
static func mounted(weapon: ItemDef) -> StringName:
	if weapon != null:
		for id in weapon.mods:
			if OPTICS.has(id):
				return id
	return &""


static func spec(id: StringName) -> Dictionary:
	return OPTICS.get(id, {})


static func zooms(id: StringName) -> Array:
	return spec(id).get("zooms", [])


## Cert si s'hi mira per un tub (pantalla de mira) i no per un visor obert.
static func is_scope(id: StringName) -> bool:
	var steps := zooms(id)
	return not steps.is_empty() and float(steps[-1]) > 1.0


## Abast dels trets amb aquesta arma: la mira deixa aprofitar el fusell de lluny.
static func reach(weapon: ItemDef) -> float:
	return float(spec(of(weapon)).get("reach", 0.0))


## FOV (graus) que dona `zoom` augments a partir del FOV normal.
static func fov_for(base_fov: float, zoom: float) -> float:
	return rad_to_deg(2.0 * atan(tan(deg_to_rad(base_fov) * 0.5) / maxf(1.0, zoom)))


## «×4», «×3 / ×6 / ×12».
static func zoom_text(id: StringName) -> String:
	var parts: Array[String] = []
	for step in zooms(id):
		parts.append("×%d" % roundi(float(step)))
	return " / ".join(parts)


## Què fa la mira, en etiquetes curtes.
static func features(id: StringName) -> Array[String]:
	var info := spec(id)
	var out: Array[String] = []
	if info.is_empty():
		return out
	out.append("Augment " + zoom_text(id) if is_scope(id) else "Visor obert")
	match int(info["vision"]):
		NIGHT: out.append("Visió nocturna")
		THERMAL: out.append("Visió tèrmica")
	if bool(info.get("rangefinder", false)):
		out.append("Telèmetre")
	return out


static func feature_text(id: StringName) -> String:
	return "  ·  ".join(features(id))


## Nom per a la interfície (el de la modificació, o el de la mira de fàbrica).
static func display_name(id: StringName) -> String:
	var text := String(spec(id).get("label", Crafting.mod(id).get("label", id)))
	return text.left(1).to_upper() + text.substr(1)


## Icona de la mira; la de fàbrica fa servir la de la telescòpica.
static func icon(id: StringName) -> Texture2D:
	return ItemModel.icon(&"mira_telescopica" if FACTORY.values().has(id) else id)


## Posició del model perquè l'eix de la mira quedi al centre de la vista.
static func aim_position(weapon: ItemDef, fallback: Vector3) -> Vector3:
	var id := of(weapon)
	if id.is_empty():
		return fallback
	var info := spec(id)
	var model := weapon.model_id()
	var axis: Vector3 = FACTORY_AXIS.get(model, Vector3.ZERO)
	if mounted(weapon) != &"":
		if not MOUNTS.has(model):
			return fallback
		axis = (MOUNTS[model] as Vector3) + Vector3.UP * float(info["axis"])
	var eye := float(info["eye"]) + float(EYE_EXTRA.get(model, 0.0))
	return Vector3(-axis.x, -axis.y, -eye - axis.z)


## Colla al model la mira que toca i amaga la de fàbrica si se n'ha posat una altra.
static func fit(model: Node3D, weapon: ItemDef) -> void:
	var id := mounted(weapon)
	if model == null or id.is_empty() or not MOUNTS.has(weapon.model_id()):
		return
	var factory := model.find_child(FACTORY_PIECE, true, false) as Node3D
	if factory != null:
		factory.visible = false
	var piece := make(id)
	if piece == null:
		return
	piece.name = NODE_NAME
	piece.position = MOUNTS[weapon.model_id()]
	# Mateixa ombra i mateix detall que la resta de l'arma.
	var body := model.find_children("*", "MeshInstance3D", true, false)
	if not body.is_empty():
		piece.cast_shadow = (body[0] as MeshInstance3D).cast_shadow
		piece.lod_bias = (body[0] as MeshInstance3D).lod_bias
	model.add_child(piece)


## Model d'una mira sola, amb la base de la brida a l'origen.
static func make(id: StringName) -> MeshInstance3D:
	var piece := String(spec(id).get("piece", ""))
	if piece.is_empty():
		return null
	if _pieces.is_empty():
		_load_pieces()
	if not _pieces.has(piece):
		return null
	var node := MeshInstance3D.new()
	node.mesh = _pieces[piece]
	HeroWeaponLibrary.apply_materials(node)
	return node


static func _load_pieces() -> void:
	var path := HeroExtraAssets.path_for(MODEL_ASSET)
	if not ResourceLoader.exists(path):
		return
	var scene := (load(path) as PackedScene).instantiate()
	for mesh in scene.find_children("*", "MeshInstance3D", true, false):
		_pieces[String(mesh.name)] = (mesh as MeshInstance3D).mesh
	scene.free()
