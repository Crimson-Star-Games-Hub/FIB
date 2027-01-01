class_name ScopeView
extends Node
## Mirar per la mira de l'arma equipada. En apuntar, l'arma puja fins a l'ull i
## el món es veu pel tub: augments, visió nocturna o tèrmica, retícula i telèmetre.
## Amb un visor obert (punt vermell) només canvia el punt de mira.
##
## Quina mira és i què fa ho diu `WeaponOptics`; `player.gd` només li passa si
## s'apunta i en demana el FOV i la sensibilitat.

const SHADER := preload("res://shaders/scope_view.gdshader")
## Per sobre del post-processat i per sota de la vinyeta de mal i del HUD.
const LAYER := 5
## Segons que triga l'ull a arribar a la mira i part d'aquest temps en què encara
## es veu l'arma pujant.
const RAISE_TIME := 0.24
const TUBE_FROM := 0.45
const HIDE_WEAPON_AT := 0.80
## Metres que mesura el telèmetre i segons entre mesures.
const RANGEFINDER_MAX := 400.0
const RANGEFINDER_STEP := 0.12
## Focus infraroig: només l'encén i el veu qui mira per la mira. La tèrmica en fa
## servir una mica perquè el terreny fred no quedi del tot negre. És direccional i
## sense ombra: des de l'ull no se'n veuria cap, i un focus tan llarg es retallava.
const INFRARED_ENERGY := {WeaponOptics.NIGHT: 0.55, WeaponOptics.THERMAL: 0.12}
## Una mica des de dalt: paral·lela a la vista, el terra no en rebria.
const INFRARED_TILT := -30.0
## Ombra de la pupil·la en girar: quant es mou i com torna.
const EYE_LAG := 0.35
const EYE_MAX := 0.10
const EYE_RETURN := 9.0

var _camera: Camera3D
var _viewmodel: Node3D
var _layer: CanvasLayer
var _material: ShaderMaterial
var _reticle: ScopeReticle
var _infrared: DirectionalLight3D
var _thermal := ScopeThermal.new()
## 0 = arma abaixada, 1 = l'ull a la mira.
var _raised := 0.0
var _optic: StringName = &""
## Augment triat a cada mira; es recorda mentre dura l'escena.
var _steps: Dictionary = {}
var _measure_left := 0.0
var _eye := Vector2.ZERO
var _last_look := Vector2.ZERO


static func create(camera: Camera3D, viewmodel: Node3D) -> ScopeView:
	var view := ScopeView.new()
	view.name = "ScopeView"
	view._camera = camera
	view._viewmodel = viewmodel
	camera.add_child(view)
	return view


func _ready() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = LAYER
	_layer.visible = false
	add_child(_layer)
	var rect := ColorRect.new()
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("radius", ScopeReticle.RADIUS)
	rect.material = _material
	_layer.add_child(rect)
	_reticle = ScopeReticle.new()
	_layer.add_child(_reticle)
	_infrared = DirectionalLight3D.new()
	_infrared.name = "Infraroig"
	_infrared.rotation_degrees.x = INFRARED_TILT
	_infrared.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_infrared.light_specular = 0.1
	_infrared.light_volumetric_fog_energy = 0.0
	_infrared.visible = false
	_camera.add_child(_infrared)


func _exit_tree() -> void:
	reset()


## Un fotograma. `aiming` = el jugador apunta i té l'arma a punt (no recarrega).
func update(delta: float, weapon: ItemDef, aiming: bool) -> void:
	var wanted := WeaponOptics.of(weapon) if aiming else &""
	HudCrosshair.reflex = not wanted.is_empty() and not WeaponOptics.is_scope(wanted)
	if not WeaponOptics.is_scope(wanted):
		wanted = &""
	if not wanted.is_empty() and wanted != _optic:
		_optic = wanted
		_raised = 0.0
		_apply_optic()
	_raised = move_toward(_raised, 0.0 if wanted.is_empty() else 1.0, delta / RAISE_TIME)
	if _raised <= 0.0:
		if not _optic.is_empty():
			reset()
		return
	var through := smoothstep(TUBE_FROM, 1.0, _raised)
	_layer.visible = through > 0.0
	_material.set_shader_parameter("blend", through)
	_reticle.modulate.a = through
	HudCrosshair.scoped = through > 0.3
	if _viewmodel != null:
		_viewmodel.set_scoped(_raised >= HIDE_WEAPON_AT)
	_follow_eye(delta)
	_update_vision(delta, is_looking())
	_measure(delta)


## Cert quan l'ull ja és a la mira.
func is_looking() -> bool:
	return _raised >= HIDE_WEAPON_AT


## Abaixa la mira de cop (mort, canvi d'escena...).
func reset() -> void:
	_raised = 0.0
	_optic = &""
	_eye = Vector2.ZERO
	_thermal.clear()
	HudCrosshair.scoped = false
	HudCrosshair.reflex = false
	if is_instance_valid(_infrared):
		_infrared.visible = false
	if is_instance_valid(_layer):
		_layer.visible = false
	if is_instance_valid(_viewmodel):
		_viewmodel.set_scoped(false)


## FOV que demana la mira, o `aim_fov` si l'arma no en té cap de tub.
func target_fov(weapon: ItemDef, aim_fov: float) -> float:
	var id := WeaponOptics.of(weapon)
	return WeaponOptics.fov_for(GameSettings.fov, zoom_of(id)) if WeaponOptics.is_scope(id) else aim_fov


## Multiplicador de la sensibilitat: amb més augments, el mateix gest del ratolí
## ha de recórrer el mateix tros de pantalla que apuntant sense mira.
func sensitivity(aim_fov: float) -> float:
	if _optic.is_empty():
		return 1.0
	var full := WeaponOptics.fov_for(GameSettings.fov, zoom_of(_optic))
	return minf(1.0, tan(deg_to_rad(full) * 0.5) / tan(deg_to_rad(aim_fov) * 0.5))


## Augments triats en aquesta mira.
func zoom_of(id: StringName) -> float:
	var steps := WeaponOptics.zooms(id)
	return 1.0 if steps.is_empty() else float(steps[int(_steps.get(id, 0))])


## Roda del ratolí o creu del comandament: canvia els augments. Cert si l'ha usat.
func handle_input(event: InputEvent) -> bool:
	if _optic.is_empty():
		return false
	var way := 0
	if event.is_action_pressed("scope_zoom_in"):
		way = 1
	elif event.is_action_pressed("scope_zoom_out"):
		way = -1
	return way != 0 and change_zoom(way)


func change_zoom(way: int) -> bool:
	var count := WeaponOptics.zooms(_optic).size()
	if count < 2:
		return false
	var before := int(_steps.get(_optic, 0))
	var after := clampi(before + way, 0, count - 1)
	_steps[_optic] = after
	_reticle.step = after
	if after != before:
		MenuStyle._play_ui(&"hover")
	return true


func _apply_optic() -> void:
	_reticle.optic = _optic
	_reticle.step = int(_steps.get(_optic, 0))
	_reticle.distance = 0
	_measure_left = 0.0
	_thermal.clear()
	_last_look = _look()
	_material.set_shader_parameter("vision", int(WeaponOptics.spec(_optic)["vision"]))
	_material.set_shader_parameter("motion", 0.0 if GameSettings.access[&"reduced_motion"] else 1.0)


func _update_vision(delta: float, on: bool) -> void:
	var vision := int(WeaponOptics.spec(_optic)["vision"])
	_infrared.visible = on and INFRARED_ENERGY.has(vision)
	if _infrared.visible:
		_infrared.light_energy = INFRARED_ENERGY[vision]
	if vision == WeaponOptics.THERMAL and on:
		_thermal.update(delta, _camera)
	else:
		_thermal.clear()


func _look() -> Vector2:
	var forward := -_camera.global_basis.z
	return Vector2(atan2(forward.x, forward.z), asin(clampf(forward.y, -1.0, 1.0)))


func _follow_eye(delta: float) -> void:
	var now := _look()
	var turn := Vector2(angle_difference(_last_look.x, now.x), now.y - _last_look.y)
	_last_look = now
	if GameSettings.access[&"reduced_motion"]:
		_eye = Vector2.ZERO
	else:
		var zoom := 1.0 / maxf(0.05, tan(deg_to_rad(_camera.fov) * 0.5))
		_eye = (_eye + turn * zoom * EYE_LAG).limit_length(EYE_MAX)
		_eye = _eye.lerp(Vector2.ZERO, minf(1.0, delta * EYE_RETURN))
	_material.set_shader_parameter("eye", _eye)


func _measure(delta: float) -> void:
	if not bool(WeaponOptics.spec(_optic).get("rangefinder", false)):
		return
	_measure_left -= delta
	if _measure_left > 0.0:
		return
	_measure_left = RANGEFINDER_STEP
	var from := _camera.global_position
	var query := PhysicsRayQueryParameters3D.create(
		from, from - _camera.global_basis.z * RANGEFINDER_MAX, PlayerAttack.HIT_MASK)
	var body := get_tree().get_first_node_in_group("player") as CollisionObject3D
	if body != null:
		query.exclude = [body.get_rid()]
	var hit := _camera.get_world_3d().direct_space_state.intersect_ray(query)
	_reticle.distance = 0 if hit.is_empty() else roundi(from.distance_to(hit["position"]))
