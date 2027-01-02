class_name BuildPiece
extends Node3D
const AMBIENT_FX := preload("res://scripts/ambient_fx.gd")
## Una peça construïda: el model del catàleg i el que fa (llum, llit, banc,
## armari). Els armaris que posa el jugador comencen buits i li fan de magatzem;
## els que ja hi eren conserven el seu botí.

const EDIT_COLOR := Color(1.0, 0.72, 0.22, 0.30)
const TINT_SHADER := preload("res://shaders/build_tint.gdshader")
const LOOT_PREFIX := "construccio"

static var _highlight: ShaderMaterial

var uid := 0
var id: StringName = &""
var zone: StringName = &""
var _model: Node3D


## Crea la peça d'un registre de `BuildState` a dins de `parent`.
static func create(parent: Node, zone_id: StringName, record: Dictionary) -> BuildPiece:
	var piece := BuildPiece.new()
	piece.uid = int(record["uid"])
	piece.id = StringName(record["id"])
	piece.zone = zone_id
	piece.name = "Peca%d" % piece.uid
	# Les peces es mouen durant la partida: no es poden fusionar amb la sala.
	piece.set_meta(StaticBatcher.KEEP_META, true)
	piece.transform = BuildState.record_transform(record)
	parent.add_child(piece)
	piece._build(bool(record.get("original", false)))
	return piece


func shape() -> BuildShape:
	return BuildShape.of(id)


func _build(original: bool) -> void:
	var info := BuildCatalog.entry(id)
	if info.is_empty():
		return
	if info["function"] == &"crafting":
		# El banc ja porta el seu model, la col·lisió i la interacció.
		_model = CraftingBench.new()
		add_child(_model)
		return
	_model = BuildCatalog.spawn(id, self, true)
	if _model == null:
		return
	var light: Dictionary = info["light"]
	var is_fire := String(id) in ["fire_pit", "campfire", "hearth", "torch_post", "drug_still"]
	if is_fire:
		# Foc viu: flama, partícules i llum pampallugant en lloc d'una bombeta fixa.
		var hint: Vector3 = light.get("pos", Vector3(0.0, 0.4, 0.0)) if not light.is_empty() else Vector3(0.0, 0.4, 0.0)
		AMBIENT_FX.attach_piece(self, String(id), true, hint - Vector3(0.0, 0.25, 0.0) if String(id) != "torch_post" else hint - Vector3(0.0, 0.22, 0.0))
	elif not light.is_empty():
		_add_light(light)
	AMBIENT_FX.attach_piece(self, String(id), false)
	if info["function"] == &"bed":
		add_child(RestBed.new())
	_setup_loot(original)


func _add_light(spec: Dictionary) -> void:
	var light := OmniLight3D.new()
	light.position = spec.get("pos", Vector3.UP)
	light.light_color = spec.get("color", Color(1.0, 0.80, 0.56))
	light.light_energy = float(spec.get("energy", 2.0))
	light.omni_range = float(spec.get("range", 6.0))
	light.shadow_enabled = false
	add_child(light)


func _setup_loot(original: bool) -> void:
	var loot := container()
	if loot == null:
		return
	var loot_id := StringName("%s_%s_%d" % [LOOT_PREFIX, zone, uid])
	if original:
		loot.persistent_id = loot_id
		loot.call("_restore_from_game_state")
		return
	loot.configure_loot(loot.kind, [], [], 1.0, 0, 0, 0, 0, loot_id)


## L'armari o caixa de la peça, si en té.
func container() -> LootContainer:
	if _model == null:
		return null
	for child in _model.get_children():
		if child is LootContainer:
			return child
	return null


## Cert si hi ha alguna cosa a dins: no es pot desmuntar ni desar.
func has_contents() -> bool:
	var loot := container()
	if loot == null:
		return false
	loot.ensure_loot_rolled()
	return not loot.is_empty()


## En mode de construcció s'amaguen els rètols «Dormir [E]», «Obrir [E]»...
func set_editing(on: bool) -> void:
	for child in get_children():
		if child is RestBed:
			child.visible = not on
	var loot := container()
	if loot != null:
		loot.visible = not on


func set_highlighted(on: bool) -> void:
	if _highlight == null:
		_highlight = tint_material(EDIT_COLOR)
	for mesh in find_children("*", "MeshInstance3D", true, false):
		(mesh as MeshInstance3D).material_overlay = _highlight if on else null


func set_collision_enabled(on: bool) -> void:
	for node in find_children("*", "CollisionShape3D", true, false):
		if node.get_parent() is StaticBody3D:
			(node as CollisionShape3D).set_deferred("disabled", not on)


## Capa de color per sobre dels materials de la peça.
static func tint_material(color: Color) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = TINT_SHADER
	mat.set_shader_parameter("tint", color)
	return mat
