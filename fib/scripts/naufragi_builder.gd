extends RefCounted
## Construcció del **CSCL Europa**, el vaixell mercant de la Companyia
## Trans-Iberiana encallat a la cala.
##
## El buc és el model hero de Blender `PB_CSCLEuropa` (casc de planxes, coberta,
## superestructura amb pont i xemeneia, grues enreixades, pals, bretxa i forat a
## coberta). Aquest mòdul l'instancia amb `MansionAssets.spawn_platja`, hi afegeix
## els gravats del nom, la càrrega de contenidors (també models de Blender), les
## col·lisions del casc i la porta placeholder de la bretxa.
##
## El buc viu en coordenades locals: **+Z és la proa** (encarada a la sorra) i
## +X és estribord. L'origen és a la línia de flotació.

const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const HERO_MATERIALS := preload("res://scripts/hero_material_library.gd")

## Desplaçament de la quilla respecte de la línia de flotació.
const KEEL_Y := -2.0
const DECK_Y := 5.0
const HALF_BEAM := 5.0
const DECK_CARGO_Y := 5.40
const CONTAINER_STACK_Y := 7.94
const HULL_SIDE_X := 5.04
const NAME_Z := 5.6
const BREACH_X := -HALF_BEAM - 0.20
const FIRE_LIGHT := Color(1.0, 0.55, 0.28)

var _b


func _init(builder) -> void:
	_b = builder


## Munta el vaixell sencer sota `parent`, amb l'origen i el gir indicats.
func build(parent: Node3D, origin: Vector3, yaw: float, roll: float) -> Node3D:
	var ship := Node3D.new()
	ship.name = "CSCLEuropa"
	ship.position = origin
	ship.rotation = Vector3(0.0, yaw, roll)
	parent.add_child(ship)
	_build_hull(ship)
	_build_deck(ship)
	_build_superstructure(ship)
	_build_masts(ship)
	_build_containers(ship)
	_build_damage(ship)
	_build_entry(ship)
	return ship


func _hero(ship: Node3D, alias: String, pos: Vector3, yaw_deg := 0.0,
		collide := false, node_name := "") -> Node3D:
	return MANSION_ASSETS.spawn_platja(ship, alias, pos, yaw_deg, 1.0, collide, node_name)


# ============================================================================
#  Casc (model de Blender) i noms pintats
# ============================================================================

func _build_hull(ship: Node3D) -> void:
	var model := _hero(ship, "ship", Vector3.ZERO, 0.0, false, "CascCSCLEuropa")
	if model == null:
		return
	# Nom de la naviliera als dos costats de la proa.
	for sx in [-HULL_SIDE_X, HULL_SIDE_X]:
		var face := -PI * 0.5 if sx < 0.0 else PI * 0.5
		_b.stencil("CSCL EUROPA", Vector3(sx, 3.25, NAME_Z), face, 46, ship,
			Color(0.78, 0.76, 0.68))
		_b.stencil("TRANS-IBERIANA", Vector3(sx, 2.45, NAME_Z), face, 30, ship,
			Color(0.62, 0.60, 0.54))


# ============================================================================
#  Coberta: càrrega solta de proa
# ============================================================================

func _build_deck(ship: Node3D) -> void:
	_hero(ship, "rope_coil", Vector3(2.55, 5.12, 12.4), 25.0, false, "CordaProa")
	_hero(ship, "crate", Vector3(-2.65, 5.12, 13.2), 12.0, false, "CaixaProa")


# ============================================================================
#  Superestructura: marca de la naviliera a la xemeneia
# ============================================================================

func _build_superstructure(ship: Node3D) -> void:
	for sx in [-1.46, 1.46]:
		var face := -PI * 0.5 if sx < 0.0 else PI * 0.5
		_b.stencil("TRANS-IBERIANA", Vector3(sx, 15.6, -20.85), face, 30, ship,
			Color(0.80, 0.78, 0.70), 0.006)


# ============================================================================
#  Pals i llum de navegació de popa
# ============================================================================

func _build_masts(ship: Node3D) -> void:
	_b.add_light(Vector3(0.0, 17.55, -22.5), Color(1.0, 0.16, 0.08), 0.9, 7.0,
		ship, true)


# ============================================================================
#  Contenidors de càrrega sobre les escotilles
# ============================================================================

func _build_containers(ship: Node3D) -> void:
	# Dues files de contenidors orientats en sentit longitudinal (yaw 90°).
	var blue := _hero(ship, "container_blue", Vector3(-1.32, DECK_CARGO_Y, 3.0),
		90.0, true, "ContenidorBlau") as Node3D
	_hero(ship, "container_orange", Vector3(1.32, DECK_CARGO_Y, 3.0), 90.0, true,
		"ContenidorTaronja")
	_hero(ship, "container_green", Vector3(1.34, CONTAINER_STACK_Y, 3.0), 89.0, true,
		"ContenidorVerd")
	_hero(ship, "container_white", Vector3(-1.32, DECK_CARGO_Y, -5.8), 90.0, true,
		"ContenidorBlanc")
	# Marca de la naviliera als dos costats llargs del contenidor blau.
	if blue != null:
		_b.stencil("TRANS-IBERIANA", Vector3(0.0, 1.55, 1.27), 0.0, 30, blue,
			Color(0.74, 0.72, 0.64), 0.006)
		_b.stencil("TRANS-IBERIANA", Vector3(0.0, 1.55, -1.27), PI, 30, blue,
			Color(0.74, 0.72, 0.64), 0.006)


# ============================================================================
#  Danys: col·lisions del casc i de la superestructura
# ============================================================================

func _build_damage(ship: Node3D) -> void:
	var body := StaticBody3D.new()
	body.name = "CollisioCasc"
	ship.add_child(body)
	# Casc principal (quilla a coberta) i proa afuada.
	_b.add_collision(body, Vector3(HALF_BEAM * 2.0, DECK_Y - KEEL_Y + 0.3, 43.0),
		Vector3(0.0, (DECK_Y + KEEL_Y) * 0.5, -1.5))
	_b.add_collision(body, Vector3(8.6, DECK_Y - KEEL_Y, 7.4),
		Vector3(0.0, (DECK_Y + KEEL_Y) * 0.5, 16.0))
	_b.add_collision(body, Vector3(4.6, DECK_Y - KEEL_Y, 4.0),
		Vector3(0.0, (DECK_Y + KEEL_Y) * 0.5, 20.8))
	# Blocs de la superestructura de popa.
	_b.add_collision(body, Vector3(7.6, 9.8, 7.4), Vector3(0.0, 9.9, -19.15))
	_b.add_collision(body, Vector3(9.4, 2.3, 4.0), Vector3(0.0, 14.9, -18.4))


# ============================================================================
#  Bretxa: porta placeholder i llum tènue de l'interior
# ============================================================================

func _build_entry(ship: Node3D) -> void:
	var door = DOOR_SCRIPT.new()
	door.name = "BretxaDelCasc"
	door.width = 4.2
	door.height = 3.2
	door.position = Vector3(BREACH_X, 2.0, -2.0)
	door.rotation.y = -PI * 0.5
	door.placeholder_message = "El casc cruix i l'aigua entra per la bretxa. No hi puc entrar."
	door.prompt_text = "Examinar el buc [E]"
	door.panel_material = HERO_MATERIALS.get_material("MAT_ShipHull")
	if door.panel_material == null:
		door.panel_material = _b.mat("dark")
	door.metal_door = true
	door.handle_material = HERO_MATERIALS.get_material("MAT_Rust")
	ship.add_child(door)
	# El forat ja és al casc: la porta només hi posa la interacció i la col·lisió.
	for leaf in door.find_children("*", "MeshInstance3D", true, false):
		(leaf as MeshInstance3D).visible = false
	# Llum tènue que surt de dins del casc.
	_b.add_light(Vector3(-HALF_BEAM - 1.1, 2.4, -2.0), FIRE_LIGHT, 0.9, 5.0,
		ship, true)
