extends Node3D
## Banderes de l'Ajuntament d'El Raso: la gran del terrat exterior i les
## institucionals de l'interior.
##
## La bandera exterior (`RB_TownHallFlag`) oneja amb el vent amb el
## `sway_mode = 4` del shader `hero_pbr`. Les interiors (`AH_FlagStand`) són
## draps caiguts en repòs, sense vent: només tenen un moviment de tela molt
## suau amb el `sway_mode = 5`. Com que el node porta script, `StaticBatcher`
## no fusiona la malla i el vèrtex shader es manté actiu.

# Valors de la bandera gran del terrat (`RB_TownHallFlag`, 3,8 m d'ample).
const SWAY_STRENGTH := 0.42
const SWAY_SPEED := 2.15
const SWAY_LENGTH := 3.8
const SWAY_FLUTTER := 0.32

# Valors de les banderes de pal interiors (`AH_FlagStand`, drap de 2,58 m de
# caiguda que mig envolta el pal fins a gairebé la base): moviment de tela
# quieta, molt suau i lent.
const INTERIOR_SWAY_STRENGTH := 0.025
const INTERIOR_SWAY_SPEED := 0.65
const INTERIOR_SWAY_LENGTH := 2.58
const INTERIOR_SWAY_FLUTTER := 0.30
const INTERIOR_SWAY_ANCHOR_Y := 2.92
const INTERIOR_SWAY_MODE := 5
const INTERIOR_CLOTH_MATERIALS := ["MAT_CivicRed", "MAT_CivicYellow"]

const SWAY_APPLIED_META := &"town_hall_flag_sway_applied"


func _ready() -> void:
	apply_sway()


## Assigna els paràmetres d'oneig a totes les superfícies de tela del node
## (bandera exterior). És idempotent perquè es pot cridar des del món o des de
## `_ready`.
func apply_sway() -> void:
	apply_sway_with(SWAY_STRENGTH, SWAY_SPEED, SWAY_LENGTH, SWAY_FLUTTER, [])


## Variant per a banderes amb el pal dins la mateixa malla (interior): només
## aplica el moviment de tela quieta a les superfícies de tela indicades i
## deixa el pal, la base i les anelles rígids.
func apply_interior_sway() -> void:
	apply_sway_with(INTERIOR_SWAY_STRENGTH, INTERIOR_SWAY_SPEED,
		INTERIOR_SWAY_LENGTH, INTERIOR_SWAY_FLUTTER, INTERIOR_CLOTH_MATERIALS,
		INTERIOR_SWAY_MODE, INTERIOR_SWAY_ANCHOR_Y)


func apply_sway_with(strength: float, speed: float, length: float,
		flutter: float, only_materials: Array, mode: int = 4,
		anchor_y: float = 0.0) -> void:
	if has_meta(SWAY_APPLIED_META):
		return
	set_meta(SWAY_APPLIED_META, true)
	_apply_sway_recursive(self, strength, speed, length, flutter, only_materials,
		mode, anchor_y)


func _apply_sway_recursive(node: Node, strength: float, speed: float,
		length: float, flutter: float, only_materials: Array, mode: int,
		anchor_y: float) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mi := node as MeshInstance3D
		for s in range(mi.mesh.get_surface_count()):
			var cur: Material = mi.get_surface_override_material(s)
			if cur == null:
				cur = mi.mesh.surface_get_material(s)
			if cur is ShaderMaterial:
				var mat_name := String(cur.resource_name)
				if not only_materials.is_empty() and not only_materials.has(mat_name):
					continue
				var cloth := (cur as ShaderMaterial).duplicate() as ShaderMaterial
				if cloth != null:
					cloth.set_shader_parameter("sway_mode", mode)
					cloth.set_shader_parameter("sway_strength", strength)
					cloth.set_shader_parameter("sway_speed", speed)
					cloth.set_shader_parameter("sway_length", length)
					cloth.set_shader_parameter("sway_flutter", flutter)
					cloth.set_shader_parameter("sway_anchor_y", anchor_y)
					cloth.resource_name = (cur as ShaderMaterial).resource_name
					mi.set_surface_override_material(s, cloth)
	for child in node.get_children():
		_apply_sway_recursive(child, strength, speed, length, flutter,
			only_materials, mode, anchor_y)
