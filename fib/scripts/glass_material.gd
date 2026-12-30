class_name GlassMaterial
extends RefCounted
## Vidres del joc: translúcid (`make`) i finestra opaca vista de fora (`window`).

const GLASS := preload("res://shaders/glass.gdshader")
const WINDOW := preload("res://shaders/glass_window.gdshader")


## `color.a` és l'opacitat del vidre net; `dirt`, la pols (0..1).
static func make(color: Color, dirt: float = 0.45) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = GLASS
	mat.set_shader_parameter("tint", Color(color, 1.0))
	mat.set_shader_parameter("opacity", color.a)
	mat.set_shader_parameter("dirt_amount", dirt)
	return mat


static func window(color: Color, dirt: float = 0.45) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = WINDOW
	mat.set_shader_parameter("tint", color)
	mat.set_shader_parameter("dirt_amount", dirt)
	return mat


## Cert si el material es barreja amb el fons i, per tant, no es pot fusionar
## ni ha de projectar ombra.
static func is_transparent(mat: Material) -> bool:
	if mat is BaseMaterial3D:
		return (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
	return mat is ShaderMaterial and (mat as ShaderMaterial).shader == GLASS
