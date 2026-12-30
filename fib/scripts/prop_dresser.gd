class_name PropDresser
extends Node3D
## Vesteix la mansió i el seu entorn amb els assets hero Art Deco d'Iberia
## generats a Blender (`assets/models/mansion_hero/`). Substitueix tots els
## packs PSX/retro que abans decoraven `scenes/main.tscn`: cada peça surt de
## `MansionAssets` amb materials PBR propis, escala real i origen correcte.
##
## Hereta les utilitats de suport (`_spawn`, `_subtree_aabb`, etc.) que encara
## fa servir `PackPropDresser` a les altres zones del joc.

const MansionAssetsScript := preload("res://scripts/mansion_assets.gd")
const MeshFactoryScript := preload("res://scripts/mesh_factory.gd")
const PbrMaterialLibraryScript := preload("res://scripts/pbr_material_library.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const F1 := 7.0

## El terra exterior NO pot tenir la cara superior a Y=0: el sòl de la mansió ja
## és a Y=0 i les dues cares coincidents feien z-fighting (taques fosques que
## trencaven el marbre). El deixem 6 cm per sota i la plaça queda a Y=0.
const EXTERIOR_GROUND_TOP := -0.06
const EXTERIOR_GROUND_THICKNESS := 0.4
const FORECOURT_TOP := 0.0
const FORECOURT_THICKNESS := 0.06


func _ready() -> void:
	_build_exterior_ground()
	_refresh_support_cache()
	_build_interior()
	_build_exterior_forecourt()
	# Els props hero són malles importades amb diverses superfícies i estats
	# propis; la política d'ombres evita que el decorat petit pagui ombres.
	StaticBatcherScript.apply_shadow_policy(self)
	WoodGrain.apply_to_loose(self)


# ============================================================================
#  Utilitats compartides amb PackPropDresser
# ============================================================================

var _support_boxes: Array[AABB] = []
const SUPPORT_EXCLUDE_NAMES: Array[String] = [
	"Player", "HUD", "PostProcess", "NPCs", "NPCSpawner", "GossosMutants",
	"MutantDogSpawner", "Sentinelles", "WeaponViewmodel",
]
const SUPPORT_TOLERANCE := 0.08
const SUPPORT_MAX_DROP := 3.0


## Carrega `path`, l'instancia, n'escala uniformement, gira i el recolza.
## El fan servir les zones que encara utilitzen `PackPropDresser`.
func _spawn(path: String, pos: Vector3, scale := 1.0, yaw_deg := 0.0, ground := true) -> Node3D:
	var res: Resource = load(path)
	if res == null:
		return null
	var node3d: Node3D
	if res is PackedScene:
		node3d = (res as PackedScene).instantiate()
		if node3d == null:
			return null
	elif res is Mesh:
		var mi := MeshInstance3D.new()
		mi.mesh = res as Mesh
		node3d = mi
	else:
		return null

	var authored := _subtree_aabb(node3d)
	_apply_double_sided(node3d)
	add_child(node3d)
	node3d.scale = Vector3.ONE * scale
	node3d.rotation_degrees.y = yaw_deg
	if ground and authored.size.length_squared() > 0.0001:
		node3d.position = Vector3(pos.x, pos.y - authored.position.y * scale, pos.z)
	else:
		node3d.position = pos
	if ground and path.to_lower().contains("carpet") and authored.size.length_squared() > 0.0001:
		_support_boxes.append(node3d.global_transform * authored)
		return node3d
	if ground:
		_snap_node_to_support(node3d, authored)
	if authored.size.length_squared() > 0.0001:
		PropCollision.add_for_prop(node3d, authored, path)
	return node3d


func _refresh_support_cache() -> void:
	_support_boxes.clear()
	var scene := get_tree().current_scene
	var from: Node = scene if scene != null else get_parent()
	if from == null:
		return
	_collect_support_boxes(from, _support_boxes)


func _collect_support_boxes(node: Node, out: Array[AABB]) -> void:
	if String(node.name) in SUPPORT_EXCLUDE_NAMES:
		return
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null and mi.is_visible_in_tree():
			out.append(mi.global_transform * mi.get_aabb())
	for child in node.get_children():
		_collect_support_boxes(child, out)


## Recolza un node sobre la superfície més alta que hi hagi sota el footprint.
func _snap_node_to_support(node: Node3D, authored: AABB) -> AABB:
	var world_aabb: AABB = node.global_transform * authored
	var support := _find_support_top(world_aabb)
	if is_nan(support):
		node.position.y -= world_aabb.position.y
	else:
		node.position.y += support - world_aabb.position.y
	var final_aabb: AABB = node.global_transform * authored
	_support_boxes.append(final_aabb)
	return final_aabb


func _find_support_top(world_aabb: AABB) -> float:
	var best := NAN
	var footprint := Rect2(
		world_aabb.position.x, world_aabb.position.z,
		maxf(world_aabb.size.x, 0.02), maxf(world_aabb.size.z, 0.02)
	)
	for b in _support_boxes:
		if b.size.y < 0.001:
			continue
		var bx := Rect2(b.position.x, b.position.z, b.size.x, b.size.z)
		if not footprint.intersects(bx.grow(0.04)):
			continue
		var top := b.end.y
		if top > world_aabb.position.y + SUPPORT_TOLERANCE:
			continue
		if top < world_aabb.position.y - SUPPORT_MAX_DROP:
			continue
		if is_nan(best) or top > best:
			best = top
	return best


func _subtree_aabb(root: Node) -> AABB:
	var boxes: Array[AABB] = []
	_collect_aabbs(root, Transform3D(), boxes)
	if boxes.is_empty():
		return AABB()
	var merged := boxes[0]
	for i in range(1, boxes.size()):
		merged = merged.merge(boxes[i])
	return merged


func _collect_aabbs(node: Node, xform: Transform3D, boxes: Array[AABB]) -> void:
	if node is Node3D:
		var local_xform := xform * (node as Node3D).transform
		if node is MeshInstance3D:
			var mi := node as MeshInstance3D
			if mi.mesh != null:
				boxes.append(_xform_aabb(mi.mesh.get_aabb(), local_xform))
		for c in node.get_children():
			_collect_aabbs(c, local_xform, boxes)


func _xform_aabb(aabb: AABB, xform: Transform3D) -> AABB:
	var out := AABB()
	for x in [aabb.position.x, aabb.end.x]:
		for y in [aabb.position.y, aabb.end.y]:
			for z in [aabb.position.z, aabb.end.z]:
				out = out.expand(xform * Vector3(x, y, z))
	return out


func _apply_double_sided(node: Node) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var mat := mi.mesh.surface_get_material(i)
				if mat is BaseMaterial3D:
					(mat as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	for c in node.get_children():
		_apply_double_sided(c)


# ============================================================================
#  Ajudants dels assets hero
# ============================================================================

func _hero(asset: String, pos: Vector3, yaw_deg := 0.0, scale_f := 1.0,
		collide := false) -> Node3D:
	return MansionAssetsScript.spawn(self, asset, pos, yaw_deg, scale_f, collide)


## Catifa a l'escala de la sala; el gruix no creix.
func _rug(pos: Vector3, yaw_deg: float, scale_f: float) -> void:
	var rug := _hero("rug", pos, yaw_deg)
	if rug != null:
		rug.scale = Vector3(scale_f, 0.7, scale_f)


func _lamp_glow(parent: Node3D, local_pos: Vector3, energy := 1.5, light_range := 9.0) -> void:
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.72, 0.38)
	o.light_energy = energy
	o.omni_range = light_range
	o.omni_attenuation = 1.2
	o.position = local_pos
	parent.add_child(o)


func _arch_mat(id: StringName, tint: Color) -> StandardMaterial3D:
	var m := PbrMaterialLibraryScript.make(id)
	m.albedo_color = tint
	return m


func _arch_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material,
		bevel := 0.03, collide := true) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactoryScript.beveled_box(size, bevel)
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	if collide:
		PropCollision.add_box(parent, size, pos)
	return mi


# ============================================================================
#  Terra exterior i aproximació
# ============================================================================

func _build_exterior_ground() -> void:
	var ground := Node3D.new()
	ground.name = "TerraExterior"
	add_child(ground)
	var asphalt := _arch_mat(&"stone", Color(0.19, 0.18, 0.17))
	var slab := MeshInstance3D.new()
	slab.mesh = MeshFactoryScript.box(Vector3(260.0, EXTERIOR_GROUND_THICKNESS, 260.0))
	slab.material_override = asphalt
	slab.position = Vector3(0.0, EXTERIOR_GROUND_TOP - EXTERIOR_GROUND_THICKNESS * 0.5, 0.0)
	ground.add_child(slab)
	# Col·lisió del terra a Y=0 (alçada del sòl interior i de la plaça), encara
	# que la malla visual quedi sota per evitar el z-fighting.
	PropCollision.add_box(ground, Vector3(260.0, EXTERIOR_GROUND_THICKNESS, 260.0), Vector3(0.0, -0.2, 0.0))

	# Plaça d'accés de la mansió: llambordins foscos amb faixes de llautó.
	var paving := _arch_mat(&"stone", Color(0.30, 0.28, 0.25))
	var brass := _arch_mat(&"gold", Color(0.55, 0.40, 0.19))
	_arch_box(ground, Vector3(26.0, FORECOURT_THICKNESS, 27.5),
		Vector3(0.0, FORECOURT_TOP - FORECOURT_THICKNESS * 0.5, 42.25), paving, 0.012, false)
	for x in [-9.0, 0.0, 9.0]:
		_arch_box(ground, Vector3(0.12, 0.008, 26.0), Vector3(x, 0.0, 42.5), brass, 0.003, false)
	for z in [31.0, 37.0, 43.0, 49.0, 54.5]:
		_arch_box(ground, Vector3(25.0, 0.008, 0.12), Vector3(0.0, 0.0, z), brass, 0.003, false)

func _build_exterior_forecourt() -> void:
	var root := Node3D.new()
	root.name = "ExteriorArtDeco"
	add_child(root)
	var stone := _arch_mat(&"stone", Color(0.55, 0.51, 0.45))
	var stone_dark := _arch_mat(&"stone", Color(0.26, 0.24, 0.22))
	var brass := _arch_mat(&"gold", Color(0.78, 0.57, 0.26))

	# Tanques baixes de pedra amb remats de llautó a banda i banda del portal.
	for sx in [-1.0, 1.0]:
		var cx: float = sx * 28.3
		_arch_box(root, Vector3(36.0, 1.35, 0.55), Vector3(cx, 0.675, 55.0), stone, 0.04)
		_arch_box(root, Vector3(36.4, 0.12, 0.72), Vector3(cx, 1.41, 55.0), brass, 0.025)
		for i in range(5):
			var px: float = sx * (12.5 + float(i) * 7.6)
			_arch_box(root, Vector3(0.95, 1.75, 0.95), Vector3(px, 0.875, 55.0), stone_dark, 0.03)
			_arch_box(root, Vector3(1.05, 0.10, 1.05), Vector3(px, 1.80, 55.0), brass, 0.02)

	# Portal principal: dues pilones Art Deco amb llanterna.
	for sx in [-1.0, 1.0]:
		_hero("gate_pillar", Vector3(sx * 9.6, 0.0, 55.0), 0.0, 1.0, true)

	# Fanals de carrer Art Deco (la llum real acompanya la llanterna).
	for p in [Vector3(-11.5, 0.0, 35.5), Vector3(11.5, 0.0, 35.5),
			Vector3(-11.5, 0.0, 46.5), Vector3(11.5, 0.0, 46.5)]:
		var lamp := _hero("streetlamp", p, 0.0, 1.0, true)
		if lamp != null:
			_lamp_glow(lamp, Vector3(0.0, 3.72, 0.0), 2.2, 13.0)

	# Testos de palmera geomètrica flanquejant l'entrada i el portal.
	for p in [Vector3(-8.4, 0.0, 31.0), Vector3(8.4, 0.0, 31.0),
			Vector3(-6.4, 0.0, 50.5), Vector3(6.4, 0.0, 50.5)]:
		_hero("planter", p, 0.0, 1.0, true)


# ============================================================================
#  Interior de la mansió: col·locació dels props hero
# ============================================================================

func _build_interior() -> void:
	_build_vestibule_props()
	_build_banquet_props()
	_build_ballroom_props()
	_build_kitchen_props()
	_build_pantry_props()
	_build_office_props()
	_build_guest_rooms_props()
	MansionLounges.build(self)


func _lamp_on(parent_pos: Vector3, power := 1.4, light_range := 8.5) -> void:
	var o := OmniLight3D.new()
	o.light_color = Color(1.0, 0.72, 0.38)
	o.light_energy = power
	o.omni_range = light_range
	o.omni_attenuation = 1.3
	o.position = parent_pos
	add_child(o)


## Vestíbul i rebedor: sala d'espera Art Deco al voltant del monument.
func _build_vestibule_props() -> void:
	_rug(Vector3(0.0, 0.0, 18.0), 0.0, 1.15)
	_hero("sofa", Vector3(-8.4, 0.0, 19.7), 180.0, 1.0, true)
	_hero("sofa", Vector3(8.4, 0.0, 19.7), 180.0, 1.0, true)
	_hero("armchair", Vector3(-11.8, 0.0, 15.4), 90.0, 1.0, true)
	_hero("armchair", Vector3(11.8, 0.0, 15.4), -90.0, 1.0, true)
	_hero("coffee_table", Vector3(0.0, 0.0, 18.0), 0.0, 1.0, true)
	_hero("books", Vector3(-0.12, 0.41, 18.05), 18.0)
	_hero("candelabra", Vector3(0.38, 0.41, 17.92), 0.0, 0.75)
	# Consoles flanquejant el pas central, amb llum i llibres.
	for sx in [-1.0, 1.0]:
		var c := _hero("console", Vector3(sx * 13.1, 0.0, 9.5), 90.0 * sx, 1.0, true)
		if c != null:
			_hero("books", Vector3(sx * 13.05, 0.83, 9.15), 12.0 * sx)
			var lamp_parent := _hero("table_lamp", Vector3(sx * 13.05, 0.83, 10.05), 0.0, 1.0)
			if lamp_parent != null:
				_lamp_on(Vector3(sx * 13.05, 1.45, 10.05), 1.4, 9.0)
	# Testos grans als racons del rebedor.
	_hero("planter", Vector3(-12.3, 0.0, 26.0), 35.0, 1.0, true)
	_hero("planter", Vector3(12.3, 0.0, 26.0), -35.0, 1.0, true)


## Sala de banquets: vitrines i consola a les parets (taules i cadires les
## col·loca `art_deco_builder.gd` perquè formen part del conjunt de la sala).
func _build_banquet_props() -> void:
	_rug(Vector3(-21.0, 0.0, 4.0), 90.0, 2.9)
	_rug(Vector3(-21.0, 0.0, 17.0), 90.0, 2.9)
	_hero("display", Vector3(-32.3, 0.0, 26.9), 180.0, 1.0, true)
	_hero("display", Vector3(-30.2, 0.0, 26.9), 180.0, 1.0, true)
	_hero("console", Vector3(-33.15, 0.0, 0.0), 90.0, 1.0, true)
	_hero("console", Vector3(-33.15, 0.0, 24.0), 90.0, 1.0, true)
	_hero("books", Vector3(-33.08, 0.83, -0.4), 15.0)
	_hero("planter", Vector3(-32.5, 0.0, 8.0), 25.0, 1.0, true)


## Sala de ball: zona de sofàs al centre, vitrines i consola al perímetre.
func _build_ballroom_props() -> void:
	_rug(Vector3(24.0, 0.0, 9.2), 0.0, 2.4)
	_hero("sofa", Vector3(19.4, 0.0, 9.2), 90.0, 1.0, true)
	_hero("sofa", Vector3(28.6, 0.0, 9.2), -90.0, 1.0, true)
	_hero("armchair", Vector3(24.0, 0.0, 3.4), 0.0, 1.0, true)
	_hero("armchair", Vector3(24.0, 0.0, 15.4), 180.0, 1.0, true)
	_hero("coffee_table", Vector3(24.0, 0.0, 9.2), 90.0, 1.0, true)
	_hero("books", Vector3(24.1, 0.41, 9.35), -20.0)
	_hero("display", Vector3(15.6, 0.0, 26.9), 180.0, 1.0, true)
	_hero("display", Vector3(18.2, 0.0, 26.9), 180.0, 1.0, true)
	_hero("console", Vector3(33.15, 0.0, 4.0), -90.0, 1.0, true)
	_hero("console", Vector3(33.15, 0.0, 20.0), -90.0, 1.0, true)
	_hero("table_lamp", Vector3(33.08, 0.83, 20.0), 0.0, 1.0)
	_lamp_on(Vector3(33.0, 1.45, 20.0), 1.5, 9.0)
	_hero("planter", Vector3(32.5, 0.0, 24.6), -25.0, 1.0, true)
	_hero("planter", Vector3(16.0, 0.0, 23.6), 25.0, 1.0, true)


## Cuina de serveis: bancades modulars, pica, cuina econòmica i nevera.
func _build_kitchen_props() -> void:
	# Dues fileres de bancades de 22 m (11 mòduls de 2 m) com abans.
	for i in range(11):
		var x := -28.0 + float(i) * 2.0
		if absf(x + 18.0) < 0.01:
			_hero("sink", Vector3(x, 0.0, -26.0), 0.0, 1.0, true)
		else:
			_hero("counter", Vector3(x, 0.0, -26.0), 0.0, 1.0, true)
		_hero("counter", Vector3(x, 0.0, -20.0), 180.0, 1.0, true)
	# Línia de cuina econòmica (abans el bloc de pedra de 6 m).
	_hero("counter", Vector3(-8.15, 0.0, -28.0), 0.0, 1.0, true)
	_hero("range", Vector3(-6.30, 0.0, -28.0), 0.0, 1.0, true)
	_hero("range", Vector3(-4.72, 0.0, -28.0), 0.0, 1.0, true)
	_hero("fridge", Vector3(-26.0, 0.0, -31.85), 0.0, 1.0, true)
	_hero("pantry", Vector3(-17.0, 0.0, -32.15), 0.0, 1.0, true)
	_hero("pantry", Vector3(-20.0, 0.0, -32.15), 0.0, 1.0, true)
	_hero("pantry", Vector3(-23.0, 0.0, -32.15), 0.0, 1.0, true)
	# Petits detalls de cuina sobre la pedra (alçada de taulell = 1,0 m).
	_hero("books", Vector3(-12.3, 1.0, -26.0), 12.0)
	_hero("plate", Vector3(-20.5, 1.0, -20.0), 180.0)


## Rebost: prestatgeries Art Deco plenes de conserves i estris.
func _build_pantry_props() -> void:
	for i in range(5):
		var x := 8.6 + float(i) * 2.2
		_hero("pantry", Vector3(x, 0.0, -32.15), 0.0, 1.0, true)
	for z in [-29.2, -27.1, -17.0]:
		_hero("pantry", Vector3(33.15, 0.0, z), -90.0, 1.0, true)
	for z in [-29.2, -27.1, -17.0]:
		_hero("pantry", Vector3(3.82, 0.0, z), 90.0, 1.0, true)
	_hero("console", Vector3(30.5, 0.0, -32.15), 0.0, 1.0, true)
	_hero("counter", Vector3(24.0, 0.0, -14.0), 0.0, 1.0, true)
	_hero("counter", Vector3(26.0, 0.0, -14.0), 0.0, 1.0, true)
	_hero("books", Vector3(24.3, 1.0, -14.0), 15.0)
	_hero("plate", Vector3(25.8, 1.0, -13.6), 0.0)


## Despatx privat VIP (planta primera).
func _build_office_props() -> void:
	_rug(Vector3(-24.0, F1, -24.5), 0.0, 1.6)
	_hero("desk", Vector3(-24.0, F1, -28.0), 0.0, 1.0, true)
	_hero("chair", Vector3(-24.0, F1, -25.9), 180.0, 1.0, true)
	_hero("table_lamp", Vector3(-25.05, F1 + 0.85, -28.2), 0.0, 1.0)
	_hero("books", Vector3(-23.1, F1 + 0.85, -27.65), -18.0)
	# La caixa forta la col·loca `art_deco_builder._build_safe()`; no s'ha de
	# duplicar aquí.
	_hero("display", Vector3(-18.0, F1, -32.1), 0.0, 1.0, true)
	_hero("console", Vector3(-33.15, F1, -23.0), 90.0, 1.0, true)
	_hero("table_lamp", Vector3(-33.08, F1 + 0.83, -23.0), 0.0, 1.0)
	_hero("planter", Vector3(-32.5, F1, -9.5), 30.0, 1.0, true)
	_hero("books", Vector3(-33.08, F1 + 0.83, -22.5), 80.0)


## Habitacions de convidats: tauletes de nit, llums, catifes i armaris.
## Els llits els posa `art_deco_builder.gd` amb el mateix asset `bed`.
func _build_guest_rooms_props() -> void:
	# Ala nord (habitacions a x 3..18 i 18..34).
	_hero("nightstand", Vector3(12.3, F1, -32.05), 0.0, 1.0, true)
	_hero("table_lamp", Vector3(12.3, F1 + 0.59, -32.02), 0.0, 1.0)
	_lamp_on(Vector3(12.3, F1 + 1.25, -31.8), 1.3, 8.0)
	_rug(Vector3(10.0, F1, -25.5), 0.0, 1.6)
	_hero("console", Vector3(16.15, F1, -24.0), -90.0, 1.0, true)
	_hero("books", Vector3(16.08, F1 + 0.83, -24.3), 22.0)
	_hero("armchair", Vector3(6.0, F1, -18.5), 135.0, 1.0, true)
	_hero("planter", Vector3(4.6, F1, -10.0), 20.0, 1.0, true)

	_hero("nightstand", Vector3(23.8, F1, -32.05), 0.0, 1.0, true)
	_hero("table_lamp", Vector3(23.8, F1 + 0.59, -32.02), 0.0, 1.0)
	_lamp_on(Vector3(23.8, F1 + 1.25, -31.8), 1.3, 8.0)
	_rug(Vector3(26.0, F1, -25.5), 0.0, 1.6)
	_hero("display", Vector3(33.15, F1, -26.0), -90.0, 1.0, true)
	_hero("armchair", Vector3(30.8, F1, -18.0), -90.0, 1.0, true)
	_hero("planter", Vector3(32.4, F1, -10.0), -20.0, 1.0, true)

	# Ala oest (habitacions Z -8..9 i 9..28).
	for z in [-2.0, 15.0]:
		_rug(Vector3(-25.0, F1, z), 90.0, 1.6)
	_hero("nightstand", Vector3(-32.6, F1, -0.55), 0.0, 1.0, true)
	_hero("table_lamp", Vector3(-32.6, F1 + 0.59, -0.58), 0.0, 1.0)
	_lamp_on(Vector3(-32.6, F1 + 1.25, -0.9), 1.3, 8.0)
	_hero("console", Vector3(-17.8, F1, -5.0), -90.0, 1.0, true)
	_hero("books", Vector3(-17.73, F1 + 0.83, -4.7), -15.0)
	_hero("planter", Vector3(-32.5, F1, 7.7), 15.0, 1.0, true)

	_hero("nightstand", Vector3(-32.6, F1, 16.45), 0.0, 1.0, true)
	_hero("table_lamp", Vector3(-32.6, F1 + 0.59, 16.42), 0.0, 1.0)
	_lamp_on(Vector3(-32.6, F1 + 1.25, 16.1), 1.3, 8.0)
	_hero("console", Vector3(-17.8, F1, 24.0), -90.0, 1.0, true)
	_hero("table_lamp", Vector3(-17.73, F1 + 0.83, 24.0), 0.0, 1.0)
	_hero("planter", Vector3(-32.5, F1, 26.8), 15.0, 1.0, true)

	# Ala est (mirall de l'ala oest).
	for z in [-2.0, 15.0]:
		_rug(Vector3(25.0, F1, z), 90.0, 1.6)
	_hero("nightstand", Vector3(32.6, F1, -0.55), 0.0, 1.0, true)
	_hero("table_lamp", Vector3(32.6, F1 + 0.59, -0.58), 0.0, 1.0)
	_lamp_on(Vector3(32.6, F1 + 1.25, -0.9), 1.3, 8.0)
	_hero("console", Vector3(17.8, F1, -5.0), 90.0, 1.0, true)
	_hero("books", Vector3(17.73, F1 + 0.83, -4.7), 15.0)
	_hero("planter", Vector3(32.5, F1, 7.7), -15.0, 1.0, true)

	_hero("nightstand", Vector3(32.6, F1, 13.55), 0.0, 1.0, true)
	_hero("table_lamp", Vector3(32.6, F1 + 0.59, 13.52), 0.0, 1.0)
	_lamp_on(Vector3(32.6, F1 + 1.25, 13.2), 1.3, 8.0)
	_hero("console", Vector3(17.8, F1, 24.0), 90.0, 1.0, true)
	_hero("table_lamp", Vector3(17.73, F1 + 0.83, 24.0), 0.0, 1.0)
	_hero("planter", Vector3(32.5, F1, 26.8), -15.0, 1.0, true)
