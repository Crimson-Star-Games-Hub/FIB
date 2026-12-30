class_name RasoExits
extends RefCounted
## Traçat dels camins d'El Raso **més enllà dels punts de sortida**.
##
## Cap camí no pot acabar on hi ha el trigger: ha de seguir bosc endins i fer
## un revolt perquè els arbres en tapin el final. Els portals (`raso_beach_gate`,
## `raso_vandal_gate`, `raso_caos_gate`) hi construeixen la cinta i el bosc
## (`raso_forest.gd`) hi obre el passadís amb `corridor()`, tots amb els
## mateixos punts. No és zona trepitjable: queda darrere del límit invisible.

const START_X := 84.0
const OUTER_X := 160.0
const STEP := 1.6

# --- Platja (llevant): recte i, passat `BEACH_BEND_X`, es tomba cap al sud ---
const BEACH_Z := -31.0
const BEACH_BEND_X := 96.0
const BEACH_BEND := 0.0043
const BEACH_CLEAR := 6.5

# --- Camp dels Vàndalos (ponent) ---------------------------------------------
const WEST := [
	Vector2(-82.4, 64.5), Vector2(-93.0, 64.7), Vector2(-104.0, 67.2),
	Vector2(-114.0, 72.6), Vector2(-124.0, 79.8), Vector2(-136.0, 85.8),
	Vector2(-148.0, 88.6), Vector2(-159.0, 89.6),
]
const WEST_CLEAR := 5.4

# --- Ciudad Caos (llevant, només el tram d'El Raso) ---------------------------
const CITY := [
	Vector2(80.4, 76.0), Vector2(92.0, 76.5), Vector2(104.0, 79.6),
	Vector2(116.0, 85.6), Vector2(128.0, 93.2), Vector2(142.0, 99.6),
	Vector2(159.0, 103.0),
]
const CITY_CLEAR := 6.4


## Eix del camí de la platja a la coordenada `x`.
static func beach_z(x: float) -> float:
	var past := maxf(x - BEACH_BEND_X, 0.0)
	return BEACH_Z + BEACH_BEND * past * past


## Corba suau que passa per `points`, amb un punt cada `STEP` metres.
static func curve(points: Array) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var last := points.size() - 1
	for i in range(last):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var before: Vector2 = points[maxi(i - 1, 0)]
		var after: Vector2 = points[mini(i + 2, last)]
		var steps := maxi(1, int(ceil(a.distance_to(b) / STEP)))
		for k in range(steps):
			out.append(a.cubic_interpolate(b, before, after, float(k) / float(steps)))
	out.append(points[last])
	return out


static func distance(points: Array, p: Vector2) -> float:
	var best := INF
	for i in range(points.size() - 1):
		best = minf(best, p.distance_to(
			Geometry2D.get_closest_point_to_segment(p, points[i], points[i + 1])))
	return best


## Cert si el punt cau al passadís d'algun dels camins de sortida: el bosc no
## hi pot plantar res.
static func corridor(x: float, z: float) -> bool:
	if absf(x) <= START_X or absf(x) >= OUTER_X:
		return false
	var p := Vector2(x, z)
	if x < 0.0:
		return distance(WEST, p) < WEST_CLEAR
	return absf(z - beach_z(x)) < BEACH_CLEAR or distance(CITY, p) < CITY_CLEAR
