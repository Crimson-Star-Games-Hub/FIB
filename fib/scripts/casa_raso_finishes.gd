class_name CasaRasoFinishes
extends RefCounted
## Acabats de l'interior de cada casa d'El Raso: color de la calç, sòcol pintat
## o enrajolat i dibuix del mosaic hidràulic. La closca és la mateixa malla
## (`RB_HouseInterior`) i aquí se li donen els materials de cada veí.

const TILE_SHADER := preload("res://shaders/interior_tiles.gdshader")
const HALF_ROOM := Vector2(7.08, 6.08)

enum Dado { PAINT, TILE }

## `lime`: calç de les parets. `floor`: [dibuix, fons, color, contrast].
## `dado`: [tipus, color, contrast]. `wood`: to de bigues i fusteria.
const HOUSES := {
	"remedios": {"lime": Color(0.80, 0.70, 0.60), "floor": [1, Color(0.66, 0.58, 0.47), Color(0.40, 0.16, 0.12), Color(0.20, 0.25, 0.27)],
		"dado": [Dado.TILE, Color(0.68, 0.64, 0.54), Color(0.14, 0.24, 0.40)], "wood": Color(0.40, 0.27, 0.17)},
	"gabriel": {"lime": Color(0.74, 0.74, 0.64), "floor": [3, Color(0.62, 0.58, 0.49), Color(0.27, 0.31, 0.26), Color(0.17, 0.16, 0.15)],
		"dado": [Dado.PAINT, Color(0.27, 0.37, 0.30), Color(0.2, 0.2, 0.2)], "wood": Color(0.44, 0.32, 0.21)},
	"roque": {"lime": Color(0.76, 0.69, 0.55), "floor": [0, Color(0.40, 0.255, 0.18), Color(0.33, 0.20, 0.14), Color(0.25, 0.16, 0.12)],
		"dado": [Dado.PAINT, Color(0.30, 0.38, 0.40), Color(0.2, 0.2, 0.2)], "wood": Color(0.33, 0.24, 0.17)},
	"pilar": {"lime": Color(0.82, 0.77, 0.66), "floor": [2, Color(0.68, 0.61, 0.49), Color(0.42, 0.27, 0.13), Color(0.22, 0.17, 0.15)],
		"dado": [Dado.TILE, Color(0.70, 0.66, 0.55), Color(0.16, 0.33, 0.22)], "wood": Color(0.46, 0.31, 0.19)},
	"tono": {"lime": Color(0.66, 0.72, 0.72), "floor": [3, Color(0.58, 0.54, 0.47), Color(0.36, 0.17, 0.13), Color(0.17, 0.16, 0.15)],
		"dado": [Dado.PAINT, Color(0.20, 0.31, 0.42), Color(0.2, 0.2, 0.2)], "wood": Color(0.36, 0.27, 0.19)},
	"joaquin": {"lime": Color(0.78, 0.74, 0.65), "floor": [1, Color(0.60, 0.57, 0.50), Color(0.20, 0.28, 0.34), Color(0.33, 0.17, 0.13)],
		"dado": [Dado.TILE, Color(0.66, 0.65, 0.58), Color(0.36, 0.21, 0.10)], "wood": Color(0.40, 0.30, 0.20)},
}


static func finish_for(house_id: StringName) -> Dictionary:
	return HOUSES.get(String(house_id), HOUSES["pilar"])


## Material de rajola: `colors` és [fons, color, contrast].
static func tiles(tex: String, piece: Vector2, colors: Array, params := {}) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.resource_name = "MAT_InteriorTiles"
	mat.shader = TILE_SHADER
	mat.set_shader_parameter("albedo_tex", PbrShaderMaterial.load_tex(tex, "color"))
	mat.set_shader_parameter("normal_tex", PbrShaderMaterial.load_tex(tex, "normal"))
	mat.set_shader_parameter("piece", piece)
	for i in range(colors.size()):
		mat.set_shader_parameter(["color_a", "color_b", "color_c"][i], colors[i])
	for key in params:
		mat.set_shader_parameter(key, params[key])
	return mat


static func floor_material(house_id: StringName) -> ShaderMaterial:
	var spec: Array = finish_for(house_id)["floor"]
	var level := CasaRasoWear.level(house_id)
	var size := 0.20 if int(spec[0]) > 0 else 0.26
	return tiles("concrete036", Vector2(size, size), spec.slice(1), {
		"pattern": spec[0], "room_half": HALF_ROOM if int(spec[0]) > 0 else Vector2.ZERO,
		"grain_amount": 0.45, "wear": 0.35 + level * 0.5, "dirt_amount": 0.30 + level * 0.5,
		"broken_amount": 0.004 + level * 0.022, "gloss": 0.62 - level * 0.35, "joint": 0.0016})


## Materials de la closca per nom de superfície.
static func shell_materials(house_id: StringName) -> Dictionary:
	var spec := finish_for(house_id)
	var level := CasaRasoWear.level(house_id)
	var wood: Color = spec["wood"]
	var out := {
		"MAT_InnerWall": _lime(spec["lime"], 0.94 - level * 0.20, level),
		"MAT_InnerVault": _vault(level),
		"MAT_InnerBeam": _wood("MAT_InnerBeam", wood.darkened(0.18)),
		"MAT_InnerFrame": _wood("MAT_InnerFrame", wood.lightened(0.08)),
		"MAT_InnerTrim": _wood("MAT_InnerTrim", wood),
		"MAT_InnerWindow": window_material(),
		"MAT_InnerKitchenTile": tiles("concrete036", Vector2(0.15, 0.15),
			[Color(0.72, 0.70, 0.62), Color(0.72, 0.70, 0.62), Color(0.22, 0.28, 0.27)],
			{"grain_amount": 0.10, "gloss": 0.92 - level * 0.35, "wear": 0.1, "cap_height": 1.62,
			"cap_size": 0.12, "dirt_amount": 0.35 + level * 0.5, "broken_amount": 0.004 + level * 0.03}),
	}
	var dado: Array = spec["dado"]
	if int(dado[0]) == Dado.TILE:
		out["MAT_InnerDado"] = tiles("concrete036", Vector2(0.155, 0.155), [dado[1], dado[2], dado[2]],
			{"pattern": 2, "grain_amount": 0.10, "gloss": 0.88 - level * 0.3, "wear": 0.15, "cap_height": 1.10,
			"cap_size": 0.09, "dirt_amount": 0.30 + level * 0.5, "broken_amount": 0.004 + level * 0.03})
	else:
		out["MAT_InnerDado"] = PbrShaderMaterial.make("MAT_InnerDado", {
			"layer": "paintedplaster017", "layer_amount": 0.88 - level * 0.30, "layer_tint": dado[1], "layer_scale": 0.7,
			"folder": "plaster001", "tint": Color(0.70, 0.64, 0.52), "roughness": 0.62, "streak_noise": true,
			"uv_scale": 0.5, "normal": 0.9, "edge_strength": 0.0, "grime_color": Color(0.10, 0.08, 0.06), "grime_amount": 0.5})
	return out


## Calç sobre maó: com més gastada la casa, més maó a la vista.
static func _lime(color: Color, amount: float, level: float) -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_InnerWall", {
		"layer": "plaster001", "layer_amount": amount, "layer_tint": color, "layer_scale": 0.42,
		"folder": "bricks023", "tint": Color(0.56, 0.36, 0.27), "roughness": 0.93, "uv_scale": 0.70, "normal": 1.1,
		"rough_tex_mix": 0.7, "edge_strength": 0.0, "streak_noise": true, "streak": 0.12 + level * 0.30,
		"grime_color": Color(0.16, 0.125, 0.085), "grime_amount": 0.25 + level * 0.35, "variation": 0.12,
		"low_damp": 0.10 + level * 0.25})


## Revoltons: emblanquinats, o de maó vist a les cases més deixades.
static func _vault(level: float) -> ShaderMaterial:
	var brick := level > 0.8
	return PbrShaderMaterial.make("MAT_InnerVault", {
		"folder": "bricks023" if brick else "plaster001",
		"tint": Color(0.74, 0.55, 0.43) if brick else Color(0.80, 0.76, 0.67),
		"roughness": 0.93, "uv_scale": 0.70 if brick else 0.42, "normal": 1.0, "edge_strength": 0.0,
		"streak_noise": true, "grime_color": Color(0.16, 0.125, 0.085), "grime_amount": 0.25 + level * 0.35,
		"variation": 0.14})


static func _wood(mat_name: String, color: Color) -> ShaderMaterial:
	return PbrShaderMaterial.make(mat_name, {
		"folder": "wood066", "tint": color, "roughness": 0.82, "uv_scale": 1.1, "normal": 1.2, "rough_tex_mix": 0.7,
		"edge_strength": 0.45, "edge_color": color.lightened(0.18), "edge_roughness": 0.85, "streak_noise": true,
		"grime_color": Color(0.03, 0.022, 0.015), "grime_amount": 0.55, "variation": 0.24})


## Vidre entelat: de dia hi entra la claror del carrer; de nit és gairebé negre.
static func window_material() -> StandardMaterial3D:
	var glass := StandardMaterial3D.new()
	glass.resource_name = "MAT_InnerWindow"
	glass.albedo_color = Color(0.20, 0.23, 0.24)
	glass.albedo_texture = PbrShaderMaterial.load_tex("plaster001", "color")
	glass.normal_enabled = true
	glass.normal_texture = PbrShaderMaterial.load_tex("plaster001", "normal")
	glass.normal_scale = 0.25
	glass.uv1_triplanar = true
	glass.uv1_scale = Vector3.ONE * 0.6
	glass.roughness = 0.22
	glass.emission_enabled = true
	glass.emission = Color(0.66, 0.78, 0.92)
	glass.emission_texture = glass.albedo_texture
	glass.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	glass.emission_energy_multiplier = lerpf(0.06, 1.5, daylight())
	return glass


## 0 de nit, 1 al migdia: la claror que hi ha a fora en entrar a la casa.
static func daylight() -> float:
	var tree := Engine.get_main_loop() as SceneTree
	var clock := tree.root.get_node_or_null("DayNight") if tree != null else null
	if clock == null:
		return 1.0
	return smoothstep(5.5, 9.0, float(clock.time_of_day)) * (1.0 - smoothstep(18.0, 21.0, float(clock.time_of_day)))


## Paviment d'una sala: un pla a `y` amb el material repetit en metres del món.
static func pave(parent: Node, x0: float, x1: float, z0: float, z1: float, y: float, mat: Material) -> MeshInstance3D:
	var plane := PlaneMesh.new()
	plane.size = Vector2(x1 - x0, z1 - z0)
	var mi := MeshInstance3D.new()
	mi.name = "Paviment"
	mi.mesh = plane
	mi.material_override = mat
	mi.position = Vector3((x0 + x1) * 0.5, y, (z0 + z1) * 0.5)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## Posa els materials de la casa a les peces de la closca.
static func apply(node: Node, materials: Dictionary) -> void:
	var mi := node as MeshInstance3D
	if mi != null and mi.mesh != null:
		for i in range(mi.mesh.get_surface_count()):
			var source := mi.mesh.surface_get_material(i)
			var key := source.resource_name if source != null else ""
			if materials.has(key):
				mi.set_surface_override_material(i, materials[key])
	for child in node.get_children():
		apply(child, materials)
