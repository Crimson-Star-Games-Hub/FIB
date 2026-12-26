class_name CraftingBench
extends StaticBody3D
## Banc de fabricació del mercat de la vella gasolinera de El Raso.
##
## És un objecte interactiu (com l'ordinador de l'Inhibidor): quan el jugador
## s'hi acosta i el mira, mostra «Fabricar / Reparar [E]» i obre la pantalla de
## fabricació del HUD. El model visible és la peça HERO de Blender
## `HE_CraftingBench` (`HeroExtraAssets`); aquest script només hi afegeix la
## llum de treball, el rètol, la col·lisió, el prompt i l'àrea de detecció.

const HeroExtraAssetsScript := preload("res://scripts/hero_extra_assets.gd")
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")

const LAMP_COLOR := Color(1.0, 0.74, 0.38)
## Llindar de mirada per interactuar amb el banc (producte escalar amb la càmera).
const LOOK_MIN_DOT := 0.78
## Model HERO del banc dins `assets/models/hero_extra/`.
const BENCH_ASSET := "crafting_bench"
## Posició local de la bombeta del model (per situar-hi la llum dinàmica).
const LAMP_POSITION := Vector3(0.0, 2.0, 0.15)

## Rètol físic del taller: repenjat a terra contra la cara frontal del banc
## (+Z local), sense billboard ni gir cap al jugador.
const SIGN_TEXT := "TALLER DE FABRICACIÓN"
const SIGN_STYLE := "workshop"
const SIGN_WIDTH := 1.96
const SIGN_THICKNESS := 0.022
const SIGN_LEAN_DEG := 15.0
## Z local de la cara frontal del model `HE_CraftingBench` on es recolza la
## vora superior del rètol (les potes davanteres del GLB són a z ≈ 0,3725).
const SIGN_REST_Z := 0.376
const SIGN_FLOOR_CLEARANCE := 0.001
const SIGN_FACE_OFFSET := 0.002
const SIGN_BACK_MATERIAL := "MAT_BlackPaint"

var _player_nearby := false
var _player: Node3D = null
var _prompt: Label3D


func _ready() -> void:
	add_to_group("interaction_targets")
	_build_visual()
	_build_prompt()
	_build_detection_area()


func _build_visual() -> void:
	# Model HERO de Blender: taula, prestatgeria, tauler d'eines, cargols,
	# premsa de banc, caixa d'eines i llum de treball amb bombeta emissiva.
	var model := HeroExtraAssetsScript.spawn(self, BENCH_ASSET, Vector3.ZERO,
		0.0, 1.0, false, "BancFabricacioModel")
	if model == null:
		push_warning("CraftingBench: falta el model HERO '%s'" % BENCH_ASSET)

	# Llum càlida real a la bombeta del model.
	var light := OmniLight3D.new()
	light.position = LAMP_POSITION
	light.light_color = LAMP_COLOR
	light.light_energy = 1.4
	light.omni_range = 4.5
	add_child(light)

	_build_sign()

	# Col·lisió del conjunt (taula i tauler).
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.0, 2.1, 0.95)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = Vector3(0, 1.05, -0.1)
	add_child(collision)


func _build_sign() -> void:
	var aspect := maxf(0.2, SignLibrary.aspect_for(SIGN_TEXT, SIGN_STYLE))
	var sign_height := SIGN_WIDTH / aspect
	var half_h := sign_height * 0.5
	var half_t := SIGN_THICKNESS * 0.5
	var lean := deg_to_rad(SIGN_LEAN_DEG)
	# El node arrel del rètol queda recolzat per la vora inferior posterior a
	# terra i per la vora superior posterior contra les potes del banc.
	var sign_root := Node3D.new()
	sign_root.name = "RetolTaller"
	sign_root.rotation.x = -lean
	sign_root.position = Vector3(
		0.0,
		half_h * cos(lean) + half_t * sin(lean) + SIGN_FLOOR_CLEARANCE,
		SIGN_REST_Z + half_h * sin(lean) + half_t * cos(lean))
	add_child(sign_root)

	var plate := MeshInstance3D.new()
	plate.name = "PlacaRetolTaller"
	var plate_mesh := BoxMesh.new()
	plate_mesh.size = Vector3(SIGN_WIDTH, sign_height, SIGN_THICKNESS)
	plate.mesh = plate_mesh
	plate.material_override = BrutalistMaterialLibrary.get_material(SIGN_BACK_MATERIAL)
	sign_root.add_child(plate)

	var face_pos := Vector3(0.0, 0.0, half_t + SIGN_FACE_OFFSET)
	if SignLibrary.make_face(sign_root, SIGN_TEXT, Vector2(SIGN_WIDTH, sign_height), face_pos,
			SIGN_STYLE, {"name": "CaraRetolTaller", "billboard": false}) == null:
		var sign := Label3D.new()
		sign.shaded = true
		sign.name = "CaraRetolTaller"
		sign.text = SIGN_TEXT
		sign.font_size = 30
		sign.pixel_size = 0.008
		sign.modulate = Color(0.88, 0.78, 0.52)
		sign.outline_size = 6
		sign.outline_modulate = Color(0.04, 0.04, 0.05, 0.9)
		sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		sign.position = face_pos
		sign_root.add_child(sign)


func _build_prompt() -> void:
	_prompt = Label3D.new()
	_prompt.text = "Fabricar / Reparar / Racions [E]"
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.outline_size = 4
	_prompt.outline_modulate = Color(0.04, 0.04, 0.05, 0.9)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position = Vector3(0, 1.9, 0.55)
	_prompt.visible = false
	add_child(_prompt)


func _build_detection_area() -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.5
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	add_child(area)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		_player = body
		if _prompt != null:
			_prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		_player = null
		if _prompt != null:
			_prompt.visible = false


## Puntuació per al gestor central: -1 si el jugador no és a prop o no mira
## prou el banc; si no, el producte escalar màxim amb la mirada.
func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby:
		return -1.0
	var dot := _look_dot(cam)
	return dot if dot >= LOOK_MIN_DOT else -1.0


func _is_player_looking() -> bool:
	return _look_dot(_player_camera()) >= LOOK_MIN_DOT


## Executa la interacció (obre la pantalla de fabricació) des del gestor central.
func interact() -> void:
	_interact()


func _interact() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("open_crafting"):
		hud.open_crafting()


func _player_camera() -> Camera3D:
	return InteractionAimScript.player_camera(_player)


func _look_dot(cam: Camera3D) -> float:
	if cam == null:
		return -1.0
	return InteractionAimScript.best_grid_dot(cam, global_transform,
		Vector3(-0.95, 0.2, -0.5), Vector3(0.95, 2.1, 0.45), Vector3i(5, 5, 3))
