class_name ImpactEffects
extends Node3D
## Impactes i fum de les armes: pols, trossos, espurnes, sang, forats de bala i
## fogonades, segons el material que rep el cop (`ImpactSurface`).
##
## N'hi ha un per escena (`of()`). Cada mena de partícula té un sol emissor, i cada cop
## hi llança les seves amb `emit_particle`: deu impactes alhora costen el mateix nombre
## de crides de dibuix que un. En repòs no costa res.

const GROUP := &"impact_effects"
const SHADER := preload("res://shaders/impact_particle.gdshader")
const SHEETS := "res://assets/materials/particles/"
const AREA := AABB(Vector3(-60, -30, -60), Vector3(120, 60, 120))
## Marques que queden (forats i sang) abans de treure'n la més antiga.
const MAX_MARKS := 48
const MAX_MARKS_LOW := 16
const MARK_DEPTH := 0.10
const MARK_FADE_START := 22.0
const MARK_FADE := 6.0
## Marques que es fan servir: es carreguen en entrar a l'escena.
const MARKS: Array[String] = ["impact_stone", "impact_metal", "impact_wood", "impact_glass", "blood_splat"]
## Perdigons d'un mateix tret que aixequen pols; la resta només deixen forat.
const MAX_BURSTS := 4
## Marge al voltant de la col·lisió on es busca la superfície que es veu.
const SEARCH_BEFORE := 0.14
const SEARCH_AFTER := 0.35
## Un cop de puny o de porra aixeca menys pols que una bala i no fa forat.
const MELEE_STRENGTH := 0.45
## Cada quant i fins on es prepara el que hi ha davant de l'arma.
const SCAN_TIME := 0.25
const SCAN_REACH := 45.0
const BLOOD_REACH := 2.6
const FLESH_DROPS := 16
## Part de la sang que torna cap a qui ha disparat.
const BACK_SPRAY := 0.45
const PREVIEW_AT := Vector3(0.0, 0.0, -0.8)
const PREVIEW_SIZE := 0.0005
const FLASH_SIZE := 0.05

## Mena → [quantitat màxima, vida, paràmetres del shader].
const EMITTERS := {
	&"puff": [160, 1.15, {"kind": 0, "drag": 5.5, "growth": 2.2, "turbulence": 0.7, "spin": 1.6}],
	&"smoke": [120, 1.7, {"kind": 0, "drag": 3.6, "growth": 3.0, "turbulence": 0.9, "spin": 1.2,
		"fade_in": 0.10, "fade_out": 0.15}],
	&"flash": [16, 0.075, {"kind": 0, "fade_in": 0.001, "fade_out": 0.4}],
	&"spark": [220, 0.42, {"kind": 1, "gravity": 9.8, "drag": 1.6, "streak": 0.014}],
	&"chip": [220, 0.95, {"kind": 2, "gravity": 9.8, "drag": 0.7, "spin": 34.0}],
	&"blood": [160, 0.60, {"kind": 1, "gravity": 9.8, "drag": 1.2, "streak": 0.011}],
}

## Vista del jugador, per preparar el que té al davant.
var camera: Camera3D
var _emitters: Dictionary = {}
var _marks: Array[Decal] = []
var _visible := VisibleMeshes.new()
var _bursts := 0
var _scan := 0.0
var _burst_frame := -1


## Els efectes de l'escena de `node`; els crea si encara no hi són.
static func of(node: Node) -> ImpactEffects:
	if node == null or not node.is_inside_tree():
		return null
	var tree := node.get_tree()
	for found in tree.get_nodes_in_group(GROUP):
		if not found.is_queued_for_deletion() and (found as Node3D).get_world_3d() == node.get_viewport().find_world_3d():
			return found as ImpactEffects
	var fx := ImpactEffects.new()
	fx.name = "ImpactEffects"
	var parent := tree.current_scene if tree.current_scene != null \
		and tree.current_scene.is_ancestor_of(node) else node.get_parent()
	parent.add_child(fx)
	return fx


func _init() -> void:
	add_to_group(GROUP)
	top_level = true
	for kind in EMITTERS:
		_emitters[kind] = _build_emitter(kind)
		add_child(_emitters[kind])
	for kind in MARKS:
		_keep_in_atlas(kind)


func _physics_process(delta: float) -> void:
	_scan -= delta
	if _scan <= 0.0:
		_scan = SCAN_TIME
		_prepare_aim()
	_visible.work()


## Prepara el que hi ha al davant de l'arma: així ja el primer tret sap què toca.
func _prepare_aim() -> void:
	if not is_instance_valid(camera) or not camera.is_inside_tree() or GameState.equipped_weapon() == null:
		return
	var from := camera.global_position
	var way := -camera.global_basis.z
	var hit := _ray(from + way * 0.6, from + way * SCAN_REACH, [])
	if not hit.is_empty() and not hit["collider"] is CharacterBody3D:
		var where: Vector3 = hit["position"]
		_visible.prepare(_visible.between(get_world_3d(), where - way * SEARCH_BEFORE, where + way * SEARCH_AFTER, [self]))


## Dibuixa una partícula minúscula de cada mena davant de la vista: així el primer tret
## no ha d'esperar la targeta gràfica.
func warm_up(view: Camera3D) -> void:
	camera = view
	var at := camera.global_transform * PREVIEW_AT
	for kind in EMITTERS:
		_emit(kind, at, Vector3.ZERO, PREVIEW_SIZE, Color(1, 1, 1, 0.02))


## Un `Decal` amagat manté la textura a l'atles: posar-n'hi una de nova el refà sencer.
func _keep_in_atlas(kind: String) -> void:
	var holder := Decal.new()
	holder.visible = false
	holder.texture_albedo = DecalLibrary.texture(kind)
	holder.texture_normal = DecalLibrary.texture(kind + "_n")
	add_child(holder)


# --- Impactes ------------------------------------------------------------------

## Un cop contra el món. `hit` és el resultat del raig de la física i `direction`, cap
## on anava. Retorna el material tocat (per al so).
func strike(hit: Dictionary, direction: Vector3, bullet := true) -> StringName:
	var place := _visible_place(hit, direction)
	var surface: StringName = place["surface"]
	var normal: Vector3 = place["normal"]
	var reaction: Dictionary = ImpactSurface.REACTIONS[surface]
	if _take_burst():
		burst(surface, place["position"], normal, direction, 1.0 if bullet else MELEE_STRENGTH)
	if bullet and not String(reaction["mark"]).is_empty():
		var size: float = reaction["size"] * randf_range(0.85, 1.2)
		_mark(reaction["mark"], place["position"], normal, size, reaction.get("tint", Color.WHITE),
			hit.get("collider"), 0.0 if surface == &"wood" else randf() * TAU, true)
	return surface


## Un cop contra algú: sang, o espurnes si és una màquina.
func wound(where: Vector3, direction: Vector3, machine := false, strength := 1.0) -> void:
	if machine:
		burst(&"metal", where, -direction, direction, strength)
		return
	burst(&"flesh", where - direction * 0.06, -direction, direction, strength)
	for i in range(int(FLESH_DROPS * strength)):
		var way := -direction if randf() < BACK_SPRAY else direction
		_emit(&"blood", where - direction * 0.04, _cone(way, 0.85) * randf_range(0.8, 4.2) + Vector3.UP * randf_range(0.0, 1.3),
			randf_range(0.006, 0.014), Color.WHITE)
	_spill(where, direction)


## Pols, trossos i espurnes d'un material, sense marca.
func burst(surface: StringName, where: Vector3, normal: Vector3, direction: Vector3, strength := 1.0) -> void:
	var reaction: Dictionary = ImpactSurface.REACTIONS[surface]
	var bounce := (normal + direction.bounce(normal) * 0.6).normalized() if normal.dot(direction) < 0.0 else normal
	var dust: Color = reaction["dust"]
	for i in range(_count(7.0 * reaction["puffs"] * strength)):
		_emit(&"puff", where + normal * 0.02, _cone(normal, 0.9) * randf_range(0.3, 2.6),
			randf_range(0.05, 0.12) * float(reaction.get("puff_size", 1.0)), Color(dust, randf_range(0.14, 0.36)))
	for i in range(_count(11.0 * reaction["chips"] * strength)):
		var size := randf_range(0.003, 0.010)
		_emit(&"chip", where + normal * 0.015, _cone(bounce, 0.8) * randf_range(1.2, 5.0),
			size, (reaction["chip"] as Color) * randf_range(0.75, 1.25), 4.5 if reaction.get("long", false) else 1.0)
	for i in range(_count(16.0 * reaction["sparks"] * strength)):
		_emit(&"spark", where + normal * 0.01, _cone(bounce, 0.7) * randf_range(2.0, 9.0),
			randf_range(0.0018, 0.0035), Color.WHITE)


## Fogonada i fum a la boca del canó. `power` és 1 en una pistola.
func muzzle(where: Vector3, direction: Vector3, power := 1.0) -> void:
	# Amb el moviment reduït no hi ha fogonada: en ràfega parpellejaria.
	if not GameSettings.access[&"reduced_motion"]:
		_emit(&"flash", where + direction * 0.02 * power, Vector3.ZERO, FLASH_SIZE * sqrt(power), Color.WHITE)
	for i in range(_count(4.0 * power)):
		_emit(&"smoke", where + direction * randf_range(0.02, 0.16), _cone(direction, 0.28) * randf_range(0.4, 2.8),
			randf_range(0.025, 0.055), Color(0.62, 0.61, 0.60, randf_range(0.035, 0.075)))


## Traça curta d'un raig: si troba el món, hi deixa l'impacte. Per als trets dels NPCs.
func shoot(from: Vector3, to: Vector3, exclude: Array[RID] = []) -> StringName:
	var hit := _ray(from, to, exclude)
	if hit.is_empty() or hit["collider"] is CharacterBody3D:
		return &""
	return strike(hit, (to - from).normalized())


func mark_count() -> int:
	return _marks.size()


# --- Peces ---------------------------------------------------------------------

## Punt, normal i material que es veuen allà on ha tocat la física.
func _visible_place(hit: Dictionary, direction: Vector3) -> Dictionary:
	var where: Vector3 = hit["position"]
	var out := {"position": where, "normal": hit["normal"], "surface": ImpactSurface.of_collider(hit.get("collider"))}
	var from := where - direction * SEARCH_BEFORE
	var to := where + direction * SEARCH_AFTER
	var instances := _visible.between(get_world_3d(), from, to, [self])
	_visible.prepare(instances, true)
	var best := INF
	for instance in instances:
		var seen := _visible.hit(instance, from, to)
		if seen.is_empty():
			continue
		var distance := from.distance_squared_to(seen["position"])
		if distance < best:
			best = distance
			var normal: Vector3 = seen["normal"]
			out = {"position": seen["position"], "normal": normal if normal.dot(direction) < 0.0 else -normal,
				"surface": ImpactSurface.of_material(seen["material"])}
	# Encara sense triangles: només se sap segur si no hi ha cap altra malla.
	if best == INF and instances.size() == 1 and not _visible.is_ready(instances[0].mesh):
		out["surface"] = ImpactSurface.of_material(instances[0].get_active_material(0))
	return out


## Taca a la paret del darrere o, si no n'hi ha cap a prop, a terra.
func _spill(where: Vector3, direction: Vector3) -> void:
	for ray in [direction * BLOOD_REACH, (Vector3.DOWN + direction * 0.35) * BLOOD_REACH]:
		var from := where
		var exclude: Array[RID] = []
		# El primer que es troba és el mateix ferit: el raig el travessa.
		for i in range(3):
			var hit := _ray(from, where + ray, exclude)
			if hit.is_empty():
				break
			if not hit["collider"] is CharacterBody3D:
				var place := _visible_place(hit, (ray as Vector3).normalized())
				_mark("blood_splat", place["position"], place["normal"], randf_range(0.28, 0.6), Color.WHITE,
					hit["collider"], randf() * TAU, false)
				return
			exclude.append(hit["rid"])


func _ray(from: Vector3, to: Vector3, exclude: Array[RID]) -> Dictionary:
	if from.is_equal_approx(to):
		return {}
	return get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(from, to, PlayerAttack.HIT_MASK, exclude))


func _mark(kind: String, where: Vector3, normal: Vector3, size: float, tint: Color,
		collider: Variant, roll: float, relief: bool) -> void:
	var texture := DecalLibrary.texture(kind)
	if texture == null:
		return
	var decal := Decal.new()
	decal.texture_albedo = texture
	if relief:
		decal.texture_normal = DecalLibrary.texture(kind + "_n")
	decal.modulate = tint
	decal.size = Vector3(size, MARK_DEPTH, size)
	decal.cull_mask = 0xFFFFF & ~WeaponViewmodel.VIEWMODEL_LAYER_BIT
	decal.normal_fade = 0.35
	decal.distance_fade_enabled = true
	decal.distance_fade_begin = MARK_FADE_START
	decal.distance_fade_length = MARK_FADE
	# Enganxat al que ha rebut el cop: el forat d'una porta gira amb la porta.
	var parent: Node = collider as Node if collider is Node3D else self
	parent.add_child(decal)
	var up := Vector3.FORWARD if absf(normal.y) > 0.9 else Vector3.UP
	var side := up.cross(normal).normalized()
	var basis := Basis(side, normal, side.cross(normal)).rotated(normal, roll)
	decal.global_transform = Transform3D(basis, where)
	_marks = _marks.filter(func(mark: Variant) -> bool: return is_instance_valid(mark))
	_marks.append(decal)
	var limit := MAX_MARKS_LOW if GameSettings.quality_preset == GameSettings.QUALITY_LOW else MAX_MARKS
	while _marks.size() > limit:
		(_marks.pop_front() as Node).queue_free()


func _take_burst() -> bool:
	var frame := Engine.get_physics_frames()
	if frame != _burst_frame:
		_burst_frame = frame
		_bursts = 0
	_bursts += 1
	return _bursts <= MAX_BURSTS


static func _count(amount: float) -> int:
	if GameSettings.quality_preset == GameSettings.QUALITY_LOW:
		amount *= 0.5
	return int(amount + randf()) if amount > 0.0 else 0


## Direcció a l'atzar al voltant de `axis`; `wide` 0 = recte, 1 = mitja esfera.
static func _cone(axis: Vector3, wide: float) -> Vector3:
	var random := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()
	return (axis + random * wide).normalized()


func _emit(kind: StringName, where: Vector3, velocity: Vector3, size: float, color: Color, long := 1.0) -> void:
	var emitter: GPUParticles3D = _emitters[kind]
	var basis := Basis.from_euler(Vector3(randf(), randf(), randf()) * TAU) if kind == &"chip" else Basis.IDENTITY
	basis = basis * Basis.from_scale(Vector3(size, size * long, size))
	# La caixa de l'emissor acompanya l'acció, i així es dibuixa en l'ordre correcte.
	emitter.global_position = where
	emitter.emit_particle(Transform3D(basis, where), velocity, color,
		Color(randf() * TAU, 0.0, randf(), color.a),
		GPUParticles3D.EMIT_FLAG_POSITION | GPUParticles3D.EMIT_FLAG_ROTATION_SCALE \
		| GPUParticles3D.EMIT_FLAG_VELOCITY | GPUParticles3D.EMIT_FLAG_COLOR | GPUParticles3D.EMIT_FLAG_CUSTOM)


static func _build_emitter(kind: StringName) -> GPUParticles3D:
	var spec: Array = EMITTERS[kind]
	var emitter := GPUParticles3D.new()
	emitter.name = String(kind).capitalize()
	emitter.emitting = false
	emitter.amount = spec[0]
	emitter.lifetime = spec[1] * 1.2
	emitter.local_coords = false
	emitter.fixed_fps = 0
	emitter.interpolate = false
	emitter.visibility_aabb = AREA
	emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var process := ShaderMaterial.new()
	process.shader = SHADER
	for key in spec[2]:
		process.set_shader_parameter(key, spec[2][key])
	emitter.process_material = process
	emitter.draw_pass_1 = _mesh(kind)
	return emitter


static func _mesh(kind: StringName) -> Mesh:
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	var mesh: PrimitiveMesh
	match kind:
		&"puff", &"smoke", &"flash":
			mesh = QuadMesh.new()
			material.albedo_texture = load(SHEETS + ("muzzle_flash.png" if kind == &"flash" else "puffs.png"))
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
			material.particles_anim_h_frames = 2
			material.particles_anim_v_frames = 2
			material.disable_receive_shadows = kind == &"smoke"
			if kind == &"flash":
				material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
				material.albedo_color = Color(3.0, 2.7, 2.2)
			else:
				# La llum travessa la pols: a contrallum no es torna negra.
				material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
				material.roughness = 1.0
				material.backlight_enabled = true
				material.backlight = Color(0.55, 0.55, 0.55)
				material.proximity_fade_enabled = true
				material.proximity_fade_distance = 0.12
		_:
			mesh = BoxMesh.new()
			(mesh as BoxMesh).size = Vector3.ONE
			if kind == &"spark":
				material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				material.albedo_color = Color(9.0, 4.6, 1.5)
			elif kind == &"blood":
				material.albedo_color = Color(0.22, 0.008, 0.006)
				material.roughness = 0.25
			else:
				material.roughness = 0.85
	mesh.material = material
	return mesh
