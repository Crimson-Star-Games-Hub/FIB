extends Node3D
## Gàbia de ferro de l'Almacén, amb una porta que s'obre quan el jugador
## allibera el Preso. Oberta, s'hi pot entrar i sortir.

const FREED_FLAG := "estacion_preso_alliberat"

const X0 := 7.2
const X1 := 10.8
const Z0 := 4.2
const Z1 := 7.4
const HEIGHT := 3.2
const BASE_HEIGHT := 0.18
const WALL := 0.12
## Obertura de la porta a la cara oest.
const DOOR_Z0 := 5.82
const DOOR_Z1 := 7.08
const OPEN_ANGLE := 1.75
const OPEN_TIME := 0.9

var _hinge: Node3D
var _door_body: StaticBody3D


func build(b) -> void:
	var steel: Material = b.mat("steel")
	var cx := (X0 + X1) * 0.5
	var cz := (Z0 + Z1) * 0.5
	var w := X1 - X0
	var d := Z1 - Z0
	var base_size := Vector3(w + 0.2, BASE_HEIGHT, d + 0.2)
	b.add_mesh_box(base_size, Vector3(cx, BASE_HEIGHT * 0.5, cz), b.mat("concrete_soot"),
		Vector3.ZERO, self)
	b.add_collision_box(self, base_size, Vector3(cx, BASE_HEIGHT * 0.5, cz), 0.0,
		"ColisioBaseJaula")
	_hinge = Node3D.new()
	_hinge.name = "PortaJaula"
	_hinge.position = Vector3(X0, 0.0, DOOR_Z0)
	add_child(_hinge)
	# Barrots a les cares oest i nord (visibles des del passadís). Els que
	# cauen a l'obertura són de la porta.
	for i in range(8):
		var bz := Z0 + 0.2 + float(i) * ((d - 0.4) / 7.0)
		var in_door := bz > DOOR_Z0 and bz < DOOR_Z1
		b.add_mesh_cylinder(0.045, 3.1,
			Vector3(0.0, 1.73, bz - DOOR_Z0) if in_door else Vector3(X0, 1.73, bz), steel,
			Vector3.ZERO, _hinge if in_door else self)
		b.add_mesh_cylinder(0.045, 3.1,
			Vector3(X0 + 0.2 + float(i) * ((w - 0.4) / 7.0), 1.73, Z0), steel, Vector3.ZERO, self)
	for y: float in [0.35, 3.25]:
		b.add_mesh_box(Vector3(w, 0.1, 0.1), Vector3(cx, y, Z0), steel, Vector3.ZERO, self)
	b.add_mesh_box(Vector3(0.1, 0.1, d), Vector3(X0, 3.25, cz), steel, Vector3.ZERO, self)
	b.add_mesh_box(Vector3(0.1, 0.1, DOOR_Z0 - Z0), Vector3(X0, 0.35, (Z0 + DOOR_Z0) * 0.5),
		steel, Vector3.ZERO, self)
	b.add_mesh_box(Vector3(0.1, 0.1, Z1 - DOOR_Z1), Vector3(X0, 0.35, (Z1 + DOOR_Z1) * 0.5),
		steel, Vector3.ZERO, self)
	# Planxa de la porta, una mica cap enfora dels barrots.
	b.add_mesh_box(Vector3(0.08, 2.4, DOOR_Z1 - DOOR_Z0 - 0.04),
		Vector3(-0.02, 1.85, (DOOR_Z1 - DOOR_Z0) * 0.5), b.mat("charcoal"), Vector3.ZERO, _hinge)
	# Col·lisions: quatre cares amb el pas de la porta a part.
	_wall(b, Vector3(cx, 0.0, Z0), Vector3(w, 0.0, WALL), "Nord")
	_wall(b, Vector3(cx, 0.0, Z1), Vector3(w, 0.0, WALL), "Sud")
	_wall(b, Vector3(X1, 0.0, cz), Vector3(WALL, 0.0, d), "Est")
	_wall(b, Vector3(X0, 0.0, (Z0 + DOOR_Z0) * 0.5), Vector3(WALL, 0.0, DOOR_Z0 - Z0), "OestA")
	_wall(b, Vector3(X0, 0.0, (Z1 + DOOR_Z1) * 0.5), Vector3(WALL, 0.0, Z1 - DOOR_Z1), "OestB")
	_door_body = _wall(b, Vector3(X0, 0.0, (DOOR_Z0 + DOOR_Z1) * 0.5),
		Vector3(WALL, 0.0, DOOR_Z1 - DOOR_Z0), "Porta")
	if DialogueManager.get_flag(FREED_FLAG, false):
		open(false)
	elif not DialogueManager.flag_changed.is_connected(_on_flag_changed):
		DialogueManager.flag_changed.connect(_on_flag_changed)


func is_open() -> bool:
	return _door_body == null


func open(animated := true) -> void:
	if is_open():
		return
	_door_body.queue_free()
	_door_body = null
	if animated and is_inside_tree():
		create_tween().tween_property(_hinge, "rotation:y", -OPEN_ANGLE, OPEN_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	else:
		_hinge.rotation.y = -OPEN_ANGLE


func _wall(b, at: Vector3, size: Vector3, tag: String) -> StaticBody3D:
	return b.add_collision_box(self, Vector3(size.x, HEIGHT, size.z),
		at + Vector3(0.0, HEIGHT * 0.5, 0.0), 0.0, "ColisioJaula" + tag) as StaticBody3D


func _on_flag_changed(flag: String, value: Variant) -> void:
	if flag == FREED_FLAG and bool(value):
		open()
