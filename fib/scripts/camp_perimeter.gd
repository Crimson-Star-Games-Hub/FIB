extends RefCounted
## **Perímetre del Camp dels Vàndalos**: palissada de troncs esmolats, doble
## anell de filferro punxós amb espirals, torre de guaita, porta d'entrada amb
## biga i rètol, barricades de ferralla, estanques amb calaveres i torxes.

const TERRAIN_SCRIPT := preload("res://scripts/camp_terrain.gd")
const FIRE_SCRIPT := preload("res://scripts/camp_fire.gd")

# --- Geometria del recinte ---------------------------------------------------
const RING_CENTER := Vector2(0.0, -10.0)
const PALISADE_RX := 25.0
const PALISADE_RZ := 24.0
const PALISADE_SEGMENT_LEN := 4.08
const FENCE_RX := 28.8
const FENCE_RZ := 27.8
const FENCE_SEGMENT_LEN := 4.2
const RING_COLLISION_HEIGHT := 2.4
const RING_COLLISION_THICK := 0.72
const FENCE_COLLISION_HEIGHT := 2.05
const FENCE_COLLISION_THICK := 0.55
## Obertura sud de la palissada i del filferro (la del filferro és més ampla).
const GATE_PALISADE_HALF := 3.2
const GATE_FENCE_HALF := 5.4
const GATE_SKIP_Z := 8.0

# --- Porta, torre i barricades -------------------------------------------------
const GATE_Z := 12.0
const GATE_POST_SEP := 3.55
const GATE_BEAM_Y := 3.22
const TOWER_POS := Vector3(6.1, 0.0, 13.0)
const TOWER_PLATFORM_Y := 4.58
const TOWER_GUARD_XZ := Vector2(6.15, 12.95)
const TOWER_LANTERN_LOCAL := Vector3(-0.95, 5.97, 1.45)
const TOWER_LEG_HALF := 1.72
const BARRIER_EAST_POS := Vector3(5.15, 0.0, 16.5)
const BARRIER_EAST_YAW := 14.0
const BARRIER_WEST_POS := Vector3(-5.55, 0.0, 15.0)
const BARRIER_WEST_YAW := -12.0
## El tram de palissada que cauria darrere la barricada oest se suprimeix.
const BARRIER_WALL_CLEAR := 2.6
## L'obertura del filferro exterior elimina els trams propers a les barricades.
const FENCE_GATE_EXTRA_Z0 := 7.6
const FENCE_GATE_EXTRA_Z1 := 9.6
## Solapament dels braços laterals de la porta dins del pal i de la palissada
## perquè no hi quedi cap escletxa visual ni de col·lisió.
const GATE_WING_OVERLAP := 0.45

# --- Torxes del camí (costat del camí respecte del centre) ---------------------
## [z del camí, desplaçament lateral X, gir]
const PATH_TORCHES := [
	[45.0, 4.2, 20.0], [34.0, -4.1, -15.0], [24.8, 4.0, 12.0],
]
const GATE_TORCHES := [
	[Vector3(-5.75, 0.0, 19.3), 8.0], [Vector3(4.25, 0.0, 22.4), -10.0],
]
## Estanques fora del camí (a ≥ 4,2 m de l'eix), a la vora del bosc.
const EXTRA_PIKES := [
	[Vector3(-0.6, 0.0, 27.8), 8.0],
	[Vector3(2.6, 0.0, 23.2), -10.0],
	[Vector3(-10.2, 0.0, 29.2), -18.0],
	[Vector3(8.8, 0.0, 35.6), 6.0],
]

var _b
var _rng := RandomNumberGenerator.new()
## Extrems de la palissada a tocar de l'obertura de la porta, un per costat
## (0 = oest, 1 = est). Serveixen per bastir els braços que tanquen els costats.
var _gate_gap_ends: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]
var _gate_gap_dists: Array[float] = [INF, INF]


func _init(builder) -> void:
	_b = builder
	_rng.seed = 20261222


func build(parent: Node3D) -> void:
	var gate := Node3D.new()
	gate.name = "PortaIPerimetre"
	parent.add_child(gate)
	_build_palisade(gate)
	_build_barbed_ring(gate)
	_build_gate(gate)
	_build_tower(gate)
	_build_approach(gate)


# ============================================================================
#  Palissada de troncs
# ============================================================================

func _ellipse_point(theta: float, rx: float, rz: float) -> Vector2:
	return Vector2(RING_CENTER.x + cos(theta) * rx, RING_CENTER.y + sin(theta) * rz)


func _ellipse_tangent(theta: float, rx: float, rz: float) -> Vector2:
	return Vector2(-sin(theta) * rx, cos(theta) * rz).normalized()


static func _ellipse_segment_count(rx: float, rz: float, seg_len: float) -> int:
	var perim := PI * (3.0 * (rx + rz) - sqrt((3.0 * rx + rz) * (rx + 3.0 * rz)))
	return maxi(12, int(round(perim / seg_len)))


func _wall_yaw(tangent: Vector2) -> float:
	return atan2(-tangent.y, tangent.x)


func _build_palisade(parent: Node3D) -> void:
	var walls := Node3D.new()
	walls.name = "Palissada"
	parent.add_child(walls)
	_gate_gap_ends = [Vector2.ZERO, Vector2.ZERO]
	_gate_gap_dists = [INF, INF]
	var count := _ellipse_segment_count(PALISADE_RX, PALISADE_RZ, PALISADE_SEGMENT_LEN)
	var placed := 0
	for i in range(count):
		var theta: float = TAU * (float(i) + 0.5) / float(count)
		var p := _ellipse_point(theta, PALISADE_RX, PALISADE_RZ)
		# Obertura de la porta i del cos de la torre.
		if p.y > GATE_SKIP_Z and absf(p.x) < GATE_PALISADE_HALF:
			continue
		if absf(p.x - TOWER_POS.x) < 3.0 and absf(p.y - TOWER_POS.z) < 3.0:
			continue
		if Vector2(p.x, p.y).distance_to(Vector2(BARRIER_WEST_POS.x, BARRIER_WEST_POS.z)) \
				< BARRIER_WALL_CLEAR:
			continue
		var tangent := _ellipse_tangent(theta, PALISADE_RX, PALISADE_RZ)
		var yaw_deg := rad_to_deg(_wall_yaw(tangent))
		var gy: float = TERRAIN_SCRIPT.height(p.x, p.y)
		var sc := 1.0 + 0.035 * sin(float(i) * 2.3)
		# Els trams senars giren 180° perquè la planxa i les teles varíin de lloc.
		var visual_yaw := yaw_deg + (180.0 if i % 2 == 1 else 0.0)
		_b.camp("palisade_wall", Vector3(p.x, gy - 0.04, p.y), visual_yaw,
			sc, false, "Palissada%d" % i, walls)
		# Col·lisió contínua del tram (tangent, no pas AABB del GLB).
		var half := PALISADE_SEGMENT_LEN * 0.5
		var a := Vector3(p.x - tangent.x * half, 0.0, p.y - tangent.y * half)
		var c := Vector3(p.x + tangent.x * half, 0.0, p.y + tangent.y * half)
		if p.y > GATE_SKIP_Z:
			_track_gate_gap_end(a, c)
		_b.add_wall_collision(walls, a, c, RING_COLLISION_THICK,
			RING_COLLISION_HEIGHT, TERRAIN_SCRIPT.height(p.x, p.y) - 0.15,
			"ColisioPalissada%d" % i)
		placed += 1
		# Pals alts cada set trams i just a la vora de la porta.
		if placed % 7 == 0:
			_place_ring_post(walls, theta, 1.02, "PalPalissada%d" % i)
	# Pals grossos flanquejant la porta.
	for sx: float in [-1.0, 1.0]:
		var px: float = sx * GATE_POST_SEP
		var gy: float = TERRAIN_SCRIPT.height(px, GATE_Z)
		_b.camp("palisade_post", Vector3(px, gy, GATE_Z), 0.0, 1.04, false,
			"PalPorta%s" % ("Oest" if sx < 0.0 else "Est"), walls)
		_b.add_cylinder_collision(walls, Vector3(px, gy, GATE_Z), 0.52, 3.2, "ColisioPalPorta")


## Guarda l'extrem de palissada més proper al centre de la porta a cada costat.
func _track_gate_gap_end(a: Vector3, c: Vector3) -> void:
	var center := Vector2(0.0, GATE_Z + 2.0)
	for e in [Vector2(a.x, a.z), Vector2(c.x, c.z)]:
		var point: Vector2 = e
		var idx := 0 if point.x < 0.0 else 1
		var d: float = point.distance_squared_to(center)
		if d < _gate_gap_dists[idx]:
			_gate_gap_dists[idx] = d
			_gate_gap_ends[idx] = point


func _place_ring_post(parent: Node3D, theta: float, radial_scale: float, node_name: String) -> void:
	var p := _ellipse_point(theta, PALISADE_RX * radial_scale, PALISADE_RZ * radial_scale)
	var gy: float = TERRAIN_SCRIPT.height(p.x, p.y)
	_b.camp("palisade_post", Vector3(p.x, gy, p.y), rad_to_deg(theta) + 90.0, 0.95, false,
		node_name, parent)


# ============================================================================
#  Anell exterior de filferro punxós i espirals
# ============================================================================

func _build_barbed_ring(parent: Node3D) -> void:
	var ring := Node3D.new()
	ring.name = "FilferroPerimetral"
	parent.add_child(ring)
	var count := _ellipse_segment_count(FENCE_RX, FENCE_RZ, FENCE_SEGMENT_LEN)
	var placed_positions: Array[Vector2] = []
	for i in range(count):
		var theta: float = TAU * (float(i) + 0.5) / float(count)
		var p := _ellipse_point(theta, FENCE_RX, FENCE_RZ)
		if p.y > GATE_SKIP_Z and (absf(p.x) < GATE_FENCE_HALF
				or (absf(p.x) > FENCE_GATE_EXTRA_Z0 and absf(p.x) < FENCE_GATE_EXTRA_Z1)):
			continue
		var tangent := _ellipse_tangent(theta, FENCE_RX, FENCE_RZ)
		var yaw_deg := rad_to_deg(_wall_yaw(tangent))
		var gy: float = TERRAIN_SCRIPT.height(p.x, p.y)
		_b.camp("barbed_fence", Vector3(p.x, gy - 0.03, p.y), yaw_deg, 1.0, false,
			"Filferro%d" % i, ring)
		var half := FENCE_SEGMENT_LEN * 0.5
		var a := Vector3(p.x - tangent.x * half, 0.0, p.y - tangent.y * half)
		var c := Vector3(p.x + tangent.x * half, 0.0, p.y + tangent.y * half)
		_b.add_wall_collision(ring, a, c, FENCE_COLLISION_THICK,
			FENCE_COLLISION_HEIGHT, TERRAIN_SCRIPT.height(p.x, p.y) - 0.15,
			"ColisioFilferro%d" % i)
		placed_positions.append(p)
		if i % 3 == 0:
			# Rotllo d'espiral a la banda interior del filferro, separat perquè
			# no se superposi amb l'AABB de la tanca.
			var inner := p + (RING_CENTER - p).normalized() * 1.05
			var iy: float = TERRAIN_SCRIPT.height(inner.x, inner.y)
			_b.camp("barbed_coil", Vector3(inner.x, iy + 0.02, inner.y), yaw_deg + 90.0,
				1.0, false, "Espiral%d" % i, ring)
	# Espirals lliures flanquejant l'entrada, fora del camí.
	for spec in [Vector3(-7.4, 0.0, 18.2), Vector3(7.1, 0.0, 18.9)]:
		var gy: float = TERRAIN_SCRIPT.height(spec.x, spec.z)
		_b.camp("barbed_coil", Vector3(spec.x, gy + 0.02, spec.z), 78.0, 1.0, false,
			"EspiralPorta", ring)


# ============================================================================
#  Porta: biga, rètol, barricades i senyals
# ============================================================================

func _build_gate(parent: Node3D) -> void:
	var gate := Node3D.new()
	gate.name = "Porta"
	parent.add_child(gate)
	var gy: float = TERRAIN_SCRIPT.height(0.0, GATE_Z)
	# Biga de fusta nua que travessa la porta entre els dos pals: sense rètol
	# ni cap senyal que delati el campament.
	_b.mesh_box(Vector3(8.05, 0.28, 0.30), Vector3(0.0, gy + GATE_BEAM_Y, GATE_Z),
		_b.mat("wood_dark"), Vector3.ZERO, gate)
	# Barricades de ferralla a banda i banda, fora del pas del camí.
	var east := _group_at(gate, BARRIER_EAST_POS, BARRIER_EAST_YAW, "BarricadaEst")
	var ey: float = TERRAIN_SCRIPT.height(BARRIER_EAST_POS.x, BARRIER_EAST_POS.z)
	east.position.y = ey
	_b.camp("scrap_barrier", Vector3(0.0, 0.0, 0.0), 0.0, 1.0, true, "BarricadaFerrallaEst", east)
	var west := _group_at(gate, BARRIER_WEST_POS, BARRIER_WEST_YAW, "BarricadaOest")
	west.position.y = TERRAIN_SCRIPT.height(BARRIER_WEST_POS.x, BARRIER_WEST_POS.z)
	_b.camp("scrap_barrier", Vector3(0.0, 0.0, 0.0), 0.0, 1.0, true, "BarricadaFerrallaOest", west)
	_build_gate_wings(gate)


## Braços de palissada entre cada pal de la porta i l'extrem de la palissada del
## seu costat: tanquen visualment i físicament el pas lateral quan la porta és
## tancada. Els pals, la porta i la palissada queden units sense escletxes.
func _build_gate_wings(parent: Node3D) -> void:
	parent.set_meta(&"gate_gap_ends", _gate_gap_ends.duplicate())
	for idx in range(2):
		var side := -1.0 if idx == 0 else 1.0
		var post := Vector2(side * GATE_POST_SEP, GATE_Z)
		var gap_end: Vector2 = _gate_gap_ends[idx]
		if gap_end == Vector2.ZERO:
			continue
		var delta := gap_end - post
		var length := delta.length()
		if length < 0.05:
			continue
		var mid := (post + gap_end) * 0.5
		var yaw := rad_to_deg(atan2(-delta.y, delta.x))
		var gy: float = TERRAIN_SCRIPT.height(mid.x, mid.y)
		var suffix := "Oest" if side < 0.0 else "Est"
		var visual: Node3D = _b.camp("palisade_wall", Vector3(mid.x, gy - 0.04, mid.y),
			yaw, 1.0, false, "AlaPorta" + suffix, parent)
		if visual != null and visual.get_child_count() > 0:
			var mesh_root := visual.get_child(0) as Node3D
			if mesh_root != null:
				var aabb := MansionAssets.local_aabb(mesh_root)
				if aabb.size.x > 0.01:
					visual.scale.x = (length + GATE_WING_OVERLAP) / aabb.size.x
		_b.add_wall_collision(parent, Vector3(post.x, 0.0, post.y),
			Vector3(gap_end.x, 0.0, gap_end.y), RING_COLLISION_THICK,
			RING_COLLISION_HEIGHT, gy - 0.15, "ColisioAlaPorta" + suffix)


func _group_at(parent: Node3D, xz: Vector3, yaw_deg: float, node_name: String) -> Node3D:
	var group := Node3D.new()
	group.name = node_name
	group.position = Vector3(xz.x, 0.0, xz.z)
	group.rotation_degrees.y = yaw_deg
	parent.add_child(group)
	return group


# ============================================================================
#  Torre de guaita
# ============================================================================

func _build_tower(parent: Node3D) -> void:
	var tower := Node3D.new()
	tower.name = "TorreDeGuaita"
	parent.add_child(tower)
	var gy: float = TERRAIN_SCRIPT.height(TOWER_POS.x, TOWER_POS.z)
	_b.camp("watchtower", Vector3(TOWER_POS.x, gy, TOWER_POS.z), 0.0, 1.0, false,
		"Torre", tower)
	# Col·lisió de les potes i del pis de la plataforma (on s'aguanta el vigilant).
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_b.add_box_collision(tower, Vector3(0.36, 4.5, 0.36),
				Vector3(TOWER_POS.x + sx * 1.68, gy + 2.25, TOWER_POS.z + sz * 1.68),
				0.0, "ColisioPotaTorre")
	var floor_top := gy + TOWER_PLATFORM_Y
	_b.add_box_collision(tower, Vector3(3.3, 0.22, 3.3),
		Vector3(TOWER_POS.x, floor_top - 0.11, TOWER_POS.z), 0.0, "ColisioPlataformaTorre")
	# Baranes ambientals perquè el vigilant no caigui si alguna empenta el mou.
	for spec in [[Vector3(0.0, 0.0, 1.42), Vector3(3.0, 1.1, 0.12)],
			[Vector3(1.42, 0.0, 0.0), Vector3(0.12, 1.1, 3.0)],
			[Vector3(-1.42, 0.0, 0.0), Vector3(0.12, 1.1, 3.0)]]:
		var off: Vector3 = spec[0]
		var size: Vector3 = spec[1]
		_b.add_box_collision(tower, size,
			Vector3(TOWER_POS.x + off.x, floor_top + 0.55, TOWER_POS.z + off.z),
			0.0, "ColisioBaranaTorre")
	# Fanal penjat sota la coberta: il·lumina el vigilant i la porta.
	var lantern := Vector3(TOWER_POS.x, gy, TOWER_POS.z) + TOWER_LANTERN_LOCAL
	FIRE_SCRIPT.add_light(tower, lantern, _b.WARM_LANTERN, 2.6, 11.5, false, false, 2.4,
		"LlumFanalTorre")
	# Un parell de pals amb calavera flanquegen la torre (un darrere i un abans).
	for spec in [[Vector3(8.95, 0.0, 15.95), -20.0], [Vector3(3.55, 0.0, 8.9), 15.0]]:
		var pos: Vector3 = spec[0]
		var py: float = TERRAIN_SCRIPT.height(pos.x, pos.z)
		_b.camp("skull_pike", Vector3(pos.x, py, pos.z), float(spec[1]), 0.9, false,
			"EstacaTorre", tower)


# ============================================================================
#  Torxes i estanques del camí d'aproximació
# ============================================================================

func _build_approach(parent: Node3D) -> void:
	var approach := Node3D.new()
	approach.name = "CamiDAproximacio"
	parent.add_child(approach)
	for spec in PATH_TORCHES:
		var z: float = spec[0]
		var cp := TERRAIN_SCRIPT.path_point_at(z)
		var pos := Vector3(cp.x + float(spec[1]), 0.0, z)
		_place_torch(approach, pos, float(spec[2]), "TorxaCami")
	for spec in GATE_TORCHES:
		_place_torch(approach, spec[0], float(spec[1]), "TorxaPorta")
	for spec in EXTRA_PIKES:
		var pos: Vector3 = spec[0]
		var gy: float = TERRAIN_SCRIPT.height(pos.x, pos.z)
		_b.camp("skull_pike", Vector3(pos.x, gy, pos.z), float(spec[1]), 0.9, false,
			"EstacaCami", approach)
		_b.add_cylinder_collision(approach, Vector3(pos.x, gy, pos.z), 0.15, 1.9, "ColisioEstaca")


func _place_torch(parent: Node3D, pos: Vector3, yaw_deg: float, node_name: String) -> void:
	var gy: float = TERRAIN_SCRIPT.height(pos.x, pos.z)
	_b.camp("torch_post", Vector3(pos.x, gy, pos.z), yaw_deg, 0.96, false, node_name, parent)
	_b.add_cylinder_collision(parent, Vector3(pos.x, gy, pos.z), 0.16, 2.5, "ColisioTorxa")
	FIRE_SCRIPT.add_light(parent, Vector3(pos.x + 0.1, gy + 2.88, pos.z + 0.04),
		_b.WARM_FIRE, 1.95, 10.5, false, false, pos.x * 0.37 + pos.z * 0.11, "LlumTorxa")
	FIRE_SCRIPT.add_particles(parent, Vector3(pos.x + 0.1, gy + 2.84, pos.z + 0.04),
		0.42, false, 6)
	FIRE_SCRIPT.add_flame(parent, Vector3(pos.x + 0.096, gy + 2.68, pos.z - 0.03),
		0.58, pos.x * 0.37 + pos.z * 0.19, "FlamaTorxa")
