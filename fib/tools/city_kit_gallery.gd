extends Node3D
## Galeria del Kit Ciudad per voltar-hi volant: totes les peces en fila, un carrer per
## estil, amb el nom, les mides i els triangles a sobre.
##
## Obre `tools/city_kit_gallery.tscn` a l'editor i prem F6.
##   Ratolí i WASD: mirar i volar · Q/E: baixar i pujar · Maj: anar de pressa
##   C: col·lisions · P: canviar els colors · Fletxes: carrer anterior i següent · Esc: deixar anar el ratolí

const GAP := 3.0
const STREET := 14.0
const SPEED := 9.0
const FAST := 5.0
const LOOK := 0.0025
const EYE := 3.0
const COLLISION_COLOR := Color(1.0, 0.15, 0.6, 0.3)

var _camera := Camera3D.new()
var _boxes := Node3D.new()
var _streets: Array[float] = []
var _street := 0
var _palette := 0
var _pieces: Array[Node3D] = []


func _ready() -> void:
	_light()
	add_child(_boxes)
	_boxes.visible = false
	var z := 0.0
	for style in CityKit.STYLES:
		var assets := CityKit.names("", style)
		if assets.is_empty():
			continue
		z -= _deepest(assets) + STREET
		_streets.append(z)
		_row(assets, style, z)
	add_child(_camera)
	_camera.far = 900.0
	_camera.make_current()
	_go_to(0)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


## Una fila de peces d'esquena a -Z, amb la cara de davant alineada a `z`.
func _row(assets: Array[String], style: String, z: float) -> void:
	_label(style.to_upper(), Vector3(-6.0, 3.0, z), 160)
	var x := 0.0
	for asset in assets:
		var box := CityKit.bounds(asset)
		var at := Vector3(x - box.position.x, 0.0, z - box.end.z)
		var piece := CityKit.spawn(self, asset, at, 0.0, false)
		if piece == null:
			continue
		_pieces.append(piece)
		var spec: Dictionary = CityKit.catalog()[asset]
		_label("%s\n%s\n%.1f × %.1f × %.1f m · %d tris" % [asset, spec["title"], box.size.x, box.size.y, box.size.z, spec["tris"]],
			at + Vector3(box.get_center().x, box.end.y + 0.9, box.end.z), 44)
		_solids(spec["solids"], at)
		x += maxf(box.size.x, GAP) + GAP


func _solids(solids: Array, at: Vector3) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = COLLISION_COLOR
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for raw in solids:
		var mi := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(raw[3], raw[4], raw[5]) + Vector3.ONE * 0.02
		mi.mesh = mesh
		mi.material_override = mat
		mi.position = at + Vector3(raw[0], raw[1], raw[2])
		mi.rotation_degrees.y = raw[6]
		_boxes.add_child(mi)


func _deepest(assets: Array[String]) -> float:
	var out := 0.0
	for asset in assets:
		out = maxf(out, CityKit.bounds(asset).size.z)
	return out


func _label(words: String, at: Vector3, size: int) -> void:
	var label := Label3D.new()
	label.text = words
	label.font_size = size
	label.pixel_size = 0.008
	label.outline_size = 10
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	label.visibility_range_end = 70.0
	label.position = at
	add_child(label)


func _light() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = SkyLibrary.get_sky("day")
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_white = 6.0
	env.ambient_light_energy = 1.4
	env.ssao_enabled = true
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -52, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.shadow_blur = 1.4
	add_child(sun)
	var ground := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(1200, 1200)
	ground.mesh = plane
	ground.position.y = -0.02
	ground.material_override = CityMaterialLibrary.get_material("MAT_KcEarth")
	add_child(ground)


func _go_to(street: int) -> void:
	_street = wrapi(street, 0, _streets.size())
	_camera.position = Vector3(6.0, EYE, _streets[_street] + STREET * 0.8)
	_camera.rotation = Vector3.ZERO


func _process(delta: float) -> void:
	var move := Vector3.ZERO
	for key in [[KEY_W, Vector3.FORWARD], [KEY_S, Vector3.BACK], [KEY_A, Vector3.LEFT], [KEY_D, Vector3.RIGHT],
			[KEY_Q, Vector3.DOWN], [KEY_E, Vector3.UP]]:
		if Input.is_physical_key_pressed(key[0]):
			move += key[1]
	_camera.translate(move * SPEED * (FAST if Input.is_key_pressed(KEY_SHIFT) else 1.0) * delta)
	_camera.position.y = maxf(_camera.position.y, 0.3)


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_camera.rotation.y -= event.relative.x * LOOK
		_camera.rotation.x = clampf(_camera.rotation.x - event.relative.y * LOOK, -1.5, 1.5)
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_C:
				_boxes.visible = not _boxes.visible
			KEY_P:
				_palette += 1
				for i in _pieces.size():
					CityKit.vary(_pieces[i], _palette + i)
			KEY_LEFT:
				_go_to(_street - 1)
			KEY_RIGHT:
				_go_to(_street + 1)
			KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
