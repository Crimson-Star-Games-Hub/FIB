class_name AnimatedScreens
extends RefCounted
## Pantalles en moviment de monitors, ordinadors, televisors i visors.
##
## Els GLB porten el vidre com una caixa fosca sense UV de pantalla. `attach()` en
## treu la cara del davant, hi posa coordenades de 0 a 1 i la col·loca uns
## mil·límetres endavant amb `animated_screen.gdshader`. El vidre original queda
## darrere, apagat. Tot comparteix un sol material: què mostra cada pantalla va
## als vèrtexs, i `StaticBatcher` les fusiona totes en una crida.
##
## Un model nou amb pantalla és una fila de `SCREENS`; una pantalla feta amb peces
## simples, una crida a `panel()`. Els textos són a `ScreenPages`.

enum Kind { TERMINAL, VITALS, TV, RADAR, SCOPE, READOUT, SPECIMEN }

const SHADER_PATH := "res://shaders/animated_screen.gdshader"
const MATERIAL_NAME := "MAT_AnimatedScreen"
const NODE_NAME := "PantallaAnimada"
const INTENSITY := 2.0
## Separació del vidre: tapa els traços modelats que alguns GLB hi porten a sobre.
const LIFT := 0.005
const GREEN := Color(0.30, 1.0, 0.50)
const AMBER := Color(1.0, 0.56, 0.15)
const RED := Color(1.0, 0.22, 0.10)
const TUBE := Color(0.62, 0.72, 0.80)
const BACK := Vector3(0, 0, -1)
## Una cara és del davant si mira com la principal: les corbes hi entren, els bisells no.
const FRONT_DOT := 0.75
## Angle mínim amb el davant del model perquè una cara pugui ser la de la pantalla.
const HINT_DOT := 0.2
const WELD := 0.0001
const GOLDEN := 0.618034

## Fitxer GLB -> material del vidre i què s'hi veu. `parts` va de la pantalla més
## gran a la més petita: [tipus, pàgina, color]. `skip` salta les més grans (marcs
## fets amb el mateix material). `front` és cap on mira, si no és +Z. `lift`, la
## separació del vidre si el traç modelat hi sobresurt més que `LIFT`.
const SCREENS := {
	"AH_CRTComputer": {"mat": "MAT_FnScreen", "parts": [[Kind.TERMINAL, ScreenPages.Page.CENSUS, GREEN]]},
	"BH_ReceptionCounter": {"mat": "MAT_FnScreen", "front": BACK,
		"parts": [[Kind.TERMINAL, ScreenPages.Page.ADMISSIONS, GREEN]]},
	"BH_NurseStation": {"mat": "MAT_FnScreen", "front": BACK, "parts": [[Kind.VITALS, 0, GREEN]]},
	"BH_FloorMonitor": {"mat": "MAT_FnScreen", "parts": [[Kind.VITALS, 0, GREEN]]},
	"BH_AnesthesiaMachine": {"mat": "MAT_FnScreen", "parts": [[Kind.VITALS, 0, GREEN]]},
	"BH_DefibCart": {"mat": "MAT_FnScreen", "parts": [[Kind.VITALS, 0, GREEN]]},
	"BH_IVStand": {"mat": "MAT_FnScreen", "parts": [[Kind.READOUT, ScreenPages.Page.PUMP, GREEN]]},
	"BH_VendingMachine": {"mat": "MAT_FnScreen", "parts": [[Kind.READOUT, ScreenPages.Page.VENDING, RED]]},
	"BH_WallTV": {"mat": "MAT_FnScreen", "parts": [[Kind.TV, 0, TUBE]]},
	"RB_MotelTV": {"mat": "MAT_FnScreen", "parts": [[Kind.TV, 0, TUBE]]},
	"BK_Console": {"mat": "MAT_ScreenAmber", "parts": [[Kind.TERMINAL, ScreenPages.Page.BUNKER, AMBER]]},
	"BK_RadioUnit": {"mat": "MAT_ScreenAmber", "parts": [[Kind.READOUT, ScreenPages.Page.RADIO, AMBER]]},
	"BK_SecurityDesk": {"mat": "MAT_ScreenGreen", "front": BACK,
		"parts": [[Kind.TERMINAL, ScreenPages.Page.GUARD, GREEN], [Kind.RADAR, 0, GREEN]]},
	"BK_ControlTerminal": {"mat": "MAT_TerminalScreen", "parts": [[Kind.TERMINAL, ScreenPages.Page.LOCKED, AMBER]]},
	"HE_ControlTerminal": {"mat": "MAT_TerminalScreen", "skip": 1,
		"parts": [[Kind.TERMINAL, ScreenPages.Page.LOCKED, AMBER], [Kind.SCOPE, 0, AMBER]]},
	"RV_TerminalGreen": {"mat": "MAT_RvTexGlow_terminal_verde",
		"parts": [[Kind.TERMINAL, ScreenPages.Page.ARCHIVE, GREEN]]},
	"RV_CommandConsole": {"mat": "MAT_RvTexGlow_terminal_verde", "also": "MAT_FnScreen",
		"parts": [[Kind.TERMINAL, ScreenPages.Page.ARCHIVE, GREEN]], "also_parts": [[Kind.RADAR, 0, GREEN]]},
	"RV_ControlConsole": {"mat": "MAT_FnScreen", "lift": 0.009, "parts": [[Kind.SCOPE, 0, GREEN]]},
	"RV_CryoPod": {"mat": "MAT_FnScreen", "parts": [[Kind.VITALS, 0, GREEN]]},
	"RV_ElectronMicroscope": {"mat": "MAT_RvScreenGreen", "parts": [[Kind.SPECIMEN, 0, GREEN]]},
	"RV_Oscilloscope": {"mat": "MAT_FnScreen", "lift": 0.009, "parts": [[Kind.SCOPE, 0, GREEN]]},
	"RV_SolarPanels": {"mat": "MAT_RvScreenGreen", "front": BACK,
		"parts": [[Kind.READOUT, ScreenPages.Page.BATTERY, GREEN]]},
	"RV_TvValve": {"mat": "MAT_FnScreen", "parts": [[Kind.TV, 0, TUBE]]},
	"RV_WallUnitBar": {"mat": "MAT_FnScreen", "parts": [[Kind.TV, 0, TUBE]]},
}

static var _material: ShaderMaterial
static var _glass: Dictionary = {}
static var _faces: Dictionary = {}
static var _made := 0


## Encén les pantalles d'un model acabat d'instanciar. Retorna quantes n'hi ha.
static func attach(inst: Node3D) -> int:
	if inst == null:
		return 0
	var sheet: Dictionary = SCREENS.get(inst.scene_file_path.get_file().get_basename(), {})
	if sheet.is_empty():
		return 0
	var lit := 0
	for mi: MeshInstance3D in inst.find_children("*", "MeshInstance3D", true, false):
		for surface in mi.mesh.get_surface_count():
			var src := mi.mesh.surface_get_material(surface)
			var mat_name := String(src.resource_name) if src != null else ""
			if mat_name == sheet.mat:
				lit += _light(mi, surface, sheet, sheet.parts)
			elif mat_name == sheet.get("also", ""):
				lit += _light(mi, surface, sheet, sheet.also_parts)
	return lit


## Pantalla plana solta, per a monitors fets amb peces simples. Mira cap a +Z.
static func panel(parent: Node, size: Vector2, pos: Vector3, yaw: float, kind: Kind,
		page: int = 0, tint: Color = GREEN) -> MeshInstance3D:
	var half := size * 0.5
	var face := {
		"verts": PackedVector3Array([Vector3(-half.x, half.y, 0), Vector3(half.x, half.y, 0),
			Vector3(half.x, -half.y, 0), Vector3(-half.x, -half.y, 0)]),
		"normals": PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK]),
		"uvs": PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]),
		"indices": PackedInt32Array([0, 1, 2, 0, 2, 3]),
		"size": size,
	}
	var out := _screen_node([face], [[kind, page, tint]])
	out.position = pos
	out.rotation.y = yaw
	parent.add_child(out)
	return out


static func material() -> ShaderMaterial:
	if _material == null:
		_material = ShaderMaterial.new()
		_material.resource_name = MATERIAL_NAME
		_material.shader = load(SHADER_PATH) as Shader
		_material.set_shader_parameter("glyphs", ScreenPages.glyph_atlas())
		_material.set_shader_parameter("pages", ScreenPages.text_texture())
		_material.set_shader_parameter("page_rows", ScreenPages.rows_table())
		_material.set_shader_parameter("intensity", INTENSITY)
		SurfaceLift.apply_named(_material, MATERIAL_NAME)
		refresh_calm()
	return _material


## Moviment reduït (accessibilitat): la neu va més lenta i la imatge no salta.
static func refresh_calm() -> void:
	if _material != null:
		_material.set_shader_parameter("calm", 1.0 if GameSettings.access[&"reduced_motion"] else 0.0)


## Dona material propi a la pantalla principal d'un model perquè pugui canviar sola
## amb `show_page()`. No la fusioneu: ha de penjar d'un node amb script.
static func isolate(root: Node) -> ShaderMaterial:
	var own: ShaderMaterial = null
	for mi: MeshInstance3D in root.find_children(NODE_NAME + "*", "MeshInstance3D", true, false):
		if own == null:
			own = material().duplicate() as ShaderMaterial
		mi.material_override = own
	return own


static func show_page(own: ShaderMaterial, page: int, tint: Color) -> void:
	if own == null:
		return
	own.set_shader_parameter("forced_page", page)
	own.set_shader_parameter("forced_tint", Vector3(tint.r, tint.g, tint.b))


static func _light(mi: MeshInstance3D, surface: int, sheet: Dictionary, parts: Array) -> int:
	var faces := faces_of(mi.mesh, surface, sheet.get("front", Vector3.BACK), sheet.get("lift", LIFT))
	faces = faces.slice(int(sheet.get("skip", 0)))
	if faces.is_empty():
		return 0
	mi.set_surface_override_material(surface, _dark_glass(mi.mesh.surface_get_material(surface).resource_name))
	var out := _screen_node(faces, parts)
	out.transform = mi.transform
	mi.get_parent().add_child(out, true)
	return faces.size()


## El vidre de sota deixa de fer llum, que ara la fa la imatge. Conserva el nom perquè
## els impactes i la separació de profunditat el tractin igual.
static func _dark_glass(mat_name: String) -> Material:
	if not _glass.has(mat_name):
		var glass := HeroMaterialLibrary.get_material("MAT_FnScreen").duplicate() as Material
		glass.resource_name = mat_name
		SurfaceLift.apply_named(glass, mat_name)
		_glass[mat_name] = glass
	return _glass[mat_name]


## Cares del davant de cada pantalla d'una superfície, de la més gran a la més petita.
static func faces_of(mesh: Mesh, surface: int, front: Vector3, lift: float = LIFT) -> Array:
	var key := "%d/%d" % [mesh.get_instance_id(), surface]
	if _faces.has(key):
		return _faces[key].faces
	var arrays := mesh.surface_get_arrays(surface)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices := PackedInt32Array(range(verts.size()))
	if arrays[Mesh.ARRAY_INDEX] != null:
		indices = arrays[Mesh.ARRAY_INDEX]
	var out: Array = []
	for piece: PackedInt32Array in _pieces(verts, indices):
		var face := _front_face(verts, normals, piece, front, lift)
		if face.is_empty():
			# Làmina impresa de doble cara amb la normal cap enrere: se'n fa l'altra cara.
			face = _front_face(verts, _negated(normals), _reversed(piece), front, lift)
		if not face.is_empty():
			out.append(face)
	out.sort_custom(func(a, b): return a.size.x * a.size.y > b.size.x * b.size.y)
	# Es guarda la malla perquè cap altra no n'hereti l'identificador.
	_faces[key] = {"mesh": mesh, "faces": out}
	return out


## Separa els triangles en peces que no es toquen: una per pantalla.
static func _pieces(verts: PackedVector3Array, indices: PackedInt32Array) -> Array:
	var welded := {}
	var owner := PackedInt32Array()
	for v in verts:
		owner.append(welded.get_or_add((v / WELD).round(), welded.size()))
	var link := PackedInt32Array(range(welded.size()))
	for i in range(0, indices.size(), 3):
		var a := _root(link, owner[indices[i]])
		link[_root(link, owner[indices[i + 1]])] = a
		link[_root(link, owner[indices[i + 2]])] = a
	var groups := {}
	for i in range(0, indices.size(), 3):
		var id := _root(link, owner[indices[i]])
		if not groups.has(id):
			groups[id] = PackedInt32Array()
		var group: PackedInt32Array = groups[id]
		group.append_array(indices.slice(i, i + 3))
		groups[id] = group
	return groups.values()


static func _root(link: PackedInt32Array, at: int) -> int:
	while link[at] != at:
		at = link[at]
	return at


static func _front_face(verts: PackedVector3Array, normals: PackedVector3Array,
		piece: PackedInt32Array, front: Vector3, lift: float) -> Dictionary:
	var facing := Vector3.ZERO
	var best := 0.0
	for i in range(0, piece.size(), 3):
		var n := _tri_normal(normals, piece, i)
		var area := (verts[piece[i + 1]] - verts[piece[i]]).cross(verts[piece[i + 2]] - verts[piece[i]]).length()
		if n.dot(front) > HINT_DOT and area > best:
			best = area
			facing = n
	if best <= 0.0:
		return {}
	var up := (Vector3.UP - facing * facing.y).normalized()
	var right := up.cross(facing)
	var out_verts := PackedVector3Array()
	var out_normals := PackedVector3Array()
	var flat := PackedVector2Array()
	var low := Vector2.INF
	var high := -Vector2.INF
	for i in range(0, piece.size(), 3):
		if _tri_normal(normals, piece, i).dot(facing) < FRONT_DOT:
			continue
		for k in 3:
			var v := verts[piece[i + k]]
			var at := Vector2(v.dot(right), -v.dot(up))
			low = low.min(at)
			high = high.max(at)
			flat.append(at)
			out_verts.append(v + facing * lift)
			out_normals.append(normals[piece[i + k]])
	var uvs := PackedVector2Array()
	for at in flat:
		uvs.append((at - low) / (high - low))
	return {"verts": out_verts, "normals": out_normals, "uvs": uvs,
		"indices": PackedInt32Array(range(out_verts.size())), "size": high - low}


static func _negated(normals: PackedVector3Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for n in normals:
		out.append(-n)
	return out


static func _reversed(piece: PackedInt32Array) -> PackedInt32Array:
	var out := piece.duplicate()
	out.reverse()
	return out


static func _tri_normal(normals: PackedVector3Array, piece: PackedInt32Array, i: int) -> Vector3:
	return (normals[piece[i]] + normals[piece[i + 1]] + normals[piece[i + 2]]).normalized()


static func _screen_node(faces: Array, parts: Array) -> MeshInstance3D:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var uvs := PackedVector2Array()
	var data := PackedVector2Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for i in faces.size():
		var face: Dictionary = faces[i]
		var part: Array = parts[mini(i, parts.size() - 1)]
		_made += 1
		var what := float(part[0]) + fposmod(_made * GOLDEN, 1.0) * 0.98
		var tint: Color = part[2]
		tint.a = float(part[1]) / ScreenPages.MAX_PAGES
		for index: int in face.indices:
			indices.append(verts.size() + index)
		verts.append_array(face.verts)
		normals.append_array(face.normals)
		uvs.append_array(face.uvs)
		for k in (face.verts as PackedVector3Array).size():
			data.append(Vector2(what, face.size.x / face.size.y))
			colors.append(tint)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = data
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var out := MeshInstance3D.new()
	out.name = NODE_NAME
	out.mesh = mesh
	out.material_override = material()
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return out
