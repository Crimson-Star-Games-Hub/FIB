class_name HeroDressing
extends Node3D
## Passada de decoració HERO de la Fase C: papers solts, rotllos de cable,
## males herbes, teles amb plecs, lones, planxes tortes repenjades i la llar
## Art Deco. Com `DecalPass`, cada escena 3D en porta un node amb la `zone`, i
## dos fotogrames de física després d'arrencar escampa els props amb un
## generador determinista validant cada col·locació amb un raig físic
## (`intersect_ray`) contra un `StaticBody3D`: mai no queden props flotants ni
## dins d'una paret. Les sales surten del registre únic `MapScreen`.

@export var zone: String = ""

const MAX_ATTEMPTS := 10
const WALL_CAST_DISTANCE := 2.6
const WALL_BOUND_TOLERANCE := 0.78
const WALL_MARGIN := 0.75
const FLOOR_MARGIN := 0.8
## HE_ClothDrape té els plecs del darrere fins a 0,134 m darrere del seu origen
## (costat de la paret). El muntatge s'ha d'allunyar de la paret com a mínim
## aquest fons escalat més un marge, o la cortina queda incrustada al mur.
const CLOTH_BACK_EXTENT := 0.134
const CLOTH_WALL_MARGIN := 0.025
## Capa visual 2 reservada als props de HeroDressing: els decals no hi
## projecten (vegeu `DecalDresser.DECOR_SKIP_LAYER`).
const DECOR_SKIP_LAYER := 1 << 1

## Configuració per zona: comptes de cada tipus de prop.
const ZONE_CONFIG := {
	"mansion": {
		"seed": 3101, "papers": 1, "cables": 0, "weeds": 0, "tarps": 0, "drapes": 0,
		"panels": 0, "hearth_room": "Vestíbul", "hearth_attempts": 18,
	},
	"hospital": {
		"seed": 3102, "papers": 7, "cables": 3, "weeds": 0, "tarps": 0, "drapes": 2, "panels": 0,
	},
	"esglesia": {
		"seed": 3103, "papers": 2, "cables": 0, "weeds": 2, "tarps": 0, "drapes": 0, "panels": 1,
	},
	"ajuntament": {
		"seed": 3104, "papers": 4, "cables": 1, "weeds": 0, "tarps": 0, "drapes": 1, "panels": 1,
	},
	"motel": {
		"seed": 3105, "papers": 3, "cables": 1, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0,
	},
	"casa_raso": {
		"seed": 3106, "papers": 3, "cables": 1, "weeds": 0, "tarps": 0, "drapes": 1, "panels": 0,
	},
	"catacumbes": {
		"seed": 3107, "papers": 1, "cables": 0, "weeds": 0, "tarps": 1, "drapes": 1, "panels": 1,
	},
	"clavegueram": {
		"seed": 3108, "papers": 2, "cables": 2, "weeds": 0, "tarps": 1, "drapes": 0, "panels": 2,
	},
	"bunker": {
		"seed": 3109, "papers": 3, "cables": 2, "weeds": 0, "tarps": 1, "drapes": 0, "panels": 1,
	},
	"fabrica_conserves": {
		"seed": 3110, "papers": 5, "cables": 2, "weeds": 1, "tarps": 0, "drapes": 0, "panels": 0,
	},
	"fabrica_hierros": {
		"seed": 3111, "papers": 5, "cables": 2, "weeds": 0, "tarps": 0, "drapes": 0, "panels": 0,
	},
	"fabrica_textiles": {
		"seed": 3112, "papers": 4, "cables": 2, "weeds": 1, "tarps": 0, "drapes": 0, "panels": 0,
	},
	"raso": {
		"seed": 3201, "exterior": true, "floor_rects": [[-30.0, -27.0, 30.0, 19.0]],
		"papers": 4, "cables": 0, "weeds": 10, "tarps": 0, "drapes": 0, "panels": 0,
	},
	"platja": {
		"seed": 3202, "exterior": true, "floor_rects": [[-18.0, -8.0, 22.0, 15.0]],
		"papers": 3, "cables": 0, "weeds": 7, "tarps": 1, "drapes": 0, "panels": 0,
	},
	"camp_vandals": {
		"seed": 3203, "exterior": true,
		"floor_rects": [[-9.0, -21.0, 7.0, -12.0], [-18.0, -25.0, 16.0, -14.0]],
		"papers": 3, "cables": 0, "weeds": 3, "tarps": 0, "drapes": 0, "panels": 0,
	},
	"caos_arrabal": {
		"seed": 3204, "exterior": true,
		"floor_rects": [[-30.0, -6.0, 4.0, 22.0], [16.0, -12.0, 40.0, 22.0],
			[-10.0, 22.0, 10.0, 42.0]],
		"papers": 8, "cables": 0, "weeds": 11, "tarps": 2, "drapes": 0, "panels": 0,
	},
	"caos_casco": {
		"seed": 3205, "exterior": true,
		"floor_rects": [[-20.0, -26.0, 20.0, 22.0], [-6.0, 22.0, 6.0, 42.0],
			[18.0, -15.0, 36.0, 14.0], [-44.0, 4.0, -24.0, 32.0]],
		"papers": 9, "cables": 0, "weeds": 12, "tarps": 2, "drapes": 0, "panels": 0,
	},
	"caos_caridad": {
		"seed": 3113, "papers": 2, "cables": 0, "weeds": 1, "tarps": 1,
		"drapes": 2, "panels": 0,
	},
	"caos_coso": {
		"seed": 3114, "papers": 3, "cables": 0, "weeds": 0, "tarps": 1,
		"drapes": 2, "panels": 1,
	},
	"caos_ensanche": {
		"seed": 3206, "exterior": true,
		"floor_rects": [[-44.0, -8.0, -18.0, 8.0], [-18.0, -16.0, 18.0, 16.0],
			[-10.0, -28.0, 10.0, -16.0], [18.0, -36.0, 40.0, 12.0],
			[-8.0, 16.0, 8.0, 42.0]],
		"papers": 10, "cables": 0, "weeds": 9, "tarps": 2, "drapes": 0, "panels": 0,
	},
	"caos_embajada": {
		"seed": 3115, "papers": 0, "cables": 0, "weeds": 0, "tarps": 0,
		"drapes": 0, "panels": 0,
	},
	"caos_estacion": {
		"seed": 3207, "exterior": true,
		"floor_rects": [[-44.0, -34.0, 44.0, -22.0], [-34.0, -20.0, 34.0, 8.0],
			[-44.0, -20.0, -22.0, 8.0], [22.0, -20.0, 44.0, 8.0],
			[-4.0, 8.0, 4.0, 32.0], [-40.0, 30.0, 40.0, 44.0]],
		"papers": 10, "cables": 0, "weeds": 9, "tarps": 3, "drapes": 0, "panels": 0,
	},
	"caos_almacen": {
		"seed": 3116, "papers": 4, "cables": 2, "weeds": 0, "tarps": 2,
		"drapes": 1, "panels": 1,
	},
}

## Escala [min, max] de cada prop per donar varietat.
const KIND_SCALE := {
	"paper_scatter": [0.85, 1.2],
	"cable_coil": [0.85, 1.25],
	"weeds": [0.7, 1.45],
	"tarp_fold": [0.85, 1.15],
}

var _space: PhysicsDirectSpaceState3D
var _rng := RandomNumberGenerator.new()
var _placed := 0
var _failed := 0


func _ready() -> void:
	if zone.is_empty():
		return
	add_to_group("hero_dressing")
	call_deferred("_build")


func _build() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_inside_tree():
		return
	var world := get_world_3d()
	if world == null:
		return
	_space = world.direct_space_state
	if _space == null:
		return
	var cfg: Dictionary = ZONE_CONFIG.get(zone, {})
	if cfg.is_empty():
		return
	_rng.seed = int(cfg.get("seed", 1))
	if bool(cfg.get("exterior", false)):
		_scatter_exterior(cfg)
	else:
		_scatter_interior(cfg)
	WoodGrain.apply_to_loose(self)


static func rooms_for_zone(zone_name: String) -> Array:
	return DecalPass.ground_rooms(zone_name)


func _scatter_interior(cfg: Dictionary) -> void:
	var rooms := rooms_for_zone(zone)
	if rooms.is_empty():
		return
	for i in range(int(cfg.get("papers", 0))):
		_place_floor("paper_scatter", rooms, 0.0)
	for i in range(int(cfg.get("cables", 0))):
		_place_floor("cable_coil", rooms, 0.0)
	for i in range(int(cfg.get("weeds", 0))):
		_place_floor("weeds", rooms, 0.0)
	for i in range(int(cfg.get("tarps", 0))):
		_place_floor("tarp_fold", rooms, 0.0)
	for i in range(int(cfg.get("drapes", 0))):
		_place_wall("cloth_drape", rooms, 2.3, 2.35, 0.05, false)
	for i in range(int(cfg.get("panels", 0))):
		_place_wall("leaning_panel", rooms, 0.7, 0.0, 0.16, false)
	var hearth_room := String(cfg.get("hearth_room", ""))
	if not hearth_room.is_empty():
		_place_hearth(hearth_room, int(cfg.get("hearth_attempts", 14)))


func _scatter_exterior(cfg: Dictionary) -> void:
	var rects: Array = cfg.get("floor_rects", [])
	if rects.is_empty():
		return
	for kind in ["paper_scatter", "cable_coil", "weeds", "tarp_fold"]:
		var count := int(cfg.get(String(kind).replace("paper_scatter", "papers")
			.replace("cable_coil", "cables").replace("weeds", "weeds").replace("tarp_fold", "tarps"), 0))
		for i in range(count):
			_place_floor_exterior(kind, rects)


# ============================================================================
#  Col·locació
# ============================================================================

## Distància del pla de paret a l'origen d'una cortina `cloth_drape` perquè
## cap plec del darrere no entri al mur.
static func cloth_wall_offset(scale_f: float) -> float:
	return CLOTH_BACK_EXTENT * scale_f + CLOTH_WALL_MARGIN


## Posa les malles d'un prop decoratiu a la capa 2 perquè cap decal de paret
## o terra no s'hi projecti a sobre (les cortines onegen i el cartell quedaria
## imprès damunt la tela).
static func mark_decor_visual_layers(node: Node) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = DECOR_SKIP_LAYER
	for child in node.get_children():
		mark_decor_visual_layers(child)


## Cert si el cos tocat pertany a una porta, finestra o prop amb col·lisió
## (no a l'estructura de la paret).
static func _is_fixture_collider(collider: Variant) -> bool:
	var cur := collider as Node
	var depth := 0
	while cur != null and depth < 3:
		if cur.has_meta(&"fib_asset") or cur.has_method("_toggle"):
			return true
		var lower := String(cur.name).to_lower()
		if lower.contains("porta") or lower.contains("door") or lower.contains("window") or lower.contains("finestra"):
			return true
		cur = cur.get_parent()
		depth += 1
	return false


func _floor_hit(rooms: Array, floor_y: float) -> Dictionary:
	var room := _pick_room(rooms)
	var x0 := float(room.get("x0", 0.0)) + FLOOR_MARGIN
	var x1 := float(room.get("x1", 0.0)) - FLOOR_MARGIN
	var z0 := float(room.get("z0", 0.0)) + FLOOR_MARGIN
	var z1 := float(room.get("z1", 0.0)) - FLOOR_MARGIN
	if x1 <= x0 or z1 <= z0:
		return {}
	var x := _rng.randf_range(x0, x1)
	var z := _rng.randf_range(z0, z1)
	var hit := _cast(Vector3(x, floor_y + 0.80, z), Vector3(x, floor_y - 0.5, z))
	if hit.is_empty() or not (hit.get("collider") is StaticBody3D):
		return {}
	var n: Vector3 = hit["normal"]
	var pos: Vector3 = hit["position"]
	if n.y < 0.9 or absf(pos.y - floor_y) > 0.40:
		return {}
	return hit


func _place_floor(kind: String, rooms: Array, floor_y: float) -> bool:
	for attempt in range(4):
		var hit := _floor_hit(rooms, floor_y)
		if hit.is_empty():
			_failed += 1
			continue
		_spawn_floor_decoration(kind, hit["position"])
		return true
	return false


func _place_floor_exterior(kind: String, rects: Array) -> bool:
	for attempt in range(4):
		var rect: Array = rects[_rng.randi() % rects.size()]
		var x := _rng.randf_range(float(rect[0]), float(rect[2]))
		var z := _rng.randf_range(float(rect[1]), float(rect[3]))
		var hit := _cast(Vector3(x, 4.0, z), Vector3(x, -1.8, z))
		if hit.is_empty() or not (hit.get("collider") is StaticBody3D):
			_failed += 1
			continue
		var n: Vector3 = hit["normal"]
		var pos: Vector3 = hit["position"]
		if n.y < 0.85 or pos.y > 3.5 or pos.y < -1.5:
			_failed += 1
			continue
		_spawn_floor_decoration(kind, pos)
		return true
	return false


func _spawn_floor_decoration(kind: String, pos: Vector3) -> void:
	var sc := 1.0
	if KIND_SCALE.has(kind):
		var r: Array = KIND_SCALE[kind]
		sc = _rng.randf_range(float(r[0]), float(r[1]))
	var yaw := _rng.randf() * 360.0
	var node := HeroExtraAssets.spawn(self, kind, pos + Vector3.UP * 0.006, yaw, sc, false,
		"Dress_%s_%d" % [kind, _placed])
	if node != null:
		node.add_to_group("hero_dressed")
		mark_decor_visual_layers(node)
		_placed += 1
	else:
		_failed += 1


func _pick_room(rooms: Array) -> Dictionary:
	var total := 0.0
	for room in rooms:
		total += _room_area(room)
	var pick := _rng.randf() * total
	for room in rooms:
		pick -= _room_area(room)
		if pick <= 0.0:
			return room
	return rooms[rooms.size() - 1]


static func _room_area(room: Dictionary) -> float:
	var w := float(room.get("x1", 0.0)) - float(room.get("x0", 0.0))
	var d := float(room.get("z1", 0.0)) - float(room.get("z0", 0.0))
	return maxf(1.0, w * d)


func _wall_hit(rooms: Array, y: float, require_room: Dictionary = {}) -> Dictionary:
	var room := require_room if not require_room.is_empty() else _pick_room(rooms)
	var x0 := float(room.get("x0", 0.0))
	var x1 := float(room.get("x1", 0.0))
	var z0 := float(room.get("z0", 0.0))
	var z1 := float(room.get("z1", 0.0))
	var side := _rng.randi_range(0, 3)
	var normal: Vector3
	var along0: float
	var along1: float
	match side:
		0:
			normal = Vector3(1, 0, 0)
			along0 = minf(z0, z1)
			along1 = maxf(z0, z1)
		1:
			normal = Vector3(-1, 0, 0)
			along0 = minf(z0, z1)
			along1 = maxf(z0, z1)
		2:
			normal = Vector3(0, 0, 1)
			along0 = minf(x0, x1)
			along1 = maxf(x0, x1)
		_:
			normal = Vector3(0, 0, -1)
			along0 = minf(x0, x1)
			along1 = maxf(x0, x1)
	var span := along1 - along0
	if span <= WALL_MARGIN * 2.0:
		return {}
	var along := _rng.randf_range(along0 + WALL_MARGIN, along1 - WALL_MARGIN)
	var along_is_z := side <= 1
	var bound := (x0 if side == 0 else x1) if along_is_z else (z0 if side == 2 else z1)
	var start := Vector3(bound + normal.x * WALL_CAST_DISTANCE, y, along) if along_is_z \
		else Vector3(along, y, bound + normal.z * WALL_CAST_DISTANCE)
	var dir := -normal
	var hit := _cast(start, start + dir * (WALL_CAST_DISTANCE + 0.4))
	if hit.is_empty() or not (hit.get("collider") is StaticBody3D):
		return {}
	# No es pengen cortines ni planxes sobre portes, finestres ni mobles amb
	# col·lisió: el raig ha d'encertar la paret de debò.
	if _is_fixture_collider(hit.get("collider")):
		return {}
	var n: Vector3 = hit["normal"]
	if n.dot(-dir) < 0.85 or absf(n.y) > 0.25:
		return {}
	var pos: Vector3 = hit["position"]
	var wall_coord := pos.x if along_is_z else pos.z
	if absf(wall_coord - bound) > WALL_BOUND_TOLERANCE:
		return {}
	var flat := Vector3(n.x, 0.0, n.z)
	if flat.length_squared() < 0.1:
		return {}
	hit["flat_normal"] = flat.normalized()
	return hit


func _place_wall(kind: String, rooms: Array, hit_height: float, origin_height: float,
		normal_offset: float, collide: bool) -> bool:
	for attempt in range(MAX_ATTEMPTS):
		var hit := _wall_hit(rooms, hit_height)
		if hit.is_empty():
			_failed += 1
			continue
		var normal: Vector3 = hit["flat_normal"]
		var pos: Vector3 = hit["position"]
		var scale_f := _rng.randf_range(0.92, 1.08) if kind == "cloth_drape" else 1.0
		if kind == "cloth_drape":
			normal_offset = cloth_wall_offset(scale_f)
		var loc: Vector3
		if origin_height > 0.0:
			loc = Vector3(pos.x + normal.x * normal_offset, origin_height,
				pos.z + normal.z * normal_offset)
		else:
			# Base a terra (planxa repenjada): el raig dona la paret, el terra és y=0.
			loc = Vector3(pos.x + normal.x * normal_offset, 0.008,
				pos.z + normal.z * normal_offset)
		var yaw := rad_to_deg(atan2(normal.x, normal.z))
		var node := HeroExtraAssets.spawn(self, kind, loc, yaw, scale_f, collide,
			"Dress_%s_%d" % [kind, _placed])
		if node != null:
			node.add_to_group("hero_dressed")
			mark_decor_visual_layers(node)
			_placed += 1
			return true
		_failed += 1
	return false


func _place_hearth(room_name: String, attempts: int) -> bool:
	var target := {}
	for room in rooms_for_zone(zone):
		if String(room.get("name", "")) == room_name:
			target = room
			break
	if target.is_empty():
		return false
	for attempt in range(attempts):
		var hit := _wall_hit([target], 0.85, target)
		if hit.is_empty():
			_failed += 1
			continue
		var normal: Vector3 = hit["flat_normal"]
		var pos: Vector3 = hit["position"]
		# La llar té ~0,31 m de fons: l'origen va 0,32 m endins de la paret.
		var loc := Vector3(pos.x + normal.x * 0.32, 0.004, pos.z + normal.z * 0.32)
		var yaw := rad_to_deg(atan2(normal.x, normal.z))
		var node := HeroExtraAssets.spawn(self, "hearth", loc, yaw, 1.0, true,
			"Hero_Hearth")
		if node != null:
			node.add_to_group("hero_dressed")
			mark_decor_visual_layers(node)
			_placed += 1
			return true
		_failed += 1
	return false


func _cast(from: Vector3, to: Vector3) -> Dictionary:
	if _space == null:
		return {}
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return _space.intersect_ray(query)


func placed_count() -> int:
	return _placed


func failed_count() -> int:
	return _failed
