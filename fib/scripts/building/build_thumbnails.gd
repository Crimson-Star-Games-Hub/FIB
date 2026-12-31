extends Node
## Imatges de les peces del catàleg de construcció.
##
##   - **Miniatures:** es dibuixen d'una en una en un sol `SubViewport` i queden
##     desades per a tota la sessió. Només es fan les que es demanen (les
##     targetes visibles) i la imatge es llegeix de la GPU sense aturar-la.
##   - **`Preview`:** vista gran de la peça triada, que gira a poc a poc.
##
## Sense pantalla (proves) no es dibuixa res i les targetes es queden amb la
## marca de reserva. Es fa servir amb `preload`; no té `class_name`.

## La miniatura d'aquesta peça ja és a `cached()`.
signal rendered(id: StringName)

const SIZE := 144
const FOV := 24.0
## Marge al voltant de la peça.
const MARGIN := 1.06
## Des d'on es mira cada mena de peça: de cara (+Z), a dalt i a la dreta.
const VIEW_FLOOR := Vector3(0.62, 0.52, 1.0)
const VIEW_FLAT := Vector3(0.35, 1.30, 1.0)
const VIEW_WALL := Vector3(0.38, 0.16, 1.0)
const VIEW_CEILING := Vector3(0.55, -0.22, 1.0)
## Una peça de terra més baixa que això (m) es mira de més amunt.
const FLAT_HEIGHT := 0.08
## Capses planes on Vulkan torna els píxels tal com els vol `Image`.
const READABLE_FORMAT := RenderingDevice.DATA_FORMAT_R8G8B8A8_UNORM

static var _cache: Dictionary = {}
static var _environment: Environment

var _viewport: SubViewport
var _camera: Camera3D
var _model: Node3D
var _queue: Array[StringName] = []
## Peça dibuixada al fotograma anterior, pendent de llegir.
var _shot: StringName = &""
## Peces llegides que encara no han arribat de la GPU.
var _waiting: Array[StringName] = []


func _ready() -> void:
	set_process(false)
	if not can_render():
		return
	_viewport = SubViewport.new()
	_viewport.name = "Miniatures"
	_viewport.size = Vector2i(SIZE, SIZE)
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	_camera = build_stage(_viewport)


static func can_render() -> bool:
	return DisplayServer.get_name() != "headless"


## Miniatura d'una peça, o null si encara no s'ha dibuixat.
static func cached(id: StringName) -> Texture2D:
	return _cache.get(id)


## Demana les miniatures de les targetes que es veuen ara, per ordre. Les que
## s'havien demanat i ja no es veuen es deixen córrer.
func request(ids: Array[StringName]) -> void:
	_queue.clear()
	if _viewport == null:
		return
	for id in ids:
		if not _cache.has(id) and not _waiting.has(id) and id != _shot:
			_queue.append(id)
	if not _queue.is_empty():
		set_process(true)


func _process(_delta: float) -> void:
	_deliver()
	if _shot != &"":
		_waiting.append(_shot)
		_read_back(_shot)
		_shot = &""
	if _model != null:
		_model.free()
		_model = null
	if not _queue.is_empty():
		_draw_piece(_queue.pop_front())
	elif _waiting.is_empty():
		set_process(false)


func _draw_piece(id: StringName) -> void:
	_model = model_for(id)
	_viewport.add_child(_model)
	frame(_camera, MansionAssets.local_aabb(_model), view_for(id), 1.0)
	_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	_shot = id


## Avisa de les miniatures que la GPU ja ha tornat.
func _deliver() -> void:
	for i in range(_waiting.size() - 1, -1, -1):
		var id := _waiting[i]
		if _cache.has(id):
			_waiting.remove_at(i)
			rendered.emit(id)


## `get_image()` atura la GPU fins que acaba: es demana la còpia i arriba uns
## fotogrames després. El destí és estàtic perquè el catàleg es pot tancar abans.
func _read_back(id: StringName) -> void:
	var texture := _viewport.get_texture()
	var device := RenderingServer.get_rendering_device()
	if device != null:
		var rid := RenderingServer.texture_get_rd_texture(texture.get_rid())
		if rid.is_valid() and device.texture_get_format(rid).format == READABLE_FORMAT \
				and device.texture_get_data_async(rid, 0, _on_pixels.bind(id)) == OK:
			return
	_store(id, texture.get_image())


static func _on_pixels(pixels: PackedByteArray, id: StringName) -> void:
	_store(id, Image.create_from_data(SIZE, SIZE, false, Image.FORMAT_RGBA8, pixels))


static func _store(id: StringName, image: Image) -> void:
	_cache[id] = ImageTexture.create_from_image(image) if image != null else PlaceholderTexture2D.new()


# --- Escenari compartit --------------------------------------------------------

## Llum neutra i càlida dins d'un `SubViewport` propi. Retorna la càmera.
static func build_stage(viewport: SubViewport) -> Camera3D:
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.msaa_3d = Viewport.MSAA_4X
	var world := WorldEnvironment.new()
	world.environment = _stage_environment()
	viewport.add_child(world)
	var key := _sun(Vector3(-42, 34, 0), Color(1.0, 0.92, 0.80), 1.9)
	key.shadow_enabled = true
	key.shadow_blur = 2.0
	key.directional_shadow_max_distance = 60.0
	viewport.add_child(key)
	viewport.add_child(_sun(Vector3(-12, -58, 0), Color(1.0, 0.86, 0.68), 0.55))
	var rim := _sun(Vector3(-24, -150, 0), Color(0.92, 0.92, 1.0), 0.7)
	rim.light_specular = 0.25
	viewport.add_child(rim)
	var camera := Camera3D.new()
	camera.fov = FOV
	camera.current = true
	viewport.add_child(camera)
	return camera


static func _sun(degrees: Vector3, color: Color, energy: float) -> DirectionalLight3D:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = degrees
	sun.light_color = color
	sun.light_energy = energy
	return sun


## El cel només es reflecteix: sense, el llautó i l'acer sortirien negres.
static func _stage_environment() -> Environment:
	if _environment != null:
		return _environment
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.62, 0.58, 0.52)
	sky_material.sky_horizon_color = Color(0.46, 0.41, 0.35)
	sky_material.ground_horizon_color = Color(0.34, 0.29, 0.24)
	sky_material.ground_bottom_color = Color(0.13, 0.11, 0.09)
	sky_material.sun_angle_max = 0.0
	var sky := Sky.new()
	sky.sky_material = sky_material
	_environment = Environment.new()
	_environment.background_mode = Environment.BG_CLEAR_COLOR
	_environment.sky = sky
	_environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = Color(0.72, 0.68, 0.62)
	_environment.ambient_light_energy = 0.85
	_environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	_environment.tonemap_white = 6.0
	return _environment


## Model d'una peça sense res del joc: ni botí, ni rètols, ni col·lisió.
static func model_for(id: StringName) -> Node3D:
	var holder := Node3D.new()
	BuildCatalog.spawn(id, holder)
	_strip(holder)
	if int(BuildCatalog.entry(id).get("front", 1)) < 0:
		for child in holder.get_children():
			if child is Node3D:
				child.transform = Transform3D(Basis(Vector3.UP, PI)) * (child as Node3D).transform
	return holder


static func _strip(node: Node) -> void:
	for child in node.get_children():
		if not (child is Node3D) or child is LootContainer or child is CollisionObject3D \
				or child is Label3D or child is Light3D or child is AudioStreamPlayer3D:
			child.free()
		else:
			_strip(child)


static func view_for(id: StringName) -> Vector3:
	match BuildCatalog.entry(id).get("mount", BuildCatalog.MOUNT_FLOOR):
		BuildCatalog.MOUNT_WALL:
			return VIEW_WALL
		BuildCatalog.MOUNT_CEILING:
			return VIEW_CEILING
	return VIEW_FLOOR


## Posa la càmera prou lluny perquè hi càpiga tota la capsa. `sway` és quant
## gira la peça sobre el seu eix (PI = volta sencera).
static func frame(camera: Camera3D, box: AABB, view: Vector3, aspect: float, sway := 0.0) -> void:
	if box.size == Vector3.ZERO:
		box = AABB(Vector3.ONE * -0.5, Vector3.ONE)
	if view == VIEW_FLOOR and box.size.y < FLAT_HEIGHT:
		view = VIEW_FLAT
	var center := box.get_center()
	var back := view.normalized()
	var right := Vector3.UP.cross(back).normalized()
	var up := back.cross(right)
	var tan_y := tan(deg_to_rad(FOV * 0.5))
	var distance := 0.1
	for step in range(-4, 5):
		var turn := Basis(Vector3.UP, sway * step / 4.0)
		for i in range(8):
			var corner := turn * (box.get_endpoint(i) - center) * MARGIN
			var half := maxf(absf(corner.dot(right)) / aspect, absf(corner.dot(up)))
			distance = maxf(distance, corner.dot(back) + half / tan_y)
	camera.near = maxf(0.02, distance * 0.05)
	camera.far = distance * 4.0
	camera.look_at_from_position(center + back * distance, center)


## Vista gran de la peça triada. Només es dibuixa mentre es veu.
class Preview:
	extends SubViewportContainer

	const Studio := preload("res://scripts/building/build_thumbnails.gd")
	const TURN_SPEED := 0.45
	## Una peça de paret no ensenya mai el darrere: només es balanceja.
	const WALL_SWAY := 0.55

	var _viewport: SubViewport
	var _camera: Camera3D
	var _pivot: Node3D
	var _model: Node3D
	var _id: StringName = &""
	var _box := AABB()
	var _turn := 0.0

	func _init() -> void:
		stretch = true
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _ready() -> void:
		visibility_changed.connect(_update_rendering)
		if not Studio.can_render():
			return
		_viewport = SubViewport.new()
		_viewport.name = "VistaPeca"
		add_child(_viewport)
		_camera = Studio.build_stage(_viewport)
		_pivot = Node3D.new()
		_viewport.add_child(_pivot)
		resized.connect(_aim)
		_update_rendering()

	func piece_id() -> StringName:
		return _id

	## Canvia la peça ("" per deixar la vista buida).
	func show_piece(id: StringName) -> void:
		if id == _id:
			return
		_id = id
		_turn = 0.0
		if _viewport == null:
			return
		if _model != null:
			_model.free()
			_model = null
		if id == &"":
			return
		_model = Studio.model_for(id)
		_box = MansionAssets.local_aabb(_model)
		_pivot.rotation.y = 0.0
		_pivot.position = Vector3(_box.get_center().x, 0.0, _box.get_center().z)
		_model.position = -_pivot.position
		_pivot.add_child(_model)
		_aim()

	func _aim() -> void:
		if _model != null and size.x > 0.0 and size.y > 0.0:
			Studio.frame(_camera, _box, Studio.view_for(_id), size.x / size.y,
				WALL_SWAY if _is_wall() else PI)

	func _is_wall() -> bool:
		return BuildCatalog.entry(_id).get("mount", &"") == BuildCatalog.MOUNT_WALL

	func _update_rendering() -> void:
		var on := is_visible_in_tree()
		set_process(on and _viewport != null)
		if _viewport != null:
			_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on \
				else SubViewport.UPDATE_DISABLED

	func _process(delta: float) -> void:
		if _model == null or GameSettings.access[&"reduced_motion"]:
			return
		_turn += delta * TURN_SPEED
		_pivot.rotation.y = sin(_turn) * WALL_SWAY if _is_wall() else _turn
