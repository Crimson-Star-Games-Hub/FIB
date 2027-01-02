extends RefCounted
## Registre únic de les ubicacions del joc.
##
## **Per afegir un lloc nou:** crea `scripts/locations/<id>.gd` (copia'n un de
## semblant), afegeix-lo a `LOCATION_SCRIPTS` i ja surt al mapa, als títols, a
## les transicions, al so, a la llum i a la decoració.
## `tests/test_locations.gd` avisa si hi falta res.
##
## La llista és explícita, i no una lectura de la carpeta, perquè també funcioni
## al joc exportat. L'ordre és el dels mapes.

const LocationDef := preload("res://scripts/locations/location_def.gd")
## El menú principal no és cap ubicació, però la seva ruta també viu aquí.
const MAIN_MENU_SCENE := "res://scenes/main_menu.tscn"
const LOCATION_SCRIPTS: Array = [
	preload("res://scripts/locations/mansion.gd"),
	preload("res://scripts/locations/hospital.gd"),
	preload("res://scripts/locations/raso.gd"),
	preload("res://scripts/locations/ajuntament.gd"),
	preload("res://scripts/locations/clavegueram.gd"),
	preload("res://scripts/locations/bunker.gd"),
	preload("res://scripts/locations/motel.gd"),
	preload("res://scripts/locations/esglesia.gd"),
	preload("res://scripts/locations/catacumbes.gd"),
	preload("res://scripts/locations/fabrica_conserves.gd"),
	preload("res://scripts/locations/fabrica_hierros.gd"),
	preload("res://scripts/locations/fabrica_textiles.gd"),
	preload("res://scripts/locations/casa_raso.gd"),
	preload("res://scripts/locations/platja_naufragi.gd"),
	preload("res://scripts/locations/camp_vandals.gd"),
	preload("res://scripts/locations/caos_arrabal.gd"),
	preload("res://scripts/locations/caos_casco.gd"),
	preload("res://scripts/locations/caos_caridad.gd"),
	preload("res://scripts/locations/caos_coso.gd"),
	preload("res://scripts/locations/caos_ensanche.gd"),
	preload("res://scripts/locations/caos_estacion.gd"),
	preload("res://scripts/locations/caos_almacen.gd"),
	preload("res://scripts/locations/venta_contador.gd"),
	preload("res://scripts/locations/granada.gd"),
	preload("res://scripts/locations/granada_vega.gd"),
	preload("res://scripts/locations/granada_sacromonte.gd"),
	preload("res://scripts/locations/zaragoza.gd"),
	preload("res://scripts/locations/zaragoza_aljaferia.gd"),
	preload("res://scripts/locations/zaragoza_asamblea.gd"),
	preload("res://scripts/locations/puerto_hundido.gd"),
	preload("res://scripts/locations/puerto_hundido_cauce.gd"),
	preload("res://scripts/locations/puerto_hundido_dique.gd"),
	preload("res://scripts/locations/puerto_hundido_llotja.gd"),
	preload("res://scripts/locations/m_zero.gd"),
	preload("res://scripts/locations/m_zero_monumental.gd"),
	preload("res://scripts/locations/m_zero_metro.gd"),
	preload("res://scripts/locations/barcelona.gd"),
	preload("res://scripts/locations/barcelona_vella.gd"),
	preload("res://scripts/locations/barcelona_port.gd"),
	preload("res://scripts/locations/barcelona_montjuic.gd"),
	preload("res://scripts/locations/barcelona_metro.gd"),
	preload("res://scripts/locations/hospital_universitari.gd"),
	preload("res://scripts/locations/hospital_universitari_interior.gd"),
	preload("res://scripts/locations/carretera.gd"),
]

static var _all: Array = _build()


static func _build() -> Array:
	var out: Array = []
	for script: GDScript in LOCATION_SCRIPTS:
		out.append(script.new())
	return out


static func all() -> Array:
	return _all


static func by_id(id: String) -> LocationDef:
	return _find("id", id)


## Fitxa de l'escena, o `null` si no és cap ubicació (menú, escenes soltes).
static func by_scene(scene_path: String) -> LocationDef:
	return _find("scene", scene_path)


static func by_zone(zone: String) -> LocationDef:
	return _find("zone", zone)


static func _find(field: String, value: String) -> LocationDef:
	if value.is_empty():
		return null
	for def: LocationDef in _all:
		if String(def.get(field)) == value:
			return def
	return null


## Taula `key_field` → `value_field` de totes les ubicacions que tenen el camp ple.
static func table(key_field: String, value_field: String) -> Dictionary:
	var out := {}
	for def: LocationDef in _all:
		var key := String(def.get(key_field))
		var value: Variant = def.get(value_field)
		if not key.is_empty() and not value.is_empty():
			out[key] = value
	return out


## Plànols locals per id, amb la ruta de l'escena inclosa.
static func maps() -> Dictionary:
	var out := {}
	for def: LocationDef in _all:
		var data := def.map.duplicate()
		data["scene"] = def.scene
		out[def.id] = data
	return out


## Totes les arribades per id, amb l'escena de destinació inclosa.
static func arrivals() -> Dictionary:
	var out := {}
	for def: LocationDef in _all:
		for arrival_id: String in def.arrivals:
			var data: Dictionary = def.arrivals[arrival_id].duplicate()
			data["scene"] = def.id
			out[arrival_id] = data
	return out


static func portals() -> Array:
	var out: Array = []
	for def: LocationDef in _all:
		out.append_array(def.portals)
	return out


## Nom alternatiu de zona → zona.
static func zone_aliases() -> Dictionary:
	var out := {}
	for def: LocationDef in _all:
		for alias: String in def.zone_aliases:
			out[alias] = def.zone
	return out
