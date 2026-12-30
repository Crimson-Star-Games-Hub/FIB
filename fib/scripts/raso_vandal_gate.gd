extends RefCounted
## **Portal de ponent d'El Raso**: el camí de terra que surt del poble cap al
## Camp dels Vàndalos.
##
## Viu fora de `raso_world.gd` (que ja és enorme) i en reutilitza els
## constructors i els materials. El camí neix a la vora de l'esplanada
## industrial (z ≈ 67), passa al sud de les cases del barri sud i s'enfila cap
## a ponent fins a una porta discreta de pals amb calaveres, sense cap rètol
## que anunciï el campament. El camí no té torxes: només roderes, bassals i
## pedres el marquen. Igual que el portal de la Platja, no té porta
## accionable: `scene_exit_trigger.gd` detecta el pas del jugador i carrega
## `scenes/camp_vandals.tscn` (arribada `camp_vandals_from_raso`).

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const CAMP_ASSETS := preload("res://scripts/camp_assets.gd")
const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")

const PATH_POINTS := [
	Vector2(-11.0, 66.7), Vector2(-22.0, 67.2), Vector2(-34.0, 67.2),
	Vector2(-46.0, 66.6), Vector2(-58.0, 65.9), Vector2(-70.0, 65.1),
	Vector2(-82.4, 64.5),
]
const PATH_WIDTH := 4.4
const SHOULDER_WIDTH := 6.3
const PATH_TOP_OFFSET := 0.048
const SHOULDER_TOP_OFFSET := 0.030
const PATH_BOTTOM_OFFSET := -0.02
const RUT_TOP_OFFSET := 0.056
const RUT_LATERAL := 0.72
const RUT_WIDTH := 0.28
const PATH_STEP := 1.6

const GATE_X := -80.55
const GATE_Z := 64.5
## Separació dels dos pals de la porta respecte de l'eix del camí.
const GATE_POST_OFFSET := 3.25
const GATE_BEAM_Y := 3.32

const TRIGGER_X := -80.95
const TRIGGER_SIZE := Vector3(2.0, 4.0, 5.2)
const TRIGGER_TITLE := "CAMP DELS VÀNDALOS"
const ARRIVAL_ID := &"camp_vandals_from_raso"

const PUDDLES := [
	[-17.5, 66.5, 1.3, 0.62], [-29.0, 68.1, 1.0, 0.55], [-41.5, 65.7, 1.4, 0.66],
	[-55.0, 67.0, 1.1, 0.58], [-66.0, 63.9, 1.25, 0.6],
]

var _w
var _rng := RandomNumberGenerator.new()


func _init(world) -> void:
	_w = world
	_rng.seed = 20261223


func build() -> void:
	var root := Node3D.new()
	root.name = "PortalDelCampVandal"
	_w.add_child(root)
	_build_track(root)
	_build_portal(root)
	_build_puddles(root)
	_build_exit_trigger(root)


# ============================================================================
#  Camí de terra i vorals
# ============================================================================

func _dense_path() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in range(PATH_POINTS.size() - 1):
		var a: Vector2 = PATH_POINTS[i]
		var b: Vector2 = PATH_POINTS[i + 1]
		var steps := maxi(1, int(ceil(a.distance_to(b) / PATH_STEP)))
		for k in range(steps):
			var t := float(k) / float(steps)
			out.append(a.lerp(b, t))
	out.append(PATH_POINTS[PATH_POINTS.size() - 1])
	return out


func _build_track(root: Node3D) -> void:
	var track := Node3D.new()
	track.name = "CamiDeTerra"
	root.add_child(track)
	var pts := _dense_path()
	_add_ribbon(track, "VoralsDeGrava", pts, SHOULDER_WIDTH, SHOULDER_TOP_OFFSET,
		PBR_LIBRARY.make(&"forest_gravel"), true)
	_add_ribbon(track, "TerraDelCami", pts, PATH_WIDTH, PATH_TOP_OFFSET,
		PBR_LIBRARY.make(&"camp_path"), true)
	_add_ruts(track, pts)
	# Pedres i fang de la vora del camí.
	for i in range(pts.size()):
		if i % 5 != 2:
			continue
		var p: Vector2 = pts[i]
		var dir := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var side := Vector2(-dir.y, dir.x) * (1.0 if (i / 5) % 2 == 0 else -1.0)
		var q := p + side * _rng.randf_range(2.1, 2.7)
		var size := Vector3(_rng.randf_range(0.28, 0.62), _rng.randf_range(0.14, 0.26),
			_rng.randf_range(0.26, 0.55))
		_w._mesh_box(size, Vector3(q.x, TERRAIN_SCRIPT.ground_y(q.x, q.y) + size.y * 0.34, q.y),
			PBR_LIBRARY.make(&"concrete_dark"), Vector3(_rng.randf_range(-0.2, 0.2),
			_rng.randf_range(0.0, TAU), _rng.randf_range(-0.2, 0.2)), track)


func _add_ribbon(parent: Node3D, node_name: String, pts: Array[Vector2], width: float,
		top_offset: float, mat: Material, with_sides: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := width * 0.5
	var left_pts: Array[Vector3] = []
	var right_pts: Array[Vector3] = []
	for i in range(pts.size()):
		var p: Vector2 = pts[i]
		var dir := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var perp := Vector2(-dir.y, dir.x)
		var l := p + perp * half
		var r := p - perp * half
		left_pts.append(Vector3(l.x, TERRAIN_SCRIPT.ground_y(l.x, l.y) + top_offset, l.y))
		right_pts.append(Vector3(r.x, TERRAIN_SCRIPT.ground_y(r.x, r.y) + top_offset, r.y))
	for i in range(pts.size() - 1):
		var a0 := left_pts[i]
		var a1 := right_pts[i]
		var b0 := left_pts[i + 1]
		var b1 := right_pts[i + 1]
		# Cara superior: el sentit de gir ha de mirar amunt (les cintes es
		# construeixen de sud a nord-oest, amb els costats invertits).
		for tri in [[a0, b1, b0], [a0, a1, b1]]:
			_ribbon_tri(st, tri[0], tri[1], tri[2])
		if with_sides:
			var drop := Vector3(0.0, top_offset - PATH_BOTTOM_OFFSET, 0.0)
			# Les normals ja van posades: recalcular-les barrejaria dalt i costats.
			for tri in [[a0, b0 - drop, b0], [a0, a0 - drop, b0 - drop],
					[a1, b1 - drop, b1], [a1, a1 - drop, b1 - drop]]:
				_side_tri(st, tri[0], tri[1], tri[2])
	st.generate_tangents()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


## Dues roderes de fang paral·leles que marquen el camí de terra des del poble.
func _add_ruts(parent: Node3D, pts: Array[Vector2]) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half_w := RUT_WIDTH * 0.5
	for side: float in [-1.0, 1.0]:
		var left_pts: Array[Vector3] = []
		var right_pts: Array[Vector3] = []
		for i in range(pts.size()):
			var p: Vector2 = pts[i]
			var dir := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var perp := Vector2(-dir.y, dir.x) * side
			var c := p + perp * RUT_LATERAL
			var l := c + perp * half_w
			var r := c - perp * half_w
			left_pts.append(Vector3(l.x, TERRAIN_SCRIPT.ground_y(l.x, l.y) + RUT_TOP_OFFSET, l.y))
			right_pts.append(Vector3(r.x, TERRAIN_SCRIPT.ground_y(r.x, r.y) + RUT_TOP_OFFSET, r.y))
		for i in range(pts.size() - 1):
			var a0 := left_pts[i]
			var a1 := right_pts[i]
			var b0 := left_pts[i + 1]
			var b1 := right_pts[i + 1]
			for tri in [[a0, b1, b0], [a0, a1, b1]]:
				_ribbon_tri(st, tri[0], tri[1], tri[2])
	st.generate_tangents()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "RoderesDelCami"
	mi.mesh = mesh
	mi.material_override = PBR_LIBRARY.make(&"camp_mud")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _ribbon_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	for p in [a, b, c]:
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(p.x, p.z) * 0.25)
		st.add_vertex(p)


func _side_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	var n := (c - a).cross(b - a).normalized()
	for p in [a, b, c]:
		st.set_normal(n)
		st.set_uv(Vector2(p.x + p.z, p.y) * 0.3)
		st.add_vertex(p)


# ============================================================================
#  Porta de ponent
# ============================================================================

func _build_portal(root: Node3D) -> void:
	var gate := Node3D.new()
	gate.name = "Porta"
	root.add_child(gate)
	var wood_dark := PBR_LIBRARY.make(&"wood")
	wood_dark.albedo_color = PBR_LIBRARY.tint_for(&"wood", Color(0.16, 0.10, 0.06))
	# Parell de pals grossos de palissada flanquejant el camí (nord i sud).
	for sz: float in [-1.0, 1.0]:
		var pz: float = GATE_Z + sz * GATE_POST_OFFSET
		var gy: float = TERRAIN_SCRIPT.ground_y(GATE_X, pz)
		CAMP_ASSETS.spawn(gate, "palisade_post", Vector3(GATE_X, gy - 0.03, pz),
			0.0 if sz > 0.0 else 180.0, 1.06, false, "PalPortaCamp")
		_add_post_collider(gate, Vector3(GATE_X, gy, pz), 0.56, 3.3)
		# Espiral de filferro als peus del pal, fora del camí.
		CAMP_ASSETS.spawn(gate, "barbed_coil", Vector3(GATE_X - 0.35, gy + 0.02, pz + sz * 0.95),
			90.0, 0.85, false, "EspiralPortaCamp")
	# Biga travessera nua (eix Z), sense tauler ni cap rètol que delati el
	# campament: només pals, filferro, biga i un fanal tèbiu.
	var gz: float = TERRAIN_SCRIPT.ground_y(GATE_X, GATE_Z)
	_w._mesh_box(Vector3(0.30, 0.28, GATE_POST_OFFSET * 2.0 + 0.9),
		Vector3(GATE_X, gz + GATE_BEAM_Y, GATE_Z), wood_dark, Vector3.ZERO, gate)
	# Fanal de ferro xic penjat de la biga: una gàbia fosca amb una metxa
	# càlida menuda, per marcar el pas entre els arbres sense cridar l'atenció.
	var lx := GATE_X + 0.26
	var ly := gz + 2.86
	var lz := GATE_Z + 1.9
	var iron: Material = _w._mat("dark")
	_w._mesh_box(Vector3(0.022, 0.34, 0.022), Vector3(lx, gz + 3.12, lz), iron, Vector3.ZERO, gate)
	_w._mesh_box(Vector3(0.18, 0.03, 0.03), Vector3(lx - 0.07, gz + 3.27, lz), iron, Vector3.ZERO, gate)
	_w._mesh_box(Vector3(0.2, 0.04, 0.2), Vector3(lx, ly + 0.12, lz), iron, Vector3.ZERO, gate)
	_w._mesh_box(Vector3(0.2, 0.04, 0.2), Vector3(lx, ly - 0.12, lz), iron, Vector3.ZERO, gate)
	for dx in [-0.085, 0.085]:
		for dz in [-0.085, 0.085]:
			_w._mesh_box(Vector3(0.022, 0.22, 0.022), Vector3(lx + dx, ly, lz + dz), iron, Vector3.ZERO, gate)
	_w._mesh_box(Vector3(0.085, 0.13, 0.085), Vector3(lx, ly, lz), _w._mat("emissive"), Vector3.ZERO, gate)
	_w._mesh_box(Vector3(0.24, 0.025, 0.05), Vector3(lx, ly + 0.165, lz), iron, Vector3.ZERO, gate)
	var lamp := OmniLight3D.new()
	lamp.name = "LlumPortaCamp"
	lamp.position = Vector3(lx + 0.25, ly, lz)
	lamp.light_color = Color(1.0, 0.68, 0.38)
	lamp.light_energy = 1.65
	lamp.omni_range = 8.5
	gate.add_child(lamp)
	# Calaveres presidint la porta, fora del pas.
	for sz: float in [-1.0, 1.0]:
		var pz: float = GATE_Z + sz * (GATE_POST_OFFSET + 0.95)
		var gy: float = TERRAIN_SCRIPT.ground_y(GATE_X - 0.3, pz)
		CAMP_ASSETS.spawn(gate, "skull_pike", Vector3(GATE_X - 0.3, gy, pz),
			-25.0 if sz < 0.0 else 25.0, 0.9, false, "EstacaPortaCamp")


func _add_post_collider(parent: Node3D, pos: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.name = "ColisioPalPorta"
	body.position = pos + Vector3(0.0, height * 0.5, 0.0)
	parent.add_child(body)
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	shape.shape = cyl
	body.add_child(shape)


# ============================================================================
#  Bassals i sortida automàtica
# ============================================================================

func _build_puddles(root: Node3D) -> void:
	var mud: Material = PBR_LIBRARY.make(&"camp_mud")
	for i in range(PUDDLES.size()):
		var spec: Array = PUDDLES[i]
		var x := float(spec[0])
		var z := float(spec[1])
		var mi := MeshInstance3D.new()
		mi.name = "BassaFang%d" % i
		mi.mesh = MeshFactory.cylinder(1.0, 0.012, 14)
		mi.material_override = mud
		mi.position = Vector3(x, TERRAIN_SCRIPT.ground_y(x, z) + 0.060 + 0.001 * float(i), z)
		mi.scale = Vector3(float(spec[2]), 1.0, float(spec[3]))
		mi.rotation.y = _rng.randf_range(0.0, TAU)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		root.add_child(mi)


func _build_exit_trigger(root: Node3D) -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaCampVandals"
	trigger.scene_path = SceneTransitionsScript.scene_path("camp_vandals")
	trigger.transition_title = TRIGGER_TITLE
	trigger.arrival_id = ARRIVAL_ID
	trigger.size = TRIGGER_SIZE
	var gy: float = TERRAIN_SCRIPT.ground_y(GATE_X, GATE_Z)
	trigger.position = Vector3(TRIGGER_X, gy + TRIGGER_SIZE.y * 0.5, GATE_Z)
	root.add_child(trigger)
