extends RefCounted
## **Carretera de Ciudad Caos a llevant d'El Raso**: un brancal asfaltat que
## surt de l'extrem est de l'esplanada industrial (z ≈ 76) fins a un control
## de carretera amb pòrtic de formigó, garita i barrera.
##
## Fins que no es mostra l'epíleg de la Successió (`caos_desbloquejat`), la
## barrera és baixada, té col·lisió i el trigger de sortida no deixa passar.
## En desbloquejar-se, la barrera s'aixeca i el pas queda obert cap a
## `caos_arrabal` (arribada `caos_arrabal_from_raso`). La tornada des del
## districte col·loca el jugador a l'oest del control (`raso_from_ciudad_caos`).

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const HERO_MATERIALS := preload("res://scripts/hero_material_library.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")

const ROAD_Z := 76.0
const ROAD_START_X := 70.05
const ROAD_END_X := 80.4
const ROAD_WIDTH := 5.6
const SHOULDER_WIDTH := 8.0
const ROAD_TOP_OFFSET := 0.048
const SHOULDER_TOP_OFFSET := 0.030
const ROAD_BOTTOM_OFFSET := -0.02
const ROAD_COLLISION_HEIGHT := 0.06

const ARCH_X := 79.0
const ARCH_HALF_SPAN := 3.4
const ARCH_POST_SIZE := Vector3(0.62, 5.0, 0.62)
const ARCH_BEAM_SIZE := Vector3(0.72, 0.8, 7.5)
const ARCH_BEAM_Y := 5.35
const SIGN_TEXT := "CIUDAD CAOS"
const SIGN_Y := 5.35

const BARRIER_X := 77.0
const BARRIER_Z0 := 72.9
const BARRIER_LENGTH := 6.0
const BARRIER_Y := 1.15
const BARRIER_OPEN_ANGLE := -1.32
const BARRIER_OPEN_TIME := 0.9

const HUT_POS := Vector3(72.6, 0.0, 82.0)
const HUT_W := 3.2
const HUT_H := 2.5
const HUT_D := 2.6
const HUT_SIGN := "CONTROL DE ACCESO"

const TRIGGER_X := 80.0
const TRIGGER_SIZE := Vector3(1.8, 4.0, 6.4)
const TRIGGER_TITLE := "CIUDAD CAOS"
const TRIGGER_ARRIVAL := &"caos_arrabal_from_raso"
const UNLOCK_FLAG := "caos_desbloquejat"

const PUDDLES := [
	[71.4, 75.3, 1.05, 0.55], [74.6, 77.1, 1.2, 0.58], [77.8, 75.2, 0.9, 0.48],
]

var _w
var _rng := RandomNumberGenerator.new()
var _barrier_pivot: Node3D
var _barrier_body: StaticBody3D
var _barrier_unlocked := false


func _init(world) -> void:
	_w = world
	_rng.seed = 20261224


func build() -> void:
	var root := Node3D.new()
	root.name = "CarreteraCiutat"
	_w.add_child(root)
	_build_road(root)
	_build_arch_and_hut(root)
	_build_barrier(root)
	_build_puddles(root)
	_build_exit_trigger(root)
	_connect_unlock()


# ============================================================================
#  Calçada i vorals
# ============================================================================

func _build_road(root: Node3D) -> void:
	var road := Node3D.new()
	road.name = "CalzadaCiutat"
	root.add_child(road)
	var asphalt := RasoRoadBuilder.asphalt_material()
	var shoulder := PBR_LIBRARY.make(&"forest_gravel")
	_add_ribbon(road, "VoralsCiutat", SHOULDER_WIDTH, SHOULDER_TOP_OFFSET, shoulder)
	_add_ribbon(road, "AsfaltCiutat", ROAD_WIDTH, ROAD_TOP_OFFSET, asphalt)
	# Passat el control, la carretera segueix bosc endins i es perd en un revolt.
	var beyond := RasoExits.curve(RasoExits.CITY)
	RasoRoadBuilder.build_ribbon(road, "VoralsMesEnlla", beyond, -SHOULDER_WIDTH * 0.5,
		SHOULDER_WIDTH * 0.5, SHOULDER_TOP_OFFSET, shoulder)
	RasoRoadBuilder.build_ribbon(road, "AsfaltMesEnlla", beyond, -ROAD_WIDTH * 0.5,
		ROAD_WIDTH * 0.5, ROAD_TOP_OFFSET, asphalt)
	# Col·lisió de la calçada, enrasada amb la cara de l'asfalt.
	var body := StaticBody3D.new()
	body.name = "ColisioCalzadaCiutat"
	var length := ROAD_END_X - ROAD_START_X
	body.position = Vector3((ROAD_START_X + ROAD_END_X) * 0.5,
		ROAD_TOP_OFFSET - ROAD_COLLISION_HEIGHT * 0.5, ROAD_Z)
	root.add_child(body)
	_w._add_collision(body, Vector3(length, ROAD_COLLISION_HEIGHT, ROAD_WIDTH))


func _add_ribbon(parent: Node3D, node_name: String, width: float, top_offset: float,
		mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := 12
	var half := width * 0.5
	var top_n: Array[Vector3] = []
	var top_s: Array[Vector3] = []
	var bot_n: Array[Vector3] = []
	var bot_s: Array[Vector3] = []
	for i in range(steps + 1):
		var x := lerpf(ROAD_START_X, ROAD_END_X, float(i) / float(steps))
		var zn := ROAD_Z - half
		var zs := ROAD_Z + half
		var yn: float = TERRAIN_SCRIPT.ground_y(x, zn)
		var ys: float = TERRAIN_SCRIPT.ground_y(x, zs)
		top_n.append(Vector3(x, yn + top_offset, zn))
		top_s.append(Vector3(x, ys + top_offset, zs))
		bot_n.append(Vector3(x, yn + ROAD_BOTTOM_OFFSET, zn))
		bot_s.append(Vector3(x, ys + ROAD_BOTTOM_OFFSET, zs))
	for i in range(steps):
		var a := top_s[i]
		var b := top_n[i]
		var c := top_s[i + 1]
		var d := top_n[i + 1]
		_quad(st, a, b, c, d, Vector3.UP)
		_quad(st, top_n[i], bot_n[i], top_n[i + 1], bot_n[i + 1], Vector3(0, 0, -1))
		_quad(st, bot_s[i], top_s[i], bot_s[i + 1], top_s[i + 1], Vector3(0, 0, 1))
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		normal: Vector3) -> void:
	for p in [a, b, c, b, d, c]:
		st.set_normal(normal)
		st.set_uv(Vector2(p.x, p.z) * 0.25)
		st.add_vertex(p)


# ============================================================================
#  Pòrtic "CIUDAD CAOS" i garita
# ============================================================================

func _build_arch_and_hut(root: Node3D) -> void:
	var arch := Node3D.new()
	arch.name = "PorticCiutat"
	root.add_child(arch)
	var concrete := PBR_LIBRARY.make(&"concrete_dark")
	var concrete_mid := PBR_LIBRARY.make(&"concrete")
	concrete.albedo_color = Color(0.34, 0.34, 0.32)
	concrete_mid.albedo_color = Color(0.5, 0.48, 0.43)
	for side: float in [-1.0, 1.0]:
		var pz := ROAD_Z + side * ARCH_HALF_SPAN
		_w._mesh_box(ARCH_POST_SIZE, Vector3(ARCH_X, ARCH_POST_SIZE.y * 0.5, pz),
			concrete, Vector3.ZERO, arch)
		_w._collision_box(Vector3(ARCH_POST_SIZE.x + 0.12, ARCH_POST_SIZE.y, ARCH_POST_SIZE.z + 0.12),
			Vector3(ARCH_X, ARCH_POST_SIZE.y * 0.5, pz), root)
	_w._mesh_box(ARCH_BEAM_SIZE, Vector3(ARCH_X, ARCH_BEAM_Y, ROAD_Z),
		concrete, Vector3.ZERO, arch)
	# Rètol penjat a la cara oest del pòrtic (la que veu qui arriba d'El Raso).
	_w._add_sign(SIGN_TEXT, Vector3(ARCH_X - 0.44, SIGN_Y, ROAD_Z), -PI * 0.5,
		44, Color(0.92, 0.84, 0.62))
	# Llum càlid sota el pòrtic (s'encén de nit amb la resta de fanals).
	var lamp := OmniLight3D.new()
	lamp.name = "LlumPorticCiutat"
	lamp.position = Vector3(ARCH_X - 0.35, 4.55, ROAD_Z)
	lamp.light_color = Color(1.0, 0.72, 0.4)
	lamp.light_energy = 2.3
	lamp.omni_range = 12.0
	lamp.shadow_enabled = false
	root.add_child(lamp)
	if _w.has_method("_register_night_light"):
		_w._register_night_light(lamp, 2.3, true, true)

	# Garita de control al costat sud de la calçada.
	var hut := Node3D.new()
	hut.name = "GaritaControl"
	root.add_child(hut)
	var hy: float = TERRAIN_SCRIPT.ground_y(HUT_POS.x, HUT_POS.z)
	var hx := HUT_POS.x
	var hz := HUT_POS.z
	var wall := PBR_LIBRARY.make(&"concrete")
	wall.albedo_color = Color(0.46, 0.43, 0.37)
	var roof := PBR_LIBRARY.make(&"rust")
	# Cos de la garita (formigó) amb coberta de xapa rovellada que sobreïx.
	_w._mesh_box(Vector3(HUT_W, HUT_H, HUT_D), Vector3(hx, hy + HUT_H * 0.5, hz),
		wall, Vector3.ZERO, hut)
	_w._mesh_box(Vector3(HUT_W + 0.45, 0.16, HUT_D + 0.45),
		Vector3(hx, hy + HUT_H + 0.09, hz), roof, Vector3.ZERO, hut)
	_w._collision_box(Vector3(HUT_W + 0.1, HUT_H + 0.3, HUT_D + 0.1),
		Vector3(hx, hy + (HUT_H + 0.3) * 0.5, hz), root)
	# Finestreta fosca i porta (visuals, sense interacció) a la cara nord.
	var glass := HERO_MATERIALS.get_material("MAT_GlassDirty")
	if glass == null:
		glass = PBR_LIBRARY.make(&"concrete_dark")
	_w._mesh_box(Vector3(1.5, 0.85, 0.05), Vector3(hx, hy + 1.55, hz - HUT_D * 0.5 - 0.031),
		glass, Vector3.ZERO, hut)
	var steel := PBR_LIBRARY.make(&"steel")
	_w._mesh_box(Vector3(0.82, 1.95, 0.06), Vector3(hx - 0.95, hy + 0.98, hz - HUT_D * 0.5 - 0.035),
		steel, Vector3.ZERO, hut)
	# Rètol de servei de la garita, mirant cap al nord (a la carretera).
	_w._add_sign(HUT_SIGN, Vector3(hx, hy + HUT_H + 0.42, hz - HUT_D * 0.5 - 0.05),
		PI, 18, Color(0.9, 0.86, 0.74))


# ============================================================================
#  Barrera llevadissa
# ============================================================================

func _build_barrier(root: Node3D) -> void:
	var barrier := Node3D.new()
	barrier.name = "BarreraControl"
	root.add_child(barrier)
	var steel := PBR_LIBRARY.make(&"steel")
	var arm_mat := PBR_LIBRARY.make(&"paint_white")
	arm_mat.albedo_color = Color(0.74, 0.5, 0.13)
	# Pal fix de la barrera, a la vora nord de la calçada.
	_w._mesh_box(Vector3(0.28, 1.55, 0.28), Vector3(BARRIER_X, 0.78, BARRIER_Z0 - 0.15),
		steel, Vector3.ZERO, barrier)
	_barrier_pivot = Node3D.new()
	_barrier_pivot.name = "PivotBarrera"
	_barrier_pivot.position = Vector3(BARRIER_X, BARRIER_Y, BARRIER_Z0)
	barrier.add_child(_barrier_pivot)
	_w._mesh_box(Vector3(0.16, 0.18, BARRIER_LENGTH),
		Vector3(0.0, 0.0, BARRIER_LENGTH * 0.5), arm_mat, Vector3.ZERO, _barrier_pivot)
	# Contrapès i llum d'avís vermella.
	var iron := PBR_LIBRARY.make(&"rust")
	_w._mesh_box(Vector3(0.24, 0.28, 0.55), Vector3(0.0, 0.0, -0.3),
		iron, Vector3.ZERO, _barrier_pivot)
	var beacon := OmniLight3D.new()
	beacon.name = "LlumAvisBarrera"
	beacon.position = Vector3(BARRIER_X, 2.35, BARRIER_Z0)
	beacon.light_color = Color(1.0, 0.3, 0.16)
	beacon.light_energy = 0.8
	beacon.omni_range = 4.5
	beacon.shadow_enabled = false
	barrier.add_child(beacon)
	# Col·lisió de la barrera mentre és baixada.
	_barrier_body = StaticBody3D.new()
	_barrier_body.name = "ColisioBarrera"
	_barrier_body.position = Vector3(BARRIER_X, 1.0, ROAD_Z)
	root.add_child(_barrier_body)
	_w._add_collision(_barrier_body, Vector3(0.34, 1.5, BARRIER_LENGTH))


func _connect_unlock() -> void:
	var dm: Node = _w.get_node_or_null("/root/DialogueManager")
	if dm == null:
		return
	if bool(dm.get_flag(UNLOCK_FLAG, false)):
		_open_barrier(false)
		return
	if dm.has_signal("flag_changed") \
			and not dm.flag_changed.is_connected(_on_flag_changed):
		dm.flag_changed.connect(_on_flag_changed)


func _on_flag_changed(flag: String, value: Variant) -> void:
	if flag == UNLOCK_FLAG and bool(value):
		_open_barrier(true)


func _open_barrier(animated: bool) -> void:
	if _barrier_unlocked:
		return
	_barrier_unlocked = true
	if is_instance_valid(_barrier_body):
		_barrier_body.queue_free()
		_barrier_body = null
	if _barrier_pivot == null:
		return
	if animated and _barrier_pivot.is_inside_tree():
		var tween := _barrier_pivot.create_tween()
		tween.tween_property(_barrier_pivot, "rotation:x",
			BARRIER_OPEN_ANGLE, BARRIER_OPEN_TIME).set_trans(Tween.TRANS_SINE)
	else:
		_barrier_pivot.rotation.x = BARRIER_OPEN_ANGLE


# ============================================================================
#  Bassals i sortida automàtica
# ============================================================================

func _build_puddles(root: Node3D) -> void:
	for i in range(PUDDLES.size()):
		var spec: Array = PUDDLES[i]
		var x := float(spec[0])
		var z := float(spec[1])
		MudMarks.patch(root, "BassaCiutat%d" % i,
			Vector3(x, float(TERRAIN_SCRIPT.ground_y(x, z)) + 0.058 + 0.001 * float(i), z),
			Vector2(float(spec[2]), float(spec[3])), _rng.randf_range(0.0, TAU))


func _build_exit_trigger(root: Node3D) -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaCiutatCaos"
	trigger.scene_path = SceneTransitionsScript.scene_path("caos_arrabal")
	trigger.transition_title = TRIGGER_TITLE
	trigger.arrival_id = TRIGGER_ARRIVAL
	trigger.required_flag = &"caos_desbloquejat"
	trigger.size = TRIGGER_SIZE
	var y := float(TERRAIN_SCRIPT.ground_y(TRIGGER_X, ROAD_Z))
	trigger.position = Vector3(TRIGGER_X, y + TRIGGER_SIZE.y * 0.5, ROAD_Z)
	root.add_child(trigger)
