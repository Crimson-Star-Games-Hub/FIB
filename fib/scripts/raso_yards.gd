class_name RasoYards
extends RefCounted
## **Solars i vores** d'El Raso: herba seca i mates repartides per la terra que
## queda entre edificis i carrers.
##
## Els llocs lliures no s'escriuen a mà: es llegeixen les col·lisions de caixa
## que ja ha creat el món (edificis, murs, mobiliari) i s'hi afegeixen els
## paviments. Tot va en `ChunkedMultiMesh`, un lot per cel·la que desapareix de
## lluny.

const PROMENADE_SCRIPT := preload("res://scripts/raso_promenade.gd")
const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")
const VANDAL_GATE_SCRIPT := preload("res://scripts/raso_vandal_gate.gd")

const SEED := 4407
const AREA := Rect2(-78.0, -90.0, 156.0, 162.0)
const TRIES := 3200
const MAX_PLANTS := 460
## A tocar d'un mur l'herba hi creix gairebé sempre; al mig del solar, poc.
const NEAR_WALL := 1.3
const OPEN_CHANCE := 0.22
const WALL_CLEARANCE := 0.28
const SCALE_RANGE := Vector2(0.45, 1.15)
const CHUNK := 26.0
const VISIBLE_RANGE := 46.0
## Una col·lisió més gran que això és un límit del món, no un edifici.
const MAX_FOOTPRINT := 80.0
## El que penja més amunt (cornises, rètols) no treu lloc a l'herba.
const OVERHEAD := 2.0

## Paviments rectangulars sense vegetació: [x0, x1, z0, z1].
const PAVED: Array = [
	[-34.3, 34.3, -30.3, 22.3], [-10.5, 10.5, 42.0, 80.0],
	[-24.6, 16.6, -72.6, -55.4], [-78.0, 78.0, 71.4, 105.0],
	[30.6, 58.4, 26.0, 48.0], [33.0, 84.0, -36.4, -25.6],
	[36.0, 54.0, 14.5, 28.0], [64.0, 82.0, 5.0, 54.0],
]
const LINK_CLEARANCE := 5.9
const DIRT_PATH_CLEARANCE := 3.3

## Junts d'on també en surten, encara que siguin dins d'un paviment:
## [x0, z0, x1, z1, quantes].
const JOINT_RUNS: Array = [
	[-33.6, -28.0, -33.6, 21.0, 11], [33.6, -28.0, 33.6, -10.0, 5],
	[-33.0, 21.7, -10.6, 21.7, 6], [10.6, 21.7, 33.0, 21.7, 6],
	[-10.4, 52.6, -10.4, 75.0, 8], [10.4, 43.5, 10.4, 67.0, 8],
	[-68.0, 79.6, 68.0, 79.6, 16], [-23.6, -56.4, 15.6, -56.4, 7],
]
const JOINT_JITTER := 0.2

var _w
var _blocked: Array[Rect2] = []
var _paths: Array = []


func _init(world) -> void:
	_w = world


## S'ha de cridar quan ja hi ha tots els edificis i el mobiliari.
func build(parent: Node3D) -> void:
	_read_blocked()
	_paths = [[_w._west_link_path(), LINK_CLEARANCE], [_w._parking_access_path(), LINK_CLEARANCE],
		[_w._south_connector_path(), LINK_CLEARANCE], [VANDAL_GATE_SCRIPT.PATH_POINTS, DIRT_PATH_CLEARANCE]]
	var root := Node3D.new()
	root.name = "HerbaSolars"
	parent.add_child(root)
	ChunkedMultiMesh.build(root, "Herba", _entries(), CHUNK,
		[{"mesh": weed_mesh(), "suffix": "LOD0", "range_end": VISIBLE_RANGE}])


func _entries() -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var out: Array = []
	for run in JOINT_RUNS:
		for i in range(int(run[4])):
			var t := (float(i) + rng.randf()) / float(run[4])
			var p := Vector2(lerpf(run[0], run[2], t) + rng.randf_range(-JOINT_JITTER, JOINT_JITTER),
				lerpf(run[1], run[3], t) + rng.randf_range(-JOINT_JITTER, JOINT_JITTER))
			if _wall_distance(p) > WALL_CLEARANCE:
				out.append(_entry(rng, p))
	for i in range(TRIES):
		if out.size() >= MAX_PLANTS:
			break
		var p := AREA.position + Vector2(rng.randf(), rng.randf()) * AREA.size
		var chance := rng.randf()
		if is_paved(p):
			continue
		var wall := _wall_distance(p)
		if wall > WALL_CLEARANCE and (wall < NEAR_WALL or chance < OPEN_CHANCE):
			out.append(_entry(rng, p))
	return out


func _entry(rng: RandomNumberGenerator, p: Vector2) -> Array:
	var size := rng.randf_range(SCALE_RANGE.x, SCALE_RANGE.y)
	var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(size, size * rng.randf_range(0.8, 1.2), size))
	return [Transform3D(basis, Vector3(p.x, TERRAIN_SCRIPT.height(p.x, p.y), p.y)), Color.WHITE]


## Cert si el punt cau en un paviment, una calçada o un camí.
func is_paved(p: Vector2) -> bool:
	for r in PAVED:
		if p.x > float(r[0]) and p.x < float(r[1]) and p.y > float(r[2]) and p.y < float(r[3]):
			return true
	if PROMENADE_SCRIPT.contains_point(p.x, p.y, 0.3):
		return true
	for raw in _paths:
		var pts: Array = raw[0]
		for i in range(pts.size() - 1):
			if Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1]).distance_to(p) < float(raw[1]):
				return true
	return false


func _wall_distance(p: Vector2) -> float:
	var best := INF
	for r in _blocked:
		var d := (p - r.get_center()).abs() - r.size * 0.5
		best = minf(best, d.max(Vector2.ZERO).length() if maxf(d.x, d.y) > 0.0 else -1.0)
	return best


func _read_blocked() -> void:
	for raw in _w.find_children("*", "CollisionShape3D", true, false):
		var col := raw as CollisionShape3D
		if not col.shape is BoxShape3D or col.get_parent() is Area3D:
			continue
		var size := (col.shape as BoxShape3D).size
		var box: AABB = col.global_transform * AABB(size * -0.5, size)
		if maxf(box.size.x, box.size.z) < MAX_FOOTPRINT and box.end.y > 0.15 \
				and box.position.y - TERRAIN_SCRIPT.height(box.get_center().x, box.get_center().z) < OVERHEAD:
			_blocked.append(Rect2(box.position.x, box.position.z, box.size.x, box.size.z))


## Malla de la mata amb els materials posats a les superfícies: un `MultiMesh`
## no admet materials per superfície al node. També la fan servir les escenes de carretera.
static func weed_mesh() -> ArrayMesh:
	var model := HeroExtraAssets.make("weeds")
	var source := model.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var mesh := source.mesh.duplicate() as ArrayMesh
	for i in range(mesh.get_surface_count()):
		mesh.surface_set_material(i, source.get_surface_override_material(i))
	model.free()
	return mesh
