extends RefCounted
## Què canvia a El Raso segons qui el governa després de la Successió (flags
## `govern_raso` i `anarquia_raso`): els preus, qui vigila la plaça i el ban
## clavat davant de l'Ajuntament. Aquí hi ha totes les dades i cap estat propi.

const GOVERNMENT_FLAG := "govern_raso"
const ANARCHY_FLAG := "anarquia_raso"
const ANARCHY := &"anarquia"

const FOOD: Array[StringName] = [&"filets", &"racio", &"llet", &"ous", &"formatge", &"verdures"]
const MEDICINE: Array[StringName] = [&"banda_medicinal", &"kit_primers_auxilis", &"remei_cassola"]

## Preu de compra a les botigues d'El Raso: `all` per a tot, i la resta per grup.
const PRICES := {
	&"carlos": {"all": 1.1},
	&"andres": {"food": 0.75},
	&"garcia": {"medicine": 0.6},
	&"vandalo": {"all": 1.1, "ammo": 0.7},
	ANARCHY: {"all": 1.25},
}
## Rètol físic, en castellà. En anarquia ningú no en penja cap.
const NOTICES := {
	&"carlos": "BANDO MUNICIPAL\n\nTODA VENTA PAGA\nUN DÉCIMO AL PUEBLO\n\nCARLOS",
	&"andres": "PARROQUIA DEL RASO\n\nCOMIDA A PRECIO JUSTO\nSOPA CADA DÍA\nEN LA PLAZA",
	&"garcia": "CONCEJO DEL RASO\n\nMEDICINAS A COSTE\nPREGUNTAD EN EL MERCADO",
	&"vandalo": "AQUÍ MANDA JAVIER\n\nMUNICIÓN BARATA\nLO DEMÁS, SE PAGA",
}
const DIALOGUE := &"raso_govern"

const NOTICE_POSITION := Vector3(9.6, 0.11, -25.2)
const POST_A := [Vector3(8.4, 0.1, -20.6), Vector3(-9.0, 0.1, -20.6)]
const POST_B := [Vector3(13.0, 0.1, 10.4), Vector3(13.0, 0.1, -10.0)]
const POST_SOUP := Vector3(11.6, 0.1, -22.6)


## Qui mana: un id de candidat, `anarquia` o buit abans de la Successió.
static func current() -> StringName:
	var tree := Engine.get_main_loop() as SceneTree
	var dm := tree.root.get_node_or_null("DialogueManager") if tree != null else null
	if dm == null:
		return &""
	if bool(dm.get_flag(ANARCHY_FLAG, false)):
		return ANARCHY
	return StringName(str(dm.get_flag(GOVERNMENT_FLAG, "")))


static func price_multiplier(def: ItemDef, government: StringName = current()) -> float:
	var rule: Dictionary = PRICES.get(government, {})
	var mult: float = rule.get("all", 1.0)
	if FOOD.has(def.id):
		mult = rule.get("food", mult)
	elif MEDICINE.has(def.id):
		mult = rule.get("medicine", mult)
	elif def.category == ItemDef.Category.AMMO:
		mult = rule.get("ammo", mult)
	return mult


## Gent que només hi és mentre mana algú concret.
static func roster(government: StringName = current()) -> Array:
	match government:
		&"carlos":
			return [
				_guard("GuardiaCarlosA", "Guàrdia municipal", &"guarda", POST_A),
				_guard("GuardiaCarlosB", "Guàrdia municipal", &"guarda", POST_B),
			]
		&"andres":
			var sheet := _person("VoluntariaSopa", "Voluntària de la parròquia", POST_SOUP)
			sheet["style_profile"] = CharacterStyleLibrary.habitant_profile(5312)
			sheet["yaw"] = PI
			return [sheet]
		&"garcia":
			var militia := _guard("Milicia", "Milícia del consell", RasoCommunity.GENERIC_MODEL, POST_A)
			militia["style_profile"] = CharacterStyleLibrary.habitant_profile(5301)
			return [militia]
		&"vandalo":
			return [
				_guard("VandalPlacaA", "Vàndalo de guàrdia", &"vandalo_guarda", POST_A),
				_guard("VandalPlacaB", "Vàndalo de guàrdia", &"vandalo_guarda", POST_B),
			]
	return []


static func _person(id: String, display_name: String, at: Vector3) -> Dictionary:
	var key := "raso_govern_" + id.to_lower()
	return {
		"id": id, "display_name": display_name, "model_id": RasoCommunity.GENERIC_MODEL,
		"dialogue_id": DIALOGUE, "position": at, "sleeps_at_night": false,
		"persistent_id": StringName(key), "death_flag": StringName(key + "_mort"),
	}


static func _guard(id: String, display_name: String, model: StringName, route: Array) -> Dictionary:
	var sheet := _person(id, display_name, route[0])
	sheet.merge({
		"model_id": model, "patrol_route": route, "patrol_speed": 0.8, "patrol_wait": 3.0,
		"faction_guard": true, "combat_weapon": &"pistola_plom",
	}, true)
	return sheet


## Tauler amb el ban del govern actual, al camí de l'Ajuntament.
static func build_notice(parent: Node3D, government: StringName = current()) -> Node3D:
	if not NOTICES.has(government):
		return null
	var root := StaticBody3D.new()
	root.name = "BanDelGovern"
	root.position = NOTICE_POSITION
	parent.add_child(root)
	var concrete := MaterialFactory.make_material(Color(0.30, 0.29, 0.27), 0.9, 0.0, 0.6, 3.0, 731)
	var steel := MaterialFactory.make_metal(Color(0.12, 0.12, 0.13), 0.55, 732)
	var paper := MaterialFactory.make_material(Color(0.72, 0.67, 0.55), 0.95, 0.0, 0.35, 2.0, 733)
	for x in [-0.86, 0.86]:
		_box(root, Vector3(0.14, 2.35, 0.14), Vector3(x, 1.175, 0.0), concrete)
	_box(root, Vector3(1.62, 1.36, 0.07), Vector3(0.0, 1.55, 0.0), steel)
	_box(root, Vector3(1.40, 1.16, 0.02), Vector3(0.0, 1.55, 0.043), paper)
	var label := Label3D.new()
	label.name = "TextBan"
	label.text = NOTICES[government]
	label.shaded = true
	label.font_size = 48
	label.pixel_size = 0.0021
	label.modulate = Color(0.10, 0.07, 0.05)
	label.outline_size = 0
	label.position = Vector3(0.0, 1.55, 0.057)
	root.add_child(label)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.86, 2.35, 0.16)
	shape.shape = box
	shape.position.y = 1.175
	root.add_child(shape)
	return root


static func _box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = MeshFactory.box(size)
	mesh.position = at
	mesh.material_override = material
	parent.add_child(mesh)
