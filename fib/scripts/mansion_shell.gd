class_name MansionShell
extends RefCounted
## Closca de la mansió: col·lisions de murs, escala i baranes, la cara exterior
## dels murs, els terres i els models de l'interior (`AD_Mansion*`).
##
## `host` és `art_deco_builder.gd`, que hi posa les constants de la planta, els
## materials de la façana i `_box()`. El que es veu des de dins surt de Blender
## (`pilot_mansion_inside.py`): aquí les parets interiors només són col·lisió.

const MODELS: Array[String] = ["shell_hall", "shell_stairs", "shell_banquet", "shell_ballroom",
	"shell_service", "shell_gallery", "shell_suites_west", "shell_suites_east"]
## Part del mur exterior (1 m) que es dibuixa: la de fora.
const OUTER_SKIN := 0.32
const GLASS_OFFSET := 0.24
const RAIL_H := 0.98
const PARAPET_X := 5.12

var host: Node3D
var _wb := WorldBuilder.new()


func build(owner_node: Node3D) -> void:
	host = owner_node
	_build_floors()
	_build_exterior_walls()
	_build_interior_ground()
	_build_interior_first()
	_build_stairs()
	_build_railings()
	for alias in MODELS:
		var piece := MansionAssets.spawn(host, alias, Vector3.ZERO)
		if piece == null:
			continue
		piece.remove_meta(&"fib_asset")
		piece.set_meta(&"fib_envelope", true)
		MansionFinishes.apply(piece)


func _solid(size: Vector3, pos: Vector3) -> void:
	_wb.solid(size, pos, host)


func _solid_span(x0: float, x1: float, z0: float, z1: float, y0: float, y1: float) -> void:
	_solid(Vector3(x1 - x0, y1 - y0, z1 - z0), Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5))


# ============================================================================
#  Terres i forjats
# ============================================================================

func _build_floors() -> void:
	# Base negra 2 mm per sota dels paviments: és el que es veu als llindars.
	host._slab(host.XW, host.XE, host.ZN, host.ZS, -0.6, -0.002, host._sill_mat)
	_solid_span(host.XW, host.XE, host.ZN, host.ZS, -0.6, 0.0)
	for r in [[host.XW, host.XE, host.ZN, host.VZ0], [host.XW, host.XE, host.VZ1, host.ZS],
			[host.XW, host.VX0, host.VZ0, host.VZ1], [host.VX1, host.XE, host.VZ0, host.VZ1]]:
		_solid_span(r[0], r[1], r[2], r[3], 6.0, host.F1)
		host._box(Vector3(r[1] - r[0], 0.06, r[3] - r[2]),
			Vector3((r[0] + r[1]) * 0.5, host.F1 - 0.032, (r[2] + r[3]) * 0.5), host._sill_mat, false)
	host._slab(host.XW, host.XE, host.ZN, host.ZS, host.C1, host.C1 + 0.6, host._stone_mat)

	var F := MansionFinishes
	_pave(-13.5, 13.5, -4.5, 21.5, 0.0, F.marble(Rect2(-13.5, -4.5, 27, 26), 1.7, 0.9, Vector3(0, 9, 7.4)))
	_pave(-13.5, 13.5, 22.5, 27.5, 0.0, F.marble(Rect2(-13.5, 22.5, 27, 5), 1.2, 0.5))
	_pave(-33.5, -14.5, -4.5, 27.5, 0.0, F.marble(Rect2(-33.5, -4.5, 19, 32), 1.4, 0.8,
		Vector3.ZERO, {"light_tint": Color(0.52, 0.44, 0.33), "gloss": 0.72}))
	_pave(14.5, 33.5, -4.5, 27.5, 0.0, F.parquet(Rect2(14.5, -4.5, 19, 32),
		{"wood_color": Color(0.43, 0.265, 0.14), "strip_width": 0.11, "border": 0.9, "gloss": 0.78}))
	var tiles := F.kitchen_floor()
	for r in [[-33.5, -3.5], [-2.5, 2.5], [3.5, 33.5]]:
		_pave(r[0], r[1], -32.5, -5.5, 0.0, tiles)
	# Planta noble: marbre a la galeria (quatre franges) i parquet a les sales.
	var gallery := F.marble(Rect2(-16.5, -7.5, 33, 35), 1.25, 0.45, Vector3.ZERO, {"gloss": 0.7})
	for r in [[-16.5, 16.5, -7.5, -5.0], [-16.5, 16.5, 22.0, 27.5], [-16.5, -14.0, -5.0, 22.0], [14.0, 16.5, -5.0, 22.0]]:
		_pave(r[0], r[1], r[2], r[3], host.F1, gallery)
	for r in [[-33.5, -3.5, -32.5, -8.5], [-2.5, 2.5, -32.5, -8.5], [3.5, 17.5, -32.5, -8.5], [18.5, 33.5, -32.5, -8.5],
			[-33.5, -17.5, -7.5, 8.5], [-33.5, -17.5, 9.5, 27.5], [17.5, 33.5, -7.5, 8.5], [17.5, 33.5, 9.5, 27.5]]:
		_pave(r[0], r[1], r[2], r[3], host.F1, F.parquet(Rect2(r[0], r[2], r[1] - r[0], r[3] - r[2]),
			{"wood_color": Color(0.33, 0.185, 0.095), "gloss": 0.62}))


func _pave(x0: float, x1: float, z0: float, z1: float, y: float, mat: Material) -> void:
	CasaRasoFinishes.pave(host, x0, x1, z0, z1, y, mat)


# ============================================================================
#  Murs: per dins només col·lisió, per fora la pell de pedra
# ============================================================================

func _wall_x(z: float, x0: float, x1: float, y0: float, y1: float, openings: Array = []) -> void:
	for s in host._segments(x0, x1, openings):
		_solid_span(s[0], s[1], z - 0.5, z + 0.5, y0, y1)


func _wall_z(x: float, z0: float, z1: float, y0: float, y1: float, openings: Array = []) -> void:
	for s in host._segments(z0, z1, openings):
		_solid_span(x - 0.5, x + 0.5, s[0], s[1], y0, y1)


## Peça d'un mur exterior. `inward` és la normal cap a la sala.
func _outer(size: Vector3, pos: Vector3, inward: Vector3) -> void:
	_solid(size, pos)
	var skin := size - inward.abs() * (1.0 - OUTER_SKIN)
	host._box(skin, pos - inward * (0.5 - OUTER_SKIN * 0.5), host._stone_mat, false)


func _outer_x(z: float, y0: float, y1: float, openings: Array) -> void:
	for s in host._segments(host.XW, host.XE, openings):
		_outer(Vector3(s[1] - s[0], y1 - y0, 1.0), Vector3((s[0] + s[1]) * 0.5, (y0 + y1) * 0.5, z),
			Vector3(0, 0, -signf(z)))


func _outer_z(x: float, y0: float, y1: float, openings: Array) -> void:
	for s in host._segments(host.ZN, host.ZS, openings):
		_outer(Vector3(1.0, y1 - y0, s[1] - s[0]), Vector3(x, (y0 + y1) * 0.5, (s[0] + s[1]) * 0.5),
			Vector3(-signf(x), 0, 0))


## Finestra: vidre, marc de llautó per fora i massissos de sota i de sobre. El
## marc, l'ampit i les cortines de dins són al model de cada sala.
func _window(center: Vector3, inward: Vector3, width: float, height: float) -> void:
	var floor_y: float = host.F1 if center.y >= host.F1 else 0.0
	var ceil_y: float = host.C1 if center.y >= host.F1 else host.C0
	var along := Vector3(absf(inward.z), 0, absf(inward.x))
	var deep := inward.abs()
	_solid(along * width + Vector3.UP * height + deep * 0.6, center)
	host._box(along * width + Vector3.UP * height + deep * 0.05, center + inward * GLASS_OFFSET, host._glass_mat, false)
	var frame := center - inward * 0.18
	for s in [-1.0, 1.0]:
		host._box(along * (width + 0.2) + Vector3.UP * 0.18 + deep * 0.84, frame + Vector3.UP * s * height * 0.5, host._gold_mat, false)
		host._box(along * 0.18 + Vector3.UP * height + deep * 0.838, frame + along * s * width * 0.5, host._gold_mat, false)
	host._box(along * (width + 0.4) + Vector3.UP * 0.12 + deep * 0.94,
		center - inward * 0.23 + Vector3.UP * (-height * 0.5 - 0.06), host._gold_mat, false)
	var bars := center + inward * 0.13
	for q in [[0.0, 0.09], [0.24, 0.045], [-0.24, 0.045]]:
		host._box(along * float(q[1]) + Vector3.UP * height + deep * 0.12, bars + along * width * float(q[0]), host._gold_mat, false)
	host._box(along * width + Vector3.UP * 0.075 + deep * 0.13, bars + Vector3.UP * height * 0.12, host._gold_mat, false)
	host._box(along * width + Vector3.UP * 0.05 + deep * 0.11, bars - Vector3.UP * height * 0.28, host._gold_mat, false)
	for span in [[floor_y, center.y - height * 0.5], [center.y + height * 0.5, ceil_y]]:
		if span[1] > span[0]:
			_outer(along * width + Vector3.UP * (span[1] - span[0]) + deep,
				Vector3(center.x, (span[0] + span[1]) * 0.5, center.z), inward)


func _build_exterior_walls() -> void:
	for z in [host.ZN, host.ZS]:
		var inward := Vector3(0, 0, -signf(z))
		_outer_x(z, host.F0, host.C0, [[-26, -20], [-1, 1], [20, 26]] if z < 0.0
			else [[-28, -20], [-12, -5], [5, 12], [20, 28]])
		_outer_x(z, host.F1, host.C1, [[-26, -20], [20, 26]] if z < 0.0 else [[-26, -20], [-8, 8], [20, 26]])
		for sx in [-1.0, 1.0]:
			_window(Vector3(sx * (23.0 if z < 0.0 else 24.0), 3.2, z), inward, 6.0 if z < 0.0 else 8.0, 4.0)
			_window(Vector3(sx * 23.0, 10.0, z), inward, 6.0, 4.0)
			if z > 0.0:
				_window(Vector3(sx * 8.5, 3.2, z), inward, 7.0, 4.0)
	_window(Vector3(0.0, 10.0, host.ZS), Vector3(0, 0, -1), 16.0, 4.0)
	for x in [host.XW, host.XE]:
		var inward := Vector3(-signf(x), 0, 0)
		_outer_z(x, host.F0, host.C0, [[-28, -22], [-3, 3], [7, 13], [17, 23]])
		_outer_z(x, host.F1, host.C1, [[-24, -18], [-4, 0], [1, 3], [12, 14], [18, 22]])
		_window(Vector3(x, 3.8, -25.0), inward, 6.0, 2.4)
		for z in [0.0, 10.0, 20.0]:
			_window(Vector3(x, 3.2, z), inward, 6.0, 4.0)
		_window(Vector3(x, 10.0, -21.0), inward, 6.0, 4.0)
		_window(Vector3(x, 10.0, -2.0), inward, 4.0, 4.0)
		_window(Vector3(x, 10.0, 20.0), inward, 4.0, 4.0)
		for z in [2.0, 13.0]:
			_exterior_door(Vector3(x, host.F1, z), inward)
	_exterior_door(Vector3(0.0, host.F0, host.ZN), Vector3(0, 0, 1))


## Porta de 2 × 4,5 m en un mur exterior: marc, i mur massís a sobre.
func _exterior_door(foot: Vector3, inward: Vector3) -> void:
	var along := Vector3(absf(inward.z), 0, absf(inward.x))
	var deep := inward.abs()
	_door_frame(foot, along, 2.0, 4.5)
	_outer(along * 2.0 + Vector3.UP * 1.5 + deep, foot + Vector3.UP * 5.25, inward)
	var out := foot - inward * 0.33
	for s in [-1.0, 1.0]:
		host._box(along * 0.4 + Vector3.UP * 4.5 + deep * 0.70, out + along * s + Vector3.UP * 2.25, host._gold_mat, false)
	host._box(along * 2.4 + Vector3.UP * 0.4 + deep * 0.71, out + Vector3.UP * 4.5, host._gold_mat, false)


## Col·lisió d'un marc: entra `DOOR_FRAME_TRIM` dins l'obertura.
func _door_frame(foot: Vector3, along: Vector3, width: float, height: float) -> void:
	var deep := Vector3(along.z, 0, along.x) * 1.4
	for s in [-1.0, 1.0]:
		_solid(along * 0.4 + Vector3.UP * height + deep, foot + along * s * width * 0.5 + Vector3.UP * height * 0.5)
	_solid(along * width + Vector3.UP * 0.4 + deep, foot + Vector3.UP * height)


func _door(x: float, z: float, y0: float, width: float, height: float, on_x: bool) -> void:
	_door_frame(Vector3(x, y0, z), Vector3(1, 0, 0) if on_x else Vector3(0, 0, 1), width, height)
	# La llinda és massissa fins al sostre: abans hi quedava un forat.
	var top: float = (host.C0 if y0 < 1.0 else host.C1) - y0
	var size := Vector3(width, top - height, 1.0) if on_x else Vector3(1.0, top - height, width)
	_solid(size, Vector3(x, y0 + (top + height) * 0.5, z))


func _build_interior_ground() -> void:
	_wall_x(host.VZ0, host.XW, host.XE, host.F0, host.C0, [[-27, -24], [24, 27]])
	_door(-25.5, host.VZ0, 0.0, 3.0, 4.5, true)
	_door(25.5, host.VZ0, 0.0, 3.0, 4.5, true)
	for x in [host.VX0, host.VX1]:
		_wall_z(x, host.VZ0, host.ZS, host.F0, host.C0, [[-1.5, 3.5], [11, 16]])
		_door(x, 1.0, 0.0, 5.0, 5.0, false)
		_door(x, 13.5, 0.0, 5.0, 5.0, false)
	_wall_x(host.VZ1, host.VX0, host.VX1, host.F0, host.C0, [[-8, 8]])
	_door(0.0, host.VZ1, 0.0, 16.0, 5.0, true)
	for x in [-3.0, 3.0]:
		_wall_z(x, host.ZN, host.VZ0, host.F0, host.C0, [[-24, -22]])
		_door(x, -23.0, 0.0, 2.0, 4.5, false)


func _build_interior_first() -> void:
	_wall_x(-8.0, host.XW, host.XE, host.F1, host.C1, [[-3, 3]])
	_door(0.0, -8.0, host.F1, 6.0, 4.5, true)
	for x in [-17.0, 17.0]:
		_wall_z(x, -8.0, host.ZS, host.F1, host.C1, [[1, 3], [12, 14]])
		_door(x, 2.0, host.F1, 2.0, 4.5, false)
		_door(x, 13.0, host.F1, 2.0, 4.5, false)
	_wall_x(9.0, host.XW, -17.0, host.F1, host.C1)
	_wall_x(9.0, 17.0, host.XE, host.F1, host.C1)
	for x in [-3.0, 3.0, 18.0]:
		_wall_z(x, host.ZN, -8.0, host.F1, host.C1, [[-22, -20]])
		_door(x, -21.0, host.F1, 2.0, 4.5, false)


# ============================================================================
#  Escala i baranes (l'aspecte és a `AD_MansionStairs`)
# ============================================================================

func _build_stairs() -> void:
	# 14 graons de 0,5 × 0,5 m, massissos des de terra.
	for i in range(14):
		var top := 0.5 * float(i + 1)
		_solid(Vector3(10.0, top, 0.5), Vector3(0.0, top * 0.5, 1.75 - 0.5 * float(i)))
	for s in [-1.0, 1.0]:
		for k in range(7):
			var top := float(k + 1) + 0.5
			_solid(Vector3(0.46, top, 1.0), Vector3(s * PARAPET_X, top * 0.5, 1.5 - float(k)))
		_solid(Vector3(0.70, 1.8, 0.62), Vector3(s * PARAPET_X, 0.9, 2.32))


func _build_railings() -> void:
	var y: float = host.F1 + RAIL_H * 0.5
	for s in [-1.0, 1.0]:
		_solid(Vector3(8.65, RAIL_H, 0.12), Vector3(s * 9.67, y, host.VZ0))
		_solid(Vector3(0.12, RAIL_H, 27.0), Vector3(s * host.VX1, y, 8.5))
	_solid(Vector3(28.0, RAIL_H, 0.12), Vector3(0.0, y, host.VZ1))
