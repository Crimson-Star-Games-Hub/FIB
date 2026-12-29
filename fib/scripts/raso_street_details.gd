class_name RasoStreetDetails
extends RefCounted
## **Vores, voreres i passos d'aigua** dels carrers d'El Raso.
##
## Completa l'asfalt de `raso_world.gd` amb una transició urbana de debò:
##   - Voreres elevades 12 cm per damunt de la calçada (cara superior a
##     `terreny + 0,18` enfront de l'asfalt a `terreny + 0,06`) i una **vora**
##     de pedra de 24 cm de gruix i 14 cm d'alçada (`terreny + 0,20`) a la
##     banda de la calçada, tant al Carrer Major sud com a l'enllaç oest.
##   - Un **pas d'aigua** transversal a cada extrem del Carrer Major sud
##     (Z 43,4 i Z 74,9): canal de formigó fosc amb dues vores de pedra i una
##     reixa de desaigüe d'acer a un costat (oest al nord, est al sud).
##
## Totes les peces tenen cares a cotes diferents (cap cara coplanar entre
## materials), de manera que `ZfightGuard` / `test_zfight_guard.gd` no hi
## troben cap conflicte de textures.

const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")
const ROAD_BUILDER := preload("res://scripts/raso_road_builder.gd")

# --- Vores i voreres ---------------------------------------------------------
const ROAD_HALF_WIDTH := 7.5
const CURB_WIDTH := 0.24
## Top = gruix + 0,02 (com `_road_follow`): 0,18 + 0,02 = terreny + 0,20.
const CURB_THICKNESS := 0.18
const CURB_TOP_OFFSET := 0.20
const SIDEWALK_WIDTH := 2.46
## Top = 0,16 + 0,02 = terreny + 0,18, 12 cm per sobre de l'asfalt (0,06).
const SIDEWALK_THICKNESS := 0.16
const SIDEWALK_TOP_OFFSET := 0.18
const ROAD_BOX_OVERHANG := 0.2
const EDGE_SEGMENT_LENGTH := 2.0

# --- Enllaç oest (calçada de 8 m) -------------------------------------------
const WEST_LINK_HALF_WIDTH := 4.0
const WEST_LINK_CURB_WIDTH := 0.24
const WEST_LINK_SIDEWALK_WIDTH := 1.26
const WEST_LINK_CURB_TOP := 0.20
const WEST_LINK_SIDEWALK_TOP := 0.18
## 2 mm de junta perquè les cares finals tancades de les cintes no comparteixin
## pla amb el paviment veí (vorera del Carrer Major, Passeig del Sud o accés al
## pàrquing).
const PAVING_JOINT_CLEARANCE := 0.002
## Les voreres de l'enllaç arrenquen al sud del creuament amb l'accés al
## pàrquing (Z −58,5) per no trepitjar la calçada de la T.
const WEST_LINK_SIDEWALK_START_Z := -58.5 + PAVING_JOINT_CLEARANCE
## Al tram sud, la vorera i la vora del costat sud tanquen contra la cara oest
## de la vorera del Carrer Major (X −7,5 − 0,24 − 2,46 = −10,2) i les del costat
## nord contra la vora oest del Passeig del Sud (X −10,0). Així no queda cap
## buit entre paviments ni cap cinta oberta.
const WEST_LINK_SOUTH_END_X := -(ROAD_HALF_WIDTH + CURB_WIDTH + SIDEWALK_WIDTH) - PAVING_JOINT_CLEARANCE
const WEST_LINK_NORTH_END_X := -10.0 - PAVING_JOINT_CLEARANCE

# --- Passos d'aigua i reixes -------------------------------------------------
const GUTTER_NORTH_OFFSET := 0.9
const GUTTER_SOUTH_OFFSET := 1.1
const GUTTER_WIDTH := 0.44
const GUTTER_LENGTH := 14.6
const GUTTER_BORDER_WIDTH := 0.07
const GUTTER_BORDER_LENGTH := 14.7
## Cotes relatives al terreny (l'asfalt és a terreny + 0,06).
const GUTTER_CHANNEL_TOP := 0.063
const GUTTER_CHANNEL_BOTTOM := 0.055
const GUTTER_BORDER_TOP := 0.068
const GUTTER_BORDER_BOTTOM := 0.058
const GRATE_FRAME_WIDTH := 0.94
const GRATE_FRAME_DEPTH := 0.34
const GRATE_HOLE_WIDTH := 0.80
const GRATE_HOLE_DEPTH := 0.26
const GRATE_FRAME_TOP := 0.072
const GRATE_FRAME_BOTTOM := 0.060
const GRATE_HOLE_TOP := 0.066
const GRATE_HOLE_BOTTOM := 0.058
const GRATE_BAR_TOP := 0.070
const GRATE_BAR_BOTTOM := 0.064
const GRATE_BAR_WIDTH := 0.045
const GRATE_BAR_DEPTH := 0.20
const GRATE_BAR_XS: Array = [-0.28, -0.14, 0.0, 0.14, 0.28]
## Les reixes es col·loquen a prop de la vorera, alternant de banda: la del
## nord a l'est (on hi ha vorera fins a Z 68) i la del sud a l'oest (on la
## vorera arriba fins a Z 76; a l'est hi ha la boca de la branca de fàbriques).
const GRATE_NORTH_X := 5.7
const GRATE_SOUTH_X := -5.7

var _w


func _init(world) -> void:
	_w = world


func build(roads: Node3D, params: Dictionary) -> void:
	var main_start := float(params.get("main_start_z", 42.5))
	var main_end := float(params.get("main_end_z", 76.0))
	var link_z1 := float(params.get("link_open_z1", 50.5))
	var factory_z0 := float(params.get("factory_open_z0", 68.0))
	var west_path: Array[Vector2] = []
	var raw_path = params.get("west_path", [])
	if raw_path is Array:
		for p in raw_path:
			west_path.append(p as Vector2)
	_build_main_edges(roads, main_start, main_end, link_z1, factory_z0)
	if not west_path.is_empty():
		_build_west_link_edges(roads, west_path)
	_build_drainage(roads, main_start, main_end)


# ============================================================================
#  Carrer Major sud: voreres i vores
# ============================================================================

func _build_main_edges(roads: Node3D, start_z: float, end_z: float,
		link_open_z1: float, factory_open_z0: float) -> void:
	var root := Node3D.new()
	root.name = "VoresPrincipal"
	roads.add_child(root)
	var curb_mat: Material = _w._mat("brut_concrete_light")
	var walk_mat: Material = RasoPilotZone.paving(&"panot")
	# Costat est: de l'inici de l'asfalt (Z 42,5) fins a la boca de la branca
	# de les fàbriques (Z 68).
	_add_edge_run(root, +1.0, start_z, factory_open_z0, curb_mat, walk_mat)
	# Costat oest: després de la boca de l'enllaç oest (Z 50,5) fins al final.
	_add_edge_run(root, -1.0, link_open_z1, end_z, curb_mat, walk_mat)


func _add_edge_run(parent: Node3D, side: float, z0: float, z1: float,
		curb_mat: Material, walk_mat: Material) -> void:
	if z1 - z0 < 0.6:
		return
	var from_z := z0 + ROAD_BOX_OVERHANG
	var to_z := z1 - ROAD_BOX_OVERHANG
	var segments := maxi(2, int(ceil((z1 - z0) / EDGE_SEGMENT_LENGTH)))
	var curb_x := side * (ROAD_HALF_WIDTH + CURB_WIDTH * 0.5)
	_w._road_follow(parent, Vector3(curb_x, 0.0, from_z), Vector3(curb_x, 0.0, to_z),
		CURB_WIDTH, CURB_THICKNESS, curb_mat, segments)
	var walk_x := side * (ROAD_HALF_WIDTH + CURB_WIDTH + SIDEWALK_WIDTH * 0.5)
	_w._road_follow(parent, Vector3(walk_x, 0.0, from_z), Vector3(walk_x, 0.0, to_z),
		SIDEWALK_WIDTH, SIDEWALK_THICKNESS, walk_mat, segments)


# ============================================================================
#  Enllaç oest: vores i voreres en cintes paral·leles al recorregut
# ============================================================================

func _build_west_link_edges(roads: Node3D, west_path: Array[Vector2]) -> void:
	var pts := _path_from_z(west_path, WEST_LINK_SIDEWALK_START_Z)
	if pts.size() < 2:
		return
	# Cada costat es retalla a la seva cota de trobada: sud (−) contra la vorera
	# del Carrer Major i nord (+) contra el Passeig del Sud, amb els extrems
	# tancats perquè no quedin buits ni cares coplanars amb el revolt.
	var pts_south := _clip_path_before_x(pts, WEST_LINK_SOUTH_END_X)
	var pts_north := _clip_path_before_x(pts, WEST_LINK_NORTH_END_X)
	if pts_south.size() < 2 or pts_north.size() < 2:
		return
	var curb_mat: Material = _no_cull(_w._mat("brut_concrete_light"))
	var walk_mat: Material = RasoPilotZone.paving(&"panot")
	var half := WEST_LINK_HALF_WIDTH
	var cw := WEST_LINK_CURB_WIDTH
	var sw := WEST_LINK_SIDEWALK_WIDTH
	# Costat oest/negatiu: vora de 4,0 a 4,24 m i vorera de 4,24 a 5,5 m.
	ROAD_BUILDER.build_ribbon(roads, "VoraOestEnllac", pts_south,
		-(half + cw), -half, WEST_LINK_CURB_TOP, curb_mat, true)
	ROAD_BUILDER.build_ribbon(roads, "VoreraOestEnllac", pts_south,
		-(half + cw + sw), -(half + cw), WEST_LINK_SIDEWALK_TOP, walk_mat, true)
	# Costat est/positiu.
	ROAD_BUILDER.build_ribbon(roads, "VoraEstEnllac", pts_north,
		half, half + cw, WEST_LINK_CURB_TOP, curb_mat, true)
	ROAD_BUILDER.build_ribbon(roads, "VoreraEstEnllac", pts_north,
		half + cw, half + cw + sw, WEST_LINK_SIDEWALK_TOP, walk_mat, true)


## Les cintes de `build_ribbon` poden tenir la cara superior del cantó positiu
## orientada cap avall; per això les voreres i vores de l'enllaç fan servir
## còpies del material amb `cull_mode` desactivat (com l'asfalt i la grava).
func _no_cull(mat: Material) -> Material:
	var dup := mat.duplicate() as StandardMaterial3D
	if dup != null:
		dup.cull_mode = BaseMaterial3D.CULL_DISABLED
		return dup
	return mat


func _path_from_z(pts: Array[Vector2], min_z: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in range(pts.size()):
		var p := pts[i]
		if p.y < min_z:
			if i + 1 < pts.size():
				var nxt := pts[i + 1]
				if nxt.y >= min_z and nxt.y > p.y:
					out.append(p.lerp(nxt, (min_z - p.y) / (nxt.y - p.y)))
			continue
		out.append(p)
	return out


## Retalla el tram final d'un camí on X supera `max_x` (interpolant el punt
## de tall), perquè les vores de l'enllaç no envaeixin la vorera del Carrer
## Major al revolt.
func _clip_path_before_x(pts: Array[Vector2], max_x: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for i in range(pts.size()):
		var p := pts[i]
		if p.x <= max_x:
			out.append(p)
			continue
		if i > 0:
			var prev := pts[i - 1]
			if prev.x <= max_x and p.x > prev.x:
				var t := (max_x - prev.x) / (p.x - prev.x)
				out.append(prev.lerp(p, t))
		break
	return out


# ============================================================================
#  Passos d'aigua i reixes de desaigüe
# ============================================================================

func _build_drainage(roads: Node3D, main_start_z: float, main_end_z: float) -> void:
	var root := Node3D.new()
	root.name = "PassosDAigua"
	roads.add_child(root)
	_build_drain(root, "PasAiguaNord", main_start_z + GUTTER_NORTH_OFFSET, GRATE_NORTH_X)
	_build_drain(root, "PasAiguaSud", main_end_z - GUTTER_SOUTH_OFFSET, GRATE_SOUTH_X)


func _build_drain(parent: Node3D, drain_name: String, z: float, grate_x: float) -> void:
	var drain := Node3D.new()
	drain.name = drain_name
	parent.add_child(drain)
	var gy := TERRAIN_SCRIPT.height(0.0, z)
	var concrete_dark: Material = _w._mat("brut_concrete_dark")
	var curb_mat: Material = _w._mat("brut_concrete_light")
	var steel: Material = _w._mat("brut_steel")
	var hole_mat: Material = _w._mat("dark")

	# Canal transversal de formigó fosc, amb dues vores de pedra paral·leles.
	_add_box(drain, "Canal", Vector3(GUTTER_LENGTH,
		GUTTER_CHANNEL_TOP - GUTTER_CHANNEL_BOTTOM, GUTTER_WIDTH),
		Vector3(0.0, gy + (GUTTER_CHANNEL_TOP + GUTTER_CHANNEL_BOTTOM) * 0.5, z),
		concrete_dark)
	var border_z := GUTTER_WIDTH * 0.5 + GUTTER_BORDER_WIDTH * 0.5 - 0.02
	for side in [-1.0, 1.0]:
		_add_box(drain, "VoraCanal", Vector3(GUTTER_BORDER_LENGTH,
			GUTTER_BORDER_TOP - GUTTER_BORDER_BOTTOM, GUTTER_BORDER_WIDTH),
			Vector3(0.0, gy + (GUTTER_BORDER_TOP + GUTTER_BORDER_BOTTOM) * 0.5,
				z + float(side) * border_z), curb_mat)

	# Reixa: marc de pedra/acer al voltant d'un forat fosc amb barrots d'acer.
	var frame_thick := GRATE_FRAME_TOP - GRATE_FRAME_BOTTOM
	var frame_y := gy + (GRATE_FRAME_TOP + GRATE_FRAME_BOTTOM) * 0.5
	var side_w := (GRATE_FRAME_WIDTH - GRATE_HOLE_WIDTH) * 0.5
	var side_x := GRATE_HOLE_WIDTH * 0.5 + side_w * 0.5
	for side in [-1.0, 1.0]:
		_add_box(drain, "MarcReixa", Vector3(side_w, frame_thick, GRATE_FRAME_DEPTH),
			Vector3(grate_x + float(side) * side_x, frame_y, z), curb_mat)
	var end_d := (GRATE_FRAME_DEPTH - GRATE_HOLE_DEPTH) * 0.5
	var end_z := GRATE_HOLE_DEPTH * 0.5 + end_d * 0.5
	for side in [-1.0, 1.0]:
		_add_box(drain, "MarcReixa", Vector3(GRATE_HOLE_WIDTH, frame_thick, end_d),
			Vector3(grate_x, frame_y, z + float(side) * end_z), curb_mat)
	# El forat és 1 cm més ample que el marc perquè la seva cara lateral quedi
	# amagada dins del marc (cap cara coplanar).
	var hole_margin := 0.01
	_add_box(drain, "ForatReixa", Vector3(GRATE_HOLE_WIDTH + hole_margin * 2.0,
		GRATE_HOLE_TOP - GRATE_HOLE_BOTTOM, GRATE_HOLE_DEPTH + hole_margin * 2.0),
		Vector3(grate_x, gy + (GRATE_HOLE_TOP + GRATE_HOLE_BOTTOM) * 0.5, z),
		hole_mat)
	var bar_y := gy + (GRATE_BAR_TOP + GRATE_BAR_BOTTOM) * 0.5
	var bar_thick := GRATE_BAR_TOP - GRATE_BAR_BOTTOM
	for i in range(GRATE_BAR_XS.size()):
		var bx := float(GRATE_BAR_XS[i])
		_add_box(drain, "BarrotReixa%d" % i, Vector3(GRATE_BAR_WIDTH, bar_thick, GRATE_BAR_DEPTH),
			Vector3(grate_x + bx, bar_y, z), steel)


func _add_box(parent: Node3D, mesh_name: String, size: Vector3, pos: Vector3,
		mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = mesh_name
	mi.mesh = MeshFactory.box(size)
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi
