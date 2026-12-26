class_name LightProjectorLibrary
extends RefCounted
## Projectors (cookies) procedurals per als llums focals de la Fase F.
##
## Godot permet assignar una textura 2D a `Light3D.light_projector` perquè un
## `SpotLight3D` projecti un patró (finestres, vitralls, gelosies, focus
## quirúrgic, fanals industrials...). En lloc d'importar PNG externs, aquí es
## generen una sola vegada amb `Image.create()` i es guarden a la memòria cau:
## són màscares deterministes de 96×96 (blanc = llum, negre = ombra), sense
## dependències ni fitxers d'asset.
##
## El material no és PBR perquè no és una superfície: només és una màscara de
## llum. Els llums focals existents (`church_shell`, `catacumbes_world`,
## `clavegueram_props`, `hospital_props`, `art_deco_builder`, `player`) i els
## que afegeix `AdvancedLighting` hi passen per `apply()`.

const DEFAULT_SIZE := 96
const KIND_META := &"fib_projector_kind"

const KINDS: Array[StringName] = [
	&"flashlight", &"window", &"rose", &"skylight", &"stained", &"barn",
	&"surgical", &"grate", &"vent", &"industrial", &"street", &"lighthouse",
	&"torch", &"emergency", &"deco", &"slit",
]

static var _cache: Dictionary = {}


static func kinds() -> Array[StringName]:
	return KINDS.duplicate()


static func has_kind(kind: StringName) -> bool:
	return KINDS.has(kind)


## Textura de projecció per a `kind` (es crea una sola vegada i es reutilitza).
static func make(kind: StringName, size: int = DEFAULT_SIZE) -> Texture2D:
	var k: StringName = kind if has_kind(kind) else &"flashlight"
	var px := clampi(size, 32, 256)
	var key := "%s:%d" % [k, px]
	if _cache.has(key):
		return _cache[key] as Texture2D
	var img := Image.create(px, px, false, Image.FORMAT_RGBA8)
	for y in range(px):
		var v := (float(y) + 0.5) / float(px) * 2.0 - 1.0
		for x in range(px):
			var u := (float(x) + 0.5) / float(px) * 2.0 - 1.0
			var m := clampf(_mask(k, u, v), 0.0, 1.0)
			img.set_pixel(x, y, Color(m, m, m, m))
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Assigna el projector al llum i n'apunta el tipus als metacamps.
static func apply(light: Light3D, kind: StringName) -> Texture2D:
	if light == null:
		return null
	var k: StringName = kind if has_kind(kind) else &"flashlight"
	var tex := make(k)
	light.light_projector = tex
	light.set_meta(KIND_META, k)
	return tex


static func kind_of(light: Light3D) -> StringName:
	if light == null:
		return &""
	if light.has_meta(KIND_META):
		return StringName(light.get_meta(KIND_META))
	return &""


# --- Màscares -----------------------------------------------------------------

static func _disc(u: float, v: float, radius: float, soft := 0.06) -> float:
	var d := sqrt(u * u + v * v)
	return 1.0 - smoothstep(radius - soft, radius, d)


static func _rect(u: float, v: float, hw: float, hh: float, soft := 0.06) -> float:
	var mx := 1.0 - smoothstep(hw - soft, hw, absf(u))
	var my := 1.0 - smoothstep(hh - soft, hh, absf(v))
	return mx * my


static func _bar(x: float, half_width: float, soft := 0.025) -> float:
	return 1.0 - smoothstep(half_width - soft, half_width, absf(x))


static func _bars(values: Array, half_width: float, soft := 0.025) -> float:
	var m := 0.0
	for value in values:
		m = maxf(m, _bar(absf(value), half_width, soft))
	return m


static func _mask(kind: StringName, u: float, v: float) -> float:
	var r := sqrt(u * u + v * v)
	match kind:
		&"flashlight":
			# Feix de llanterna amb reflector: nucli calent i anell suau.
			var d := _disc(u, v, 0.92, 0.10)
			var core := 0.52 + 0.48 * exp(-r * r * 4.2)
			var rings := 1.0 + 0.07 * sin(r * 19.0) * smoothstep(0.18, 0.5, r)
			return d * clampf(core * rings, 0.0, 1.0)
		&"window":
			# Finestra amb travessers (3×4 panys).
			var frame := _rect(u, v, 0.86, 0.88, 0.07)
			var bars := maxf(_bars([u, u - 0.42, u + 0.42], 0.032),
				_bars([v, v - 0.42, v + 0.42], 0.027))
			return frame * (1.0 - bars) * (0.82 + 0.18 * exp(-r * r * 2.0))
		&"rose":
			# Rosetó gòtic: 8 pètals amb traça fosca i rosassa central.
			var angle := atan2(v, u)
			var petals := smoothstep(0.05, 0.30, absf(sin(angle * 4.0)))
			var rings := 0.72 + 0.28 * smoothstep(-0.2, 0.55, sin(r * 17.0))
			var hub := 0.65 + 0.35 * exp(-r * r * 18.0)
			return _disc(u, v, 0.92, 0.07) * (0.35 + 0.65 * petals) * rings * hub
		&"skylight":
			# Claraboia rectangular amb bigues i nervis.
			var frame := _rect(u, v, 0.88, 0.86, 0.08)
			var bars := maxf(_bars([u, u - 0.44, u + 0.44], 0.035),
				_bars([v, v - 0.44, v + 0.44], 0.030))
			var glow := 0.85 + 0.15 * cos(u * PI * 0.5) * cos(v * PI * 0.5)
			return frame * (1.0 - bars) * glow
		&"stained":
			# Tres vitralls estrets amb vidre emplomat.
			var m := 0.0
			for uc in [-0.52, 0.0, 0.52]:
				var width := 0.23 - 0.35 * maxf(v - 0.35, 0.0)
				var pane := (1.0 - smoothstep(width - 0.04, width, absf(u - uc))) \
					* (1.0 - smoothstep(0.74, 0.84, absf(v)))
				m = maxf(m, pane)
			var lead := 0.72 + 0.28 * absf(sin(u * 27.0) * sin(v * 23.0))
			var top := 1.0 - smoothstep(0.70, 0.86, v) * 0.25
			return m * lead * top
		&"barn":
			# Focus amb portes de paller: rectangle arrodonit i hotspot central.
			var frame := _rect(u, v, 0.78, 0.80, 0.09) * _disc(u, v, 1.06, 0.12)
			return frame * (0.58 + 0.42 * exp(-r * r * 3.6))
		&"surgical":
			# Focus quirúrgic: sis ledes al voltant d'una central.
			var m := _disc(u, v, 0.24, 0.08)
			for i in range(6):
				var a := float(i) / 6.0 * TAU
				var cu := cos(a) * 0.50
				var cv := sin(a) * 0.50
				m = maxf(m, _disc(u - cu, v - cv, 0.20, 0.07))
			var halo := 0.20 * _disc(u, v, 0.88, 0.12)
			return clampf(m + halo * (1.0 - m), 0.0, 1.0) * _disc(u, v, 0.96, 0.06)
		&"grate":
			# Reixa de clavegueram: barrots verticals dins un marc rodó.
			var frame := _disc(u, v, 0.88, 0.08) * _rect(u, v, 0.82, 0.80, 0.08)
			var bars := smoothstep(0.12, 0.42, absf(sin(u * PI * 5.0)))
			return frame * (0.28 + 0.72 * bars)
		&"vent":
			# Conducte de ventilació: làmines concèntriques i creu radial.
			var angle := atan2(v, u)
			var louvers := 0.42 + 0.58 * smoothstep(-0.25, 0.42, sin(r * PI * 8.0))
			var cross := 1.0 - 0.55 * maxf(_bar(sin(angle * 2.0), 0.10, 0.05), 0.0)
			return _disc(u, v, 0.86, 0.08) * louvers * cross
		&"industrial":
			# Pantalla industrial amb gàbia de protecció i filament central.
			var angle := atan2(v, u)
			var cage := 0.55 + 0.45 * smoothstep(0.05, 0.26, absf(sin(angle * 4.0)))
			var ring := 0.78 + 0.22 * smoothstep(-0.2, 0.5, sin(r * PI * 6.0))
			var core := 0.72 + 0.28 * exp(-r * r * 5.0)
			return _disc(u, v, 0.88, 0.08) * cage * ring * core
		&"street":
			# Fanal de carrer: distribució ample en batwing i tall suau.
			var horiz := 1.0 - smoothstep(0.72, 0.96, absf(u))
			var vert := 1.0 - smoothstep(0.38, 0.78, absf(v))
			var wings := 0.58 + 0.42 * cos(u * PI * 0.5)
			return horiz * vert * wings * (0.72 + 0.28 * exp(-r * r * 5.0))
		&"lighthouse":
			# Lent de Fresnel del far: anells concèntrics i nucli intens.
			var fresnel := 0.42 + 0.58 * pow(0.5 + 0.5 * cos(r * PI * 8.0), 2.0)
			var core := 0.55 + 0.45 * exp(-r * r * 10.0)
			return _disc(u, v, 0.92, 0.08) * fresnel * core
		&"torch":
			# Torxa: blob irregular amb nucli càlid i vores trencades.
			var stretch := sqrt(u * u * 1.05 + v * v * 0.78)
			var wob := 0.82 + 0.12 * sin(u * 7.0 + v * 3.0) + 0.08 * sin(v * 11.0 - u * 4.0)
			var d := 1.0 - smoothstep(0.64, 0.92, stretch / maxf(wob, 0.35))
			var core := 0.55 + 0.45 * exp(-stretch * stretch * 5.5)
			return clampf(d * core, 0.0, 1.0)
		&"emergency":
			# Llum d'emergència: feix rectangular amb franges d'avís.
			var frame := _rect(u, v, 0.74, 0.56, 0.09)
			var stripes := 0.52 + 0.48 * smoothstep(0.0, 0.36, absf(sin((u + v) * PI * 3.5)))
			return frame * stripes * (0.85 + 0.15 * exp(-r * r * 3.0))
		&"slit":
			# Escletxa estreta de llum (catacumbes, esquerdes del sostre).
			var gap := 1.0 - smoothstep(0.10, 0.24, absf(u))
			var length := 1.0 - smoothstep(0.74, 0.88, absf(v))
			var halo := 0.28 * _disc(u, v, 0.90, 0.10)
			return clampf(gap * length + halo * (1.0 - gap * length), 0.0, 1.0)
		&"deco":
			# Motiu Art Deco: raigs de sol i arcs escalonats.
			var angle := atan2(v, u)
			var rays := 0.32 + 0.68 * smoothstep(0.05, 0.34, absf(sin(angle * 6.0)))
			var arcs := 0.70 + 0.30 * smoothstep(-0.2, 0.5, sin(r * PI * 5.0))
			var frame := _disc(u, v, 0.90, 0.08) * _rect(u, v, 0.88, 0.88, 0.10)
			return frame * rays * arcs * (0.80 + 0.20 * exp(-r * r * 3.0))
		_:
			var fallback := _disc(u, v, 0.90, 0.10)
			return fallback * (0.55 + 0.45 * exp(-r * r * 4.0))
