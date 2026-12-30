class_name RasoFacadeDresser
extends RefCounted
## Cables elèctrics d'El Raso: dels pals a les façanes.

const TERRAIN_SCRIPT := preload("res://scripts/raso_terrain.gd")

## Cables: gruix, fletxa per metre de llum i trams.
const CABLE_RADIUS := 0.014
const CABLE_SAG := 0.022
const CABLE_STEPS := 14
const POLE_X := 10.5
const POLE_WIRE_Y := 6.58
## Els aïlladors van muntats davant del pal.
const WIRE_Z := 0.17
const POLE_ZS: Array = [-20.0, 12.0, 46.0, 65.0]
const WIRE_OFFSETS: Array = [-0.9, 0.0, 0.9]
## Escomeses: [pal (Z), punt de la façana].
const SERVICE_DROPS: Array = [
	[46.0, Vector3(13.4, 3.5, 51.98)],
	[46.0, Vector3(-13.4, 2.6, 51.98)],
	[65.0, Vector3(13.4, 3.5, 62.02)],
]

var _w


func _init(world) -> void:
	_w = world


## Tots els cables de la zona en una sola malla.
func build_cables(parent: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(POLE_ZS.size() - 1):
		for off in WIRE_OFFSETS:
			_cable(st, Vector3(POLE_X + float(off), _pole_y(float(POLE_ZS[i])), float(POLE_ZS[i]) + WIRE_Z),
				Vector3(POLE_X + float(off), _pole_y(float(POLE_ZS[i + 1])), float(POLE_ZS[i + 1]) + WIRE_Z))
	for drop in SERVICE_DROPS:
		var z := float(drop[0])
		_cable(st, Vector3(POLE_X, _pole_y(z), z + WIRE_Z), drop[1])
	var mi := MeshInstance3D.new()
	mi.name = "CablesElectrics"
	st.index()
	mi.mesh = st.commit()
	mi.material_override = RasoMaterialLibrary.get_material("MAT_Rubber")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


func _pole_y(z: float) -> float:
	return TERRAIN_SCRIPT.height(POLE_X, z) + POLE_WIRE_Y


func _cable(st: SurfaceTool, a: Vector3, b: Vector3) -> void:
	var sag := a.distance_to(b) * CABLE_SAG
	var side := (b - a).cross(Vector3.UP).normalized()
	var prev: Array[Vector3] = []
	for i in range(CABLE_STEPS + 1):
		var t := float(i) / float(CABLE_STEPS)
		var p := a.lerp(b, t) + Vector3.DOWN * sag * 4.0 * t * (1.0 - t)
		var ring: Array[Vector3] = [p + Vector3.UP * CABLE_RADIUS,
			p + (side - Vector3.UP * 0.6) * CABLE_RADIUS, p + (-side - Vector3.UP * 0.6) * CABLE_RADIUS]
		if i > 0:
			for k in range(3):
				var n := (k + 1) % 3
				for v: Vector3 in [prev[k], ring[k], ring[n], prev[k], ring[n], prev[n]]:
					st.set_normal((v - p).normalized() if v in ring else (v - prev[0]).normalized() + Vector3.UP * 0.01)
					st.add_vertex(v)
		prev = ring
