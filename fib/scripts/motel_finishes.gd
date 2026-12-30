class_name MotelFinishes
extends RefCounted
## Acabats de l'interior del motel: papers pintats, moqueta d'hotel, teca,
## terratzo i guix. Les plantes són models (`RB_MotelInsideA/B`); aquí se'ls
## donen els materials i els paviments.


static func shell_materials() -> Dictionary:
	return {
		"MAT_InnWall": wall(),
		"MAT_InnCeiling": TownHallFinishes.plaster("MAT_InnCeiling", Color(0.70, 0.665, 0.58), 0.45),
		"MAT_InnTrim": TownHallFinishes.plaster("MAT_InnTrim", Color(0.68, 0.63, 0.52), 0.6),
		"MAT_InnWood": HeroMaterialLibrary.get_material("MAT_FnTeak"),
		"MAT_InnBoards": boards(),
		"MAT_InnBeam": HeroMaterialLibrary.get_material("MAT_FnWalnut"),
		"MAT_InnPaperOvals": paper("ovals"),
		"MAT_InnPaperStripes": paper("stripes"),
		"MAT_InnPaperFlora": paper("flora"),
	}


## Pintura de crema torrada dels espais comuns, que s'obre i ensenya el guix.
static func wall() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_InnWall", {
		"layer": "plaster001", "layer_amount": 0.94, "layer_tint": Color(0.66, 0.59, 0.45), "layer_scale": 0.34,
		"folder": "plaster003", "tint": Color(0.62, 0.56, 0.45), "roughness": 0.88, "uv_scale": 0.5, "normal": 0.9,
		"edge_strength": 0.0, "streak_noise": true, "streak": 0.32, "grime_color": Color(0.16, 0.12, 0.075),
		"grime_amount": 0.45, "variation": 0.14, "low_damp": 0.0})


## Paper pintat vell, amb taques i algun estrip per on es veu el guix.
static func paper(kind: String) -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_InnPaper" + kind, {
		"layer": "paper" + kind, "layer_amount": 0.92, "layer_tint": Color(0.70, 0.71, 0.70), "layer_scale": 1.18,
		"folder": "plaster003", "tint": Color(0.60, 0.54, 0.44), "roughness": 0.86, "uv_scale": 0.5, "normal": 0.6,
		"edge_strength": 0.0, "streak_noise": true, "streak": 0.36, "grime_color": Color(0.17, 0.12, 0.07),
		"grime_amount": 0.45, "variation": 0.14, "low_damp": 0.0})


static func boards() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_InnBoards", {
		"folder": "wood060", "tint": Color(0.32, 0.215, 0.125), "roughness": 0.50, "uv_scale": 0.55, "normal": 0.5,
		"edge_strength": 0.25, "edge_color": Color(0.50, 0.33, 0.19), "edge_roughness": 0.6, "streak": 0.0,
		"grime_color": Color(0.06, 0.04, 0.025), "grime_amount": 0.5, "variation": 0.18, "low_damp": 0.0})


static func carpet() -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_InnCarpet", {
		"folder": "carpetmotel", "tint": Color(0.84, 0.90, 0.90), "roughness": 0.97, "uv_scale": 0.80, "normal": 0.8,
		"edge_strength": 0.0, "streak": 0.0, "grime_color": Color(0.10, 0.08, 0.06), "grime_amount": 0.55,
		"variation": 0.22, "low_damp": 0.0})


## Moqueta llisa de les habitacions, del color del cobrellit.
static func plain_carpet(color: Color) -> ShaderMaterial:
	return PbrShaderMaterial.make("MAT_InnCarpetPlain", {
		"folder": "fabric019", "tint": color, "roughness": 0.97, "uv_scale": 1.3, "normal": 1.1,
		"edge_strength": 0.0, "streak": 0.0, "grime_color": Color(0.09, 0.07, 0.05), "grime_amount": 0.6,
		"variation": 0.28, "low_damp": 0.0})


## Terratzo de la recepció amb junta de llautó.
static func terrazzo() -> ShaderMaterial:
	return CasaRasoFinishes.tiles("terrazzo005", Vector2(1.17, 1.17),
		[Color(0.47, 0.425, 0.345), Color(0.40, 0.355, 0.28), Color(0.40, 0.355, 0.28)],
		{"pattern": 4, "grain_amount": 0.55, "tex_scale": 2.4, "gloss": 0.72, "wear": 0.4, "dirt_amount": 0.5,
		"broken_amount": 0.004, "joint": 0.0035, "joint_color": Color(0.42, 0.30, 0.13)})


static func apply(node: Node) -> void:
	CasaRasoFinishes.apply(node, shell_materials())


## La finestra va encastada al gruix de la paret: per a les auditories és part de
## l'edifici, com la closca, i no un moble que s'hi hagi ficat.
static func embed(piece: Node3D) -> void:
	if piece == null:
		return
	piece.remove_meta(&"fib_asset")
	piece.set_meta(&"fib_envelope", true)
