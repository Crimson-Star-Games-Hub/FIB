class_name RasoPromenade
extends RefCounted
## **Passeig peatonal** entre el pàrquing de l'Hospital General i la Plaça
## Major d'El Raso.
##
## Substitueix l'antic tram nord del Carrer Major (asfalt, voreres i marques
## viàries) per un paviment de llosanes de formigó que segueix el relleu de la
## rampa de l'hospital. També inclou l'ala oest fins a la carretera de
## l'Hospital (antic carrer transversal de l'església, que travessava cases i
## l'església), la cantonada est que enllaça amb el camí de grava de la
## platja i el Passeig del Sud, que baixa de la plaça fins al començament del
## Carrer Major asfaltat (Z 42,5). Així el centre del poble és tot de
## vianants i cap carretera no hi acaba en cul-de-sac. S'hi posen bolards i
## bancs perquè es llegeixi com a espai de vianants.
##
## Viu fora de `raso_world.gd` perquè aquell fitxer ja és molt gran. Reaprofita
## els constructors i materials del món (`_road_follow`, `_mat`, `_g`,
## `_build_bench`) i `RasoRoadBuilder.terrain_normal`.

const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")
const ROAD_BUILDER := preload("res://scripts/raso_road_builder.gd")

# --- Límits del passeig ------------------------------------------------------
## Vora sud del pàrquing de l'Hospital (on abans començava el Carrer Major).
const Z_NORTH := -56.0
## Vora nord de la Plaça Major.
const Z_SOUTH := -30.0
## Amplada de l'obertura del mur del pàrquing (±X).
const APRON_HALF := 11.0
## Carreró entre l'església (oest) i l'Ajuntament (est).
const MALL_X0 := -20.0
const MALL_X1 := 8.0
## Franja de davant de les façanes que enllaça amb la plaça.
const FORECOURT_X0 := -36.0
const FORECOURT_X1 := 34.0
## Passeig del Sud: continua la plaça (Z 22) fins al començament del Carrer
## Major asfaltat (Z 42,5), perquè cap carretera no acabi contra la plaça.
const BOULEVARD_X0 := -10.0
const BOULEVARD_X1 := 10.0
const BOULEVARD_Z0 := 22.0
const BOULEVARD_Z1 := 42.5

## Ala oest fins a la carretera de l'Hospital (X −66): ocupa l'espai de
## l'antic carrer transversal de l'església, entre la casa (-44, -24) i la
## casa aïllada de (-54, -44), sense envair cap edifici.
const WEST_WING_X0 := -66.06
const WEST_WING_X1 := -36.0
const WEST_WING_Z0 := -36.0
const WEST_WING_Z1 := -30.0

# --- Paviment ----------------------------------------------------------------
## Peces del paviment: [x0, x1, z0, z1]. Totes les vores cauen en nombres
## enters (X) o parells (Z) perquè la graella de llosanes (1 × 2 m) encaixi
## sense retalls. L'ala oest s'allarga 6 cm sota la vora de l'enllaç oest
## (X -66,06) perquè les seves cares laterals no coincideixin amb la vora.
const FOOTPRINT_RECTS: Array = [
	[-11.0, 11.0, -56.0, -52.0],
	[-20.0, 8.0, -52.0, -32.0],
	[-36.0, 34.0, -32.0, -30.0],
	[-66.06, -36.0, -36.0, -30.0],
	[30.0, 34.0, -36.5, -32.0],
	[-10.0, 10.0, 22.0, 42.5],
]
## Extrems de la graella de llosanes (comprenen totes les peces del paviment).
const PAVING_GRID_X0 := -66
const PAVING_GRID_X1 := 34
const PAVING_GRID_Z0 := -56
const PAVING_GRID_Z1 := 42

## Gruix de la llosa base (la cara superior queda a `terreny + gruix + 0,02`,
## com `_road_follow`). A 0,025 m la base queda a `terreny + 0,045`, 1,5 cm
## per sota de les llosanes (les juntes mostren el formigó fosc).
const BASE_THICKNESS := 0.025
## Cara superior de les llosanes: `terreny + 0,06`, enrasada amb l'asfalt del
## pàrquing de l'Hospital.
const TILE_TOP_OFFSET := 0.06
const TILE_THICKNESS := 0.045
const TILE_SIZE_X := 1.0
const TILE_SIZE_Z := 2.0
const TILE_GAP := 0.08
## Petit marge perquè les llosanes no toquin la vora de la llosa base.
const FOOTPRINT_EPS := 0.02
## Variació de altura de les llosanes interiors (m): les peces queden una mica
## desnivellades, com un empedrat vell, i el pas no és un pla perfecte.
const TILE_LIFT_STEP := 0.0009
const TILE_LIFT_RANGE := 5
const TILE_YAW_STEP_DEG := 0.35
const TILE_YAW_RANGE := 5

# --- Mobiliari ---------------------------------------------------------------
## Bolard en dos volums encastats: el cos de formigó i el casquet d'acer que
## el corona. El casquet tapa el cap del cos amb 2 cm de solapament perquè no
## comparteixin cap cara coplanar (abans tots dos acabaven al mateix pla i les
## textures de formigó i acer feien z-fighting en pinya).
const BOLLARD_RADIUS := 0.16
const BOLLARD_BODY_HEIGHT := 0.74
const BOLLARD_CAP_RADIUS := 0.18
const BOLLARD_CAP_HEIGHT := 0.16
const BOLLARD_CAP_OVERLAP := 0.02
## Els bolards s'enfonsen 1,5 cm perquè reposin sempre sobre la llosa base
## encara que a la cel·la els falti la llosana.
const BOLLARD_SINK := 0.015
## Bolards a l'obertura del pàrquing (X) i a les boques dels carrers
## transversals (X fix, Z). Deixen passos de més de 2 m entre ells.
const GATE_BOLLARD_XS: Array = [-9.0, -4.5, 0.0, 4.5, 9.0]
const GATE_BOLLARD_Z := -54.4
const EAST_BOLLARD_X := 33.2
const EAST_BOLLARD_ZS: Array = [-35.4, -33.3, -31.2]
## Bolards a l'extrem oest de l'ala del passeig, tocant a la carretera de
## l'Hospital, per separar el pas de vianants de la calçada.
const WEST_WING_BOLLARD_X := -65.2
const WEST_WING_BOLLARD_ZS: Array = [-34.6, -32.5, -30.7]
## Bolards a la boca sud del Passeig del Sud, on comença el Carrer Major
## asfaltat, perquè cap cotxe no entri a l'espai de vianants.
const BOULEVARD_BOLLARD_Z := 42.0
const BOULEVARD_BOLLARD_XS: Array = [-8.0, -4.0, 0.0, 4.0, 8.0]
## Bancs recolzats a les parets de l'església i de l'Ajuntament, mirant cap
## al centre del passeig.
const BENCHES: Array = [
	[Vector3(-17.6, 0.0, -40.0), PI * 0.5],
	[Vector3(6.0, 0.0, -44.0), -PI * 0.5],
]

var _w


func _init(world) -> void:
	_w = world


## Cert si el punt (x, z) és dins del paviment del passeig.
static func contains_point(x: float, z: float, margin := 0.0) -> bool:
	for r in FOOTPRINT_RECTS:
		var rect: Array = r as Array
		if x >= float(rect[0]) + margin and x <= float(rect[1]) - margin \
				and z >= float(rect[2]) + margin and z <= float(rect[3]) - margin:
			return true
	return false


## Cert si la cel·la sencera [x0..x1] × [z0..z1] és dins del paviment. Els
## vèrtexs de la cel·la poden coincidir amb la vora del paviment (la llosana
## ja queda una mica més endins); només es rebutgen les cel·les que en surten.
static func _cell_inside(x0: float, x1: float, z0: float, z1: float) -> bool:
	var m := -FOOTPRINT_EPS
	return contains_point(x0, z0, m) and contains_point(x1, z0, m) \
		and contains_point(x0, z1, m) and contains_point(x1, z1, m)


func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "PasseigPeatonal"
	parent.add_child(root)
	_build_base(root)
	_build_tiles(root)
	_build_bollards(root)
	_build_benches(root)


# ============================================================================
#  Llosa base i llosanes
# ============================================================================

func _build_base(root: Node3D) -> void:
	var mat: Material = _w._mat("brut_concrete_dark")
	for raw in FOOTPRINT_RECTS:
		var rect: Array = raw as Array
		var x0 := float(rect[0])
		var x1 := float(rect[1])
		var z0 := float(rect[2])
		var z1 := float(rect[3])
		var cx := (x0 + x1) * 0.5
		var width := x1 - x0
		var segments := maxi(2, int(ceil((z1 - z0) / 1.0)))
		_w._road_follow(root, Vector3(cx, 0.0, z0), Vector3(cx, 0.0, z1),
			width, BASE_THICKNESS, mat, segments)


## Cert si la cel·la queda a la vora del paviment (algun dels quatre costats
## dona fora del passeig). Aquestes peces formen la vora de pedra fosca.
static func _is_border_cell(x0: float, x1: float, z0: float, z1: float) -> bool:
	var cx := (x0 + x1) * 0.5
	var cz := (z0 + z1) * 0.5
	return not contains_point(x0 - 0.5, cz) or not contains_point(x1 + 0.5, cz) \
		or not contains_point(cx, z0 - 1.0) or not contains_point(cx, z1 + 1.0)


func _build_tiles(root: Node3D) -> void:
	var tiles := Node3D.new()
	tiles.name = "Llosanes"
	root.add_child(tiles)
	var light: Material = _w._mat("brut_concrete_light")
	var mid: Material = _w._mat("brut_concrete")
	var dark: Material = _w._mat("brut_concrete_dark")
	var edge: Material = _w._mat("paving_edge")
	var x_start := PAVING_GRID_X0
	var x_end := PAVING_GRID_X1
	var z_start := PAVING_GRID_Z0
	var z_end := PAVING_GRID_Z1
	var ix := 0
	for x0 in range(x_start, x_end):
		var iz := 0
		for z0 in range(z_start, z_end, 2):
			var x1 := float(x0) + TILE_SIZE_X
			var z1 := float(z0) + TILE_SIZE_Z
			if _cell_inside(float(x0), x1, float(z0), z1):
				var cx := float(x0) + TILE_SIZE_X * 0.5
				var cz := float(z0) + TILE_SIZE_Z * 0.5
				if float(z0) >= RasoPilotZone.BOULEVARD_Z0:
					# Zona pilot: lloses petites dibuixades pel shader, amb la vora
					# de llambordins i sense junta oberta entre peces.
					var border := _is_border_cell(float(x0), x1, float(z0), z1)
					_place_tile(tiles, cx, cz, 0.0, RasoPilotZone.paving(&"setts" if border else &"slabs"),
						0.0, RasoPilotZone.BORDER_GAP if border else 0.0)
				elif _is_border_cell(float(x0), x1, float(z0), z1):
					# Vora de pedra contínua, a nivell fix: emmarca el passeig.
					_place_tile(tiles, cx, cz, 0.0, edge, 0.0)
				else:
					var h := _tile_hash(ix, iz)
					# Paviment més orgànic que un tauler d'escacs: la majoria
					# de llosanes són mitjanes, amb peces clares i fosques
					# escampades, algun forat i lleugeres inclinacions i
					# desnivells que fan el pas menys pla.
					if h % 100 >= 5:
						var mat := mid
						var r := h % 100
						if r < 12:
							mat = dark
						elif r < 34:
							mat = light
						var yaw_i := int((h / 7) % (TILE_YAW_RANGE * 2 + 1)) - TILE_YAW_RANGE
						var yaw := deg_to_rad(float(yaw_i) * TILE_YAW_STEP_DEG)
						var lift_i := int((h / 97) % (TILE_LIFT_RANGE * 2 + 1)) - TILE_LIFT_RANGE
						var lift := float(lift_i) * TILE_LIFT_STEP
						_place_tile(tiles, cx, cz, yaw, mat, lift)
			iz += 1
		ix += 1


static func _tile_hash(ix: int, iz: int) -> int:
	return absi((ix * 73856093) ^ (iz * 19349663))


func _place_tile(parent: Node3D, cx: float, cz: float, yaw: float, mat: Material,
		lift := 0.0, gap := TILE_GAP) -> void:
	var up := ROAD_BUILDER.terrain_normal(cx, cz)
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	fwd = fwd - up * fwd.dot(up)
	if fwd.length_squared() < 0.0001:
		fwd = Vector3(0.0, 0.0, 1.0)
	fwd = fwd.normalized()
	var right := up.cross(fwd).normalized()
	fwd = right.cross(up).normalized()
	var top := Vector3(cx, TERRAIN_SCRIPT.height(cx, cz), cz) + up * (TILE_TOP_OFFSET + lift)
	var origin := top - up * (TILE_THICKNESS * 0.5)
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(Vector3(TILE_SIZE_X - gap, TILE_THICKNESS,
		TILE_SIZE_Z - gap))
	mi.material_override = mat
	mi.transform = Transform3D(Basis(right, up, fwd), origin)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


# ============================================================================
#  Mobiliari de vianants
# ============================================================================

func _build_bollards(root: Node3D) -> void:
	var bollards := Node3D.new()
	bollards.name = "Bolards"
	root.add_child(bollards)
	for x in GATE_BOLLARD_XS:
		_bollard(bollards, float(x), GATE_BOLLARD_Z)
	for z in EAST_BOLLARD_ZS:
		_bollard(bollards, EAST_BOLLARD_X, float(z))
	for z in WEST_WING_BOLLARD_ZS:
		_bollard(bollards, WEST_WING_BOLLARD_X, float(z))
	for x in BOULEVARD_BOLLARD_XS:
		_bollard(bollards, float(x), BOULEVARD_BOLLARD_Z)


func _bollard(parent: Node3D, x: float, z: float) -> void:
	var y := _support_y(x, z) - BOLLARD_SINK
	var concrete: Material = _w._mat("brut_concrete")
	var steel: Material = _w._mat("brut_steel")
	# Cos de formigó (de y a y + 0,74) i casquet d'acer (de y + 0,72 a y + 0,88):
	# el cos s'amaga 2 cm dins del casquet, de manera que les cares superiors
	# dels dos cilindres no coincideixen mai en el mateix pla.
	var body_y := y + BOLLARD_BODY_HEIGHT * 0.5
	_w._mesh_cylinder(BOLLARD_RADIUS, BOLLARD_BODY_HEIGHT, Vector3(x, body_y, z),
		concrete, Vector3.ZERO, parent)
	var cap_bottom := y + BOLLARD_BODY_HEIGHT - BOLLARD_CAP_OVERLAP
	var cap_y := cap_bottom + BOLLARD_CAP_HEIGHT * 0.5
	_w._mesh_cylinder(BOLLARD_CAP_RADIUS, BOLLARD_CAP_HEIGHT, Vector3(x, cap_y, z),
		steel, Vector3.ZERO, parent)


## Cota de la superfície trepitjable on es recolza el mobiliari: tot el
## mobiliari del passeig és damunt de les llosanes (terreny + 0,06).
func _support_y(x: float, z: float) -> float:
	var terrain := TERRAIN_SCRIPT.height(x, z)
	return terrain + TILE_TOP_OFFSET


func _build_benches(root: Node3D) -> void:
	if not _w.has_method("_build_bench"):
		return
	var benches := Node3D.new()
	benches.name = "Bancs"
	root.add_child(benches)
	for raw in BENCHES:
		var spec: Array = raw as Array
		var pos: Vector3 = spec[0]
		var y := _support_y(pos.x, pos.z)
		_w._build_bench(Vector3(pos.x, y, pos.z), float(spec[1]), benches)
