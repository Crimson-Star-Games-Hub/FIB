class_name WeaponViewmodel
extends Node3D
## Model de l'arma equipada en primera persona.
##
## Es crea com a fill de la càmera del jugador. Mentre hi ha una arma
## equipada, en mostra un model procedural (PBR, com la resta del joc) a la
## part inferior dreta de la vista; quan no n'hi ha cap, s'amaga. Cada arma té
## la seva postura i, en atacar, el model fa una animació (cop de dalt a baix
## per a les armes cos a cos i retrocés per a les armes de foc).

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const WeaponModelLibraryScript := preload("res://scripts/weapon_model_library.gd")
const HeroWeaponLibraryScript := preload("res://scripts/hero_weapon_library.gd")

# --- Postures de repòs (espai de la càmera) --------------------------------

## Postura d'una arma cos a cos: a la dreta, avall i apuntant cap amunt.
const MELEE_REST_POS := Vector3(0.40, -0.52, -0.62)
const MELEE_REST_ROT := Vector3(-0.10, -0.25, 0.26)
## Postura d'una arma a distància: més centrada i apuntant endavant.
const RANGED_REST_POS := Vector3(0.22, -0.24, -0.42)
const RANGED_REST_ROT := Vector3(0.0, -0.06, 0.0)
## Les armes cos a cos es dibuixen una mica més petites perquè no tapin la vista.
const MELEE_SCALE := 0.85
## Postura de repòs pròpia d'algunes armes cos a cos. La barra de ferro és una
## canonada llarga que, amb la postura comuna, s'ajup cap al centre de la vista;
## se separa una mica cap a la dreta perquè no tapi el camp de visió.
const MELEE_REST_OVERRIDES := {
	&"barra_ferro": Vector3(0.48, -0.52, -0.62),
}
## Postura de bloqueig amb una arma cos a cos: l'arma es creua al davant del
## jugador. La interpolació fa que aixecar i baixar la guàrdia sigui suau.
const BLOCK_POS := Vector3(0.18, -0.36, -0.52)
const BLOCK_ROT := Vector3(0.0, -0.35, 1.05)
const BLOCK_LERP := 12.0
## Postura d'apuntar amb una arma de foc: centrada horitzontalment i una mica
## per sota del centre, amb la línia del canó a prop del punt de mira. És el zoom
## d'apuntar (ADS). El model queda més avall i més lluny que abans perquè no tapi
## mitja pantalla, sobretot amb el FOV reduït de l'apuntat.
const AIM_POS := Vector3(0.0, -0.13, -0.42)
const AIM_ROT := Vector3.ZERO
const AIM_LERP := 14.0
## Les armes amb culata s'apunten amb la culata a l'espatlla: més a prop, perquè
## la cantonera quedi darrere de la vista i no la tapi.
const AIM_POS_STOCK := Vector3(0.0, -0.13, -0.29)
const STOCKED_IDS: Array[StringName] = [
	&"mp5", &"ak47", &"m4a1", &"cetme_c", &"mauser_m43", &"dragunov_svd",
	&"winchester_94", &"remington_870",
]
## Postura d'apuntar pròpia. La culata ampla de l'M4 taparia la part de baix de la
## vista, i la mira òptica del Dragunov, que és alta, el punt de mira.
const AIM_POS_OVERRIDES := {
	&"dragunov_svd": Vector3(0.0, -0.172, -0.34),
	&"m4a1": Vector3(0.0, -0.15, -0.25),
}
## Gir de les fulles sobre el seu eix (radians). Van de cantell respecte de la
## càmera i, sense girar-les, només se'n veuria una línia.
const BLADE_SPIN := {&"matxet": 0.95, &"katana": 0.85}
## Postura d'apuntar de la Quitapenas. Com que és una barra llarga, s'inclina cap
## endavant perquè quedi baixa i no sembli flotar.
const THROW_AIM_POS := Vector3(0.12, -0.18, -0.40)
const THROW_AIM_ROT := Vector3(-0.96, -0.10, -0.14)
## Escala del model de la Quitapenas al viewmodel. El model original fa gairebé
## un metre i, a mida real, taparia tota la vista.
const THROW_MODEL_SCALE := 0.82
## Postura mentre s'esprinta: l'arma baixa i s'aparta una mica per no tapar la
## vista. Torna suaument a la postura de repòs en aturar-se.
const SPRINT_POS_OFFSET := Vector3(0.02, -0.14, 0.06)
const SPRINT_ROT_OFFSET := Vector3(-0.28, 0.06, 0.04)
const RELOAD_DOWN_POS := Vector3(0.02, -0.22, 0.08)
const RELOAD_DOWN_ROT := Vector3(-0.62, 0.18, 0.30)
## Capa de render reservada al model en primera persona. La llanterna del
## jugador l'exclou perquè no quedi enlluernada per la seva pròpia llum, que
## neix a tocar de la càmera; la resta de llums del món la continuen il·luminant.
const VIEWMODEL_LAYER_BIT := 1 << 19
## Llum de farciment pròpia del viewmodel: només il·lumina la capa de l'arma
## (màscara de llums) perquè el pavonat i el cuir es vegin fins i tot en les
## zones més fosques del món, sense afectar l'escena ni cremar la fusta clara.
const FILL_ENERGY := 1.1
## Caiguda suau: les culates queden molt més a prop de la llum que el canó.
const FILL_ATTENUATION := 0.3
const FILL_RANGE := 2.5
const FILL_COLOR := Color(1.0, 0.93, 0.82)
const FILL_POS := Vector3(0.15, 0.02, -0.10)

var _sway: Node3D
var _model: Node3D
var _swing: Tween
var _sway_time := 0.0
var _rest_pos := MELEE_REST_POS
var _rest_rot := MELEE_REST_ROT
var _aim_pos := AIM_POS
## Cert mentre el jugador manté el bloqueig amb una arma cos a cos.
var _blocking := false
## Cert mentre el jugador apunta amb una arma de foc (ADS).
var _aiming := false
## Cert si l'arma actual és cos a cos (el bloqueig només val per a aquestes).
var _melee := false
## Cert si l'arma actual és llançable (té una postura d'apuntar pròpia).
var _throwable := false
## Cert mentre es reprodueix l'animació de recàrrega.
var _reloading := false
var _reload_tween: Tween
## Cert mentre el jugador s'ha mogut a l'esprint.
var _sprinting := false


func _ready() -> void:
	_sway = Node3D.new()
	add_child(_sway)
	_model = Node3D.new()
	_sway.add_child(_model)
	_build_fill_light()
	visible = false
	GameState.equipment_changed.connect(_on_equipment_changed)
	refresh()


## Llum suau que només il·lumina la capa del viewmodel. Així les armes fosques no
## desapareixen a les zones sense llum.
func _build_fill_light() -> void:
	var light := OmniLight3D.new()
	light.name = "ViewmodelFill"
	light.position = FILL_POS
	light.light_color = FILL_COLOR
	light.light_energy = FILL_ENERGY
	light.omni_range = FILL_RANGE
	light.omni_attenuation = FILL_ATTENUATION
	light.light_cull_mask = VIEWMODEL_LAYER_BIT
	light.shadow_enabled = false
	add_child(light)


func _process(delta: float) -> void:
	if not visible:
		return
	# Balanceig subtil de repòs perquè l'arma no quedi estàtica a la pantalla.
	_sway_time += delta
	_sway.position = Vector3(
		sin(_sway_time * 1.2) * 0.004,
		sin(_sway_time * 1.9) * 0.004,
		0.0
	)
	_sway.rotation = Vector3(
		sin(_sway_time * 0.8) * 0.010,
		sin(_sway_time * 1.1) * 0.012,
		0.0
	)
	# Postura de repòs, de bloqueig o d'apuntar. No interferim amb l'animació
	# d'atac ni amb la de recàrrega.
	if _model != null and not _reloading and (_swing == null or not _swing.is_running()):
		var weight := minf(
			1.0, delta * (AIM_LERP if _aiming and not _blocking else BLOCK_LERP)
		)
		_model.position = _model.position.lerp(_posture_pos(), weight)
		_model.rotation = _model.rotation.lerp(_posture_rot(), weight)


func _on_equipment_changed(slot: StringName, _id: StringName) -> void:
	if slot == GameState.SLOT_WEAPON:
		refresh()


## Reconstrueix el model segons l'arma equipada (o l'amaga si no n'hi ha).
func refresh() -> void:
	var weapon := GameState.equipped_weapon()
	if _model == null:
		return
	for child in _model.get_children():
		_model.remove_child(child)
		child.queue_free()
	if _swing != null and _swing.is_valid():
		_swing.kill()
	if weapon == null:
		_melee = false
		_throwable = false
		_blocking = false
		_aiming = false
		_reloading = false
		if _reload_tween != null and _reload_tween.is_valid():
			_reload_tween.kill()
		_reload_tween = null
		visible = false
		return
	visible = true
	var melee := Combat.is_melee(weapon)
	_melee = melee
	_throwable = weapon.throwable
	_reloading = false
	if _reload_tween != null and _reload_tween.is_valid():
		_reload_tween.kill()
	_reload_tween = null
	# Un canvi a una arma a distància cancel·la el bloqueig i un canvi a una
	# arma cos a cos cancel·la la postura d'apuntar.
	if not melee:
		_blocking = false
	else:
		_aiming = false
	# Les variants modificades conserven el model de l'arma original.
	var model_id := weapon.model_id()
	# La Quitapenas també creix amunt: dreta al mig de la vista la taparia.
	var upright := melee or _throwable
	_rest_pos = MELEE_REST_POS if upright else RANGED_REST_POS
	_rest_rot = MELEE_REST_ROT if upright else RANGED_REST_ROT
	if melee and MELEE_REST_OVERRIDES.has(model_id):
		_rest_pos = MELEE_REST_OVERRIDES[model_id]
	_aim_pos = AIM_POS_OVERRIDES.get(
		model_id, AIM_POS_STOCK if STOCKED_IDS.has(model_id) else AIM_POS
	)
	_model.position = _rest_pos
	_model.rotation = _rest_rot
	_model.scale = Vector3.ONE * (THROW_MODEL_SCALE if _throwable else MELEE_SCALE if melee else 1.0)
	# Fase C: les armes amb model hero propi (totes les equipables) el fan
	# servir; si en faltés, es manté el model del PSX Mega Pack i, finalment,
	# els constructors procedurals.
	var hero_model := HeroWeaponLibraryScript.make(model_id)
	var pack_model := WeaponModelLibraryScript.make(model_id) if hero_model == null else null
	if hero_model != null:
		hero_model.rotation.y = float(BLADE_SPIN.get(model_id, 0.0))
		_model.add_child(hero_model)
	elif pack_model != null:
		_model.add_child(pack_model)
	else:
		# L'escopeta i l'arc de voltatge no tenen model al pack: continuen sent
		# models procedurals amb materials PBR.
		match String(model_id):
			"escopeta_rovell":
				_build_shotgun(_model)
			"arc_voltage":
				_build_arc(_model)
			_:
				if melee:
					_build_generic_melee(_model)
				else:
					_build_generic_gun(_model)
	if _blocking:
		_model.position = BLOCK_POS
		_model.rotation = BLOCK_ROT
	_apply_viewmodel_layer()


## Activa o desactiva la postura de bloqueig. Només té efecte amb una arma cos
## a cos; les armes a distància no bloquegen.
func set_blocking(on: bool) -> void:
	_blocking = on and _melee


## Cert mentre el viewmodel mostra la postura de bloqueig.
func is_blocking() -> bool:
	return _blocking


## Activa o desactiva la postura d'apuntar (ADS). Val per a qualsevol arma a
## distància, també la Quitapenas; les cos a cos bloquegen en lloc d'apuntar.
func set_aiming(on: bool) -> void:
	_aiming = on and not _melee and not _blocking


## Cert mentre el viewmodel mostra la postura d'apuntar.
func is_aiming() -> bool:
	return _aiming


## Baixa l'arma mentre el jugador s'esprinta.
func set_sprinting(on: bool) -> void:
	_sprinting = on


## Animació curta de recàrrega: l'arma baixa, s'inclina i torna a la postura.
func play_reload(duration: float) -> void:
	if _model == null:
		return
	_reloading = true
	if _reload_tween != null and _reload_tween.is_valid():
		_reload_tween.kill()
	var base_pos := _posture_pos()
	var base_rot := _posture_rot()
	var down_pos := base_pos + RELOAD_DOWN_POS
	var down_rot := base_rot + RELOAD_DOWN_ROT
	_reload_tween = create_tween()
	_reload_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_reload_tween.tween_property(_model, "position", down_pos, 0.16)
	_reload_tween.parallel().tween_property(_model, "rotation", down_rot, 0.16)
	_reload_tween.tween_interval(maxf(0.08, duration - 0.34))
	_reload_tween.tween_property(_model, "position", base_pos, 0.18)
	_reload_tween.parallel().tween_property(_model, "rotation", base_rot, 0.18)
	_reload_tween.tween_callback(func() -> void:
		_reloading = false
	)


## Cancel·la la recàrrega i torna de cop a la postura activa (canvi d'arma).
func cancel_reload() -> void:
	if _reload_tween != null and _reload_tween.is_valid():
		_reload_tween.kill()
	_reload_tween = null
	_reloading = false
	if _model != null:
		_model.position = _posture_pos()
		_model.rotation = _posture_rot()


## Posició de repòs que ha de tenir el model segons la postura activa.
func _posture_pos() -> Vector3:
	if _blocking:
		return BLOCK_POS
	if _aiming:
		return THROW_AIM_POS if _throwable else _aim_pos
	if _sprinting:
		return _rest_pos + SPRINT_POS_OFFSET
	return _rest_pos


## Rotació de repòs que ha de tenir el model segons la postura activa.
func _posture_rot() -> Vector3:
	if _blocking:
		return BLOCK_ROT
	if _aiming:
		return THROW_AIM_ROT if _throwable else AIM_ROT
	if _sprinting:
		return _rest_rot + SPRINT_ROT_OFFSET
	return _rest_rot


## Posa totes les malles del model a la capa del viewmodel perquè la llanterna
## del jugador (que té aquesta capa exclosa) no les enlluerni, i els treu
## l'ombra perquè el model en primera persona no deixi taques estranyes.
func _apply_viewmodel_layer() -> void:
	_apply_layer_recursive(_model)


func _apply_layer_recursive(node: Node) -> void:
	if node is VisualInstance3D:
		var visual := node as VisualInstance3D
		visual.layers = VIEWMODEL_LAYER_BIT
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for child in node.get_children():
		_apply_layer_recursive(child)


## Anima l'arma en atacar. `weapon` pot ser null (llavors es llegeix l'equipada).
func play_attack(weapon: ItemDef = null) -> void:
	if not visible:
		return
	if _blocking:
		return
	if weapon == null:
		weapon = GameState.equipped_weapon()
	if weapon == null:
		return
	if _swing != null and _swing.is_valid():
		_swing.kill()
	var base_pos := _posture_pos()
	var base_rot := _posture_rot()
	_model.position = base_pos
	_model.rotation = base_rot
	_swing = create_tween()
	_swing.set_trans(Tween.TRANS_CUBIC)
	if Combat.is_melee(weapon):
		# Aixecar l'arma i deixar-la caure de cop cap al centre de la vista.
		_swing.tween_property(
			_model, "position", base_pos + Vector3(0.06, 0.10, 0.10), 0.09
		).set_ease(Tween.EASE_OUT)
		_swing.parallel().tween_property(
			_model, "rotation", base_rot + Vector3(0.30, 0.10, 0.36), 0.09
		)
		_swing.tween_property(
			_model, "position", base_pos + Vector3(-0.16, -0.26, -0.26), 0.10
		).set_ease(Tween.EASE_IN)
		_swing.parallel().tween_property(
			_model, "rotation", base_rot + Vector3(-0.60, -0.18, -0.80), 0.10
		)
		_swing.tween_property(_model, "position", base_pos, 0.24).set_ease(Tween.EASE_OUT)
		_swing.parallel().tween_property(_model, "rotation", base_rot, 0.24)
	else:
		# Retrocedir lleugerament l'arma amb cada tret.
		_swing.tween_property(
			_model, "position", base_pos + Vector3(0.0, 0.03, 0.11), 0.05
		).set_ease(Tween.EASE_OUT)
		_swing.parallel().tween_property(
			_model, "rotation", base_rot + Vector3(0.16, 0.0, 0.0), 0.05
		)
		_swing.tween_property(_model, "position", base_pos, 0.16).set_ease(Tween.EASE_OUT)
		_swing.parallel().tween_property(_model, "rotation", base_rot, 0.16)


## Animació de llançament: reculada curta i estirada endavant. Dóna temps a
## veure el gest abans que la Quitapenas es consumeixi i surti el projectil.
func play_throw(weapon: ItemDef = null) -> void:
	if not visible or _blocking:
		return
	if weapon == null:
		weapon = GameState.equipped_weapon()
	if weapon == null:
		return
	if _swing != null and _swing.is_valid():
		_swing.kill()
	var base_pos := _posture_pos()
	var base_rot := _posture_rot()
	_model.position = base_pos
	_model.rotation = base_rot
	_swing = create_tween()
	_swing.set_trans(Tween.TRANS_CUBIC)
	_swing.tween_property(
		_model, "position", base_pos + Vector3(-0.10, 0.08, 0.18), 0.06
	).set_ease(Tween.EASE_OUT)
	_swing.parallel().tween_property(
		_model, "rotation", base_rot + Vector3(0.20, -0.10, 0.10), 0.06
	)
	_swing.tween_property(
		_model, "position", base_pos + Vector3(0.12, 0.02, -0.55), 0.10
	).set_ease(Tween.EASE_IN)
	_swing.parallel().tween_property(
		_model, "rotation", base_rot + Vector3(-0.30, 0.20, -0.15), 0.10
	)
	_swing.tween_property(_model, "position", base_pos, 0.22).set_ease(Tween.EASE_OUT)
	_swing.parallel().tween_property(_model, "rotation", base_rot, 0.22)


# --- Construcció de models -------------------------------------------------

func _mat(color: Color, roughness: float, metallic: float, seed: int) -> StandardMaterial3D:
	return MaterialFactoryScript.make_material(color, roughness, metallic, 0.6, 3.5, seed)


func _add_mesh(
	parent: Node,
	mesh: Mesh,
	pos: Vector3,
	mat: Material,
	rot: Vector3 = Vector3.ZERO,
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	# L'arma en primera persona no projecta ombra (evita taques estranyes).
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _cyl(top: float, bottom: float, height: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = 20
	return c


func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b


## Escopeta de canó doble amb culata de fusta.
func _build_shotgun(parent: Node) -> void:
	var metal := _mat(Color(0.14, 0.13, 0.12), 0.45, 0.8, 131)
	var rust := _mat(Color(0.34, 0.16, 0.09), 0.85, 0.3, 132)
	var wood := _mat(Color(0.30, 0.18, 0.09), 0.55, 0.0, 133)
	# Canons.
	for x in [-0.016, 0.016]:
		_add_mesh(parent, _cyl(0.018, 0.018, 0.62), Vector3(x, 0.020, -0.33), metal, Vector3(PI * 0.5, 0, 0))
	# Caixa de mecanismes i guarda mà.
	_add_mesh(parent, _box(Vector3(0.075, 0.075, 0.22)), Vector3(0, 0.010, -0.10), metal)
	_add_mesh(parent, _box(Vector3(0.080, 0.060, 0.16)), Vector3(0, -0.010, 0.02), rust)
	# Corredora (pump).
	_add_mesh(parent, _box(Vector3(0.070, 0.055, 0.13)), Vector3(0, -0.025, -0.28), wood)
	# Culata.
	_add_mesh(parent, _box(Vector3(0.070, 0.115, 0.30)), Vector3(0, -0.055, 0.20), wood, Vector3(-0.18, 0, 0))


## Arc de voltatge amb anells lluminosos.
func _build_arc(parent: Node) -> void:
	var metal := _mat(Color(0.16, 0.17, 0.18), 0.4, 0.9, 141)
	var glow := MaterialFactoryScript.make_material(Color(0.30, 0.80, 1.0), 0.3, 0.2, 0.4, 3.0, 142)
	glow.emission_enabled = true
	glow.emission = Color(0.35, 0.85, 1.0)
	glow.emission_energy_multiplier = 2.2
	_add_mesh(parent, _cyl(0.020, 0.024, 0.70), Vector3(0, 0.02, -0.22), metal, Vector3(PI * 0.5, 0, 0))
	for i in range(4):
		_add_mesh(parent, _cyl(0.032, 0.032, 0.022), Vector3(0, 0.02, -0.10 - float(i) * 0.12), glow, Vector3(PI * 0.5, 0, 0))
	# Empunyadura.
	_add_mesh(parent, _box(Vector3(0.042, 0.13, 0.065)), Vector3(0, -0.08, 0.02), metal, Vector3(0.22, 0, 0))
	# Dues pues a la punta.
	for x in [-0.026, 0.026]:
		_add_mesh(parent, _cyl(0.006, 0.004, 0.10), Vector3(x, 0.02, -0.60), glow, Vector3(PI * 0.5, 0, 0))


func _build_generic_melee(parent: Node) -> void:
	var mat := _mat(Color(0.25, 0.23, 0.20), 0.6, 0.5, 151)
	_add_mesh(parent, _cyl(0.030, 0.025, 0.80), Vector3(0, 0.25, 0), mat)


func _build_generic_gun(parent: Node) -> void:
	var mat := _mat(Color(0.14, 0.14, 0.15), 0.4, 0.85, 152)
	_add_mesh(parent, _box(Vector3(0.06, 0.07, 0.40)), Vector3(0, 0.0, -0.18), mat)
