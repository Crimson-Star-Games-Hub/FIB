class_name PlatjaShell
extends RefCounted
## Obra de la **Platja del Naufragi**: el far emblanquinat, la casa de la Confraria de Pescadors, el mur de contenció de
## ponent, els blocs d'escullera, l'embarcador de fusta, les baranes del camí
## i la fita de pedra. Tots els models són GLB fets a Blender (`PB_*`) i es
## carreguen amb `MansionAssets.spawn_platja`.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const TRAVEL_LANDMARK_SCRIPT := preload("res://scripts/travel_landmark.gd")

const COAST_STATION_POS := Vector3(-27.0, 0.0, 2.0)
const COAST_STATION_YAW := 180.0
const SEAWALL_Z := 11.55
const SEAWALL_XS := [-39.0, -33.0, -27.0, -21.0, -15.0]
const SAILOR_CHEST_POS := Vector3(-16.9, 0.0, 6.6)
const JETTY_X := -22.0
const JETTY_DECK_Y := 0.55
const JETTY_ZS := [-16.5, -22.5, -28.5]
const JETTY_BROKEN_Z := -34.4
const FITA_POS := Vector3(-10.5, 0.0, 11.5)
const LAMP_WARM := Color(1.0, 0.72, 0.40)
const LIGHTHOUSE_LIGHT_LOCAL := Vector3(0.0, 18.6, 0.0)

var _b
var _rng := RandomNumberGenerator.new()


func _init(builder) -> void:
	_b = builder
	_rng.seed = 20261219


## Munta tota l'obra civil de la cala sota `parent`, excepte el far.
func build_infrastructure(parent: Node3D) -> void:
	build_coast_station(parent)
	build_seawall(parent)
	build_breakwater(parent)
	build_jetty(parent)
	build_fita(parent)


func _hero(parent: Node, alias: String, pos: Vector3, yaw_deg := 0.0,
		scale_f := 1.0, collide := false, node_name := "", radius := -1.0) -> Node3D:
	# Amb `radius` >= 0 la peça reposa sobre el terreny; si no, la cota és absoluta.
	if radius >= 0.0:
		pos.y += PlatjaTerrain.rest(pos.x, pos.z, radius)
	return MANSION_ASSETS.spawn_platja(parent, alias, pos, yaw_deg, scale_f,
		collide, node_name)


# ============================================================================
#  Far
# ============================================================================

func build_lighthouse(parent: Node3D, pos: Vector3) -> Node3D:
	var root := _hero(parent, "lighthouse", pos, 0.0, 1.0, false, "Far")
	if root == null:
		return null
	# Rètol pintat a la torre, sobre el portal.
	_b.stencil("FARO DE EL RASO", Vector3(0.0, 4.92, 2.44), 0.0, 36, root,
		Color(0.14, 0.15, 0.14), 0.0068)
	_b.add_light(LIGHTHOUSE_LIGHT_LOCAL, LAMP_WARM, 3.4, 30.0, root, true)
	return root


# ============================================================================
#  Caseta de la Confraria de Pescadors (campament dels saquejadors al costat)
# ============================================================================

func build_coast_station(parent: Node3D) -> Node3D:
	var root := _hero(parent, "coast_station", COAST_STATION_POS,
		COAST_STATION_YAW, 1.0, true, "CasetaDeLaCosta", 2.5)
	if root == null:
		return null
	_b.stencil("COFRADIA DE PESCADORES", Vector3(-1.25, 2.94, 1.99), 0.0, 32,
		root, Color(0.74, 0.72, 0.63), 0.0062)
	# Fanal del portal i llum tènue sota la toldilla.
	_b.add_light(Vector3(0.75, 2.80, 2.25), LAMP_WARM, 1.25, 7.5, root, true)
	return root


# ============================================================================
#  Mur de contenció de ponent
# ============================================================================

func build_seawall(parent: Node3D) -> void:
	for i in range(SEAWALL_XS.size()):
		var x: float = SEAWALL_XS[i]
		_hero(parent, "seawall", Vector3(x, 0.0, SEAWALL_Z), 180.0 + _rng.randf_range(-1.2, 1.2),
			1.0, true, "MurContencio%d" % (i + 1), 1.0)


# ============================================================================
#  Blocs d'escullera i trencaones
# ============================================================================

func build_breakwater(parent: Node3D) -> void:
	var blocks := [
		[Vector3(-36.5, 0.0, -12.2), 20.0, 1.0, true],
		[Vector3(-33.2, -0.35, -13.6), 55.0, 1.05, false],
		[Vector3(-30.0, 0.0, -11.8), 80.0, 0.95, true],
		[Vector3(-18.0, 0.0, -12.6), 15.0, 1.0, true],
		[Vector3(31.0, 0.0, -11.7), 10.0, 1.0, true],
		[Vector3(34.4, -0.35, -13.4), 40.0, 1.05, false],
		[Vector3(38.0, 0.0, -11.0), 75.0, 0.95, true],
		[Vector3(-42.5, -0.45, -21.5), 30.0, 1.0, false],
		[Vector3(-33.5, -0.55, -25.0), 60.0, 1.05, false],
	]
	for i in range(blocks.size()):
		var spec: Array = blocks[i]
		_hero(parent, "breakwater", spec[0], float(spec[1]), float(spec[2]),
			bool(spec[3]), "BlocEscullera%d" % (i + 1), 0.6)


# ============================================================================
#  Embarcador de fusta
# ============================================================================

## Caixa de mariner al costat del bot salvavides, amb l'impermeable del Naufragi i un full
## del quadern de bord, que parla de Barcelona.
static func sailor_chest() -> LootContainer:
	var chest := LootContainer.new()
	chest.name = "CaixaDeMariner"
	chest.kind = LootContainer.Kind.CAIXA
	chest.persistent_id = &"platja_caixa_mariner"
	chest.initial_entries = [
		{"id": &"impermeable_naufragi", "count": 1},
		{"id": &"full_quadern_bord", "count": 1},
		{"id": ItemDB.VAINES_ITEM_ID, "count": 35},
		{"id": &"bateria", "count": 2},
	]
	chest.position = SAILOR_CHEST_POS
	chest.rotation.y = 0.5
	return chest


func build_jetty(parent: Node3D) -> void:
	for i in range(JETTY_ZS.size()):
		_hero(parent, "jetty_slab", Vector3(JETTY_X, JETTY_DECK_Y, float(JETTY_ZS[i])),
			0.0 if i % 2 == 0 else 180.0, 1.0, true, "TramEmbarcador%d" % (i + 1))
	_hero(parent, "jetty_broken", Vector3(JETTY_X, JETTY_DECK_Y - 0.12, JETTY_BROKEN_Z),
		3.0, 1.0, false, "EmbarcadorTrencat")
	# Restes del campament sobre la fusta del moll.
	_hero(parent, "rope_coil", Vector3(JETTY_X + 0.55, JETTY_DECK_Y + 0.01, -21.2),
		40.0, 1.0, false, "CordaEmbarcador")


# ============================================================================
#  Baranes del camí de la costa
# ============================================================================

func build_path_rails(parent: Node3D, path_points: Array, path_half_width: float) -> void:
	# [tram, t dins del tram, costat (-1 esquerra / +1 dreta)]
	var specs := [
		[0, 0.55, -1.0], [1, 0.5, 1.0], [2, 0.5, -1.0], [3, 0.55, 1.0],
		[4, 0.5, -1.0], [5, 0.5, 1.0], [6, 0.55, -1.0], [7, 0.5, 1.0],
		[8, 0.5, -1.0], [10, 0.5, 1.0],
	]
	var offset := path_half_width - 0.30
	for i in range(specs.size()):
		var seg: int = specs[i][0]
		var t: float = specs[i][1]
		var side: float = specs[i][2]
		if seg < 0 or seg >= path_points.size() - 1:
			continue
		var a: Vector3 = path_points[seg]
		var c: Vector3 = path_points[seg + 1]
		var dir := Vector3(c.x - a.x, 0.0, c.z - a.z)
		if dir.length() < 0.05:
			continue
		dir = dir.normalized()
		var right := dir.cross(Vector3.UP)
		var p := a.lerp(c, t) + right * side * offset
		p.y = lerpf(a.y, c.y, t) - 0.10
		var yaw_deg := rad_to_deg(atan2(-dir.z, dir.x))
		_hero(parent, "guardrail", p, yaw_deg, 1.0, true, "BaranaCami%d" % (i + 1))


# ============================================================================
#  Fita de la platja (futur viatge ràpid)
# ============================================================================

func build_fita(parent: Node3D) -> Node3D:
	var root := _hero(parent, "fita", FITA_POS, 15.0, 1.0, false, "FitaDeLaPlatja", 0.4)
	# Fita física del mapa provincial: en apropar-s'hi el jugador es descobreix
	# el Naufragi i s'obre la ruta des d'El Raso.
	var landmark = TRAVEL_LANDMARK_SCRIPT.new()
	landmark.name = "FitaViatgeNaufragi"
	landmark.location_id = &"naufragi"
	landmark.radius = 5.0
	if root != null:
		landmark.position = Vector3(0.0, 1.1, 0.0)
		root.add_child(landmark)
	else:
		landmark.position = FITA_POS + Vector3(0.0, 1.1, 0.0)
		parent.add_child(landmark)
	if root == null:
		return null
	_b.stencil("EL RASO", Vector3(0.0, 1.22, 0.36), 0.0, 24, root,
		Color(0.72, 0.70, 0.61), 0.0032)
	return root
