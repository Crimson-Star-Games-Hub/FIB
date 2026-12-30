extends RefCounted
## **Camí de llevant de El Raso** cap a la Platja del Naufragi.
##
## Viu fora de `raso_world.gd` perquè aquest ja supera de molt el límit de
## mida recomanat al projecte. El mòdul rep el món i en reutilitza els
## constructors (`_mesh_box`, `_mesh_cylinder`, `_add_collision`) per no
## duplicar primitives ni materials.
##
## El camí és una **cinta contínua de grava** que surt de la plaça i
## s'endinsa al bosc fins a la boira, sense cap marc, porta, cresta ni placa
## de sorra: així sembla que segueixi cap a la costa. **No hi ha porta ni
## acció**: `scene_exit_trigger.gd` detecta el pas del jugador pel tram del
## bosc i carrega la platja automàticament. El cartell de fusta «PLAYA DEL
## CAMPO» indica el camí.

const EXIT_TRIGGER_SCRIPT := preload("res://scripts/scene_exit_trigger.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")

# Cartell de fusta «PLAYA DEL CAMPO». El text s'ajusta a l'amplada útil del
# tauler amb `fit_text_pixel_size()`: abans anava amb una mida fixa i sortia
# del cartell.
const SIGN_TEXT := "PLAYA DEL CAMPO"
const SIGN_FONT_SIZE := 32
const SIGN_BOARD_SIZE := Vector3(3.2, 0.9, 0.12)
const SIGN_BOARD_CENTER_Y := 1.85
const SIGN_TEXT_MARGIN := 0.28
## Amplada mitjana d'un caràcter respecte de la mida de font.
const SIGN_CHAR_RATIO := 0.62
## Sostre de mida del text perquè no quedi desproporcionat al tauler.
const SIGN_MAX_PIXEL_SIZE := 0.0085
const SIGN_POST_SEPARATION := 1.25
const SIGN_PLANK_COUNT := 4
const SIGN_PLANK_GAP := 0.015

## Camí de vianants de grava des de la vora est de la plaça fins a la boira.
const PATH_START_X := 34.0
## El camí continua bosc endins fins a la pantalla de boira (X 160) perquè es
## vegi que segueix cap a la platja molt després del punt de transició, i fa un
## revolt (`RasoExits.beach_z`) perquè els arbres en tapin el final.
const PATH_END_X := 159.0
## Tram amb col·lisió jugable (arriba fins a la paret invisible de X 82).
const PATH_WALKABLE_END_X := 84.0
const PATH_Z := RasoExits.BEACH_Z
const PATH_WIDTH := 7.0
const PATH_SHOULDER_WIDTH := 9.4
## Cotes de la cara superior respecte del terra (grava i vorals), i fons de
## les cintes per sota del terreny perquè no quedin flotants.
const PATH_TOP_OFFSET := 0.048
const PATH_SHOULDER_TOP_OFFSET := 0.030
const PATH_BOTTOM_OFFSET := -0.02
const PATH_COLLISION_HEIGHT := 0.05
const PATH_STEP := 1.6
## Ondulació de les vores (la semiamplada oscil·la ±1,5 vegades el valor).
const PATH_WOBBLE := 0.34
const PATH_SHOULDER_WOBBLE := 0.38
## Sortida automàtica dins el límit invisible (X 82) i prou ampla per atrapar
## tota l'amplada del camí i els vorals.
const TRIGGER_X := 81.0
const TRIGGER_SIZE := Vector3(2.4, 4.0, 12.0)

var _w


func _init(world) -> void:
	_w = world


func build() -> void:
	var root := Node3D.new()
	# Es manté el nom històric del node perquè el mapa i les proves hi apunten.
	root.name = "PortalDeLaPlatja"
	_w.add_child(root)
	_build_track(root)
	# Sortida automàtica: caminar pel camí, bosc endins, carrega la platja.
	var exit_trigger = EXIT_TRIGGER_SCRIPT.new()
	exit_trigger.name = "SortidaPlatjaNaufragi"
	exit_trigger.scene_path = SceneTransitionsScript.scene_path("platja_naufragi")
	exit_trigger.transition_title = "PLATJA DEL NAUFRAGI"
	exit_trigger.arrival_id = &"platja_naufragi_from_raso"
	exit_trigger.size = TRIGGER_SIZE
	exit_trigger.position = Vector3(TRIGGER_X, 2.0, PATH_Z)
	root.add_child(exit_trigger)
	# Cartell de fusta amb el nom real de la platja.
	_build_wood_sign(root)


## Cinta contínua de grava i vorals, amb les vores ondulades perquè el camí no
## sembli una caixa recta i s'integri amb la sorra i el bosc. Substitueix
## l'asfalt i les voreres: és l'accés a peu a la Platja del Naufragi, no una
## via per a cotxes.
func _build_track(root: Node3D) -> void:
	var track := Node3D.new()
	track.name = "CamiDeGrava"
	root.add_child(track)
	_add_ribbon(track, "VoralsDeGrava", PATH_SHOULDER_WIDTH,
		PATH_SHOULDER_TOP_OFFSET, PATH_SHOULDER_WOBBLE, 0.17, 0.41, 0.8,
		PBR_LIBRARY.make(&"forest_gravel"))
	_add_ribbon(track, "TerraDelCami", PATH_WIDTH, PATH_TOP_OFFSET,
		PATH_WOBBLE, 0.23, 0.61, 1.9, PBR_LIBRARY.make(&"camp_path"))
	# Col·lisió plana del tram trepitjable, enrasada amb la cara de la grava.
	var body := StaticBody3D.new()
	body.name = "ColisioCami"
	body.position = Vector3(
		(PATH_START_X + PATH_WALKABLE_END_X) * 0.5,
		PATH_TOP_OFFSET - PATH_COLLISION_HEIGHT * 0.5, PATH_Z)
	root.add_child(body)
	_w._add_collision(body, Vector3(PATH_WALKABLE_END_X - PATH_START_X,
		PATH_COLLISION_HEIGHT, PATH_WIDTH - 0.6))


## Construeix una cinta horitzontal de vores ondulades entre `PATH_START_X` i
## `PATH_END_X`, amb els laterals tancats fins sota el terreny. El relleu surt
## de `TERRAIN_SCRIPT.ground_y()` perquè el camí segueixi el terra sense
## graons fins i tot quan entra al faldó de bosc.
func _add_ribbon(parent: Node3D, node_name: String, width: float, top_offset: float,
		wobble: float, freq_a: float, freq_b: float, phase: float, mat: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := maxi(1, int(ceil((PATH_END_X - PATH_START_X) / PATH_STEP)))
	var left_top: Array[Vector3] = []
	var left_bottom: Array[Vector3] = []
	var right_top: Array[Vector3] = []
	var right_bottom: Array[Vector3] = []
	for i in range(steps + 1):
		var x := lerpf(PATH_START_X, PATH_END_X, float(i) / float(steps))
		var half := width * 0.5 + wobble * (sin(x * freq_a + phase) \
			+ 0.5 * sin(x * freq_b + phase * 2.3))
		var zl := RasoExits.beach_z(x) + half
		var zr := RasoExits.beach_z(x) - half
		var yl := TERRAIN_SCRIPT.ground_y(x, zl)
		var yr := TERRAIN_SCRIPT.ground_y(x, zr)
		left_top.append(Vector3(x, yl + top_offset, zl))
		left_bottom.append(Vector3(x, yl + PATH_BOTTOM_OFFSET, zl))
		right_top.append(Vector3(x, yr + top_offset, zr))
		right_bottom.append(Vector3(x, yr + PATH_BOTTOM_OFFSET, zr))
	for i in range(steps):
		var a0 := left_top[i]
		var a1 := right_top[i]
		var b0 := left_top[i + 1]
		var b1 := right_top[i + 1]
		# Cara superior (mirant amunt) i dos laterals cap enfora.
		_ribbon_tri(st, a0, b1, b0, Vector3.UP)
		_ribbon_tri(st, a0, a1, b1, Vector3.UP)
		_ribbon_tri(st, a0, b0, left_bottom[i + 1], Vector3(0.0, 0.0, 1.0))
		_ribbon_tri(st, a0, left_bottom[i + 1], left_bottom[i], Vector3(0.0, 0.0, 1.0))
		_ribbon_tri(st, a1, right_bottom[i + 1], b1, Vector3(0.0, 0.0, -1.0))
		_ribbon_tri(st, a1, right_bottom[i], right_bottom[i + 1], Vector3(0.0, 0.0, -1.0))
	st.generate_tangents()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _ribbon_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3,
		normal: Vector3) -> void:
	for p in [a, b, c]:
		st.set_normal(normal)
		st.set_uv(Vector2(p.x, p.z) * 0.25)
		st.add_vertex(p)


## Mida de píxel que fa caber `text` dins de `max_width`, amb un sostre perquè
## el rètol no quedi exagerat en cartells curts. Funció pura per poder provar-la.
static func fit_text_pixel_size(text: String, font_size: int, max_width: float,
		max_pixel_size := SIGN_MAX_PIXEL_SIZE, char_ratio := SIGN_CHAR_RATIO) -> float:
	var estimated_width := float(text.length()) * float(font_size) * char_ratio
	if estimated_width <= 0.0:
		return max_pixel_size
	return minf(max_pixel_size, max_width / estimated_width)


## Cartell de fusta a la vora del camí, mirant cap al camí de la platja. El tauler
## és un joc de posts de fusta amb textura PBR real (`PbrMaterialLibrary`),
## amb marc i pals del mateix material perquè es llegeixi com a fusta.
func _build_wood_sign(parent: Node3D) -> void:
	var root := Node3D.new()
	root.position = Vector3(72.0, 0.0, -24.8)
	root.rotation.y = PI
	parent.add_child(root)
	var light_wood := _sign_wood(0.0)
	var dark_wood := _sign_wood(0.16)
	# Pals rodons clavats a terra, darrere del tauler.
	for sx in [-SIGN_POST_SEPARATION, SIGN_POST_SEPARATION]:
		_w._mesh_cylinder(0.09, 2.6, Vector3(sx, 1.3, -0.14), light_wood,
			Vector3.ZERO, root)
	# Tauler de posts verticals amb una variació de to subtil entre posts.
	var plank_width := (SIGN_BOARD_SIZE.x
		- SIGN_PLANK_GAP * float(SIGN_PLANK_COUNT - 1)) / float(SIGN_PLANK_COUNT)
	for i in range(SIGN_PLANK_COUNT):
		var x := -SIGN_BOARD_SIZE.x * 0.5 + plank_width * 0.5 \
			+ float(i) * (plank_width + SIGN_PLANK_GAP)
		_w._mesh_box(Vector3(plank_width, SIGN_BOARD_SIZE.y, SIGN_BOARD_SIZE.z),
			Vector3(x, SIGN_BOARD_CENTER_Y, 0.0), _sign_wood(float(i) * 0.045),
			Vector3.ZERO, root)
	# Marc de fusta fosca que subjecta els posts.
	var frame_z := SIGN_BOARD_SIZE.z * 0.5 + 0.01
	for sy in [-1.0, 1.0]:
		_w._mesh_box(Vector3(SIGN_BOARD_SIZE.x + 0.16, 0.10, 0.10),
			Vector3(0.0, SIGN_BOARD_CENTER_Y + sy * (SIGN_BOARD_SIZE.y * 0.5 + 0.05),
				frame_z), dark_wood, Vector3.ZERO, root)
	for sx in [-1.0, 1.0]:
		_w._mesh_box(Vector3(0.10, SIGN_BOARD_SIZE.y + 0.20, 0.10),
			Vector3(sx * (SIGN_BOARD_SIZE.x * 0.5 + 0.05), SIGN_BOARD_CENTER_Y,
				frame_z), dark_wood, Vector3.ZERO, root)
	# Pintura escalada sobre les posts (la fusta es veu a les zones saltades).
	var face_w := SIGN_BOARD_SIZE.x - 0.18
	var face_h := face_w / maxf(0.2, SignLibrary.aspect_for(SIGN_TEXT, "wood_overlay"))
	if SignLibrary.make_face(root, SIGN_TEXT, Vector2(face_w, face_h),
			Vector3(0.0, SIGN_BOARD_CENTER_Y, SIGN_BOARD_SIZE.z * 0.5 + 0.012),
			"wood_overlay", {"name": "CaraCartellFusta"}) != null:
		return
	# Text centrat i escalat perquè càpiga dins l'amplada útil del tauler.
	var label := Label3D.new()
	label.shaded = true
	label.text = SIGN_TEXT
	label.font_size = SIGN_FONT_SIZE
	label.pixel_size = fit_text_pixel_size(SIGN_TEXT, SIGN_FONT_SIZE,
		SIGN_BOARD_SIZE.x - SIGN_TEXT_MARGIN)
	label.modulate = Color(0.94, 0.88, 0.70)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 2
	label.outline_modulate = Color(0.06, 0.05, 0.04)
	label.position = Vector3(0.0, SIGN_BOARD_CENTER_Y,
		SIGN_BOARD_SIZE.z * 0.5 + 0.01)
	root.add_child(label)


## Fusta PBR real (albedo, normal i rugositat) amb un to més fosc per donar
## envelliment als posts i al marc del cartell.
func _sign_wood(darkening: float) -> StandardMaterial3D:
	var mat := PBR_LIBRARY.make(&"wood")
	mat.albedo_color = mat.albedo_color.darkened(clampf(darkening, 0.0, 0.4))
	return mat
