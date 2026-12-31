extends "res://scripts/factory_builder.gd"
## Paleta i peces base de la **Platja del Naufragi**.
##
## Hereta de `FactoryBuilder` (i, per tant, de `WorldBuilder`) les caixes,
## cilindres, col·lisions, llums i el parpelleig. Els assets de la zona
## (vaixell, far, caseta de la confraria, embarcador, contenidors, campament,
## vegetació...) són models GLB fets a Blender i es carreguen amb
## `MansionAssets.spawn_platja`; aquí només queden els materials del terreny,
## del mar, dels penya-segats i els rocs angulars de reserva.

const ROCK_ASSET := preload("res://scripts/rock_asset.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const SEA_SHADER := "res://shaders/sea_water.gdshader"

# --- Paleta de costa ---------------------------------------------------------
const ROCK := Color(0.36, 0.33, 0.29)
const ROCK_DARK := Color(0.23, 0.21, 0.19)
const ROCK_LIGHT := Color(0.46, 0.42, 0.36)
const ROCK_WET := Color(0.15, 0.14, 0.13)
const ALGAE := Color(0.13, 0.17, 0.10)
const FIRE_LIGHT := Color(1.0, 0.68, 0.36)
const RED_LIGHT := Color(0.95, 0.18, 0.10)


func _create_materials() -> void:
	# Terra: sorra, sorra humida i grava amb textures PBR reals.
	mats["sand"] = PBR_LIBRARY.make(&"coast_sand")
	mats["sand_dark"] = PBR_LIBRARY.make(&"coast_sand")
	(mats["sand_dark"] as StandardMaterial3D).albedo_color = Color(0.47, 0.39, 0.28)
	mats["sand_wet"] = PBR_LIBRARY.make(&"coast_sand_wet")
	mats["gravel"] = PBR_LIBRARY.make(&"coast_gravel")
	# Roca escanejada de Poly Haven (CC0) amb el relleu real.
	mats["rock"] = scanned_rock("boulder_01", Color(0.92, 0.88, 0.82), 1.6, 1505)
	mats["rock_dark"] = scanned_rock("boulder_01", Color(0.6, 0.57, 0.52), 1.6, 1506)
	mats["rock_light"] = scanned_rock("boulder_01", Color(1.0, 0.96, 0.9), 1.6, 1534)
	mats["rock_wet"] = scanned_rock("boulder_01", Color(0.44, 0.42, 0.4), 1.6, 1535)
	mats["algae"] = MaterialFactory.make_material(ALGAE, 0.88, 0.0, 0.7, 4.0, 1507)
	mats["concrete_dark"] = mats["rock_dark"]
	mats["brick_dark"] = mats["rock_dark"]
	mats["dark"] = MaterialFactory.make_material(Color(0.045, 0.045, 0.048), 0.88, 0.0, 0.3, 1.6, 1518)
	mats["white"] = MaterialFactory.make_material(Color(0.64, 0.63, 0.58), 0.82, 0.0, 0.5, 2.2, 1519)
	mats["sea"] = _sea_material()
	mats["lamp_red"] = emissive(RED_LIGHT, 1.6, 1528)
	mats["lamp"] = emissive(WARM_LIGHT, 2.2, 1527)


## Roca amb textures PBR escanejades de Poly Haven. Si l'asset no s'ha
## importat, torna a `MaterialFactory` per no trencar l'escena.
func scanned_rock(id: String, tint: Color, texture_scale: float, seed: int) -> StandardMaterial3D:
	var diff: Texture2D = load("res://assets/polyhaven/%s/textures/%s_diff_2k.jpg" % [id, id])
	if diff == null:
		return MaterialFactory.make_material(tint, 0.92, 0.0, 1.2, texture_scale, seed)
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = diff
	m.roughness = 1.0
	m.metallic = 0.0
	m.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	m.uv1_triplanar = true
	m.uv1_triplanar_sharpness = 2.0
	m.uv1_scale = Vector3.ONE * texture_scale
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	var norm: Texture2D = load("res://assets/polyhaven/%s/textures/%s_nor_gl_2k.jpg" % [id, id])
	if norm != null:
		m.normal_enabled = true
		m.normal_texture = norm
		m.normal_scale = 1.0
	# El mapa ARM empaqueta AO (R), roughness (G) i metall (B).
	var arm: Texture2D = load("res://assets/polyhaven/%s/textures/%s_arm_2k.jpg" % [id, id])
	if arm != null:
		m.roughness_texture = arm
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
		m.metallic_texture = arm
		m.metallic_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_BLUE
		m.ao_enabled = true
		m.ao_texture = arm
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	return m


## Mar amb shader d'onades, fresnel de posta de sol i escuma a la vorera.
func _sea_material() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.resource_name = "SeaWater"
	m.shader = load(SEA_SHADER) as Shader
	var noise := FastNoiseLite.new()
	noise.seed = 77
	noise.frequency = 0.022
	noise.fractal_octaves = 4
	var ripple := NoiseTexture2D.new()
	ripple.width = 256
	ripple.height = 256
	ripple.seamless = true
	ripple.as_normal_map = true
	ripple.bump_strength = 6.0
	ripple.generate_mipmaps = true
	ripple.noise = noise
	m.set_shader_parameter("ripple_tex", ripple)
	return m


# ============================================================================
#  Rocs angulars de reserva (penya-segats estrets i talussos)
# ============================================================================

## Roc irregular: un icosaedre desplaçat per soroll (angular, no una esfera)
## amb col·lisió de caixa. `tilt` inclina el roc per escarpament extra i `seed`
## fixa el relleu (per defecte, derivat de la posició perquè sigui estable).
func boulder(pos: Vector3, size: Vector3, yaw: float, parent: Node,
		material_name := "rock", tilt := Vector3.ZERO, seed := -1) -> StaticBody3D:
	if seed < 0:
		seed = int(round(abs(pos.x) * 7919.0 + abs(pos.z) * 104729.0 \
				+ size.y * 1543.0)) % 999983
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation.y = yaw
	parent.add_child(body)
	var mi := MeshInstance3D.new()
	mi.mesh = ROCK_ASSET.rock_mesh(seed)
	mi.material_override = mat(material_name)
	mi.scale = size * 0.5
	mi.position = Vector3(0.0, size.y * 0.42, 0.0)
	mi.rotation = tilt
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	body.add_child(mi)
	add_collision(body, Vector3(size.x * 0.8, size.y * 0.78, size.z * 0.8),
		Vector3(0.0, size.y * 0.4, 0.0))
	return body


# ============================================================================
#  Gravat pintat sobre els models
# ============================================================================

## Text pintat (sense tauler) per als noms del buc i dels rètols. Si es passa
## `rot` (per exemple un text estirat a terra), substitueix el gir `yaw`.
## Fa servir la textura de pintura envellida de `SignLibrary`; si falta, cau
## a la `Label3D` de sempre.
func stencil(text: String, pos: Vector3, yaw: float, size: int, parent: Node,
		color := Color(0.75, 0.73, 0.66), pixel_size := 0.012,
		rot := Vector3.ZERO) -> Node3D:
	var style := SignLibrary.style_for_painted(text)
	var holder := Node3D.new()
	holder.position = pos
	if rot != Vector3.ZERO:
		holder.rotation = rot
	else:
		holder.rotation.y = yaw
	parent.add_child(holder)
	var font_h := float(size) * pixel_size
	var face_h := maxf(0.05, font_h * 1.30)
	var face_w := face_h * maxf(0.2, SignLibrary.aspect_for(text, style))
	if SignLibrary.make_face(holder, text, Vector2(face_w, face_h), Vector3.ZERO, style,
			{"name": "Pintat"}):
		return holder
	holder.queue_free()
	var label := Label3D.new()
	label.shaded = true
	label.text = text
	label.font_size = size
	label.pixel_size = pixel_size
	label.modulate = color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = pos
	if rot != Vector3.ZERO:
		label.rotation = rot
	else:
		label.rotation.y = yaw
	label.outline_size = 0
	parent.add_child(label)
	return label
