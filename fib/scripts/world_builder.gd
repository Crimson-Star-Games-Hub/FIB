class_name WorldBuilder
extends RefCounted
## Primitives, materials i llums compartits pels constructors de món interiors.
##
## Els móns (`motel_builder.gd`, `sacred_builder.gd`, etc.) hereten aquesta
## classe per no duplicar els helpers de caixes, cilindres, col·lisions i
## parpelleig de llums. Les voltes de canó i els arcs també viuen aquí perquè
## els fan servir el clavegueram, l'església i les catacumbes.

var mats: Dictionary = {}
var flicker_lights: Array = []
var flicker_base: Array = []
var scene_root: Node3D


func _init(root: Node3D = null) -> void:
	scene_root = root


# --- Materials i primitives ---------------------------------------------------

func emissive(color: Color, energy: float, seed: int) -> StandardMaterial3D:
	var m := MaterialFactory.make_material(color, 0.3, 0.0, 0.2, 1.2, seed)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m


func mat(name: String) -> Material:
	return mats.get(name, mats.values()[0] if not mats.is_empty() else null) as Material


func mesh_box(size: Vector3, pos: Vector3, material: Material, rot := Vector3.ZERO,
		parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.box(size)
	mi.position = pos
	mi.rotation = rot
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var target: Node = parent if parent != null else scene_root
	target.add_child(mi)
	# Col·lisió automàtica per a la decoració que no penja d'un cos existent.
	# Els `solid_box` ja afegeixen el seu collider i les peces petites o planes
	# (catifes, marques, motllures primes) queden travessables.
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_box(target as Node3D, size, pos, rot)
	return mi


func mesh_cylinder(radius: float, height: float, pos: Vector3, material: Material,
		rot := Vector3.ZERO, parent: Node = null) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.cylinder(radius, height, 20)
	mi.position = pos
	mi.rotation = rot
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var target: Node = parent if parent != null else scene_root
	target.add_child(mi)
	if target is Node3D and not (target is CollisionObject3D):
		PropCollision.add_cylinder(target as Node3D, radius, height, pos, rot)
	return mi


func mesh_sphere(radius: float, pos: Vector3, material: Material,
		parent: Node = null, height := 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = MeshFactory.sphere(radius, radius * 2.0 * height, 16, 8)
	mi.position = pos
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	(parent if parent != null else scene_root).add_child(mi)
	return mi


func solid_box(size: Vector3, pos: Vector3, material: Material, rot := Vector3.ZERO,
		parent: Node = null) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation = rot
	(parent if parent != null else scene_root).add_child(body)
	add_collision(body, size)
	mesh_box(size, Vector3.ZERO, material, Vector3.ZERO, body)
	return body


## Cos de col·lisió sense malla: l'aspecte el posa un model de Blender.
func solid(size: Vector3, pos: Vector3, parent: Node, rot := Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation = rot
	parent.add_child(body)
	add_collision(body, size)
	return body


func add_collision(parent: Node3D, size: Vector3, pos := Vector3.ZERO) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = pos
	parent.add_child(shape)


func add_light(pos: Vector3, color: Color, energy: float, light_range: float,
		parent: Node = null, flicker := false) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.position = pos
	light.light_color = color
	light.light_energy = energy
	light.omni_range = light_range
	light.shadow_enabled = false
	(parent if parent != null else scene_root).add_child(light)
	if flicker:
		flicker_lights.append(light)
		flicker_base.append(energy)
	return light


## El món crida això cada fotograma per fer parpellejar els llums marcats.
func process_flicker() -> void:
	var t := float(Time.get_ticks_msec()) / 1000.0
	for i in range(flicker_lights.size()):
		var light := flicker_lights[i] as OmniLight3D
		if light == null:
			continue
		var base: float = flicker_base[i]
		var n := sin(t * (2.6 + float(i % 3)) + float(i) * 1.9)
		light.light_energy = base * clampf(0.68 + n * 0.32, 0.16, 1.0)


# --- Voltes i arcs (compartits) ----------------------------------------------

## Volta de canó a partir de faixes longitudinals. `box` és un `Callable` amb la
## signatura de `mesh_box` (mida, posició, material, rotació, pare).
static func barrel_vault(box: Callable, x_center: float, z0: float, z1: float,
		half_width: float, base_y: float, rise: float, mat_a: Material,
		mat_b: Material, parent: Node3D, segments := 9, thickness := 0.3) -> void:
	var length := z1 - z0
	var z_mid := (z0 + z1) * 0.5
	for i in range(segments):
		var a0 := PI * float(i) / float(segments)
		var a1 := PI * float(i + 1) / float(segments)
		var p0 := Vector2(half_width * cos(a0), rise * sin(a0))
		var p1 := Vector2(half_width * cos(a1), rise * sin(a1))
		var mid := (p0 + p1) * 0.5
		var seg_len := p0.distance_to(p1) + 0.08
		var angle := atan2(p1.y - p0.y, p1.x - p0.x)
		var mat := mat_a if i % 2 == 0 else mat_b
		box.call(Vector3(seg_len, thickness, length),
			Vector3(x_center + mid.x, base_y + mid.y, z_mid), mat,
			Vector3(0.0, 0.0, angle), parent)


## Nervi de reforç d'una volta de canó.
static func arch_rib(box: Callable, x_center: float, z: float, half_width: float,
		base_y: float, rise: float, material: Material, parent: Node3D,
		segments := 9, rib_thickness := 0.42, rib_depth := 0.55) -> void:
	for i in range(segments):
		var a0 := PI * float(i) / float(segments)
		var a1 := PI * float(i + 1) / float(segments)
		var p0 := Vector2(half_width * cos(a0), rise * sin(a0))
		var p1 := Vector2(half_width * cos(a1), rise * sin(a1))
		var mid := (p0 + p1) * 0.5
		var seg_len := p0.distance_to(p1) + 0.1
		var angle := atan2(p1.y - p0.y, p1.x - p0.x)
		box.call(Vector3(seg_len, rib_thickness, rib_depth),
			Vector3(x_center + mid.x, base_y + mid.y, z), material,
			Vector3(0.0, 0.0, angle), parent)


## Arcada en el pla YZ (arc que uneix dues columnes al llarg de Z).
static func arcade_arch(box: Callable, x: float, z_center: float, half_span: float,
		base_y: float, rise: float, thickness_x: float, material: Material,
		parent: Node3D, segments := 9, band_depth := 0.55) -> void:
	for i in range(segments):
		var a0 := PI * float(i) / float(segments)
		var a1 := PI * float(i + 1) / float(segments)
		var p0 := Vector2(half_span * cos(a0), rise * sin(a0))
		var p1 := Vector2(half_span * cos(a1), rise * sin(a1))
		var mid := (p0 + p1) * 0.5
		var dy := p1.y - p0.y
		var dz := p1.x - p0.x
		var seg_len := p0.distance_to(p1) + 0.08
		box.call(Vector3(thickness_x, seg_len, band_depth),
			Vector3(x, base_y + mid.y, z_center + mid.x), material,
			Vector3(atan2(dz, dy), 0.0, 0.0), parent)


## Arc transversal en el pla XY (arc que travessa la nau al llarg de X).
static func transverse_arch(box: Callable, z: float, x_center: float, half_span: float,
		base_y: float, rise: float, thickness_z: float, material: Material,
		parent: Node3D, segments := 9, band_depth := 0.55) -> void:
	for i in range(segments):
		var a0 := PI * float(i) / float(segments)
		var a1 := PI * float(i + 1) / float(segments)
		var p0 := Vector2(half_span * cos(a0), rise * sin(a0))
		var p1 := Vector2(half_span * cos(a1), rise * sin(a1))
		var mid := (p0 + p1) * 0.5
		var dx := p1.x - p0.x
		var dy := p1.y - p0.y
		var seg_len := p0.distance_to(p1) + 0.08
		box.call(Vector3(band_depth, seg_len, thickness_z),
			Vector3(x_center + mid.x, base_y + mid.y, z), material,
			Vector3(0.0, 0.0, atan2(-dx, dy)), parent)
