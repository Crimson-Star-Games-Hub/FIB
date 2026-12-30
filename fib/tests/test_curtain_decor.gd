@tool
extends McpTestSuite
## Regressió de cortines de paret (`Dress_cloth_drape`) i cartells:
##  - el desplaçament de muntatge supera els plecs del darrere del model, així
##    cap cortina no queda incrustada a la paret;
##  - els decals no projecten sobre la capa visual de decoració mòbil;
##  - DecoPass esquivà l'AABB de les cortines i no els posa cartells a sobre.

const HERO_DRESSING := "res://scripts/hero_dressing.gd"
const DECAL_PASS := "res://scripts/decal_pass.gd"
const DECAL_DRESSER := "res://scripts/decal_dresser.gd"
const HERO_SHADER := "res://shaders/hero_pbr_body.gdshaderinc"
const VESTIBULE := "res://scripts/art_deco_vestibule.gd"
const AUDIT := "res://tests/audit_curtains_posters_all.gd"


func suite_name() -> String:
	return "curtain_decor"


func _read(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	var text := f.get_as_text()
	f.close()
	return text


func test_cloth_wall_offset_clears_asset_back_pleats() -> void:
	var inst := HeroExtraAssets.make("cloth_drape")
	assert_true(inst != null, "HE_ClothDrape s'ha de poder carregar")
	if inst == null:
		return
	var box := MansionAssets.local_aabb(inst)
	inst.free()
	assert_true(box.position.z < -0.1,
		"Els plecs del darrere de HE_ClothDrape han de sobresortir per darrere de l'origen")
	var consts: Dictionary = load(HERO_DRESSING).get_script_constant_map()
	var back := float(consts.get("CLOTH_BACK_EXTENT", 0.0))
	var margin := float(consts.get("CLOTH_WALL_MARGIN", 0.0))
	assert_true(back >= -box.position.z,
		"CLOTH_BACK_EXTENT (%.4f) ha de cobrir el fons real del model (%.4f)" % [
			back, -box.position.z])
	assert_gt(margin, 0.0, "El marge de paret de les cortines ha de ser positiu")
	for scale in [0.92, 1.0, 1.08]:
		var offset: float = HeroDressing.cloth_wall_offset(float(scale))
		var needed := (-box.position.z) * float(scale) + margin
		assert_true(offset >= needed - 0.0005,
			"Amb escala %.2f la cortina quedaria incrustada: offset %.4f < %.4f" % [
				float(scale), offset, needed])


func test_decal_cull_mask_skips_decor_layer() -> void:
	var decal := DecalDresser.make_wall("poster_mercado", Vector3.ZERO, Vector3.BACK,
		Vector2(0.62, 0.8))
	assert_eq(decal.cull_mask & DecalDresser.DECOR_SKIP_LAYER, 0,
		"Cap decal no ha de projectar sobre la capa visual de decoració mòbil")
	assert_eq(decal.cull_mask, DecalDresser.DECAL_CULL_MASK,
		"El cull_mask del decal ha de sortir de DecalDresser.DECAL_CULL_MASK")
	decal.free()
	assert_eq(HeroDressing.DECOR_SKIP_LAYER, DecalDresser.DECOR_SKIP_LAYER,
		"HeroDressing i DecalDresser han de compartir la mateixa capa visual")
	var root := Node3D.new()
	var mesh := MeshInstance3D.new()
	mesh.mesh = BoxMesh.new()
	root.add_child(mesh)
	HeroDressing.mark_decor_visual_layers(root)
	assert_eq(mesh.layers, DecalDresser.DECOR_SKIP_LAYER,
		"Les malles de les cortines han d'anar a la capa visual 2")
	root.free()


func test_decal_avoidance_helper_rejects_cloth_footprint() -> void:
	# Paret plana z=0 amb normal +Z; cortina muntada a 0,17 m del pla.
	var cloth := AABB(Vector3(-0.7, 0.6, 0.02), Vector3(1.4, 1.75, 0.30))
	var normal := Vector3(0.0, 0.0, 1.0)
	var size := Vector2(0.62, 0.8)
	assert_true(DecalPass.wall_decal_overlaps_cloth(Vector3(0.0, 1.55, 0.045),
		normal, size, cloth),
		"Un cartell damunt la cortina ha de detectar-se")
	assert_false(DecalPass.wall_decal_overlaps_cloth(Vector3(2.5, 1.55, 0.045),
		normal, size, cloth),
		"Un cartell a l'altre costat de la paret no ha de tocar la cortina")
	assert_false(DecalPass.wall_decal_overlaps_cloth(Vector3(0.0, 4.0, 0.045),
		normal, size, cloth),
		"Un cartell molt més amunt no ha de tocar la cortina")


func test_fixture_colliders_are_not_wall_targets_for_cloths() -> void:
	var plain_wall := StaticBody3D.new()
	var container := Node3D.new()
	container.add_child(plain_wall)
	assert_false(HeroDressing._is_fixture_collider(plain_wall),
		"Un mur de l'escena sí que és una paret vàlida per penjar-hi una cortina")
	var prop := Node3D.new()
	prop.set_meta(&"fib_asset", true)
	var prop_body := StaticBody3D.new()
	prop.add_child(prop_body)
	container.add_child(prop)
	assert_true(HeroDressing._is_fixture_collider(prop_body),
		"Un prop amb col·lisió no ha de rebre cortines a sobre")
	var door_like := Node3D.new()
	door_like.name = "PortaTest"
	var door_body := StaticBody3D.new()
	door_like.add_child(door_body)
	container.add_child(door_like)
	assert_true(HeroDressing._is_fixture_collider(door_body),
		"Una porta no ha de rebre cortines ni decals com si fos paret")
	container.free()


func test_curtain_rule_is_wired_into_code_audit_and_docs() -> void:
	var dressing := _read(HERO_DRESSING)
	for needle in ["cloth_wall_offset(scale_f)", "_is_fixture_collider",
			"mark_decor_visual_layers(node)"]:
		assert_contains(dressing, needle, "hero_dressing.gd ha de tenir '%s'" % needle)
	var decals := _read(DECAL_PASS)
	assert_contains(decals, "_collect_cloth_aabbs()",
		"DecalPass ha de recollir les cortines abans d'escampar decals")
	assert_contains(decals, "wall_decal_overlaps_cloth(candidate_pos",
		"DecalPass ha d'esquivar els cartells que trepitgen cortines")
	assert_contains(decals, "for i in range(3):\n\t\tif not is_inside_tree():\n\t\t\treturn\n\t\tawait get_tree().physics_frame",
		"DecalPass ha d'esperar el tercer frame perquè HeroDressing ja hagi penjat les cortines")
	assert_contains(_read(DECAL_DRESSER), "d.cull_mask = DECAL_CULL_MASK",
		"DecalDresser ha d'excloure la capa de decoració mòbil")
	assert_contains(_read(HERO_SHADER), "(sway_z * 0.5 + 0.5)",
		"El vent de les cortines ha d'onejar-les només cap endins, no contra la paret")
	assert_contains(_read(VESTIBULE), "DecalDresser.DECAL_CULL_MASK",
		"Els decals del vestíbul també han d'excloure la capa de decoració mòbil")
	assert_true(ResourceLoader.exists(AUDIT), "Ha d'existir l'auditoria de cortines i cartells")
	assert_contains(_read(AUDIT), "CORTINA-CARTELL",
		"L'auditoria ha de denunciar els conflictes de cortina i cartell")
	var agents := _read("res://../AGENTS.md")
	if agents.is_empty():
		agents = _read("..\\AGENTS.md")
	assert_contains(agents, "Les cortines i les teles de paret",
		"AGENTS.md ha de recollir la regla de cortines")
	assert_contains(agents, "audit_curtains_posters_all.gd",
		"La regla ha de citar l'auditoria de cortines i cartells")
	var mechanics := _read("res://documentation/FIB/Mecàniques del joc.md")
	assert_contains(mechanics, "Les cortines i les teles de paret",
		"Mecàniques del joc ha de recollir la regla de cortines")
