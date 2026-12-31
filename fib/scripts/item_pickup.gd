class_name ItemPickup
extends Node3D
## Objecte del món que es pot recollir. Mostra un prompt "[E]" quan el jugador
## s'hi acosta i, en prémer E, intenta afegir l'objecte a l'inventari; si hi
## cap, desapareix del món. El model 3D és un GLB de Blender de
## `assets/models/item_pickups/` (`item_pickup_visuals.gd`) o, per a les armes,
## el model HERO/PSX corresponent.

const ItemPickupVisualsScript := preload("res://scripts/item_pickup_visuals.gd")
const HeroExtraAssetsScript := preload("res://scripts/hero_extra_assets.gd")
const WeaponModelLibraryScript := preload("res://scripts/weapon_model_library.gd")
const InteractionAimScript := preload("res://scripts/interaction_aim.gd")
const CatacumbesAssetsScript := preload("res://scripts/catacumbes_assets.gd")

## Llindar de mirada per recollir l'objecte (producte escalar amb la càmera).
const LOOK_MIN_DOT := 0.8

@export var item_id: StringName = &""
@export var count: int = 1
## Durabilitat de l'arma si l'objecte n'és una (per exemple, en deixar anar una
## arma gastada a terra). -1 = conserva la durabilitat màxima.
@export var durability: float = -1.0
## Identificador persistent opcional. Si no és buit, el fet d'agafar l'objecte
## es desa a `GameState` i no torna a aparèixer en sortir i tornar a entrar.
var persistent_id: StringName = &""
## Normal de la superfície on l'objecte ha quedat clavat (per exemple, una
## Quitapenas intacta en una paret). Buit si descansa a terra.
var surface_normal := Vector3.ZERO
## Si no és buit, aquest objecte desapareix quan fracassa la missió indicada
## (per exemple, la nota del contracte quan venç el termini de l'Alcalde).
var vanishes_on_quest_failed: StringName = &""
## Flags que també fan desaparèixer l'objecte (independentment de la missió).
var vanishes_on_flags: Array[String] = []

var _def: ItemDef
var _player_nearby := false
var _player: Node3D = null
var _prompt: Label3D


func _ready() -> void:
	if persistent_id == &"":
		_auto_persistent_id()
	if _should_vanish():
		queue_free()
		return
	add_to_group("interaction_targets")
	_connect_vanish_signals()
	var gs := _game_state()
	if gs != null and _is_taken(gs, persistent_id):
		queue_free()
		return
	_def = ItemDB.by_id(item_id)
	_build_visual()
	_build_prompt()
	_build_detection_area()


## Cert si l'objecte ja no ha de ser al món perquè la missió o un flag que el
## condicionen han canviat (p. ex. el contracte quan fracassa la de l'Alcalde).
func _should_vanish() -> bool:
	if not vanishes_on_quest_failed.is_empty():
		var qm := get_node_or_null("/root/QuestManager")
		if qm != null and qm.has_method("is_failed") \
				and bool(qm.call("is_failed", vanishes_on_quest_failed)):
			return true
	if not vanishes_on_flags.is_empty():
		var dm := get_node_or_null("/root/DialogueManager")
		if dm != null:
			for flag in vanishes_on_flags:
				if bool(dm.call("get_flag", flag, false)):
					return true
	return false


func _connect_vanish_signals() -> void:
	if vanishes_on_quest_failed.is_empty() and vanishes_on_flags.is_empty():
		return
	if not vanishes_on_quest_failed.is_empty():
		var qm := get_node_or_null("/root/QuestManager")
		if qm != null and qm.has_signal("quest_failed") \
				and not qm.quest_failed.is_connected(_on_quest_failed):
			qm.quest_failed.connect(_on_quest_failed)
	if not vanishes_on_flags.is_empty():
		var dm := get_node_or_null("/root/DialogueManager")
		if dm != null and dm.has_signal("flag_changed") \
				and not dm.flag_changed.is_connected(_on_flag_changed):
			dm.flag_changed.connect(_on_flag_changed)


func _on_quest_failed(quest_id: StringName) -> void:
	if quest_id == vanishes_on_quest_failed or _should_vanish():
		_vanish()


func _on_flag_changed(flag: String, _value: Variant) -> void:
	if vanishes_on_flags.has(flag) and _should_vanish():
		_vanish()


func _vanish() -> void:
	if not is_inside_tree() or is_queued_for_deletion():
		return
	visible = false
	queue_free()


## Crea un pickup d'un objecte generat en temps d'execució (per exemple, la
## Quitapenas recuperada d'un enemic o les restes de material d'un impacte).
## `index` reparteix diverses deixalles del mateix punt en espiral.
static func spawn_drop(
	parent: Node,
	world_pos: Vector3,
	drop_id: StringName,
	count: int,
	index: int = 0,
	require_ground: bool = false,
	surface_normal: Vector3 = Vector3.ZERO,
	durability: float = -1.0,
) -> ItemPickup:
	if parent == null or drop_id == &"" or count <= 0:
		return null
	var pickup := ItemPickup.new()
	pickup.item_id = drop_id
	pickup.count = count
	pickup.durability = durability
	var world := world_pos
	if surface_normal.length_squared() > 0.0001:
		# Arma intacta clavada en una paret o superfície: el pickup es col·loca
		# separat de la superfície i el model s'orienta cap a dins.
		pickup.surface_normal = surface_normal.normalized()
		world += pickup.surface_normal * Quitapenas.WALL_STICK_DISTANCE
	else:
		world += Quitapenas.drop_offset(index)
		# Els objectes generats en combat han de quedar sempre a terra: si no
		# es troba sòl (per exemple, un projectil que cau al buit), no es crea res.
		var ground := _ground_y(parent, world)
		if is_nan(ground):
			if require_ground:
				return null
			ground = world_pos.y
		world.y = ground
	if parent is Node3D:
		pickup.position = (parent as Node3D).to_local(world)
	else:
		pickup.position = world
	parent.add_child(pickup)
	return pickup


## Dona un objecte al jugador sense que es pugui perdre: si va massa carregat,
## cau a terra davant seu; si tampoc no hi pot caure (no hi ha jugador al món),
## entra igualment a l'inventari. Retorna l'entrada per a l'avís de recepció del
## HUD. La fan servir les recompenses de missió i els efectes de diàleg.
static func give_or_drop(gs: GameState, def: ItemDef, count: int) -> Dictionary:
	var visible_name := def.display_name
	if not gs.add_item(def, count):
		if _drop_near_player(def.id, count):
			visible_name += " (a terra: vas massa carregat)"
		else:
			gs.force_add_item(def, count)
	return {"kind": "item", "id": String(def.id), "name": visible_name, "count": count}


static func _drop_near_player(drop_id: StringName, count: int) -> bool:
	var tree := Engine.get_main_loop() as SceneTree
	var player := tree.get_first_node_in_group("player") as Node3D if tree != null else null
	if player == null:
		return false
	var parent: Node = tree.current_scene if tree.current_scene != null else tree.root
	var forward := -player.global_transform.basis.z
	var drop_pos := player.global_position + forward * 1.2 + Vector3.UP * 0.2
	return spawn_drop(parent, drop_pos, drop_id, count) != null


## Alçada del sòl sota un punt. Retorna NAN si no n'hi ha (fora del món).
static func _ground_y(parent: Node, at: Vector3) -> float:
	if not (parent is Node3D) or not parent.is_inside_tree():
		return NAN
	var world_3d := (parent as Node3D).get_world_3d()
	if world_3d == null:
		return NAN
	var space := world_3d.direct_space_state
	var from := at + Vector3.UP * 0.6
	var to := at + Vector3.DOWN * 8.0
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return NAN
	return float(hit.position.y) + 0.01


func _auto_persistent_id() -> void:
	var scene_path := ""
	if is_inside_tree():
		var tree := get_tree()
		if tree != null and tree.current_scene != null:
			scene_path = tree.current_scene.scene_file_path
	persistent_id = StringName("pickup_%s_%s_%d_%d_%d" % [
		scene_path, String(item_id),
		int(position.x * 100.0), int(position.y * 100.0), int(position.z * 100.0)
	])


func _game_state() -> Node:
	if not is_inside_tree():
		return null
	var tree := get_tree()
	if tree == null:
		return null
	return tree.root.get_node_or_null("GameState")


func _is_taken(gs: Node, id: StringName) -> bool:
	if gs == null or id == &"":
		return false
	return bool(gs.call("is_pickup_taken", id))


func _mark_taken() -> void:
	var gs := _game_state()
	if gs == null or persistent_id == &"":
		return
	gs.call("mark_pickup_taken", persistent_id)


# ---------------------------------------------------------------------------
#  Models visuals dels objectes: GLB de Blender (item_pickup_visuals.gd)
#  i armes HERO/PSX

func _build_visual() -> void:
	match String(item_id):
		"barra_ferro":
			_iron_bar_model(self)
		"bat_violencia", "pistola_plom":
			var weapon_root := Node3D.new()
			add_child(weapon_root)
			_weapon_model(weapon_root, item_id)
		"reliquiari":
			CatacumbesAssetsScript.spawn(self, "reliquary_box", Vector3.ZERO)
		"quitapenas":
			var knife_root := Node3D.new()
			add_child(knife_root)
			_quitapenas_model(knife_root)
		_ when WeaponCatalog.has(item_id):
			var catalog_root := Node3D.new()
			add_child(catalog_root)
			_weapon_model(catalog_root, item_id)
		_:
			# Un model propi per a cada objecte (begudes, menjar, munició,
			# materials, papers, roba...).
			ItemPickupVisualsScript.build(self, item_id)


# --- Armes -----------------------------------------------------------------

## Arma amb el model HERO de Blender. Les armes cos a
## cos queden dretes i recolzades contra la paret; les de foc, estirades de
## costat sobre la superfície. La barra de ferro fa servir `_iron_bar_model`.
func _weapon_model(parent: Node, id: StringName) -> void:
	var model := WeaponModelLibraryScript.make_world(id)
	if model == null:
		ItemPickupVisualsScript.build(parent, &"generic_parcel")
		return
	# Les fulles del catàleg també van planes a terra: dretes semblarien clavades.
	if WeaponCatalog.has(id) or (_def != null and not Combat.is_melee(_def)):
		model.rotation.z = PI * 0.5
		model.position.y = 0.02
	else:
		model.rotation.z = deg_to_rad(12.0)
	parent.add_child(model)


## Quitapenas: el mateix model que la mà i l'arma clavada, tombat a terra.
func _quitapenas_model(parent: Node) -> void:
	var model := Quitapenas.build_model()
	model.scale = Vector3.ONE * Quitapenas.PICKUP_MODEL_SCALE
	if surface_normal != Vector3.ZERO:
		# Clavada: el mànec queda cap enfora i la punta toca la superfície.
		model.quaternion = Quaternion(Vector3.UP, -surface_normal)
	else:
		model.rotation.z = deg_to_rad(90.0)
		# El pivot del model és a la base; amb la barra tombada, el radi del
		# metall queda a ras de terra sense enfonsar-se ni flotar.
		model.position.y = 0.035
	parent.add_child(model)


# --- Barra de ferro HERO ----------------------------------------------------

## La barra de ferro del món és el mateix crowbar HERO que el viewmodel
## (`HE_BarraFerro`): barra hexagonal, cisell pla i urpa forcada. Es recolza
## a la paret amb la mateixa inclinació que la resta d'armes cos a cos.
func _iron_bar_model(parent: Node) -> void:
	var model := HeroExtraAssetsScript.make("iron_bar")
	if model == null:
		push_warning("ItemPickup: falta el model HERO de la barra de ferro")
		return
	model.name = "BarraFerroModel"
	model.rotation.z = deg_to_rad(12.0)
	parent.add_child(model)


func _build_prompt() -> void:
	_prompt = Label3D.new()
	var name := _def.display_name if _def != null else String(item_id)
	var verb := "Consumir" if _def != null and _def.is_consumable() else "Agafar"
	if _def != null and _def.is_currency():
		_prompt.text = "Agafar %d %s [E]" % [count, name]
	else:
		_prompt.text = "%s %s [E]" % [verb, name]
	_prompt.font_size = 22
	_prompt.modulate = Color(0.83, 0.65, 0.25)
	_prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	# Si està clavada en una paret, el rètol surt arran del model, no un metre
	# més amunt com en un objecte que descansa a terra.
	_prompt.position = Vector3(0, 0.3, 0) if surface_normal != Vector3.ZERO \
		else Vector3(0, 0.9, 0)
	_prompt.visible = false
	add_child(_prompt)


func _build_detection_area() -> void:
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 2.0
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(_on_body_entered)
	area.body_exited.connect(_on_body_exited)
	add_child(area)


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = true
		_player = body
		if _prompt != null:
			_prompt.visible = true


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		_player_nearby = false
		_player = null
		if _prompt != null:
			_prompt.visible = false


func _player_camera() -> Camera3D:
	return InteractionAimScript.player_camera(_player)


func _look_dot(cam: Camera3D) -> float:
	if cam == null:
		return -1.0
	# L'objecte és petit però es pot agafar mirant a qualsevol part
	# (base, cos o part superior), no només al centre.
	return InteractionAimScript.best_grid_dot(cam, global_transform,
		Vector3(-0.2, 0.0, -0.2), Vector3(0.2, 0.9, 0.2), Vector3i(5, 5, 5))


func _is_player_looking() -> bool:
	return _look_dot(_player_camera()) >= LOOK_MIN_DOT


## Puntuació per al gestor central: -1 si el jugador no és a prop o no mira
## prou l'objecte; si no, el producte escalar màxim amb la mirada.
func interaction_score(cam: Camera3D) -> float:
	if not _player_nearby:
		return -1.0
	var dot := _look_dot(cam)
	return dot if dot >= LOOK_MIN_DOT else -1.0


## Executa la interacció (agafa o consumeix l'objecte) des del gestor central.
func interact() -> void:
	_interact()


## Interacció amb l'objecte: els consumibles es prenen al moment i la resta
## (armes, armadures, materials...) s'afegeixen a l'inventari.
func _interact() -> void:
	if _def == null:
		return
	if _def.is_currency():
		_collect_currency()
	elif _def.is_consumable():
		_consume()
	else:
		_grab()


## Moneda directa (Vaines): se suma al saldo sense ocupar inventari ni pes.
## No mostra cap toast central: el comptador de Vaines del HUD s'actualitza sol.
func _collect_currency() -> void:
	if count <= 0:
		return
	GameState.add_vaines(count)
	AudioDirector.play_pickup()
	_mark_taken()
	queue_free()


## Agafa l'objecte i el guarda a l'inventari. Si no hi cap, l'objecte es
## queda al món.
func _grab() -> void:
	if not GameState.inventory.has_room(_def, count):
		_feedback("Inventari ple")
		return
	var added := false
	if durability >= 0.0:
		added = GameState.inventory.add_item(_def, count, durability)
	else:
		added = GameState.add_item(_def, count)
	if not added:
		_feedback("Inventari ple")
		return
	AudioDirector.play_pickup()
	# Si reculls una arma llançable i no tens res a la mà, torna a quedar
	# equipada automàticament. Així, després de llançar l'última Quitapenas,
	# no cal obrir l'inventari per tornar-la a equipar.
	if _def.throwable and GameState.equipped_id(GameState.SLOT_WEAPON).is_empty():
		GameState.equip(_def, GameState.inventory.last_added_uid)
	if _def.is_readable():
		_read_note()
	_mark_taken()
	queue_free()


func _feedback(text: String) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		hud.show_feedback(text)


## Les notes i documents llegibles obren la interfície `NoteReader` en
## agafar-los. Si cap modal no ho permet (per exemple en una prova sense HUD),
## el text queda com a subtítol per no perdre'l.
func _read_note() -> void:
	TravelDiscovery.read_document(_def)
	var hud := get_tree().get_first_node_in_group("hud")
	if hud == null:
		return
	if hud.has_method("open_note"):
		if bool(hud.call("open_note", _def.display_name, _def.description)):
			return
	if hud.has_method("show_subtitle"):
		hud.show_subtitle("NOTA", _def.description, 9.0)


func _consume() -> void:
	if _def == null:
		return
	var is_alc := _def.id in [&"vi_blanc", &"vi_negre", &"cervesa", &"champagne", &"cognac", &"whiskey", &"vodka"]
	var is_tiza := _def.id == &"tiza"
	GameState.apply_consumable_effect(_def)
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("show_feedback"):
		if is_tiza:
			hud.show_feedback("Eufòria...")
		elif is_alc:
			hud.show_feedback("Borratxo...")
		else:
			hud.show_feedback("Consumit: %s" % _def.display_name)
	_mark_taken()
	queue_free()
