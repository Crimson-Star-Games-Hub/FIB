class_name MutantDog
extends Enemy
## Gos mutant del clavegueram i del búnquer: quadrúpede hostil amb model
## realista animat (`MutantDogModel`, MakeHuman no: malla i esquelet de Tripo +
## animacions de Blender). Reaprofita la salut, el mal, les recompenses, la
## navegació i la barra de vida d'`Enemy`.
##
## Animacions: `Idle` en repòs, `Walk`/`Run` en perseguir (la velocitat
## real de l'actor sincronitza el ritme), `Attack` en mossegar, `Hit` en rebre
## mal i `Death` en morir (el cadàver queda tombat a terra i es conserva entre
## escenes amb `GameState.dead_enemies`).

## Posició del llum tènue vermell dels ulls respecte de l'actor.
const EYE_GLOW_POS := Vector3(0.0, 0.86, -0.66)
const EYE_GLOW_COLOR := Color(1.0, 0.22, 0.08)
const EYE_GLOW_ENERGY := 0.34
const EYE_GLOW_RANGE := 2.1
## Alçada de la barra de salut sobre el llom del gos (~0,94 m d'alçada).
const DOG_BAR_HEIGHT := 1.22

const DogPack := preload("res://scripts/dog_pack.gd")
## Rapidesa de gir (part que en recupera per segon).
const TURN_SPEED := 11.0
## Alçada del jugador que mira.
const LOOK_HEIGHT := 1.3

var _dog_model: MutantDogModel
var _pack := DogPack.new(self)
var _last_yaw := 0.0
var _eye_glow: OmniLight3D


## Els gossos no porten mai Vaines a sobre: les Vaines són només dels humans.
## Reaprofita `Enemy.setup()` però força la recompensa monetària a zero.
func setup(
	p_name: String,
	max_hp: float,
	p_attack_damage: float,
	p_attack_type: StringName,
	p_xp: int,
	_p_vaines: int,
	resistances: Dictionary = {},
) -> void:
	super.setup(p_name, max_hp, p_attack_damage, p_attack_type, p_xp, 0, resistances)


## Supervivència que cal per esquarterar-lo, i per treure'n el doble de carn.
const BUTCHER_MIN := 10
const BUTCHER_GOOD := 25

## Un gos mutant deixa sobretot cuir i ferralla, no el botí humà genèric.
func corpse_loot_table() -> Array:
	return [&"cuir", &"ferralla", &"ferro_vell"]


## Qui sap de criatures en treu carn aprofitable, sempre.
func corpse_sure_loot() -> Array:
	var gs := _game_state()
	var survival := int(gs.call("get_attribute", Attribute.SUPERVIVENCIA)) if gs != null else 0
	if survival < BUTCHER_MIN:
		return []
	return [{"id": &"filets", "count": 2 if survival >= BUTCHER_GOOD else 1},
		{"id": &"cuir", "count": 1}]


func _ready() -> void:
	# Un gos mutant no et detecta a través de parets, mobles ni portes: així
	# es pot passar ajupit i a cobert sense que tota la zona s'activi alhora.
	aggro_needs_sight = true
	super._ready()


func _build_collision() -> void:
	# Cos baix i allargat: els bigotis d'evasió han de mirar a aquesta alçada
	# per detectar caixes baixes, barrils i vorades que un cilindre alt veuria
	# per sobre i acabaria travessant.
	body_height = 1.0
	body_radius = 0.36
	# El collider del gos és allargat (1,55 m de llarg): el bigoti per pujar
	# esglaons ha d'arribar més enllà de la distància a la cara quan el gos hi
	# arriba de biaix (fins ~1,5 m en angles de fins a 60°). La pujada només
	# s'activa quan el collider ja toca l'obstacle (`STEP_CONTACT_PROBE`).
	step_probe_distance = 1.6
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.72, 0.9, 1.55)
	shape.shape = box
	shape.position = Vector3(0, 0.55, 0)
	add_child(shape)


func _build_visuals() -> void:
	_dog_model = MutantDogModel.new()
	_dog_model.name = "DogModel"
	add_child(_dog_model)
	_dog_model.setup()
	_eye_glow = OmniLight3D.new()
	_eye_glow.name = "EyeGlow"
	_eye_glow.position = EYE_GLOW_POS
	_eye_glow.light_color = EYE_GLOW_COLOR
	_eye_glow.light_energy = EYE_GLOW_ENERGY
	_eye_glow.omni_range = EYE_GLOW_RANGE
	_eye_glow.shadow_enabled = false
	add_child(_eye_glow)


## Reacció visible/sonora a l'estat d'alerta: el gos atura la patrulla, les
## orelles i el cap es mantenen atents (Idle més viu), els ulls s'encenen en
## ambre i deixa un gruny suau perquè el jugador sàpiga que l'ha sentit.
func _on_alert_changed(alerted: bool) -> void:
	if _dog_model != null:
		_dog_model.set_alerted(alerted)
	if alerted and not _dead:
		AudioDirector.play_dog_alert(global_position)
		SoundCues.notify(self, "Un gos gruny", global_position)
		_update_eye_glow()


func _update_eye_glow() -> void:
	if _eye_glow == null:
		return
	if _dead:
		return
	if is_in_combat():
		_eye_glow.light_color = Color(1.0, 0.22, 0.08)
		_eye_glow.light_energy = EYE_GLOW_ENERGY * 1.8
	elif is_alerted():
		var t := float(Time.get_ticks_msec()) * 0.001
		_eye_glow.light_color = Color(1.0, 0.48, 0.12)
		_eye_glow.light_energy = EYE_GLOW_ENERGY * (1.45 + 0.35 * sin(t * 8.0))
	else:
		_eye_glow.light_color = EYE_GLOW_COLOR
		_eye_glow.light_energy = EYE_GLOW_ENERGY


func _build_health_bar() -> void:
	super._build_health_bar()
	if _bar_root != null:
		_bar_root.position = Vector3(0, DOG_BAR_HEIGHT, 0)


## En rebre mal es reprodueix la sotragada (`Hit`) i el so de criatura ferida
## ja el posa `Enemy._on_damaged`. Si el cop és mortal no cal encadenar Hit:
## el `Death` posterior ja fa tota la caiguda.
func _on_damaged(applied: float, dtype: StringName) -> void:
	super._on_damaged(applied, dtype)
	if health != null and not _pack.on_hit(applied, health.max_hp()):
		return
	if _dog_model != null and health != null and health.current_hp() > 0.0:
		_dog_model.play_hit()


## El gos no fa el crit genèric de criatura: té un udol propi amb variació.
func _play_hurt_sound() -> void:
	AudioDirector.play_dog_hurt(global_position)


## Salta i rugeix; el mal arriba quan tanca la boca (`dog_pack.gd`).
func _begin_attack() -> void:
	_show_attack()
	_pack.begin_bite()


func _show_attack() -> void:
	if _dog_model != null and not _dead:
		_dog_model.play_attack()
	AudioDirector.play_dog_attack(global_position)


## En atacar el gos mossega: reprodueix `Attack` i el rugit del clip de so, si
## el salt no els ha fet sentir ja.
func _deal_damage_to_player() -> void:
	if _dog_model == null or _dog_model.current_animation() != MutantDogModel.ANIM_ATTACK:
		_show_attack()
	super._deal_damage_to_player()


func _fight_own_way(delta: float, desired: Vector3, dist: float, level: bool) -> bool:
	return _pack.tick(delta, _player, desired, dist, level)


func _face(dir: Vector3, delta: float) -> void:
	turn_towards(dir, TURN_SPEED * delta)


func _physics_process(delta: float) -> void:
	var was_fighting := is_in_combat()
	super._physics_process(delta)
	if not is_in_combat():
		_pack.leave()
	elif not was_fighting and _player != null:
		_pack.call_others(_player.global_position)
	if _dog_model != null and not _dead:
		var speed := Vector2(velocity.x, velocity.z).length()
		var yaw_rate := wrapf(rotation.y - _last_yaw, -PI, PI) / maxf(delta, 0.001)
		_last_yaw = rotation.y
		_dog_model.update_locomotion(speed, yaw_rate)
		_dog_model.look_at_point(_look_point())
		_update_eye_glow()


## Punt que mira: a tu quan et persegueix, o d'on ve el soroll.
func _look_point() -> Variant:
	if is_in_combat() and is_instance_valid(_player):
		return _player.global_position + Vector3.UP * LOOK_HEIGHT
	if is_alerted() and not _perception.arrived:
		return _perception.last_known + Vector3.UP * 0.8
	return null


## El model animat ja té el seu propi feedback de colp (`Hit`); no cal canviar
## el color d'un material procedural que no existeix.
func _apply_flash() -> void:
	pass


## En morir, el cadàver animat queda tombat amb la pose final de `Death` (o
## directament en la pose final si es reconstrueix en carregar l'escena).
func _apply_corpse_pose() -> void:
	if _eye_glow != null:
		_eye_glow.visible = false
	if _dog_model != null and _dog_model.is_built():
		if spawn_as_corpse:
			_dog_model.show_death_pose()
		else:
			_dog_model.play_death()
	else:
		super._apply_corpse_pose()


## Model animat intern (per a proves i diagnòstic).
func dog_model() -> MutantDogModel:
	return _dog_model
