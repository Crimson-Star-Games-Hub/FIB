extends Node3D
## **Platja del Naufragi**: la cala on va encallar el CSCL Europa, el vaixell
## mercant de la Companyia Trans-Iberiana on viatjava el protagonista.
##
## L'escena inclou el **camí d'aproximació** des d'El Raso (un corriol entre
## penya-segats que baixa fins a la sorra) i la cala amb el buc encallat, el far
## Brutalista, la caseta de la Confraria, l'embarcador de formigó i el
## campament dels saquejadors. Els assets són models GLB fets a Blender i es
## munten amb `MansionAssets.spawn_platja` des de `platja_shell.gd`,
## `naufragi_builder.gd` i `platja_dresser.gd`.

const PlatjaBuilderScript := preload("res://scripts/platja_builder.gd")
const NaufragiBuilderScript := preload("res://scripts/naufragi_builder.gd")
const PlatjaDresserScript := preload("res://scripts/platja_dresser.gd")
const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const PlatjaCliffsScript := preload("res://scripts/platja_cliffs.gd")
const PlatjaShellScript := preload("res://scripts/platja_shell.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

# --- Límits del món ---------------------------------------------------------
const GROUND_HALF_X := 58.0
const GROUND_Z0 := -14.0
const GROUND_Z1 := 82.0

# --- Camí d'aproximació -----------------------------------------------------
const PATH_WIDTH := 7.0
const PATH_HALF_WIDTH := 3.5
## Amplada de l'espatlla de sorra a cada costat fins al peu del penya-segat
## (coincideix amb `PATH_WALL_MARGIN` de `platja_cliffs.gd`).
const PATH_SHOULDER_WIDTH := 1.0
const PATH_POINTS := [
	Vector3(0.0, 3.6, 78.0),
	Vector3(1.04, 3.3, 72.4),
	Vector3(3.59, 3.0, 66.8),
	Vector3(6.77, 2.7, 61.2),
	Vector3(9.25, 2.4, 55.6),
	Vector3(10.0, 2.1, 50.0),
	Vector3(8.65, 1.8, 44.4),
	Vector3(5.63, 1.5, 38.8),
	Vector3(2.01, 1.2, 33.2),
	Vector3(-0.89, 0.9, 27.6),
	Vector3(-2.0, 0.6, 22.0),
	Vector3(-2.0, 0.4, 16.0),
	Vector3(-2.0, 0.1, 10.0),
]
const EXIT_TRIGGER_POSITION := Vector3(0.0, 5.4, 77.2)
const EXIT_TRIGGER_SIZE := Vector3(9.0, 5.0, 2.0)

# --- Vaixell i cala ---------------------------------------------------------
const WRECK_ORIGIN := Vector3(16.0, 0.0, -14.0)
const WRECK_YAW := 0.15
const WRECK_ROLL := 0.09
const LIGHTHOUSE_POS := Vector3(-38.0, 0.10, -28.0)
const SEA_SURFACE_Y := -0.32
const BACK_WALL_Z := 83.0
const SEA_SIZE := Vector2(600.0, 320.0)
const SEA_CENTER_Z := -170.0
const SEA_SUBDIV := Vector2i(128, 72)

var _b
var _shell
var _sea_mat: ShaderMaterial


func _ready() -> void:
	_b = PlatjaBuilderScript.new(self)
	_shell = PlatjaShellScript.new(_b)
	_sea_mat = _b.mat("sea") as ShaderMaterial
	_build_ground()
	_build_sea()
	_build_path()
	_build_exit()
	_build_cliffs()
	_build_wreck()
	_build_lighthouse()
	_build_infrastructure()
	_build_dresser()
	_build_lights()
	StaticBatcherScript.bake_deferred(self)


func _process(_delta: float) -> void:
	_b.process_flicker()


# ============================================================================
#  Terra i aigua
# ============================================================================

func _build_ground() -> void:
	var ground := Node3D.new()
	ground.name = "Terra"
	add_child(ground)
	# Sorra seca de la cala i del camí.
	_b.solid_box(Vector3(GROUND_HALF_X * 2.0, 0.4, GROUND_Z1 - GROUND_Z0),
		Vector3(0.0, -0.2, (GROUND_Z1 + GROUND_Z0) * 0.5), _b.mat("sand"),
		Vector3.ZERO, ground)
	# Rampa de sorra humida que baixa cap a l'aigua.
	var ramp_len := 10.0
	var ramp_drop := 0.9
	var pitch := atan2(ramp_drop, ramp_len)
	_b.solid_box(Vector3(GROUND_HALF_X * 2.0, 0.4, sqrt(ramp_len * ramp_len + ramp_drop * ramp_drop)),
		Vector3(0.0, -ramp_drop * 0.5, GROUND_Z0 - ramp_len * 0.5),
		_b.mat("sand_wet"), Vector3(-pitch, 0.0, 0.0), ground)
	# Fons marí.
	_b.solid_box(Vector3(600.0, 0.4, 320.0),
		Vector3(0.0, -1.3, SEA_CENTER_Z), _b.mat("sand_dark"), Vector3.ZERO, ground)


func _build_sea() -> void:
	var sea := Node3D.new()
	sea.name = "Mar"
	add_child(sea)
	# Superfície d'aigua amb shader d'onades, fresnel i escuma.
	var plane := PlaneMesh.new()
	plane.size = SEA_SIZE
	plane.subdivide_width = SEA_SUBDIV.x
	plane.subdivide_depth = SEA_SUBDIV.y
	var mi := MeshInstance3D.new()
	mi.name = "SuperficieMar"
	mi.mesh = plane
	mi.material_override = _sea_mat
	mi.add_to_group(&"horizon_haze")
	mi.position = Vector3(0.0, SEA_SURFACE_Y, SEA_CENTER_Z)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sea.add_child(mi)


# ============================================================================
#  Camí d'aproximació entre penyasegats
# ============================================================================

func _build_path() -> void:
	var path := Node3D.new()
	path.name = "CamiDeLaCosta"
	add_child(path)
	var causeway_half := PATH_HALF_WIDTH + PATH_SHOULDER_WIDTH
	# Col·lisions del camí (una caixa inclinada per tram, sense malla visible).
	for i in range(PATH_POINTS.size() - 1):
		var a: Vector3 = PATH_POINTS[i]
		var c: Vector3 = PATH_POINTS[i + 1]
		var d := c - a
		var length := d.length()
		if length < 0.1:
			continue
		var yaw := atan2(d.x, d.z)
		var pitch := -asin(clampf(d.y / length, -1.0, 1.0))
		var body := StaticBody3D.new()
		body.name = "ColisioCami%d" % (i + 1)
		body.position = (a + c) * 0.5 - Vector3(0.0, 0.175, 0.0)
		body.rotation = Vector3(pitch, yaw, 0.0)
		path.add_child(body)
		_b.add_collision(body, Vector3(causeway_half * 2.0, 0.35, length + 1.4))
	# Cinta contínua de sorra (espatlles i laterals del terraplè) i de grava.
	_build_path_ribbon(path, "TerraplèDelCami", PATH_POINTS, causeway_half,
		0.0, _b.mat("sand_dark"), true)
	_build_path_ribbon(path, "GravaDelCami", PATH_POINTS, PATH_HALF_WIDTH,
		0.02, _b.mat("gravel"), false)


## Cinta contínua que segueix `pts` amb amplada constant. `with_sides` afegeix
## els laterals verticals fins al terra perquè el camí elevat no quedi buit.
func _build_path_ribbon(parent: Node3D, node_name: String, pts: Array,
		half_width: float, y_offset: float, base_mat: Material,
		with_sides: bool) -> MeshInstance3D:
	if pts.size() < 2:
		return null
	var mat := base_mat.duplicate() as StandardMaterial3D
	if mat != null:
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	else:
		mat = base_mat
	var n := pts.size()
	var tangents: Array[Vector3] = []
	var rights: Array[Vector3] = []
	for i in range(n):
		var t: Vector3
		if i == 0:
			t = (pts[1] as Vector3) - (pts[0] as Vector3)
		elif i == n - 1:
			t = (pts[n - 1] as Vector3) - (pts[n - 2] as Vector3)
		else:
			t = (pts[i + 1] as Vector3) - (pts[i - 1] as Vector3)
		t.y = 0.0
		if t.length_squared() < 0.0001:
			t = Vector3(0.0, 0.0, -1.0)
		t = t.normalized()
		tangents.append(t)
		rights.append(Vector3(t.z, 0.0, -t.x))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dist := 0.0
	for i in range(n - 1):
		var p0: Vector3 = pts[i]
		var p1: Vector3 = pts[i + 1]
		var r0: Vector3 = rights[i]
		var r1: Vector3 = rights[i + 1]
		var up0 := Vector3(0.0, y_offset, 0.0)
		var up1 := Vector3(0.0, y_offset, 0.0)
		var l0 := p0 - r0 * half_width + up0
		var rr0 := p0 + r0 * half_width + up0
		var l1 := p1 - r1 * half_width + up1
		var rr1 := p1 + r1 * half_width + up1
		var seg_len := p0.distance_to(p1)
		var v0 := dist / 2.2
		var v1 := (dist + seg_len) / 2.2
		_append_quad(st, l0, rr0, rr1, l1, Vector3.UP,
			Vector2(0.0, v0), Vector2(1.0, v0), Vector2(1.0, v1), Vector2(0.0, v1))
		if with_sides:
			var bottom := -0.06
			var bl0 := Vector3(l0.x, bottom, l0.z)
			var bl1 := Vector3(l1.x, bottom, l1.z)
			var br0 := Vector3(rr0.x, bottom, rr0.z)
			var br1 := Vector3(rr1.x, bottom, rr1.z)
			_append_quad(st, l0, l1, bl1, bl0, -r0,
				Vector2(0.0, v0), Vector2(0.0, v1), Vector2(0.3, v1), Vector2(0.3, v0))
			_append_quad(st, rr0, br0, br1, rr1, r0,
				Vector2(0.7, v0), Vector2(1.0, v0), Vector2(1.0, v1), Vector2(0.7, v1))
		dist += seg_len
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = st.commit()
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _append_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3,
		normal: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, ud: Vector2) -> void:
	for v in [[a, ua], [b, ub], [c, uc], [a, ua], [c, uc], [d, ud]]:
		st.set_normal(normal)
		st.set_uv(v[1])
		st.add_vertex(v[0])


# ============================================================================
#  Penya-segats, promontori del far i tancament del món
# ============================================================================

func _build_cliffs() -> void:
	PlatjaCliffsScript.new(_b).build(self, PATH_POINTS, PATH_HALF_WIDTH,
		LIGHTHOUSE_POS, BACK_WALL_Z)


# ============================================================================
#  El buc encallat
# ============================================================================

func _build_wreck() -> void:
	var wreck := Node3D.new()
	wreck.name = "Naufragi"
	add_child(wreck)
	var builder = NaufragiBuilderScript.new(_b)
	builder.build(wreck, WRECK_ORIGIN, WRECK_YAW, WRECK_ROLL)
	# Solc d'arrossegament a la sorra humida, a banda i banda del casc.
	for side in [-1.0, 1.0]:
		var dir := Vector3(sin(WRECK_YAW), 0.0, cos(WRECK_YAW))
		var right := Vector3(cos(WRECK_YAW), 0.0, -sin(WRECK_YAW))
		var center: Vector3 = WRECK_ORIGIN + dir * -6.0 + right * side * 6.4
		_b.mesh_box(Vector3(3.4, 0.03, 34.0), Vector3(center.x, 0.02, center.z),
			_b.mat("sand_dark"), Vector3(0.0, WRECK_YAW, 0.0), wreck)


# ============================================================================
#  Far i obra civil Brutalista (delegats a PlatjaShell)
# ============================================================================

func _build_lighthouse() -> void:
	_shell.build_lighthouse(self, LIGHTHOUSE_POS)


func _build_infrastructure() -> void:
	_shell.build_infrastructure(self, PATH_POINTS, PATH_HALF_WIDTH)


# ============================================================================
#  Sortida automàtica cap a El Raso
# ============================================================================

func _build_exit() -> void:
	var trigger = EXIT_TRIGGER_SCRIPT.new()
	trigger.name = "SortidaElRaso"
	trigger.scene_path = SceneTransitionsScript.scene_path("raso")
	trigger.transition_title = "EL RASO"
	trigger.arrival_id = &"raso_from_platja_naufragi"
	trigger.size = EXIT_TRIGGER_SIZE
	trigger.position = EXIT_TRIGGER_POSITION
	add_child(trigger)
	# El fons del congost el tanca `PlatjaCliffs` amb rocs escanejats.


# ============================================================================
#  Decoració i llums
# ============================================================================

func _build_dresser() -> void:
	var dresser = PlatjaDresserScript.new(_b)
	dresser.dress(self)


func _build_lights() -> void:
	# Llum freda que arriba del mar i omple la cala.
	_b.add_light(Vector3(0.0, 12.0, -34.0), Color(0.42, 0.56, 0.72), 0.8, 48.0,
		self, false)
	# Llums de rebot del congost: la posta de sol no hi arriba i el camí
	# quedaria massa fosc.
	for spec in [
		[Vector3(0.0, 4.8, 70.0), 0.9],
		[Vector3(8.0, 4.2, 48.0), 0.9],
		[Vector3(4.0, 3.0, 28.0), 0.8],
	]:
		_b.add_light(spec[0], Color(1.0, 0.72, 0.48), float(spec[1]), 14.0,
			self, false)
	# Càlida del camí, perquè no quedi cec de nit.
	_b.add_light(Vector3(2.0, 5.6, 70.0), Color(1.0, 0.70, 0.40), 1.0, 14.0,
		self, true)
