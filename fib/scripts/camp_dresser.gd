extends RefCounted
## **Brutícia i droga del Camp dels Vàndalos**: escampalls de càscares de
## drogues (ampolles, vials i xeringues buides), bassals de fang, roderes del
## camí de terra i decals de sang, oli, humitat i molsa.
##
## Els escampalls (`CV_DrugScatter`) es col·loquen amb posicions fixes i
## separades dels estris perquè no se superposin amb taules, caixes ni parets.

const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")
const INTERIOR := preload("res://scripts/camp_interior.gd")
const RUT_WIDTH := 0.30
const RUT_LATERAL := 0.72
const RUT_STEP := 1.4
## Cotes respecte del terreny: la cinta del camí arriba a 0,032 m; les roderes
## i els bassals se li posen a sobre per no coincidir mai en el mateix pla.
const RUT_TOP_OFFSET := 0.040
const MUD_TOP_OFFSET := 0.050
const DECAL_OFFSET := 0.060

## Escampalls dins l'espai local del tugurio [x, z, escala, gir local].
const LAB_SCATTERS := [
	[0.6, 7.2, 1.0, 24.0], [-2.4, 8.0, 0.92, 102.0], [4.2, 7.2, 0.95, -38.0],
	[1.0, 9.8, 1.05, 150.0], [4.2, 9.6, 0.9, 66.0], [-4.7, 4.0, 0.9, -12.0],
]

## Escampalls dins la clariana [x, z, escala, gir].
const CAMP_SCATTERS := [
	[10.4, -12.0, 1.05, 18.0], [5.6, -1.8, 0.95, 72.0], [2.4, -20.6, 1.0, -28.0],
	[-6.0, -1.6, 0.95, 44.0], [7.0, 1.6, 0.92, 128.0], [3.2, 18.3, 0.95, 10.0],
	[-5.4, -24.9, 1.0, 164.0],
]

## Bassals de fang [x, z, radi X, radi Z, gir].
const CAMP_PUDDLES := [
	[0.6, 7.2, 1.9, 1.1, 12.0], [-1.9, -1.6, 1.6, 0.9, -24.0],
	[3.2, -9.4, 1.7, 1.0, 35.0], [-0.2, -17.6, 1.5, 0.85, 8.0],
	[7.9, 5.4, 1.3, 0.8, -40.0], [-7.2, -21.4, 1.5, 0.8, 18.0],
]

## Decals de terra [tipus, x, z, amplada, fondària, gir, alçada extra].
const FLOOR_DECALS := [
	["blood_stain", 11.5, -7.0, 4.4, 3.8, 18.0, 0.08],
	["blood_stain", 9.6, -12.1, 1.8, 1.3, -30.0, 0.0],
	["blood_stain", -0.2, -22.2, 2.6, 1.5, 12.0, 0.0],
	["blood_stain", -7.7, -24.7, 1.6, 1.25, 40.0, 0.0],
	["blood_stain", 2.1, -6.3, 1.35, 1.0, -18.0, 0.0],
	["oil_stain", -9.7, -11.9, 2.2, 1.6, 28.0, 0.0],
	["oil_stain", 4.2, -14.6, 1.7, 1.3, -12.0, 0.0],
	["damp_stain", -9.7, 0.2, 2.6, 1.9, 55.0, 0.0],
	["damp_stain", 17.2, -14.4, 2.2, 1.7, -20.0, 0.0],
	["damp_stain", -15.8, -11.2, 2.4, 1.8, 14.0, 0.0],
	["moss_patch", -8.6, 26.2, 2.8, 2.0, 30.0, 0.0],
	["moss_patch", 10.2, 34.6, 2.4, 1.8, -45.0, 0.0],
	["moss_patch", -4.4, 44.2, 2.6, 1.9, 75.0, 0.0],
	["damp_stain", 3.4, 22.4, 2.2, 1.5, 20.0, 0.0],
]


func build(builder, parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BruticiaIDroga"
	parent.add_child(root)
	_build_ruts(builder, root)
	_build_puddles(builder, root)
	_build_drug_scatters(builder, root)
	_build_decals(builder, root)


# ============================================================================
#  Roderes del camí de terra (cintes primes que segueixen el relleu)
# ============================================================================

func _build_ruts(b, root: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := 54.4
	while z > 15.2:
		var za := z
		var zb := maxf(15.0, z - RUT_STEP)
		var ca := TERRAIN_SCRIPT.path_point_at(za)
		var cb := TERRAIN_SCRIPT.path_point_at(zb)
		var ta := TERRAIN_SCRIPT.path_point_at(za + 0.25) - TERRAIN_SCRIPT.path_point_at(za - 0.25)
		var tb := TERRAIN_SCRIPT.path_point_at(zb + 0.25) - TERRAIN_SCRIPT.path_point_at(zb - 0.25)
		if ta.length_squared() < 0.0001:
			ta = Vector2(0.0, -1.0)
		if tb.length_squared() < 0.0001:
			tb = ta
		ta = ta.normalized()
		tb = tb.normalized()
		for side: float in [-1.0, 1.0]:
			# Normal lateral (perpendicular al sentit de la marxa).
			var na := Vector2(-ta.y, ta.x) * side
			var nb := Vector2(-tb.y, tb.x) * side
			var w := RUT_WIDTH * 0.5
			var a0 := ca + na * (RUT_LATERAL - w)
			var a1 := ca + na * (RUT_LATERAL + w)
			var b0 := cb + nb * (RUT_LATERAL - w)
			var b1 := cb + nb * (RUT_LATERAL + w)
			var p00 := Vector3(a0.x, TERRAIN_SCRIPT.height(a0.x, a0.y) + RUT_TOP_OFFSET, a0.y)
			var p01 := Vector3(a1.x, TERRAIN_SCRIPT.height(a1.x, a1.y) + RUT_TOP_OFFSET, a1.y)
			var p10 := Vector3(b0.x, TERRAIN_SCRIPT.height(b0.x, b0.y) + RUT_TOP_OFFSET, b0.y)
			var p11 := Vector3(b1.x, TERRAIN_SCRIPT.height(b1.x, b1.y) + RUT_TOP_OFFSET, b1.y)
			_rut_quad(st, p00, p01, p11, p10)
		z = zb
	st.generate_normals()
	st.generate_tangents()
	var mesh := st.commit()
	var mi := MeshInstance3D.new()
	mi.name = "RoderesDelCami"
	mi.mesh = mesh
	mi.material_override = b.mat("mud")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)


func _rut_quad(st: SurfaceTool, p00: Vector3, p01: Vector3, p11: Vector3, p10: Vector3) -> void:
	var normal := Vector3.UP
	for p in [p00, p01, p11, p00, p11, p10]:
		st.set_normal(normal)
		st.set_uv(Vector2(p.x, p.z) * 0.5)
		st.add_vertex(p)


# ============================================================================
#  Bassals de fang
# ============================================================================

func _build_puddles(b, root: Node3D) -> void:
	var list: Array = []
	for spec in CAMP_PUDDLES:
		list.append([float(spec[0]), float(spec[1]), float(spec[2]), float(spec[3]), float(spec[4])])
	# Bassals al llarg del camí, alternant el costat.
	var idx := 0
	for z: float in [50.2, 45.8, 40.6, 35.0, 29.2, 24.0, 19.2]:
		var cp := TERRAIN_SCRIPT.path_point_at(z)
		var t := TERRAIN_SCRIPT.path_point_at(z + 0.4) - TERRAIN_SCRIPT.path_point_at(z - 0.4)
		var side: float = 1.0 if idx % 2 == 0 else -1.0
		var off: float = 0.85 + 0.25 * float(idx % 3)
		var normal := Vector2(-t.y, t.x).normalized() * side
		if t.length_squared() <= 0.001:
			normal = Vector2(side, 0.0)
		var cx: float = cp.x + normal.x * off
		var cz: float = z + normal.y * off
		var yaw: float = rad_to_deg(atan2(-t.y, t.x)) if t.length_squared() > 0.001 else 0.0
		list.append([cx, cz, 1.15 + 0.25 * float(idx % 3), 0.62 + 0.12 * float(idx % 2), yaw])
		idx += 1
	# Tots els bassals en una sola malla: ventalls irregulars que segueixen el
	# relleu (res de discs perfectes ni de plans que flotin en un pendent).
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261224
	var segments := 18
	for i in range(list.size()):
		var s: Array = list[i]
		var rx: float = s[2]
		var rz: float = s[3]
		var cx: float = s[0]
		var cz: float = s[1]
		var yaw := deg_to_rad(float(s[4]))
		var lift := MUD_TOP_OFFSET + 0.0008 * float(i % 5)
		var top := Vector3(cx, TERRAIN_SCRIPT.height(cx, cz) + lift, cz)
		var ring: Array[Vector3] = []
		var wob_a := rng.randf_range(0.0, TAU)
		var wob_b := rng.randf_range(0.0, TAU)
		for k in range(segments):
			var a := TAU * float(k) / float(segments)
			var notch := 0.84 + 0.12 * sin(a * 2.0 + wob_a) + 0.08 * sin(a * 3.0 + wob_b)
			notch += rng.randf_range(-0.045, 0.045)
			var lx := cos(a) * rx * notch
			var lz := sin(a) * rz * notch
			var wx := cx + lx * cos(yaw) + lz * sin(yaw)
			var wz := cz - lx * sin(yaw) + lz * cos(yaw)
			ring.append(Vector3(wx, TERRAIN_SCRIPT.height(wx, wz) + lift, wz))
		for k in range(segments):
			var p0 := ring[k]
			var p1 := ring[(k + 1) % segments]
			for p in [top, p0, p1]:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(p.x, p.z) * 0.45)
				st.add_vertex(p)
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.name = "BassalsDeFang"
	mi.mesh = st.commit()
	mi.material_override = b.mat("mud")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)


# ============================================================================
#  Càscares de drogues
# ============================================================================

func _build_drug_scatters(b, root: Node3D) -> void:
	var yaw := INTERIOR.DRUG_SHACK_YAW
	var idx := 0
	for spec in LAB_SCATTERS:
		var local := Vector3(float(spec[0]), 0.0, float(spec[1]))
		var w := INTERIOR.local_to_world(INTERIOR.DRUG_SHACK_POS, yaw, local)
		_place_scatter(b, root, w.x, w.z, yaw + float(spec[3]), float(spec[2]), "CascaresTugurio%d" % idx)
		idx += 1
	for spec in CAMP_SCATTERS:
		_place_scatter(b, root, float(spec[0]), float(spec[1]), float(spec[3]),
			float(spec[2]), "CascaresCamp%d" % idx)
		idx += 1
	# Petit escampall extra dins la gàbia i al peu de la tarima del líder.
	_place_scatter(b, root, -8.55, -25.35, 30.0, 0.62, "CascaresGabia")


func _place_scatter(b, root: Node3D, x: float, z: float, yaw_deg: float,
		scale_f: float, node_name: String) -> void:
	var gy: float = TERRAIN_SCRIPT.height(x, z)
	# Sobre la cinta del camí cal pujar una mica més que sobre la clariana.
	var on_path: bool = TERRAIN_SCRIPT.distance_to_path(x, z) \
		<= TERRAIN_SCRIPT.path_half_width_at(z) + 0.08
	var lift := 0.036 if on_path else 0.018
	b.camp("drug_scatter", Vector3(x, gy + lift, z), yaw_deg, scale_f, false,
		node_name, root)


func scatter_count() -> int:
	return LAB_SCATTERS.size() + CAMP_SCATTERS.size() + 1


# ============================================================================
#  Decals de brutícia
# ============================================================================

func _build_decals(b, root: Node3D) -> void:
	var decals := Node3D.new()
	decals.name = "DecalsBruticia"
	root.add_child(decals)
	for i in range(FLOOR_DECALS.size()):
		var spec: Array = FLOOR_DECALS[i]
		var x := float(spec[1])
		var z := float(spec[2])
		var gy: float = TERRAIN_SCRIPT.height(x, z)
		b.floor_decal(String(spec[0]), Vector3(x, gy + DECAL_OFFSET + float(spec[6]), z),
			Vector2(float(spec[3]), float(spec[4])), deg_to_rad(float(spec[5])), decals)
	# Rastres de sang a l'entrada de la gàbia i al taulell del laboratori.
	var table := INTERIOR.local_to_world(INTERIOR.DRUG_SHACK_POS, INTERIOR.DRUG_SHACK_YAW,
		INTERIOR.DRUG_TABLE_LOCAL + Vector3(0.0, 0.0, 1.7))
	b.floor_decal("blood_stain", Vector3(table.x, TERRAIN_SCRIPT.height(table.x, table.z) + DECAL_OFFSET,
		table.z), Vector2(1.5, 1.1), 0.6, decals)
