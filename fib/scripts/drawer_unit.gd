class_name DrawerUnit
extends Node3D
## Calaixera interactiva amb **calaix superior animat** (Fase D).
##
## El moble (cos, sòcol, sobre i calaix inferior fix) és decoració sòlida amb
## col·lisió; el calaix superior llisca cap endavant amb un `Tween` en prémer
## `interact` ([E]) a prop. Reutilitza les malles bisellades de `MeshFactory` i
## els materials PBR de `HeroMaterialLibrary` (fusta i llautó). Es pot col·locar
## a mà o fer-lo generar a `AmbientLife` contra una paret real.

const DRAWER_TRAVEL := 0.24
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
const DRAWER_TIME := 0.32
const DETECT_RADIUS := 1.9
## Llindar de mirada per obrir/tancar el calaix (producte escalar amb la càmera).
const LOOK_MIN_DOT := 0.8
const PROMPT_OPEN := "Obrir calaix [E]"
const PROMPT_CLOSE := "Tancar calaix [E]"

@export var body_width := 0.64
@export var body_height := 0.72
@export var body_depth := 0.44

var _drawer: Node3D
var _drawer_rest_z := 0.0
var _open := false
var _player_nearby := false
var _prompt: Label3D
var _tween: Tween


func _ready() -> void:
	add_to_group("drawer_units")
	add_to_group("interaction_targets")
	_build_visual()
	_build_collision()
	_build_detection()
	_build_prompt()


func _wood() -> Material:
	var m := HeroMaterialLibrary.get_material("MAT_Wood")
	return m if m != null else MaterialFactory.make_material(Color(0.20, 0.12, 0.07), 0.65, 0.0, 0.8, 3.0, 41)


func _brass() -> Material:
	var m := HeroMaterialLibrary.get_material("MAT_Brass")
	return m if m != null else MaterialFactory.make_material(Color(0.75, 0.55, 0.22), 0.3, 0.9, 0.4, 4.0, 42)


func _add_mesh(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, nm: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = mat
	parent.add_child(mi)
	return mi


func _build_visual() -> void:
	var wood := _wood()
	var brass := _brass()
	# Cos, sòcol i sobre.
	_add_mesh(self, MeshFactory.beveled_box(Vector3(body_width, body_height, body_depth), 0.018),
		Vector3(0.0, body_height * 0.5, 0.0), wood, "Carcassa")
	_add_mesh(self, MeshFactory.beveled_box(Vector3(body_width + 0.05, 0.06, body_depth + 0.05), 0.012),
		Vector3(0.0, 0.03, 0.0), wood, "Socol")
	_add_mesh(self, MeshFactory.beveled_box(Vector3(body_width + 0.06, 0.035, body_depth + 0.06), 0.012),
		Vector3(0.0, body_height + 0.017, 0.0), wood, "Sobre")
	var front_z := body_depth * 0.5 + 0.012
	# Calaix inferior fix amb tirador.
	var low_y := body_height * 0.30
	_add_mesh(self, MeshFactory.beveled_box(Vector3(body_width * 0.86, body_height * 0.28, 0.035), 0.008),
		Vector3(0.0, low_y, front_z), wood, "CalaixBaix")
	_add_mesh(self, MeshFactory.beveled_box(Vector3(0.20, 0.026, 0.032), 0.007),
		Vector3(0.0, low_y + 0.015, front_z + 0.024), brass, "TiradorBaix")
	# Calaix superior mòbil (plataforma + front + tirador + caixa interior).
	var top_y := body_height * 0.68
	_drawer_rest_z = front_z
	_drawer = Node3D.new()
	_drawer.name = "Drawer"
	_drawer.position = Vector3(0.0, top_y, _drawer_rest_z)
	add_child(_drawer)
	_add_mesh(_drawer, MeshFactory.beveled_box(Vector3(body_width * 0.86, body_height * 0.28, 0.035), 0.008),
		Vector3.ZERO, wood, "Frontissa")
	_add_mesh(_drawer, MeshFactory.beveled_box(Vector3(0.20, 0.026, 0.032), 0.007),
		Vector3(0.0, 0.015, 0.024), brass, "Tirador")
	_add_mesh(_drawer, MeshFactory.beveled_box(Vector3(body_width * 0.76, 0.018, body_depth * 0.62), 0.006),
		Vector3(0.0, -body_height * 0.13, -body_depth * 0.34), wood, "CaixaCalaix")
	for sx in [-body_width * 0.38, body_width * 0.38]:
		_add_mesh(_drawer, MeshFactory.beveled_box(Vector3(0.018, body_height * 0.22, body_depth * 0.62), 0.006),
			Vector3(sx, -body_height * 0.06, -body_depth * 0.34), wood, "LateralCalaix")


func _build_collision() -> void:
	var body := StaticBody3D.new()
	body.name = "Collision"
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(body_width, body_height, body_depth)
	shape.shape = box
	shape.position = Vector3(0.0, body_height * 0.5, 0.0)
	body.add_child(shape)
	add_child(body)


func _build_detection() -> void:
	var area := Area3D.new()
	area.name = "Detection"
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = DETECT_RADIUS
	shape.shape = sphere
	shape.position = Vector3(0.0, 0.75, 0.0)
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	add_child(area)


func _build_prompt() -> void:
	_prompt = Label3D.new()
	_prompt.name = "Prompt"
	_prompt.text = PROMPT_OPEN
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.outline_size = 6
	_prompt.outline_modulate = Color(0.04, 0.035, 0.03, 0.9)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.position = Vector3(0.0, body_height + 0.26, 0.0)
	_prompt.visible = false
	add_child(_prompt)


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		_refresh_prompt()


func _on_body_exited(body: Node) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		_refresh_prompt()


func _refresh_prompt() -> void:
	if _prompt != null:
		_prompt.visible = _player_nearby
		_prompt.text = PROMPT_CLOSE if _open else PROMPT_OPEN


## Puntuació per al gestor central: -1 si el jugador no és a prop o no mira
## prou la calaixera; si no, el producte escalar màxim amb la mirada.
func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby or cam == null:
		return -1.0
	var dot := InteractionAimScript.best_grid_dot(cam, global_transform,
		Vector3(-body_width * 0.5, 0.0, -body_depth * 0.5),
		Vector3(body_width * 0.5, body_height, body_depth * 0.5),
		Vector3i(5, 5, 3))
	return dot if dot >= LOOK_MIN_DOT else -1.0


## Executa la interacció (obre o tanca el calaix) des del gestor central.
func interact() -> void:
	toggle()


## Obre o tanca el calaix amb animació suau (també es pot cridar des de proves).
func toggle() -> void:
	set_open(not _open)


func set_open(value: bool) -> void:
	_open = value
	_refresh_prompt()
	if _drawer == null:
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var target_z := _drawer_rest_z + (DRAWER_TRAVEL if _open else 0.0)
	_tween = create_tween()
	_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_drawer, "position:z", target_z, DRAWER_TIME)


func is_open() -> bool:
	return _open


func drawer_node() -> Node3D:
	return _drawer


func drawer_target_z() -> float:
	return _drawer_rest_z + (DRAWER_TRAVEL if _open else 0.0)
