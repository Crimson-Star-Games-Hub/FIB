extends RefCounted
## **Perímetre d'El Raso**: suavitza el límit de l'escena exterior amb:
##
##   1. **Faldó de terra**: una superfície gran de terra de bosc que continua
##      el sòl més enllà dels límits i s'endinsa en la boira.
##   2. **Boira del perímetre**: quatre pantalles translúcides amb un degradat
##      vertical (dens a baix, transparent a dalt) que tanquen l'horitzó amb una
##      calitja càlida en lloc d'una aresta dura.
##   3. **Bosc i carretera** (`raso_forest.gd`): un bosc dens d'arbres
##      realistes envolta tot el poble, amb una carretera asfaltada contínua
##      que ve de la boira del nord, travessa el bosc per l'oest fins a
##      l'Hospital General i acaba a la rotonda del porxo d'Urgències.
##
## El camí cap a la Platja del Naufragi el construeix `raso_beach_gate.gd`
## com una cinta contínua fins a la boira; aquí només en queda la coordenada
## de referència que comparteix amb el bosc.

const RASO_FOREST := preload("res://scripts/raso_forest.gd")
const RASO_TERRAIN := preload("res://scripts/raso_terrain.gd")

# --- Faldó de terra -----------------------------------------------------------
const SKIRT_HALF_X := 190.0
const SKIRT_HALF_Z := 240.0
## La malla de terreny arriba fins a X ±96 i Z ±120; el faldó només cobreix
## la corona exterior perquè no se superposi amb el terreny jugable.
const TERRAIN_HALF_X := 96.0
const TERRAIN_HALF_Z := 120.0
## Cota del faldó, gairebé enrasada amb el terreny de bosc (sense graó).
const SKIRT_TOP_Y := -0.01

# --- Boira del perímetre ------------------------------------------------------
const FOG_X := 160.0
const FOG_Z0 := -195.0
const FOG_Z1 := 210.0
const FOG_HEIGHT := 46.0
## Color de la calitja, a mig camí entre la boira de l'ambient i l'horitzó
## càlid de la posta de sol.
const FOG_COLOR := Color(0.60, 0.44, 0.33)

# --- Camí de la Platja del Naufragi (`raso_beach_gate.gd`) -------------------
## Eix del camí de grava, compartit amb `raso_forest.gd` per obrir-hi el
## passadís del bosc fins a la boira.
const GATE_X := 80.0
const GATE_Z := -31.0

var _w


func _init(world) -> void:
	_w = world


func build() -> void:
	var root := Node3D.new()
	root.name = "Perimetre"
	_w.add_child(root)
	_build_skirt(root)
	_build_fog(root)
	# Bosc perimetral dens, terra de bosc i carretera que el travessa.
	RASO_FOREST.new(_w).build(root)


# ============================================================================
#  Faldó de terra
# ============================================================================

## Quatre franges planes al voltant de la malla de terreny, amb el mateix
## material i el color de vèrtex del bosc: la vora no es veu.
func _build_skirt(parent: Node3D) -> void:
	var mat := RASO_TERRAIN.material()
	var hx := TERRAIN_HALF_X
	var hz := TERRAIN_HALF_Z
	var strips := [
		Rect2(-SKIRT_HALF_X, -SKIRT_HALF_Z, SKIRT_HALF_X - hx, SKIRT_HALF_Z * 2.0),
		Rect2(hx, -SKIRT_HALF_Z, SKIRT_HALF_X - hx, SKIRT_HALF_Z * 2.0),
		Rect2(-hx, -SKIRT_HALF_Z, hx * 2.0, SKIRT_HALF_Z - hz),
		Rect2(-hx, hz, hx * 2.0, SKIRT_HALF_Z - hz),
	]
	for i in range(strips.size()):
		var a: Vector2 = strips[i].position
		var b: Vector2 = strips[i].end
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
			Vector3(a.x, SKIRT_TOP_Y, a.y), Vector3(b.x, SKIRT_TOP_Y, a.y),
			Vector3(b.x, SKIRT_TOP_Y, b.y), Vector3(a.x, SKIRT_TOP_Y, b.y)])
		arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array(
			[Vector3.UP, Vector3.UP, Vector3.UP, Vector3.UP])
		arrays[Mesh.ARRAY_COLOR] = PackedColorArray(
			[Color.BLACK, Color.BLACK, Color.BLACK, Color.BLACK])
		arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
		GroundMesh.add_mesh(parent, "FaldoDeTerra" if i == 0 else "FaldoDeTerra%d" % i,
			arrays, mat)


# ============================================================================
#  Boira del perímetre
# ============================================================================

func _build_fog(parent: Node3D) -> void:
	var mat := _fog_material()
	# Nord (normal +Z, mira cap al poble).
	_fog_wall(parent, Vector3(0.0, FOG_HEIGHT * 0.5, FOG_Z0),
		Vector2(400.0, FOG_HEIGHT), 0.0, mat)
	# Sud (normal -Z).
	_fog_wall(parent, Vector3(0.0, FOG_HEIGHT * 0.5, FOG_Z1),
		Vector2(400.0, FOG_HEIGHT), 180.0, mat)
	# Est (normal -X) i oest (normal +X).
	_fog_wall(parent, Vector3(FOG_X, FOG_HEIGHT * 0.5, 5.0),
		Vector2(480.0, FOG_HEIGHT), -90.0, mat)
	_fog_wall(parent, Vector3(-FOG_X, FOG_HEIGHT * 0.5, 5.0),
		Vector2(480.0, FOG_HEIGHT), 90.0, mat)


## Paret de boira: una pantalla vertical amb degradat que és dens a baix (arran
## d'horitzó) i es desfà cap amunt, sense ombra ni col·lisió.
func _fog_wall(parent: Node3D, pos: Vector3, size: Vector2, yaw_deg: float,
		mat: Material) -> void:
	var mi := MeshInstance3D.new()
	mi.name = "BoiraPerimetre"
	var plane := PlaneMesh.new()
	plane.size = size
	plane.orientation = PlaneMesh.FACE_Z
	mi.mesh = plane
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = Vector3(0.0, yaw_deg, 0.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.add_to_group(&"horizon_haze")
	parent.add_child(mi)


## Material translúcid i sense il·luminar per a la boira: el color és exactament
## el de la calitja (no el toca la llum del sol) i l'alfa segueix el degradat.
func _fog_material() -> StandardMaterial3D:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 0.85, 1.0])
	gradient.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(1.0, 1.0, 1.0, 0.22),
		Color(1.0, 1.0, 1.0, 0.72),
		Color(1.0, 1.0, 1.0, 0.95),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.width = 64
	tex.height = 256
	# El degradat va de l'offset 0 (dalt, v=0, transparent) a l'offset 1
	# (baix, v=1, opac): així la calitja és densa arran d'horitzó i es desfà
	# cap amunt, com la boira real.
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = tex
	mat.albedo_color = FOG_COLOR
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	return mat

