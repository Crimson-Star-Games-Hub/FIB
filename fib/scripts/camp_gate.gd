extends StaticBody3D
## Porta de fusta de doble fulla del Camp dels Vàndalos.
##
## Substitueix l'antiga barrera invisible: quan el vigilant de la torre no ha
## donat permís de pas (`camp_permis_pas`) la porta és tancada i bloqueja el
## pas; en rebre el permís (o durant un assalt al camp / després de guanyar-lo)
## les dues fulles s'obren cap a dins i la col·lisió es desactiva.
##
## La mateixa porta inclou una àrea de proximitat a la banda sud: quan el
## jugador s'hi acosta amb la porta encara tancada, el diàleg del vigilant
## (`vandal_guarda`) s'inicia automàticament sense haver de mirar-lo ni prémer
## cap tecla.

const CampAssetsScript := preload("res://scripts/camp_assets.gd")
const AmbienceSoundLibraryScript := preload("res://scripts/ambience_sound_library.gd")

const OPEN_FLAGS := [
	&"camp_permis_pas",
	&"assalt_camp_en_curs",
	&"assalt_camp_guanyat",
]

# --- Geometria de la porta ---------------------------------------------------
const GATE_WIDTH := 6.15
const GATE_HEIGHT := 3.0
## Gruix del volum de col·lisió (les fulles de fusta són més primes).
const GATE_COLLISION_DEPTH := 0.42
const PLANK_DEPTH := 0.14
const PLANK_COUNT := 8
const HALF_WIDTH := GATE_WIDTH * 0.5
## Angle d'obertura de cada fulla (graus cap a l'interior, cap al nord).
const OPEN_ANGLE_DEG := 102.0
const OPEN_DURATION := 1.2
const DIAGONAL_Y0 := 0.40
const DIAGONAL_Y1 := 2.50
const BATTEN_Y := [0.62, 2.28]
const STRAP_Y := [0.32, 2.74]

# --- Àrea de diàleg automàtic amb el vigilant --------------------------------
## Radi i centre (relatiu a la porta) on el vigilant crida el jugador.
const AUTO_DIALOGUE_RADIUS := 5.0
const AUTO_DIALOGUE_OFFSET := Vector3(0.0, 1.5, 1.2)
const GUARD_DIALOGUE_ID := &"vandal_guarda"

# --- So d'obrir i tancar (com les portes HERO) -------------------------------
const DOOR_SOUND_VOLUME_DB := -3.0
const DOOR_SOUND_UNIT_SIZE := 7.0
const DOOR_SOUND_MAX_DISTANCE := 45.0
const DOOR_SOUND_PITCH_JITTER := 0.04

var _hinge_left: Node3D
var _hinge_right: Node3D
var _wood_light: Material
var _wood_dark: Material
var _wood_rough: Material
var _metal: Material
var _corrugated: Material
var _rust: Material
var _collision_shapes: Array[CollisionShape3D] = []
var _tween: Tween
var _audio: AudioStreamPlayer3D
var _dialogue_zone: Area3D
var _open := false
var _ready_done := false


func _ready() -> void:
	add_to_group("camp_gate")
	_build_visuals()
	_ensure_collision()
	_build_audio()
	_build_dialogue_zone()
	var dm := _dialogue_manager()
	if dm != null and dm.has_signal("flag_changed") \
			and not dm.flag_changed.is_connected(_on_flag_changed):
		dm.flag_changed.connect(_on_flag_changed)
	_set_open(is_open(), true)
	_ready_done = true


func _on_flag_changed(_flag: String, _value: Variant) -> void:
	_set_open(is_open(), false)


## Cert si la porta ha de ser oberta segons els flags actuals.
func is_open() -> bool:
	var dm := _dialogue_manager()
	if dm == null:
		return false
	for raw in OPEN_FLAGS:
		if bool(dm.get_flag(String(raw), false)):
			return true
	return false


func is_closed() -> bool:
	return not is_open()


# ============================================================================
#  Construcció visual de les dues fulles
# ============================================================================

func _build_visuals() -> void:
	_wood_light = CampAssetsScript.material_for("MAT_CampWood")
	_wood_dark = CampAssetsScript.material_for("MAT_CampWoodDark")
	_wood_rough = CampAssetsScript.material_for("MAT_CampBark")
	_metal = CampAssetsScript.material_for("MAT_CampIron")
	_corrugated = CampAssetsScript.material_for("MAT_ScrapCorrugated")
	_rust = CampAssetsScript.material_for("MAT_Rust")
	_hinge_left = _make_leaf("FrontissaOest", -HALF_WIDTH, 1.0, 1.37)
	_hinge_right = _make_leaf("FrontissaEst", HALF_WIDTH, -1.0, 4.21)


## Muntatge d'una fulla amb frontissa a `hinge_x`. `direction` ?s +1 per a la
## fulla oest (creix cap al centre) i -1 per a la de l'est.
func _make_leaf(node_name: String, hinge_x: float, direction: float, phase: float) -> Node3D:
	var hinge := Node3D.new()
	hinge.name = node_name
	hinge.position = Vector3(hinge_x, 0.0, 0.0)
	add_child(hinge)
	var leaf := Node3D.new()
	leaf.name = "Fulla"
	hinge.add_child(leaf)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(round(phase * 997.0)) + 41
	# Taulons verticals guerxos, d'amplades i al?ades irregulars i de tres
	# tons de fusta (escor?a, fosc i mig): res de bloc pla ni ratlles rectes.
	var wood_mats: Array[Material] = [_wood_rough, _wood_light, _wood_dark,
		_wood_light, _wood_rough, _wood_dark, _wood_light, _wood_rough]
	var widths: Array[float] = []
	var total := 0.0
	for i in range(PLANK_COUNT):
		var wf := rng.randf_range(0.86, 1.16)
		widths.append(wf)
		total += wf
	var usable := HALF_WIDTH - 0.02
	var x_cursor := 0.015
	var plank_centers: Array[float] = []
	for i in range(PLANK_COUNT):
		var pw := usable * widths[i] / total
		var top := GATE_HEIGHT - 0.02 - rng.randf_range(0.0, 0.14)
		if i == 2:
			top -= 0.10
		var bottom := rng.randf_range(0.015, 0.055)
		var ph := top - bottom
		var xc := direction * (x_cursor + pw * 0.5)
		plank_centers.append(xc)
		var mesh := CampGateMesh.plank_mesh(pw + 0.014, ph,
			rng.randf_range(0.112, 0.145), 300 + int(round(phase * 100.0)) + i)
		var mi := _add_mesh(leaf, mesh,
			Vector3(xc, bottom, rng.randf_range(-0.012, 0.012)),
			wood_mats[i % wood_mats.size()])
		mi.rotation.z = rng.randf_range(-0.012, 0.012)
		x_cursor += pw
	# Pal de la vora central (on es troben les dues fulles) i refor?os.
	_add_mesh(leaf, CampGateMesh.plank_mesh(0.17, GATE_HEIGHT - 0.05, 0.19,
		700 + int(round(phase * 10.0))),
		Vector3(direction * (HALF_WIDTH - 0.085), 0.025, 0.02), _wood_rough)
	# Travessers horitzontals a les dues cares, amb claus de ferro.
	var batten_span := HALF_WIDTH - 0.14
	var batten_x := direction * (HALF_WIDTH * 0.5 + 0.005)
	for y in BATTEN_Y:
		for side: float in [-1.0, 1.0]:
			var zc: float = side * (PLANK_DEPTH * 0.5 + 0.04)
			var by := float(y) + rng.randf_range(-0.02, 0.02)
			var bat := _add_box(leaf, Vector3(batten_span, rng.randf_range(0.16, 0.195), 0.075),
				Vector3(batten_x, by, zc), _wood_dark)
			bat.rotation.z = rng.randf_range(-0.012, 0.012)
		for i in range(PLANK_COUNT):
			if i % 2 == 0:
				_add_bolt(leaf, Vector3(plank_centers[i], float(y), 0.158), _metal, 0.023)
	# Riostes diagonals gruixudes a les dues cares.
	var start_x := direction * 0.30
	var end_x := direction * (HALF_WIDTH - 0.28)
	var dx := end_x - start_x
	var dy := DIAGONAL_Y1 - DIAGONAL_Y0
	var diag_len := sqrt(dx * dx + dy * dy)
	var diag_angle := atan2(dy, dx)
	for side: float in [-1.0, 1.0]:
		var zc: float = side * (PLANK_DEPTH * 0.5 + 0.052)
		var dg := _add_box(leaf, Vector3(diag_len, 0.155, 0.062),
			Vector3((start_x + end_x) * 0.5, (DIAGONAL_Y0 + DIAGONAL_Y1) * 0.5, zc),
			_wood_rough if side > 0.0 else _wood_dark, diag_angle)
		dg.rotation.z += rng.randf_range(-0.01, 0.01)
	for k in range(4):
		var t := 0.18 + 0.22 * float(k)
		_add_bolt(leaf, Vector3(lerpf(start_x, end_x, t), lerpf(DIAGONAL_Y0, DIAGONAL_Y1, t), 0.176),
			_metal, 0.021)
	# Ferramenta de ferro forjat: barnilles, frontisses, claus i passador.
	for y in STRAP_Y:
		for side: float in [-1.0, 1.0]:
			var zc: float = side * 0.118
			_add_box(leaf, Vector3(0.95, 0.12, 0.045),
				Vector3(direction * 0.55, float(y), zc), _metal)
			if side > 0.0:
				for bolt_x in [0.20, 0.50, 0.80]:
					_add_bolt(leaf, Vector3(direction * float(bolt_x), float(y), 0.148),
						_metal, 0.024)
	# Frontisses: tres tambors cil?ndrics al pal de la frontissa.
	for y in [0.34, 1.48, 2.72]:
		_add_cylinder(leaf, 0.036, 0.26, Vector3(direction * 0.035, float(y), 0.095), _metal)
		_add_cylinder(leaf, 0.022, 0.34, Vector3(direction * 0.035, float(y), -0.02), _metal)
	# Xapes ondulades reals repenjades i clavades per sobre (pegats de ferralla).
	var specs: Array = []
	if direction > 0.0:
		specs = [
			[Vector3(direction * 0.95, 0.62, 0.172), 1.46, 0.92, 9, 0.03, _corrugated],
			[Vector3(direction * 0.52, 2.04, 0.168), 0.78, 0.60, 5, -0.05, _rust],
		]
	else:
		specs = [
			[Vector3(direction * 1.12, 1.92, 0.172), 1.10, 0.82, 7, -0.06, _rust],
			[Vector3(direction * 0.55, 0.60, 0.168), 0.86, 0.66, 6, 0.04, _corrugated],
		]
	for sp in specs:
		var pm := CampGateMesh.corrugated_patch_mesh(float(sp[1]), float(sp[2]),
			int(sp[3]), int(round(phase * 10.0)) + int(sp[3]))
		var patch := _add_mesh(leaf, pm, sp[0], sp[5])
		patch.rotation.z = float(sp[4])
		var ca: float = cos(float(sp[4]))
		var sa: float = sin(float(sp[4]))
		for cx in [-1.0, 1.0]:
			for cy in [-1.0, 1.0]:
				var ox: float = cx * float(sp[1]) * 0.38
				var oy: float = cy * float(sp[2]) * 0.34
				var bp: Vector3 = sp[0] + Vector3(ox * ca - oy * sa, ox * sa + oy * ca, 0.026)
				_add_bolt(leaf, bp, _metal, 0.022)
	# Placa i barra de passador a la vora del mig (cara sud, la que ve el jugador).
	var edge_x := direction * (HALF_WIDTH - 0.085)
	_add_box(leaf, Vector3(0.20, 0.88, 0.055), Vector3(edge_x, 1.42, 0.145), _metal)
	_add_box(leaf, Vector3(0.78, 0.105, 0.06),
		Vector3(direction * (HALF_WIDTH - 0.47), 1.56, 0.165), _metal)
	for bz in [1.12, 1.72]:
		_add_bolt(leaf, Vector3(edge_x, float(bz), 0.18), _metal, 0.024)
	# Anella de ferro per estirar la fulla.
	var ring_mesh := CampGateMesh.vertex_colored(
		MeshFactory.torus(0.10, 0.145, 18, 8), 0.34, 0.46, 0.5, 0.9)
	var ring := MeshInstance3D.new()
	ring.name = "Anella"
	ring.mesh = ring_mesh
	ring.material_override = _metal
	ring.position = Vector3(direction * (HALF_WIDTH - 0.40), 1.05, 0.17)
	ring.rotation.x = PI * 0.5
	leaf.add_child(ring)
	return hinge


func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_cylinder(parent: Node3D, radius: float, height: float, pos: Vector3,
		mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = CampGateMesh.vertex_colored(
		MeshFactory.smooth_cylinder(radius, height, 10), 0.34, 0.46, 0.5, 0.9)
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_bolt(parent: Node3D, pos: Vector3, mat: Material, radius: float = 0.022) -> MeshInstance3D:
	var mi := _add_cylinder(parent, radius, 0.036, pos, mat)
	mi.rotation.x = PI * 0.5
	return mi


func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material,
		rot_z: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = CampGateMesh.vertex_colored(
		MeshFactory.beveled_box(size, 0.012), 0.20, 0.44, 0.5, 0.92)
	mi.material_override = mat
	mi.position = pos
	if rot_z != 0.0:
		mi.rotation.z = rot_z
	parent.add_child(mi)
	return mi


## Crea la caixa de col·lisió si el món no n'ha afegit cap. Així les proves
## poden injectar la seva pròpia forma abans d'afegir la porta a l'arbre.
func _ensure_collision() -> void:
	_collision_shapes.clear()
	for child in get_children():
		if child is CollisionShape3D:
			_collision_shapes.append(child as CollisionShape3D)
	if not _collision_shapes.is_empty():
		return
	var shape := CollisionShape3D.new()
	shape.name = "ColisioPorta"
	var box := BoxShape3D.new()
	box.size = Vector3(GATE_WIDTH, GATE_HEIGHT, GATE_COLLISION_DEPTH)
	shape.shape = box
	shape.position = Vector3(0.0, GATE_HEIGHT * 0.5, 0.0)
	add_child(shape)
	_collision_shapes.append(shape)


# ============================================================================
#  Obertura, tancament i so
# ============================================================================

func _set_open(value: bool, instant: bool) -> void:
	var changed := value != _open
	_open = value
	for shape in _collision_shapes:
		if shape != null and is_instance_valid(shape):
			shape.disabled = value
	_animate_leaves(instant)
	if changed and _ready_done:
		_play_door_sound(value)


func _animate_leaves(instant: bool) -> void:
	var angle := deg_to_rad(OPEN_ANGLE_DEG)
	var left_target := angle if _open else 0.0
	var right_target := -angle if _open else 0.0
	if _tween != null and _tween.is_valid():
		_tween.kill()
	if instant or not is_inside_tree():
		_hinge_left.rotation.y = left_target
		_hinge_right.rotation.y = right_target
		return
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_hinge_left, "rotation:y", left_target, OPEN_DURATION)
	_tween.parallel().tween_property(_hinge_right, "rotation:y", right_target, OPEN_DURATION)


func _build_audio() -> void:
	_audio = AudioStreamPlayer3D.new()
	_audio.name = "SoPorta"
	_audio.bus = &"SFX"
	_audio.volume_db = DOOR_SOUND_VOLUME_DB
	_audio.unit_size = DOOR_SOUND_UNIT_SIZE
	_audio.max_distance = DOOR_SOUND_MAX_DISTANCE
	_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_audio.panning_strength = 1.0
	add_child(_audio)


func _play_door_sound(opening: bool) -> void:
	if _audio == null or not is_inside_tree():
		return
	var stream := AmbienceSoundLibraryScript.door_open_stream(false) if opening \
		else AmbienceSoundLibraryScript.door_close_stream(false)
	if stream == null:
		return
	_audio.stream = stream
	_audio.pitch_scale = 1.0 + randf_range(-DOOR_SOUND_PITCH_JITTER, DOOR_SOUND_PITCH_JITTER)
	_audio.play()


# ============================================================================
#  Diàleg automàtic amb el vigilant en apropar-se a la porta
# ============================================================================

func _build_dialogue_zone() -> void:
	_dialogue_zone = Area3D.new()
	_dialogue_zone.name = "ZonaDialegGuarda"
	_dialogue_zone.collision_layer = 0
	_dialogue_zone.collision_mask = 1
	_dialogue_zone.monitoring = true
	var shape := CollisionShape3D.new()
	shape.name = "FormaZona"
	var sphere := SphereShape3D.new()
	sphere.radius = AUTO_DIALOGUE_RADIUS
	shape.shape = sphere
	shape.position = AUTO_DIALOGUE_OFFSET
	_dialogue_zone.add_child(shape)
	_dialogue_zone.body_entered.connect(_on_zone_body_entered)
	add_child(_dialogue_zone)


func _on_zone_body_entered(body: Node3D) -> void:
	if body == null or not body.is_in_group("player"):
		return
	# Diferenciar-ho al proper fotograma evita entrar en un diàleg mentre la
	# física encara està resolent el moviment del jugador.
	call_deferred("try_start_guard_dialogue")


## Inicia automàticament el diàleg del vigilant de la torre si la porta encara
## és tancada, el vigilant és viu i no hi ha cap altra pantalla modal oberta.
## Retorna cert si s'ha començat el diàleg.
func try_start_guard_dialogue() -> bool:
	if not is_inside_tree() or is_open():
		return false
	var dm := _dialogue_manager()
	if dm == null or String(dm.current_npc_id) != "":
		return false
	var gs := get_node_or_null("/root/GameState")
	if gs != null and bool(gs.get("modal_open")):
		return false
	var guard := _find_guard()
	if guard == null or guard.is_dead() or guard.is_hostile():
		return false
	if String(guard.dialogue_id) != String(GUARD_DIALOGUE_ID):
		return false
	return bool(dm.start_dialogue(guard.dialogue_id, guard.display_name))


func _find_guard() -> NPC:
	for raw in get_tree().get_nodes_in_group("vandals"):
		var npc := raw as NPC
		if npc == null or not is_instance_valid(npc):
			continue
		if bool(npc.get_meta(&"tower_guard", false)) \
				or String(npc.dialogue_id) == String(GUARD_DIALOGUE_ID):
			return npc
	return null


func _dialogue_manager() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("DialogueManager")
