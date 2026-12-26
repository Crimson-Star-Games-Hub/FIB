class_name RockAsset
extends RefCounted
## Rocs angulars generats proceduralment: icosaedres amb el radi desplaçat per
## soroll fractal, de manera que la silueta sigui irregular i trencada en lloc
## de l'esfera llisa que feia servir `boulder()` abans (els «ovals raros» que
## es veien al límit del mapa).
##
## El material ja porta normal map i triplanar (`MaterialFactory`), així que
## aquí només cal una forma de base irregular i normals radials suaus. Les
## malles són unitàries (radi ~1) perquè cada roc s'escalli amb la mida que li
## toca, igual que l'esfera que substituïa.

## Nombre de subdivisions de l'icosaedre. 3 dóna ~1.280 triangles, prou perquè
## un roc de 10-20 m no mostri cares planes evidents.
const SUBDIV_DEFAULT := 3
## Amplitud del desplaçament (en radi unitari). Valors alts fan rocs més
## escarpats i trencats; massa alt els fa punxeguts i difícils d'encaixar.
const DISPLACEMENT_DEFAULT := 0.26

## Caché per seed: dos rocs amb el mateix seed comparteixen la mateixa malla.
static var _cache: Dictionary = {}


## Retorna una malla de roc unitària (radi ~1) amb el relleu determinat pel
## `seed`. `subdiv` controla la suavitat i `displacement` l'escarpament.
static func rock_mesh(seed: int, subdiv := SUBDIV_DEFAULT,
		displacement := DISPLACEMENT_DEFAULT) -> ArrayMesh:
	var key := "%d|%d|%.4f" % [seed, subdiv, displacement]
	var cached: ArrayMesh = _cache.get(key)
	if cached != null:
		return cached

	var ic := _icosphere(subdiv)
	var verts: PackedVector3Array = ic["verts"]
	var tris: PackedInt32Array = ic["tris"]

	# Soroll de forma (freqüència baixa) + soroll de detall (freqüència alta).
	# En combinar-los, el roc té una silueta trencada i una superfície irregular.
	var shape := FastNoiseLite.new()
	shape.seed = seed
	shape.frequency = 0.6
	shape.fractal_octaves = 4
	shape.fractal_lacunarity = 2.1
	shape.fractal_gain = 0.5
	var detail := FastNoiseLite.new()
	detail.seed = seed + 131
	detail.frequency = 1.9
	detail.fractal_octaves = 3
	detail.fractal_lacunarity = 2.0
	detail.fractal_gain = 0.5

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0, tris.size(), 3):
		var ia := tris[i]
		var ib := tris[i + 1]
		var ic_i := tris[i + 2]
		var a := _displaced(verts[ia], shape, detail, displacement)
		var b := _displaced(verts[ib], shape, detail, displacement)
		var c := _displaced(verts[ic_i], shape, detail, displacement)
		# Godot considera front la cara en sentit horari: si el cross apunta
		# cap enfora, invertim l'ordre perquè no es descarti amb el backface
		# culling (mateix criteri que `MeshFactory._add_polygon`).
		var centroid := (a + b + c) * 0.3333333
		var face_normal := (b - a).cross(c - a)
		if face_normal.dot(centroid) > 0.0:
			_add_tri(st, a, verts[ia], c, verts[ic_i], b, verts[ib])
		else:
			_add_tri(st, a, verts[ia], b, verts[ib], c, verts[ic_i])
	st.generate_tangents()
	var mesh := st.commit()
	_cache[key] = mesh
	return mesh


## Desplaça una direcció unitària pel seu radi segons el soroll combinat.
static func _displaced(dir: Vector3, shape: FastNoiseLite, detail: FastNoiseLite,
		displacement: float) -> Vector3:
	var low := shape.get_noise_3dv(dir * 2.0)
	var high := detail.get_noise_3dv(dir * 5.0)
	var r := 1.0 + displacement * (low * 0.75 + high * 0.5)
	r = maxf(r, 0.55)
	return dir * r


static func _add_tri(st: SurfaceTool, a: Vector3, na: Vector3, b: Vector3, nb: Vector3,
		c: Vector3, nc: Vector3) -> void:
	st.set_normal(na)
	st.set_uv(Vector2(0.5 + a.x * 0.5, 0.5 + a.z * 0.5))
	st.add_vertex(a)
	st.set_normal(nb)
	st.set_uv(Vector2(0.5 + b.x * 0.5, 0.5 + b.z * 0.5))
	st.add_vertex(b)
	st.set_normal(nc)
	st.set_uv(Vector2(0.5 + c.x * 0.5, 0.5 + c.z * 0.5))
	st.add_vertex(c)


## Icosaedre subdividit sobre l'esfera unitat. Retorna `{ "verts": PackedVector3Array,
## "tris": PackedInt32Array }` amb els triangles en qualsevol sentit (el sentit
## es corregeix després, quan es munta la malla).
static func _icosphere(subdiv: int) -> Dictionary:
	var t := (1.0 + sqrt(5.0)) * 0.5
	# `Array[Vector3]` (per referència) perquè `_midpoint` hi afegeixi els punts
	# mitjans; al final es converteix a `PackedVector3Array`.
	var verts: Array[Vector3] = [
		Vector3(-1.0, t, 0.0), Vector3(1.0, t, 0.0), Vector3(-1.0, -t, 0.0), Vector3(1.0, -t, 0.0),
		Vector3(0.0, -1.0, t), Vector3(0.0, 1.0, t), Vector3(0.0, -1.0, -t), Vector3(0.0, 1.0, -t),
		Vector3(t, 0.0, -1.0), Vector3(t, 0.0, 1.0), Vector3(-t, 0.0, -1.0), Vector3(-t, 0.0, 1.0),
	]
	for i in verts.size():
		verts[i] = verts[i].normalized()
	var tris := PackedInt32Array([
		0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11,
		1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
		3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9,
		4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1,
	])
	var mid_cache := {}
	for _s in range(maxi(subdiv, 0)):
		var next := PackedInt32Array()
		for i in range(0, tris.size(), 3):
			var a := tris[i]
			var b := tris[i + 1]
			var c := tris[i + 2]
			var ab := _midpoint(verts, mid_cache, a, b)
			var bc := _midpoint(verts, mid_cache, b, c)
			var ca := _midpoint(verts, mid_cache, c, a)
			next.append(a); next.append(ab); next.append(ca)
			next.append(b); next.append(bc); next.append(ab)
			next.append(c); next.append(ca); next.append(bc)
			next.append(ab); next.append(bc); next.append(ca)
		tris = next
	return { "verts": PackedVector3Array(verts), "tris": tris }


## Punt mitjà normalitzat d'una aresta, deduplicat perquè la malla sigui tancada.
static func _midpoint(verts: Array[Vector3], cache: Dictionary, a: int, b: int) -> int:
	var key := "%d|%d" % [mini(a, b), maxi(a, b)]
	if cache.has(key):
		return cache[key]
	verts.append((verts[a] + verts[b]).normalized())
	var idx := verts.size() - 1
	cache[key] = idx
	return idx
