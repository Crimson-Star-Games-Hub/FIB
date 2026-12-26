extends Node3D
## Interior de l'**església catòlica de El Raso** — estètica Brutalista /
## Racionalista: caixa de formigó vist, nau alta amb claristori i claraboia
## lineal, naus laterals baixes, pòrtics de formigó en lloc d'arcs, vitralls
## estrets de colors, oculus i equipament litúrgic del kit de Blender.
##
## L'arquitectura viu a `scripts/church_shell.gd` i el mobiliari a
## `scripts/church_props.gd`; aquest fitxer orquestra el món i munta les portes
## de sortida (El Raso) i de les catacumbes.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt.

const DOOR_SCRIPT := preload("res://scripts/door.gd")
const ChurchShellScript := preload("res://scripts/church_shell.gd")
const ChurchPropsScript := preload("res://scripts/church_props.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const CATACOMB_DOOR_X := 4.0
const SANCTUARY_H := 0.60

var _shell: ChurchShell
var _props: ChurchProps
var _flicker_lights: Array = []
var _flicker_base: Array = []


func _ready() -> void:
	_shell = ChurchShellScript.new(self, _flicker_lights, _flicker_base)
	_props = ChurchPropsScript.new(self, _shell)
	_shell.build_floor()
	_build_outer_walls()
	_build_arcades()
	_shell.build_roofs()
	_build_apse()
	_shell.build_windows()
	_shell.build_details()
	_build_doors()
	_build_furniture()
	_build_lights()
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	# Espelmes de l'altar, llàntia del Santíssim i llum de l'entrada: parpelleig suau.
	var t := float(Time.get_ticks_msec()) / 1000.0
	for i in range(_flicker_lights.size()):
		var light := _flicker_lights[i] as Light3D
		if light == null:
			continue
		var base: float = _flicker_base[i]
		var n := sin(t * (5.0 + float(i % 4)) + float(i) * 1.7)
		n += sin(t * 13.0 + float(i) * 0.9) * 0.45
		light.light_energy = base * clampf(0.78 + n * 0.14, 0.40, 1.0)


# ============================================================================
#  Arquitectura (delegada a ChurchShell) i mobiliari (ChurchProps)
# ============================================================================

func _build_outer_walls() -> void:
	_shell.build_outer_walls()


func _build_arcades() -> void:
	_shell.build_arcades()


func _build_apse() -> void:
	_shell.build_sanctuary()


func _build_furniture() -> void:
	_props.build_all()


func _build_lights() -> void:
	_shell.build_lights()


# ============================================================================
#  Portes: sortida a El Raso (sud) i catacumbes (nord, darrere l'altar)
# ============================================================================

func _build_doors() -> void:
	var root := _node("Portes")
	# --- Porta de sortida a El Raso (sud) ---
	var post_h := ChurchShellScript.DOOR_H - 0.01
	_shell.mesh_box(Vector3(0.12, post_h, 0.22), Vector3(-1.42, 0.01 + post_h * 0.5, 15.71),
		_shell._steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(0.12, post_h, 0.22), Vector3(1.42, 0.01 + post_h * 0.5, 15.71),
		_shell._steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(2.92, 0.14, 0.18), Vector3(0.0, ChurchShellScript.DOOR_H + 0.06, 15.72),
		_shell._steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(2.9, 0.028, 0.30), Vector3(0.0, 0.016, 15.76),
		_shell._bronze_mat, Vector3.ZERO, root)
	var exit_door = DOOR_SCRIPT.new()
	exit_door.name = "PortaSortidaElRaso"
	exit_door.width = 2.7
	exit_door.height = 3.3
	# Centrada al pla del marc (brancals i llinda a z=15.71) perquè quedi
	# enrasada amb la cara interior del mur i no endinsada a l'obertura.
	exit_door.position = Vector3(0.0, 1.65, 15.72)
	exit_door.rotation.y = PI
	exit_door.panel_material = _shell._oak_mat
	exit_door.handle_material = _shell._bronze_mat
	exit_door.scene_path = SceneTransitionsScript.scene_path("raso")
	exit_door.transition_title = "EL RASO"
	exit_door.arrival_id = &"raso_from_esglesia"
	exit_door.prompt_text = "Sortir a El Raso [E]"
	root.add_child(exit_door)
	# --- Porta de les catacumbes (nord), sobre la plataforma ---
	var crypt_cy := SANCTUARY_H + 1.355
	for sx in [CATACOMB_DOOR_X - 1.14, CATACOMB_DOOR_X + 1.14]:
		_shell.mesh_box(Vector3(0.09, 2.7, 0.22), Vector3(sx, crypt_cy, -15.70),
			_shell._steel_dark_mat, Vector3.ZERO, root)
	_shell.mesh_box(Vector3(2.37, 0.12, 0.22), Vector3(CATACOMB_DOOR_X, SANCTUARY_H + 2.765, -15.70),
		_shell._steel_dark_mat, Vector3.ZERO, root)
	var crypt_door = DOOR_SCRIPT.new()
	crypt_door.name = "PortaCatacumbes"
	crypt_door.width = 2.2
	crypt_door.height = 2.6
	# Al pla del marc de la paret nord (brancals a z=-15.70).
	crypt_door.position = Vector3(CATACOMB_DOOR_X, SANCTUARY_H + 1.3, -15.70)
	crypt_door.rotation.y = PI
	crypt_door.panel_material = _shell._oak_mat
	crypt_door.handle_material = _shell._iron_mat
	crypt_door.scene_path = SceneTransitionsScript.scene_path("catacumbes")
	crypt_door.transition_title = "CATACUMBES DE EL RASO"
	crypt_door.arrival_id = &"catacumbes_from_esglesia"
	crypt_door.prompt_text = "Baixar a les catacumbes [E]"
	root.add_child(crypt_door)


func _node(node_name: String) -> Node3D:
	var node := Node3D.new()
	node.name = node_name
	add_child(node)
	return node
