class_name SacredBuilder
extends "res://scripts/world_builder.gd"
## Materials i props compartits per l'església de El Raso i les seves
## catacumbes. Hereta de `WorldBuilder` les caixes, cilindres, llums, voltes i
## arcs perquè els dos móns no dupliquin primitives.

# Paleta: pedra calcària vella, fusta fosca, or gastat i vitralls descolorits.
const STONE := Color(0.58, 0.54, 0.46)
const STONE_DARK := Color(0.38, 0.35, 0.30)
const STONE_WET := Color(0.24, 0.24, 0.22)
const PLASTER := Color(0.70, 0.65, 0.55)
const BRICK := Color(0.38, 0.24, 0.17)
const WOOD := Color(0.24, 0.15, 0.09)
const WOOD_DARK := Color(0.12, 0.08, 0.05)
const IRON := Color(0.12, 0.13, 0.13)
const GOLD := Color(0.78, 0.61, 0.24)
const WAX := Color(0.82, 0.76, 0.58)
const FLAME := Color(1.0, 0.72, 0.32)
const BONE := Color(0.78, 0.74, 0.62)
const CLOTH_RED := Color(0.34, 0.05, 0.06)
const CLOTH_PURPLE := Color(0.18, 0.07, 0.24)
const MOSS := Color(0.16, 0.22, 0.12)
const DIRT := Color(0.16, 0.13, 0.10)
const DARK := Color(0.035, 0.035, 0.04)
const GLASS_RED := Color(0.72, 0.12, 0.10)
const GLASS_BLUE := Color(0.16, 0.30, 0.68)
const GLASS_GREEN := Color(0.18, 0.48, 0.28)
const GLASS_GOLD := Color(0.85, 0.62, 0.20)

var rng := RandomNumberGenerator.new()


func _init(root: Node3D = null) -> void:
	super._init(root)
	rng.seed = 20261111
	_create_materials()


func _create_materials() -> void:
	mats["stone"] = MaterialFactory.make_material(STONE, 0.92, 0.0, 1.3, 3.2, 1201)
	mats["stone_dark"] = MaterialFactory.make_material(STONE_DARK, 0.95, 0.0, 1.4, 3.0, 1202)
	mats["stone_wet"] = MaterialFactory.make_material(STONE_WET, 0.68, 0.0, 1.0, 3.5, 1203)
	mats["plaster"] = MaterialFactory.make_material(PLASTER, 0.94, 0.0, 0.9, 2.8, 1204)
	mats["brick"] = MaterialFactory.make_material(BRICK, 0.93, 0.0, 1.2, 3.0, 1205)
	mats["wood"] = MaterialFactory.make_wood(WOOD, 1206)
	mats["wood_dark"] = MaterialFactory.make_wood(WOOD_DARK, 1207)
	mats["iron"] = MaterialFactory.make_metal(IRON, 0.55, 1208)
	mats["gold"] = MaterialFactory.make_gold(GOLD, 0.28, 1209)
	mats["marble"] = MaterialFactory.make_marble(Color(0.78, 0.74, 0.66),
		Color(0.36, 0.34, 0.30), 1210)
	mats["wax"] = MaterialFactory.make_material(WAX, 0.86, 0.0, 0.5, 1.6, 1211)
	mats["bone"] = MaterialFactory.make_material(BONE, 0.82, 0.0, 0.8, 2.0, 1212)
	mats["cloth_red"] = MaterialFactory.make_fabric(CLOTH_RED, 1213)
	mats["cloth_purple"] = MaterialFactory.make_fabric(CLOTH_PURPLE, 1214)
	mats["moss"] = MaterialFactory.make_material(MOSS, 0.96, 0.0, 0.9, 3.4, 1215)
	mats["dirt"] = MaterialFactory.make_material(DIRT, 0.96, 0.0, 1.0, 2.6, 1216)
	mats["dark"] = MaterialFactory.make_material(DARK, 0.9, 0.0, 0.3, 1.4, 1217)
	mats["flame"] = emissive(FLAME, 2.6, 1218)
	mats["glass_red"] = emissive(GLASS_RED, 0.85, 1219)
	mats["glass_blue"] = emissive(GLASS_BLUE, 0.85, 1220)
	mats["glass_green"] = emissive(GLASS_GREEN, 0.8, 1221)
	mats["glass_gold"] = emissive(GLASS_GOLD, 0.9, 1222)


## Espelma amb flama i, opcionalment, una llum càlida que parpelleja.
func candle(pos: Vector3, parent: Node3D, with_light := true, energy := 0.75) -> void:
	mesh_cylinder(0.055, 0.36, pos + Vector3(0.0, 0.18, 0.0), mat("wax"),
		Vector3.ZERO, parent)
	mesh_cylinder(0.018, 0.14, pos + Vector3(0.0, 0.43, 0.0), mat("flame"),
		Vector3.ZERO, parent)
	if with_light:
		add_light(pos + Vector3(0.0, 0.55, 0.0), Color(1.0, 0.70, 0.34),
			energy, 5.0, parent, true)


## Banc de fusta de l'església, amb respatller i col·lisió.
func pew(pos: Vector3, yaw: float, parent: Node3D) -> void:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	parent.add_child(root)
	mesh_box(Vector3(3.0, 0.12, 0.55), Vector3(0.0, 0.55, 0.0),
		mat("wood"), Vector3.ZERO, root)
	mesh_box(Vector3(3.0, 0.72, 0.10), Vector3(0.0, 0.94, -0.26),
		mat("wood_dark"), Vector3.ZERO, root)
	for sx in [-1.35, 1.35]:
		mesh_box(Vector3(0.12, 0.55, 0.5), Vector3(sx, 0.28, 0.0),
			mat("wood_dark"), Vector3.ZERO, root)
	# Genollera i llibre d'oracions. La genollera descansa sobre dos peus
	# baixos perquè no quedi flotant.
	for sx in [-1.0, 1.0]:
		mesh_box(Vector3(0.1, 0.22, 0.1), Vector3(sx, 0.11, 0.42),
			mat("wood_dark"), Vector3.ZERO, root)
	mesh_box(Vector3(2.6, 0.08, 0.18), Vector3(0.0, 0.22, 0.42),
		mat("wood"), Vector3.ZERO, root)
	mesh_box(Vector3(0.26, 0.05, 0.18), Vector3(0.0, 0.64, -0.12),
		mat("cloth_purple"), Vector3.ZERO, root)
	var body := StaticBody3D.new()
	body.position = Vector3(0.0, 0.55, 0.0)
	root.add_child(body)
	add_collision(body, Vector3(3.05, 1.15, 0.8))


## Pila d'ossos i calaveres per als nínxols de les catacumbes.
func bone_pile(pos: Vector3, parent: Node3D, count := 7) -> void:
	for i in range(count):
		var offset := Vector3(rng.randf_range(-0.3, 0.3), 0.0,
			rng.randf_range(-0.12, 0.12))
		var rot := Vector3(rng.randf_range(-0.4, 0.4),
			rng.randf_range(0.0, TAU), rng.randf_range(-0.4, 0.4))
		mesh_cylinder(0.035, rng.randf_range(0.25, 0.45),
			pos + offset + Vector3(0.0, rng.randf_range(0.06, 0.16), 0.0),
			mat("bone"), rot, parent)
	skull(pos + Vector3(rng.randf_range(-0.15, 0.15), 0.28, 0.0), parent)


## Calavera simplificada: crani esfèric i mandíbula.
func skull(pos: Vector3, parent: Node3D) -> void:
	mesh_sphere(0.14, pos, mat("bone"), parent, 0.85)
	mesh_box(Vector3(0.18, 0.07, 0.12), pos + Vector3(0.0, -0.11, 0.02),
		mat("bone"), Vector3.ZERO, parent)
	mesh_box(Vector3(0.035, 0.05, 0.03), pos + Vector3(-0.06, 0.0, 0.13),
		mat("dark"), Vector3.ZERO, parent)
	mesh_box(Vector3(0.035, 0.05, 0.03), pos + Vector3(0.06, 0.0, 0.13),
		mat("dark"), Vector3.ZERO, parent)


## Llum penjada d'una cadena llarga: carcassa de ferro i llum càlida. Es penja
## a l'alçada de la naixença de la volta perquè no tapi la vista de la nau.
## `ceiling_y` és el punt de la volta on s'enganxa la cadena.
func hanging_lamp(pos: Vector3, parent: Node3D, energy := 1.2,
		flicker := true, ceiling_y := 7.0) -> void:
	var lamp_top := 5.1
	var chain_len := maxf(0.2, ceiling_y - lamp_top)
	mesh_cylinder(0.02, chain_len, pos + Vector3(0.0, lamp_top + chain_len * 0.5, 0.0),
		mat("iron"), Vector3.ZERO, parent)
	mesh_cylinder(0.24, 0.10, pos + Vector3(0.0, 5.12, 0.0), mat("iron"),
		Vector3.ZERO, parent)
	mesh_cylinder(0.15, 0.26, pos + Vector3(0.0, 4.94, 0.0), mat("flame"),
		Vector3.ZERO, parent)
	add_light(pos + Vector3(0.0, 4.78, 0.0), Color(1.0, 0.72, 0.38),
		energy, 11.0, parent, flicker)
