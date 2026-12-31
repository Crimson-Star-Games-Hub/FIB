extends RefCounted
## Aspecte d'un `NPC`: model, animació de la marxa i rètol amb el nom.

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const CharacterAnimatorScript := preload("res://scripts/character_animator.gd")
const NpcCombatScript := preload("res://scripts/npc_combat.gd")
const NpcWeaponLibraryScript := preload("res://scripts/npc_weapon_library.gd")

## Distància màxima (metres) a què es mostra el nom quan el jugador mira l'NPC.
const NAME_LABEL_RANGE := 12.0
## Alçada del rètol per sobre del prompt "Parlar [E]".
const NAME_LABEL_OFFSET := 0.42
## Interval (segons) entre comprovacions de mirada: mirar-ho a cada fotograma
## seria innecessari i costós amb molts NPCs a l'escena.
const NAME_CHECK_INTERVAL := 0.15
## Producte escalar mínim per considerar que el jugador mira l'NPC (més estricte
## que el 0.8 d'interacció: el nom només surt quan l'apuntes de prop).
const NAME_LOOK_DOT := 0.92
# Amplituds de la marxa (oscil·lació sobre l'eix X del pare).
const LEG_SWING := 0.42
const ARM_SWING := 0.26
const ELB_SWING := 0.13
# Noms preferents dels clips incrustats dels models Quaternius (GLB). Si un
# AnimationPlayer no en té cap, no és un model amb animacions útils i s'usa la
# marxa procedural.
const WALK_CLIPS: Array[String] = ["Walk", "Walk_Formal", "Jog_Fwd", "Sprint"]
const IDLE_CLIPS: Array[String] = ["Idle", "Idle_Talking", "Idle_Torch"]

var npc: NPC
var _name_check_t := 0.0
var _walk_phase := 0.0
var _energy := 0.0  # 0 quiet, 1 caminant (transició suau)
var _model_root: Node3D
var skeleton: Skeleton3D
# Personatges nous (Quaternius) porten AnimationPlayer amb clips incrustats
# (Idle, Walk...). Si no és null, s'usa en lloc de l'animació procedural.
# Els FBX Mixamo també porten AnimationPlayer, però amb un únic clip estàtic
# ("mixamo_com") que no serveix per caminar: en aquest cas es descarta.
var animation_player: AnimationPlayer = null
var _walk_clip: String = ""
var _idle_clip: String = ""
var current_anim: String = ""
## Cadascú respira al seu ritme: dos veïns quiets no van mai a l'hora.
var _idle_rate := randf_range(0.88, 1.12)
var _last_yaw := 0.0
var _yaw_rate := 0.0
# Ossos animats: índex → [base_quat (espai esquelet), amplitud (+1/-1)].
var _swing_bones: Array = []
## Zona de l'última escena consultada (vegeu `_zone_name`).
static var _zone_cache_scene := 0
static var _zone_cache_name := ""


func _init(owner_npc: NPC) -> void:
	npc = owner_npc


## Els models no porten animacions útils (clips estàtics d'1 clau), així que la
## marxa es fa per codi: cada os animat té una rotació base en espai del pare
## (braços avall des de la T) i una oscil·lació sobre l'eix X (endavant/enrere)
## amb fase oposada per a cames i braços contralaterals. S'aplica amb
## `set_bone_global_pose_override` com a G = P · Q · rest (P = global del pare
## llegit en el moment; els pares no s'animen mai, així que és estable).
func animate(delta: float) -> void:
	var h_speed := Vector2(npc.velocity.x, npc.velocity.z).length()
	var want := 1.0 if h_speed > 0.15 else 0.0
	npc._routine.sync_daily_pose(want > 0.5)
	var pose_drop: float = npc._animator.pose_vertical_offset() if npc._animator != null else 0.0
	pose_drop += npc._presence.ground_lift(delta)
	# Personatges amb clips incrustats (p. ex. l'hostaler nou): usem
	# l'AnimationPlayer en lloc de la marxa procedural.
	if animation_player != null:
		_play_embedded(_walk_clip if want > 0.5 else _idle_clip)
		animation_player.speed_scale = _drive_gait(delta) if want > 0.5 else _idle_rate
		if want <= 0.5:
			_drive_gait(delta)
		if _model_root != null:
			_model_root.position.y = pose_drop
		return
	_energy = lerpf(_energy, want, minf(1.0, delta * 5.0))
	if skeleton == null or _model_root == null:
		return
	if _energy > 0.01:
		_walk_phase += delta * clampf(2.0 + h_speed * 3.2, 2.0, 14.0)
		var s := sin(_walk_phase) * _energy
		_model_root.position.y = absf(cos(_walk_phase)) * 0.035 * _energy + pose_drop
		_model_root.rotation.x = -0.04 * _energy
		for entry in _swing_bones:
			_apply_swing(entry, s)
	else:
		# Repòs: tornem a la posa base i respirem subtilment.
		_walk_phase = 0.0
		_model_root.position.y = lerpf(_model_root.position.y,
			sin(Time.get_ticks_msec() / 900.0) * 0.012 + pose_drop, 0.2)
		_model_root.rotation.x = lerpf(_model_root.rotation.x, 0.0, 0.2)
		for entry in _swing_bones:
			_apply_swing(entry, 0.0)


## Diu a l'animador com es mou l'NPC, amb la seva velocitat i gir reals, perquè
## les passes hi quadrin. Retorna el ritme del clip de caminar.
func _drive_gait(delta: float) -> float:
	var yaw := npc.global_rotation.y if npc.is_inside_tree() else npc.rotation.y
	var yaw_rate := wrapf(yaw - _last_yaw, -PI, PI) / maxf(delta, 0.001)
	_last_yaw = yaw
	_yaw_rate = lerpf(_yaw_rate, clampf(yaw_rate, -8.0, 8.0), minf(1.0, delta * 10.0))
	if npc._animator == null:
		return 1.0
	# El model mira a l'inrevés que l'NPC: cal girar la velocitat mitja volta.
	var local := npc.velocity.rotated(Vector3.UP, -yaw)
	var gait = npc._animator.motion.gait
	gait.drive(Vector3(-local.x, 0.0, -local.z), _yaw_rate)
	if current_anim == _walk_clip and animation_player.current_animation_length > 0.0:
		gait.sync_clip(animation_player.current_animation_position
			/ animation_player.current_animation_length)
	return gait.clip_rate()


func _apply_swing(entry: Array, s: float) -> void:
	var skel := skeleton
	var idx: int = entry[0]
	var base: Quaternion = entry[1]
	var amp: float = entry[2]
	var jointed: bool = entry[3]
	var parent := skel.get_bone_parent(idx)
	var pg: Transform3D = skel.get_bone_global_pose(parent)
	var rest_local: Transform3D = skel.get_bone_rest(idx)
	var q: Quaternion = (Quaternion(Vector3.FORWARD, amp * s) * base).normalized()
	if jointed:
		# Pivot a l'articulació (origen del rest): l'os no es desplaça.
		var e: Vector3 = rest_local.origin
		skel.set_bone_global_pose_override(idx, pg * Transform3D(Basis(q), e) * (Transform3D(Basis(), -e) * rest_local), 1.0, true)
	else:
		skel.set_bone_global_pose_override(idx, pg * Transform3D(Basis(q) * rest_local.basis, rest_local.origin), 1.0, true)


func _register_swing(bone_idx: int, base: Quaternion, amp: float, jointed := false) -> void:
	_swing_bones.append([bone_idx, base.normalized(), amp, jointed])


func build_visuals() -> void:
	_model_root = Node3D.new()
	# El primer fotograma que dibuixa el motor encara no ha sincronitzat
	# l'esquelet, les formes de cos amagades ni les peces de roba: ensenyaria
	# el cos base despullat i en T-pose. El mostrem al fotograma següent.
	_model_root.visible = false
	# Els models miren cap a +Z; el lògica de l'NPC mira cap a -Z: girem el model.
	_model_root.rotation.y = PI
	npc.add_child(_model_root)
	_reveal_model_next_frame()
	var role := String(npc.model_id if npc.model_id != &"" else npc.dialogue_id)
	var path := NPC.model_path_for(StringName(role))
	if not ResourceLoader.exists(path):
		_build_fallback()
		return
	var female := path == NPC.FEMALE_MODEL
	var zone := _zone_name()
	var profile: Dictionary
	if not npc.style_profile.is_empty():
		profile = npc.style_profile.duplicate()
	else:
		# Els NPCs amb diàleg propi poden tenir perfil encara que comparteixin
		# el model base amb un altre rol (per exemple, la Pilar amb `raso_veina`).
		var profile_role := String(npc.dialogue_id)
		if profile_role.is_empty() or not CharacterStyleLibrary.has_role_profile(profile_role):
			profile_role = role
		profile = CharacterStyleLibrary.profile_for(profile_role, zone, female)
	if npc.top_item.is_empty() or npc.bottom_item.is_empty():
		if npc.top_item.is_empty():
			npc.top_item = StringName(profile.get("top", &""))
		if npc.bottom_item.is_empty():
			npc.bottom_item = StringName(profile.get("bottom", &""))
	npc._character = ModularCharacter.new()
	npc._character.name = "ModularCharacter"
	_model_root.add_child(npc._character)
	npc._character.setup({
		"gender": profile["gender"],
		"skin_tone": profile["skin_tone"],
		"hair_style": profile["hair_style"],
		"hair_tone": profile["hair_tone"],
		"beard_style": profile["beard_style"],
		"beard_tone": int(profile.get("beard_tone", profile["hair_tone"])),
		"face_shape": int(profile.get("face_shape", 0)),
		"age": int(profile.get("age", CharacterStyleLibrary.AGE_ADULT)),
		"scar": int(profile.get("scar", 0)),
		"top": npc.top_item,
		"bottom": npc.bottom_item,
		"zone": zone,
	})
	skeleton = npc._character.skeleton()
	if skeleton == null:
		_build_fallback()
		return
	npc._corpse.corpse_top_id = npc.top_item
	npc._corpse.corpse_bottom_id = npc.bottom_item
	animation_player = npc._character.animation_player()
	_walk_clip = _pick_clip(WALK_CLIPS)
	_idle_clip = _pick_clip(IDLE_CLIPS)
	if animation_player != null and (_walk_clip.is_empty() or _idle_clip.is_empty()):
		animation_player = null
		_walk_clip = ""
		_idle_clip = ""
		current_anim = ""
	if animation_player != null:
		# Els clips incrustats Idle/Walk mouen tot l'esquelet (roba inclosa).
		_swing_bones.clear()
		_setup_animator()
		_play_embedded(_idle_clip)
	else:
		_swing_bones.clear()
		_setup_animator()


## Torna a fer visible el personatge després que el motor hagi sincronitzat la
## pose de l'esquelet, les formes de cos i les peces de roba.
func _reveal_model_next_frame() -> void:
	if not npc.is_inside_tree():
		_show_model()
		return
	await npc.get_tree().process_frame
	_show_model()


## Fa visible el model quan el motor ja ha sincronitzat la pose i la roba.
func _show_model() -> void:
	if is_instance_valid(_model_root):
		_model_root.visible = true


## Crea la capa procedural i l'auxiliar de combat armat del personatge modular.
func _setup_animator() -> void:
	if skeleton == null or npc._character == null:
		return
	npc._animator = CharacterAnimatorScript.new()
	npc._npc_combat = NpcCombatScript.new()
	npc._character.set_animator(npc._animator)
	npc._npc_combat.setup(npc, npc._animator)
	if npc.combat_weapon == &"" and npc.use_default_weapon and not npc.spawn_as_corpse:
		npc.combat_weapon = NpcWeaponLibraryScript.default_for(npc.model_id, npc.dialogue_id)
	if npc._hostile and not npc._dead:
		npc._hostility.sync_combat_equipment()


## Zona de l'escena actual (per la paleta i el to de la roba). Es llegeix del
## primer node amb `zone` no buit (AmbientLife o DecalPass).
func _zone_name() -> String:
	if not npc.is_inside_tree():
		return ""
	var root := npc.get_tree().current_scene
	if root == null:
		return ""
	# Recórrer tota l'escena per cada NPC era lent als exteriors grans.
	if _zone_cache_scene != root.get_instance_id():
		var found := _find_zone(root)
		if found.is_empty():
			return ""
		_zone_cache_scene = root.get_instance_id()
		_zone_cache_name = found
	return _zone_cache_name


func _find_zone(root: Node) -> String:
	if not String(root.get("zone") if root.get("zone") != null else "").is_empty():
		return String(root.get("zone"))
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur != npc:
			var z: Variant = cur.get("zone")
			if z != null and not String(z).is_empty():
				return String(z)
		for ch in cur.get_children():
			stack.append(ch)
	return ""


func _fix_material_alpha(n: Node) -> void:
	# Els FBX arriben amb albedo alfa 0.8 a tot arreu: amb materials en mode
	# alfa (com el cos de home_mediocre) el personatge es veu transparent.
	# Posem l'alfa a 1: el cos queda opac i les pestanyes/cabell (amb textura
	# amb alfa) segueixen retallant-se igual.
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		var mesh: Mesh = mi.mesh
		if mesh != null:
			for s in range(mesh.get_surface_count()):
				var mt: Material = mi.get_surface_override_material(s)
				if mt == null:
					mt = mesh.surface_get_material(s)
				if mt is StandardMaterial3D:
					var sm := mt as StandardMaterial3D
					if sm.albedo_color.a < 1.0:
						sm.albedo_color.a = 1.0
	for ch in n.get_children():
		_fix_material_alpha(ch)


func _find_skeleton(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n as Skeleton3D
	for ch in n.get_children():
		var r := _find_skeleton(ch)
		if r != null:
			return r
	return null


func _find_animation_player(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for ch in n.get_children():
		var r := _find_animation_player(ch)
		if r != null:
			return r
	return null


func _play_embedded(anim_name: String) -> void:
	if animation_player == null or anim_name.is_empty():
		return
	if current_anim == anim_name:
		return
	if not animation_player.has_animation(anim_name):
		return
	# Petita barreja perquè el canvi Idle ↔ Walk no faci un salt.
	animation_player.play(anim_name, 0.2)
	current_anim = anim_name


## Retorna el primer clip de `candidates` que existeixi a l'AnimationPlayer
## (buit si no n'hi ha cap). Accepta noms amb biblioteca ("lib/Idle").
func _pick_clip(candidates: Array[String]) -> String:
	if animation_player == null:
		return ""
	var available := animation_player.get_animation_list()
	for wanted in candidates:
		for anim in available:
			if anim == wanted or anim.ends_with("/" + wanted):
				return anim
	return ""


func _find_bone(suffix: String) -> int:
	if skeleton == null:
		return -1
	for i in range(skeleton.get_bone_count()):
		if skeleton.get_bone_name(i).ends_with(suffix):
			return i
	return -1


func _pose_arms_down() -> void:
	# Els personatges PSX ja arriben amb els braços avall (pose natural en
	# bind, no en T). Registrem els ossos de la marxa amb rotació base
	# identitat: en caminar es balancegen cames i braços des de la pose natural.
	var hip_l := _find_bone("_LeftUpLeg")
	var hip_r := _find_bone("_RightUpLeg")
	if hip_l != -1:
		_register_swing(hip_l, Quaternion(), LEG_SWING)
	if hip_r != -1:
		_register_swing(hip_r, Quaternion(), -LEG_SWING)
	var sho_l := _find_bone("_LeftShoulder")
	var sho_r := _find_bone("_RightShoulder")
	if sho_l != -1:
		_register_swing(sho_l, Quaternion(), -ARM_SWING)
	if sho_r != -1:
		_register_swing(sho_r, Quaternion(), ARM_SWING)
	var elb_l := _find_bone("_LeftForeArm")
	var elb_r := _find_bone("_RightForeArm")
	if elb_l != -1:
		_register_swing(elb_l, Quaternion(), -ELB_SWING, true)
	if elb_r != -1:
		_register_swing(elb_r, Quaternion(), ELB_SWING, true)


func model_height() -> float:
	# Alçada aproximada del model (per col·locar el prompt a sobre del cap).
	var top := 1.9
	if _model_root == null:
		return top
	var stack: Array = [_model_root]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var ab: AABB = (cur as MeshInstance3D).get_aabb()
			top = maxf(top, ab.position.y + ab.size.y)
		for ch in cur.get_children():
			stack.append(ch)
	return top


func _build_fallback() -> void:
	# Si el model no carrega: càpsula visible perquè el diàleg/patrulla segueixin.
	skeleton = null
	animation_player = null
	npc._animator = null
	npc._npc_combat = null
	_walk_clip = ""
	_idle_clip = ""
	current_anim = ""
	_swing_bones.clear()
	var mi := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.35
	cap.height = 1.8
	mi.mesh = cap
	mi.position = Vector3(0, 0.9, 0)
	var m := MaterialFactoryScript.make_material(Color(0.5, 0.45, 0.38), 0.8, 0.0, 0.4, 1.5, 220)
	mi.material_override = m
	_model_root.add_child(mi)


## Crea el rètol amb el nom de l'NPC, just a sobre del prompt d'interacció.
## Comença amagat: `update_name_label` el mostra quan el jugador l'apunta.
func build_name_label() -> void:
	npc._name_label = Label3D.new()
	npc._name_label.text = npc.display_name
	npc._name_label.font_size = 28
	npc._name_label.modulate = Color(0.95, 0.86, 0.58)
	npc._name_label.outline_size = 8
	npc._name_label.outline_modulate = Color(0.0, 0.0, 0.0, 0.9)
	npc._name_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	npc._name_label.position = Vector3(0, model_height() + NPC.PROMPT_OFFSET + NAME_LABEL_OFFSET, 0)
	npc._name_label.visible = false
	npc.add_child(npc._name_label)


## Mostra el nom de l'NPC mentre el jugador el mira de prop. La comprovació es
## fa cada `NAME_CHECK_INTERVAL` segons (no a cada fotograma) i aprofita el
## mateix test de mirada que la interacció, amb un llindar més estricte.
func update_name_label(delta: float) -> void:
	if npc._name_label == null:
		return
	if npc._dead or npc._hostile or npc._sleeping or npc._going_home or npc._fleeing \
			or npc.is_talking() or npc._modal_open():
		npc._name_label.visible = false
		return
	_name_check_t -= delta
	if _name_check_t > 0.0:
		return
	_name_check_t = NAME_CHECK_INTERVAL
	if npc._name_label.text != npc.display_name:
		npc._name_label.text = npc.display_name
	npc._name_label.visible = _should_show_name()


## Cert si el nom de l'NPC ha de sortir: hi ha nom, el jugador és a l'abast i
## l'està mirant directament.
func _should_show_name() -> bool:
	if npc.display_name.is_empty():
		return false
	var cam := npc._interaction.player_camera()
	if cam == null:
		return false
	var chest := npc.global_position + Vector3(0.0, 1.0, 0.0)
	if cam.global_position.distance_to(chest) > NAME_LABEL_RANGE:
		return false
	return npc._interaction.is_player_looking(NAME_LOOK_DOT)


## Alçada d'un os amb l'NPC dret, encara que ara mateix segui (0 si no hi és).
func standing_bone_height(bone: String) -> float:
	var index := skeleton.find_bone(bone) if skeleton != null else -1
	if index < 0 or _model_root == null or not npc.is_inside_tree():
		return 0.0
	var rest := skeleton.global_transform * skeleton.get_bone_global_rest(index).origin
	return npc.to_local(rest).y - _model_root.position.y
