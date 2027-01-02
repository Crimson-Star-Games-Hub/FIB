extends RefCounted
## Animació automàtica de tot el que es mou perquè hi ha vent o foc: draps
## (banderes i teles, via `FlagWind`) i focs (flama, partícules i llum
## pampallugant, via `CampFire`).
##
## Els carregadors de kits (`CityKit`, `ReservaAssets`, `MansionAssets`,
## `CampAssets`) hi criden en crear cada peça, perquè cap lloc de col·locació
## pugui deixar una bandera, una foguera o una tenda estàtica: va passar amb
## el campament de la Segunda Gran Horda al nord de Zaragoza, que col·locava
## les peces directes sense `FlagWind` ni foc.
##
##   AmbientFx.attach_piece(wrapper, "HOR_HogueraBidon")
##
## Nota: aquest fitxer no coneix `CityKit` (els carregadors li passen els
## ancoratges que necessiti) per no tancar un cicle de classes globals.

const CAMP_FIRE := preload("res://scripts/camp_fire.gd")
const META := &"fib_ambient_fx"
## Peces que cremen: flama animada + partícules + llum amb pampalluga.
const FIRE_WORDS: Array[String] = ["Hoguera", "Asador", "BarrelFire", "FirePit", "Torch", "Brazier", "Braser",
	"HornoComun", "fire_pit", "campfire", "torch_post", "hearth", "drug_still"]
## Peces amb espelmes o brasa sense flama gran: només la llum pampalluga.
const EMBER_WORDS: Array[String] = ["AltarCirios", "Cirio", "Candle", "candle"]
const FIRE_COLOR := Color(1.0, 0.62, 0.30)


## Anima una peça ja muntada sota `root`. Idempotent: una segona crida (p. ex.
## `MaquetaWorld` després de pintar) no duplica res. Amb `with_fires=false`
## només s'animen les teles (per a kits on el foc ja es posa a mà).
## `hint_pos` (local, FINIT) fa de base de la flama si la peça no té
## superfície de flama ni ancoratges (mode construcció); `light_pos` i
## `smoke_pos` són els ancoratges "light"/"smoke" del catàleg de la peça.
static func attach_piece(root: Node3D, asset: String, with_fires := true,
		hint_pos := Vector3.INF, light_pos := Vector3.INF, smoke_pos := Vector3.INF) -> void:
	if root == null or root.has_meta(META):
		return
	root.set_meta(META, true)
	FlagWind.animate(root)
	if with_fires:
		_attach_fire(root, asset, hint_pos, light_pos, smoke_pos)


static func _attach_fire(root: Node3D, asset: String, hint_pos: Vector3,
		light_pos: Vector3, smoke_pos: Vector3) -> void:
	var lower := asset.to_lower()
	var is_fire := FIRE_WORDS.any(func(w: String) -> bool: return w.to_lower() in lower)
	var is_ember := EMBER_WORDS.any(func(w: String) -> bool: return w.to_lower() in lower)
	if not is_fire and not is_ember:
		return
	if (root.find_child("LlumFlama", true, false) as Node) != null:
		return
	var base := Vector3.INF
	var size := 0.8
	var box := _flame_box(root)
	if box.has("box"):
		var bb: AABB = box["box"]
		base = Vector3(bb.get_center().x, bb.position.y, bb.get_center().z)
		size = clampf(bb.size.y, 0.35, 1.25)
	elif smoke_pos.x != INF:
		base = smoke_pos
	elif hint_pos.x != INF:
		base = hint_pos
	if light_pos.x == INF:
		light_pos = (base if base.x != INF else Vector3(0.0, 0.6, 0.0)) + Vector3(0.0, 0.5, 0.0)
	var seed := float(abs(hash(asset + str(root.position))) % 997) * 0.37
	CAMP_FIRE.add_light(root, light_pos, FIRE_COLOR, 1.9, 7.0, false, false, seed)
	if is_ember or base.x == INF:
		return
	# El model sovint ja porta una flama bakejada (MAT_*LampFire, MAT_*Flame):
	# es treu perquè no quedi congelada al costat de la flama animada.
	_clear_static_flames(root)
	CAMP_FIRE.add_flame(root, base, size, seed)
	CAMP_FIRE.add_particles(root, base, clampf(size + 0.25, 0.6, 1.3), true)


## Treu del model les superfícies de flama estàtica (les que duen
## `MAT_*Flame` o `MAT_*LampFire`) quan la flama animada n'agafa el relleu.
## Es duplica la malla per no tocar la compartida pel catàleg ni altres peces.
static func _clear_static_flames(root: Node3D) -> void:
	for raw in root.find_children("*", "MeshInstance3D", true, false):
		var mi := raw as MeshInstance3D
		if mi == null or not (mi.mesh is ArrayMesh):
			continue
		var mesh := mi.mesh as ArrayMesh
		var count := mesh.get_surface_count()
		var drop: Array[int] = []
		for i in count:
			if _is_flame_material(mesh.surface_get_material(i)) or _is_flame_material(mi.get_active_material(i)):
				drop.append(i)
		if drop.is_empty():
			continue
		var overrides := {}
		for i in count:
			var override := mi.get_surface_override_material(i)
			if override != null:
				overrides[i] = override
		var clean := mesh.duplicate() as ArrayMesh
		if clean == null:
			continue
		for i in range(count - 1, -1, -1):
			if drop.has(i):
				clean.surface_remove(i)
		for i in count:
			mi.set_surface_override_material(i, null)
		mi.mesh = clean
		var at := 0
		for i in count:
			if drop.has(i):
				continue
			if overrides.has(i):
				mi.set_surface_override_material(at, overrides[i])
			at += 1


static func _is_flame_material(mat: Material) -> bool:
	if mat == null:
		return false
	var text := String(mat.resource_name)
	return "Flame" in text or "LampFire" in text


## Caixa de les superfícies de flama del model (MAT_*Flame, MAT_*LampFire...),
## en coordenades locals de `root`; {} si la peça no en té cap.
static func _flame_box(root: Node3D) -> Dictionary:
	var acc := {"found": false, "box": AABB()}
	_walk(root, Transform3D.IDENTITY, acc, true)
	if not acc["found"]:
		return {}
	return {"box": acc["box"]}


static func _walk(node: Node, xf: Transform3D, acc: Dictionary, is_root: bool) -> void:
	var here := xf
	if not is_root and node is Node3D:
		here = xf * (node as Node3D).transform
	if node is MeshInstance3D and (node as MeshInstance3D).mesh is ArrayMesh:
		var mi := node as MeshInstance3D
		for i in mi.mesh.get_surface_count():
			if not (_is_flame_material(mi.mesh.surface_get_material(i)) or _is_flame_material(mi.get_active_material(i))):
				continue
			var arrays := (mi.mesh as ArrayMesh).surface_get_arrays(i)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			for v in verts:
				var p := here * v
				if not acc["found"]:
					acc["box"] = AABB(p, Vector3.ZERO)
					acc["found"] = true
				else:
					acc["box"] = (acc["box"] as AABB).expand(p)
	for child in node.get_children():
		_walk(child, here, acc, false)
