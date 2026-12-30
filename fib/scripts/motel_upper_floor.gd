extends RefCounted
## **Planta alta de l'interior del Motel de El Raso**: murs, escala interior
## darrere la recepció, baranes del buit i finestres de la façana oest.
##
## Completa el patró de `motel_world.gd` amb les mateixes constants de
## `MotelLayout`. L'aspecte de la planta i de l'escala són els models
## `RB_MotelInsideB` i `RB_MotelInsideA`; aquí hi ha les col·lisions. Les
## finestres coincideixen amb les de la façana exterior (`RB_MotelBlock`).

const RASO_ASSETS := preload("res://scripts/raso_assets.gd")

## Alçada del passamà per damunt del replà alt.
const GUARD_H := 1.05
const PORTAL_H := 3.0
const ROOF_T := MotelLayout.UPPER_ROOF_T
## Escala de la finestra hero a la façana oest i alçada del centre.
const WEST_WINDOW_SCALE := 0.72
const WEST_WINDOW_Y := 1.95
const WEST_WINDOW_ZS := [-10.5, -6.5, -2.5, 2.5, 6.5, 10.5]
const UPPER_WEST_WINDOW_ZS := [-10.5, -6.5, -2.5, 2.5, 6.5]
## Una de cada dues finestres porta llum pròpia: n'hi ha prou per dibuixar-les.
const WINDOW_LIGHT_STEP := 2

var b: MotelBuilder


func _init(builder: MotelBuilder) -> void:
	b = builder


func build(parent: Node, shell: MotelShell) -> void:
	var root := Node3D.new()
	root.name = "PlantaAlta"
	parent.add_child(root)
	var y := MotelLayout.UPPER_FLOOR_Y
	shell.build_model("motel_inside_b", y, root)
	shell.build_floors(MotelLayout.UPPER_ROOMS, y, true, root)
	shell.build_storey(y, MotelLayout.UPPER_FLOOR_H,
		Vector3(MotelLayout.UPPER_BALCONY_DOOR_Z, MotelLayout.DOOR_W, MotelLayout.DOOR_H), PORTAL_H, root)
	b.solid(Vector3(33.4, ROOF_T, 28.4), Vector3(-1.5, y + MotelLayout.UPPER_FLOOR_H + ROOF_T * 0.5, 0.0), root)
	_build_stairs(root)
	_build_west_windows(root)


# ============================================================================
#  Escala interior i baranes
# ============================================================================

func _build_stairs(root: Node3D) -> void:
	var stairs := Node3D.new()
	stairs.name = "EscalaPlantaAlta"
	root.add_child(stairs)
	var z_center := (MotelLayout.STAIR_Z0 + MotelLayout.STAIR_Z1) * 0.5
	var step_w := (MotelLayout.STAIR_RUN_X1 - MotelLayout.STAIR_RUN_X0) / float(MotelLayout.STAIR_STEPS)
	for i in range(MotelLayout.STAIR_STEPS):
		var top := MotelLayout.STAIR_RISE * float(i + 1)
		b.solid(Vector3(step_w + 0.02, top, MotelLayout.STAIR_Z1 - MotelLayout.STAIR_Z0),
			Vector3(MotelLayout.STAIR_RUN_X0 + step_w * (float(i) + 0.5), top * 0.5, z_center), stairs)
	# Paret sud del tram, que a dalt fa de barana, i barana del replà d'entrada.
	var wall_h := MotelLayout.UPPER_FLOOR_Y + GUARD_H
	b.solid(Vector3(MotelLayout.STAIR_RUN_X1 - MotelLayout.STAIR_RUN_X0, wall_h, 0.16),
		Vector3((MotelLayout.STAIR_RUN_X0 + MotelLayout.STAIR_RUN_X1) * 0.5, wall_h * 0.5, MotelLayout.STAIR_HOLE_Z1), stairs)
	b.solid(Vector3(MotelLayout.STAIR_RUN_X0 - MotelLayout.STAIR_HOLE_X0, GUARD_H, 0.12),
		Vector3((MotelLayout.STAIR_HOLE_X0 + MotelLayout.STAIR_RUN_X0) * 0.5, MotelLayout.UPPER_FLOOR_Y + GUARD_H * 0.5,
			MotelLayout.STAIR_HOLE_Z1), stairs)


# ============================================================================
#  Finestres interiors de la façana oest
# ============================================================================

func _build_west_windows(root: Node3D) -> void:
	for i in range(WEST_WINDOW_ZS.size()):
		_add_west_window(root, WEST_WINDOW_ZS[i], WEST_WINDOW_Y, i % WINDOW_LIGHT_STEP == 0)
	for i in range(UPPER_WEST_WINDOW_ZS.size()):
		_add_west_window(root, UPPER_WEST_WINDOW_ZS[i], MotelLayout.UPPER_FLOOR_Y + WEST_WINDOW_Y,
			i % WINDOW_LIGHT_STEP == 0)


func _add_west_window(root: Node3D, z: float, y: float, lit: bool) -> void:
	# L'origen del model és la cara de la paret: el vidre queda dins del gruix.
	var pos := Vector3(MotelLayout.X0 + MotelLayout.WALL_T * 0.5, y, z)
	var window := RASO_ASSETS.spawn(root, "window", pos, 90.0, WEST_WINDOW_SCALE, false)
	MotelFinishes.embed(window)
	CasaRasoFinishes.apply(window, {"MAT_InnerWindow": b.mat("window")})
	if lit:
		b.add_light(Vector3(pos.x + 0.55, y + 0.2, z), MotelBuilder.window_color(), MotelBuilder.window_energy(0.7),
			5.0, root, false)
