extends Node3D
## Interior de l'**Embaixada de la Confederació de l'Ebre** (antic Casino de
## Murcia), l'única illa Art Deco de Ciudad Caos: marbre negre, llautó daurat,
## marbre clar, laca, vellut i maragda. Saló principal de 24 × 20 m amb
## vestíbul, catifa, columnes, llums daurades, llotja de l'Embajadora, zona de
## seients i vitrines. Coordenades: X −12..12, Z −10..10, altura 7,2 m; la porta
## de sortida a l'Ensanche és al mur sud i el jugador arriba a (0, 0,2, 8,2).

const BUILDER_SCRIPT := preload("res://scripts/caos_ensanche_builder.gd")
const PBR_LIBRARY := preload("res://scripts/pbr_material_library.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const QUEST_TRIGGER := preload("res://scripts/quest_trigger.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")
const StaticBatcherScript := preload("res://scripts/static_batcher.gd")

const HALF_X := 12.0
const HALF_Z := 10.0
const WALL_H := 7.2
const WALL_T := 0.5
const DOOR_Z := 9.92
const DOOR_W := 2.4
const DOOR_H := 3.6
const DAIS_TOP := 0.18
## Llums de la sala. El marbre i la laca són quasi negres: calen fonts fortes a
## prop de cada mur perquè se'n llegeixi la forma.
const CHANDELIER_ENERGY: Array[float] = [9.0, 5.0]
## Part de l'aranya que il·lumina la boira: sencera, tapava l'emblema del fons.
const CHANDELIER_FOG := 0.35
const SCONCE_ENERGY := 9.0
const SCONCE_RANGE := 9.0
const DESK_ENERGY := 16.0
const COLUMN_ENERGY := 6.0
const COLUMN_RANGE := 8.0
## Alçada de la llanterna de les columnes a l'escala amb què s'hi posen.
const COLUMN_LANTERN_Y := 6.1
const COLUMNS: Array[Vector2] = [Vector2(-5.2, 4.8), Vector2(5.2, 4.8),
	Vector2(-5.2, -3.8), Vector2(5.2, -3.8)]
## To del marbre, el terra i la laca en aquest interior (l'exterior no canvia).
const MARBLE_TINT := Color(0.29, 0.285, 0.3)
const FLOOR_TINT := Color(0.2, 0.2, 0.21)
const CEILING_TINT := Color(0.16, 0.15, 0.145)

var _b
var _flicker: Array = []
var _lamp_positions: Array = []


func _ready() -> void:
	_b = BUILDER_SCRIPT.new(self)
	_build_shell()
	_build_ceiling()
	_build_decor()
	_build_props()
	_build_lights()
	_build_door()
	_build_quest_trigger()
	StaticBatcherScript.bake_deferred(self)


func _build_shell() -> void:
	var marble := _tinted("deco_marble", MARBLE_TINT)
	var gold: Material = _b.mat("deco_gold")
	var dark: Material = _b.mat("charcoal")
	var floor_mat := PBR_LIBRARY.make(&"marble")
	floor_mat.albedo_color = FLOOR_TINT
	floor_mat.roughness = 0.28
	floor_mat.uv1_scale = Vector3.ONE * 0.24
	# Terra de marbre negre (cara superior a Y = 0) i col·lisió.
	_b.add_mesh_box(Vector3(HALF_X * 2.0 + 1.2, 0.2, HALF_Z * 2.0 + 1.2),
		Vector3(0.0, -0.1, 0.0), floor_mat, Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(HALF_X * 2.0 + 1.2, 0.2, HALF_Z * 2.0 + 1.2),
		Vector3(0.0, -0.1, 0.0), 0.0, "ColisioTerraEmbajada")
	# Catifa vermella amb vores daurades (lleugerament per sobre del marbre).
	_b.add_mesh_box(Vector3(2.4, 0.018, 14.4), Vector3(0.0, 0.012, 2.0),
		_b.mat("deco_velvet"), Vector3.ZERO, self)
	for sx: float in [-1.25, 1.25]:
		_b.add_mesh_box(Vector3(0.1, 0.018, 14.4), Vector3(sx, 0.015, 2.0), gold,
			Vector3.ZERO, self)
	# Parets nord, est i oest.
	var len_x := HALF_X * 2.0 + WALL_T * 2.0
	var len_z := HALF_Z * 2.0 + WALL_T * 2.0
	_b.add_mesh_box(Vector3(len_x, WALL_H, WALL_T),
		Vector3(0.0, WALL_H * 0.5, -HALF_Z - WALL_T * 0.5), marble, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(WALL_T, WALL_H, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(HALF_X + WALL_T * 0.5, WALL_H * 0.5, 0.0), marble, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(WALL_T, WALL_H, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(-HALF_X - WALL_T * 0.5, WALL_H * 0.5, 0.0), marble, Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(len_x, WALL_H, WALL_T),
		Vector3(0.0, WALL_H * 0.5, -HALF_Z - WALL_T * 0.5), 0.0, "ColisioParetNordEmb")
	_b.add_collision_box(self, Vector3(WALL_T, WALL_H, len_z),
		Vector3(HALF_X + WALL_T * 0.5, WALL_H * 0.5, 0.0), 0.0, "ColisioParetEstEmb")
	_b.add_collision_box(self, Vector3(WALL_T, WALL_H, len_z),
		Vector3(-HALF_X - WALL_T * 0.5, WALL_H * 0.5, 0.0), 0.0, "ColisioParetOestEmb")
	# Paret sud amb obertura per a la porta.
	var side_w := HALF_X - DOOR_W * 0.5 + WALL_T * 0.5
	for side: float in [-1.0, 1.0]:
		var cx := side * (DOOR_W * 0.5 + side_w * 0.5)
		_b.add_mesh_box(Vector3(side_w, WALL_H, WALL_T),
			Vector3(cx, WALL_H * 0.5, HALF_Z + WALL_T * 0.5), marble,
			Vector3.ZERO, self)
		_b.add_collision_box(self, Vector3(side_w, WALL_H, WALL_T),
			Vector3(cx, WALL_H * 0.5, HALF_Z + WALL_T * 0.5), 0.0, "ColisioParetSudEmb")
	var lintel_h := WALL_H - DOOR_H
	_b.add_mesh_box(Vector3(DOOR_W + 0.2, lintel_h, WALL_T),
		Vector3(0.0, DOOR_H + lintel_h * 0.5, HALF_Z + WALL_T * 0.5), marble,
		Vector3.ZERO, self)
	_b.add_collision_box(self, Vector3(DOOR_W + 0.2, lintel_h, WALL_T),
		Vector3(0.0, DOOR_H + lintel_h * 0.5, HALF_Z + WALL_T * 0.5), 0.0,
		"ColisioLlindaSudEmb")
	# Buit fosc darrere la porta.
	_b.add_mesh_box(Vector3(DOOR_W + 0.2, DOOR_H + 0.1, 0.1),
		Vector3(0.0, DOOR_H * 0.5, HALF_Z + 0.16), dark, Vector3.ZERO, self)
	# Sòcols i cornises daurades a les parets.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.16, 0.16),
			Vector3(0.0, 0.18, side * (HALF_Z - 0.09)), gold, Vector3.ZERO, self)
		_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.2, 0.2),
			Vector3(0.0, WALL_H - 0.3, side * (HALF_Z - 0.11)), gold, Vector3.ZERO, self)
		_b.add_mesh_box(Vector3(0.16, 0.16, HALF_Z * 2.0),
			Vector3(side * (HALF_X - 0.09), 0.18, 0.0), gold, Vector3.ZERO, self)
		_b.add_mesh_box(Vector3(0.2, 0.2, HALF_Z * 2.0),
			Vector3(side * (HALF_X - 0.11), WALL_H - 0.3, 0.0), gold, Vector3.ZERO, self)


## Còpia d'un material del kit amb un altre to, només per a aquesta escena.
func _tinted(material_name: String, tint: Color) -> StandardMaterial3D:
	var material: StandardMaterial3D = _b.mat(material_name).duplicate()
	material.albedo_color = tint
	return material


func _build_ceiling() -> void:
	var dark := _tinted("deco_lacquer", CEILING_TINT)
	var gold: Material = _b.mat("deco_gold")
	_b.add_mesh_box(Vector3(HALF_X * 2.0 + WALL_T * 2.0, 0.2, HALF_Z * 2.0 + WALL_T * 2.0),
		Vector3(0.0, WALL_H + 0.1, 0.0), dark, Vector3.ZERO, self)
	# Bigues daurades de cassetonat (alçades diferents per evitar cares coplanars).
	for x: float in [-6.0, 0.0, 6.0]:
		_b.add_mesh_box(Vector3(0.26, 0.2, HALF_Z * 2.0),
			Vector3(x, WALL_H - 0.1, 0.0), gold, Vector3.ZERO, self)
	for z: float in [-5.0, 0.0, 5.0]:
		_b.add_mesh_box(Vector3(HALF_X * 2.0, 0.18, 0.24),
			Vector3(0.0, WALL_H - 0.13, z), gold, Vector3.ZERO, self)


func _build_decor() -> void:
	var gold: Material = _b.mat("deco_gold")
	var emerald: Material = _b.mat("deco_emerald")
	var light_marble: Material = _b.mat("deco_marble_light")
	# Panells de vellut maragda i pilastres daurades als murs laterals.
	for side: float in [-1.0, 1.0]:
		var wx := side * (HALF_X - 0.1)
		for pz: float in [-6.5, -1.5, 3.5]:
			_b.add_mesh_box(Vector3(0.12, 3.4, 2.4),
				Vector3(side * (HALF_X - 0.06), 3.65, pz), emerald, Vector3.ZERO, self)
			_b.add_mesh_box(Vector3(0.14, 0.1, 2.56),
				Vector3(side * (HALF_X - 0.07), 5.42, pz), gold, Vector3.ZERO, self)
			_b.add_mesh_box(Vector3(0.14, 0.1, 2.56),
				Vector3(side * (HALF_X - 0.07), 1.88, pz), gold, Vector3.ZERO, self)
		for pz: float in [-8.6, -4.0, 1.0, 6.0]:
			_b.add_mesh_box(Vector3(0.24, 6.45, 0.34),
				Vector3(side * (HALF_X - 0.12), 3.3, pz), gold, Vector3.ZERO, self)
	# Emblema Art Deco: sol ixent daurat al mur nord, darrere la taula.
	_add_round_window_like(Vector3(0.0, 4.85, -HALF_Z + 0.12), 1.55, gold, light_marble)
	# Marc de porta daurat i plafons daurats al mur sud.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.3, DOOR_H + 0.35, 0.4),
			Vector3(side * (DOOR_W * 0.5 + 0.16), (DOOR_H + 0.35) * 0.5, HALF_Z - 0.12),
			gold, Vector3.ZERO, self)
	_b.add_mesh_box(Vector3(DOOR_W + 0.62, 0.32, 0.42),
		Vector3(0.0, DOOR_H + 0.16, HALF_Z - 0.12), gold, Vector3.ZERO, self)
	# Tarima del fons (llotja de l'Embajadora) amb graons baixos.
	_b.add_mesh_box(Vector3(8.4, DAIS_TOP, 4.4), Vector3(0.0, DAIS_TOP * 0.5, -7.5),
		_tinted("deco_marble", MARBLE_TINT), Vector3.ZERO, self)
	for i in range(2):
		_b.add_mesh_box(Vector3(4.4 - float(i) * 0.5, 0.09, 0.55),
			Vector3(0.0, 0.045, -5.0 - float(i) * 0.55), gold, Vector3.ZERO, self)
	# Sòcol de llautó a la tarima.
	_b.add_mesh_box(Vector3(8.44, 0.12, 0.1), Vector3(0.0, DAIS_TOP, -5.28), gold,
		Vector3.ZERO, self)
	# Banderes vermelles i daurades flanquejant el sol ixent.
	for side: float in [-1.0, 1.0]:
		_b.add_mesh_box(Vector3(0.1, 4.4, 0.1),
			Vector3(side * 3.3, 4.7, -HALF_Z + 0.16), gold, Vector3.ZERO, self)
		_b.add_mesh_box(Vector3(0.9, 2.4, 0.05),
			Vector3(side * 2.78, 4.0, -HALF_Z + 0.2), _b.mat("deco_velvet"),
			Vector3.ZERO, self)


## Disc i raigs daurats per al sol ixent del mur nord (similar a l'exterior).
func _add_round_window_like(pos: Vector3, radius: float, gold: Material,
		inner: Material) -> void:
	var disc := MeshInstance3D.new()
	disc.mesh = MeshFactory.cylinder(radius * 0.42, 0.12, 24)
	disc.material_override = inner
	disc.position = pos + Vector3(0.0, 0.0, 0.02)
	disc.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	add_child(disc)
	var ring := MeshInstance3D.new()
	ring.mesh = MeshFactory.torus(radius * 0.78, radius, 32, 8)
	ring.material_override = gold
	ring.position = pos
	ring.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	add_child(ring)
	for i in range(12):
		var a := TAU * float(i) / 12.0
		_b.add_mesh_box(Vector3(radius * 1.15, 0.12, 0.1),
			pos + Vector3(cos(a) * radius * 1.3, sin(a) * radius * 1.3, 0.01),
			gold, Vector3(0.0, 0.0, a), self)


func _build_props() -> void:
	var props := Node3D.new()
	props.name = "MobiliariArtDeco"
	add_child(props)
	# Aranyes de sostre.
	for spec in [["AranyaEmbajadaA", 4.2], ["AranyaEmbajadaB", -2.2]]:
		var chandelier: Node3D = _b.mansion("chandelier",
			Vector3(0.0, 6.98, float(spec[1])), 0.0, 1.0, false, spec[0], props)
		# La llum surt de dins: si fes ombra, es taparia ella mateixa.
		for mesh in chandelier.find_children("*", "GeometryInstance3D", true, false):
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Columnes daurades/negres.
	for spot in COLUMNS:
		_b.mansion("column", Vector3(spot.x, 0.0, spot.y), 0.0,
			0.62, true, "ColumnaEmbajada", props)
	# Escriptori de l'Embajadora i cadira a la tarima.
	_b.mansion("desk", Vector3(0.0, DAIS_TOP, -7.15), 0.0, 1.0, true,
		"EscriptoriEmbajadora", props)
	_b.mansion("armchair", Vector3(0.0, DAIS_TOP, -8.55), 0.0, 1.0, false,
		"CadiraEmbajadora", props)
	# Zona de seients a ponent.
	_b.mansion("rug", Vector3(-7.6, 0.022, 1.2), 90.0, 1.4, false,
		"CatifaSalon", props)
	_b.mansion("sofa", Vector3(-9.0, 0.0, 1.2), 90.0, 1.0, true, "SofaEmbajada", props)
	_b.mansion("armchair", Vector3(-7.1, 0.0, -0.8), -90.0, 1.0, true,
		"ButacaEmbajadaA", props)
	_b.mansion("armchair", Vector3(-7.1, 0.0, 3.2), -90.0, 1.0, true,
		"ButacaEmbajadaB", props)
	_b.mansion("coffee_table", Vector3(-7.3, 0.0, 1.2), 0.0, 1.0, true,
		"TauletaSalon", props)
	# Vitrines i consola a llevant.
	_b.mansion("display", Vector3(11.0, 0.0, 2.2), -90.0, 1.0, true,
		"VitrinaEmbajada", props)
	_b.mansion("console", Vector3(11.0, 0.0, -4.6), -90.0, 1.0, true,
		"ConsolaEmbajada", props)
	_b.mansion("planter", Vector3(-8.9, 0.0, 8.3), 0.0, 1.0, true,
		"PlantaEmbajadaA", props)
	_b.mansion("planter", Vector3(8.9, 0.0, 8.3), 0.0, 1.0, true,
		"PlantaEmbajadaB", props)
	# Petits detalls daurats sobre la consola i l'escriptori.
	_b.mansion("books", Vector3(10.9, 0.83, -4.2), 25.0, 1.0, false,
		"LlibresEmbajada", props)


func _build_lights() -> void:
	# Llums principals de les aranyes.
	for i in range(2):
		var pos := Vector3(0.0, 5.2, 4.2 if i == 0 else -2.2)
		var light := OmniLight3D.new()
		light.name = "LlumAranyaEmbajada%d" % i
		light.position = pos
		light.light_color = Color(1.0, 0.76, 0.42)
		light.light_energy = CHANDELIER_ENERGY[i]
		light.light_volumetric_fog_energy = CHANDELIER_FOG
		light.omni_range = 18.0 if i == 0 else 15.0
		light.shadow_enabled = i == 0
		light.shadow_blur = 1.8
		add_child(light)
	# Llums daurats de paret (aplics baixos de llautó).
	var fixture_mat: Material = _b.mat("deco_gold_glow")
	for side: float in [-1.0, 1.0]:
		for pz: float in [-4.0, 4.5]:
			var fx := side * (HALF_X - 0.34)
			_b.add_mesh_box(Vector3(0.28, 0.62, 0.24), Vector3(fx, 3.5, pz),
				fixture_mat, Vector3.ZERO, self)
			var light := OmniLight3D.new()
			light.name = "LlumParetEmbajada"
			light.position = Vector3(side * (HALF_X - 0.95), 3.5, pz)
			light.light_color = Color(1.0, 0.72, 0.38)
			light.light_energy = SCONCE_ENERGY
			light.omni_range = SCONCE_RANGE
			light.shadow_enabled = false
			add_child(light)
	# Llanternes de les columnes: el vidre ja brillava, però no feia llum.
	for spot in COLUMNS:
		var lantern := OmniLight3D.new()
		lantern.name = "LlumColumnaEmbajada"
		lantern.position = Vector3(spot.x, COLUMN_LANTERN_Y, spot.y)
		lantern.light_color = Color(1.0, 0.74, 0.42)
		lantern.light_energy = COLUMN_ENERGY
		lantern.omni_range = COLUMN_RANGE
		lantern.shadow_enabled = false
		add_child(lantern)
	# Llum càlida de l'escriptori.
	var desk_light := SpotLight3D.new()
	desk_light.name = "FocEscriptoriEmbajada"
	# Des de davant i de dalt, perquè li toqui la cara a l'Embajadora.
	desk_light.position = Vector3(0.0, 6.4, -4.2)
	desk_light.rotation = Vector3(-atan2(5.0, 4.4), 0.0, 0.0)
	desk_light.light_color = Color(1.0, 0.8, 0.48)
	desk_light.light_energy = DESK_ENERGY
	desk_light.spot_range = 9.0
	desk_light.spot_angle = 42.0
	desk_light.shadow_enabled = false
	add_child(desk_light)


func _build_door() -> void:
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaEmbajada"
	door.width = DOOR_W
	door.height = DOOR_H
	door.position = Vector3(0.0, 1.8, DOOR_Z)
	door.panel_material = _b.mat("deco_lacquer")
	door.handle_material = _b.mat("deco_gold")
	door.scene_path = SceneTransitionsScript.scene_path("caos_ensanche")
	door.transition_title = "EL ENSANCHE"
	door.arrival_id = &"caos_ensanche_from_embajada"
	door.prompt_text = "Sortir a l'Ensanche [E]"
	add_child(door)


func _build_quest_trigger() -> void:
	var trigger = QUEST_TRIGGER.new()
	trigger.name = "AreaEmbajadaInterior"
	trigger.area_id = &"embaixada_cde_ciudad_caos"
	trigger.radius = 4.5
	trigger.position = Vector3(0.0, 1.5, 7.4)
	add_child(trigger)
