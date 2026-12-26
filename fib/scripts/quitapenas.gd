class_name Quitapenas
extends RefCounted
## Arma llançable: un tros de metall amb un cargol lligat a la punta.
##
## Es pot equipar com qualsevol arma (mal de Rovell) i, en atacar, es llança
## contra el primer objectiu impactat. També es pot llançar directament des de
## l'inventari amb l'acció `throw` ([G]). Cada llançament consumeix una unitat.
##
## Quan impacta es tira el resultat de recuperació:
##   - **60%** intacta: queda clavada a l'enemic i es pot recollir del cadàver.
##   - **25%** trencada: només se'n recupera una part del material de crafteig,
##     o només els cargols o només el metall.
##   - **15%** esmicolada: no se'n recupera res.
##
## El joc no guarda cap estat global de la Quitapenas: cada impacte retorna un
## diccionari amb el resultat i els objectes que deixarà al món. Així el combat,
## l'enemic i el HUD comparteixen una única regla de balanç.

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")

const ITEM_ID := &"quitapenas"
const METAL_ID := &"ferro_vell"
const SCREW_ID := &"cargols"

## Abast màxim del llançament (raycast des de la càmera).
const THROW_RANGE := 30.0
## Temps que dura el gest de llançament abans de deixar anar el projectil.
const THROW_ANIM_TIME := 0.14
## Escales del model 3D en cada context: el projectil i l'arma clavada són més
## petits que el viewmodel; el pickup queda lleugerament reduït.
const PROJECTILE_MODEL_SCALE := 0.55
const STUCK_MODEL_SCALE := 0.58
const PICKUP_MODEL_SCALE := 0.82
## Distància entre la superfície i el node del pickup quan l'arma hi queda
## clavada (la punta del model toca la paret i el mànec queda cap enfora).
const WALL_STICK_DISTANCE := 0.62
## Durada de l'animació de trencament abans que desapareguin els fragments i
## apareguin els materials recuperables a terra.
const BREAK_ANIM_TIME := 0.42
## Petit retard extra perquè el material no aparegui al mateix fotograma que
## l'esclat de fragments.
const BREAK_LOOT_DELAY := 0.32
## Per sobre d'aquest component vertical es considera terra o sostre i no una
## paret on l'arma s'hagi de quedar clavada.
const WALL_MAX_NORMAL_Y := 0.7

## Probabilitats d'impacte (les tres sumen 1.0).
const SHATTER_CHANCE := 0.15
const BREAK_CHANCE := 0.25

## Quantitats de reserva si la recepta no es pot llegir (mai hauria de passar).
const FALLBACK_METAL_COUNT := 1
const FALLBACK_SCREW_COUNT := 2

## Dispersió dels objectes que cauen a terra (angle auri perquè no se superposin).
const SCATTER_GOLDEN_ANGLE := 2.399963
const DROP_RADIUS_BASE := 0.28
const DROP_RADIUS_STEP := 0.07

enum Outcome { INTACT, BROKEN, SHATTERED }


## Cert si l'objecte és una Quitapenas (o una variant que la conservi).
static func is_quitapenas(def: ItemDef) -> bool:
	return def != null and def.throwable and def.id == ITEM_ID


## Cert si el resultat d'impacte deixa l'arma sencera (no trencada).
static func is_intact(result: Dictionary) -> bool:
	return int(result.get("outcome", Outcome.SHATTERED)) == Outcome.INTACT


## Materials de crafteig declarats a la recepta oficial.
static func recipe_materials() -> Dictionary:
	return Crafting.recipe(ITEM_ID).get("materials", {})


## Quantitat d'un material de crafteig que torna quan l'arma es trenca.
static func recipe_count(material_id: StringName) -> int:
	var fallback := FALLBACK_SCREW_COUNT if material_id == SCREW_ID \
		else FALLBACK_METAL_COUNT
	return maxi(1, int(recipe_materials().get(material_id, fallback)))


## Resol el resultat d'un impacte a partir dels dos tirs aleatoris [0..1).
## És pur per poder provar els llindars sense dependre de randf().
static func outcome_for_roll(roll: float, material_roll: float = 0.5) -> Dictionary:
	if roll < SHATTER_CHANCE:
		return {"outcome": Outcome.SHATTERED, "material": &"", "drops": []}
	if roll < SHATTER_CHANCE + BREAK_CHANCE:
		var material := SCREW_ID if material_roll < 0.5 else METAL_ID
		return {
			"outcome": Outcome.BROKEN,
			"material": material,
			"drops": [{"id": material, "count": recipe_count(material)}],
		}
	return {
		"outcome": Outcome.INTACT,
		"material": &"",
		"drops": [{"id": ITEM_ID, "count": 1}],
	}


## Tira el resultat d'impacte amb un generador opcional (els tests en passen un).
static func roll_impact(rng: RandomNumberGenerator = null) -> Dictionary:
	var roll := randf()
	var material_roll := randf()
	if rng != null:
		roll = rng.randf()
		material_roll = rng.randf()
	return outcome_for_roll(roll, material_roll)


## Objectes que deixa al món un resultat d'impacte: [{id, count}].
static func drop_entries(result: Dictionary) -> Array:
	var drops: Array = result.get("drops", [])
	return drops.duplicate(true)


## Primer objecte llançable de l'inventari (null si no n'hi ha cap).
static func find_in_inventory() -> ItemDef:
	if GameState.inventory == null:
		return null
	for stack in GameState.inventory.stacks():
		var def: ItemDef = stack.def
		if def != null and def.throwable:
			return def
	return null


## Treu una unitat de la primera arma llançable de l'inventari i la retorna.
## És el punt únic que consumeix la Quitapenas en llançar-la.
static func take_from_inventory() -> ItemDef:
	var def := find_in_inventory()
	if def == null:
		return null
	if not GameState.inventory.remove_item(def.id, 1):
		return null
	return def


## Model 3D reutilitzable (viewmodel, pickup i arma clavada a l'enemic).
## Un tros de metall rovellat, lleugerament tort, amb un cargol lligat a dalt.
static func build_model() -> Node3D:
	var root := Node3D.new()
	root.name = "QuitapenasModel"
	var rust := MaterialFactoryScript.make_material(
		Color(0.30, 0.16, 0.08), 0.88, 0.55, 0.8, 4.0, 701
	)
	var steel := MaterialFactoryScript.make_material(
		Color(0.46, 0.47, 0.49), 0.42, 0.92, 0.5, 2.2, 702
	)
	var rope := MaterialFactoryScript.make_material(
		Color(0.28, 0.20, 0.11), 0.98, 0.0, 0.9, 5.0, 703
	)

	# Barra principal, més gruixuda a la base (pom) que a la punta.
	_add_mesh(root, _cyl(0.027, 0.040, 0.72), Vector3(0.0, 0.36, 0.0), Vector3.ZERO, rust)
	# Punta doblegada cap a un costat: no és una arma fabricada amb precisió.
	_add_mesh(root, _cyl(0.022, 0.026, 0.20), Vector3(0.035, 0.80, 0.0),
		Vector3(0.0, 0.0, deg_to_rad(-18.0)), rust)
	# Cargol travessat a la punta.
	_add_mesh(root, _cyl(0.014, 0.014, 0.21), Vector3(0.0, 0.73, 0.0),
		Vector3(0.0, 0.0, deg_to_rad(90.0)), steel)
	# Cap hexagonal del cargol.
	_add_mesh(root, _cyl(0.041, 0.041, 0.036, 6), Vector3(0.108, 0.73, 0.0),
		Vector3(0.0, 0.0, deg_to_rad(90.0)), steel)
	# Rosca del cargol (anells prims al llarg de la tija).
	for i in range(3):
		_add_mesh(root, _cyl(0.019, 0.019, 0.008),
			Vector3(-0.026 - float(i) * 0.038, 0.73, 0.0),
			Vector3(0.0, 0.0, deg_to_rad(90.0)), steel)
	# Corda que lliga el cargol a la barra.
	var knot := TorusMesh.new()
	knot.inner_radius = 0.040
	knot.outer_radius = 0.072
	knot.rings = 16
	knot.ring_segments = 8
	_add_mesh(root, knot, Vector3(0.0, 0.69, 0.0), Vector3.ZERO, rope)
	# Un segon bucle més fluix, perquè sembli una lligadura improvisada.
	_add_mesh(root, knot, Vector3(0.0, 0.615, 0.0), Vector3(0.0, deg_to_rad(35.0), 0.0), rope)
	return root


## Desplaçament en espiral per repartir les deixalles d'un impacte a terra.
static func drop_offset(index: int) -> Vector3:
	var angle := float(index) * SCATTER_GOLDEN_ANGLE
	var radius := DROP_RADIUS_BASE + float(index) * DROP_RADIUS_STEP
	return Vector3(cos(angle) * radius, 0.02, sin(angle) * radius)


static func _cyl(top: float, bottom: float, height: float, segments := 16) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = segments
	return c


static func _add_mesh(
	parent: Node,
	mesh: Mesh,
	pos: Vector3,
	rot: Vector3,
	mat: Material,
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.material_override = mat
	parent.add_child(mi)
	return mi
