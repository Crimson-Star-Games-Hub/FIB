class_name ClavegueramEncounters
extends RefCounted
## Contingut de les sales d'exploració i de la zona de combat del clavegueram:
## botí bàsic, poques bales de pistola, rètols en castellà, els dos cadàvers a
## mig menjar i la nota del Contracte GA 01502, just abans del búnker.

const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const LootContainerScript := preload("res://scripts/loot_container.gd")
const ItemPickupScript := preload("res://scripts/item_pickup.gd")
const FlickeringLightScript := preload("res://scripts/flickering_light.gd")
const ClavegueramCorpsesScript := preload("res://scripts/clavegueram_corpses.gd")

const SIDE_FLOOR_H := ClavegueramShell.WALK_H
const SIDE_CEIL_H := 3.6
const BRANCH_WALK_H := 0.22

## La nota del contracte es retira quan fracassa la missió de l'Alcalde.
const CONTRACT_QUEST := &"despertar"
const MAYOR_SENT_GUARD_FLAG := "alcalde_guardia_enviat"
## Posicions (locals de GaleriaBombes) de la nota, el cadàver i la llanterna.
const NOTE_LOCAL_POS := Vector3(2.12, BRANCH_WALK_H + 0.008, 11.55)
const NOTE_LIGHT_ORIGIN := Vector3(2.95, BRANCH_WALK_H, 10.55)
const NOTE_LIGHT_TARGET := Vector3(2.12, BRANCH_WALK_H + 0.04, 11.55)
const NOTE_LIGHT_ENERGY := 3.8
const NOTE_LIGHT_RANGE := 6.5
const NOTE_LIGHT_ANGLE := 27.0

## Bales de pistola repartides per les sales d'exploració (poques i en grups
## petits, perquè el jugador no arribi al combat amb el carregador ple).
const AMMO_MANTENIMENT := 6
const AMMO_NETEJA := 4
const AMMO_OEST := 4

var _world: Node3D
var _shell: ClavegueramShell
var _props: ClavegueramProps


func _init(world: Node3D, shell: ClavegueramShell, props: ClavegueramProps) -> void:
	_world = world
	_shell = shell
	_props = props


func build() -> void:
	_build_maintenance_room()
	_build_cleaning_room()
	_build_decant_room()
	var west := _world.get_node_or_null("Galeries/GaleriaOest") as Node3D
	if west != null:
		_build_west_valve_room(west)
	var east := _world.get_node_or_null("Galeries/GaleriaBombes") as Node3D
	if east != null:
		_build_pump_combat_zone(east)


# ============================================================================
#  Sales d'exploració
# ============================================================================

func _build_maintenance_room() -> void:
	var root := Node3D.new()
	root.name = "ObjectesSalaManteniment"
	_world.add_child(root)
	var y := SIDE_FLOOR_H
	# Banc de treball: carretó, caixes i barrils.
	_props.spawn_hero(root, "tool_cart", Vector3(7.1, y, 16.1), 90.0, 1.0, true)
	_props.spawn_hero(root, "barrel", Vector3(6.0, y, 22.0), 15.0, 1.0, true)
	_props.spawn_hero(root, "barrel", Vector3(6.9, y, 22.15), 60.0, 1.0, true)
	_props.spawn_hero(root, "crate", Vector3(11.85, y, 21.35), 12.0, 1.0, true)
	_props.spawn_hero(root, "crate", Vector3(11.65, y, 20.05), -8.0, 0.85, true)
	_props.spawn_hero(root, "valve_stand", Vector3(12.2, y, 16.0), 0.0, 1.0, true)
	_make_loot(root, LootContainer.Kind.CAIXA, Vector3(11.85, y, 21.35), 12.0,
		"clavegueram_manteniment_caixa", ItemDB.basic_loot_pool(), [], 0.15)
	_make_loot(root, LootContainer.Kind.CAIXA, Vector3(11.65, y, 20.05), -8.0,
		"clavegueram_manteniment_municio", [],
		[{"id": &"municio_plom", "count": AMMO_MANTENIMENT}], 0.0)
	_add_ceiling_lamp(root, Vector3(9.0, 0.0, 19.0), 1.35, false)
	_add_sign(root, "MANTENIMIENTO", Vector3(4.72, 3.3, 18.5), -90.0, 1.9)


func _build_cleaning_room() -> void:
	var root := Node3D.new()
	root.name = "ObjectesMagatzemNeteja"
	_world.add_child(root)
	var y := SIDE_FLOOR_H
	# Productes de neteja i eines: barrils, caixes i peu de vàlvula.
	_props.spawn_hero(root, "barrel", Vector3(-6.05, y, 7.0), 20.0, 1.0, true)
	_props.spawn_hero(root, "barrel", Vector3(-6.95, y, 6.9), -35.0, 0.95, true)
	_props.spawn_hero(root, "valve_stand", Vector3(-12.1, y, 7.1), 90.0, 1.0, true)
	_props.spawn_hero(root, "crate", Vector3(-11.9, y, 12.7), 20.0, 1.0, true)
	_props.spawn_hero(root, "crate", Vector3(-11.5, y, 11.4), -5.0, 0.85, true)
	_props.spawn_hero(root, "tool_cart", Vector3(-6.2, y, 12.7), 0.0, 1.0, true)
	_make_loot(root, LootContainer.Kind.CAIXA, Vector3(-11.9, y, 12.7), 20.0,
		"clavegueram_neteja_caixa", ItemDB.basic_loot_pool(), [], 0.15)
	_make_loot(root, LootContainer.Kind.CAIXA, Vector3(-11.5, y, 11.4), -5.0,
		"clavegueram_neteja_municio", [],
		[{"id": &"municio_plom", "count": AMMO_NETEJA}], 0.0)
	_add_ceiling_lamp(root, Vector3(-9.0, 0.0, 10.0), 1.25, true)
	_add_sign(root, "LIMPIEZA", Vector3(-4.72, 3.3, 10.0), 90.0, 1.6)


func _build_decant_room() -> void:
	var root := Node3D.new()
	root.name = "ObjectesSalaDecantacio"
	_world.add_child(root)
	var y := 0.0
	# Sala de decantació del fons nord: botí bàsic i peces velles del clavegueram.
	_props.spawn_hero(root, "valve_stand", Vector3(-3.2, y, -34.9), 0.0, 1.0, true)
	_props.spawn_hero(root, "barrel", Vector3(-3.0, y, -33.6), 12.0, 1.0, true)
	_props.spawn_hero(root, "crate", Vector3(3.4, y, -34.6), 18.0, 1.0, true)
	_props.spawn_hero(root, "barrel", Vector3(3.6, y, -33.35), 40.0, 1.0, true)
	_props.spawn_hero(root, "tool_cart", Vector3(-3.2, y, -31.4), 0.0, 1.0, true)
	_props.spawn_hero(root, "rubble", Vector3(1.9, y, -35.1), 55.0, 0.6, false)
	_make_loot(root, LootContainer.Kind.CAIXA, Vector3(3.4, y, -34.6), 18.0,
		"clavegueram_decantacio_caixa", ItemDB.basic_loot_pool(), [], 0.15)
	_add_ceiling_lamp(root, Vector3(0.0, 0.0, -33.0), 1.15, true)
	_add_sign(root, "DECANTACIÓN", Vector3(0.0, 3.3, -29.92), 0.0, 2.0)


## Galeria oest: antiga galeria de vàlvules, ara amb una caixa i unes poques
## bales abans de l'enderroc. Coordenades locals del node `GaleriaOest`.
func _build_west_valve_room(west: Node3D) -> void:
	var root := Node3D.new()
	root.name = "ObjectesGaleriaOest"
	west.add_child(root)
	var y := BRANCH_WALK_H
	_props.spawn_hero(root, "crate", Vector3(-2.7, y, 11.8), -12.0, 1.0, true)
	_props.spawn_hero(root, "crate", Vector3(2.55, y, 9.6), 16.0, 0.85, true)
	_props.spawn_hero(root, "barrel", Vector3(-2.85, y, 10.4), 30.0, 1.0, true)
	_make_loot(root, LootContainer.Kind.CAIXA, Vector3(-2.7, y, 11.8), -12.0,
		"clavegueram_oest_caixa", ItemDB.basic_loot_pool(), [], 0.2)
	_make_loot(root, LootContainer.Kind.CAIXA, Vector3(2.55, y, 9.6), 16.0,
		"clavegueram_oest_municio", [],
		[{"id": &"municio_plom", "count": AMMO_OEST}], 0.0)


# ============================================================================
#  Zona de combat: els cadàvers a mig menjar i la nota del contracte
# ============================================================================

## Coordenades locals de `GaleriaBombes` (el canal és X -1,5..1,5 i les
## voreres laterals són a X ±1,6..3,75, a Y 0,22).
func _build_pump_combat_zone(east: Node3D) -> void:
	var root := Node3D.new()
	root.name = "ZonaCadavers"
	east.add_child(root)
	# Dos cadàvers humans a mig menjar sobre les voreres, abans de la plataforma
	# de les bombes i de la porta del búnker.
	_build_corpse(root, Vector3(2.45, BRANCH_WALK_H, 11.4), 24.0, true, 501)
	_build_corpse(root, Vector3(-2.40, BRANCH_WALK_H, 12.55), -118.0, false, 521)
	# Restes escampades i taca fosca arran de la vorera.
	_build_bone_scatter(root, Vector3(2.05, BRANCH_WALK_H, 12.25), 40.0)
	_build_bone_scatter(root, Vector3(-2.6, BRANCH_WALK_H, 11.65), -15.0)
	# La nota és a terra, a la mà del primer cadàver. Desapareix si fracassa la
	# missió de l'Alcalde (termini vençut i Alcalde fora).
	var note := ItemPickupScript.new()
	note.name = "NotaContracteGA01502"
	note.item_id = &"nota_contracte"
	note.count = 1
	note.position = NOTE_LOCAL_POS
	note.rotation.y = 0.45
	note.vanishes_on_quest_failed = CONTRACT_QUEST
	note.vanishes_on_flags = [MAYOR_SENT_GUARD_FLAG]
	root.add_child(note)
	# Llanterna caiguda que apunta a la nota i fa pampallugues.
	_build_note_flashlight(root)


## Llanterna de dinamo caiguda a terra, apuntant a la nota. El focus és un
## `FlickeringLight` amb talls irregulars i la lent emissiva segueix el ritme.
func _build_note_flashlight(parent: Node3D) -> void:
	var holder := Node3D.new()
	holder.name = "LlanternaNota"
	holder.position = NOTE_LIGHT_ORIGIN
	var dir := (NOTE_LIGHT_TARGET - NOTE_LIGHT_ORIGIN).normalized()
	holder.basis = Basis.looking_at(dir, Vector3.UP)
	parent.add_child(holder)
	var metal := MaterialFactoryScript.make_metal(Color(0.16, 0.17, 0.18), 0.55, 611)
	var rubber := MaterialFactoryScript.make_material(Color(0.045, 0.045, 0.048), 0.9, 0.0, 0.7, 3.0, 612)
	var brass := MaterialFactoryScript.make_metal(Color(0.46, 0.34, 0.18), 0.42, 613)
	var lens := MaterialFactoryScript.make_material(Color(1.0, 0.86, 0.58), 0.18, 0.0, 0.2, 2.0, 614)
	lens.emission_enabled = true
	lens.emission = Color(1.0, 0.84, 0.52)
	lens.emission_energy_multiplier = NOTE_LIGHT_ENERGY
	# Cos cilíndric tombat, cap més ample i lent al davant (-Z), reposant a terra.
	_part(holder, MeshFactory.cylinder(0.034, 0.20, 18), Vector3(0, 0.036, 0.05),
		Vector3(PI * 0.5, 0, 0), rubber)
	_part(holder, MeshFactory.cylinder(0.038, 0.045, 18), Vector3(0, 0.038, -0.06),
		Vector3(PI * 0.5, 0, 0), metal)
	_part(holder, MeshFactory.cylinder(0.054, 0.075, 20), Vector3(0, 0.055, -0.115),
		Vector3(PI * 0.5, 0, 0), metal)
	_part(holder, MeshFactory.cylinder(0.060, 0.014, 20), Vector3(0, 0.061, -0.155),
		Vector3(PI * 0.5, 0, 0), brass)
	_part(holder, MeshFactory.cylinder(0.047, 0.008, 20), Vector3(0, 0.055, -0.164),
		Vector3(PI * 0.5, 0, 0), lens)
	# Interruptor i anella de cua.
	_part(holder, MeshFactory.box(Vector3(0.022, 0.014, 0.04)), Vector3(0, 0.077, 0.02),
		Vector3.ZERO, metal)
	_part(holder, MeshFactory.cylinder(0.022, 0.012, 12), Vector3(0, 0.026, 0.16),
		Vector3(PI * 0.5, 0, 0), brass)
	var light = FlickeringLightScript.new()
	light.name = "FocusLlanterna"
	light.position = Vector3(0, 0.055, -0.18)
	light.light_color = Color(1.0, 0.88, 0.62)
	light.light_energy = NOTE_LIGHT_ENERGY
	light.base_energy = NOTE_LIGHT_ENERGY
	light.spot_range = NOTE_LIGHT_RANGE
	light.spot_angle = NOTE_LIGHT_ANGLE
	light.spot_attenuation = 1.35
	light.spot_angle_attenuation = 1.2
	light.light_volumetric_fog_energy = 1.8
	light.shadow_enabled = true
	light.shadow_blur = 2.0
	light.lens_material = lens
	light.lens_base_emission = NOTE_LIGHT_ENERGY
	light.flicker_speed = 1.15
	holder.add_child(light)


# ============================================================================
#  Utilitats
# ============================================================================

func _make_loot(parent: Node3D, kind: int, pos: Vector3, yaw_deg: float,
		persistent_id: String, table: Array, initial_entries: Array,
		empty_chance: float) -> LootContainer:
	# Reutilitza el LootContainer invisible que el catàleg ha adjuntat a la
	# caixa de Blender (o en crea un de nou si no n'hi ha).
	return LootPropCatalog.configure_for_prop(null, parent, kind,
		pos, yaw_deg, table, initial_entries, empty_chance, 1, 2, 1, 2,
		StringName(persistent_id))


func _add_ceiling_lamp(parent: Node3D, floor_pos: Vector3, energy: float,
		flicker: bool) -> void:
	var at := Vector3(floor_pos.x, SIDE_CEIL_H, floor_pos.z)
	_props.spawn_hero(parent, "hanging_lamp", at, 0.0)
	_props.add_flicker_light(parent, at + Vector3(0, -0.95, 0),
		Color(1.0, 0.72, 0.40), energy, 8.5, flicker)


func _add_sign(parent: Node3D, text: String, pos: Vector3, yaw_deg: float,
		width: float) -> void:
	var holder := Node3D.new()
	holder.name = "Retol_" + text.to_pascal_case().replace(" ", "")
	holder.position = pos
	holder.rotation_degrees.y = yaw_deg
	parent.add_child(holder)
	_shell.mesh_box(Vector3(width, 0.34, 0.05), Vector3(0, 0, 0.025),
		_shell.steel_dark_mat, Vector3.ZERO, holder)
	if SignLibrary.make_face(holder, text, Vector2(width, 0.34), Vector3(0, 0, 0.054),
			"sewer", {"name": "CaraRetol"}) != null:
		return
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = 26
	label.pixel_size = 0.0065
	label.modulate = Color(0.86, 0.88, 0.72)
	label.outline_size = 4
	label.outline_modulate = Color(0.02, 0.02, 0.02)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = Vector3(0, 0, 0.06)
	holder.add_child(label)


## Cadàver humà a mig menjar. Delega el cos modular realista, la pose i la
## sang a `ClavegueramCorpses` perquè comparteixi els models MakeHuman dels
## personatges del joc. `missing_leg` deixa una cama rosegada sota el genoll.
func _build_corpse(parent: Node3D, pos: Vector3, yaw_deg: float,
		missing_leg: bool, seed_v: int) -> Node3D:
	return ClavegueramCorpsesScript.build(parent, pos, yaw_deg, missing_leg, seed_v)


func _part(parent: Node3D, mesh: Mesh, pos: Vector3, rot: Vector3,
		mat: Material, scale_v := Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation = rot
	mi.scale = scale_v
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	parent.add_child(mi)
	return mi


## Restes discretes al costat dels cadàvers: dues esquitxades d'os petit i un
## coàgul fosc, prou subtils per no semblar un decorat de dibuix animat.
func _build_bone_scatter(parent: Node3D, pos: Vector3, yaw_deg: float) -> void:
	var root := Node3D.new()
	root.name = "OssosEscampats"
	root.position = pos
	root.rotation_degrees.y = yaw_deg
	parent.add_child(root)
	var bone := MaterialFactoryScript.make_material(
		Color(0.40, 0.36, 0.28), 0.86, 0.0, 0.65, 3.5, 541)
	var clot := MaterialFactoryScript.make_material(
		Color(0.12, 0.022, 0.018), 0.34, 0.0, 0.6, 2.6, 542)
	_part(root, MeshFactory.cylinder(0.012, 0.16, 7),
		Vector3(-0.08, 0.014, 0.03), Vector3(0.0, 0.45, PI * 0.5), bone,
		Vector3(1.0, 1.0, 0.65))
	_part(root, MeshFactory.cylinder(0.009, 0.11, 7),
		Vector3(0.09, 0.011, -0.04), Vector3(0.0, -0.35, PI * 0.5), bone,
		Vector3(1.0, 1.0, 0.6))
	_part(root, MeshFactory.sphere(0.055, 0.03, 10, 6), Vector3(0.12, 0.015, 0.09),
		Vector3.ZERO, clot, Vector3(1.25, 0.55, 0.9))
