extends RefCounted
## Passadís cobert entre dos districtes de Ciudad Caos: parets de bloc, sostre de xapa i dues girades.
##
## Els dos districtes el construeixen sencer i exactament igual girat 180°, textures incloses: qui hi passa
## no nota que al mig ha canviat de món. Per això els materials van amb UV i no en triplanar de món, i tot
## es fa dues vegades, a cada costat del centre.
##
## Eixos locals: X la dreta de qui surt, -Z cap enfora.

const UNIONS := preload("res://scripts/caos_unions.gd")
const MATERIALS := preload("res://scripts/caos_facade_materials.gd")
const MESH := preload("res://scripts/caos_facade_mesh.gd")
const SCRAP := preload("res://scripts/caos_scrap.gd")
const PBR := preload("res://scripts/pbr_material_library.gd")
const EXIT := preload("res://scripts/ciutats/seamless_exit.gd")
const UNIO := preload("res://scripts/ciutats/districte_unio.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

## Mitja llargada, del centre a cada boca.
const LONG := 8.8
## El passadís fa `OUTER - INNER` d'ample i els dos trams queden separats per un envà.
const INNER := 1.5
const OUTER := 4.1
const THICK := 0.25
const HEIGHT := 3.0
const ROOF := 0.10
## Per damunt de les voreres i els rails que hi entren.
const FLOOR_Y := 0.09
## La tanca que omple el que queda fins als edificis.
const FILL_HEIGHT := 4.5
const LIGHT_COLOR := Color(1.0, 0.74, 0.44)
const LIGHT_ENERGY := 1.5
const LIGHT_RANGE := 6.5
const EXIT_SIZE := Vector3(1.0, 3.0, 3.0)
const BLOCK := Color(0.60, 0.56, 0.50)
const PLASTER := Color(0.55, 0.50, 0.41)
const CONCRETE := Color(0.46, 0.45, 0.42)

static var _mats: Dictionary = {}

var _b
var _node: Node3D
var _solid: StaticBody3D
var _tools: Dictionary = {}


static func build(world: Node3D, builder, id: String) -> void:
	for pas: Dictionary in UNIONS.PASSOS.get(id, []):
		var work := new()
		work._b = builder
		work._pas(world, id, pas)


func _pas(world: Node3D, id: String, pas: Dictionary) -> void:
	_node = Node3D.new()
	_node.name = "Pas_%s" % pas["a"]
	# No es fusiona: el fusionador barrejaria els vèrtexs de tots dos costats amb els del carrer.
	_node.set_meta(StaticBatcher.KEEP_META, true)
	_node.transform = Transform3D(Basis(UNIONS.dreta(pas), Vector3.UP, -(pas["cap"] as Vector3)), pas["at"])
	world.add_child(_node)
	_solid = StaticBody3D.new()
	_solid.name = "ColisioPas"
	_node.add_child(_solid)
	_corridor()
	_fill(float(pas["buit"]) * 0.5)
	_lights()
	_commit()
	_exit(world, id, pas)


## Mig passadís; `_slab` en fa l'altre mig.
func _corridor() -> void:
	# Del centre (z negativa és enfora): el tram d'entrada és a la dreta i a z positiva.
	var long := LONG + INNER + THICK
	_slab(&"bloc", Vector3(OUTER + THICK * 0.5, HEIGHT * 0.5, (LONG - INNER - THICK) * 0.5), Vector3(THICK, HEIGHT, long), BLOCK)
	_slab(&"bloc", Vector3((OUTER - INNER) * 0.5, HEIGHT * 0.5, -INNER - THICK * 0.5), Vector3(OUTER + INNER, HEIGHT, THICK), BLOCK)
	_slab(&"bloc", Vector3(INNER - THICK * 0.5, HEIGHT * 0.5, (LONG + INNER + THICK) * 0.5), Vector3(THICK, HEIGHT, LONG - INNER - THICK), BLOCK)
	# Terra i sostre, encastats a les parets.
	var mid := (INNER + OUTER) * 0.5
	var wide := OUTER - INNER + THICK * 1.2
	_slab(&"formigo", Vector3(mid, FLOOR_Y - 0.1, (LONG + INNER) * 0.5), Vector3(wide, 0.2, LONG - INNER), CONCRETE)
	_slab(&"formigo", Vector3(OUTER * 0.5, FLOOR_Y - 0.1, 0.0), Vector3(OUTER + THICK * 0.6, 0.2, INNER * 2.0 + 0.1), CONCRETE)
	_slab(&"formigo", Vector3(mid, HEIGHT + ROOF * 0.5, (LONG - INNER - THICK) * 0.5), Vector3(wide + THICK * 0.9, ROOF, long), CONCRETE.darkened(0.25))
	_slab(&"formigo", Vector3(INNER * 0.5, HEIGHT + ROOF * 0.5 - 0.004, 0.0), Vector3(INNER + 0.06, ROOF, (INNER + THICK) * 2.0), CONCRETE.darkened(0.25))
	# La boca de l'altre districte, tapada: des d'aquí no s'hi arriba mai.
	_box(&"bloc", Transform3D.IDENTITY, Vector3(-mid, HEIGHT * 0.5 - 0.02, -LONG - THICK * 0.5 + 0.02), Vector3(OUTER - INNER + THICK * 2.0 - 0.06, HEIGHT, THICK), BLOCK.darkened(0.6))
	# Bigues de fusta i la seva tornapunta, cada dos metres.
	for i in 4:
		var z := LONG - 0.7 - i * 2.0
		_slab(&"fusta", Vector3(mid, HEIGHT - 0.09, z), Vector3(wide - 0.04, 0.18, 0.13), SCRAP.WOOD.lightened(0.15), false)
		_slab(&"fusta", Vector3(OUTER - 0.06, HEIGHT * 0.5 - 0.05, z), Vector3(0.12, HEIGHT - 0.1, 0.14), SCRAP.WOOD.lightened(0.08), false)
	# Arrambador de planxa on la gent es repenja, al tram del mig.
	_slab(&"xapa", Vector3(1.6, 0.62, -INNER + 0.012), Vector3(3.6, 1.1, 0.024), SCRAP.SHEETS[1], false)


## La tàpia fins als edificis, només al costat d'aquest districte, apedaçada amb planxes.
func _fill(half: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 417
	var z := LONG - THICK * 0.5 - 0.03
	var left := -half
	var right := half
	for span: Array in [[left, INNER - THICK + 0.03], [OUTER + THICK - 0.03, right]]:
		var width: float = span[1] - span[0]
		if width > 0.1:
			_box(&"bloc", Transform3D.IDENTITY, Vector3((span[0] + span[1]) * 0.5, FILL_HEIGHT * 0.5 - 0.1, z), Vector3(width, FILL_HEIGHT + 0.2, THICK), PLASTER)
	var over := FILL_HEIGHT - HEIGHT - ROOF
	_box(&"bloc", Transform3D.IDENTITY, Vector3((INNER + OUTER) * 0.5, FILL_HEIGHT - over * 0.5, z), Vector3(OUTER - INNER + THICK * 2.0 - 0.06, over, THICK), PLASTER)
	var mesh = MESH.new(_node, "Planxes", MATERIALS.pieces())
	_sheets(mesh, rng, left, right, FILL_HEIGHT, z, Vector2(INNER - 0.5, OUTER + 0.5))
	# Marc de la boca, d'acer, i la barra de dalt amb filferro.
	for side: float in [INNER + 0.02, OUTER - 0.02]:
		mesh.box(&"metall", Vector3(side, HEIGHT * 0.5, LONG + 0.06), Vector3(0.14, HEIGHT, 0.18), SCRAP.STEEL)
	mesh.box(&"metall", Vector3((INNER + OUTER) * 0.5, HEIGHT - 0.02, LONG + 0.07), Vector3(OUTER - INNER + 0.3, 0.2, 0.2), SCRAP.STEEL)
	_wire(mesh, left, right, FILL_HEIGHT, z)
	mesh.commit()


## Planxes que apedacen una tàpia de `left` a `right`, fora del forat `gap`.
func _sheets(mesh, rng: RandomNumberGenerator, left: float, right: float, tall: float, z: float, gap: Vector2) -> void:
	var face := z + THICK * 0.5 + 0.05
	var x := left + 0.4
	while x < right - 1.2:
		var w := rng.randf_range(0.9, 2.1)
		var h := rng.randf_range(1.5, 2.9) * tall / FILL_HEIGHT
		var low := rng.randf_range(0.02, tall - h - 0.1)
		if (x + w < gap.x or x > gap.y) and x + w < right:
			SCRAP.sheet(mesh, Vector3(x, low, face), Vector3(x + w, low + rng.randf_range(-0.08, 0.08), face), Vector3(rng.randf_range(-0.12, 0.12), h, 0.0), SCRAP.SHEETS[rng.randi() % SCRAP.SHEETS.size()])
		x += w + rng.randf_range(0.3, 1.6)


## Filferro i els seus pals, damunt d'una tàpia.
func _wire(mesh, left: float, right: float, tall: float, z: float) -> void:
	for row in 3:
		var y := tall + 0.14 + row * 0.16
		mesh.rod(&"metall", Vector3(left, y, z), Vector3(right, y, z), 0.008, Color(0.16, 0.12, 0.10), 3)
	var posts := maxi(1, roundi((right - left) / 2.4))
	for i in posts + 1:
		var px := lerpf(left + 0.1, right - 0.1, float(i) / posts)
		mesh.rod(&"metall", Vector3(px, tall - 0.05, z), Vector3(px, tall + 0.55, z), 0.02, SCRAP.STEEL, 5)


## Bombetes penjades: sempre enceses, que a dins no hi entra el dia.
func _lights() -> void:
	var mesh = MESH.new(_node, "Bombetes", MATERIALS.pieces())
	var mid := (INNER + OUTER) * 0.5
	for turn: float in [0.0, PI]:
		var half := Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO)
		SCRAP.bulbs(mesh, half * Vector3(mid, HEIGHT - 0.2, LONG - 0.6), half * Vector3(mid, HEIGHT - 0.2, 0.2), 0.16, 2.3)
		_lamp(half * Vector3(mid, HEIGHT - 0.5, LONG * 0.55))
	_lamp(Vector3(0.0, HEIGHT - 0.5, 0.0))
	mesh.commit()


func _lamp(at: Vector3) -> void:
	var lamp := OmniLight3D.new()
	lamp.name = "LlumPas"
	lamp.position = at
	lamp.light_color = LIGHT_COLOR
	lamp.light_energy = LIGHT_ENERGY
	lamp.omni_range = LIGHT_RANGE
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 26.0
	lamp.distance_fade_length = 6.0
	_node.add_child(lamp)


func _exit(world: Node3D, id: String, pas: Dictionary) -> void:
	var exit := EXIT.new()
	exit.name = pas["node"]
	exit.scene_path = SceneTransitionsScript.scene_path(pas["a"])
	exit.transition_title = pas["title"]
	exit.arrival_id = pas["arrival"]
	exit.size = EXIT_SIZE
	exit.position = Vector3(-1.0, EXIT_SIZE.y * 0.5, 0.0)
	for link: Dictionary in UNIO.links(id):
		if link["id"] == pas["a"]:
			exit.unio = link
	_node.add_child(exit)


## Una peça i la seva bessona a l'altra banda del centre.
func _slab(key: StringName, center: Vector3, size: Vector3, color: Color, solid := true) -> void:
	for turn: float in [0.0, PI]:
		_box(key, Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO), center, size, color, solid)


## Caixa amb UV en metres, perquè la textura quedi igual vista des dels dos districtes.
func _box(key: StringName, turn: Transform3D, center: Vector3, size: Vector3, color: Color, solid := true) -> void:
	if not _tools.has(key):
		_tools[key] = SurfaceTool.new()
		(_tools[key] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
	var st: SurfaceTool = _tools[key]
	var h := size * 0.5
	for f: Array in [[Vector3.RIGHT, Vector3.FORWARD, Vector3.UP], [Vector3.LEFT, Vector3.BACK, Vector3.UP], [Vector3.BACK, Vector3.RIGHT, Vector3.UP],
			[Vector3.FORWARD, Vector3.LEFT, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.FORWARD], [Vector3.DOWN, Vector3.RIGHT, Vector3.BACK]]:
		var out: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var o := center + out * absf(out.dot(h))
		var hu := u * absf(u.dot(h))
		var hv := v * absf(v.dot(h))
		for k: int in [0, 3, 2, 0, 2, 1]:
			var p: Vector3 = [o - hu - hv, o + hu - hv, o + hu + hv, o - hu + hv][k]
			st.set_normal(turn.basis * out)
			st.set_color(color)
			st.set_uv(Vector2(p.dot(u), -p.dot(v)))
			st.add_vertex(turn * p)
	if not solid:
		return
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.transform = turn * Transform3D(Basis.IDENTITY, center)
	_solid.add_child(shape)


func _commit() -> void:
	for key: StringName in _tools:
		var st: SurfaceTool = _tools[key]
		st.generate_tangents()
		var mi := MeshInstance3D.new()
		mi.name = "Pas_%s" % key
		mi.mesh = st.commit()
		mi.material_override = _material(key)
		_node.add_child(mi)


static func _material(key: StringName) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var mat := PBR.make({&"bloc": &"concrete", &"formigo": &"concrete_dark", &"fusta": &"plywood", &"xapa": &"rust"}[key])
	mat.uv1_triplanar = false
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.albedo_color = Color.WHITE.lerp(mat.albedo_color, 0.35)
	mat.resource_name = "MAT_CaosPas_%s" % key
	_mats[key] = mat
	return mat
