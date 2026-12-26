class_name DecalPass
extends Node3D
## Passada de decals de brutícia, humitat, guix, molsa, rovell, cartells i
## pintades sobre les escenes del joc.
##
## Cada escena 3D en porta un node amb `zone` definit. Quan l'escena ja ha
## construït el món i `HeroDressing` ja ha penjat les cortines (tres fotogrames
## de física més tard), `DecalPass` escampa els decals amb un generador
## determinista i **comprova amb un raig físic que hi hagi una paret o un terra
## de debò** al lloc triat: si no hi ha res (un buit, una porta obertíssima, un
## moble), el decal no es col·loca. Els decals tampoc no es posen darrere una
## cortina ni hi projecten a sobre (capa visual 2 de `HeroDressing`).
##
## Les sales surten del registre únic `MapScreen` (`*_ROOMS`) per no duplicar
## coordenades; els exteriors tenen rectangles de terra propis.

@export var zone: String = ""

## Configuració per zona. `damp`, `moss`, `rust` i `oil` són pesos 0..1.
const ZONE_CONFIG := {
	"mansion": {
		"seed": 1101, "wall_h": 5.2, "walls": 20, "floors": 9,
		"posters": ["poster_voluntarios"], "graffiti": 0, "blood": 0,
		"oil": 0.2, "damp": 0.5, "moss": 0.25, "rust": 0.1,
	},
	"hospital": {
		"seed": 1102, "wall_h": 6.2, "walls": 26, "floors": 12,
		"posters": ["poster_hospital", "poster_hospital", "poster_voluntarios"],
		"graffiti": 1, "blood": 2,
		"oil": 0.5, "damp": 0.9, "moss": 0.45, "rust": 0.6,
	},
	"esglesia": {
		"seed": 1103, "wall_h": 8.0, "walls": 18, "floors": 9,
		"posters": ["poster_voluntarios"], "graffiti": 0, "blood": 0,
		"oil": 0.0, "damp": 0.8, "moss": 0.5, "rust": 0.0,
	},
	"ajuntament": {
		"seed": 1104, "wall_h": 3.35, "walls": 16, "floors": 8,
		"posters": ["poster_voluntarios", "poster_mercado"], "graffiti": 1, "blood": 0,
		"oil": 0.0, "damp": 0.6, "moss": 0.3, "rust": 0.0,
	},
	"motel": {
		"seed": 1105, "wall_h": 2.95, "walls": 16, "floors": 8,
		"posters": ["poster_mercado"], "graffiti": 1, "blood": 1,
		"oil": 0.3, "damp": 0.8, "moss": 0.5, "rust": 0.3,
	},
	"casa_raso": {
		"seed": 1106, "wall_h": 2.95, "walls": 12, "floors": 6,
		"posters": ["poster_mercado"], "graffiti": 0, "blood": 0,
		"oil": 0.1, "damp": 0.7, "moss": 0.4, "rust": 0.0,
	},
	"catacumbes": {
		"seed": 1107, "wall_h": 3.2, "walls": 18, "floors": 9,
		"posters": [], "graffiti": 0, "blood": 2,
		"oil": 0.0, "damp": 1.0, "moss": 1.0, "rust": 0.2,
	},
	"clavegueram": {
		"seed": 1108, "wall_h": 3.6, "walls": 14, "floors": 8,
		"posters": [], "graffiti": 1, "blood": 0,
		"oil": 0.1, "damp": 1.0, "moss": 1.0, "rust": 0.8,
	},
	"bunker": {
		"seed": 1109, "wall_h": 3.6, "walls": 16, "floors": 8,
		"posters": [], "graffiti": 1, "blood": 0,
		"oil": 0.2, "damp": 0.8, "moss": 0.6, "rust": 0.6,
	},
	"fabrica_conserves": {
		"seed": 1110, "wall_h": 4.4, "walls": 16, "floors": 10,
		"posters": ["poster_mercado"], "graffiti": 1, "blood": 1,
		"oil": 0.6, "damp": 0.8, "moss": 0.4, "rust": 0.8,
	},
	"fabrica_hierros": {
		"seed": 1111, "wall_h": 4.4, "walls": 16, "floors": 10,
		"posters": [], "graffiti": 1, "blood": 1,
		"oil": 0.8, "damp": 0.7, "moss": 0.3, "rust": 1.0,
	},
	"fabrica_textiles": {
		"seed": 1112, "wall_h": 4.4, "walls": 16, "floors": 10,
		"posters": ["poster_mercado"], "graffiti": 1, "blood": 0,
		"oil": 0.5, "damp": 0.8, "moss": 0.4, "rust": 0.5,
	},
	"raso": {
		"seed": 1201, "exterior": true, "floors": 22,
		"floor_rects": [[-30.0, -27.0, 30.0, 19.0]],
		"floor_kinds": ["oil_stain", "oil_stain", "crack", "crack", "damp_stain", "blood_stain"],
	},
	"platja": {
		"seed": 1202, "exterior": true, "floors": 12,
		"floor_rects": [[-18.0, -8.0, 22.0, 15.0]],
		"floor_kinds": ["oil_stain", "damp_stain", "blood_stain", "moss_patch"],
	},
	"camp_vandals": {
		"seed": 1203, "exterior": true, "floors": 18,
		"floor_rects": [[-18.0, -27.0, 18.0, 8.0], [-8.0, 16.0, 8.0, 50.0]],
		"floor_kinds": ["oil_stain", "damp_stain", "blood_stain", "moss_patch",
			"crack", "blood_stain", "damp_stain"],
	},
	"caos_arrabal": {
		"seed": 1204, "exterior": true, "floors": 26,
		"floor_rects": [[-30.0, -6.0, 4.0, 22.0], [-6.0, 22.0, 6.0, 44.0],
			[16.0, -12.0, 40.0, 22.0], [4.0, -20.0, 26.0, -12.0]],
		"floor_kinds": ["oil_stain", "crack", "damp_stain", "blood_stain",
			"crack", "damp_stain", "oil_stain", "blood_stain"],
	},
	"caos_casco": {
		"seed": 1205, "exterior": true, "floors": 30,
		"floor_rects": [[-20.0, -26.0, 20.0, 22.0], [-6.0, 22.0, 6.0, 44.0],
			[18.0, -15.0, 36.0, 14.0], [-44.0, -8.0, -20.0, 36.0]],
		"floor_kinds": ["damp_stain", "crack", "moss_patch", "oil_stain",
			"blood_stain", "crack", "damp_stain", "moss_patch"],
	},
	"caos_caridad": {
		"seed": 1113, "wall_h": 6.2, "walls": 16, "floors": 8,
		"posters": ["poster_voluntarios"], "graffiti": 0, "blood": 0,
		"oil": 0.15, "damp": 0.85, "moss": 0.4, "rust": 0.15,
	},
	"caos_coso": {
		"seed": 1114, "wall_h": 5.0, "walls": 18, "floors": 12,
		"posters": [], "graffiti": 2, "blood": 5,
		"oil": 0.2, "damp": 0.45, "moss": 0.25, "rust": 0.35,
	},
	"caos_ensanche": {
		"seed": 1206, "exterior": true, "floors": 30,
		"floor_rects": [[-44.0, -8.0, -18.0, 8.0], [-18.0, -16.0, 18.0, 16.0],
			[-10.0, -28.0, 10.0, -16.0], [18.0, -36.0, 40.0, 12.0],
			[-6.0, 16.0, 6.0, 44.0]],
		"floor_kinds": ["oil_stain", "crack", "damp_stain", "blood_stain",
			"crack", "oil_stain", "moss_patch", "damp_stain"],
	},
	"caos_embajada": {
		"seed": 1115, "wall_h": 7.2, "walls": 8, "floors": 5,
		"posters": [], "graffiti": 0, "blood": 0,
		"oil": 0.08, "damp": 0.12, "moss": 0.04, "rust": 0.06,
	},
	"caos_estacion": {
		"seed": 1207, "exterior": true, "floors": 32,
		"floor_rects": [[-44.0, -34.0, 44.0, -22.0], [-34.0, -20.0, 34.0, 8.0],
			[-44.0, -20.0, -22.0, 8.0], [22.0, -20.0, 44.0, 8.0],
			[-4.0, 8.0, 4.0, 32.0], [-40.0, 30.0, 40.0, 44.0]],
		"floor_kinds": ["oil_stain", "crack", "damp_stain", "blood_stain",
			"oil_stain", "crack", "damp_stain", "moss_patch"],
	},
	"caos_almacen": {
		"seed": 1116, "wall_h": 6.5, "walls": 14, "floors": 9,
		"posters": [], "graffiti": 1, "blood": 1,
		"oil": 0.7, "damp": 0.6, "moss": 0.3, "rust": 0.6,
	},
}

const MAX_ATTEMPTS := 8
const WALL_CAST_DISTANCE := 2.6
const WALL_BOUND_TOLERANCE := 0.68
const WALL_MARGIN := 0.65
const FLOOR_MARGIN := 0.7
const DECAL_OFFSET := 0.02
const EXT_RAY_FROM_Y := 3.6
const EXT_RAY_TO_Y := -1.6
## Marge al voltant d'una cortina perquè cap cartell ni pintada no hi caigui
## al darrere o al costat mateix.
const CLOTH_DECOR_MARGIN := 0.12

var _space: PhysicsDirectSpaceState3D
var _rng := RandomNumberGenerator.new()
var _placed := 0
var _failed := 0
var _cloth_aabbs: Array[AABB] = []


func _ready() -> void:
	if zone.is_empty():
		return
	add_to_group("decal_pass")
	call_deferred("_build")


func _build() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	# Un fotograma més que HeroDressing: així les cortines ja són col·locades i
	# els decals de paret les poden esquivar.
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
		_collect_cloth_aabbs()
		_scatter_interior(cfg)


## Recull l'AABB mundial de cada cortina `Dress_cloth_drape` per no col·locar-hi
## cap decal de paret al darrere ni a sobre.
func _collect_cloth_aabbs() -> void:
	_cloth_aabbs.clear()
	if not is_inside_tree():
		return
	for node in get_tree().get_nodes_in_group("hero_dressed"):
		if not String((node as Node).name).begins_with("Dress_cloth_drape"):
			continue
		if not (node is Node3D):
			continue
		var box := _node_world_aabb(node as Node3D)
		if box.size.length_squared() > 0.0001:
			_cloth_aabbs.append(box)


func _node_world_aabb(node: Node3D) -> AABB:
	var out := AABB()
	var any := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			out = mi.global_transform * mi.get_aabb()
			any = true
	for child in node.get_children():
		var sub := _node_world_aabb(child as Node3D) if child is Node3D else _empty_aabb()
		if sub.size.length_squared() > 0.0001:
			out = sub if not any else out.merge(sub)
			any = true
	return out


func _empty_aabb() -> AABB:
	return AABB()


## Cert si un decal de paret situat a `wall_pos` (ja desplaçat cap a la sala)
## amb la mida `size` trepitja l'AABB d'una cortina, amb un marge de seguretat.
static func wall_decal_overlaps_cloth(wall_pos: Vector3, normal: Vector3, size: Vector2,
		cloth_aabb: AABB, margin := CLOTH_DECOR_MARGIN) -> bool:
	var n := Vector3(normal.x, 0.0, normal.z)
	if n.length_squared() < 0.5:
		return false
	n = n.normalized()
	var tangent := Vector3(-n.z, 0.0, n.x)
	var half_w := size.x * 0.5 + margin
	var half_h := size.y * 0.5 + margin
	var box := AABB(wall_pos - tangent * half_w - Vector3.UP * half_h - n * 0.06, Vector3.ZERO)
	box = box.expand(wall_pos + tangent * half_w + Vector3.UP * half_h - n * 0.06)
	box = box.expand(wall_pos - tangent * half_w - Vector3.UP * half_h + n * 0.42)
	box = box.expand(wall_pos + tangent * half_w + Vector3.UP * half_h + n * 0.42)
	return box.intersects(cloth_aabb)


static func rooms_for(zone_name: String) -> Array:
	match zone_name:
		"mansion":
			return MapScreen.MANSION_ROOMS
		"hospital":
			return MapScreen.HOSPITAL_ROOMS
		"esglesia":
			return MapScreen.ESGLESIA_ROOMS
		"ajuntament":
			return MapScreen.AJUNTAMENT_ROOMS
		"motel":
			return MapScreen.MOTEL_ROOMS
		"casa_raso":
			return MapScreen.CASA_RASO_ROOMS
		"catacumbes":
			return MapScreen.CATACUMBES_ROOMS
		"clavegueram":
			return MapScreen.CLAVEGUERAM_ROOMS
		"bunker":
			return MapScreen.BUNKER_ROOMS
		"fabrica_conserves":
			return MapScreen.FACTORY_CONSERVES_ROOMS
		"fabrica_hierros":
			return MapScreen.FACTORY_HIERROS_ROOMS
		"fabrica_textiles":
			return MapScreen.FACTORY_TEXTILES_ROOMS
		"raso":
			return MapScreen.RASO_ROOMS
		"platja":
			return MapScreen.PLATJA_ROOMS
		"camp_vandals":
			return MapScreen.CAMP_VANDALS_ROOMS
		"caos_casco":
			return MapScreen.CAOS_CASCO_ROOMS
		"caos_caridad":
			return MapScreen.CAOS_CARIDAD_ROOMS
		"caos_coso":
			return MapScreen.CAOS_COSO_ROOMS
		"caos_ensanche":
			return MapScreen.CAOS_ENSANCHE_ROOMS
		"caos_embajada":
			return MapScreen.CAOS_EMBAJADA_ROOMS
		"caos_estacion":
			return MapScreen.CAOS_ESTACION_ROOMS
		"caos_almacen":
			return MapScreen.CAOS_ALMACEN_ROOMS
	return []


static func ground_rooms(zone_name: String) -> Array:
	var out: Array = []
	for room in rooms_for(zone_name):
		if int(room.get("floor", 0)) == 0:
			out.append(room)
	return out


# ============================================================================
#  Interiors
# ============================================================================

func _scatter_interior(cfg: Dictionary) -> void:
	var rooms := ground_rooms(zone)
	if rooms.is_empty():
		return
	var wall_h := float(cfg.get("wall_h", 4.0))

	# Cartells i pintades: fixes a alçada de vista.
	for poster in cfg.get("posters", []):
		for attempt in range(MAX_ATTEMPTS):
			if _try_wall(String(poster), rooms, wall_h, 1.55, 0.035, Vector2.ZERO):
				break
	for i in range(int(cfg.get("graffiti", 0))):
		var gk := "graffiti_no_futuro" if _rng.randf() < 0.6 else "graffiti_resistid"
		var gy := _rng.randf_range(1.55, maxf(1.6, minf(wall_h - 0.85, 1.95)))
		for attempt in range(MAX_ATTEMPTS):
			if _try_wall(gk, rooms, wall_h, gy, 0.03, Vector2.ZERO):
				break

	# Pool de decals de paret segons els pesos de la zona.
	var pool: Array[String] = ["plaster_chip", "crack"]
	for i in range(maxi(1, int(round(6.0 * float(cfg.get("damp", 0.5)))))):
		pool.append("damp_stain")
		pool.append("damp_streak")
	for i in range(int(round(5.0 * float(cfg.get("moss", 0.4))))):
		pool.append("moss_patch")
	for i in range(int(round(5.0 * float(cfg.get("rust", 0.3))))):
		pool.append("rust_streak")
	for i in range(int(cfg.get("walls", 12))):
		var kind: String = pool[_rng.randi() % pool.size()]
		_try_wall(kind, rooms, wall_h, -1.0, 0.10, Vector2.ZERO)

	# Terres.
	var floor_pool: Array[String] = ["damp_stain", "crack"]
	var oil_w := float(cfg.get("oil", 0.3))
	if oil_w > 0.05:
		floor_pool.append("oil_stain")
		if oil_w > 0.45:
			floor_pool.append("oil_stain")
	if float(cfg.get("moss", 0.4)) > 0.3:
		floor_pool.append("moss_patch")
	for i in range(int(cfg.get("floors", 8))):
		var fk: String = floor_pool[_rng.randi() % floor_pool.size()]
		_try_floor(fk, rooms)
	for i in range(int(cfg.get("blood", 0))):
		if not _try_floor("blood_stain", rooms):
			_try_wall("blood_stain", rooms, wall_h, _rng.randf_range(0.5, 1.4), 0.15, Vector2.ZERO)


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


func _wall_y_range(kind: String, wall_h: float) -> Vector2:
	match kind:
		"damp_stain":
			return Vector2(0.45, minf(1.5, wall_h * 0.5))
		"damp_streak":
			return Vector2(0.9, minf(2.3, wall_h - 0.5))
		"moss_patch":
			return Vector2(0.3, minf(0.95, wall_h * 0.35))
		"rust_streak":
			return Vector2(1.0, minf(2.4, wall_h - 0.2))
		"plaster_chip":
			return Vector2(0.9, maxf(1.2, minf(2.8, wall_h - 0.8)))
		"crack":
			return Vector2(1.2, maxf(1.4, minf(3.2, wall_h - 0.8)))
		"blood_stain":
			return Vector2(0.4, minf(1.6, wall_h - 0.6))
	return Vector2(1.1, maxf(1.2, minf(2.2, wall_h - 0.7)))


func _tint_opts(kind: String) -> Dictionary:
	var spec := DecalLibrary.spec(kind)
	var base_tint: Color = spec.get("tint", Color.WHITE)
	return {"tint": ZonePalette.decal_tint(zone, kind, base_tint)}


func _try_wall(kind: String, rooms: Array, wall_h: float, fixed_y: float,
		roll_range: float, fixed_size: Vector2) -> bool:
	var tex := DecalLibrary.texture(kind)
	if tex == null:
		return false
	var size := fixed_size if fixed_size.x > 0.0 else DecalDresser.random_size(kind, _rng)
	var room := _pick_room(rooms)
	var x0 := float(room.get("x0", 0.0))
	var x1 := float(room.get("x1", 0.0))
	var z0 := float(room.get("z0", 0.0))
	var z1 := float(room.get("z1", 0.0))
	var side := _rng.randi_range(0, 3)
	var normal: Vector3
	var along0: float
	var along1: float
	match side:
		0:  # paret oest (x = x0), normal +X
			normal = Vector3(1, 0, 0)
			along0 = minf(z0, z1)
			along1 = maxf(z0, z1)
		1:  # paret est (x = x1), normal -X
			normal = Vector3(-1, 0, 0)
			along0 = minf(z0, z1)
			along1 = maxf(z0, z1)
		2:  # paret nord (z = z0), normal +Z
			normal = Vector3(0, 0, 1)
			along0 = minf(x0, x1)
			along1 = maxf(x0, x1)
		_:  # paret sud (z = z1), normal -Z
			normal = Vector3(0, 0, -1)
			along0 = minf(x0, x1)
			along1 = maxf(x0, x1)

	var span := along1 - along0
	var margin := maxf(WALL_MARGIN, size.x * 0.5 + 0.2)
	if span <= margin * 2.0:
		return false
	var along := _rng.randf_range(along0 + margin, along1 - margin)
	var y := fixed_y if fixed_y > 0.0 else _rng.randf_range(0.0, 1.0)
	if fixed_y <= 0.0:
		var yr := _wall_y_range(kind, wall_h)
		y = _rng.randf_range(yr.x, maxf(yr.x + 0.05, yr.y))
	var min_y := size.y * 0.5 + DECAL_OFFSET
	var max_y := maxf(min_y + 0.05, wall_h - size.y * 0.5 - DECAL_OFFSET)
	y = clampf(y, min_y, max_y)

	var along_axis_is_z := side <= 1
	var start: Vector3
	var dir: Vector3
	var bound: float
	if along_axis_is_z:
		bound = x0 if side == 0 else x1
		start = Vector3(bound + float(normal.x) * WALL_CAST_DISTANCE, y, along)
		dir = -normal
	else:
		bound = z0 if side == 2 else z1
		start = Vector3(along, y, bound + float(normal.z) * WALL_CAST_DISTANCE)
		dir = -normal

	var hit := _cast(start, start + dir * (WALL_CAST_DISTANCE + 0.4))
	if hit.is_empty():
		_failed += 1
		return false
	if not (hit.get("collider") is StaticBody3D):
		_failed += 1
		return false
	var n: Vector3 = hit["normal"]
	if n.dot(-dir) < 0.85 or absf(n.y) > 0.25:
		_failed += 1
		return false
	var pos: Vector3 = hit["position"]
	var wall_coord := pos.x if along_axis_is_z else pos.z
	if absf(wall_coord - bound) > WALL_BOUND_TOLERANCE:
		_failed += 1
		return false

	var nrm := Vector3(n.x, 0.0, n.z)
	if nrm.length_squared() < 0.1:
		_failed += 1
		return false
	nrm = nrm.normalized()
	var candidate_pos := pos + nrm * DECAL_OFFSET
	for cloth_aabb in _cloth_aabbs:
		if wall_decal_overlaps_cloth(candidate_pos, nrm, size, cloth_aabb):
			_failed += 1
			return false
	var roll := _rng.randf_range(-roll_range, roll_range) if roll_range > 0.0 else 0.0
	var decal := DecalDresser.make_wall(kind, candidate_pos, nrm, size, roll, _tint_opts(kind))
	add_child(decal)
	_placed += 1
	return true


func _try_floor(kind: String, rooms: Array) -> bool:
	var tex := DecalLibrary.texture(kind)
	if tex == null:
		return false
	var room := _pick_room(rooms)
	var x0 := float(room.get("x0", 0.0)) + FLOOR_MARGIN
	var x1 := float(room.get("x1", 0.0)) - FLOOR_MARGIN
	var z0 := float(room.get("z0", 0.0)) + FLOOR_MARGIN
	var z1 := float(room.get("z1", 0.0)) - FLOOR_MARGIN
	if x1 <= x0 or z1 <= z0:
		return false
	var x := _rng.randf_range(x0, x1)
	var z := _rng.randf_range(z0, z1)
	var size := DecalDresser.random_size(kind, _rng, 1.1)
	var hit := _cast(Vector3(x, 0.95, z), Vector3(x, -0.45, z))
	if hit.is_empty() or not (hit.get("collider") is StaticBody3D):
		_failed += 1
		return false
	var n: Vector3 = hit["normal"]
	var pos: Vector3 = hit["position"]
	if n.y < 0.9 or pos.y > 0.45 or pos.y < -0.45:
		_failed += 1
		return false
	var decal := DecalDresser.make_floor(kind, pos + Vector3.UP * 0.012, size, _rng.randf() * TAU, _tint_opts(kind))
	add_child(decal)
	_placed += 1
	return true


# ============================================================================
#  Exteriors (El Raso i la platja): només decals de terra
# ============================================================================

func _scatter_exterior(cfg: Dictionary) -> void:
	var rects: Array = cfg.get("floor_rects", [])
	var kinds: Array = cfg.get("floor_kinds", ["oil_stain", "crack"])
	if rects.is_empty() or kinds.is_empty():
		return
	var wanted := int(cfg.get("floors", 12))
	for i in range(wanted):
		var kind := String(kinds[_rng.randi() % kinds.size()])
		if DecalLibrary.texture(kind) == null:
			continue
		var rect: Array = rects[_rng.randi() % rects.size()]
		var x := _rng.randf_range(float(rect[0]), float(rect[2]))
		var z := _rng.randf_range(float(rect[1]), float(rect[3]))
		var hit := _cast(Vector3(x, EXT_RAY_FROM_Y, z), Vector3(x, EXT_RAY_TO_Y, z))
		if hit.is_empty() or not (hit.get("collider") is StaticBody3D):
			_failed += 1
			continue
		var n: Vector3 = hit["normal"]
		if n.y < 0.85:
			_failed += 1
			continue
		var pos: Vector3 = hit["position"]
		if pos.y > EXT_RAY_FROM_Y or pos.y < EXT_RAY_TO_Y:
			_failed += 1
			continue
		var size := DecalDresser.random_size(kind, _rng, 1.25)
		var decal := DecalDresser.make_floor(kind, pos + Vector3.UP * 0.015, size, _rng.randf() * TAU, _tint_opts(kind))
		add_child(decal)
		_placed += 1


func _cast(from: Vector3, to: Vector3) -> Dictionary:
	if _space == null:
		return {}
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return _space.intersect_ray(query)


## Nombre de decals col·locats (útil per a proves i diagnòstic).
func placed_count() -> int:
	return _placed


## Nombre d'intents descartats pels raigs (sense paret/terra).
func failed_count() -> int:
	return _failed
