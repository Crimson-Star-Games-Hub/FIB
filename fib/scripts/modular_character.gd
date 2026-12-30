class_name ModularCharacter
extends Node3D
## Personatge modular realista (MakeHuman/MPFB2 + Blender): cos base en roba
## interior + una peça de dalt i una de baix intercanviables, amb el mateix
## esquelet (`game_engine`, 52 ossos) i animacions `Idle`/`Walk` incrustades.
##
## Cada peça de roba és un GLB separat amb el mateix esquelet; en adjuntar-la,
## les seves malles passen a seguir directament l'esquelet del cos (els ossos
## coincideixen per nom, ordre i repòs), sense copiar cap pose. Així qualsevol
## part de dalt es pot combinar amb qualsevol de baix, i treure'n una deixa el
## personatge en roba interior. Els NPCs i la previsualització del jugador fan servir aquest
## mateix node.

## Els blens són targetes soltes: el LOD normal els esborraria massa aviat.
const HAIR_LOD_BIAS := 2.5
## Pes de la forma de cara: a 1,0 els trets semblen una caricatura.
const FACE_SHAPE_STRENGTH := 0.5
const BASE_MALE := "res://assets/models/characters/base_male.glb"
const BASE_FEMALE := "res://assets/models/characters/base_female.glb"
## Desplaçament vertical de les malles del cos i la roba perquè les soles dels
## peus quedin just sobre el terra (el GLB base té les soles 2,52 cm per sota
## de l'origen del node). S'aplica al node arrel de cada GLB, de manera que
## l'origen del `ModularCharacter` continua marcant el terra.
const FOOT_GROUND_OFFSET := 0.0251915
## Nom del fitxer dins `garments/male/` o `garments/female/`.
const GARMENT_PATHS := {
	&"top_tshirt": "top_tshirt.glb",
	&"top_shirt": "top_shirt.glb",
	&"top_jacket": "top_jacket.glb",
	&"top_turtleneck": "top_turtleneck.glb",
	&"bottom_trousers": "bottom_trousers.glb",
	&"bottom_jeans": "bottom_jeans.glb",
	&"bottom_workpants": "bottom_workpants.glb",
	&"bottom_shorts": "bottom_shorts.glb",
	&"top_tshirt_torn": "top_tshirt_torn.glb",
	&"top_shirt_torn": "top_shirt_torn.glb",
	&"top_militar": "top_militar.glb",
	&"top_leather": "top_leather.glb",
	&"top_doctor_coat": "top_doctor_coat.glb",
	&"top_coat_worn": "top_coat_worn.glb",
	&"bottom_jeans_torn": "bottom_jeans_torn.glb",
	&"bottom_militar": "bottom_militar.glb",
	&"top_sweater": "top_sweater.glb",
	&"top_boho": "top_boho.glb",
	&"top_suit": "top_suit.glb",
	&"top_fisherman": "top_fisherman.glb",
	&"bottom_trousers_alt": "bottom_trousers_alt.glb",
	&"bottom_jeans_alt": "bottom_jeans_alt.glb",
	&"bottom_shorts_jeans": "bottom_shorts_jeans.glb",
}
const DETAIL_RANGES := {"Eyelashes": 10.0, "Eyebrows": 18.0, "Eyes": 28.0}
const SLOT_TOP := &"top"
const SLOT_BOTTOM := &"bottom"

var gender: StringName = &"home"
var skin_tone: int = 0
var hair_style: int = 0
var hair_tone: int = 0
var beard_style: int = 0
var beard_tone: int = 0
var face_shape: int = 0
var age: int = 1
var scar: int = 0
var outfit_zone: String = ""
var top_item: StringName = &""
var bottom_item: StringName = &""

var _base_root: Node3D
var _skeleton: Skeleton3D
var _animation_player: AnimationPlayer
var _animator = null
var _garments: Dictionary = {}
var _built := false
## Cada quants fotogrames es refresca la postura (1 = sempre). El fa pujar
## `NpcLod` quan el personatge és lluny.
var _pose_step := 1
## Parpelleig i boca.
var _face: CharacterFace
## Peus al terra i mirada.
var _presence: CharacterPresence
var _pose_tick := 0
var _pose_acc := 0.0

## GLB ja carregats (cossos i roba). Sense això, cada personatge nou podia
## tornar a llegir del disc una peça que ningú no feia servir en aquell moment.
static var _scene_cache: Dictionary = {}


func _init() -> void:
	# Ha de processar-se després de l'AnimationPlayer fill per poder aplicar-hi
	# la capa procedural (`CharacterAnimator`) sobre la pose del clip.
	# Una `process_priority` més alta s'executa més tard que l'AnimationPlayer (0).
	process_priority = 100


func _ready() -> void:
	# Si algú el crea i l'afegeix sense setup previ, surt un cos base sense
	# processar fins que setup() l'activi. Si setup() ja s'ha cridat abans de
	# _ready (per exemple des d'un script de prova), no li apaguem el procés.
	if not _built:
		set_process(false)


func _process(delta: float) -> void:
	if _pose_step > 1:
		_pose_acc += delta
		_pose_tick += 1
		if _pose_tick % _pose_step != 0:
			return
		delta = _pose_acc
		_pose_acc = 0.0
		if _animation_player != null:
			_animation_player.advance(delta)
	if _presence != null:
		_presence.restore()
	if _animator != null and _skeleton != null:
		_animator.advance(delta)
		_animator.apply_to(_skeleton)
	if _pose_step > 1:
		return
	var dead: bool = _animator != null and _animator.is_dead()
	if _presence != null and not dead:
		_presence.apply(delta)
		if _animator != null:
			_animator.refresh_weapon()
	if _face != null:
		_face.update(delta, _animator != null and _animator.is_talking(), dead,
			VoiceMouth.level() if _presence != null and _presence.voiced else -1.0)


## Refresca la postura només cada `step` fotogrames, amb el temps acumulat: el
## personatge es mou a la mateixa velocitat, amb menys passos.
func set_pose_step(step: int) -> void:
	step = maxi(step, 1)
	if step == _pose_step:
		return
	_pose_step = step
	_pose_acc = 0.0
	_pose_tick = int(get_instance_id() % step)
	if _animation_player != null:
		_animation_player.callback_mode_process = \
			AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE if step == 1 \
			else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL


static func _cached_scene(path: String) -> PackedScene:
	var packed := _scene_cache.get(path) as PackedScene
	if packed == null:
		packed = load(path) as PackedScene
		if packed != null:
			_scene_cache[path] = packed
	return packed


## Construeix el personatge amb el gènere, to de pell i cabell indicats.
## `opts`: `gender` (&"home"/&"dona"/&"male"/&"female"), `skin_tone`, `hair_style`,
## `hair_tone`, `beard_style` (0 cap, 1 curta, 2 plena), `beard_tone` (per
## defecte el mateix que `hair_tone`), `face_shape` (`CharacterStyleLibrary.FACE_SHAPES`),
## `age` (0 jove, 1 adult, 2 gran), `scar` (0 cap, 1 galta, 2 cella, 3 barbeta),
## `top`, `bottom`, `zone`.
func setup(opts: Dictionary = {}) -> void:
	if _built:
		_clear_all()
	gender = _normalize_gender(str(opts.get("gender", gender)))
	skin_tone = int(opts.get("skin_tone", skin_tone))
	var hair_count := CharacterStyleLibrary.HAIR_NODE_NAMES.size()
	hair_style = posmod(int(opts.get("hair_style", hair_style)), hair_count)
	hair_tone = int(opts.get("hair_tone", hair_tone))
	beard_style = clampi(int(opts.get("beard_style", beard_style)), CharacterStyleLibrary.BEARD_NONE, CharacterStyleLibrary.BEARD_FULL)
	if gender == &"dona":
		beard_style = CharacterStyleLibrary.BEARD_NONE
	beard_tone = posmod(int(opts.get("beard_tone", hair_tone)), CharacterStyleLibrary.HAIR_TONE_NAMES.size())
	face_shape = CharacterStyleLibrary.sanitize_face_shape(int(opts.get("face_shape", face_shape)))
	age = CharacterStyleLibrary.sanitize_age(int(opts.get("age", age)))
	scar = CharacterStyleLibrary.sanitize_scar(int(opts.get("scar", scar)))
	outfit_zone = String(opts.get("zone", outfit_zone))
	var path := BASE_FEMALE if gender == &"dona" else BASE_MALE
	var packed := _cached_scene(path)
	if packed == null:
		push_warning("ModularCharacter: no s'ha pogut carregar %s" % path)
		return
	_base_root = packed.instantiate() as Node3D
	if _base_root == null:
		return
	# El GLB base té les soles ~2,52 cm per sota de l'origen: pugem el cos
	# perquè els peus descansin sobre el terra sense tocar el node del personatge.
	_base_root.position.y = FOOT_GROUND_OFFSET
	add_child(_base_root)
	_skeleton = _find_skeleton(_base_root)
	_animation_player = _find_animation_player(_base_root)
	if _animation_player != null:
		for anim_name in ["Idle", "Walk"]:
			if _animation_player.has_animation(anim_name):
				var anim := _animation_player.get_animation(anim_name)
				if anim != null:
					anim.loop_mode = Animation.LOOP_LINEAR
	top_item = &""
	bottom_item = &""
	_set_underwear_visible("UnderwearTop", true)
	_set_underwear_visible("UnderwearBottom", true)
	_apply_base_materials(_base_root)
	_apply_detail_ranges()
	_face = CharacterFace.new(_base_root, get_instance_id())
	if _skeleton != null:
		_presence = CharacterPresence.new(_skeleton, _base_root)
	_apply_face_shape()
	_apply_hair_visibility()
	_apply_beard_visibility()
	_update_body_coverage()
	_built = true
	set_process(true)
	if _animation_player != null and _animation_player.has_animation("Idle"):
		# Apliquem la pose Idle de seguida: si no, el personatge apareix amb els
		# braços oberts (T-pose) fins al primer `_process`.
		_animation_player.play("Idle")
		_animation_player.seek(0.0, true)
		_animation_player.advance(0.0)
	if _animator != null:
		_animator.bind(_skeleton, _animation_player)
	var wanted_top := StringName(opts.get("top", &""))
	var wanted_bottom := StringName(opts.get("bottom", &""))
	if not wanted_top.is_empty():
		set_top_item(wanted_top)
	if not wanted_bottom.is_empty():
		set_bottom_item(wanted_bottom)


func _normalize_gender(g: String) -> StringName:
	match g.to_lower():
		"dona", "female", "f":
			return &"dona"
		_:
			return &"home"


func skeleton() -> Skeleton3D:
	return _skeleton


func animation_player() -> AnimationPlayer:
	return _animation_player


## Penja-hi la capa d'animació procedural (parlar, apuntar, cops, mort...).
func set_animator(animator) -> void:
	_animator = animator
	if _animator != null and _skeleton != null:
		_animator.bind(_skeleton, _animation_player)


func animator():
	return _animator


func presence() -> CharacterPresence:
	return _presence


## Torna a aplicar la pose procedural immediatament (per a cadàvers
## reconstruïts o proves que no esperen un fotograma).
func refresh_pose_now() -> void:
	if _presence != null:
		_presence.restore()
	if _animator != null and _skeleton != null:
		_animator.apply_to(_skeleton)


## Equipa una peça de dalt (id d'ItemDB o buit per deixar-lo en roba interior).
func set_top_item(item_id: StringName) -> void:
	top_item = _set_garment(SLOT_TOP, item_id)
	_set_underwear_visible("UnderwearTop", top_item.is_empty())
	_update_body_coverage()


## Equipa una peça de baix (id d'ItemDB o buit per deixar-lo en roba interior).
func set_bottom_item(item_id: StringName) -> void:
	bottom_item = _set_garment(SLOT_BOTTOM, item_id)
	_set_underwear_visible("UnderwearBottom", bottom_item.is_empty())
	_update_body_coverage()


## Activa les shape keys `Hide_<peça>` del cos per a la roba que es porta:
## així la pell sota la roba no traspassa mai el teixit en animar-se.
func _update_body_coverage() -> void:
	if _base_root == null:
		return
	var active: Dictionary = {"UnderwearTop": top_item.is_empty(), "UnderwearBottom": bottom_item.is_empty()}
	if not top_item.is_empty():
		var td := ItemDB.by_id(top_item)
		if td != null and not td.outfit_mesh.is_empty():
			active[String(td.outfit_mesh)] = true
	if not bottom_item.is_empty():
		var bd := ItemDB.by_id(bottom_item)
		if bd != null and not bd.outfit_mesh.is_empty():
			active[String(bd.outfit_mesh)] = true
	for n in _find_all(_base_root):
		if n is MeshInstance3D and String((n as Node).name) == "Body":
			var mi := n as MeshInstance3D
			var mesh := mi.mesh
			if mesh == null:
				continue
			var count: int = mesh.get_blend_shape_count()
			for i in range(count):
				var shape_name: String = String(mesh.get_blend_shape_name(i))
				# Les formes de cara també són shape keys del cos: no es toquen.
				if not shape_name.begins_with("Hide_"):
					continue
				var key := shape_name.trim_prefix("Hide_")
				mi.set_blend_shape_value(i, 1.0 if active.get(key, false) else 0.0)


## La roba interior només es veu si no hi ha la peça exterior corresponent:
## així no traspassa la roba en animar-se i el personatge queda en roba
## interior quan es treu la peça de dalt o la de baix.
func _set_underwear_visible(part_name: String, vis: bool) -> void:
	if _base_root == null:
		return
	for n in _find_all(_base_root):
		if n is MeshInstance3D and String((n as Node).name) == part_name:
			(n as MeshInstance3D).visible = vis


func remove_top() -> void:
	set_top_item(&"")


func remove_bottom() -> void:
	set_bottom_item(&"")


func is_wearing_top() -> bool:
	return not top_item.is_empty() and _garments.has(SLOT_TOP)


func is_wearing_bottom() -> bool:
	return not bottom_item.is_empty() and _garments.has(SLOT_BOTTOM)


func garment_node(slot: StringName) -> Node3D:
	return _garments.get(slot) as Node3D


## Ruta del GLB d'una peça de roba per al gènere actual.
func garment_path_for(mesh_key: StringName) -> String:
	var dir := "female" if gender == &"dona" else "male"
	return "res://assets/models/characters/garments/%s/%s" % [dir, String(GARMENT_PATHS.get(mesh_key, ""))]


func _set_garment(slot: StringName, item_id: StringName) -> StringName:
	if _garments.has(slot):
		var old: Node3D = _garments[slot]
		if is_instance_valid(old):
			old.queue_free()
		_garments.erase(slot)
	if item_id.is_empty() or not _built:
		return &""
	var def := ItemDB.by_id(item_id)
	if def == null or def.outfit_mesh.is_empty():
		return &""
	var mesh_key := StringName(def.outfit_mesh)
	if not GARMENT_PATHS.has(mesh_key):
		return &""
	var packed := _cached_scene(garment_path_for(mesh_key))
	if packed == null:
		return &""
	var inst := packed.instantiate() as Node3D
	if inst == null:
		return &""
	inst.name = "Garment_" + String(slot)
	# Mateix desplaçament que el cos: la roba ha de seguir els peus a terra.
	inst.position.y = FOOT_GROUND_OFFSET
	add_child(inst)
	_garments[slot] = inst
	var color := def.outfit_tint
	# Les peces a tot color (cuir blau, uniforme camuflat, bata blanca...) no
	# reben el tint de zona; la resta es barreja amb l'accent de la zona.
	if not outfit_zone.is_empty() and not color.is_equal_approx(Color.WHITE):
		color = ZonePalette.outfit_tint(outfit_zone, color)
	_apply_garment_materials(inst, color, mesh_key, def.outfit_finish)
	_attach_to_body_skeleton(inst)
	return item_id


## Fa que les malles de la peça segueixin l'esquelet del cos.
func _attach_to_body_skeleton(garment: Node) -> void:
	if _skeleton == null:
		return
	for n in _find_all(garment):
		if n is MeshInstance3D and (n as MeshInstance3D).skin != null:
			(n as MeshInstance3D).skeleton = n.get_path_to(_skeleton)


func _clear_all() -> void:
	for k in _garments.keys():
		var n: Node3D = _garments[k]
		if is_instance_valid(n):
			n.queue_free()
	_garments.clear()
	if _base_root != null and is_instance_valid(_base_root):
		_base_root.queue_free()
	_base_root = null
	_skeleton = null
	_presence = null
	_animation_player = null
	_built = false


func _apply_base_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		var role := String(mi.name)
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src: Material = mi.get_surface_override_material(i)
				if src == null:
					src = mi.mesh.surface_get_material(i)
				var mat := CharacterMaterialLibrary.base_material_for_role(
					role, src, skin_tone, hair_tone, gender, age, beard_tone, scar,
					CharacterMaterialLibrary.eye_tone_for(skin_tone, hair_tone, face_shape))
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_apply_base_materials(child)


## Celles, pestanyes i ulls no es distingeixen de lluny, i són tres malles amb
## pell pròpia per personatge.
func _apply_detail_ranges() -> void:
	for n in _find_all(_base_root):
		if n is MeshInstance3D and DETAIL_RANGES.has(String(n.name)):
			(n as MeshInstance3D).visibility_range_end = DETAIL_RANGES[String(n.name)]
			(n as MeshInstance3D).visibility_range_end_margin = 1.0


## Activa la shape key de la forma de cara triada al cos i a les barbes.
func _apply_face_shape() -> void:
	if _base_root == null:
		return
	for n in _find_all(_base_root):
		if not (n is MeshInstance3D):
			continue
		var mi := n as MeshInstance3D
		var node_name := String((n as Node).name)
		if node_name != "Body" and not CharacterStyleLibrary.BEARD_NODE_NAMES.has(node_name):
			continue
		var mesh := mi.mesh
		if mesh == null:
			continue
		for i in range(mesh.get_blend_shape_count()):
			var idx := CharacterStyleLibrary.FACE_NODE_NAMES.find(String(mesh.get_blend_shape_name(i)))
			if idx >= 0:
				mi.set_blend_shape_value(i, FACE_SHAPE_STRENGTH if idx == face_shape else 0.0)


func _apply_hair_visibility() -> void:
	for ch in _find_all(_base_root):
		if ch is MeshInstance3D:
			var idx := CharacterStyleLibrary.HAIR_NODE_NAMES.find(String((ch as Node).name))
			if idx >= 0:
				(ch as MeshInstance3D).visible = hair_style == idx
				(ch as MeshInstance3D).lod_bias = HAIR_LOD_BIAS


func _apply_beard_visibility() -> void:
	for ch in _find_all(_base_root):
		if ch is MeshInstance3D and CharacterStyleLibrary.BEARD_NODE_NAMES.has(String((ch as Node).name)):
			var mi := ch as MeshInstance3D
			mi.lod_bias = HAIR_LOD_BIAS
			var visible := gender != &"dona" and beard_style != CharacterStyleLibrary.BEARD_NONE
			if String((ch as Node).name) == "BeardScruffy":
				visible = visible and beard_style == CharacterStyleLibrary.BEARD_SCRUFFY
			else:
				visible = visible and beard_style == CharacterStyleLibrary.BEARD_FULL
			mi.visible = visible


func _apply_garment_materials(node: Node, color: Color, mesh_key: StringName, finish: StringName) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src: Material = mi.get_surface_override_material(i)
				if src == null:
					src = mi.mesh.surface_get_material(i)
				var mat := CharacterMaterialLibrary.tint_garment(src, color, finish,
					CharacterMaterialLibrary.uv_density_of(mi.mesh))
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_apply_garment_materials(child, color, mesh_key, finish)


func _find_skeleton(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for c in node.get_children():
		var r := _find_skeleton(c)
		if r != null:
			return r
	return null


func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for c in node.get_children():
		var r := _find_animation_player(c)
		if r != null:
			return r
	return null


func _find_all(node: Node) -> Array[Node]:
	var out: Array[Node] = []
	_collect_all(node, out)
	return out


func _collect_all(node: Node, out: Array[Node]) -> void:
	out.append(node)
	for c in node.get_children():
		_collect_all(c, out)
