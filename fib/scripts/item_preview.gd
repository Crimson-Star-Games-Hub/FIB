class_name ItemPreview
extends SubViewportContainer
## Objecte en 3D que gira a poc a poc sobre un fons transparent. S'enquadra sol
## segons la mida del model i només es dibuixa mentre es veu.

const FOV := 26.0
## Inclinació de la càmera: suau per a peces altes, més des de dalt per a les
## planes (papers, monedes, plats), que de costat gairebé no es veuen.
const PITCH_TALL := 0.26
const PITCH_FLAT := 0.72
## Les armes de foc es miren gairebé de cara, de perfil.
const PITCH_PROFILE := 0.12
const MARGIN := 1.16
const SPIN_SPEED := 0.5
const DRAG_SPEED := 0.012
## Els objectes prims (fulls, ganivets) no es posen mai del tot de cantell.
const SWAY := 0.75

var _viewport: SubViewport
var _camera: Camera3D
var _pivot: Node3D
var _shown: StringName = &""
var _extent := Vector3.ONE
var _base_yaw := 0.0
var _time := 0.0
var _drag := 0.0


func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	tooltip_text = "Arrossega per girar-lo"
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	_build_stage()


func _ready() -> void:
	visibility_changed.connect(_update_rendering)
	resized.connect(func() -> void: _frame(_extent))
	_update_rendering()


func viewport() -> SubViewport:
	return _viewport


## Mostra l'objecte. Retorna fals si no té model (i llavors es queda buit).
func show_item(def: ItemDef) -> bool:
	var id: StringName = def.id if def != null else &""
	if id == _shown and _pivot.get_child_count() > 0:
		return true
	return show_model(id, ItemModel.make(def), ItemModel.display_yaw(def) if def != null else 0.0)


## Mostra un model qualsevol (`id` només serveix per no tornar-lo a muntar).
func show_model(id: StringName, model: Node3D, yaw: float) -> bool:
	_shown = id
	for old in _pivot.get_children():
		_pivot.remove_child(old)
		old.queue_free()
	if model == null:
		_update_rendering()
		return false
	_pivot.add_child(model)
	# Les potes d'un aixecament o d'una animació no han de moure el centre.
	var box := ItemModel.bounds(model)
	model.position -= box.get_center()
	_base_yaw = yaw
	_time = 0.0
	_drag = 0.0
	_pivot.rotation.y = _base_yaw
	_extent = box.size
	_frame(_extent)
	_update_rendering()
	return true


func has_model() -> bool:
	return _pivot.get_child_count() > 0


## Col·loca la càmera perquè la peça hi càpiga sencera durant tot el balanceig.
func _frame(extent: Vector3) -> void:
	var half_width := 0.0
	var half_depth := 0.0
	for step in [-1.0, -0.5, 0.0, 0.5, 1.0]:
		var yaw: float = _base_yaw + SWAY * step
		half_width = maxf(half_width, (absf(extent.x * cos(yaw)) + absf(extent.z * sin(yaw))) * 0.5)
		half_depth = maxf(half_depth, (absf(extent.x * sin(yaw)) + absf(extent.z * cos(yaw))) * 0.5)
	var flatness := clampf(1.0 - extent.y / maxf(half_width, 0.001), 0.0, 1.0)
	var pitch := lerpf(PITCH_TALL, PITCH_FLAT, flatness)
	if absf(_base_yaw) > 1.0:
		pitch = PITCH_PROFILE
	var half_height := extent.y * 0.5 * cos(pitch) + half_depth * sin(pitch)
	var aspect := maxf(0.2, size.x / maxf(1.0, size.y)) if size.y > 1.0 else 1.0
	var needed := maxf(half_height, half_width / aspect)
	var distance := needed * MARGIN / tan(deg_to_rad(FOV * 0.5)) + half_depth * 0.7
	var eye := Vector3(0.0, sin(pitch), cos(pitch)) * distance
	_camera.near = distance * 0.05
	_camera.far = distance * 4.0
	_camera.transform = Transform3D(Basis.IDENTITY, eye).looking_at(Vector3.ZERO, Vector3.UP)


func _process(delta: float) -> void:
	if not is_visible_in_tree() or not has_model():
		return
	if not GameSettings.access[&"reduced_motion"]:
		_time += delta
	_pivot.rotation.y = _base_yaw + _drag + sin(_time * SPIN_SPEED) * SWAY


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_drag += (event as InputEventMouseMotion).relative.x * DRAG_SPEED
		accept_event()


func _update_rendering() -> void:
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS \
		if is_visible_in_tree() and has_model() else SubViewport.UPDATE_DISABLED


## Llum d'estudi: una de principal càlida, contrallum fred i reflexos d'un cel
## neutre perquè el metall i el vidre no quedin negres.
func _build_stage() -> void:
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.55, 0.54, 0.52)
	sky_material.sky_horizon_color = Color(0.30, 0.29, 0.28)
	sky_material.ground_horizon_color = Color(0.22, 0.20, 0.18)
	sky_material.ground_bottom_color = Color(0.10, 0.09, 0.08)
	var sky := Sky.new()
	sky.sky_material = sky_material
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.ambient_light_energy = 1.35
	e.tonemap_mode = Environment.TONE_MAPPER_ACES
	e.tonemap_white = 6.0
	var env := WorldEnvironment.new()
	env.environment = e
	_viewport.add_child(env)
	for setup in [[Vector3(-42, 32, 0), Color(1.0, 0.93, 0.82), 1.7], [Vector3(-20, -145, 0), Color(0.66, 0.76, 1.0), 1.5]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = setup[0]
		light.light_color = setup[1]
		light.light_energy = setup[2]
		_viewport.add_child(light)
	_pivot = Node3D.new()
	_viewport.add_child(_pivot)
	_camera = Camera3D.new()
	_camera.fov = FOV
	_viewport.add_child(_camera)
	_camera.current = true
