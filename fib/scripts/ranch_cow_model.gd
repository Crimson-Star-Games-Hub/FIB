class_name RanchCowModel
extends Node3D
## Model animat de la **vaca** de la casa ranchera de Paco.
##
## Envolta el GLB `assets/models/creatures/cow.glb` (malla orgànica de Blender
## amb esquelet de 22 ossos, 4 animacions i textures PBR incrustades: pell,
## banya, peülla, morro/ubra, nas i ull). El model mira cap a -Z en importar
## (cap a +Y de Blender), així que no cal girar-lo.
## Accions:
##   - `Idle` (bucle): respiració, balanceig, cua, orelles i mirades del cap.
##   - `Walk` (bucle): pas lent de vaca en quatre temps; la velocitat ajusta la
##     reproducció.
##   - `Graze` (bucle): baixa el cap, pasta, mastega i el torna a pujar.
##   - `Death` (un sol cop): tambaleig, potes que cedeixen i caiguda de costat;
##     la pose final es manté fixa.

const MODEL_PATH := "res://assets/models/creatures/cow.glb"
const MODEL_SCALE := 0.95
const ANIM_IDLE := &"Idle"
const ANIM_WALK := &"Walk"
const ANIM_GRAZE := &"Graze"
const ANIM_DEATH := &"Death"
const LOOP_ANIMS: Array[StringName] = [ANIM_IDLE, ANIM_WALK, ANIM_GRAZE]
const ONE_SHOT_ANIMS: Array[StringName] = [ANIM_DEATH]
const ALL_ANIMS: Array[StringName] = [ANIM_IDLE, ANIM_WALK, ANIM_GRAZE, ANIM_DEATH]
const WALK_SPEED_REF := 0.75
const BLEND_TIME := 0.25
const ACTION_BLEND := 0.12
const DEATH_HOLD_MARGIN := 0.04

var _model: Node3D
var _animation_player: AnimationPlayer
var _skeleton: Skeleton3D
var _mesh_instances: Array[MeshInstance3D] = []
var _built := false
var _dead := false
var _current_loop: StringName = &""


func _ready() -> void:
	setup()


## Carrega el GLB i deixa l'animació `Idle` en marxa. És idempotent.
func setup() -> void:
	if _built:
		return
	_built = true
	var packed := load(MODEL_PATH) as PackedScene
	if packed == null:
		push_warning("RanchCowModel: no s'ha pogut carregar %s" % MODEL_PATH)
		return
	_model = packed.instantiate() as Node3D
	if _model == null:
		return
	_model.name = "CowVisual"
	_model.scale = Vector3.ONE * MODEL_SCALE
	add_child(_model)
	_animation_player = _find_animation_player(_model)
	_skeleton = _find_skeleton(_model)
	_collect_meshes(_model)
	for mi in _mesh_instances:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_prepare_materials(mi)
	if _animation_player != null:
		for anim_name in LOOP_ANIMS:
			if _animation_player.has_animation(String(anim_name)):
				var anim := _animation_player.get_animation(String(anim_name))
				if anim != null:
					anim.loop_mode = Animation.LOOP_LINEAR
		if _animation_player.has_animation(String(ANIM_DEATH)):
			var death := _animation_player.get_animation(String(ANIM_DEATH))
			if death != null:
				death.loop_mode = Animation.LOOP_NONE
		if not _animation_player.animation_finished.is_connected(_on_animation_finished):
			_animation_player.animation_finished.connect(_on_animation_finished)
		_play_loop(ANIM_IDLE, 1.0)


func _prepare_materials(mi: MeshInstance3D) -> void:
	if mi.mesh == null:
		return
	for i in range(mi.mesh.get_surface_count()):
		var mat := mi.get_active_material(i)
		if mat is BaseMaterial3D:
			var bm := mat as BaseMaterial3D
			bm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
			if bm is StandardMaterial3D:
				var sm := bm as StandardMaterial3D
				if sm.normal_texture != null:
					sm.normal_enabled = true
					sm.normal_scale = 1.0
				# El pèl de la pell de la vaca es projecta en triplanar (espai
				# local): la textura periòdica és contínua per tot el cos, cua,
				# orelles i potes encara que la malla provingui d'un Remesh Voxel.
				if sm.resource_name == "MAT_CowHide":
					sm.uv1_triplanar = true
					sm.uv1_triplanar_sharpness = 2.0
					sm.uv1_scale = Vector3(0.38, 0.38, 0.38)
					sm.uv1_offset = Vector3(0.12, 0.10, 0.12)


# --- Consultes (també per a proves) -----------------------------------------

func is_built() -> bool:
	return _built and _model != null


func is_dead() -> bool:
	return _dead


func skeleton() -> Skeleton3D:
	return _skeleton


func animation_player() -> AnimationPlayer:
	return _animation_player


func current_animation() -> StringName:
	if _animation_player == null:
		return &""
	var cur := _animation_player.current_animation
	# En pausar la pose final de Death `current_animation` es buida però
	# `assigned_animation` conserva el clip que deixa la pose aplicada.
	if cur.is_empty():
		cur = _animation_player.assigned_animation
	return StringName(cur)


func has_all_animations() -> bool:
	if _animation_player == null:
		return false
	for anim_name in ALL_ANIMS:
		if not _animation_player.has_animation(String(anim_name)):
			return false
	return true


func animation_names() -> Array[StringName]:
	var out: Array[StringName] = []
	if _animation_player == null:
		return out
	for anim in _animation_player.get_animation_list():
		out.append(StringName(anim))
	return out


# --- Control d'animacions ----------------------------------------------------

func play_idle() -> void:
	if _dead:
		return
	_play_loop(ANIM_IDLE, 1.0)


func play_graze() -> void:
	if _dead:
		return
	_play_loop(ANIM_GRAZE, 1.0)


func play_walk(speed: float = WALK_SPEED_REF) -> void:
	if _dead:
		return
	_play_loop(ANIM_WALK, clampf(speed / WALK_SPEED_REF, 0.65, 1.35))


func update_locomotion(speed: float) -> void:
	if _dead:
		return
	if speed >= 0.15:
		play_walk(speed)
	else:
		play_idle()


## Reprodueix la caiguda mortal (un sol cop) i fixa la pose final a terra.
func play_death() -> void:
	if _dead:
		return
	_dead = true
	_current_loop = &""
	if _animation_player == null or not _animation_player.has_animation(String(ANIM_DEATH)):
		return
	_animation_player.speed_scale = 1.0
	_animation_player.play(String(ANIM_DEATH), ACTION_BLEND)
	_animation_player.seek(0.0, true)


## Deixa directament la pose final de `Death` (per a un cadàver ja mort).
func show_death_pose() -> void:
	_dead = true
	_hold_death_pose()


func _hold_death_pose() -> void:
	if _animation_player == null or not _animation_player.has_animation(String(ANIM_DEATH)):
		return
	_current_loop = &""
	_animation_player.speed_scale = 1.0
	_animation_player.play(String(ANIM_DEATH))
	var anim := _animation_player.get_animation(String(ANIM_DEATH))
	var hold_time := maxf(0.0, anim.length - DEATH_HOLD_MARGIN)
	_animation_player.seek(hold_time, true)
	_animation_player.pause()


func _play_loop(anim_name: StringName, speed_scale: float) -> void:
	if _animation_player == null or _dead or not _animation_player.has_animation(String(anim_name)):
		return
	if _current_loop == anim_name and _animation_player.is_playing() \
			and String(_animation_player.current_animation) == String(anim_name):
		_animation_player.speed_scale = speed_scale
		return
	_current_loop = anim_name
	_animation_player.speed_scale = speed_scale
	_animation_player.play(String(anim_name), BLEND_TIME)


func _on_animation_finished(anim_name: StringName) -> void:
	if anim_name == ANIM_DEATH:
		_dead = true
		_hold_death_pose()


# --- Utilitats de nodes ------------------------------------------------------

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var found := _find_skeleton(child)
		if found != null:
			return found
	return null


func _collect_meshes(node: Node) -> void:
	if node is MeshInstance3D:
		_mesh_instances.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes(child)
