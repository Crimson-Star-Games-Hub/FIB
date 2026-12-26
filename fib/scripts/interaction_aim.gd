class_name InteractionAim
extends RefCounted
## Utilitats compartides per a la interacció [E]: trobar la càmera del jugador
## i mesurar com de centrat està un objectiu respecte del centre de la pantalla.
## Tots els interactuables (`Door`, `LootContainer`, `NPC`, `ItemPickup`...) i el
## gestor central `InteractionManager` fan servir aquestes funcions per no
## duplicar la detecció de mirada.

## Llindar per defecte del producte escalar entre la mirada i l'objectiu.
const DEFAULT_MIN_DOT := 0.8


## Retorna la càmera del jugador (o la indicada si `player` ja és una càmera o
## en té una de filla).
static func player_camera(player: Node3D = null) -> Camera3D:
	var p: Node3D = player
	if p == null or not is_instance_valid(p):
		var tree := Engine.get_main_loop() as SceneTree
		if tree == null:
			return null
		var found := tree.get_first_node_in_group("player")
		if found is Node3D:
			p = found as Node3D
	if p == null or not is_instance_valid(p):
		return null
	if p is Camera3D:
		return p as Camera3D
	var cam = p.get("camera")
	if cam is Camera3D:
		return cam as Camera3D
	var node := p.get_node_or_null("Head/Camera3D")
	if node is Camera3D:
		return node as Camera3D
	var direct := p.get_node_or_null("Camera3D")
	if direct is Camera3D:
		return direct as Camera3D
	return null


## Producte escalar entre la direcció de mira de la càmera i el vector cap a
## un punt del món (1 = exactament al centre de la pantalla).
static func dot_to(cam: Camera3D, world_point: Vector3) -> float:
	if cam == null:
		return -1.0
	var delta := world_point - cam.global_position
	if delta.length_squared() < 0.000001:
		return 0.0
	return (-cam.global_transform.basis.z).dot(delta.normalized())


## Millor producte escalar mirant una graella regular de punts dins d'una caixa
## local (`lo`..`hi`) transformada al món per `xform`.
static func best_grid_dot(cam: Camera3D, xform: Transform3D,
		lo: Vector3, hi: Vector3, counts: Vector3i) -> float:
	if cam == null:
		return -1.0
	var forward := -cam.global_transform.basis.z
	var origin := cam.global_position
	var ni := maxi(1, counts.x)
	var nj := maxi(1, counts.y)
	var nk := maxi(1, counts.z)
	var best := -1.0
	for i in range(ni):
		var x := lerpf(lo.x, hi.x, _axis_fraction(i, ni))
		for j in range(nj):
			var y := lerpf(lo.y, hi.y, _axis_fraction(j, nj))
			for k in range(nk):
				var z := lerpf(lo.z, hi.z, _axis_fraction(k, nk))
				var delta := xform * Vector3(x, y, z) - origin
				if delta.length_squared() < 0.000001:
					best = maxf(best, 1.0)
					continue
				best = maxf(best, forward.dot(delta.normalized()))
	return best


## Fracció 0..1 per a una mostra, repartida de punta a punta incloent-hi els
## extrems (com feien les graelles originals amb `lerpf(lo, hi, i/(n-1))`).
static func _axis_fraction(index: int, count: int) -> float:
	if count <= 1:
		return 0.5
	return float(index) / float(count - 1)
