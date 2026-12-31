class_name CampTerrain
extends RefCounted
## Terreny i traçat del **Camp dels Vàndalos**.
##
## El món és una clariana oval al mig del bosc (centre 0, −9; radis 25 m)
## envoltada de turons baixos que tanquen l'horitzó. El camí de terra ve del
## sud, serpenteja entre els arbres, creua la porta de la palissada (z ≈ 14)
## i arriba fins al clos del líder. Aquest mòdul és l'única font de veritat
## de les cotes (`height`) i del traçat (`PATH_POINTS`): el fan servir el
## terreny, el bosc, el camí, la palissada, els props i les proves.

# --- Límits del món ---------------------------------------------------------
const HALF_X := 44.0
const Z0 := -55.0
const Z1 := 56.0
const CELL := 0.75
const AREA := Rect2(-44.25, -55.0, 88.5, 111.0)
## Terreny que només es veu: el camí hi segueix després de la sortida.
const BEYOND_AREA := Rect2(-44.25, 56.0, 88.5, 48.0)

# --- Traçat del camí de terra (sud -> nord, dins la clariana) ---------------
const PATH_POINTS := [
	Vector2(-2.4, 55.5), Vector2(-3.2, 51.0), Vector2(1.6, 47.0),
	Vector2(4.4, 42.0), Vector2(3.2, 36.8), Vector2(-2.4, 32.4),
	Vector2(-5.0, 27.0), Vector2(-3.6, 22.0), Vector2(-0.8, 18.0),
	Vector2(0.0, 14.0), Vector2(0.0, 9.0), Vector2(-2.0, 3.2),
	Vector2(-3.2, -3.2), Vector2(-2.2, -9.0), Vector2(0.0, -15.0),
	Vector2(0.0, -20.5),
]
## Tram de camí passada la sortida (nord -> sud): es perd en un revolt del bosc.
const PATH_BEYOND := [
	Vector2(-2.4, 55.5), Vector2(-1.0, 60.5), Vector2(2.6, 65.6),
	Vector2(8.2, 70.2), Vector2(15.0, 74.6), Vector2(22.0, 80.0),
	Vector2(28.0, 87.0), Vector2(32.0, 96.0), Vector2(34.0, 104.0),
]
const PATH_HALF_WIDTH := 2.35
## El camí s'eixampla una mica en entrar a la clariana i a la zona del clos.
const PATH_WIDEN_Z0 := 16.0
const PATH_WIDEN_EXTRA := 0.9

# --- Clariana i relleu ------------------------------------------------------
const CLEARING_CENTER := Vector2(0.0, -9.0)
const CLEARING_RADIUS := Vector2(25.0, 25.0)
const CLEARING_EDGE_NOISE := 0.055
const RIM_START := 11.0
const RIM_HEIGHT := 2.9
const RIM_SOUTH_CORRIDOR := 0.14
const RIM_CORRIDOR_HALF := 7.5
## Passada la sortida, el corredor segueix el camí i els turons s'enfilen.
const BEYOND_Z0 := 50.0
const BEYOND_RISE := 2.6
const BOUND_HALF_X := 43.2
const BOUND_Z_MIN := -54.2
const BOUND_Z_MAX := 55.6

# --- Roderes i superfície -----------------------------------------------------
const RUT_LATERAL := 0.78
const RUT_DEPTH := 0.055
const FIRE_XZ := Vector2(2.2, -4.2)
const PIT_XZ := Vector2(11.5, -7.0)
## Capa A: terra trepitjada amb grava i herba seca. Capa B: sòl del bosc.
const TRODDEN := {"folder": "ground080", "tint": Color(0.60, 0.555, 0.475), "scale": 0.40, "roughness": 0.95, "normal": 1.0}
const LITTER := {"folder": "ground054", "tint": Color(0.235, 0.225, 0.14), "gain": 1.5, "scale": 0.40, "roughness": 0.97, "normal": 1.1}
const GRAVEL_FOLDER := "gravel043"
const GRAVEL_TINT := Vector3(0.50, 0.45, 0.37)


static func height(x: float, z: float) -> float:
	# Corona de turons baixos a mesura que ens acostem als límits del mapa.
	var ex := clampf((absf(x) - 35.0) / 9.0, 0.0, 1.0)
	var en := clampf((-z - 45.0) / 9.0, 0.0, 1.0)
	var es := clampf((z - 43.0) / 11.0, 0.0, 1.0)
	var beyond := smoothstep(BEYOND_Z0, Z1, z)
	var aside := absf(x)
	if beyond > 0.0:
		aside = lerpf(aside, distance_to_path(x, z), beyond)
	if aside < RIM_CORRIDOR_HALF:
		var corridor := smoothstep(2.4, RIM_CORRIDOR_HALF, aside)
		es *= lerpf(RIM_SOUTH_CORRIDOR, 1.0, corridor)
	var rim := smoothstep(0.0, 1.0, maxf(ex, maxf(en, es)))
	var base := 0.16 * sin(x * 0.16 + 0.8) * cos(z * 0.12) \
		+ 0.07 * sin((x - z) * 0.27)
	var flat := maxf(clearing_weight(x, z), path_weight(x, z))
	base *= lerpf(1.0, 0.22, flat)
	var bumps := 0.035 * sin(x * 1.31 + 2.0 * sin(z * 0.53)) * cos(z * 1.07 + 1.4 * sin(x * 0.41))
	base += bumps * (1.0 - 0.6 * flat)
	# Roderes i vorals del camí, abans d'entrar a la clariana.
	var out := smoothstep(14.5, 19.0, z)
	if out > 0.0:
		var d := distance_to_path(x, z)
		if d < 5.0:
			base -= RUT_DEPTH * out * exp(-pow((d - RUT_LATERAL) / 0.24, 2.0))
			base += 0.10 * out * smoothstep(1.9, 2.9, d) * (1.0 - smoothstep(3.3, 5.0, d))
	if z > Z1:
		base += BEYOND_RISE * smoothstep(Z1, Z1 + 22.0, z) * smoothstep(4.0, 15.0, aside)
	return base + rim * rim * RIM_HEIGHT


static func clearing_weight(x: float, z: float) -> float:
	var dx := (x - CLEARING_CENTER.x) / CLEARING_RADIUS.x
	var dz := (z - CLEARING_CENTER.y) / CLEARING_RADIUS.y
	var a := atan2(dz, dx)
	var wob := CLEARING_EDGE_NOISE * (sin(a * 3.0 + 0.5) * 0.65 + sin(a * 5.0 - 1.1) * 0.35)
	var d := sqrt(dx * dx + dz * dz) + wob
	return clampf((1.0 - d) / 0.10, 0.0, 1.0)


static func path_weight(x: float, z: float) -> float:
	var d := distance_to_path(x, z)
	var w := path_half_width_at(z)
	return clampf((w + 0.35 - d) / 0.7, 0.0, 1.0)


## Amplada mínima (sense el soroll de vora) del camí segons la Z.
static func path_half_width_at(z: float) -> float:
	# Dins la clariana el camí és una pista de terra més ampla.
	var t := clampf((PATH_WIDEN_Z0 - z) / 8.0, 0.0, 1.0)
	return PATH_HALF_WIDTH + PATH_WIDEN_EXTRA * smoothstep(0.0, 1.0, t)


static func distance_to_path(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var best := RasoExits.distance(PATH_POINTS, p)
	if z > BEYOND_Z0:
		best = minf(best, RasoExits.distance(PATH_BEYOND, p))
	return best


static func path_point_at(z: float) -> Vector2:
	# Retorna el punt del camí amb la Z demanada (interpolació lineal).
	for i in range(PATH_POINTS.size() - 1):
		var a: Vector2 = PATH_POINTS[i]
		var b: Vector2 = PATH_POINTS[i + 1]
		if (z <= a.y and z >= b.y) or (z >= a.y and z <= b.y):
			var t := 0.0 if absf(a.y - b.y) < 0.0001 else (z - a.y) / (b.y - a.y)
			return a.lerp(b, clampf(t, 0.0, 1.0))
	return PATH_POINTS[0]


## Vermell: terra trepitjada (1) o sòl del bosc (0). Verd: pas de gent i carros.
static func ground_color(x: float, z: float) -> Color:
	var d := distance_to_path(x, z)
	var half := path_half_width_at(z)
	var path := 1.0 - smoothstep(half - 1.1, half + 0.5, d)
	var trodden := maxf(clearing_weight(x, z), path)
	var track := 0.95 * exp(-pow((d - RUT_LATERAL) / 0.34, 2.0)) * smoothstep(12.0, 18.0, z)
	track = maxf(track, 0.55 * (1.0 - smoothstep(0.6, half, d)))
	var p := Vector2(x, z)
	track = maxf(track, 1.0 - smoothstep(1.4, 4.4, p.distance_to(FIRE_XZ)))
	track = maxf(track, 0.8 * (1.0 - smoothstep(2.6, 5.0, p.distance_to(PIT_XZ))))
	return Color(trodden, clampf(track, 0.0, 1.0), 0.0)


## Munta la malla contínua del terreny (clariana, camí i bosc es barregen al
## material) i la seva col·lisió trimesh. Retorna el node `Terreny`.
func build(parent: Node3D) -> Node3D:
	var root := Node3D.new()
	root.name = "Terreny"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "ColisioTerreny"
	root.add_child(body)
	var mat := GroundMaterial.make(TRODDEN, LITTER, {
		"yard_detail": 1.0, "tint_c": GRAVEL_TINT, "track_amount": 0.55, "sand_grey": 0.25,
		"macro_variation": 0.2, "edge_noise": 0.8, "puddle_amount": 0.7,
		"albedo_c": PbrShaderMaterial.load_tex(GRAVEL_FOLDER, "color"),
		"normal_c": PbrShaderMaterial.load_tex(GRAVEL_FOLDER, "normal"),
	})
	GroundMesh.patch(root, body, "MallaTerreny", AREA, CELL, mat, height, ground_color)
	GroundMesh.patch(root, body, "TerrenyMesEnlla", BEYOND_AREA, CELL, mat, height, ground_color)
	return root
