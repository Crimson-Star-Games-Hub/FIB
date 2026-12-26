class_name LootContainer
extends Node3D

const InteractionAimScript := preload("res://scripts/interaction_aim.gd")

# --- Saqueig agrupat ---------------------------------------------------------
## Radi horitzontal (m) dins el qual els contenidors i cadàvers propers
## s'obren junts a la mateixa pantalla de botí, separats per seccions.
const NEARBY_GROUP_RADIUS := 1.8
## Diferència vertical màxima per agrupar-los (no barreja plantes diferents).
const NEARBY_MAX_HEIGHT_DIFF := 1.5
## Llindar de mirada per obrir el contenidor (producte escalar amb la càmera).
const LOOK_MIN_DOT := 0.8

## Contenidor (armari, caixa, maleter...) amb botí aleatori. En interactuar-hi
## (E) obre la llista ràpida de botí (`QuickLoot`) sense aturar el joc: es pot
## agafar amb un clic, agafar-ho tot amb Maj+clic i obrir la pantalla completa
## (`LootScreen`, [Tab]) per deixar-hi coses. La majoria de contenidors són buits;
## d'altres guarden un botí aleatori de la pool. El que queda a dins (i el que
## s'hi deixa) es conserva amb `persistent_id`. Si n'hi ha més d'un de molt a
## prop (per exemple diversos cadàvers apilats), s'obren tots junts.

enum Kind { ARMARI, CAIXA, PAPERERA, CONTENIDOR, MALETER, BOSSABROSSA, LLIBRERIA }

## S'emet quan es treu o es deixa un objecte del botí (els cadàvers ho fan
## servir per amagar o tornar a mostrar la peça de roba del cos).
signal item_taken(id: StringName, count: int)
signal item_put(id: StringName, count: int)

## Malla de reserva feta a Blender (`RasoAssets`) si algú instancia un
## contenidor solt sense cap prop de Blender al darrere (`hide_visual = false`).
## Al món real tots els contenidors porten la malla del prop de la seva zona i
## aquest node només conserva la interacció, la detecció i el botí.
const FALLBACK_VISUAL_PATHS := {
	Kind.ARMARI: "res://assets/models/raso_brutalist/RB_MotelWardrobe.glb",
	Kind.CAIXA: "res://assets/models/raso_brutalist/RB_Crate.glb",
	Kind.PAPERERA: "res://assets/models/raso_brutalist/RB_TrashBin.glb",
	Kind.CONTENIDOR: "res://assets/models/raso_brutalist/RB_Dumpster.glb",
	Kind.MALETER: "res://assets/models/raso_brutalist/RB_Crate.glb",
	Kind.BOSSABROSSA: "res://assets/models/raso_brutalist/RB_TrashBag.glb",
	Kind.LLIBRERIA: "res://assets/models/raso_brutalist/RB_MotelWardrobe.glb",
}

@export var kind: Kind = Kind.ARMARI
@export var loot_table: Array = []
@export var min_items: int = 1
@export var max_items: int = 3
@export var count_min: int = 1
@export var count_max: int = 2
## Probabilitat que el contenidor sigui buit (0 = sempre té botí, 1 = mai).
@export_range(0.0, 1.0, 0.05) var empty_chance: float = 0.6
## Identificador persistent opcional. Si no és buit, l'estat d'obertura i el botí
## pendent es desen a `GameState` i no tornen a spawnejar en sortir i tornar.
var persistent_id: StringName = &""
## Si és cert, no es construeix la malla visual pròpia del contenidor: el
## propietari de l'escena hi posa al davant un moble fet a Blender (per exemple
## l'armari o la caixa Brutalista de les cases) i el contenidor només conserva
## la interacció, la detecció i el botí.
@export var hide_visual: bool = false
## Botí inicial opcional (per exemple els cadàvers, que no el tiren a l'atzar
## en obrir-se). S'aplica només si no hi ha cap estat desat per a aquest id.
var initial_entries: Array = []
## Reemplaçaments rars opcionals per als ids que surten del botí (per exemple,
## una banda medicinal que pot esdevenir un Kit de primers auxilis).
var rare_replacements: Dictionary = {}

## Si és fals, aquest contenidor no desa ni restaura l'estat a `GameState`
## (útil per a cadàvers d'NPC que no persisteixen entre escenes).
var persist_state: bool = true
## Volum local exacte del prop de Blender que fa de malla (el fixa
## `LootPropCatalog` en adjuntar el contenidor a un armari, prestatge o caixa).
var custom_aabb := AABB()
var has_custom_aabb := false

var _opened := false
var _loot_rolled := false
var _rolled: Array = []  # [{id: StringName, count: int}]
var _player_nearby := false
var _player: Node3D = null
var _prompt: Label3D
var _fallback_root: Node3D = null


func _ready() -> void:
	add_to_group("loot_sources")
	add_to_group("interaction_targets")
	if persistent_id == &"" and persist_state:
		_auto_persistent_id()
	_build_visual()
	_build_prompt()
	_build_detection_area()
	var restored := _restore_from_game_state()
	if not restored and not initial_entries.is_empty():
		_rolled = initial_entries.duplicate(true)
		_loot_rolled = true
	_refresh_prompt()


func _build_visual() -> void:
	if hide_visual:
		return
	var path := String(FALLBACK_VISUAL_PATHS.get(kind, FALLBACK_VISUAL_PATHS[Kind.CAIXA]))
	var ps := load(path) as PackedScene
	if ps == null:
		push_warning("LootContainer: falta el model de Blender %s" % path)
		return
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return
	_apply_fallback_materials(inst)
	_fallback_root = inst
	add_child(inst)


## Substitueix els materials MAT_* del GLB pels PBR del kit d'El Raso.
func _apply_fallback_materials(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				if src == null:
					continue
				var mat_name := String(src.resource_name)
				if mat_name == "":
					continue
				var mat := RasoMaterialLibrary.get_material(mat_name)
				if mat != null:
					mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_apply_fallback_materials(child)


## Cert si el contenidor es pot saquejar ara mateix. Els cadàvers ho limiten
## durant la introducció (vegeu `CorpseLoot`).
func can_loot() -> bool:
	return true


## Canvia el perfil de botí un cop creat el node (el fan servir els mòduls que
## volen un botí especial sobre un prop de Blender ja instanciat).
func configure_loot(p_kind: int, p_table: Array, p_entries: Array,
		p_empty_chance: float, p_min_items: int, p_max_items: int,
		p_count_min: int, p_count_max: int, p_persistent_id: StringName = &"",
		p_persist: bool = true) -> void:
	set("kind", p_kind)
	loot_table = p_table.duplicate()
	rare_replacements = {}
	initial_entries = p_entries.duplicate(true)
	empty_chance = p_empty_chance
	min_items = p_min_items
	max_items = p_max_items
	count_min = p_count_min
	count_max = p_count_max
	persistent_id = p_persistent_id
	persist_state = p_persist and p_persistent_id != &""
	_opened = false
	_loot_rolled = false
	_rolled = []
	if is_inside_tree():
		if persist_state and persistent_id != &"":
			_restore_from_game_state()
		if not _loot_rolled and not initial_entries.is_empty():
			_rolled = initial_entries.duplicate(true)
			_loot_rolled = true
		if _prompt != null:
			_prompt.text = _prompt_text()
			_prompt.position = _prompt_local_position()


## Assigna el volum local del prop de Blender (coordenades ja escalades a món)
## i recol·loca el prompt a sobre seu.
func set_custom_aabb(aabb: AABB) -> void:
	custom_aabb = aabb
	has_custom_aabb = aabb.size.length_squared() > 0.0001
	if _prompt != null:
		_prompt.position = _prompt_local_position()


func _build_prompt() -> void:
	_prompt = Label3D.new()
	_prompt.text = _interact_verb()
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt.visible = false
	_prompt.position = _prompt_local_position()
	add_child(_prompt)


## Posició local del prompt: sobre el prop de Blender si en té volum propi.
func _prompt_local_position() -> Vector3:
	if has_custom_aabb:
		return Vector3(
			custom_aabb.position.x + custom_aabb.size.x * 0.5,
			custom_aabb.end.y + 0.15,
			custom_aabb.position.z + custom_aabb.size.z * 0.5
		)
	return Vector3(0, _prompt_height(), 0)


## Text del prompt segons el tipus de contenidor.
func _interact_verb() -> String:
	match kind:
		Kind.PAPERERA, Kind.BOSSABROSSA:
			return "Furgar [E]"
		Kind.CONTENIDOR:
			return "Furgar al contenidor [E]"
		Kind.MALETER:
			return "Obrir el maleter [E]"
		_:
			return "Obrir [E]"


## Text complet del prompt amb l'avís `[ BUIT ]` si el botí ja està tirat i no
## hi queda res (així es veu quins contenidors són buits abans d'obrir-los).
func _prompt_text() -> String:
	var text := _interact_verb()
	if is_empty():
		text += " [ BUIT ]"
	return text


## Actualitza el text i la visibilitat del prompt segons l'estat actual.
func _refresh_prompt() -> void:
	if _prompt == null:
		return
	_prompt.text = _prompt_text()
	_prompt.visible = _player_nearby and can_loot()


## Alçada del prompt per sobre de la base del contenidor.
func _prompt_height() -> float:
	match kind:
		Kind.ARMARI, Kind.LLIBRERIA:
			return 1.6
		Kind.CAIXA:
			return 0.95
		Kind.PAPERERA:
			return 1.15
		Kind.CONTENIDOR:
			return 1.35
		Kind.MALETER:
			return 0.5
		Kind.BOSSABROSSA:
			return 0.85
		_:
			return 0.95


## Volum aproximat del contenidor per comprovar si el jugador el mira.
## Retorna (mig ample X, alçada, mig fons Z).
func _loot_bounds() -> Vector3:
	match kind:
		Kind.ARMARI, Kind.LLIBRERIA:
			return Vector3(0.575, 1.35, 0.31)
		Kind.CAIXA:
			return Vector3(0.575, 0.72, 0.39)
		Kind.PAPERERA:
			return Vector3(0.36, 0.85, 0.36)
		Kind.CONTENIDOR:
			return Vector3(1.05, 1.15, 0.65)
		Kind.MALETER:
			return Vector3(0.78, 0.20, 0.47)
		Kind.BOSSABROSSA:
			return Vector3(0.52, 0.55, 0.48)
		_:
			return Vector3(0.575, 0.72, 0.39)


func _build_detection_area() -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.5
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	add_child(area)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		_player = body
		# Tira el botí en apropar-s'hi per poder anunciar [ BUIT ] al prompt
		# sense haver-lo d'obrir abans.
		if can_loot():
			ensure_loot_rolled()
		_refresh_prompt()


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		_player = null
		_refresh_prompt()


func _player_camera() -> Camera3D:
	return InteractionAimScript.player_camera(_player)


func _look_dot(cam: Camera3D) -> float:
	if cam == null:
		return -1.0
	var lo := Vector3.ZERO
	var hi := Vector3.ZERO
	if has_custom_aabb:
		lo = custom_aabb.position
		hi = custom_aabb.end
	else:
		var bounds := _loot_bounds()
		lo = Vector3(-bounds.x, 0.0, -bounds.z)
		hi = Vector3(bounds.x, bounds.y, bounds.z)
	# El contenidor és un volum: es pot obrir mirant a qualsevol part
	# (portes/tapa, costats, part superior o inferior), no només el centre.
	return InteractionAimScript.best_grid_dot(cam, global_transform, lo, hi, Vector3i(5, 5, 5))


func _is_player_looking() -> bool:
	return _look_dot(_player_camera()) >= LOOK_MIN_DOT


## Puntuació per al gestor central: -1 si el jugador no és a prop, no s'hi pot
## saquejar o no el mira prou; si no, el producte escalar màxim amb la mirada.
func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby or GameState.modal_open or not can_loot():
		return -1.0
	var dot := _look_dot(cam)
	return dot if dot >= LOOK_MIN_DOT else -1.0


## Executa la interacció (obre la llista de botí) des del gestor central.
func interact() -> void:
	_try_open()


## Prepara el contenidor per ser saquejat: tira el botí si cal, obre la malla
## visual i desa l'estat. Retorna cert si s'ha obert ara per primera vegada.
func prepare_for_loot() -> bool:
	var newly_opened := false
	if not _loot_rolled:
		roll_loot()
	if not _opened:
		_opened = true
		_open_visual()
		newly_opened = true
	_persist_state()
	_refresh_prompt()
	return newly_opened


## Cert si aquest altre contenidor/cadàver és prou a prop per obrir-los junts.
func _is_nearby_loot(other: LootContainer) -> bool:
	if other == null or other == self or not other.is_inside_tree():
		return false
	var delta := other.global_position - global_position
	if absf(delta.y) > NEARBY_MAX_HEIGHT_DIFF:
		return false
	return Vector2(delta.x, delta.z).length() <= NEARBY_GROUP_RADIUS


## Tots els contenidors i cadàvers propers (inclòs aquest), en un clúster
## connex: si A és a prop de B i B de C, també s'obren tots tres junts.
## Aquest contenidor sempre és el primer de la llista.
func collect_nearby_loot_sources() -> Array:
	if not can_loot():
		return []
	var result: Array = [self]
	if not is_inside_tree():
		return result
	var tree := get_tree()
	if tree == null:
		return result
	var pool: Array = []
	for node in tree.get_nodes_in_group("loot_sources"):
		if node == self or not (node is LootContainer):
			continue
		var other := node as LootContainer
		if other.is_queued_for_deletion() or not other.can_loot():
			continue
		pool.append(other)
	var frontier: Array = [self]
	while not frontier.is_empty():
		var current: LootContainer = frontier.pop_front()
		var i := 0
		while i < pool.size():
			var candidate: LootContainer = pool[i]
			if current._is_nearby_loot(candidate):
				pool.remove_at(i)
				result.append(candidate)
				frontier.append(candidate)
			else:
				i += 1
	if result.size() > 2:
		var origin := global_position
		var rest := result.slice(1)
		rest.sort_custom(func(a, b) -> bool:
			return (a as Node3D).global_position.distance_squared_to(origin) \
				< (b as Node3D).global_position.distance_squared_to(origin)
		)
		result = [self] + rest
	return result


## Obre el contenidor: prepara també els contenidors/cadàvers molt propers,
## fa l'animació d'obertura i demana al HUD la llista ràpida de botí (amb una
## secció per a cadascun si n'hi ha més d'un). Si el HUD no té saqueig ràpid,
## cau a la pantalla completa (`open_loot_group`/`open_loot`).
func _try_open() -> void:
	if not can_loot():
		return
	var sources := collect_nearby_loot_sources()
	if sources.is_empty():
		return
	var any_new := false
	for s in sources:
		if s.has_method("prepare_for_loot") and bool(s.call("prepare_for_loot")):
			any_new = true
	if any_new:
		AudioDirector.play_loot(global_position)
	var tree := get_tree()
	var hud = tree.get_first_node_in_group("hud") if tree != null else null
	if hud != null:
		if hud.has_method("open_quick_loot_group"):
			hud.call("open_quick_loot_group", sources)
		elif hud.has_method("open_quick_loot"):
			hud.call("open_quick_loot", self)
		elif sources.size() > 1 and hud.has_method("open_loot_group"):
			hud.call("open_loot_group", sources)
		elif hud.has_method("open_loot"):
			hud.call("open_loot", self)


## Títol que mostra la pantalla de botí.
func loot_title() -> String:
	match kind:
		Kind.ARMARI:
			return "ARMARI"
		Kind.LLIBRERIA:
			return "LLIBRERIA"
		Kind.CAIXA:
			return "CAIXA"
		Kind.PAPERERA:
			return "PAPERERA"
		Kind.CONTENIDOR:
			return "CONTENIDOR"
		Kind.MALETER:
			return "MALETER"
		Kind.BOSSABROSSA:
			return "BOSSA D'ESCOMBRARIES"
		_:
			return "BOTÍ"


## Còpia de les entrades que queden dins del contenidor (per a la interfície).
func loot_entries() -> Array:
	return _rolled.duplicate(true)


## Treu `count` unitats de l'entrada `index`. Retorna l'objecte retirat
## `{id, count, durability}` o `{}` si l'índex o la quantitat no són vàlids.
func loot_take_at(index: int, count: int = 1) -> Dictionary:
	if index < 0 or index >= _rolled.size() or count <= 0:
		return {}
	var entry: Dictionary = _rolled[index]
	var available := int(entry.get("count", 0))
	var take := mini(count, available)
	if take <= 0:
		return {}
	var outgoing := {
		"id": StringName(entry.get("id", &"")),
		"count": take,
		"durability": float(entry.get("durability", -1.0)),
	}
	entry["count"] = available - take
	if int(entry["count"]) <= 0:
		_rolled.remove_at(index)
	_persist_state()
	item_taken.emit(StringName(outgoing["id"]), take)
	_refresh_prompt()
	return outgoing


## Desa un objecte al contenidor (per exemple, una cosa que el jugador hi vol
## deixar). Els objectes apilables del mateix id s'agrupen en una sola entrada.
func loot_put(entry: Dictionary) -> bool:
	var id := StringName(entry.get("id", &""))
	var count := int(entry.get("count", 0))
	var def := ItemDB.by_id(id)
	if def == null or count <= 0:
		return false
	var durability := float(entry.get("durability", -1.0))
	var merge := def.is_stackable()
	if merge:
		for existing in _rolled:
			if StringName(existing.get("id", &"")) == id:
				existing["count"] = int(existing.get("count", 0)) + count
				_persist_state()
				item_put.emit(id, count)
				_refresh_prompt()
				return true
	var stored := {"id": id, "count": count}
	if durability >= 0.0:
		stored["durability"] = durability
	_rolled.append(stored)
	_persist_state()
	item_put.emit(id, count)
	_refresh_prompt()
	return true


## Força el desat de l'estat actual (per exemple, just en crear un cadàver
## persistent perquè el botí inicial no canviï en recarregar l'escena).
func persist_now() -> void:
	_persist_state()


## Els models de Blender són estàtics: no hi ha portes ni tapa animada.
func _open_visual() -> void:
	pass


## Tira el botí del contenidor. La majoria de vegades queda buit (segons
## `empty_chance`); si no, tria `min_items..max_items` tipus d'objecte de la
## taula amb `count_min..count_max` unitats.
func roll_loot() -> void:
	_loot_rolled = true
	var table: Array = loot_table
	if table.is_empty():
		table = ItemDB.loot_pool()
	_rolled = generate_entries(
		table, min_items, max_items, count_min, count_max, empty_chance
	)
	apply_rare_replacements(_rolled, rare_replacements)
	_refresh_prompt()


## Tira el botí ara mateix si encara no s'havia tirat, perquè el prompt pugui
## anunciar `[ BUIT ]` abans d'obrir el contenidor.
func ensure_loot_rolled() -> void:
	if not _loot_rolled:
		roll_loot()


## Cert si el botí ja està tirat i no queda res a dins del contenidor.
func is_empty() -> bool:
	return _loot_rolled and _rolled.is_empty()


## Aplica les substitucions rares d'una llista d'entrades de botí. Cada
## substitució és `id_origen: {"id": id_destí, "chance": 0..1}`. `fixed_roll`
## (0..1) és opcional per a les proves; si és negatiu s'usa `randf()`.
static func apply_rare_replacements(entries: Array, replacements: Dictionary,
		fixed_roll: float = -1.0) -> void:
	if entries.is_empty() or replacements.is_empty():
		return
	var changed := false
	for raw in entries:
		if not (raw is Dictionary):
			continue
		var entry: Dictionary = raw as Dictionary
		var id := StringName(entry.get("id", &""))
		var raw_rule: Variant = replacements.get(id, replacements.get(String(id), null))
		if not (raw_rule is Dictionary):
			continue
		var rule: Dictionary = raw_rule as Dictionary
		var chance := clampf(float(rule.get("chance", 0.0)), 0.0, 1.0)
		var roll := fixed_roll if fixed_roll >= 0.0 else randf()
		if roll >= chance:
			continue
		var target := StringName(rule.get("id", &""))
		if target == &"" or target == id:
			continue
		entry["id"] = target
		changed = true
	if changed:
		_merge_entries(entries)


## Agrupa les entrades del mateix id després d'una substitució.
static func _merge_entries(entries: Array) -> void:
	var counts: Dictionary = {}
	var order: Array[StringName] = []
	for raw in entries:
		if not (raw is Dictionary):
			continue
		var entry: Dictionary = raw as Dictionary
		var id := StringName(entry.get("id", &""))
		if id == &"":
			continue
		if not counts.has(id):
			counts[id] = int(entry.get("count", 0))
			order.append(id)
		else:
			counts[id] = int(counts[id]) + int(entry.get("count", 0))
	entries.clear()
	for id in order:
		entries.append({"id": id, "count": int(counts[id])})


## Genera una llista d'entrades `{id, count}` a partir d'una taula i uns
## paràmetres de botí. És compartida pels contenidors i els cadàvers.
static func generate_entries(
	table: Array,
	p_min_items: int,
	p_max_items: int,
	p_count_min: int,
	p_count_max: int,
	p_empty_chance: float = 0.0,
) -> Array:
	var out: Array = []
	if table.is_empty():
		return out
	if p_empty_chance > 0.0 and randf() < p_empty_chance:
		return out
	var n := randi_range(maxi(0, p_min_items), maxi(0, p_max_items))
	var counts: Dictionary = {}
	for i in range(n):
		var id: StringName = table[randi() % table.size()] as StringName
		var c := randi_range(p_count_min, p_count_max)
		if counts.has(id):
			counts[id] = int(counts[id]) + c
		else:
			counts[id] = c
	for key in counts.keys():
		out.append({"id": key, "count": counts[key]})
	return out


## Cert si ja s'ha tirat el botí (encara que hagi sortit buit).
func has_rolled() -> bool:
	return _loot_rolled


## Cert si el contenidor ja està obert del tot.
func is_opened() -> bool:
	return _opened


func _auto_persistent_id() -> void:
	var scene_path := ""
	var house := ""
	if is_inside_tree():
		var tree := get_tree()
		if tree != null and tree.current_scene != null:
			scene_path = tree.current_scene.scene_file_path
		var gs := _game_state()
		if gs != null:
			var h = gs.get("current_house")
			if h != null:
				house = String(h)
	var pos := global_position if is_inside_tree() else position
	persistent_id = StringName("container_%s_%s_%d_%d_%d_%d" % [
		scene_path, house, int(kind),
		int(round(pos.x * 100.0)), int(round(pos.y * 100.0)), int(round(pos.z * 100.0))
	])


func _game_state() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("GameState")


func _persist_state() -> void:
	if not persist_state:
		return
	var gs := _game_state()
	if gs == null or persistent_id == &"":
		return
	var state := {"opened": _opened, "loot_rolled": _loot_rolled, "rolled": _rolled.duplicate(true)}
	for m in ["mark_container_opened", "mark_container_looted", "mark_loot_container_opened",
			"set_container_opened", "register_container_opened", "add_opened_container",
			"mark_opened", "mark_container", "mark_loot_taken", "mark_taken"]:
		if gs.has_method(m):
			var c := Callable(gs, m)
			if c.get_argument_count() >= 2:
				c.call(persistent_id, state)
			else:
				c.call(persistent_id)
	for d in ["looted_items", "taken_pickups", "looted_pickups", "picked_up_items",
			"picked_items", "taken_loot", "looted_loot", "world_loot_state", "loot_state",
			"opened_containers", "looted_containers", "opened_loot_containers"]:
		var val = gs.get(d)
		if val is Dictionary:
			(val as Dictionary)[String(persistent_id)] = state.duplicate(true)


func _restore_from_game_state() -> bool:
	if not persist_state:
		return false
	var gs := _game_state()
	if gs == null or persistent_id == &"":
		return false
	var record: Dictionary = {}
	for m in ["get_container_state", "get_loot_container_state", "get_container_loot", "get_opened_container"]:
		if gs.has_method(m):
			var r = gs.call(m, persistent_id)
			if r is Dictionary:
				record = r
				break
	if record.is_empty():
		for d in ["looted_items", "taken_pickups", "looted_pickups", "picked_up_items",
				"picked_items", "taken_loot", "looted_loot", "world_loot_state", "loot_state",
				"opened_containers", "looted_containers", "opened_loot_containers"]:
			var val = gs.get(d)
			if val is Dictionary and (val as Dictionary).has(String(persistent_id)):
				var v = (val as Dictionary)[String(persistent_id)]
				if v is Dictionary:
					record = v
				elif v == true:
					record = {"opened": true, "loot_rolled": true, "rolled": []}
				break
	if record.is_empty():
		return false
	_opened = bool(record.get("opened", false))
	var r = record.get("rolled", [])
	_rolled = r.duplicate(true) if (r is Array) else []
	_loot_rolled = bool(record.get("loot_rolled", record.has("rolled"))) \
		or not _rolled.is_empty()
	if _opened:
		_open_visual()
	return true
