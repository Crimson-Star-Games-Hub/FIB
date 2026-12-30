extends Node3D
## **Interiors de les tres fàbriques bessones** del polígon industrial de
## El Raso. Les tres naus comparteixen la mateixa planta (`FactoryLayout`):
## entrada al nord-oest, oficina, vestidor, moll de càrrega, sala tècnica i la
## gran nau de producció. El que canvia és el tema (`theme`):
##   - `conserves` → Conserves del Mar: cintes, autoclau i cambra freda.
##   - `hierros`   → Hierros del Mar: forja, premsa i tall de ferro.
##   - `textiles`  → Textiles Ruiz: telers, tintoreria i teulada esfondrada.
##
## Estil **Brutalista/Racionalista**: formigó vist, totxo, coberta en dent de
## serra, encavallades d'acer i serveis exposats. L'arquitectura viu a
## `factory_shell.gd`; el mobiliari comú a `factory_common_props.gd` i cada
## producció al seu `factory_theme_*.gd`, tots amb assets de Blender
## (`FactoryAssets`). Aquest fitxer només orquestra, obre la porta de sortida,
## posa la llum ambient i fa parpellejar les llums.
##
## L'entrada des de El Raso és la porta de la façana nord (X = −11,5). La
## sortida torna al poble amb l'arribada declarada a `SceneTransitions`.

const FactoryShellScript := preload("res://scripts/factory_shell.gd")
const FactoryCommonPropsScript := preload("res://scripts/factory_common_props.gd")
const FactoryWearScript := preload("res://scripts/factory_wear.gd")
const ConservesScript := preload("res://scripts/factory_theme_conserves.gd")
const HierrosScript := preload("res://scripts/factory_theme_hierros.gd")
const TextilesScript := preload("res://scripts/factory_theme_textiles.gd")
const FactoryRewardsScript := preload("res://scripts/factory_rewards.gd")
const DOOR_SCRIPT := preload("res://scripts/door.gd")
const SceneTransitionsScript := preload("res://scripts/scene_transitions.gd")

const X_HALF := FactoryLayout.X_HALF
const Z_HALF := FactoryLayout.Z_HALF
const FLOOR_H := FactoryLayout.FLOOR_H
const WALL_T := FactoryLayout.WALL_T
const SERVICE_Z := FactoryLayout.SERVICE_Z
const ENTRANCE_X := FactoryLayout.ENTRANCE_X
const DOOR_W := FactoryLayout.DOOR_W
const DOCK_W := FactoryLayout.DOCK_W
const DOCK_H := FactoryLayout.DOCK_H
const INNER_DOOR_W := FactoryLayout.INNER_DOOR_W
const INNER_DOOR_H := FactoryLayout.INNER_DOOR_H
const OFFICE_X := FactoryLayout.OFFICE_X
const VESTIDOR_X := FactoryLayout.VESTIDOR_X
const TECH_X := FactoryLayout.TECH_X
const OFFICE_DOOR_X := FactoryLayout.OFFICE_DOOR_X
const VESTIDOR_DOOR_X := FactoryLayout.VESTIDOR_DOOR_X
const TECH_DOOR_X := FactoryLayout.TECH_DOOR_X

## Sol baix de llevant: creua els vidres i cau a mitja nau.
const SUN_ANGLE := Vector3(-42.0, 68.0, 0.0)
const SUN_ENERGY := 2.6
const SKY_ENERGY := 3.2

@export_enum("conserves", "hierros", "textiles") var theme: String = "conserves"

var _shell: FactoryShell
var _props: Node3D


func _ready() -> void:
	if not FactoryLayout.THEMES.has(theme):
		theme = "conserves"
	_shell = FactoryShellScript.new(self, theme)
	_props = Node3D.new()
	_props.name = "Mobiliari"
	add_child(_props)
	_build_shell()
	_build_doors()
	_build_common_props()
	_build_theme_props()
	FactoryRewardsScript.build(theme, _props)
	_build_wear()
	_build_ambient_lights()
	preload("res://scripts/static_batcher.gd").bake_deferred(self)


func _process(_delta: float) -> void:
	if _shell != null:
		_shell.process_flicker()


func _mat(name: String) -> Material:
	return _shell.mat(name)


func _build_theme_props() -> void:
	match theme:
		"hierros":
			var hierros = HierrosScript.new(_shell)
			hierros.build(_props)
		"textiles":
			var textiles = TextilesScript.new(_shell)
			textiles.build(_props)
		_:
			var conserves = ConservesScript.new(_shell)
			conserves.build(_props)


# ============================================================================
#  Estructura (delegada a FactoryShell)
# ============================================================================

func _build_shell() -> void:
	_build_floor()
	_build_outer_walls()
	_build_service_walls()
	_build_roof()
	_shell.build_service_ceilings()
	_shell.build_signs()


func _build_floor() -> void:
	_shell.build_floor()


func _build_outer_walls() -> void:
	_shell.build_outer_walls()


func _build_service_walls() -> void:
	_shell.build_service_walls()


func _build_roof() -> void:
	_shell.build_roof()


# ============================================================================
#  Porta de sortida cap a El Raso
# ============================================================================

func _build_doors() -> void:
	var root := Node3D.new()
	root.name = "Portes"
	add_child(root)
	var door = DOOR_SCRIPT.new()
	door.name = "PortaSortidaElRaso"
	door.width = DOOR_W
	door.height = FactoryLayout.DOOR_H
	door.position = Vector3(ENTRANCE_X, FactoryLayout.DOOR_H * 0.5, -Z_HALF + 0.22)
	door.rotation.y = PI
	door.panel_material = _mat("steel")
	door.metal_door = true
	door.handle_material = _mat("rust")
	door.scene_path = SceneTransitionsScript.scene_path("raso")
	door.transition_title = "EL RASO"
	door.arrival_id = StringName(FactoryLayout.THEMES[theme]["return_arrival"])
	door.prompt_text = "Sortir a El Raso [E]"
	root.add_child(door)
	# Rètol de sortida a la cara interior i llum que el fa llegible.
	_shell.sign_plate("SALIDA", Vector3(ENTRANCE_X, 3.30, -Z_HALF + WALL_T * 0.5 + 0.01), 0.0,
		18, root, Color(0.55, 0.85, 0.55))
	_shell.add_light(Vector3(ENTRANCE_X, 3.0, -Z_HALF + 0.9),
		Color(0.60, 0.90, 0.65), 0.9, 5.0, self, false)


# ============================================================================
#  Desgast de pintura, humitats, oli, vidres i variants trencades
# ============================================================================

func _build_wear() -> void:
	var wear = FactoryWearScript.new(_shell, theme)
	wear.build(self)


func _build_common_props() -> void:
	var props = FactoryCommonPropsScript.new(_shell)
	props.build(_props)


## De dia el sol entra per les dents de serra i dibuixa franges a terra; de nit
## hi queda la lluna. La claror del cel rebotada la fan tres punts sense ombra.
func _build_ambient_lights() -> void:
	var day := CasaRasoFinishes.daylight()
	var sun := get_parent().get_node_or_null("Moonlight") as DirectionalLight3D
	if sun != null:
		sun.rotation_degrees = SUN_ANGLE
		sun.light_color = Color(0.56, 0.68, 0.88).lerp(Color(1.0, 0.86, 0.68), day)
		sun.light_energy = lerpf(0.25, SUN_ENERGY, day)
	for pos in [Vector3(-8.0, 8.4, 2.5), Vector3(1.0, 8.4, 2.5), Vector3(9.5, 8.4, 2.5)]:
		var light := OmniLight3D.new()
		light.position = pos
		light.light_color = Color(0.74, 0.84, 0.95)
		light.light_energy = lerpf(0.5, SKY_ENERGY, day)
		light.light_specular = 0.15
		light.omni_range = 15.0
		light.omni_attenuation = 0.7
		light.shadow_enabled = false
		add_child(light)
