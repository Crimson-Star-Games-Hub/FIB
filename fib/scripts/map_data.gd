extends RefCounted
## Dades del mapa local. El plànol de cada lloc (sales, escales i buits, amb el
## tipus de zona `kind` i la descripció `desc` que surt en passar-hi el ratolí)
## és a la seva fitxa, `scripts/locations/<id>.gd`; `MAPS` els reuneix.
##
## IMPORTANT: si es fa un canvi estructural a una escena (sales noves, parets
## que divideixen espais, canvis de planta, escales...), cal actualitzar-ne la
## fitxa. Els canvis petits de decoració no calen reflectir-se al mapa.

const DEFAULT_MAP := "mansion"

# Límit de canvi de planta segons l'alçada Y del jugador (mansió: F0=0/C0=6, F1=7/C1=13).
const FLOOR_Y_LIMIT := 6.5

const LocationRegistryScript := preload("res://scripts/locations/location_registry.gd")

# Definicions de mapes per escena. Cada mapa té el seu nom, escena, plantes,
# límits del món, sales, escales i buits.
static var MAPS: Dictionary = LocationRegistryScript.maps()

# Zones d'altres mapes que queden explorades en visitar un mapa amb interior.
# Clau: mapa on és el jugador; valor: llista de {map, room} que s'han de marcar
# com a explorats. Els edificis amb interior no es poden trepitjar al plànol
# exterior (la porta fa la transició abans d'entrar-hi), així que visitar
# l'interior —o aparèixer-hi directament— ha de revelar l'edifici del carrer.
static var MAP_VISIT_ZONES: Dictionary = LocationRegistryScript.table("id", "visit_zones")


static func map_ids() -> Array:
	return MAPS.keys()


## Zones enllaçades que s'han d'explorar en visitar `map_id` (còpia de la llista).
static func visit_zones_for_map(map_id: String) -> Array:
	var links = MAP_VISIT_ZONES.get(map_id, [])
	if not (links is Array):
		return []
	return links.duplicate(true)


static func map_definition(map_id: String) -> Dictionary:
	return MAPS.get(map_id, MAPS[DEFAULT_MAP])


## Edificis on no s'entra (`[x0, x1, z0, z1]`), convertits en rectangles.
static func blocks_for_map(map_id: String, floor: int) -> Array:
	var out: Array = []
	if floor != 0:
		return out
	for b: Array in map_definition(map_id).get("blocks", []):
		out.append({"x0": b[0], "x1": b[1], "z0": b[2], "z1": b[3]})
	return out


static func map_id_for_scene(scene_path: String) -> String:
	var def := LocationRegistryScript.by_scene(scene_path)
	return def.id if def != null else DEFAULT_MAP


static func floor_names_for_map(map_id: String) -> Array:
	return map_definition(map_id).get("floors", ["PLANTA ÚNICA"])


static func rooms_in_map(map_id: String) -> Array:
	return map_definition(map_id).get("rooms", [])


static func rooms_for_map(map_id: String, floor: int) -> Array:
	var out: Array = []
	for r in rooms_in_map(map_id):
		if int(r.floor) == floor:
			out.append(r)
	return out


## Text que es dibuixa damunt d'una zona. El camp `label` de la definició pot
## ser `false` (zona sense etiqueta) o un text curt; si no hi és, s'usa el nom.
static func room_label(room: Dictionary) -> String:
	var label = room.get("label", true)
	if label is bool:
		return String(room.get("name", "")) if label else ""
	return String(label)


## Text descriptiu de la sala (només es mostra en passar-hi el ratolí).
static func room_desc(room: Dictionary) -> String:
	return String(room.get("desc", ""))


## Tipus de zona per estil·lar el plànol ("room", "corridor", "building"...).
static func room_kind(room: Dictionary) -> String:
	return String(room.get("kind", "room"))


static func stairs_for_map(map_id: String, floor: int) -> Array:
	var out: Array = []
	for s in map_definition(map_id).get("stairs", []):
		if int(s.floor) == floor:
			out.append(s)
	return out


static func void_for_map(map_id: String, floor: int) -> Dictionary:
	var voids: Dictionary = map_definition(map_id).get("voids", {})
	return voids.get(floor, {})


static func void_label_for_map(map_id: String) -> String:
	return String(map_definition(map_id).get("void_label", "Vestíbul (buit)"))


static func bounds_for_map(map_id: String) -> Dictionary:
	return map_definition(map_id).get("bounds", {"x0": -34.0, "x1": 34.0, "z0": -33.0, "z1": 28.0})


static func floor_for_y(y: float) -> int:
	return 1 if y >= FLOOR_Y_LIMIT else 0


## Planta corresponent a una alçada per a un mapa concret. Els mapes amb
## `floor_height` (com l'ajuntament) es divideixen en franges regulars; la
## mansió conserva el llindar clàssic de dues plantes.
static func floor_for_map_y(map_id: String, y: float) -> int:
	var def := map_definition(map_id)
	var floors := floor_names_for_map(map_id)
	if floors.size() <= 1:
		return 0
	if def.has("floor_height"):
		var h := maxf(0.1, float(def["floor_height"]))
		return clampi(int(floor(y / h)), 0, floors.size() - 1)
	return floor_for_y(y)


## Àlies de compatibilitat: mapa de la mansió.
static func rooms_for_floor(floor: int) -> Array:
	return rooms_for_map(DEFAULT_MAP, floor)


static func stairs_for_floor(floor: int) -> Array:
	return stairs_for_map(DEFAULT_MAP, floor)
