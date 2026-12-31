extends "res://scripts/location_scene.gd"
## Arrel de l'escena de carretera (`scenes/carretera.tscn`): quina taula toca ho diu el viatge en curs. Hi posa
## el vehicle, els enemics, el botí i les sortides; el món el munta `road_world.gd`. Oberta sola des de
## l'editor, ensenya `place` sense cap viatge.

const TABLE := "res://scripts/travel/road/carretera_%s.gd"
## Segons entre que el camió s'encén i el viatge continua a peu.
const LOST_WAIT := 4.0
const LOOT_KIND := LootContainer.Kind.CAIXA
## Botins d'una sola cosa, que no són a `LootPropCatalog`: objecte, quants com a mínim i com a màxim.
const SINGLE := {"combustible": [&"combustible", 3, 6]}

## Quina carretera es veu en obrir l'escena sola: `bandits`, `gossos`, `comboi` o `escorta`.
@export var place := "bandits"

var encounter: RoadEncounter
var truck: RoadTruck


## No crida la base: aquí el viatge no s'ha acabat.
func _enter_tree() -> void:
	GameState.first_mission = false
	GameState.modal_open = false
	GameState.road.travelling = false
	# Aquí i no en sortir de viatge: si es ve d'una altra carretera, en marxar-ne els seus vius s'han tornat a apuntar.
	if GameState.pending_arrival == Journey.ROAD_ARRIVAL:
		GameState.road.clear_site()
	var journey := GameState.road.journey
	get_node("World").set("dades", load(TABLE % (String(journey.road["scene"]) if journey != null else place)))


func _after_arrival(_arrival_id: StringName, _arrived: bool) -> void:
	var world: Node3D = get_node("World")
	var start: Array = world.call("taula", "ARRIBADA", [])
	var player := get_tree().get_first_node_in_group("player") as Node3D
	player.global_position = Vector3(start[0], start[1], start[2])
	player.rotation.y = deg_to_rad(start[3])
	encounter = RoadEncounter.new()
	encounter.name = "Encontre"
	add_child(encounter)
	encounter.setup(world)
	encounter.cleared.connect(_on_cleared)
	_build_loot(world)
	_build_ends(world)
	_build_ride(world)


func _on_cleared() -> void:
	get_tree().call_group("hud", "show_feedback", "LA CARRETERA ÉS LLIURE", "quest")


## El cotxe del jugador, o el camió que es defensa.
func _build_ride(world: Node3D) -> void:
	var truck_row: Array = world.call("taula", "CAMIO", [])
	if not truck_row.is_empty():
		truck = RoadTruck.new()
		add_child(truck)
		truck.setup(truck_row[3])
		_park(truck, truck_row)
		truck.lost.connect(_on_truck_lost)
		var cabin := RoadBoarding.new()
		cabin.name = "Cabina"
		cabin.encounter = encounter
		cabin.truck = truck
		truck.add_child(cabin)
		return
	var journey := GameState.road.journey
	if journey == null or journey.kind() != Journey.VEHICLE:
		return
	var car := RoadVehicle.new()
	car.encounter = encounter
	car.setup(journey.mode)
	_park(car, world.call("taula", "COTXE", []))
	add_child(car)


func _park(node: Node3D, row: Array) -> void:
	node.position = RoadTerrain.at(row[0], row[1])
	node.rotation_degrees.y = float(row[2]) + RoadTerrain.yaw_at(row[1])


func _on_truck_lost() -> void:
	get_tree().call_group("hud", "show_feedback", "HAN CREMAT EL CAMIÓ", "damage")
	await get_tree().create_timer(LOST_WAIT).timeout
	if GameState.road.journey != null and not GameState.is_dead():
		# Amb una pantalla oberta no es pot canviar d'escena: s'espera que es tanqui.
		while GameState.modal_open:
			await get_tree().process_frame
		get_tree().call_group("hud", "leave_road", "next_fail")


func _build_ends(world: Node3D) -> void:
	var limits: Array = world.call("taula", "LIMITS", [])
	for z: float in world.call("taula", "CAPS", []):
		var end := RoadEnd.new()
		end.setup(z, limits[0] * 2.0, encounter)
		add_child(end)


func _build_loot(world: Node3D) -> void:
	var rows: Array = world.call("taula", "BOTI", [])
	for i in rows.size():
		var row: Array = rows[i]
		var at := RoadTerrain.at(row[1], row[3], row[2])
		var yaw := float(row[4]) + RoadTerrain.yaw_at(row[3])
		if row[0] != "":
			ReservaAssets.spawn(self, row[0], at, yaw)
		var single: Array = SINGLE.get(row[5], [])
		var pool: Array = LootPropCatalog.pool_for(row[5]) if single.is_empty() else [single[0]]
		LootPropCatalog.configure_for_prop(null, self, LOOT_KIND, at, yaw, pool, [], 0.0, row[6], row[7],
			1 if single.is_empty() else single[1], 2 if single.is_empty() else single[2],
			StringName("%sboti_%d" % [RoadLog.SITE, i]))
