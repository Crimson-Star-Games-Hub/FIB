class_name SkyLibrary
extends RefCounted
## Registre central dels cels HDRI (Poly Haven, CC0) del joc.
##
## Cada escena fa servir un recurs `Sky` amb `PanoramaSkyMaterial` d'aquesta
## carpeta via `sky_<preset>.tres`. Els interiors que no ensenyen cel també
## en reben un (amb `background_mode = 1` i `reflected_light_source = 1`) perquè
## els materials metàl·lics reflecteixin un entorn real en lloc d'un color pla.
##
## `DayNight` consulta `night_panorama()` per intercanviar el panorama de dia o
## capvespre pel de nit quan es fa fosc.

const HDRI_ROOT := "res://assets/materials/hdri/"

const DAY_SKY := HDRI_ROOT + "sky_day.tres"
const DUSK_SKY := HDRI_ROOT + "sky_dusk.tres"
const NIGHT_SKY := HDRI_ROOT + "sky_night.tres"

## Presets disponibles: nom → ruta del recurs `Sky`.
const PRESETS := {
	"day": DAY_SKY,
	"dusk": DUSK_SKY,
	"night": NIGHT_SKY,
}

## Textures dels panorames (per saber quin és el de dia i quin el de nit).
const DAY_PANORAMA := HDRI_ROOT + "kloofendal_48d_partly_cloudy_puresky_2k.hdr"
const DUSK_PANORAMA := HDRI_ROOT + "belfast_sunset_puresky_2k.hdr"
const NIGHT_PANORAMA := HDRI_ROOT + "satara_night_no_lamps_2k.hdr"


## Retorna el recurs `Sky` del preset donat (o null si no existeix).
static func get_sky(preset: String = "dusk") -> Sky:
	var path: String = PRESETS.get(preset, DUSK_SKY)
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Sky


## Retorna el panorama nocturn que `DayNight` intercanvia quan es fa fosc.
static func night_panorama() -> Texture2D:
	if not ResourceLoader.exists(NIGHT_PANORAMA):
		return null
	return load(NIGHT_PANORAMA) as Texture2D


## Cert si la textura és el panorama de nit (les escenes amb cel nocturn fix no
## s'han d'intercanviar).
static func is_night_panorama(tex: Texture2D) -> bool:
	return tex != null and tex.resource_path == NIGHT_PANORAMA
