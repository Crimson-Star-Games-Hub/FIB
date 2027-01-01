@tool
extends McpTestSuite
## Tests dels models d'armes HERO de Blender (Fase E: tots els models vénen
## de `assets/models/hero_extra/`, sense PSX Mega Pack): registre únic,
## orientació canònica, caiguda als models procedurals i il·luminació del viewmodel.

const Lib := preload("res://scripts/weapon_model_library.gd")
const HeroLib := preload("res://scripts/hero_extra_assets.gd")
const ViewmodelScript := preload("res://scripts/weapon_viewmodel.gd")
const VIEWMODEL_PATH := "res://scripts/weapon_viewmodel.gd"
const PICKUP_PATH := "res://scripts/item_pickup.gd"
const HERO_SRC_PATH := "res://assets/models/hero_extra_source/build_weapons.py"


## Pressupost d'un prop principal del pla gràfic, amb marge per a l'arc.
const MIN_TRIS := 5000
const MAX_TRIS := 45000
## Peces que mouen `FirstPersonReload` i `WeaponMechanism`.
const MOVING_PARTS := [
	"Magazine", "Cylinder", "Slide", "Hammer", "Bolt", "Sleeve", "Handle", "Lever", "Pump", "Barrels",
]


func suite_name() -> String:
	return "weapon_models"


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


## Totes les armes registrades han d'existir a l'ItemDB i el fitxer ha
## d'estar importat.
func test_registered_models_match_item_db() -> void:
	var ids := Lib.model_ids()
	assert_gt(ids.size(), 0, "Hi ha d'haver almenys un model d'arma registrat")
	for id in ids:
		var def: ItemDef = ItemDB.by_id(id)
		assert_true(def != null, "El model '%s' ha de correspondre a un objecte real" % id)
		if def == null:
			continue
		assert_true(def.is_weapon(), "'%s' ha de ser una arma" % id)
		var path := Lib.model_path(id)
		assert_true(path.ends_with(".glb"), "El model de '%s' ha de ser un GLB del pack" % id)
		assert_true(ResourceLoader.exists(path), "Falta el model importat de '%s': %s" % [id, path])


## Fase E: tots els models d'armes són HERO de Blender. Fins i tot l'escopeta i
## l'arc, que antigament no tenien model del pack, en tenen; els constructors
## procedurals es conserven només com a xarxa de seguretat.
func test_weapons_without_pack_model_fall_back() -> void:
	assert_true(Lib.has_model(&"escopeta_rovell"), "L'escopeta ha de tenir model HERO")
	assert_true(Lib.has_model(&"arc_voltage"), "L'arc ha de tenir model HERO")
	assert_true(track(Lib.make(&"escopeta_rovell")) != null, "L'escopeta HERO ha de carregar")
	assert_true(track(Lib.make(&"arc_voltage")) != null, "L'arc HERO ha de carregar")
	assert_contains(_read_text("res://scripts/weapon_procedural_models.gd"), "_build_shotgun", "Cal mantenir l'escopeta procedural de reserva")
	assert_contains(_read_text("res://scripts/weapon_procedural_models.gd"), "_build_arc", "Cal mantenir l'arc procedural de reserva")


## Les armes de foc apunten endavant (-Z) i les cos a cos creixen amunt (+Y),
## amb l'empunyadura a l'origen perquè les postures existents funcionin.
func test_models_are_canonically_oriented() -> void:
	for id in Lib.model_ids():
		var node := Lib.make(id)
		assert_true(node != null, "S'ha de poder construir el model de '%s'" % id)
		if node == null:
			continue
		var aabb := _model_aabb(node)
		var def: ItemDef = ItemDB.by_id(id)
		assert_true(def != null, "'%s' ha de tenir definició" % id)
		if def != null and (Combat.is_melee(def) or HeroWeaponLibrary.is_melee(id)):
			assert_gt(aabb.size.y, maxf(aabb.size.x, aabb.size.z),
				"L'arma cos a cos o llançable '%s' ha de créixer cap amunt" % id)
			assert_true(absf(aabb.position.y) < 0.02,
				"L'empunyadura de '%s' ha de quedar a l'origen" % id)
		else:
			assert_gt(aabb.size.z, aabb.size.x,
				"L'arma de foc '%s' ha d'apuntar endavant" % id)
			assert_true(aabb.position.z < 0.0,
				"El canó de '%s' ha de sortir cap a -Z" % id)
		node.free()


## La pistola cassolana ha de fer servir un model del pack i una icona pròpia:
## abans era només un rectangle negre i compartia la icona de la pistola de plom.
func test_homemade_pistol_has_pack_model_and_icon() -> void:
	assert_true(Lib.has_model(&"pistola_casolana"), "La cassolana ha de tenir model del pack")
	var path := Lib.model_path(&"pistola_casolana")
	assert_true(path.ends_with(".glb"), "El model de la cassolana ha de ser un GLB")
	assert_ne(path, Lib.model_path(&"pistola_plom"), "La cassolana no pot ser el mateix model que la pistola de plom")

	var plom: ItemDef = ItemDB.pistola_plom()
	var casolana: ItemDef = ItemDB.pistola_casolana()
	assert_true(plom.icon != null and casolana.icon != null, "Les dues pistoles han de tenir icona")
	if plom.icon != null and casolana.icon != null:
		assert_ne(
			plom.icon.resource_path, casolana.icon.resource_path,
			"Cada pistola ha de tenir una icona diferent"
		)


## El pickup de la barra de ferro ha de fer servir el crowbar HERO de Blender
## (no el tub del PSX Mega Pack, que no s'assemblava a la barra de ferro real).
func test_iron_bar_pickup_uses_hero_crowbar_model() -> void:
	var text := _read_text(PICKUP_PATH)
	assert_contains(text, "HeroExtraAssetsScript", "El pickup ha de carregar els models HERO de Blender")
	assert_contains(text, "HeroExtraAssetsScript.make(\"iron_bar\")",
		"El pickup de la barra de ferro ha de fer servir el crowbar HERO")
	assert_contains(text, "_iron_bar_model", "El pickup ha de tenir un model propi per a la barra de ferro")
	assert_contains(text, "BarraFerroModel", "El model del pickup de la barra ha de tenir nom propi")
	assert_contains(text, "\"barra_ferro\":", "La branca de visual ha de reconèixer barra_ferro")
	assert_false(text.contains("_build_iron_bar"), "No ha de quedar cap constructor procedural de la barra")


## El crowbar HERO ha de ser una barra hexagonal amb cisell pla i urpa forcada,
## no una canonada amb brides i volant.
func test_iron_bar_hero_model_is_a_traditional_crowbar() -> void:
	var src := _read_text(HERO_SRC_PATH)
	assert_contains(src, "Osca en V de l'urpa", "El crowbar ha de tenir l'urpa forcada (dues pues)")
	assert_contains(src, "paint_crowbar", "El crowbar ha de portar pintura vermella desgastada")
	assert_contains(src, "Forat de treure claus al cisell", "El crowbar ha de tenir el cisell pla inferior")
	var model := HeroLib.make("iron_bar")
	assert_true(model != null, "El crowbar HERO ha de carregar-se")
	if model == null:
		return
	var aabb := _model_aabb(model)
	assert_gt(aabb.size.y, 0.70, "El crowbar ha de fer uns 0,8 m de llarg")
	assert_gt(aabb.size.x, 0.15, "El coll de cigne ha de doblegar-se cap a un costat")
	assert_true(aabb.size.z < 0.09, "El crowbar ha de ser pla i no una canonada gruixuda")
	model.free()


func _collect_meshes_list(node: Node) -> Array:
	var out: Array = []
	if node is MeshInstance3D:
		out.append(node)
	for child in node.get_children():
		out.append_array(_collect_meshes_list(child))
	return out


## La barra de ferro és una canonada llarga: la seva postura de repòs ha de
## quedar una mica més a la dreta que la comuna perquè no tapi el centre.
func test_iron_bar_viewmodel_sits_right_of_center() -> void:
	var text := _read_text(VIEWMODEL_PATH)
	assert_contains(text, "MELEE_REST_OVERRIDES", "La barra de ferro ha de tenir postura pròpia")
	var rest: Vector3 = ViewmodelScript.MELEE_REST_OVERRIDES.get(
		&"barra_ferro", ViewmodelScript.MELEE_REST_POS
	)
	assert_gt(
		rest.x, ViewmodelScript.MELEE_REST_POS.x + 0.05,
		"La barra de ferro s'ha de desplaçar una mica a la dreta"
	)
	assert_true(
		is_equal_approx(rest.y, ViewmodelScript.MELEE_REST_POS.y),
		"El desplaçament no ha de canviar l'alçada de la postura"
	)
	assert_true(
		is_equal_approx(rest.z, ViewmodelScript.MELEE_REST_POS.z),
		"El desplaçament no ha d'allunyar l'arma de la càmera"
	)

	# Cap punt del model no ha de creuar la meitat esquerra de la vista.
	var root := Node3D.new()
	root.position = rest
	root.rotation = ViewmodelScript.MELEE_REST_ROT
	root.scale = Vector3.ONE * ViewmodelScript.MELEE_SCALE
	var model := Lib.make(&"barra_ferro")
	assert_true(model != null, "La barra de ferro ha de tenir model del pack")
	if model == null:
		root.free()
		return
	root.add_child(model)
	var aabb := _model_aabb(root)
	assert_gt(
		aabb.position.x, 0.10,
		"La barra de ferro no ha de creuar el centre de la vista"
	)
	root.free()


## El viewmodel ha de tenir una llum de farciment que només toqui la seva capa,
## perquè les textures fosques del pack no desapareguin a les zones fosques.
func test_viewmodel_has_layer_fill_light() -> void:
	var text := _read_text(VIEWMODEL_PATH)
	assert_contains(text, "_build_fill_light", "Cal crear la llum de farciment del viewmodel")
	assert_contains(text, "light_cull_mask = VIEWMODEL_LAYER_BIT",
		"La llum només ha d'il·luminar la capa del viewmodel")
	assert_contains(text, "FILL_ENERGY", "L'energia de la llum ha de ser una constant de balanç")


## AABB del model en l'espai del wrapper, sense dependre que estigui dins de
## l'arbre d'escena (els tests no volen esperar un fotograma de propagació).
func _model_aabb(node: Node) -> AABB:
	return _collect_aabb(node, Transform3D.IDENTITY)


func _collect_aabb(node: Node, parent_xf: Transform3D) -> AABB:
	var xf := parent_xf
	if node is Node3D:
		xf = parent_xf * (node as Node3D).transform
	var acc := AABB()
	var has_box := false
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			acc = xf * mi.mesh.get_aabb()
			has_box = true
	for child in node.get_children():
		var child_box := _collect_aabb(child, xf)
		if child_box.size.is_zero_approx():
			continue
		if has_box:
			acc = acc.merge(child_box)
		else:
			acc = child_box
			has_box = true
	return acc


## Cada arma té UV i textures pròpies en un sol material: el desgast on toca i una
## crida de dibuix per al cos i una per a cada peça mòbil. També val per al pickup (`HeroExtraAssets`).
func test_weapons_use_their_own_baked_textures() -> void:
	for id in Lib.model_ids():
		for model: Node3D in [Lib.make(id), HeroLib.make(Lib.model_path(id).get_file().get_basename())]:
			assert_true(model != null, "'%s' ha de carregar" % id)
			if model == null:
				continue
			var meshes := _collect_meshes_list(model)
			var bodies := meshes.filter(func(m: Node) -> bool: return not MOVING_PARTS.has(String(m.name)) \
				and String(m.name) != WeaponOptics.FACTORY_PIECE)
			assert_eq(bodies.size(), 1, "'%s' ha de tenir un sol cos" % id)
			assert_true(meshes.size() <= 4, "'%s' ha de tenir com a molt tres peces mòbils" % id)
			var mi: MeshInstance3D = bodies[0]
			var tris := 0
			for part: MeshInstance3D in meshes:
				assert_eq(part.mesh.get_surface_count(), 1, "'%s' ha de tenir una superfície per peça" % id)
				assert_eq(part.get_surface_override_material(0), mi.get_surface_override_material(0),
					"Les peces de '%s' comparteixen material" % id)
				var arrays := part.mesh.surface_get_arrays(0)
				assert_true(arrays[Mesh.ARRAY_TEX_UV] != null, "'%s' ha de tenir UV" % id)
				assert_true(arrays[Mesh.ARRAY_TANGENT] != null, "'%s' ha de tenir tangents" % id)
				tris += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
			assert_true(tris >= MIN_TRIS and tris <= MAX_TRIS,
				"'%s' ha de respectar el pressupost de triangles (%d)" % [id, tris])
			var mat := mi.get_surface_override_material(0) as ORMMaterial3D
			assert_true(mat != null, "'%s' ha de portar el material cuit" % id)
			if mat != null:
				assert_true(mat.albedo_texture != null and mat.orm_texture != null
					and mat.normal_texture != null, "'%s' ha de tenir albedo, ORM i normal" % id)
				assert_eq(mat.emission_enabled, id in [&"arc_voltage", &"taser_x26"],
					"Només les armes de Voltage emeten llum: '%s'" % id)
			model.free()


## A la mà no fa ombra; al món (NPCs, terra, clavada a l'enemic) sí.
func test_world_weapons_cast_shadows() -> void:
	for spec in [[Lib.make(&"pistola_plom"), GeometryInstance3D.SHADOW_CASTING_SETTING_OFF],
			[Lib.make_world(&"pistola_plom"), GeometryInstance3D.SHADOW_CASTING_SETTING_ON],
			[Quitapenas.build_model(), GeometryInstance3D.SHADOW_CASTING_SETTING_ON]]:
		var model: Node3D = spec[0]
		for mi in _collect_meshes_list(model):
			assert_eq((mi as MeshInstance3D).cast_shadow, spec[1], "Ombra incorrecta a '%s'" % model.name)
		model.free()
