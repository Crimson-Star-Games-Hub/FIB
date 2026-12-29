extends Node3D
## Món exterior de **El Raso**, el poble en ruïnes on surt el jugador en sortir
## de l'Hospital Central.
##
## Estil: **Brutalista/Racionalista** (formigó vist, totxo, acer pintat,
## geometria funcional, cobertes planes, brise-soleil i serveis exposats). No és
## art decó daurat: l'Art Deco queda reservat a les elits de la mansió. Els
## edificis, el mobiliari urbà, la vella gasolinera i el Motel fan servir el kit
## de Blender `assets/models/raso_brutalist/` carregat amb `RasoAssets`.
##
## IMPORTANT: aquí només es generen els **exteriors** dels edificis. Els
## interiors (hospital, ajuntament, església, motel, fàbriques i cases) són
## escenes a part que es carreguen des de la seva porta. Les cases sense
## interior tenen la porta tapiada amb taulons (sense prompt ni text).
## Les sis cases dels veïns (`HouseRegistry`) sí que tenen interior: fan servir
## l'escena reutilitzable `scenes/casa_raso.tscn` i una `HouseDoor` amb
## propietari.
## L'Ajuntament té interior (`scenes/ajuntament.tscn`), la tapa de clavegueram
## del Carrer Major baixa a `scenes/clavegueram.tscn`, el Motel ja té interior
## (`scenes/motel.tscn`), l'església porta a `scenes/esglesia.tscn`, que al seu
## torn té les catacumbes (`scenes/catacumbes.tscn`) darrere de l'altar, i les
## tres fàbriques del polígon tenen interior propi (`scenes/fabrica_*.tscn`).
##
## Convenció de coordenades: X cap a l'est, Z cap al sud, Y amunt.

const GROUND_HALF_X := 86.0
const GROUND_HALF_Z := 112.0
const GROUND_CENTER_Z := -5.0
const BOUND_HALF_X := 82.0
const BOUND_Z0 := -102.0
const BOUND_Z1 := 104.0
## Radi de mostreig per calcular la normal del terreny sota un prop.
const TERRAIN_NORMAL_EPS := 0.6

const DOOR_SCRIPT := preload("res://scripts/door.gd")
const HOUSE_DOOR_SCRIPT := preload("res://scripts/house_door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const MANHOLE_SCRIPT := preload("res://scripts/manhole_door.gd")
const PLAZA_LOOT_DRESSER := preload("res://scripts/plaza_loot_dresser.gd")
const CRAFTING_BENCH_SCRIPT := preload("res://scripts/crafting_bench.gd")
const BEACH_GATE_SCRIPT := preload("res://scripts/raso_beach_gate.gd")
const VANDAL_GATE_SCRIPT := preload("res://scripts/raso_vandal_gate.gd")
const CAOS_GATE_SCRIPT := preload("res://scripts/raso_caos_gate.gd")
const PERIMETER_SCRIPT := preload("res://scripts/raso_perimeter.gd")
const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")
const HOSPITAL_EXTERIOR := preload("res://scripts/hospital_exterior.gd")
const MANSION_ASSETS := preload("res://scripts/mansion_assets.gd")
const RASO_ASSETS := preload("res://scripts/raso_assets.gd")
const RASO_WEAR := preload("res://scripts/raso_wear.gd")
const GASOLINERA_SCRIPT := preload("res://scripts/raso_gasolinera.gd")
const RANCH_SCRIPT := preload("res://scripts/raso_ranch.gd")
const PROMENADE_SCRIPT := preload("res://scripts/raso_promenade.gd")
const STREET_DETAILS_SCRIPT := preload("res://scripts/raso_street_details.gd")
const TOWN_HALL_FLAG_SCRIPT := preload("res://scripts/town_hall_flag.gd")
const TOWN_HALL_PORCH_SCRIPT := preload("res://scripts/raso_town_hall_porch.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const ROAD_BUILDER := preload("res://scripts/raso_road_builder.gd")
const RASO_DAILY_LIFE_SCRIPT := preload("res://scripts/raso_daily_life.gd")
const RASO_HUB_AUDIO_SCRIPT := preload("res://scripts/raso_hub_audio.gd")

# Polígon industrial del sud del poble: tres naus gairebé iguals.
const FACTORY_XS := [-44.0, 0.0, 44.0]
const FACTORY_Z := 90.0
const FACTORY_W := 30.0
const FACTORY_D := 20.0
const FACTORY_H := 12.0
## Porta exterior de les naus: mateixes mides que la interior, recolzada
## sobre un graó baix davant de la cimentació.
const FACTORY_DOOR_W := 2.0
const FACTORY_DOOR_H := 2.8
const FACTORY_DOOR_STEP_H := 0.16
const FACTORY_PORTAL_W := 2.2
const FACTORY_PORTAL_H := 3.0
const FACTORY_NAMES := [
	"CONSERVAS DEL MAR",
	"HIERROS DEL MAR",
	"TEXTILES RUIZ",
]
## Porta d'oficines de cada nau (cantonada nord-oest de la façana).
const FACTORY_DOOR_X := -11.5
## Escenes interiors registrades a `SceneTransitions`, en el mateix ordre que
## `FACTORY_XS` i `FACTORY_NAMES`.
const FACTORY_SCENE_IDS := [
	"fabrica_conserves",
	"fabrica_hierros",
	"fabrica_textiles",
]
const FACTORY_DOOR_PROMPTS := [
	"Entrar a Conserves del Mar [E]",
	"Entrar a Hierros del Mar [E]",
	"Entrar a Textiles Ruiz [E]",
]

# Tapa de clavegueram del Carrer Major.
const MANHOLE_POSITION := Vector3(2.5, 0.16, 58.0)

# Rètol de benvinguda al poble, al final del Carrer Major i davant del polígon.
# El tauler va muntat sobre dos pals dins de la seva amplada perquè no quedi
# flotant, i el rètol mira cap al poble (per on arriba el jugador).
const WELCOME_SIGN_CENTER := Vector3(0.0, 3.7, 70.0)
const WELCOME_SIGN_SIZE := Vector3(10.0, 1.6, 0.2)
const WELCOME_SIGN_POST_X := 4.2
const WELCOME_SIGN_POST_HEIGHT := 4.7
## Col·lisió del rètol de benvinguda: només els dos suports (amb el sòcol),
## els dos blocs baixos de la base i el tram superior del tauler, de manera
## que el pas central queda lliure.
const WELCOME_SIGN_POST_COLLIDER := Vector3(0.72, WELCOME_SIGN_POST_HEIGHT, 0.74)
const WELCOME_SIGN_BEAM_DEPTH := 0.45
const WELCOME_SIGN_BLOCK_Z := -0.15
const WELCOME_SIGN_BASE_BLOCKS := [
	[-2.9, Vector3(1.8, 0.45, 0.7)],
	[3.1, Vector3(1.4, 0.35, 0.7)],
]
## Alçada del replà superior dels graons dels portals (3 graons de 0,16 m
## de `RB_TownHall` i `RB_Church`). Les portes interactives hi recolzen a
## sobre perquè el graó de dalt no n'amagui la part de baix.
const ENTRANCE_STEPS_HEIGHT := 0.48

# --- Hospital i pàrquing -----------------------------------------------------
# L'hospital s'ha retirat cap al nord: la seva façana sud queda a Z −72 i el
# Carrer Major no hi arriba. Al davant hi ha un pàrquing, tancat per un mur
# baix que deixa una obertura central cap al passeig peatonal (antic tram
# nord del Carrer Major) i una altra a ponent per on entra la carretera del
# bosc. El pàrquing connecta amb la Plaça Major a través del passeig.
const HOSPITAL_CX := -6.0
const HOSPITAL_CZ := -84.0
const HOSPITAL_W := 60.0
const HOSPITAL_D := 24.0
const HOSPITAL_H := 16.0
const PARKING_SIZE := Vector3(40.0, 0.06, 16.0)
## Centre del pàrquing en X; la Z surt de la façana sud de l'hospital, perquè
## el pàrquing quedi sempre enganxat a l'edifici encara que es mogui.
const PARKING_CX := -4.0
const PARKING_WALL_HEIGHT := 0.9
const PARKING_WALL_THICKNESS := 0.4
## Obertura del mur oest del pàrquing per on entra la carretera del bosc que
## ve de la boira i acaba a la rotonda del porxo de l'Hospital General.
const PARKING_WEST_GATE_Z0 := -67.3
const PARKING_WEST_GATE_Z1 := -57.7
## Obertura central del mur sud del pàrquing, prou ampla per a l'entrada del
## passeig peatonal (11 m a cada banda; el passeig s'eixampla després entre
## l'església i l'Ajuntament).
const PARKING_GATE_HALF := 11.0

# --- Carrers i plaça ---------------------------------------------------------
# El Carrer Major s'atura a les voreres de la Plaça Major (no la travessa): la
# plaça té el seu paviment propi i així no se superposen textures. El tram
# entre el pàrquing de l'Hospital i la plaça és el passeig peatonal
# (`raso_promenade.gd`), no una carretera. El Carrer Major sud s'acaba a Z 76,
# 4 m abans de les fàbriques, perquè l'asfalt no toqui la façana de la nau
# central: l'últim tram és l'esplanada de formigó del polígon.
const ROAD_Z0 := -56.0
const ROAD_Z1 := 76.0
const PLAZA_Z0 := -30.0
const PLAZA_Z1 := 22.0
## El Carrer Major sud asfaltat comença a la T de l'enllaç oest (Z 42,5): el
## tram de la plaça fins aquí és el passeig peatonal del Sud, perquè cap
## carretera no acabi en cul-de-sac contra la plaça.
const MAIN_STREET_START_Z := 42.5
## `_road_follow` allarga cada tram 0,2 m per banda; la calçada comença 0,2 m
## més endins perquè la primera caixa de l'asfalt no trepitgi el Passeig del Sud.
const MAIN_STREET_ROAD_START_Z := MAIN_STREET_START_Z + 0.2

# --- Xarxa viària unificada ------------------------------------------------
## Carretera de l'Hospital / enllaç oest: baixa per ponent des del creuament
## amb la carretera del bosc (Z −62,5) fins a Z 36, gira a l'est amb radi
## 10,5 m i entra al Carrer Major a Z 46,5. És l'eix que connecta la carretera
## del nord amb la del sud/fàbriques sense entrar al centre peatonal.
const WEST_LINK_X := -70.0
const WEST_LINK_START_Z := -62.5
const WEST_LINK_TURN_Z := 36.0
const WEST_LINK_RADIUS := 10.5
const WEST_LINK_END_Z := 46.5
const WEST_LINK_MAIN_EDGE_X := -7.5

# --- Accés rodat al pàrquing de l'Hospital ----------------------------------
## Branca de 8 m que surt de la carretera del nord (vora est del tronc, X −66)
## i entra pel portal oest del pàrquing (X −24, Z −62,5).
const PARKING_ACCESS_Z := -62.5
const PARKING_ACCESS_START_X := -66.0
const PARKING_ACCESS_END_X := -24.0
const PARKING_ACCESS_WIDTH := 8.0
## Branca de les fàbriques: surt del Carrer Major per l'est (Z 72), gira al
## sud i travessa el buit entre les fàbriques central i est fins a l'esplanada
## sud, on enllaça amb la carretera del sud del bosc (X 24, Z 104).
const FACTORY_LINK_START_X := 7.5
const FACTORY_LINK_START_Z := 72.0
const FACTORY_LINK_ARC_X := 16.0
const FACTORY_LINK_RADIUS := 8.0
const FACTORY_LINK_AXIS_X := 24.0
const FACTORY_LINK_END_Z := 104.0
const FACTORY_LINK_WIDTH := 8.0

# --- Motel -------------------------------------------------------------------
# Escala exterior: puja cap al nord des de fora del voladís del passadís
# (balcó), que arriba a Z = centre + 12,5. Així el jugador no es troba el sostre
# del balcó a sobre mentre puja a la segona planta.
const MOTEL_CX := 46.0
const MOTEL_CZ := 3.0
const MOTEL_W := 20.0
const MOTEL_D := 24.0
const MOTEL_H := 8.0
const MOTEL_STAIR_STEPS := 9
const MOTEL_STAIR_RISE := 0.45
const MOTEL_STAIR_DEPTH := 0.45
const MOTEL_STAIR_SOUTH_OFFSET := 4.6
## Cota de la cara superior del primer graó (els següents pugen de `RISE`).
const MOTEL_FIRST_STEP_TOP := 0.28
## Barana d'acer de l'escala exterior: alçada sobre el nas dels graons, gruix
## de les barres, separació de la vora del graó i baixada de la barra intermèdia.
const MOTEL_STAIR_RAIL_HEIGHT := 0.95
const MOTEL_STAIR_RAIL_THICKNESS := 0.07
const MOTEL_STAIR_RAIL_MID_DROP := 0.42
const MOTEL_STAIR_RAIL_POST_STRIDE := 2
## Els pals i les barres queden 6 cm endins del cantell dels graons perquè la
## seva cara exterior no coincideixi amb la cara lateral dels esglaons.
const MOTEL_STAIR_RAIL_INSET := 0.06
const MOTEL_STAIR_POST_EMBED := 0.05
## Amplada de l'escala exterior i distància del seu eix a la façana (world X).
## El buit de la barana a la testera sud del balcó ha de coincidir-hi.
const MOTEL_STAIR_WIDTH := 1.4
const MOTEL_STAIR_INSET_X := 1.0
## Cota de la cara superior de la llosa del balcó (Blender z = 4,31).
const MOTEL_BALCONY_TOP_Y := 4.31
## Coordenada Blender X de l'única porta de la planta alta; es tradueix a
## món com Z = MOTEL_CZ + MOTEL_UPPER_DOOR_LOCAL_X (12,0).
const MOTEL_UPPER_DOOR_LOCAL_X := 9.0
## Separació de les portes funcionals respecte del pla de façana (front_x),
## perquè quedin per davant del portal cobert i del marc del GLB, no encastades.
const MOTEL_DOOR_STANDOFF := 0.24
## Piscina buida del Motel: el recinte tanca la piscina sencera (trampolí
## inclòs) entre la façana sud del bloc i el mercat. La porta és a l'oest.
## Rètol Googie del terrat (`RB_MotelSign`): base recolzada a la coberta, a
## prop de la façana oest (X = cx − 7, 3 m de la façana) i amb el pla
## perpendicular a la façana (normal nord-sud, com un rètol de bandera).
const MOTEL_SIGN_BASE_Y := 8.10
const MOTEL_SIGN_X_OFFSET := -7.0
const MOTEL_SIGN_Z_OFFSET := -4.0
const MOTEL_SIGN_YAW := 180.0
const MOTEL_POOL_POS := Vector3(45.0, 0.0, 22.0)
const MOTEL_POOL_FENCE_HALF_X := 8.0
const MOTEL_POOL_FENCE_Z0 := -6.4
const MOTEL_POOL_FENCE_Z1 := 5.0
const MOTEL_POOL_FENCE_HEIGHT := 1.35
const MOTEL_POOL_FENCE_THICKNESS := 0.16
const MOTEL_POOL_POST := 0.24
## Mig amplada lliure de la porta d'entrada de la tanca (costat oest).
const MOTEL_POOL_GATE_HALF := 0.8
## Coordenada Z local del centre de la porta dins la tanca.
const MOTEL_POOL_GATE_Z := -1.0

# Paleta mediterrània pobra i desgastada.
const ASPHALT := Color(0.13, 0.13, 0.14)
const SIDEWALK := Color(0.38, 0.34, 0.27)
const PLAZA_A := Color(0.46, 0.42, 0.33)
const PLAZA_B := Color(0.38, 0.35, 0.28)
const PLASTER_A := Color(0.78, 0.72, 0.58)
const PLASTER_B := Color(0.66, 0.58, 0.45)
const PLASTER_C := Color(0.74, 0.62, 0.48)
const BRICK := Color(0.47, 0.26, 0.18)
const ROOF := Color(0.53, 0.25, 0.13)
const ROOF_DARK := Color(0.34, 0.17, 0.1)
const WOOD := Color(0.28, 0.18, 0.11)
const RUST := Color(0.35, 0.17, 0.1)
const METAL := Color(0.12, 0.13, 0.14)
const GLASS := Color(0.09, 0.12, 0.13)
const DARK := Color(0.05, 0.05, 0.06)
const WHITE := Color(0.68, 0.66, 0.58)
const GREEN := Color(0.18, 0.3, 0.16)
const GREEN_DRY := Color(0.3, 0.3, 0.16)
const BLUE := Color(0.2, 0.32, 0.38)
const RED := Color(0.55, 0.18, 0.13)

var _mats: Dictionary = {}
var _daily_life: Node3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 20261102
	# Vida diària: fanals de nit, finestres i fum de les cases, rellotge i
	# campana. Viu sota un node amb script perquè StaticBatcher no el fusioni.
	_daily_life = RASO_DAILY_LIFE_SCRIPT.new()
	_daily_life.name = "VidaDiaria"
	add_child(_daily_life)
	# Identitat sonora del hub: neó del motel, mercat, ràdio, cables i ocells.
	var hub_audio = RASO_HUB_AUDIO_SCRIPT.new()
	hub_audio.name = "AudioHubRaso"
	add_child(hub_audio)
	_create_materials()
	_build_ground()
	_build_roads()
	_build_plaza()
	_build_hospital_general()
	_build_church()
	_build_town_hall()
	_build_motel()
	_build_market()
	_build_houses()
	RANCH_SCRIPT.new(self).build()
	_build_factories()
	_build_manhole()
	BEACH_GATE_SCRIPT.new(self).build()
	VANDAL_GATE_SCRIPT.new(self).build()
	CAOS_GATE_SCRIPT.new(self).build()
	_build_ruins()
	_build_street_furniture()
	_build_lights()
	PERIMETER_SCRIPT.new(self).build()
	_build_bounds()
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


## Registra un llum exterior a la vida diària (fanals, porxos, rètols...).
func _register_night_light(light: OmniLight3D, base: float, flicker := true,
		night_only := true) -> void:
	if _daily_life != null:
		_daily_life.register_light(light, base, flicker, night_only)


## Registra una parada del mercat (oberta/desmuntada) perquè la vida diària
## les intercanviï segons l'horari de `RasoCommunity.MARKET_HOURS`.
func register_market_stall(open_node: Node3D, closed_node: Node3D) -> void:
	if _daily_life != null:
		_daily_life.register_market_stall(open_node, closed_node)


# ============================================================================
#  Materials i primitives
# ============================================================================

func _create_materials() -> void:
	_mats["sand"] = GroundMaterial.make(TERRAIN_SCRIPT.TOWN_LAYER, TERRAIN_SCRIPT.FOREST_LAYER)
	# Tot l'asfalt d'El Raso (carrers, pàrquing, fàbriques i bosc) comparteix
	# el mateix material PBR amb triplanar de món: una sola textura i cap costura.
	_mats["asphalt"] = ROAD_BUILDER.asphalt_material()
	_mats["sidewalk"] = MaterialFactory.make_material(SIDEWALK, 0.92, 0.0, 0.6, 4.0, 203)
	_mats["plaza_a"] = MaterialFactory.make_material(PLAZA_A, 0.88, 0.0, 0.5, 3.0, 204)
	_mats["plaza_b"] = MaterialFactory.make_material(PLAZA_B, 0.9, 0.0, 0.5, 3.0, 205)
	_mats["plaster_a"] = MaterialFactory.make_material(PLASTER_A, 0.9, 0.0, 0.7, 3.0, 206)
	_mats["plaster_b"] = MaterialFactory.make_material(PLASTER_B, 0.92, 0.0, 0.7, 3.0, 207)
	_mats["plaster_c"] = MaterialFactory.make_material(PLASTER_C, 0.92, 0.0, 0.7, 3.0, 208)
	_mats["brick"] = MaterialFactory.make_material(BRICK, 0.88, 0.0, 0.9, 4.0, 209)
	_mats["roof"] = MaterialFactory.make_material(ROOF, 0.9, 0.0, 0.7, 5.0, 210)
	_mats["roof_dark"] = MaterialFactory.make_material(ROOF_DARK, 0.92, 0.0, 0.7, 5.0, 211)
	_mats["wood"] = MaterialFactory.make_wood(WOOD, 212)
	_mats["rust"] = MaterialFactory.make_metal(RUST, 0.78, 213)
	_mats["metal"] = MaterialFactory.make_metal(METAL, 0.5, 214)
	_mats["glass"] = MaterialFactory.make_glass(Color(0.3, 0.4, 0.4, 0.4), 215)
	_mats["dark"] = MaterialFactory.make_material(DARK, 0.85, 0.0, 0.3, 2.0, 216)
	_mats["white"] = MaterialFactory.make_material(WHITE, 0.85, 0.0, 0.5, 3.0, 217)
	_mats["green"] = MaterialFactory.make_material(GREEN, 0.95, 0.0, 0.6, 3.0, 218)
	_mats["green_dry"] = MaterialFactory.make_material(GREEN_DRY, 0.95, 0.0, 0.5, 4.0, 219)
	_mats["blue"] = MaterialFactory.make_material(BLUE, 0.85, 0.0, 0.5, 3.0, 220)
	_mats["red"] = MaterialFactory.make_material(RED, 0.8, 0.0, 0.4, 3.0, 221)
	_mats["emissive"] = _emissive_material(Color(1.0, 0.72, 0.38), 2.4)
	var b_conc := PBR_LIBRARY.make(&"concrete")
	b_conc.albedo_color = Color(0.56, 0.55, 0.52)
	_mats["brut_concrete"] = b_conc
	var b_conc_dark := PBR_LIBRARY.make(&"concrete_dark")
	b_conc_dark.albedo_color = Color(0.28, 0.29, 0.28)
	_mats["brut_concrete_dark"] = b_conc_dark
	var b_conc_light := PBR_LIBRARY.make(&"paint_white")
	b_conc_light.albedo_color = Color(0.64, 0.63, 0.58)
	_mats["brut_concrete_light"] = b_conc_light
	var b_steel := PBR_LIBRARY.make(&"steel")
	b_steel.albedo_color = PBR_LIBRARY.tint_for(&"steel", Color(0.24, 0.26, 0.28))
	_mats["brut_steel"] = b_steel
	_mats["brut_rust"] = PBR_LIBRARY.make(&"rust")
	_mats["brut_glass"] = MaterialFactory.make_glass(Color(0.20, 0.28, 0.28, 0.65), 223)
	var b_board := PBR_LIBRARY.make(&"concrete")
	b_board.albedo_color = Color(0.60, 0.56, 0.48)
	_mats["brut_board"] = b_board
	var b_brick := PBR_LIBRARY.make(&"concrete")
	b_brick.albedo_color = Color(0.46, 0.24, 0.15)
	_mats["brut_brick"] = b_brick
	var b_paint_red := PBR_LIBRARY.make(&"paint_white")
	b_paint_red.albedo_color = Color(0.48, 0.14, 0.10)
	_mats["brut_red"] = b_paint_red
	var b_paint_teal := PBR_LIBRARY.make(&"paint_green")
	b_paint_teal.albedo_color = Color(0.14, 0.34, 0.35)
	_mats["brut_teal"] = b_paint_teal
	var b_yellow := PBR_LIBRARY.make(&"paint_white")
	b_yellow.albedo_color = Color(0.72, 0.56, 0.20)
	_mats["brut_ochre"] = b_yellow
	# Vora de pedra del paviment de vianants, més fosca que les llosanes.
	var b_edge := PBR_LIBRARY.make(&"concrete")
	b_edge.albedo_color = Color(0.31, 0.29, 0.25)
	_mats["paving_edge"] = b_edge


func _emissive_material(color: Color, energy: float) -> StandardMaterial3D:
	var m := MaterialFactory.make_material(color, 0.35, 0.0, 0.3, 1.5, 222)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m


func _mat(name: String) -> Material:
	return _mats.get(name, _mats["plaster_a"]) as Material


func _mesh_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.box(size)
	instance.material_override = mat
	instance.position = pos
	instance.rotation = rot
	var target: Node = parent if parent != null else self
	target.add_child(instance)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_box(target as Node3D, size, pos, rot)
	return instance


func _mesh_cylinder(radius: float, height: float, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.cylinder(radius, height, 20)
	instance.material_override = mat
	instance.position = pos
	instance.rotation = rot
	var target: Node = parent if parent != null else self
	target.add_child(instance)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_cylinder(target as Node3D, radius, height, pos, rot)
	return instance


func _solid_box(size: Vector3, pos: Vector3, mat: Material, rot := Vector3.ZERO, parent: Node = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation = rot
	(parent if parent != null else self).add_child(body)
	_mesh_box(size, Vector3.ZERO, mat, Vector3.ZERO, body)
	_add_collision(body, size)
	return body


func _add_collision(parent: Node3D, size: Vector3, pos := Vector3.ZERO) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position = pos
	parent.add_child(collision)


## Col·lisió invisible (StaticBody + caixa) per als edificis hero de Blender,
## que ja porten la seva pròpia malla visible.
func _collision_box(size: Vector3, pos: Vector3, parent: Node3D = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	(parent if parent != null else self).add_child(body)
	_add_collision(body, size)
	return body


## Instancia un asset del kit Brutalista d'El Raso (GLB de Blender).
func _hero(asset: String, pos: Vector3, yaw_deg := 0.0, scale_f := 1.0,
		collide := false, parent: Node3D = null) -> Node3D:
	return RASO_ASSETS.spawn(parent if parent != null else self, asset, pos,
		yaw_deg, scale_f, collide)


func _half_extent_y(size: Vector3, rot: Vector3) -> float:
	var b := Basis.from_euler(rot)
	return b.x.y * size.x * 0.5 + b.y.y * size.y * 0.5 + b.z.y * size.z * 0.5


# ============================================================================
#  Terra, carrers i places
# ============================================================================

func _build_ground() -> void:
	var ground := Node3D.new()
	ground.name = "Terra"
	add_child(ground)
	# Terreny amb desnivells: carenes perimetrals i turons d'edificis.
	TERRAIN_SCRIPT.new(self).build(ground)
	# Taques de terra sec i pedres grans (seguint el relleu: s'inclinen amb la
	# normal del terreny perquè en les rampes no aixequin cap vora). No es
	# posen damunt del camí de grava de la platja: quedarien com a rectangles
	# clars sobre la cinta i trencarien la continuïtat del camí.
	var path_half_clear := BEACH_GATE_SCRIPT.PATH_SHOULDER_WIDTH * 0.5 + 2.0
	for i in range(70):
		var size := Vector3(_rng.randf_range(0.3, 1.6), 0.04, _rng.randf_range(0.3, 1.6))
		var x := _rng.randf_range(-78.0, 78.0)
		var z := _rng.randf_range(-88.0, 78.0)
		if x > BEACH_GATE_SCRIPT.PATH_START_X - 2.0 \
				and x < BEACH_GATE_SCRIPT.PATH_WALKABLE_END_X \
				and absf(z - BEACH_GATE_SCRIPT.PATH_Z) < path_half_clear:
			continue
		# Les taques de sorra tampoc no poden quedar damunt del passeig de
		# llosanes ni de l'asfalt del carrer.
		if PROMENADE_SCRIPT.contains_point(x, z, 0.9):
			continue
		if absf(x) < 8.2 and z >= MAIN_STREET_START_Z - 0.5 and z <= ROAD_Z1 + 0.5:
			continue
		var yaw := _rng.randf_range(0.0, TAU)
		_sloped_box(size, Vector3(x, TERRAIN_SCRIPT.height(x, z) + 0.03, z),
			_mat("sand"), _ground_basis(x, z, yaw), ground)


func _build_roads() -> void:
	var roads := Node3D.new()
	roads.name = "Carreteres"
	add_child(roads)
	# Carrer Major (nord-sud): el tram asfaltat, del creuament amb l'enllaç
	# oest (Z 42,5) a l'esplanada del polígon (Z 76), connecta la carretera del
	# nord amb la branca de les fàbriques i la carretera del sud. El tram de
	# la plaça a Z 42,5 és el passeig peatonal del Sud, i el tram nord és el
	# passeig `PasseigPeatonal`. Els antics carrers transversals (Z −31 i
	# Z 32), que travessaven cases, l'església, el mercat i la casa ranchera,
	# ja no existeixen com a carretera.
	_road_follow(roads, Vector3(0, 0, MAIN_STREET_ROAD_START_Z), Vector3(0, 0, ROAD_Z1), 15.0, 0.04, _mat("asphalt"), 12)
	for z in range(int(MAIN_STREET_START_Z) + 4, int(ROAD_Z1) - 2, 9):
		_ground_decal(Vector3(0.3, 0.012, 2.6), Vector3(0.0, 0.0, float(z)), _mat("white"), 0.0, roads)
	# Esquerdes i pedres a l'asfalt del Carrer Major sud.
	for i in range(18):
		var x := _rng.randf_range(-7.0, 7.0)
		var z := _rng.randf_range(MAIN_STREET_START_Z + 2.0, ROAD_Z1 - 2.0)
		_ground_decal(Vector3(_rng.randf_range(0.15, 0.5), 0.012, _rng.randf_range(0.6, 2.2)),
			Vector3(x, 0.0, z), _mat("dark"), _rng.randf_range(0, TAU), roads, 0.070)

	# Passeig peatonal del pàrquing de l'Hospital fins a la Plaça Major.
	PROMENADE_SCRIPT.new(self).build(roads)
	var west_path := _west_link_path()
	_build_link_roads(roads, west_path)
	# Vores, voreres elevades i passos d'aigua del Carrer Major i de l'enllaç.
	STREET_DETAILS_SCRIPT.new(self).build(roads, {
		"main_start_z": MAIN_STREET_START_Z,
		"main_end_z": ROAD_Z1,
		"link_open_z0": WEST_LINK_END_Z - 4.0,
		"link_open_z1": WEST_LINK_END_Z + 4.0,
		"factory_open_z0": FACTORY_LINK_START_Z - 4.0,
		"west_path": west_path,
	})


func _west_link_path() -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var step := 2.5
	var z := WEST_LINK_START_Z
	while z < WEST_LINK_TURN_Z - 0.001:
		pts.append(Vector2(WEST_LINK_X, z))
		z += step
	pts.append(Vector2(WEST_LINK_X, WEST_LINK_TURN_Z))
	var center := Vector2(WEST_LINK_X + WEST_LINK_RADIUS, WEST_LINK_TURN_Z)
	var arc_len := PI * 0.5 * WEST_LINK_RADIUS
	var arc_steps := maxi(4, int(ceil(arc_len / step)))
	for i in range(1, arc_steps + 1):
		var a := PI - PI * 0.5 * float(i) / float(arc_steps)
		pts.append(center + Vector2(cos(a), sin(a)) * WEST_LINK_RADIUS)
	var x := center.x + step
	while x < WEST_LINK_MAIN_EDGE_X - 0.001:
		pts.append(Vector2(x, WEST_LINK_END_Z))
		x += step
	pts.append(Vector2(WEST_LINK_MAIN_EDGE_X, WEST_LINK_END_Z))
	return pts


func _parking_access_path() -> Array[Vector2]:
	# Branca recta des de la vora est del tronc de la carretera del nord
	# (X −66) fins al portal oest del pàrquing de l'Hospital (X −24).
	var pts: Array[Vector2] = []
	var step := 2.5
	var x := PARKING_ACCESS_START_X
	while x < PARKING_ACCESS_END_X - 0.001:
		pts.append(Vector2(x, PARKING_ACCESS_Z))
		x += step
	pts.append(Vector2(PARKING_ACCESS_END_X, PARKING_ACCESS_Z))
	return pts


func _south_connector_path() -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var step := 2.5
	var x := FACTORY_LINK_START_X
	while x < FACTORY_LINK_ARC_X - 0.001:
		pts.append(Vector2(x, FACTORY_LINK_START_Z))
		x += step
	pts.append(Vector2(FACTORY_LINK_ARC_X, FACTORY_LINK_START_Z))
	var center := Vector2(FACTORY_LINK_ARC_X, FACTORY_LINK_START_Z + FACTORY_LINK_RADIUS)
	var arc_len := PI * 0.5 * FACTORY_LINK_RADIUS
	var arc_steps := maxi(4, int(ceil(arc_len / step)))
	for i in range(1, arc_steps + 1):
		var a := -PI * 0.5 + PI * 0.5 * float(i) / float(arc_steps)
		pts.append(center + Vector2(cos(a), sin(a)) * FACTORY_LINK_RADIUS)
	var z := FACTORY_LINK_START_Z + FACTORY_LINK_RADIUS + step
	while z < FACTORY_LINK_END_Z - 0.001:
		pts.append(Vector2(FACTORY_LINK_AXIS_X, z))
		z += step
	pts.append(Vector2(FACTORY_LINK_AXIS_X, FACTORY_LINK_END_Z))
	return pts


func _build_link_marks(parent: Node3D, pts: Array[Vector2], cum: PackedFloat32Array,
		paint_faded: Material) -> void:
	var total := cum[cum.size() - 1] if cum.size() > 0 else 0.0
	var dash_s := 6.0
	var dash_i := 0
	while dash_s < total - 4.0:
		if dash_i % 3 != 2:
			ROAD_BUILDER.place_mark(parent, pts, cum, dash_s, 0.0,
				Vector3(0.20, 0.008, 3.6), paint_faded)
		dash_s += 12.0
		dash_i += 1


func _build_link_roads(roads: Node3D, west: Array[Vector2]) -> void:
	var asphalt: Material = ROAD_BUILDER.asphalt_material()
	var paint: StandardMaterial3D = PBR_LIBRARY.make(&"paint_white")
	var paint_faded := paint.duplicate() as StandardMaterial3D
	if paint_faded != null:
		paint_faded.albedo_color = Color(0.80, 0.78, 0.66)
	var west_cum := ROAD_BUILDER.path_cumulative(west)
	ROAD_BUILDER.build_ribbon(roads, "AsfaltEnllacOest", west,
		-FACTORY_LINK_WIDTH * 0.5, FACTORY_LINK_WIDTH * 0.5,
		ROAD_BUILDER.ROAD_TOP_OFFSET, asphalt)
	_build_link_marks(roads, west, west_cum, paint_faded)
	# Les voreres i vores de l'enllaç oest les construeix `RasoStreetDetails`.
	# Accés rodat al pàrquing de l'Hospital des del creuament amb la carretera
	# del nord: és la continuació que abans es feia pel mig del poble.
	var parking_access := _parking_access_path()
	var parking_cum := ROAD_BUILDER.path_cumulative(parking_access)
	ROAD_BUILDER.build_ribbon(roads, "AsfaltAccesAparcament", parking_access,
		-PARKING_ACCESS_WIDTH * 0.5, PARKING_ACCESS_WIDTH * 0.5,
		ROAD_BUILDER.ROAD_TOP_OFFSET, asphalt)
	_build_link_marks(roads, parking_access, parking_cum, paint_faded)
	var factory := _south_connector_path()
	var factory_cum := ROAD_BUILDER.path_cumulative(factory)
	ROAD_BUILDER.build_ribbon(roads, "AsfaltEnllacFabricas", factory,
		-FACTORY_LINK_WIDTH * 0.5, FACTORY_LINK_WIDTH * 0.5,
		ROAD_BUILDER.ROAD_TOP_OFFSET, asphalt)
	_build_link_marks(roads, factory, factory_cum, paint_faded)


## Carretera que segueix el relleu com una **rampa contínua**: cada tram és una
## planxa inclinada (amb el pendent real del terreny), no un esglaó pla. Així la
## carretera puja i baixa suaument en lloc de fer graons a diferents alçades.
func _road_follow(parent: Node3D, from: Vector3, to: Vector3, width: float,
		thickness: float, mat: Material, segments: int) -> void:
	var dir := to - from
	for i in range(segments):
		var t0 := float(i) / float(segments)
		var t1 := float(i + 1) / float(segments)
		var p0 := from + dir * t0
		var p1 := from + dir * t1
		p0.y = TERRAIN_SCRIPT.height(p0.x, p0.z)
		p1.y = TERRAIN_SCRIPT.height(p1.x, p1.z)
		var forward := p1 - p0
		var seg_len := forward.length()
		if seg_len < 0.001:
			continue
		forward /= seg_len
		# Base destra (X = dreta, Y = amunt, Z = endavant): amb l'ordre antic
		# la planxa quedava reflectida (determinant -1) i les normals de la
		# cara superior s'invertien, cosa que feia que l'asfalt semblés clar.
		var right := Vector3.UP.cross(forward)
		if right.length_squared() < 0.0001:
			right = Vector3.RIGHT
		right = right.normalized()
		var up := forward.cross(right).normalized()
		var basis := Basis(right, up, forward)
		# La cara superior queda a `terreny + gruix + 0,02`, com abans; el fons
		# s'encasta una mica més segons el gruix perquè les soleres de gruixos
		# diferents no comparteixin mai un pla inferior coplanar.
		var embed := 0.004 + thickness * 0.06
		var full_h := thickness + embed
		var mid := (p0 + p1) * 0.5 + up * (thickness + 0.02 - full_h * 0.5)
		_sloped_box(Vector3(width, full_h, seg_len + 0.4), mid, mat, basis, parent)


## Planxa de carretera inclinada amb una orientació arbitrària (Basis). Com que
## les carreteres són primes i no bloquejen el pas, no se'ls afegeix col·lisió:
## el jugador trepitja la col·lisió del terreny que hi ha a sota.
func _sloped_box(size: Vector3, pos: Vector3, mat: Material, basis: Basis, parent: Node3D) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.box(size)
	instance.material_override = mat
	instance.position = pos
	instance.transform.basis = basis
	parent.add_child(instance)
	return instance


## Posició de món aixecada fins al terreny: `pos` és la posició plana (Y≈0) i la
## funció hi suma `height(x, z)`. Serveix perquè els props del carrer (fanals,
## cotxes, runa...) segueixin el relleu i no quedin enterrats ni flotant.
func _g(pos: Vector3) -> Vector3:
	return Vector3(pos.x, TERRAIN_SCRIPT.height(pos.x, pos.z) + pos.y, pos.z)


## Normal del terreny en un punt, calculada amb diferències centrals. El
## pendent del turó de l'hospital és suau però prou gran perquè un cotxe
## recolzat només amb l'alçada del centre quedés flotant riu avall.
func _terrain_normal(x: float, z: float) -> Vector3:
	var e := TERRAIN_NORMAL_EPS
	var hx := TERRAIN_SCRIPT.height(x + e, z) - TERRAIN_SCRIPT.height(x - e, z)
	var hz := TERRAIN_SCRIPT.height(x, z + e) - TERRAIN_SCRIPT.height(x, z - e)
	return Vector3(-hx, 2.0 * e, -hz).normalized()


## Basis per a props de base plana sobre terreny inclinat: conserva el gir
## `yaw` i inclina el prop segons la normal del terreny. En terreny pla
## coincideix exactament amb `rotation.y = yaw`.
func _ground_basis(x: float, z: float, yaw: float) -> Basis:
	var up := _terrain_normal(x, z)
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var tangent := fwd - up * fwd.dot(up)
	if tangent.length_squared() < 0.0001:
		tangent = fwd
	tangent = tangent.normalized()
	var right := up.cross(tangent).normalized()
	tangent = right.cross(up).normalized()
	return Basis(right, up, tangent)


## Decal pla (marca viària o esquerda) enganxat al relleu: calcula la normal del
## terreny al punt i hi alinea la planxa perquè quedi plana sobre la carretera
## també als trams inclinats, en lloc de quedar enterrada d'un costat i flotant
## de l'altre. `yaw` gira la planxa sobre el pla de terra.
func _ground_decal(size: Vector3, pos: Vector3, mat: Material, yaw: float, parent: Node3D,
		lift := 0.075) -> MeshInstance3D:
	var e := 0.35
	var hx := TERRAIN_SCRIPT.height(pos.x + e, pos.z) - TERRAIN_SCRIPT.height(pos.x - e, pos.z)
	var hz := TERRAIN_SCRIPT.height(pos.x, pos.z + e) - TERRAIN_SCRIPT.height(pos.x, pos.z - e)
	var normal := Vector3(-hx, 2.0 * e, -hz).normalized()
	var forward_h := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := forward_h.cross(normal).normalized()
	var forward := normal.cross(right).normalized()
	var instance := MeshInstance3D.new()
	instance.mesh = MeshFactory.box(size)
	instance.material_override = mat
	# La cara superior de l'asfalt és a `height + 0,06`; el decal ha de quedar-hi
	# just a sobre (no a dins) perquè no quedi enterrat ni faci z-fighting.
	instance.position = Vector3(pos.x, TERRAIN_SCRIPT.height(pos.x, pos.z) + lift, pos.z)
	instance.transform.basis = Basis(right, normal, forward)
	parent.add_child(instance)
	return instance


func _build_plaza() -> void:
	var plaza := Node3D.new()
	plaza.name = "PlacaMajor"
	add_child(plaza)
	# Esplanada de formigó: llosa base de formigó fosc i graella de lloses grans
	# de formigó vist (algunes falten o estan desnivellades).
	_mesh_box(Vector3(68.0, 0.08, 52.0), Vector3(0, 0.045, -4.0), _mat("brut_concrete_dark"), Vector3.ZERO, plaza)
	# Les llosanes cobreixen tota la llosa base (X −34..34, Z −30..22) amb la
	# graella centrada a la font; així la vora nord de la plaça enllaça
	# exactament amb el passeig peatonal de l'hospital, sense una franja de
	# formigó fosc al davant de les façanes de l'església i l'Ajuntament.
	var step := 4.0
	for ix in range(17):
		for iz in range(13):
			if (ix * 7 + iz * 11) % 23 == 0:
				continue
			var x := -34.0 + step * 0.5 + float(ix) * step
			var z := -30.0 + step * 0.5 + float(iz) * step
			var mat := _mat("brut_concrete_light") if (ix + iz) % 2 == 0 else _mat("brut_concrete")
			var rot := Vector3.ZERO
			if (ix * 5 + iz * 7) % 29 == 0:
				rot = Vector3(deg_to_rad(1.0), 0.0, deg_to_rad(-0.8))
			_mesh_box(Vector3(step - 0.14, 0.035, step - 0.14), Vector3(x, 0.095, z), mat, rot, plaza)
	# Rotonda central de llambordins de formigó.
	_mesh_cylinder(7.6, 0.035, Vector3(0, 0.10, -4.0), _mat("brut_concrete_dark"), Vector3.ZERO, plaza)
	_mesh_cylinder(6.4, 0.05, Vector3(0, 0.11, -4.0), _mat("brut_concrete_light"), Vector3.ZERO, plaza)
	# Font seca brutalista (peça hero de Blender: brocal, tassa, monòlit i canonades).
	_hero("fountain", Vector3(0.0, 0.13, -4.0), 0.0, 1.0, true, plaza)
	# Rètol de la plaça sobre un pal de formigó.
	_mesh_box(Vector3(0.22, 3.2, 0.22), Vector3(-13.0, 1.6, -24.0), _mat("brut_concrete_dark"), Vector3.ZERO, plaza)
	_add_sign("PLAZA MAYOR", Vector3(-13.0, 3.3, -24.0), 0.0, 30, Color(0.88, 0.84, 0.72))
	# Bancs orientats cap a la font.
	for spec in [
		[Vector3(-10.0, 0.11, -4.0), PI * 0.5],
		[Vector3(10.0, 0.11, -4.0), -PI * 0.5],
		[Vector3(0.0, 0.11, -14.0), 0.0],
		[Vector3(0.0, 0.11, 6.0), PI],
	]:
		_build_bench(spec[0], float(spec[1]), plaza)
	# Arbres morts als racons.
	for pos in [Vector3(-26.0, 0.11, -24.0), Vector3(26.0, 0.11, -24.0),
			Vector3(-26.0, 0.11, 16.0), Vector3(26.0, 0.11, 16.0)]:
		_build_dead_tree(pos, plaza)
	# Brossa, contenidors i cotxes amb maleter per saquejar.
	_build_plaza_loot(plaza)


## Desa tota la brossa de la plaça en un mòdul a part per no engrandir aquest
## fitxer. El botí és només d'objectes inútils: a El Raso ja no queda res útil.
func _build_plaza_loot(parent: Node3D) -> void:
	var dresser := PLAZA_LOOT_DRESSER.new()
	dresser.dress(parent, Callable(self, "_build_car"))


# ============================================================================
#  Hospital General (exterior; l'interior és `scenes/game.tscn`)
# ============================================================================

func _build_hospital_general() -> void:
	# Hospital General Brutalista/Racionalista: volum principal de formigó vist
	# amb finestres de cinta, brise-soleil verticals, torre de comunicacions
	# asimètrica, porxo massís d'entrada i equip de coberta exposat.
	var hospital := Node3D.new()
	hospital.name = "HospitalGeneral"
	add_child(hospital)
	var cx := HOSPITAL_CX
	var cz := HOSPITAL_CZ
	var w := HOSPITAL_W
	var d := HOSPITAL_D
	var h := HOSPITAL_H
	hospital.position.y = TERRAIN_SCRIPT.height(cx, cz)
	var gy := hospital.position.y
	var front_z := cz + d * 0.5
	var conc := _mat("brut_concrete")
	var conc_dark := _mat("brut_concrete_dark")
	var conc_light := _mat("brut_concrete_light")
	var steel := _mat("brut_steel")
	var rust := _mat("brut_rust")
	var dark := _mat("dark")

	# Volum principal (col·lisió sòlida)
	_solid_box(Vector3(w, h, d), Vector3(cx, h * 0.5, cz), conc, Vector3.ZERO, hospital)

	# Façana sud: franges de cinta BH_StripWindow entre brise-soleil de formigó
	var offsets := [-23.1, -16.5, -9.9, -3.3, 3.3, 9.9, 16.5, 23.1]
	var rows := [2.75, 6.35, 9.95, 13.55]
	for floor in range(4):
		var y: float = rows[floor]
		for off in offsets:
			if off == 23.1:
				continue  # la torre ocupa l'extrem est
			if floor == 0 and (off == -3.3 or off == 3.3):
				continue  # portal d'entrada
			if floor == 1 and absf(float(off)) <= 10.0:
				continue  # banda de rètol sobre l'entrada
			MANSION_ASSETS.spawn_hospital(hospital, "strip_window",
				Vector3(cx + float(off), y, front_z + 0.02), 0.0)
	# Franges de forjat que sobresurten (marquen els pisos)
	for band_y in [4.70, 8.30, 11.90]:
		_mesh_box(Vector3(w + 0.55, 0.34, 0.55), Vector3(cx, band_y, front_z + 0.24), conc_dark, Vector3.ZERO, hospital)
	# Brise-soleil verticals de formigó
	for off in [-26.4, -19.8, -13.2, 13.2, 19.8, 26.4]:
		_mesh_box(Vector3(0.55, h + 0.5, 0.90), Vector3(cx + float(off), (h + 0.5) * 0.5 + 0.02, front_z + 0.25),
			conc_dark, Vector3.ZERO, hospital)
	# Banda de rètol de formigó sobre l'entrada
	_mesh_box(Vector3(26.0, 2.70, 0.90), Vector3(cx, 6.80, front_z + 0.30), conc_light, Vector3.ZERO, hospital)
	for i in range(7):
		for j in range(2):
			_mesh_cylinder(0.05, 0.04, Vector3(cx - 10.5 + float(i) * 3.5, 5.85 + float(j) * 1.9, front_z + 0.76),
				conc_dark, Vector3(PI * 0.5, 0, 0), hospital)
	# Rètol i creu vermella sobre la banda
	_add_sign("HOSPITAL GENERAL", Vector3(cx, gy + 6.80, front_z + 0.79), 0.0, 52, Color(0.90, 0.88, 0.80))
	_mesh_box(Vector3(1.65, 0.52, 0.10), Vector3(cx + 9.4, gy + 6.80, front_z + 0.82), _mat("red"), Vector3.ZERO, hospital)
	_mesh_box(Vector3(0.52, 1.65, 0.10), Vector3(cx + 9.4, gy + 6.80, front_z + 0.82), _mat("red"), Vector3.ZERO, hospital)

	# Torre de comunicacions asimètrica a l'extrem est (21 m)
	var tx := cx + 25.2
	var tz := cz + 8.5
	_solid_box(Vector3(8.4, 21.0, 10.0), Vector3(tx, 10.52, tz), conc_dark, Vector3.ZERO, hospital)
	# Finestres estretes verticals de la torre
	for col_x in [tx - 1.8, tx + 1.8]:
		for sy in [4.0, 7.4, 10.8, 14.2, 17.6]:
			_mesh_box(Vector3(0.55, 1.70, 0.08), Vector3(col_x, sy, tz + 5.03), _mat("brut_glass"), Vector3.ZERO, hospital)
			_mesh_box(Vector3(0.70, 0.12, 0.14), Vector3(col_x, sy - 0.92, tz + 5.03), conc, Vector3.ZERO, hospital)
			_mesh_box(Vector3(0.70, 0.12, 0.14), Vector3(col_x, sy + 0.92, tz + 5.03), conc, Vector3.ZERO, hospital)
	# Creu sanitària vermella a la torre
	_mesh_box(Vector3(3.5, 3.5, 0.14), Vector3(tx, 18.2, tz + 5.04), conc_light, Vector3.ZERO, hospital)
	_mesh_box(Vector3(0.90, 2.70, 0.12), Vector3(tx, 18.2, tz + 5.14), _mat("red"), Vector3.ZERO, hospital)
	_mesh_box(Vector3(2.70, 0.90, 0.12), Vector3(tx, 18.2, tz + 5.14), _mat("red"), Vector3.ZERO, hospital)
	_mesh_box(Vector3(0.90, 0.90, 1.4), Vector3(tx + 2.3, 20.7, tz - 1.5), conc_dark, Vector3.ZERO, hospital)
	_mesh_box(Vector3(0.10, 4.2, 0.10), Vector3(tx + 2.3, 23.0, tz - 1.5), steel, Vector3.ZERO, hospital)
	_mesh_box(Vector3(0.90, 0.08, 0.08), Vector3(tx + 2.3, 23.8, tz - 1.5), steel, Vector3.ZERO, hospital)

	# Porxo d'entrada massís amb pòrtics de formigó i escales
	_mesh_box(Vector3(16.0, 0.50, 5.20), Vector3(cx, 4.65, front_z + 2.55), conc, Vector3.ZERO, hospital)
	for px in [cx - 5.2, cx + 5.2]:
		_mesh_box(Vector3(0.85, 4.50, 0.85), Vector3(px, 2.23, front_z + 4.0), conc_dark, Vector3.ZERO, hospital)
		_mesh_box(Vector3(1.0, 0.10, 1.0), Vector3(px, 0.04, front_z + 4.0), conc_light, Vector3.ZERO, hospital)
	# Obertura fosca i porta (el fons baixa 1 cm per sota el pla inferior del
	# volum principal perquè no comparteixin cares).
	_mesh_box(Vector3(4.4, 3.6, 0.22), Vector3(cx, 1.79, front_z + 0.06), dark, Vector3.ZERO, hospital)
	for i in range(3):
		var step_h := 0.16 * float(i + 1)
		_mesh_box(Vector3(10.0, step_h, 1.10), Vector3(cx, step_h * 0.5 - 0.01, front_z + 2.9 - float(i) * 1.0),
			conc_light, Vector3.ZERO, hospital)
	_add_sign("URGENCIAS", Vector3(cx, gy + 4.65, front_z + 5.18), 0.0, 30, Color(0.92, 0.30, 0.20))

	# Finestres de cinta a la façana oest. La primera columna va al tram de
	# paret lliure al nord del cos baix (cz - 8). La segona comparteix el pla
	# amb el cos baix (centrat a cz + 2): el vidre arrenca de la coberta del
	# cos baix i el marc inferior queda encaixat dins la llosa. Abans era a
	# cz - 18, sis metres fora de l'edifici, i flotava al buit.
	for win_z in [cz - 8.0, cz + 2.0]:
		for floor in [1, 2, 3]:
			MANSION_ASSETS.spawn_hospital(hospital, "strip_window",
				Vector3(cx - w * 0.5 - 0.02, rows[floor], win_z), -90.0)

	# Coberta: petita sala de màquines, dipòsit d'aigua, xemeneies i antena
	for edge in [[Vector3(w + 0.4, 0.75, 0.45), Vector3(cx, h + 0.375, front_z - 0.1)],
			[Vector3(w + 0.4, 0.75, 0.45), Vector3(cx, h + 0.375, cz - d * 0.5 + 0.1)],
			[Vector3(0.45, 0.75, d), Vector3(cx - w * 0.5 + 0.1, h + 0.375, cz)],
			[Vector3(0.45, 0.75, d), Vector3(cx + w * 0.5 - 0.1, h + 0.375, cz)]]:
		_mesh_box(edge[0], edge[1], conc_dark, Vector3.ZERO, hospital)
	_solid_box(Vector3(11.0, 2.8, 7.0), Vector3(cx - 9.0, h + 1.41, cz + 0.5), conc, Vector3.ZERO, hospital)
	_mesh_box(Vector3(11.6, 0.22, 7.6), Vector3(cx - 9.0, h + 2.89, cz + 0.5), conc_dark, Vector3.ZERO, hospital)
	for lx in [-3.5, 0.0, 3.5]:
		_mesh_box(Vector3(1.2, 0.8, 0.08), Vector3(cx - 9.0 + lx, h + 1.9, cz + 4.05), steel, Vector3.ZERO, hospital)
	for i in range(2):
		var sx := cx - 2.0 + float(i) * 5.6
		_mesh_cylinder(0.65, 2.2, Vector3(sx, h + 1.1, cz - 5.0), rust, Vector3.ZERO, hospital)
		_mesh_cylinder(0.72, 0.14, Vector3(sx, h + 2.25, cz - 5.0), steel, Vector3.ZERO, hospital)
	# Dipòsit d'aigua sobre potes d'acer
	var tank_x := cx + 4.0
	var tank_z := cz - 4.5
	for lx in [-1.15, 1.15]:
		for lz in [-1.15, 1.15]:
			_mesh_cylinder(0.12, 2.6, Vector3(tank_x + lx, h + 1.3, tank_z + lz), steel, Vector3.ZERO, hospital)
	_mesh_box(Vector3(2.9, 0.16, 0.16), Vector3(tank_x, h + 2.45, tank_z - 1.15), steel, Vector3.ZERO, hospital)
	_mesh_box(Vector3(2.9, 0.16, 0.16), Vector3(tank_x, h + 2.45, tank_z + 1.15), steel, Vector3.ZERO, hospital)
	_mesh_cylinder(1.85, 3.3, Vector3(tank_x, h + 4.25, tank_z), conc_light, Vector3.ZERO, hospital)
	_mesh_cylinder(1.95, 0.18, Vector3(tank_x, h + 5.95, tank_z), steel, Vector3.ZERO, hospital)
	# Antena i parallamps
	_mesh_box(Vector3(0.9, 0.5, 0.9), Vector3(cx - 20.0, h + 0.25, cz - 7.5), conc_dark, Vector3.ZERO, hospital)
	_mesh_cylinder(0.06, 6.4, Vector3(cx - 20.0, h + 3.7, cz - 7.5), steel, Vector3.ZERO, hospital)
	for ay in [3.2, 4.4, 5.6]:
		_mesh_box(Vector3(1.6, 0.06, 0.06), Vector3(cx - 20.0, h + ay, cz - 7.5), steel, Vector3.ZERO, hospital)
		_mesh_box(Vector3(0.06, 0.06, 1.2), Vector3(cx - 20.0, h + ay + 0.25, cz - 7.5), steel, Vector3.ZERO, hospital)

	# Cos baix adossat a l'oest (bugaderia/morgue) amb porta de servei
	_solid_box(Vector3(8.0, 5.2, 13.0), Vector3(cx - w * 0.5 - 3.8, 2.61, cz + 2.0), conc_dark, Vector3.ZERO, hospital)
	_mesh_box(Vector3(8.5, 0.24, 13.5), Vector3(cx - w * 0.5 - 3.8, 5.32, cz + 2.0), conc, Vector3.ZERO, hospital)
	_mesh_box(Vector3(3.8, 3.0, 0.14), Vector3(cx - w * 0.5 - 3.8, 1.5, cz + 8.56), steel, Vector3.ZERO, hospital)
	for i in range(6):
		_mesh_box(Vector3(3.6, 0.06, 0.06), Vector3(cx - w * 0.5 - 3.8, 0.35 + float(i) * 0.5, cz + 8.64), conc_dark, Vector3.ZERO, hospital)

	# Porta d'entrada a l'interior (game.tscn)
	var door = DOOR_SCRIPT.new()
	door.name = "PortaHospitalGeneral"
	door.width = 3.0
	door.height = 3.2
	# El fons fosc de l'obertura és a front_z + 0.17; la porta hi queda al
	# davant, dins del porxo, i no encastada dins del pla fosc.
	door.position = Vector3(cx, 1.6, front_z + 0.24)
	door.scene_path = "res://scenes/game.tscn"
	door.transition_title = "HOSPITAL CENTRAL"
	door.arrival_flag = &"hospital_entry_from_raso"
	door.prompt_text = "Entrar a l'Hospital General [E]"
	hospital.add_child(door)

	HOSPITAL_EXTERIOR.build_north_east(self, hospital, cx, cz, w, d, h, gy)
	_build_hospital_parking(hospital, front_z)
	# La runa va davant del mur sud del pàrquing (no darrere): així la base
	# toca el terra visible en lloc de semblar una llosa flotant sobre el mur.
	var rubble_z := front_z + PARKING_SIZE.z + 1.9
	_rubble_pile(Vector3(cx - 28.0, 0.0, rubble_z), 3.2, 14, hospital)
	_rubble_pile(Vector3(cx + 27.0, 0.0, rubble_z), 2.6, 10, hospital)
	# Els cotxes queden a la fila est de places, alliberant l'accés oest i la
	# rotonda de l'entrada. El quart cotxe, que abans era al mig del carrer,
	# ara ocupa la plaça lliure de la mateixa fila.
	_build_car(_g(Vector3(4.5, 0.0, front_z + 3.0)), 0.0, false, self)
	_build_car(_g(Vector3(7.5, 0.0, front_z + 3.0)), 0.0, false, self)
	_build_car(_g(Vector3(10.5, 0.0, front_z + 3.0)), 0.0, true, self)
	_build_car(_g(Vector3(14.0, 0.0, front_z + 3.0)), 0.0, true, self)


func _build_hospital_parking(parent: Node3D, front_z: float) -> void:
	var lot := Node3D.new()
	lot.name = "AparcamentHospital"
	parent.add_child(lot)
	var center_z := front_z + PARKING_SIZE.z * 0.5
	# L'asfalt del pàrquing queda enrasat amb el passeig peatonal que surt per
	# l'obertura sud (mateixa cota i sense graons) i amb la carretera del nord
	# (mateix material): l'entrada de l'hospital és una superfície contínua.
	# S'engrosseix 1,5 cm per sota i s'eixampla uns centímetres dins els murs
	# perquè cap cara coincideixi coplanarment amb el mur ni amb l'edifici.
	_mesh_box(PARKING_SIZE + Vector3(0.04, 0.013, 0.08),
		Vector3(PARKING_CX, 0.0215, center_z + 0.02),
		_mat("asphalt"), Vector3.ZERO, lot)
	# Places només a la fila est: l'oest és l'accés de la carretera del bosc i
	# la rotonda del porxo.
	for x in [3.0, 6.0, 9.0, 12.0]:
		_mesh_box(Vector3(0.1, 0.01, 4.0), Vector3(x, 0.066, front_z + 3.0),
			_mat("white"), Vector3.ZERO, lot)
	for span in [[3.0, 15.5]]:
		var length := float(span[1]) - float(span[0])
		_mesh_box(Vector3(length, 0.01, 0.1),
			Vector3((float(span[0]) + float(span[1])) * 0.5, 0.066, front_z + 5.0),
			_mat("white"), Vector3.ZERO, lot)
	_build_hospital_parking_wall(parent, front_z)


## Mur baix que separa el pàrquing de l'Hospital de la resta d'El Raso. Deixa
## una obertura central cap al passeig peatonal i una altra a ponent per a la
## carretera del bosc.
func _build_hospital_parking_wall(parent: Node3D, front_z: float) -> void:
	var wall := Node3D.new()
	wall.name = "MurAparcament"
	parent.add_child(wall)
	var h := PARKING_WALL_HEIGHT
	var t := PARKING_WALL_THICKNESS
	var west_x := PARKING_CX - PARKING_SIZE.x * 0.5
	var east_x := PARKING_CX + PARKING_SIZE.x * 0.5
	var south_z := front_z + PARKING_SIZE.z
	# Mur lateral est sencer i mur oest partit per l'obertura de la carretera
	# del bosc, que entra cap a la rotonda del porxo.
	_parking_side_wall(wall, east_x, front_z, south_z)
	_parking_side_wall(wall, west_x, front_z, PARKING_WEST_GATE_Z0)
	_parking_side_wall(wall, west_x, PARKING_WEST_GATE_Z1, south_z)
	# Mur sud, partit en dos trams per l'obertura del carrer.
	for seg in [[west_x, -PARKING_GATE_HALF], [PARKING_GATE_HALF, east_x]]:
		var length := float(seg[1]) - float(seg[0])
		if length <= 0.01:
			continue
		var mid_x := (float(seg[0]) + float(seg[1])) * 0.5
		_solid_box(Vector3(length, h, t), Vector3(mid_x, h * 0.5 - 0.01, south_z),
			_mat("brut_concrete"), Vector3.ZERO, wall)
		_mesh_box(Vector3(length + 0.12, 0.12, t + 0.12),
			Vector3(mid_x, h + 0.04, south_z), _mat("brut_concrete_dark"), Vector3.ZERO, wall)
	# Pilars de l'entrada.
	for x in [-PARKING_GATE_HALF, PARKING_GATE_HALF]:
		_mesh_box(Vector3(0.6, h + 0.3, 0.6), Vector3(x, (h + 0.3) * 0.5 - 0.02, south_z),
			_mat("brut_concrete_dark"), Vector3.ZERO, wall)
	_add_sign("APARCAMIENTO", Vector3(-17.5, 2.0, south_z + t * 0.5 + 0.04),
		0.0, 18, Color(0.9, 0.84, 0.68))


func _parking_side_wall(wall: Node3D, x: float, z0: float, z1: float) -> void:
	var h := PARKING_WALL_HEIGHT
	var t := PARKING_WALL_THICKNESS
	var length := z1 - z0
	if length <= 0.01:
		return
	var mid_z := (z0 + z1) * 0.5
	_solid_box(Vector3(t, h, length), Vector3(x, h * 0.5 - 0.01, mid_z),
		_mat("brut_concrete"), Vector3.ZERO, wall)
	_mesh_box(Vector3(t + 0.12, 0.12, length + 0.12),
		Vector3(x, h + 0.04, mid_z), _mat("brut_concrete_dark"), Vector3.ZERO, wall)


# ============================================================================
#  Església
# ============================================================================

func _build_church() -> void:
	# Església Brutalista: nau de formigó vist amb llanterna, campanar asimètric
	# amb creu monumental i portal en degradació (peça hero RB_Church).
	var church := Node3D.new()
	church.name = "Esglesia"
	add_child(church)
	var w := 16.0
	var d := 20.0
	var h := 11.0
	var cx := -28.0
	var cz := -42.0
	var gy := TERRAIN_SCRIPT.height(cx, cz)
	_hero("church", Vector3(cx, gy, cz), 0.0, 1.0, false, church)
	_collision_box(Vector3(w, h, d), Vector3(cx, h * 0.5, cz), church)
	RASO_WEAR.new(self).dress_church(church, cx, cz, gy)
	var front_z := cz + d * 0.5
	var church_door = DOOR_SCRIPT.new()
	church_door.name = "PortaEsglesia"
	church_door.width = 2.7
	church_door.height = 3.3
	# El fons fosc del portal és a front_z + 0.24; la porta ha de quedar per
	# davant seu (el gruix del panell és 0.12) perquè no quedi encastada.
	church_door.position = Vector3(cx, ENTRANCE_STEPS_HEIGHT + 1.65, front_z + 0.31)
	church_door.panel_material = _mat("wood")
	church_door.scene_path = SceneTransitionsScript.scene_path("esglesia")
	church_door.transition_title = "ESGLÉSIA DE EL RASO"
	church_door.arrival_id = &"esglesia_from_raso"
	church_door.prompt_text = "Entrar a l'església [E]"
	church.add_child(church_door)
	_rubble_pile(Vector3(cx - 7.0, 0.0, front_z + 3.8), 2.2, 8, church)
	if _daily_life != null:
		_daily_life.build_church_bell(Vector3(cx, gy, cz))


# ============================================================================
#  Ajuntament (4 plantes de totxo, a la dreta de l'església)
# ============================================================================

func _build_town_hall() -> void:
	# Ajuntament Brutalista de 4 plantes: cos baix de totxo, cos alt de formigó
	# amb brise-soleil, rellotge de formigó, portal amb porxo massís i nucli
	# d'escales (peça hero RB_TownHall; el rètol i la porta són funcionals).
	var hall := Node3D.new()
	hall.name = "Ajuntament"
	add_child(hall)
	var w := 22.0
	var d := 20.0
	var h := 16.0
	var cx := 19.0
	var cz := -42.0
	var gy := TERRAIN_SCRIPT.height(cx, cz)
	_hero("town_hall", Vector3(cx, gy, cz), 0.0, 1.0, false, hall)
	# Bandera gran i esquinçada onejant al pal del terrat (asset a part perquè
	# el vèrtex shader no es fusioni amb l'edifici estàtic).
	const FLAG_LOCAL := Vector3(-9.13, 20.2, 8.6)
	var flag := _hero("town_hall_flag",
		Vector3(cx + FLAG_LOCAL.x, gy + FLAG_LOCAL.y, cz + FLAG_LOCAL.z),
		0.0, 1.0, false, hall)
	if flag != null:
		flag.name = "BanderaAjuntament"
		flag.set_script(TOWN_HALL_FLAG_SCRIPT)
		flag.call("apply_sway")
	_collision_box(Vector3(w, h, d), Vector3(cx, h * 0.5, cz), hall)
	# Les dues columnes del porxo sobresurten del volum de l'edifici: calen
	# col·lisions pròpies perquè el jugador no les pugui travessar.
	TOWN_HALL_PORCH_SCRIPT.build_colliders(self, hall, cx, cz)
	RASO_WEAR.new(self).dress_town_hall(hall, cx, cz, gy)
	var front_z := cz + d * 0.5
	var town_door = DOOR_SCRIPT.new()
	town_door.name = "PortaAjuntament"
	town_door.width = 2.4
	town_door.height = 2.8
	# El fons fosc del portal acaba a front_z + 0.20: la porta es col·loca
	# just al davant, recolzada sobre el replà dels graons.
	town_door.position = Vector3(cx, ENTRANCE_STEPS_HEIGHT + 1.4, front_z + 0.27)
	town_door.panel_material = _mat("wood")
	town_door.scene_path = "res://scenes/ajuntament.tscn"
	town_door.transition_title = "AJUNTAMENT DE EL RASO"
	town_door.arrival_flag = &"ajuntament_entry_from_raso"
	town_door.prompt_text = "Entrar a l'Ajuntament [E]"
	# Control d'armes del sergent: si el jugador ha atacat l'Alcalde o els seus
	# guàrdies, no el deixa entrar armat; el diàleg l'obliga a desarmar-se o a
	# enfrontar-s'hi.
	town_door.armed_gate_flag = &"alcalde_atacat"
	town_door.armed_gate_bypass_flag = &"sargento_enfrontat"
	town_door.gate_dialogue_id = &"sargento"
	town_door.gate_speaker = "Sargento"
	town_door.gate_message = "El sergent no et deixa entrar armat. Deixa les armes o torna-hi desarmat."
	hall.add_child(town_door)
	_rubble_pile(Vector3(cx + 13.5, 0.0, cz + 5.0), 2.0, 8, hall)
	if _daily_life != null:
		_daily_life.build_town_hall_clock(Vector3(cx, gy, cz))


# ============================================================================
#  Motel
# ============================================================================

func _build_motel() -> void:
	# Motel exterior Brutalista/Racionalista: bloc de dues plantes de formigó
	# vist amb passadís volat a l'oest, brise-soleil, portal cobert i rètol
	# (peça hero RB_MotelBlock girada perquè la façana miri a l'oest).
	var motel := Node3D.new()
	motel.name = "Motel"
	add_child(motel)
	var w := MOTEL_W
	var d := MOTEL_D
	var h := MOTEL_H
	var cx := MOTEL_CX
	var cz := MOTEL_CZ
	motel.position.y = TERRAIN_SCRIPT.height(cx, cz)
	_hero("motel_block", Vector3(cx, 0.0, cz), -90.0, 1.0, false, motel)
	_collision_box(Vector3(w, h, d), Vector3(cx, h * 0.5, cz), motel)
	var front_x := cx - w * 0.5
	# El balcó volat (X 33,5..36, Z -9,5..15,5) no és dins la caixa de
	# col·lisió de l'edifici: cal una llosa sòlida per poder-hi caminar fins a
	# la porta de la planta alta. Tanquem la barana oest i les dues testeres;
	# la sud deixa el buit per on arriba l'escala exterior.
	_collision_box(Vector3(2.5, 0.22, 25.0), Vector3(cx - 11.25, 4.20, cz), motel)
	_collision_box(Vector3(0.10, 1.35, 24.8), Vector3(cx - 12.42, 4.98, cz), motel)
	_collision_box(Vector3(2.45, 1.35, 0.10), Vector3(cx - 11.25, 4.98, cz - 12.42), motel)
	var stair_center_x := front_x - MOTEL_STAIR_INSET_X
	var stair_left := stair_center_x - MOTEL_STAIR_WIDTH * 0.5
	var stair_right := stair_center_x + MOTEL_STAIR_WIDTH * 0.5
	var balcony_left := cx - 12.5
	var balcony_right := cx - 10.0
	var south_rail_z := cz + 12.42
	_collision_box(Vector3(stair_left - balcony_left, 1.35, 0.10),
		Vector3((balcony_left + stair_left) * 0.5, 4.98, south_rail_z), motel)
	_collision_box(Vector3(balcony_right - stair_right, 1.35, 0.10),
		Vector3((stair_right + balcony_right) * 0.5, 4.98, south_rail_z), motel)
	RASO_WEAR.new(self).dress_motel(motel, cx, cz)
	# Escala exterior al costat sud. Puja de fora cap al nord i toca la segona
	# planta **fora del voladís del balcó** (que arriba a Z = centre + 12,5):
	# així el sostre del passadís no tapa el cap del jugador mentre hi puja.
	# Cada graó és un bloc massís des del terra fins a la seva cara superior:
	# amb una llosa prima flotant, el raig de detecció d'esglaons passava per
	# sota la llosa i el jugador quedava encallat al segon graó.
	var stairs := Node3D.new()
	stairs.name = "EscalaExterior"
	motel.add_child(stairs)
	for i in range(MOTEL_STAIR_STEPS):
		var step_top := MOTEL_FIRST_STEP_TOP + float(i) * MOTEL_STAIR_RISE
		_solid_box(Vector3(MOTEL_STAIR_WIDTH, step_top, MOTEL_STAIR_DEPTH),
			Vector3(stair_center_x, step_top * 0.5,
				cz + d * 0.5 + MOTEL_STAIR_SOUTH_OFFSET - float(i) * MOTEL_STAIR_DEPTH),
			_mat("brut_concrete"), Vector3.ZERO, stairs)
	# Replà de formigó entre el graó més alt i la vora sud del balcó, perquè
	# el pas quedi continu i a la mateixa cota que la llosa del balcó. Ha de
	# quedar dins el buit entre tots dos: si sobreïx damunt del darrer graó,
	# el raig alt de detecció d'esglaons xoca amb el replà i bloqueja la pujada.
	var last_step_top := MOTEL_FIRST_STEP_TOP \
		+ float(MOTEL_STAIR_STEPS - 1) * MOTEL_STAIR_RISE
	var landing_h := MOTEL_BALCONY_TOP_Y - last_step_top
	var top_step_z := cz + d * 0.5 + MOTEL_STAIR_SOUTH_OFFSET \
		- float(MOTEL_STAIR_STEPS - 1) * MOTEL_STAIR_DEPTH
	var step_north_z := top_step_z - MOTEL_STAIR_DEPTH * 0.5
	var balcony_south_z := cz + (d + 1.0) * 0.5
	var landing_depth := (step_north_z - balcony_south_z) + 0.08
	var landing_z := (step_north_z + balcony_south_z) * 0.5
	_solid_box(Vector3(MOTEL_STAIR_WIDTH, landing_h, landing_depth),
		Vector3(stair_center_x, last_step_top + landing_h * 0.5, landing_z),
		_mat("brut_concrete"), Vector3.ZERO, stairs)
	# Baranes d'acer recolzades als graons i al replà: cada pal s'encasta 5 cm
	# dins el formigó i les barres passen per tots els pals, de manera que cap
	# peça no queda flotant. El passamà és paral·lel a la línia dels graons.
	var rail_root := Node3D.new()
	rail_root.name = "BaranesEscala"
	stairs.add_child(rail_root)
	var rail_z_s := cz + d * 0.5 + MOTEL_STAIR_SOUTH_OFFSET \
		+ MOTEL_STAIR_DEPTH * 0.5
	var rail_y_s := MOTEL_FIRST_STEP_TOP + MOTEL_STAIR_RAIL_HEIGHT
	var rail_z_e := south_rail_z
	var rail_slope := MOTEL_STAIR_RISE / MOTEL_STAIR_DEPTH
	var rail_y_e := rail_y_s + (rail_z_s - rail_z_e) * rail_slope
	for sx in [stair_left + MOTEL_STAIR_RAIL_INSET,
			stair_right - MOTEL_STAIR_RAIL_INSET]:
		_build_motel_stair_rail(rail_root, float(sx), rail_z_s, rail_y_s,
			rail_z_e, rail_y_e, rail_slope, cz, d, landing_z)
	# Rètol Googie MOTEL al terrat (hero RB_MotelSign de Blender): marquesina
	# marró amb lletres crema a les dues cares, fletxa groga corbada i torre
	# d'acer amb creus. Dues llums càlides el fan lluir de nit.
	var sign_pos := Vector3(cx + MOTEL_SIGN_X_OFFSET, MOTEL_SIGN_BASE_Y,
		cz + MOTEL_SIGN_Z_OFFSET)
	_hero("motel_sign", sign_pos, MOTEL_SIGN_YAW, 1.0, false, motel)
	for sz in [-1.3, 1.3]:
		var sign_light := OmniLight3D.new()
		sign_light.position = sign_pos + Vector3(0.0, 5.8, float(sz))
		sign_light.light_color = Color(1.0, 0.70, 0.38)
		sign_light.light_energy = 1.6
		sign_light.omni_range = 10.0
		motel.add_child(sign_light)
		_register_night_light(sign_light, 1.6)
	var motel_door = DOOR_SCRIPT.new()
	motel_door.name = "PortaMotelPlantaBaixa"
	motel_door.width = 1.8
	motel_door.height = 2.6
	motel_door.position = Vector3(front_x - MOTEL_DOOR_STANDOFF, 1.3, cz + 2.0)
	motel_door.rotation.y = PI * 0.5
	motel_door.prompt_text = "Entrar al motel [E]"
	motel_door.scene_path = "res://scenes/motel.tscn"
	motel_door.transition_title = "MOTEL"
	motel_door.arrival_flag = &"motel_entry_from_raso"
	motel.add_child(motel_door)
	# Rètol de recepció sobre el portal cobert: és l'única porta de la planta
	# baixa (les antigues portes d'habitació s'han eliminat del bloc exterior).
	_add_sign("RECEPCIÓN", Vector3(front_x - 2.68, motel.position.y + 3.5, cz + 2.0),
		-PI * 0.5, 26)
	# Única porta de la planta alta, al costat sud del balcó (on arriba
	# l'escala exterior). Carrega directament l'interior de la segona planta.
	var upper_door = DOOR_SCRIPT.new()
	upper_door.name = "PortaMotelPlantaAlta"
	upper_door.width = 1.2
	upper_door.height = 2.3
	upper_door.position = Vector3(front_x - MOTEL_DOOR_STANDOFF,
		MOTEL_BALCONY_TOP_Y + 1.15, cz + MOTEL_UPPER_DOOR_LOCAL_X)
	upper_door.rotation.y = PI * 0.5
	upper_door.prompt_text = "Entrar al motel (planta alta) [E]"
	upper_door.scene_path = "res://scenes/motel.tscn"
	upper_door.transition_title = "MOTEL"
	upper_door.arrival_id = &"motel_upper_from_raso"
	motel.add_child(upper_door)
	# Piscina buida i tancada, allunyada de la façana sud del bloc.
	_build_empty_pool(MOTEL_POOL_POS, motel)
	_build_car(_g(Vector3(29.5, 0.0, 1.0)), PI * 0.5, false, self)
	_rubble_pile(Vector3(30.5, 0.0, 14.5), 2.2, 8, motel)


## Barana lateral de l'escala exterior del Motel: dos travessers inclinats
## (passamà i barra intermèdia) i pals verticals encastats dins cada segon graó
## i dins el replà. El passamà va de `(z_s, y_s)` a `(z_e, y_e)`.
func _build_motel_stair_rail(parent: Node3D, x: float, z_s: float, y_s: float,
		z_e: float, y_e: float, slope: float, cz: float, d: float,
		landing_z: float) -> void:
	var dz := z_s - z_e
	var dy := y_e - y_s
	var length := sqrt(dz * dz + dy * dy)
	var angle := atan2(dy, dz)
	var center := Vector3(x, (y_s + y_e) * 0.5, (z_s + z_e) * 0.5)
	for drop in [0.0, MOTEL_STAIR_RAIL_MID_DROP]:
		_mesh_box(Vector3(MOTEL_STAIR_RAIL_THICKNESS, MOTEL_STAIR_RAIL_THICKNESS, length),
			center - Vector3(0.0, float(drop), 0.0), _mat("brut_steel"),
			Vector3(angle, 0.0, 0.0), parent)
	var post_specs: Array = []
	for i in range(0, MOTEL_STAIR_STEPS, MOTEL_STAIR_RAIL_POST_STRIDE):
		post_specs.append([
			cz + d * 0.5 + MOTEL_STAIR_SOUTH_OFFSET - float(i) * MOTEL_STAIR_DEPTH,
			MOTEL_FIRST_STEP_TOP + float(i) * MOTEL_STAIR_RISE,
		])
	post_specs.append([landing_z, MOTEL_BALCONY_TOP_Y])
	for spec in post_specs:
		var z_p := float(spec[0])
		var support_y := float(spec[1])
		var rail_y := y_s + (z_s - z_p) * slope
		var bottom := support_y - MOTEL_STAIR_POST_EMBED
		var top := rail_y + 0.02
		var post_h := top - bottom
		_mesh_box(Vector3(MOTEL_STAIR_RAIL_THICKNESS, post_h, MOTEL_STAIR_RAIL_THICKNESS),
			Vector3(x, bottom + post_h * 0.5, z_p), _mat("brut_steel"),
			Vector3.ZERO, parent)


func _build_empty_pool(pos: Vector3, parent: Node3D) -> void:
	# Piscina buida de formigó (peça hero RB_EmptyPool) envoltada d'una tanca
	# d'obra i acer amb col·lisió contínua i una porta oberta al costat oest.
	_hero("empty_pool", pos, 0.0, 1.0, false, parent)
	var fence := Node3D.new()
	fence.name = "TancaPiscina"
	fence.position = pos
	parent.add_child(fence)
	var hx := MOTEL_POOL_FENCE_HALF_X
	var z0 := MOTEL_POOL_FENCE_Z0
	var z1 := MOTEL_POOL_FENCE_Z1
	var z_len := z1 - z0
	var z_mid := (z0 + z1) * 0.5
	var wall_h := MOTEL_POOL_FENCE_HEIGHT
	var wall_t := MOTEL_POOL_FENCE_THICKNESS
	var post := MOTEL_POOL_POST
	var gate_half := MOTEL_POOL_GATE_HALF
	var gate_z := MOTEL_POOL_GATE_Z
	# Panells de col·lisió continus: les barres visuals són primes i no
	# generaven col·lisió, per la qual cosa es podia travessar la tanca.
	# Costats nord, sud i est sencers; l'oest es parteix a la porta.
	_collision_box(Vector3(hx * 2.0, wall_h, wall_t),
		Vector3(0.0, wall_h * 0.5, z0), fence)
	_collision_box(Vector3(hx * 2.0, wall_h, wall_t),
		Vector3(0.0, wall_h * 0.5, z1), fence)
	_collision_box(Vector3(wall_t, wall_h, z_len),
		Vector3(hx, wall_h * 0.5, z_mid), fence)
	var west_north_len := (gate_z - gate_half) - z0
	var west_south_len := z1 - (gate_z + gate_half)
	if west_north_len > 0.01:
		_collision_box(Vector3(wall_t, wall_h, west_north_len),
			Vector3(-hx, wall_h * 0.5, z0 + west_north_len * 0.5), fence)
	if west_south_len > 0.01:
		_collision_box(Vector3(wall_t, wall_h, west_south_len),
			Vector3(-hx, wall_h * 0.5, gate_z + gate_half + west_south_len * 0.5), fence)
	# Pals de formigó del perímetre; al costat oest, dos pals flanquegen la
	# porta d'entrada.
	for x in [-hx, -4.0, 0.0, 4.0, hx]:
		for z in [z0, z1]:
			_mesh_box(Vector3(post, wall_h, post),
				Vector3(float(x), wall_h * 0.5, float(z)),
				_mat("brut_concrete"), Vector3.ZERO, fence)
	for i in range(5):
		var z := z0 + z_len * float(i) / 4.0
		_mesh_box(Vector3(post, wall_h, post),
			Vector3(hx, wall_h * 0.5, z), _mat("brut_concrete"), Vector3.ZERO, fence)
	var gate_post := gate_half + post * 0.5
	for z in [z0, z0 + z_len * 0.27, gate_z - gate_post, gate_z + gate_post,
			z0 + z_len * 0.72, z1]:
		_mesh_box(Vector3(post, wall_h, post),
			Vector3(-hx, wall_h * 0.5, float(z)), _mat("brut_concrete"), Vector3.ZERO, fence)
	# Barres d'acer visuals a tot el perímetre; l'oest es talla a la porta.
	for z in [z0, z1]:
		for y in [0.72, 1.15]:
			_mesh_box(Vector3(hx * 2.0, 0.06, 0.06),
				Vector3(0.0, y, float(z)), _mat("brut_steel"), Vector3.ZERO, fence)
	for y in [0.72, 1.15]:
		_mesh_box(Vector3(0.06, 0.06, z_len),
			Vector3(hx, y, z_mid), _mat("brut_steel"), Vector3.ZERO, fence)
		var north_len := gate_z - gate_half - z0 + 0.02
		var south_len := z1 - (gate_z + gate_half) + 0.02
		if north_len > 0.01:
			# Les barres s'encasten 2 cm dins els pals de la porta perquè les
			# cares del final no coincideixin amb les cares dels pals.
			_mesh_box(Vector3(0.06, 0.06, north_len),
				Vector3(-hx, y, z0 + north_len * 0.5),
				_mat("brut_steel"), Vector3.ZERO, fence)
		if south_len > 0.01:
			_mesh_box(Vector3(0.06, 0.06, south_len),
				Vector3(-hx, y, gate_z + gate_half - 0.02 + south_len * 0.5),
				_mat("brut_steel"), Vector3.ZERO, fence)
	# Fulla de la porta de la piscina, oberta cap endins i apartada del pas.
	var leaf := Node3D.new()
	leaf.name = "PortaPiscinaOberta"
	leaf.position = Vector3(-hx, 0.0, gate_z - gate_half)
	leaf.rotation.y = PI * 0.5
	fence.add_child(leaf)
	for y in [0.18, 1.05]:
		_mesh_box(Vector3(0.05, 0.06, gate_half * 2.0 - 0.08),
			Vector3(0.0, y, gate_half - 0.04), _mat("brut_steel"), Vector3.ZERO, leaf)
	for z in [0.03, gate_half * 2.0 - 0.11]:
		_mesh_box(Vector3(0.05, 0.92, 0.06),
			Vector3(0.0, 0.61, float(z)), _mat("brut_steel"), Vector3.ZERO, leaf)
	for z in [0.42, 0.80, 1.18]:
		_mesh_box(Vector3(0.05, 0.90, 0.05),
			Vector3(0.0, 0.61, float(z)), _mat("brut_steel"), Vector3.ZERO, leaf)


# ============================================================================
#  Gasolinera reconvertida en mercat
# ============================================================================

func _build_market() -> void:
	# Antiga gasolinera convertida en mercat: tota l'arquitectura i el mobiliari
	# urbà viu al mòdul `RasoGasolinera` amb els GLB de Blender; aquí només
	# s'hi afegeix el banc de fabricació funcional.
	var market := Node3D.new()
	market.name = "Mercat"
	add_child(market)
	GASOLINERA_SCRIPT.new(self).build(market)
	# Banc de fabricació del taller, sota la marquesina i encarat al pati.
	var bench := CRAFTING_BENCH_SCRIPT.new()
	bench.name = "BancFabricacio"
	bench.position = Vector3(48.0, 0.0, 33.0)
	bench.rotation.y = -PI * 0.5
	market.add_child(bench)


# ============================================================================
#  Polígon industrial del sud: tres fàbriques gairebé iguals
# ============================================================================

func _build_factories() -> void:
	var district := Node3D.new()
	district.name = "PoligonIndustrial"
	add_child(district)

	# Esplanada de formigó i llosana davant de les naus, retallades al pas de
	# la branca asfaltada que connecta el Carrer Major amb la carretera del sud.
	# La retallada de les llosanes deixa 6 cm més de marge sota l'asfalt perquè
	# les cares laterals de les dues làmines no coincideixin.
	var link_poly := ROAD_BUILDER.ribbon_polygon(_south_connector_path(), FACTORY_LINK_WIDTH * 0.5)
	var clip_poly := ROAD_BUILDER.ribbon_polygon(_south_connector_path(), FACTORY_LINK_WIDTH * 0.5 + 0.06)
	var esplanade := PackedVector2Array([
		Vector2(-70.0, 80.0), Vector2(70.0, 80.0),
		Vector2(70.0, 104.0), Vector2(-70.0, 104.0),
	])
	var esplanade_pieces := Geometry2D.clip_polygons(esplanade, clip_poly)
	ROAD_BUILDER.build_slab_polygons(district, "EsplanadaIndustrial", esplanade_pieces,
		0.055, 0.0, _mat("brut_concrete_dark"))
	var apron := PackedVector2Array([
		Vector2(-69.0, 72.0), Vector2(69.0, 72.0),
		Vector2(69.0, 80.0), Vector2(-69.0, 80.0),
	])
	var apron_pieces := Geometry2D.clip_polygons(apron, clip_poly)
	ROAD_BUILDER.build_slab_polygons(district, "LlosanaPoligon", apron_pieces,
		0.053, 0.003, _mat("brut_concrete"))
	for x in range(-60, 61, 12):
		if x == int(FACTORY_LINK_AXIS_X):
			continue  # el passadís de la carretera travessa l'esplanada
		_mesh_box(Vector3(0.14, 0.03, 23.0), Vector3(float(x), 0.066, 92.0),
			_mat("brut_steel"), Vector3.ZERO, district)
	# Esquerdes a la llosana de formigó (fora de l'asfalt).
	for i in range(18):
		var cx := _rng.randf_range(-68.0, 68.0)
		var cz := 77.0 + _rng.randf_range(-3.5, 3.5)
		if absf(cx) < 8.0 or Geometry2D.is_point_in_polygon(Vector2(cx, cz), link_poly):
			continue
		_mesh_box(Vector3(_rng.randf_range(0.6, 2.4), 0.012, _rng.randf_range(0.12, 0.4)),
			Vector3(cx, 0.0605, cz), _mat("dark"), Vector3(0, _rng.randf_range(0, TAU), 0), district)

	# Fanals de l'esplanada (alguns morts).
	for spec in [
		[Vector3(-58.0, 0.0, 75.0), true], [Vector3(-30.0, 0.0, 75.0), false],
		[Vector3(30.0, 0.0, 75.0), false], [Vector3(58.0, 0.0, 75.0), true],
	]:
		_build_street_lamp(spec[0], bool(spec[1]), district)

	# Les tres naus, pràcticament iguals.
	for i in range(FACTORY_XS.size()):
		_build_factory(Vector3(FACTORY_XS[i], 0.0, FACTORY_Z), i, district)

	# Contenidors, barrils i runa repartits pel polígon.
	_build_container(Vector3(-24.0, 0.0, 79.0), 0.0, district)
	_build_container(Vector3(65.5, 0.0, 78.0), 0.15, district)
	_build_dumpster(Vector3(-15.0, 0.0, 76.5), district)
	_build_dumpster(Vector3(-12.0, 0.0, 76.5), district)
	_build_car(Vector3(-20.0, 0.0, 68.0), PI * 0.5, false, district)
	_build_car(Vector3(-28.0, 0.0, 66.0), PI * 0.5, true, district)
	for pos in [Vector3(-26.0, 0.0, 98.0), Vector3(72.0, 0.0, 98.0),
			Vector3(-63.0, 0.0, 82.0), Vector3(63.0, 0.0, 86.0)]:
		_build_dead_tree(pos, district)
	_rubble_pile(Vector3(-36.0, 0.0, 75.5), 3.0, 14, district)
	_rubble_pile(Vector3(36.0, 0.0, 75.5), 3.0, 14, district)


func _build_factory(center: Vector3, index: int, parent: Node3D) -> void:
	# Nau industrial Brutalista/Racionalista: cos de totxo amb pòrtics de formigó,
	# teulada en dent de serra amb claraboies, moll de càrrega i xemeneia.
	# La malla és una peça hero de Blender (RB_FactoryHall / Ruined) girada 180°
	# perquè la façana principal (finestres d'oficines i moll) miri al nord.
	var factory := Node3D.new()
	factory.name = "Fabrica%d" % (index + 1)
	factory.position = center
	parent.add_child(factory)

	var front_z := -FACTORY_D * 0.5
	var ruined := index == 2
	_hero("factory_ruined" if ruined else "factory", Vector3.ZERO, 180.0, 1.0, false, factory)
	_collision_box(Vector3(FACTORY_W, FACTORY_H, FACTORY_D), Vector3(0.0, FACTORY_H * 0.5, 0.0), factory)
	RASO_WEAR.new(self).dress_factory(factory, index, front_z, ruined)

	# Moll de càrrega de formigó amb graons (estructura funcional del món).
	_solid_box(Vector3(9.2, 1.0, 2.4), Vector3(0.0, 0.5, front_z - 1.25),
		_mat("brut_concrete"), Vector3.ZERO, factory)
	for i in range(3):
		_mesh_box(Vector3(1.5, 0.18, 1.0), Vector3(-5.2, 0.08 + float(i) * 0.28,
			front_z - 0.57 - float(i) * 0.9), _mat("brut_board"), Vector3.ZERO, factory)

	# Porta d'oficines: carrega l'interior propi de cada fàbrica.
	_build_factory_door(factory, index, front_z)
	# Graó d'entrada enganxat a la façana (la cimentació del GLB arriba fins a
	# z = front_z - 0.2; el graó hi recolza i la porta queda al seu damunt).
	_mesh_box(Vector3(2.4, FACTORY_DOOR_STEP_H, 0.9),
		Vector3(FACTORY_DOOR_X, FACTORY_DOOR_STEP_H * 0.5 - 0.01, front_z - 0.65),
		_mat("brut_concrete"), Vector3.ZERO, factory)
	var door_light := OmniLight3D.new()
	door_light.position = Vector3(FACTORY_DOOR_X, 2.9, front_z - 0.9)
	door_light.light_color = Color(1.0, 0.74, 0.42)
	door_light.light_energy = 2.2
	door_light.omni_range = 8.0
	factory.add_child(door_light)
	_register_night_light(door_light, 2.2)

	# Rètol de la fàbrica sobre la banda de formigó de la façana.
	_add_sign(FACTORY_NAMES[index], center + Vector3(0.0, 10.2, front_z - 0.34),
		PI, 30, Color(0.9, 0.86, 0.76))

	# Xemeneia de totxo amb franges de formigó i balisa vermella, fora de la nau.
	var chimney_x := 17.2
	_hero("chimney", Vector3(chimney_x, 0.0, FACTORY_D * 0.25), 0.0, 1.0, false, factory)
	_collision_box(Vector3(3.2, 18.8, 3.2), Vector3(chimney_x, 9.4, FACTORY_D * 0.25), factory)
	var chimney_light := OmniLight3D.new()
	chimney_light.position = Vector3(chimney_x, 18.9, FACTORY_D * 0.25)
	chimney_light.light_color = Color(1.0, 0.2, 0.12)
	chimney_light.light_energy = 0.8
	chimney_light.omni_range = 4.0
	factory.add_child(chimney_light)
	# Balisa vermella de la xemeneia: sempre encesa (també de dia).
	_register_night_light(chimney_light, 0.8, true, false)

	# Pati de maniobres: caixes, barrils i runa.
	for i in range(4):
		_build_crate(Vector3(-4.6 + float(i % 2) * 1.1, 0.0, front_z - 4.2 +
			float(i / 2) * 0.9), factory)
	for pos in [Vector3(6.0, 0.0, front_z - 5.0), Vector3(6.9, 0.0, front_z - 5.7),
			Vector3(6.2, 0.0, front_z - 6.4)]:
		_build_barrel(pos, factory)
	# La runa de la fàbrica central es desplaça a ponent perquè la branca
	# viària passi pel buit entre les fàbriques central i est.
	var rubble_x := -19.0 if index == 1 else 11.0
	_rubble_pile(Vector3(center.x + rubble_x, 0.0, center.z + front_z - 5.0),
		2.2, 8, parent)
	if ruined:
		# Bigues caigudes al pati de la nau esfondrada.
		_mesh_box(Vector3(6.0, 0.22, 0.42), Vector3(-2.0, 1.2, front_z - 3.0),
			_mat("brut_steel"), Vector3(deg_to_rad(12.0), 0, deg_to_rad(-8.0)), factory)
		_mesh_box(Vector3(5.0, 0.22, 0.36), Vector3(4.0, 0.12, front_z - 4.0),
			_mat("brut_rust"), Vector3(deg_to_rad(-9.0), 0, deg_to_rad(14.0)), factory)


## Porta funcional de la nau cap al seu interior. Cada fàbrica té la seva
## escena i la seva arribada declarades a la taula central
## `SceneTransitions`; aquí només es decideix quina toca segons l'índex.
func _build_factory_door(factory: Node3D, index: int, front_z: float) -> void:
	var scene_id := String(FACTORY_SCENE_IDS[index])
	# Marc fosc que omple el gruix entre la façana i el pla de la porta, perquè
	# la cimentació del GLB no tapi la part de baix de la fulla.
	_mesh_box(Vector3(FACTORY_PORTAL_W, FACTORY_PORTAL_H, 0.10),
		Vector3(FACTORY_DOOR_X, FACTORY_PORTAL_H * 0.5, front_z - 0.165),
		_mat("dark"), Vector3.ZERO, factory)
	var door := DOOR_SCRIPT.new()
	door.name = "PortaFabrica%d" % (index + 1)
	door.width = FACTORY_DOOR_W
	door.height = FACTORY_DOOR_H
	door.position = Vector3(FACTORY_DOOR_X,
		FACTORY_DOOR_STEP_H + FACTORY_DOOR_H * 0.5, front_z - 0.27)
	door.rotation.y = PI
	door.panel_material = _mat("brut_steel")
	door.metal_door = true
	door.handle_material = _mat("brut_rust")
	door.scene_path = SceneTransitionsScript.scene_path(scene_id)
	door.transition_title = FACTORY_NAMES[index]
	door.arrival_id = StringName(scene_id + "_from_raso")
	door.prompt_text = FACTORY_DOOR_PROMPTS[index]
	factory.add_child(door)


func _window_facing(parent: Node3D, pos: Vector3, yaw: float, size: Vector2,
		balcony: bool) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	_window(root, Vector3.ZERO, size, balcony)


func _sawtooth_roof(parent: Node3D, w: float, d: float, base_y: float,
		ruined: bool) -> void:
	var bays := 5
	var bay_w := w / float(bays)
	var angle := deg_to_rad(18.0)
	var panel_len := bay_w / cos(angle)
	var rise := bay_w * tan(angle)
	for i in range(bays):
		var x := -w * 0.5 + bay_w * (float(i) + 0.5)
		if ruined and i == 3:
			# Forat a la teulada: només queden les bigues.
			for z in [-d * 0.3, 0.0, d * 0.3]:
				_mesh_box(Vector3(bay_w, 0.16, 0.2), Vector3(x, base_y + 0.2, z),
					_mat("wood"), Vector3.ZERO, parent)
			continue
		_mesh_box(Vector3(panel_len + 0.06, 0.18, d + 0.8),
			Vector3(x, base_y + rise * 0.5, 0.0),
			_mat("roof_dark") if i % 2 == 0 else _mat("roof"),
			Vector3(0.0, 0.0, angle), parent)
		# Claraboia vertical al costat alt del dent de serra.
		var high_x := x + bay_w * 0.5 - 0.06
		_mesh_box(Vector3(0.1, rise * 0.72, d + 0.5),
			Vector3(high_x, base_y + rise * 0.55, 0.0), _mat("glass"),
			Vector3.ZERO, parent)
		_mesh_box(Vector3(0.16, rise * 0.82, 0.14),
			Vector3(high_x, base_y + rise * 0.55, -d * 0.5), _mat("metal"),
			Vector3.ZERO, parent)


func _build_barrel(pos: Vector3, parent: Node3D) -> void:
	# Barril metàl·lic amb nervis i rovell (peça hero RB_Barrel).
	var yaw := float(int(absf(pos.x * 17.0 + pos.z * 29.0)) % 360)
	_hero("barrel", pos, yaw, 1.0, false, parent)


func _build_container(pos: Vector3, yaw: float, parent: Node3D) -> void:
	# Contenidor marítim de 6 m amb nervis i portes (peça hero RB_Container).
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	_hero("container", Vector3.ZERO, 0.0, 1.0, false, root)
	_collision_box(Vector3(5.95, 2.55, 2.35), Vector3(0.0, 1.3, 0.0), root)


# ============================================================================
#  Tapa de clavegueram (porta cap a l'interior del clavegueram)
# ============================================================================

func _build_manhole() -> void:
	var sewer := Node3D.new()
	sewer.name = "Clavegueram"
	add_child(sewer)
	var pos := MANHOLE_POSITION

	# Closca de formigó, anell de ferro i forat fosc sota la tapa.
	_mesh_box(Vector3(2.8, 0.04, 2.8), pos + Vector3(0.0, 0.01, 0.0),
		_mat("sidewalk"), Vector3.ZERO, sewer)
	_mesh_cylinder(0.98, 0.12, pos + Vector3(0.0, 0.06, 0.0), _mat("rust"),
		Vector3.ZERO, sewer)
	_mesh_cylinder(0.8, 0.06, pos + Vector3(0.0, 0.11, 0.0), _mat("dark"),
		Vector3.ZERO, sewer)

	var hatch = MANHOLE_SCRIPT.new()
	hatch.name = "TapaClavegueram"
	hatch.width = 1.35
	hatch.height = 1.35
	hatch.thickness = 0.1
	hatch.position = pos
	hatch.rotation.x = -PI * 0.5
	hatch.scene_path = "res://scenes/clavegueram.tscn"
	hatch.transition_title = "CLAVEGUERAM DE EL RASO"
	hatch.arrival_flag = &"clavegueram_entry_from_raso"
	hatch.prompt_text = "Baixar al clavegueram [E]"
	sewer.add_child(hatch)


# ============================================================================
#  Cases i barris
# ============================================================================

func _build_houses() -> void:
	var houses := Node3D.new()
	houses.name = "Cases"
	add_child(houses)
	# Barri oest: cases adossades, façana cap al carrer (est). Les tres cases
	# centrals són de la Remedios, en Roque i en Gabriel (`house_registry.gd`);
	# les dues dels extrems són llits d'habitants genèrics.
	var west_ids: Array[StringName] = [&"", &"roque", &"remedios", &"gabriel", &"", &""]
	var west_residents: Array[StringName] = [
		&"generic:oest_nord", &"roque", &"remedios", &"gabriel", &"", &"generic:oest_sud"]
	for i in range(6):
		var z := -24.0 + float(i) * 12.0
		var ruined := i == 1 or i == 4
		_build_house(Vector3(-44.0, 0.0, z), 10.0, 10.0, 2 if i % 2 == 0 else 1,
			PI * 0.5, i % 3, ruined, houses, west_ids[i], west_residents[i])
	# Barri sud: cases davant del Carrer Major. La Pilar i en Toño hi tenen casa.
	var south_ids: Array[StringName] = [&"", &"pilar", &"tono", &""]
	var south_residents: Array[StringName] = [
		&"generic:sud_oest", &"pilar", &"tono", &"generic:sud_est"]
	for i in range(4):
		var x := -30.0 if i == 0 else (-18.0 if i == 1 else (18.0 if i == 2 else 30.0))
		var ruined := i == 2
		_build_house(Vector3(x, 0.0, 57.0), 10.0, 10.0, 2 if i % 2 == 0 else 1,
			PI, (i + 1) % 3, ruined, houses, south_ids[i], south_residents[i])
	# Barri est, al sud del mercat. La casa del Joaquín és la primera.
	var east_ids: Array[StringName] = [&"joaquin", &""]
	var east_residents: Array[StringName] = [&"joaquin", &""]
	for i in range(2):
		_build_house(Vector3(44.0, 0.0, 56.0 + float(i) * 12.0), 10.0, 10.0, 2,
			-PI * 0.5, (i + 2) % 3, i == 1, houses, east_ids[i], east_residents[i])
	# Dues cases aïllades a prop de l'hospital: la de l'est allotja un habitant
	# genèric; la de l'oest està en ruïna i no té ningú.
	# La casa aïllada de l'oest queda a 7 m de la carretera de l'Hospital
	# (X −70), amb marge suficient perquè el vial passi net.
	_build_house(Vector3(-54.0, 0.0, -44.0), 10.0, 10.0, 1, PI * 0.5, 1, true, houses)
	_build_house(Vector3(42.0, 0.0, -52.0), 10.0, 10.0, 2, -PI * 0.5, 0, false, houses,
		&"", &"generic:aillada_est")
	# Casa genèrica addicional del barri sud: dona llit a un dels habitants
	# genèrics del poble (`HouseRegistry.GENERIC_HOMES` / `RasoCommunity`).
	var extra := HouseRegistry.EXTRA_GENERIC_HOUSE
	_build_house(extra.get("center", Vector3(-42.0, 0.0, 57.0)), 10.0, 10.0,
		int(extra.get("floors", 1)), float(extra.get("yaw", PI)),
		int(extra.get("palette", 2)), bool(extra.get("ruined", false)), houses,
		&"", &"generic:sud_lluny")


func _build_house(center: Vector3, w: float, d: float, floors: int, yaw: float,
		palette: int, ruined: bool, parent: Node3D, house_id: StringName = &"",
		resident_key: StringName = &"") -> void:
	# Habitatge racionalista: estructura de formigó, tancaments de totxo,
	# coberta plana amb muret i terrassa (peces hero RB_HouseBlock2F / 1F).
	var house := Node3D.new()
	house.position = center
	house.rotation.y = yaw
	house.set_meta("floors", floors)
	parent.add_child(house)
	var h := 3.6 * float(floors)
	var asset := "house_2f" if floors >= 2 else "house_1f"
	_hero(asset, Vector3.ZERO, 0.0, 1.0, false, house)
	_collision_box(Vector3(w, h + 0.2, d), Vector3(0, (h + 0.2) * 0.5, 0), house)
	RASO_WEAR.new(self).dress_house(house, palette, ruined, h)
	# Façana: porta (les cases dels veïns tenen interior de veritat; la resta
	# són portes tapiades amb taulons, sense prompt ni text) i finestres ja
	# modelades al GLB. Les cases habitades encenen les finestres i el fum.
	var front_z := d * 0.5
	if house_id != &"":
		_build_owned_house_door(house, house_id, front_z)
	else:
		_build_sealed_house_door(house, front_z)
	if _daily_life != null and resident_key != &"" and not ruined:
		_daily_life.register_house(center, yaw, floors, resident_key)
	if ruined:
		_broken_top(house, w, d, h)
		# Placa de forjat caiguda i runa a la façana.
		_mesh_box(Vector3(w * 0.55, 0.22, d * 0.45), Vector3(-w * 0.16, h * 0.72, 0.4),
			_mat("brut_board"), Vector3(deg_to_rad(10.0), 0.0, deg_to_rad(8.0)), house)
		_rubble_pile(Vector3(3.3, 0.0, 7.4), 1.2, 8, house)


## Porta funcional d'una casa propietat d'un veí. Carrega l'interior
## reutilitzable de `scenes/casa_raso.tscn`. No posa cap rètol a la façana:
## les cases dels veïns es reconeixen per la porta funcional i pel diàleg.
func _build_owned_house_door(house: Node3D, house_id: StringName, front_z: float) -> void:
	var spec := HouseRegistry.get_house(house_id)
	var door := HOUSE_DOOR_SCRIPT.new()
	door.name = "PortaCasa"
	door.house_id = house_id
	door.owner_name = String(spec.get("owner", ""))
	door.width = 1.5
	door.height = 2.4
	door.position = Vector3(0.0, 1.2, front_z + 0.14)
	door.scene_path = SceneTransitionsScript.scene_path("casa_raso")
	door.transition_title = String(spec.get("title", "CASA DE EL RASO"))
	door.arrival_id = &"casa_raso"
	door.prompt_text = String(spec.get("prompt", "Entrar a la casa [E]"))
	door.panel_material = _mat("wood")
	door.handle_material = _mat("metal")
	house.add_child(door)


## Porta tapiada amb taulons creuats de les cases sense interior: comunica
## visualment que no s'hi pot entrar, sense prompt ni missatge emergent.
func _build_sealed_house_door(house: Node3D, front_z: float) -> void:
	var root := Node3D.new()
	root.name = "PortaTapiada"
	house.add_child(root)
	var plank_mat := _mat("wood")
	var z_base := front_z + 0.13
	for i in range(4):
		var y := 0.52 + float(i) * 0.56
		var tilt := deg_to_rad(-4.0 + float((i * 3) % 3) * 4.0)
		_mesh_box(Vector3(1.92 - float(i % 2) * 0.22, 0.16, 0.05),
			Vector3(0.0, y, z_base + float(i) * 0.014), plank_mat,
			Vector3(0.0, 0.0, tilt), root)
	_mesh_box(Vector3(2.08, 0.18, 0.05), Vector3(0.0, 1.35, z_base + 0.07),
		plank_mat, Vector3(0.0, 0.0, deg_to_rad(50.0)), root)


# ============================================================================
#  Detalls de façana i teulades
# ============================================================================

func _window(parent: Node3D, pos: Vector3, size: Vector2, balcony: bool) -> void:
	_mesh_box(Vector3(size.x + 0.3, size.y + 0.3, 0.08), pos, _mat("white"), Vector3.ZERO, parent)
	_mesh_box(Vector3(size.x, size.y, 0.12), pos + Vector3(0, 0, 0.04), _mat("glass"), Vector3.ZERO, parent)
	_mesh_box(Vector3(0.06, size.y, 0.05), pos + Vector3(0, 0, 0.11), _mat("wood"), Vector3.ZERO, parent)
	_mesh_box(Vector3(size.x + 0.45, 0.1, 0.28), pos + Vector3(0, -size.y * 0.5 - 0.08, 0.1), _mat("white"), Vector3.ZERO, parent)
	# Persiana de fusta mig caiguda.
	_mesh_box(Vector3(size.x + 0.1, 0.25, 0.06), pos + Vector3(0, size.y * 0.5 - 0.15, 0.12),
		_mat("wood"), Vector3(0, 0, deg_to_rad(-7.0)), parent)
	if balcony:
		_mesh_box(Vector3(size.x + 0.8, 0.14, 0.7), pos + Vector3(0, -size.y * 0.5 - 0.2, 0.4), _mat("sidewalk"), Vector3.ZERO, parent)
		for i in range(4):
			var bx := -size.x * 0.5 - 0.2 + float(i) * (size.x + 0.4) / 3.0
			_mesh_box(Vector3(0.05, 0.9, 0.05), pos + Vector3(bx, -size.y * 0.5 + 0.3, 0.7), _mat("metal"), Vector3.ZERO, parent)
		_mesh_box(Vector3(size.x + 0.7, 0.06, 0.06), pos + Vector3(0, -size.y * 0.5 + 0.75, 0.7), _mat("metal"), Vector3.ZERO, parent)


func _gable_roof(parent: Node3D, w: float, d: float, base_y: float, ruined: bool) -> void:
	var angle := deg_to_rad(27.0)
	var panel_len := (w * 0.5) / cos(angle)
	var rise := (w * 0.5) * tan(angle)
	var panel_size := Vector3(panel_len, 0.22, d + 0.8)
	if ruined:
		# Només queda mitja teulada i bigues a la vista.
		_mesh_box(panel_size, Vector3(-w * 0.25, base_y + rise * 0.5, 0),
			_mat("roof"), Vector3(0, 0, angle), parent)
		for z in [-d * 0.3, 0.0, d * 0.3]:
			_mesh_box(Vector3(w, 0.14, 0.16), Vector3(0, base_y + 0.1, z), _mat("wood"), Vector3.ZERO, parent)
	else:
		_mesh_box(panel_size, Vector3(-w * 0.25, base_y + rise * 0.5, 0),
			_mat("roof"), Vector3(0, 0, angle), parent)
		_mesh_box(panel_size, Vector3(w * 0.25, base_y + rise * 0.5, 0),
			_mat("roof"), Vector3(0, 0, -angle), parent)
		_mesh_box(Vector3(0.35, 0.3, d + 1.0), Vector3(0, base_y + rise + 0.12, 0),
			_mat("roof_dark"), Vector3.ZERO, parent)


func _broken_top(parent: Node3D, w: float, d: float, h: float) -> void:
	# Coronació trencada: els blocs recolzen dins el muret de la terrassa
	# (no pengen a la façana ni surten de l'amplada de la casa, que abans els
	# feia semblar peces flotant al buit).
	var crown := Node3D.new()
	crown.name = "CoronacioTrencada"
	parent.add_child(crown)
	var parapet_top := h + 0.91
	var embed := 0.19
	var base_y := parapet_top - embed
	var count := 5
	var usable := w - 1.8
	var block_w := 1.35
	for i in range(count):
		var x := -usable * 0.5 + usable * (float(i) + 0.5) / float(count)
		var extra := 0.28 + float((i * 7) % 4) * 0.16
		var block_h := extra + embed
		var mat := _mat("brut_concrete") if i % 3 != 0 else _mat("brut_brick")
		var tilt := deg_to_rad(-4.0 + float((i * 5) % 4) * 2.5)
		_mesh_box(Vector3(block_w, block_h, 0.46),
			Vector3(x, base_y + block_h * 0.5, d * 0.5 - 0.08), mat,
			Vector3(0, 0, tilt), crown)


# ============================================================================
#  Runa, runes i detalls del poble
# ============================================================================

func _build_ruins() -> void:
	var ruins := Node3D.new()
	ruins.name = "Runes"
	add_child(ruins)
	# Piles de runa repartides pel poble, a la vista i amb la base recolzada.
	for spec in [
		[Vector3(-52.0, 0.0, -20.0), 3.2], [Vector3(54.0, 0.0, -30.0), 3.5],
		[Vector3(-30.0, 0.0, 28.0), 2.6], [Vector3(24.0, 0.0, 48.0), 3.0],
		[Vector3(0.0, 0.0, 46.0), 2.2], [Vector3(62.0, 0.0, -78.0), 2.8],
		[Vector3(68.0, 0.0, -58.0), 2.5], [Vector3(-61.0, 0.0, 18.0), 3.4],
	]:
		_rubble_pile(_g(spec[0]), float(spec[1]), 14, ruins)
	# Mur caigut i solars buits (lleugerament enfonsats perquè les peces
	# inclinades no aixequin cap cantonada del terra).
	_broken_wall(_g(Vector3(-58.0, 0.0, 10.0)), 14.0, 0.0, ruins)
	_broken_wall(_g(Vector3(58.0, 0.0, 62.0)), 12.0, PI * 0.5, ruins)
	_broken_wall(_g(Vector3(62.0, 0.0, 66.0)), 10.0, 0.0, ruins)
	# Vegetació seca i mates, inclinades amb el terreny (fora del paviment
	# del passeig peatonal).
	for i in range(30):
		var x := _rng.randf_range(-76.0, 76.0)
		var z := _rng.randf_range(-86.0, 76.0)
		var size := Vector3(_rng.randf_range(0.5, 1.4), _rng.randf_range(0.25, 0.7), _rng.randf_range(0.5, 1.4))
		if PROMENADE_SCRIPT.contains_point(x, z, 0.8):
			continue
		var yaw := _rng.randf_range(0.0, TAU)
		_sloped_box(size, Vector3(x, TERRAIN_SCRIPT.height(x, z) + size.y * 0.5 - 0.05, z),
			_mat("green_dry"), _ground_basis(x, z, yaw), ruins)
	# Cartell de benvinguda al poble: tauler i pals de formigó amb tirants
	# d'acer (peça hero RB_WelcomeSign). Els pals queden dins de l'amplada del
	# tauler (WELCOME_SIGN_POST_X) i el rètol s'enganxa a la cara nord.
	_hero("welcome_sign", _g(Vector3(WELCOME_SIGN_CENTER.x, 0.0, WELCOME_SIGN_CENTER.z)),
		0.0, 1.0, false, ruins)
	_add_welcome_sign_collision(ruins)
	_add_sign("EL RASO",
		_g(WELCOME_SIGN_CENTER + Vector3(0.0, 0.0, -WELCOME_SIGN_SIZE.z * 0.5 - 0.06)),
		PI, 54, Color(0.94, 0.88, 0.72))


## Col·lisió explícita del rètol de benvinguda: pals, blocs baixos i tauler
## superior, sense cap caixa que tanqui el pas central per sota.
func _add_welcome_sign_collision(parent: Node3D) -> void:
	var base := _g(Vector3(WELCOME_SIGN_CENTER.x, 0.0, WELCOME_SIGN_CENTER.z))
	for side in [-1.0, 1.0]:
		_collision_box(WELCOME_SIGN_POST_COLLIDER,
			base + Vector3(side * WELCOME_SIGN_POST_X,
				WELCOME_SIGN_POST_HEIGHT * 0.5, 0.0), parent)
	var beam_bottom := WELCOME_SIGN_CENTER.y - WELCOME_SIGN_SIZE.y * 0.5
	var beam_height := WELCOME_SIGN_POST_HEIGHT - beam_bottom
	_collision_box(Vector3(WELCOME_SIGN_SIZE.x + 0.1, beam_height,
			WELCOME_SIGN_BEAM_DEPTH),
		base + Vector3(0.0, beam_bottom + beam_height * 0.5, -0.05), parent)
	for spec in WELCOME_SIGN_BASE_BLOCKS:
		var size: Vector3 = spec[1]
		_collision_box(size,
			base + Vector3(float(spec[0]), size.y * 0.5, WELCOME_SIGN_BLOCK_Z), parent)


func _broken_wall(pos: Vector3, length: float, yaw: float, parent: Node3D) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	var segments := int(length / 1.4)
	for i in range(segments):
		var h := 0.6 + float((i * 5) % 5) * 0.55
		var x := -length * 0.5 + 0.7 + float(i) * 1.4
		# Els blocs s'enfonsen 0,16 m: la inclinació màxima no aixeca cap
		# aresta per sobre del terra.
		_mesh_box(Vector3(1.25, h + 0.16, 0.45), Vector3(x, h * 0.5 - 0.08, 0), _mat("plaster_b"),
			Vector3(0, 0, deg_to_rad(-4.0 + float(i % 3) * 4.0)), root)


func _rubble_pile(center: Vector3, radius: float, count: int, parent: Node3D) -> void:
	# Pila de runa de formigó i totxo amb ferralla (peça hero RB_RubblePile).
	# S'encaixa al relleu i s'escala segons el radi demanat; `count` es manté
	# per compatibilitat amb els cridadors històrics.
	# Gat de la pila de runa perquè no quedi cap peça flotant sobre el
	# pendent: el prop s'encaixa al terreny i s'hi enfonsa uns centímetres.
	var world := parent.global_transform * center
	var local := parent.to_local(Vector3(world.x, TERRAIN_SCRIPT.height(world.x, world.z), world.z))
	var scale_f := clampf(radius / 1.9, 0.55, 1.35)
	if count < 8:
		scale_f *= 0.85
	local.y -= 0.07 * scale_f
	var yaw := float((int(absf(center.x * 7.0 + center.z * 13.0))) % 360)
	_hero("rubble", local, yaw, scale_f, false, parent)


# ============================================================================
#  Mobiliari urbà
# ============================================================================

func _build_street_furniture() -> void:
	var furniture := Node3D.new()
	furniture.name = "MobiliariUrba"
	add_child(furniture)
	# Fanals al llarg del Carrer Major (alguns trencats).
	for spec in [
		[Vector3(-9.4, 0.0, -55.0), true], [Vector3(5.8, 0.0, -40.0), false],
		[Vector3(-9.4, 0.0, -18.0), true], [Vector3(9.4, 0.0, 2.0), false],
		[Vector3(-9.4, 0.0, 24.0), true], [Vector3(9.4, 0.0, 44.0), false],
		[Vector3(-9.4, 0.0, 64.0), false],
	]:
		_build_street_lamp(_g(spec[0]), bool(spec[1]), furniture)
	# Pals elèctrics, separats de la façana de l'Ajuntament i del passeig
	# peatonal (el primer passa a l'extrem est de l'obertura del pàrquing).
	for pos in [Vector3(12.2, 0.0, -54.0), Vector3(10.5, 0.0, -20.0), Vector3(10.5, 0.0, 12.0),
			Vector3(10.5, 0.0, 46.0), Vector3(10.5, 0.0, 65.0)]:
		_build_power_pole(_g(pos), furniture)
	# Cotxes abandonats a la resta del Carrer Major sud i de la plaça.
	_build_car(_g(Vector3(4.0, 0.0, 66.0)), -0.2, false, furniture)
	_build_car(_g(Vector3(-3.0, 0.0, 8.0)), 1.1, true, furniture)
	_build_car(_g(Vector3(-4.0, 0.0, 60.0)), 0.4, true, furniture)
	# Contenidors i brossa.
	for pos in [Vector3(29.0, 0.0, 46.0), Vector3(-10.0, 0.0, 30.0)]:
		_build_dumpster(_g(pos), furniture)
	# Parada d'autobús.
	_build_bus_stop(_g(Vector3(-10.5, 0.0, 52.0)), furniture)
	# Arbres morts aïllats.
	for pos in [Vector3(-16.0, 0.0, 34.0), Vector3(18.0, 0.0, -56.0), Vector3(56.0, 0.0, 24.0)]:
		_build_dead_tree(_g(pos), furniture)


func _build_street_lamp(pos: Vector3, broken: bool, parent: Node3D) -> void:
	# Fanal racionalista de formigó i acer amb braç volat (peça hero).
	var lamp_node := _hero("street_lamp", pos, 0.0, 1.0, false, parent)
	_collision_box(Vector3(0.42, 5.0, 0.42), pos + Vector3(0.0, 2.5, 0.0), parent)
	if broken:
		if lamp_node != null:
			_dim_asset_emissive(lamp_node, _mat("metal"))
		return
	var lamp := OmniLight3D.new()
	lamp.position = pos + Vector3(1.0, 4.9, 0)
	lamp.light_color = Color(1.0, 0.78, 0.48)
	lamp.light_energy = 2.6
	lamp.omni_range = 13.0
	parent.add_child(lamp)
	_register_night_light(lamp, 2.6)


## Apaga les superfícies emissores (MAT_LampWarm / MAT_ColdLight...) d'un
## asset hero, per als fanals trencats.
func _dim_asset_emissive(node: Node, mat: Material) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var cur := mi.get_surface_override_material(i)
				if cur == null:
					cur = mi.mesh.surface_get_material(i)
				if cur != null:
					var mat_name := String(cur.resource_name)
					if mat_name.contains("Light") or mat_name.contains("Lamp") or mat_name.contains("Neon"):
						mi.set_surface_override_material(i, mat)
	for child in node.get_children():
		_dim_asset_emissive(child, mat)


func _build_power_pole(pos: Vector3, parent: Node3D) -> void:
	# Pal de formigó amb creuetes d'acer, aïlladors i transformador.
	_hero("power_pole", pos, 0.0, 1.0, false, parent)
	_collision_box(Vector3(0.42, 8.0, 0.42), pos + Vector3(0.0, 4.0, 0.0), parent)


func _build_bench(pos: Vector3, yaw: float, parent: Node3D) -> void:
	# Banc de formigó i fustes de fusta (peça hero amb col·lisió).
	_hero("bench", pos, rad_to_deg(yaw), 1.0, true, parent)


func _build_dead_tree(pos: Vector3, parent: Node3D) -> void:
	# Arbre mort amb branques retorçades (peça hero RB_DeadTree).
	var yaw := float(int(absf(pos.x * 5.0 + pos.z * 11.0)) % 360)
	_hero("dead_tree", pos, yaw, 0.9 + float(int(absf(pos.z * 3.0)) % 3) * 0.06, false, parent)


func _build_car(pos: Vector3, yaw: float, wrecked: bool, parent: Node3D) -> Node3D:
	# Cotxe abandonat (o sinistre) amb maleter per saquejar: peces hero
	# RB_CarSedan / RB_CarWreck. Retorna el node del cotxe perquè la brossa
	# de la plaça hi pugui penjar el contenidor MALETER. La base s'inclina
	# segons el pendent del terreny (el cotxe del vial del turó de l'hospital
	# abans quedava flotant de la part de baix).
	var car := Node3D.new()
	car.transform = Transform3D(_ground_basis(pos.x, pos.z, yaw), pos)
	parent.add_child(car)
	_hero("car_wreck" if wrecked else "car", Vector3.ZERO, 0.0, 1.0, false, car)
	var body := StaticBody3D.new()
	body.name = "ColisioCotxe"
	body.position = Vector3(0.0, 0.78, 0.0)
	car.add_child(body)
	_add_collision(body, Vector3(1.85, 1.25, 4.2))
	return car


func _build_dumpster(pos: Vector3, parent: Node3D) -> void:
	# Contenidor industrial d'acer pintat (peça hero RB_Dumpster).
	_hero("dumpster", pos, 0.0, 1.0, false, parent)
	_collision_box(Vector3(2.05, 1.35, 1.45), pos + Vector3(0.0, 0.68, 0.0), parent)


func _build_bus_stop(pos: Vector3, parent: Node3D) -> void:
	# Marquesina d'autobús racionalista amb banc integrat (RB_BusStop).
	_hero("bus_stop", pos, 0.0, 1.0, false, parent)
	_collision_box(Vector3(3.9, 1.95, 0.32), pos + Vector3(0.0, 1.15, 0.78), parent)


func _build_market_stall(pos: Vector3, yaw: float, parent: Node3D) -> void:
	# Parada de mercat amb estructura d'acer i lona (peça hero RB_MarketStall).
	_hero("market_stall", pos, rad_to_deg(yaw), 1.0, true, parent)


func _build_crate(pos: Vector3, parent: Node3D) -> void:
	# Caixa de subministraments de fusta i acer (peça hero RB_Crate).
	var yaw := float(int(absf(pos.x * 13.0 + pos.z * 7.0)) % 50) - 25.0
	_hero("crate", pos, yaw, 1.0, true, parent)
func _add_sign(text: String, pos: Vector3, yaw: float, size: int,
		color := Color(0.9, 0.84, 0.68)) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)
	var char_w := float(size) * 0.012 * 0.62
	var w := maxf(1.1, float(text.length()) * char_w + 0.4)
	var h := maxf(0.45, float(size) * 0.012 * 1.35 + 0.2)
	_mesh_box(Vector3(w, h, 0.06), Vector3(0, 0, 0.025), _mat("dark"), Vector3.ZERO, root)
	var b := 0.04
	# Els filets blancs queden dins el tauler, per davant seu i més estrets,
	# per no compartir cap pla lateral ni superior amb el fons fosc.
	_mesh_box(Vector3(w - 0.16, b, 0.03), Vector3(0, h * 0.5 - b * 0.5 - 0.012, 0.072), _mat("white"), Vector3.ZERO, root)
	_mesh_box(Vector3(w - 0.16, b, 0.03), Vector3(0, -h * 0.5 + b * 0.5 + 0.012, 0.072), _mat("white"), Vector3.ZERO, root)
	var style := SignLibrary.style_for_raso(text)
	if SignLibrary.make_face(root, text, Vector2(w, h), Vector3(0, 0, 0.095), style,
			{"name": "CaraRetol"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = size
	label.pixel_size = 0.012
	label.modulate = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.outline_size = 2
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.position = Vector3(0, 0, 0.095)
	root.add_child(label)


func _build_bounds() -> void:
	var bounds := Node3D.new()
	bounds.name = "Limits"
	add_child(bounds)
	_invisible_wall(Vector3(1.0, 40.0, 190.0), Vector3(-BOUND_HALF_X, 20.0, -5.0), bounds)
	_invisible_wall(Vector3(1.0, 40.0, 190.0), Vector3(BOUND_HALF_X, 20.0, -5.0), bounds)
	_invisible_wall(Vector3(170.0, 40.0, 1.0), Vector3(0.0, 20.0, BOUND_Z0), bounds)
	_invisible_wall(Vector3(170.0, 40.0, 1.0), Vector3(0.0, 20.0, BOUND_Z1), bounds)


func _invisible_wall(size: Vector3, pos: Vector3, parent: Node3D) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	parent.add_child(body)
	_add_collision(body, size)


# ============================================================================
#  Il·luminació addicional
# ============================================================================

func _build_lights() -> void:
	# Llums càlides dins dels porxos i a la plaça.
	for spec in [
		[Vector3(-6.0, 4.6, -69.0), Color(1.0, 0.6, 0.35), 3.0],
		[Vector3(19.0, 3.0, -30.5), Color(1.0, 0.72, 0.45), 2.4],
		[Vector3(-28.0, 3.0, -30.5), Color(1.0, 0.72, 0.45), 2.0],
		[Vector3(0.0, 5.0, -4.0), Color(1.0, 0.7, 0.42), 3.2],
		[Vector3(42.0, 4.4, 35.0), Color(1.0, 0.66, 0.4), 2.6],
	]:
		var light := OmniLight3D.new()
		light.position = spec[0]
		light.light_color = spec[1]
		light.light_energy = float(spec[2])
		light.omni_range = 12.0
		add_child(light)
		_register_night_light(light, float(spec[2]))
