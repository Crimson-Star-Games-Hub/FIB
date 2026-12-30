class_name OutdoorLight
extends RefCounted
## Llum d'exterior segons l'hora: posició, color i força del sol i la lluna,
## color de l'ambient i de la boira. Funcions pures, sense estat: `DayNight` les
## aplica a l'escena i `SkyWeather` les passa al shader del cel, de manera que
## el sol que es veu i el que fa ombra són sempre el mateix.

const SUNRISE := 6.0
const SUNSET := 20.0
## Alçada màxima al migdia (graus). Per sota de la real de Múrcia a l'estiu:
## les ombres tenen més forma.
const NOON_ELEVATION := 52.0
## Azimut de sortida i de posta (graus, 0 = nord, sentit horari).
const SUNRISE_AZIMUTH := 78.0
const SUNSET_AZIMUTH := 282.0
## Cap on és la lluna; la llum de nit ve d'aquí.
const MOON_DIRECTION := Vector3(-0.42, 0.48, -0.77)
## Per sota d'aquesta alçada (graus) el sol s'apaga a poc a poc.
const SUN_FADE_ELEVATION := 7.0
const SUN_ENERGY := 2.3
## Part del sol que travessa els núvols de tempesta.
const STORM_SUN := 0.2
const MOON_ENERGY := 0.42
const MOON_COLOR := Color(0.56, 0.68, 1.0)
## Hores que triga la lluna a agafar força quan ja no hi ha sol.
const MOON_FADE_HOURS := 0.6
## Alçades (graus) entre les quals el cel passa de capvespre a dia.
const DUSK_LOW := 5.0
const DUSK_HIGH := 27.0
## Color del sol segons l'alçada (graus).
const SUN_COLORS := {
	0.0: Color(1.0, 0.42, 0.18), 6.0: Color(1.0, 0.60, 0.35),
	16.0: Color(1.0, 0.79, 0.59), 32.0: Color(1.0, 0.90, 0.78),
	52.0: Color(1.0, 0.95, 0.88),
}
## Quant tenyeix cada zona el color del sol (0 = gens).
const ZONE_TINT := 0.25
## Força del cel com a llum ambiental, i com a fons.
const SKY_ENERGY_DAY := 1.35
const SKY_ENERGY_DUSK := 0.50
const SKY_ENERGY_NIGHT := 1.0
const AMBIENT_ENERGY := 1.0
## Part de l'ambient que surt del cel; la resta és un color pla de farciment.
const AMBIENT_SKY_SHARE := 0.88
const AMBIENT_SKY_SHARE_NIGHT := 0.35
const FILL_DAY := Color(0.50, 0.50, 0.50)
const FILL_NIGHT := Color(0.30, 0.39, 0.60)
## Calitja de l'horitzó.
const HAZE_DAY := Color(0.60, 0.67, 0.75)
const HAZE_DUSK := Color(0.78, 0.52, 0.37)
const HAZE_NIGHT := Color(0.035, 0.050, 0.085)
const HAZE_DENSITY := 0.0022
const HAZE_AERIAL := 0.55
const HAZE_SUN_SCATTER := 0.12
const HAZE_SKY_AFFECT := 0.12
## Boira baixa: es concentra arran de terra i es desfà cap amunt.
const HAZE_HEIGHT := 2.0
const HAZE_HEIGHT_DENSITY := 0.0
const VOLUMETRIC_DENSITY := 0.0008
## Color que reboten els terres cap amunt (sorra i asfalt).
const GROUND_BOUNCE := Color(0.40, 0.33, 0.25)


## Alçada del sol en graus; negativa quan és sota l'horitzó.
static func sun_elevation(hour: float) -> float:
	var t := (fposmod(hour, 24.0) - SUNRISE) / (SUNSET - SUNRISE)
	return NOON_ELEVATION * sin(PI * t) if t >= 0.0 and t <= 1.0 else -NOON_ELEVATION


## Vector unitari cap al sol. El nord és -Z i l'est +X.
static func sun_direction(hour: float) -> Vector3:
	var t := clampf((fposmod(hour, 24.0) - SUNRISE) / (SUNSET - SUNRISE), 0.0, 1.0)
	var azimuth := deg_to_rad(lerpf(SUNRISE_AZIMUTH, SUNSET_AZIMUTH, t))
	var elevation := deg_to_rad(maxf(sun_elevation(hour), 0.0))
	return Vector3(sin(azimuth) * cos(elevation), sin(elevation),
		-cos(azimuth) * cos(elevation))


static func is_sun_up(hour: float) -> bool:
	return sun_elevation(hour) > 0.0


## Cap on és l'astre que il·lumina: el sol o, de nit, la lluna.
static func light_direction(hour: float) -> Vector3:
	return sun_direction(hour) if is_sun_up(hour) else MOON_DIRECTION.normalized()


## Orientació per a un `DirectionalLight3D` que ve de `light_direction()`.
static func light_basis(hour: float) -> Basis:
	return Basis.looking_at(-light_direction(hour), Vector3.UP)


static func light_energy(hour: float) -> float:
	if is_sun_up(hour):
		return SUN_ENERGY * smoothstep(0.0, SUN_FADE_ELEVATION, sun_elevation(hour))
	var h := fposmod(hour, 24.0)
	var dark := minf(fposmod(h - SUNSET, 24.0), fposmod(SUNRISE - h, 24.0))
	return MOON_ENERGY * smoothstep(0.0, MOON_FADE_HOURS, dark)


static func light_color(hour: float, zone_color := Color.WHITE) -> Color:
	if not is_sun_up(hour):
		return MOON_COLOR
	var elevation := sun_elevation(hour)
	var keys: Array = SUN_COLORS.keys()
	var color: Color = SUN_COLORS[keys[-1]]
	for i in range(1, keys.size()):
		if elevation <= keys[i]:
			color = (SUN_COLORS[keys[i - 1]] as Color).lerp(SUN_COLORS[keys[i]],
				inverse_lerp(keys[i - 1], keys[i], elevation))
			break
	return color * Color.WHITE.lerp(zone_color, ZONE_TINT)


## 1 amb el sol arran d'horitzó, 0 quan ja és alt.
static func dusk_factor(hour: float) -> float:
	return 1.0 - smoothstep(DUSK_LOW, DUSK_HIGH, maxf(sun_elevation(hour), 0.0))


## Barreja tres valors (dia, capvespre, nit) segons l'hora.
static func blend(hour: float, night: float, day_value: Variant, dusk_value: Variant,
		night_value: Variant) -> Variant:
	return lerp(lerp(day_value, dusk_value, dusk_factor(hour)), night_value, night)


static func sky_energy(hour: float, night: float) -> float:
	return blend(hour, night, SKY_ENERGY_DAY, SKY_ENERGY_DUSK, SKY_ENERGY_NIGHT)


static func haze_color(hour: float, night: float) -> Color:
	return blend(hour, night, HAZE_DAY, HAZE_DUSK, HAZE_NIGHT)


## Llum que torna el terra: el shader del cel la posa a l'hemisferi de sota.
static func ground_color(hour: float, zone_color := Color.WHITE) -> Color:
	var up := light_direction(hour).y
	var c := GROUND_BOUNCE * light_color(hour, zone_color) * (light_energy(hour) * up * 0.5 + 0.08)
	return Color(c.r, c.g, c.b)
