class_name Sentinel
extends Enemy
## Sentinella elèctrica: una màquina de vigilància que ronda a poc a poc.
##
## És el contrari del gos. No corre ni mossega: quan et veu, s'atura, carrega
## l'ull i descarrega de lluny. La càrrega es veu i se sent, i es pot evitar
## posant alguna cosa sòlida al mig o tallant-la amb un cop prou fort.
## La patrulla, l'oïda, la cerca i el cadàver són els d'`Enemy`.

const HP := 95.0
const DAMAGE := 22.0
const XP := 45
## Abast de la descàrrega i radi en què et veu en calma.
const SHOT_RANGE := 13.0
const SIGHT_RANGE := 13.0
const HEARING := 9.0
## Molt més lenta que el jugador: se'n pot fugir sempre.
const PURSUIT_SPEED := 2.4
const PATROL_SPEED := 0.9
## Segons que l'ull s'encén abans de disparar, i descans després.
const CHARGE_TIME := 1.15
const COOLDOWN := 2.3
## Mal d'un sol cop que li talla la càrrega.
const INTERRUPT_DAMAGE := 14.0
## Xapa gruixuda: el plom i els cops hi entren menys; el Rovell, no.
const PLATING := {Attribute.PLOM: 12, Attribute.VIOLENCIA: 8, Attribute.VOLTAGE: 40}
const LOOT_BATTERIES := 2

const SHOT_SOUND := "res://assets/Sounds/Guns/electro_sniper.mp3"
const ARC_COLOR := Color(0.45, 0.78, 1.0)
## Marge de l'abast mentre carrega: fer un pas enrere no en salva.
const SHOT_SLACK := 1.1
const EYE_HEIGHT := 1.62
const ARC_TIME := 0.16
const ARC_SEGMENTS := 7
const ARC_JITTER := 0.16
const CHARGE_GLOW := 7.0
const FINS := 10
## Inclinació dels nervis perquè segueixin el faldó.
const FIN_LEAN := 0.213

var _charge := -1.0
var _eye_light: OmniLight3D


func _init() -> void:
	setup("Sentinella", HP, DAMAGE, Attribute.VOLTAGE, XP, 0, PLATING)
	enemy_id = &"sentinella"
	is_robot = true
	chase_speed = PURSUIT_SPEED
	patrol_speed = PATROL_SPEED
	attack_range = SHOT_RANGE
	attack_cooldown = COOLDOWN
	aggro_range = SIGHT_RANGE
	aggro_needs_sight = true
	hearing_range = HEARING
	_eye_normal_color = ARC_COLOR


func _ready() -> void:
	super()
	if spawn_as_corpse:
		return
	_eye_light = OmniLight3D.new()
	_eye_light.light_color = ARC_COLOR
	_eye_light.omni_range = 4.0
	_eye_light.light_energy = 0.5
	_eye_light.position = Vector3(0.0, EYE_HEIGHT, -0.62)
	add_child(_eye_light)
	_apply_flash()


## Faldó amb nervis, tors que s'eixampla, espatlles amb dos aïllants i un cap
## baix amb l'ull encastat en una visera.
func _build_visuals() -> void:
	_body_mat = MaterialFactoryScript.make_material(BODY, 0.42, 0.55, 1.2, 2.0, 100)
	_eye_mat = _make_mat(ARC_COLOR, 0.0, 0.3, true)
	var gold := MaterialFactoryScript.make_gold(GOLD_DIM, 0.42)
	var iron := MaterialFactoryScript.make_metal(Color(0.20, 0.19, 0.18), 0.6, 612)
	_add_mesh(_cone_mesh(0.40, 0.46, 0.10), Vector3(0, 0.07, 0), iron)
	_add_mesh(_cone_mesh(0.25, 0.41, 0.74), Vector3(0, 0.47, 0), _body_mat)
	for i in range(FINS):
		var angle := TAU * float(i) / FINS
		var fin := BoxMesh.new()
		fin.size = Vector3(0.028, 0.70, 0.05)
		var node := _add_mesh(fin, Vector3(sin(angle) * 0.335, 0.47, cos(angle) * 0.335), gold)
		node.rotation = Vector3(-FIN_LEAN, angle, 0.0)
	_add_mesh(_cone_mesh(0.28, 0.28, 0.06), Vector3(0, 0.86, 0), gold)
	_add_mesh(_cone_mesh(0.36, 0.25, 0.48), Vector3(0, 1.12, 0), _body_mat)
	_add_mesh(_cone_mesh(0.30, 0.38, 0.07), Vector3(0, 1.39, 0), gold)
	for side: float in [-1.0, 1.0]:
		for ring in range(3):
			_add_mesh(_cone_mesh(0.055, 0.075, 0.05),
				Vector3(side * 0.31, 1.46 + float(ring) * 0.07, 0.04), iron)
		_add_mesh(_sphere_mesh(0.045), Vector3(side * 0.31, 1.68, 0.04), gold)
	_add_mesh(_cone_mesh(0.19, 0.22, 0.34), Vector3(0, 1.58, 0), _body_mat)
	_add_mesh(_cone_mesh(0.07, 0.20, 0.13), Vector3(0, 1.815, 0), gold)
	var visor := TorusMesh.new()
	visor.inner_radius = 0.065
	visor.outer_radius = 0.105
	_add_mesh(visor, Vector3(0, EYE_HEIGHT, -0.20), gold).rotation.x = PI * 0.5
	_add_mesh(_sphere_mesh(0.07), Vector3(0, EYE_HEIGHT, -0.19), _eye_mat)


func _cone_mesh(top: float, bottom: float, height: float) -> CylinderMesh:
	var mesh := _cyl_mesh(bottom, height)
	mesh.top_radius = top
	return mesh


func corpse_loot_table() -> Array:
	return [&"ferralla", &"ferro_vell", &"plastic"]


func corpse_sure_loot() -> Array:
	return [{"id": &"bateria", "count": LOOT_BATTERIES},
		{"id": &"nucli_sentinella", "count": 1}]


func is_charging() -> bool:
	return _charge >= 0.0


func _physics_process(delta: float) -> void:
	if not is_charging() or _dead:
		super(delta)
		return
	var gs := _game_state()
	if gs != null and bool(gs.get("modal_open")):
		return
	if not is_instance_valid(_player) or _player_is_invisible():
		_stop_charge()
		return
	velocity = Vector3.ZERO
	_hit_flash = maxf(0.0, _hit_flash - delta * 4.0)
	_face_point(_player.global_position)
	_charge += delta
	_set_glow(_charge / CHARGE_TIME)
	if _charge >= CHARGE_TIME:
		_discharge()
	_update_bar_billboard()


## L'alçada no la protegeix ni et protegeix: dispara, no pega.
func _height_in_reach(_rise: float, _dist: float, _delta: float) -> bool:
	return true


## `Enemy` crida això quan et té a l'abast: aquí només comença a carregar.
func _deal_damage_to_player() -> void:
	_charge = 0.0
	AudioDirector.play_3d(SHOT_SOUND, global_position, -20.0, 1.7, 7.0)
	SoundCues.notify(self, "%s carrega" % display_name, global_position)


## Només toca si en acabar la càrrega encara et té a tir.
func _discharge() -> void:
	_stop_charge()
	_attack_timer = attack_cooldown
	var target := _player.global_position + Vector3(0.0, 1.0, 0.0)
	AudioDirector.play_3d(SHOT_SOUND, global_position, -7.0, 1.0, 10.0)
	if global_position.distance_to(_player.global_position) <= attack_range * SHOT_SLACK \
			and has_line_of_sight_to_player():
		_show_arc(target)
		super._deal_damage_to_player()


func _stop_charge() -> void:
	_charge = -1.0
	_set_glow(0.0)


func take_damage(damage_type: StringName, base_amount: float) -> float:
	var applied := super(damage_type, base_amount)
	if is_charging() and applied >= INTERRUPT_DAMAGE:
		_stop_charge()
		_attack_timer = attack_cooldown * 0.5
	return applied


func become_corpse() -> void:
	_charge = -1.0
	super()
	if _eye_light != null:
		_eye_light.visible = false
	if _eye_mat != null:
		_eye_mat.emission_energy_multiplier = 0.02


func _set_glow(ratio: float) -> void:
	var t := clampf(ratio, 0.0, 1.0)
	_eye_normal_energy = lerpf(2.2, CHARGE_GLOW, t)
	_apply_flash()
	if _eye_light != null:
		_eye_light.light_energy = lerpf(0.5, 4.0, t)


## Llampec trencat de l'ull a l'objectiu, que s'esvaeix sol.
func _show_arc(target: Vector3) -> void:
	if not is_inside_tree():
		return
	var from := global_position - global_basis.z * 0.3 + Vector3(0.0, EYE_HEIGHT, 0.0)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = _eye_normal_color
	mat.emission_enabled = true
	mat.emission = _eye_normal_color
	mat.emission_energy_multiplier = minf(4.0 * HdrEmissives.scale, HdrEmissives.MAX_HDR_ENERGY)
	var arc := Node3D.new()
	arc.name = "Descarrega"
	arc.top_level = true
	add_child(arc)
	arc.global_transform = Transform3D.IDENTITY
	var last := from
	for i in range(1, ARC_SEGMENTS + 1):
		var point := from.lerp(target, float(i) / ARC_SEGMENTS)
		if i < ARC_SEGMENTS:
			point += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * ARC_JITTER
		_arc_piece(arc, last, point, mat)
		last = point
	var tween := create_tween()
	tween.tween_interval(ARC_TIME)
	tween.tween_callback(arc.queue_free)


func _arc_piece(arc: Node3D, a: Vector3, b: Vector3, mat: Material) -> void:
	if a.distance_to(b) < 0.02:
		return
	var piece := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.03, 0.03, a.distance_to(b))
	piece.mesh = box
	piece.material_override = mat
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	arc.add_child(piece)
	var up := Vector3.RIGHT if absf((b - a).normalized().y) > 0.95 else Vector3.UP
	piece.look_at_from_position((a + b) * 0.5, b, up)
