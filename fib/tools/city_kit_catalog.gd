extends SceneTree
## Escriu la pàgina «Catàleg dels kits de ciutats» a partir de les fitxes i de la
## descripció que porta cada peça al seu generador de Blender.
##   Godot --headless --path fib --script res://tools/city_kit_catalog.gd
## No s'edita a mà: es torna a generar quan s'hi afegeixen peces.

const PAGE := "res://documentation/FIB/Catàleg dels kits de ciutats.md"
const SOURCES: Array[String] = ["res://assets/models/ciutats_source/", "res://assets/models/hospital_universitari_source/"]
const TITLES := {
	"CDE_": "Confederació de l'Ebre", "HOR_": "Segona Gran Horda", "TEC_": "Tecnat d'Al-Andalus",
	"SCO_": "Sindicat Comercial de l'Onyer", "GRX_": "Granada", "VLC_": "Puerto Hundido (València)",
	"MZ_": "M-Zero (Madrid)", "ZGZ_": "Zaragoza", "BCN_": "Barcelona",
	"HUT_": "Hospital Universitari de Terrassa", "HOS_": "Hospital genèric",
}


func _process(_delta: float) -> bool:
	var kit: GDScript = load("res://scripts/city_kit.gd")
	var catalog: Dictionary = kit.catalog()
	var notes := _notes()
	var body := PackedStringArray()
	var total := 0
	for prefix: String in TITLES:
		var ids: Array = catalog.keys().filter(func(id: String) -> bool: return id.begins_with(prefix))
		ids.sort()
		total += ids.size()
		body.append_array(["## %s (`%s`, %d)" % [TITLES[prefix], prefix, ids.size()], "",
			"| Peça | Què és | Grup | Mida | Petjada: x / z | Portes: x, y, z, cap a on | Triangles | Descripció |", "|---|---|---|---|---|---|---|---|"])
		for id: String in ids:
			var spec: Dictionary = catalog[id]
			var box: AABB = kit.bounds(id)
			var size := box.size
			body.append("| `%s` | %s | %s | %.1f × %.1f × %.1f | %.1f a %.1f / %.1f a %.1f | %s | %d | %s |" % [id, spec["title"], spec["group"],
				size.x, size.y, size.z, box.position.x, box.end.x, box.position.z, box.end.z, _doors(kit.anchors(id, "door")),
				spec["tris"], notes.get(id, "")])
		body.append("")
	var head := PackedStringArray([
		"---", "tags: [assets, ciutats, cataleg]", "---", "", "# Catàleg dels kits de ciutats", "",
		"%d peces per a les cinc ciutats, les quatre faccions i l'Hospital Universitari de Terrassa, la majoria fetes servir a les maquetes de `scenes/maquetes/`. El disseny i els districtes són a [[Pla dels kits de ciutats]] i com es munten, a [[Guia per muntar les ciutats]]." % total, "",
		"Pàgina generada amb `tools/city_kit_catalog.gd`: no s'edita a mà. Mida en metres: ample × alt × fons. La **petjada** i les **portes** són en coordenades de Godot respecte de l'origen de la peça, amb gir 0 (el davant mira al sud, +Z): serveixen per calcular on posar-la. A les descripcions, en canvi, les coordenades són les de Blender: la z és l'alçada i el davant mira a -Y.", "",
	])
	var file := FileAccess.open(PAGE, FileAccess.WRITE)
	file.store_string("\n".join(head + body))
	file.close()
	print("Catàleg: %d peces, %d amb descripció" % [total, notes.size()])
	return true


## Portes en coordenades de Godot, amb la cara cap on s'obren si la peça té gir 0.
func _doors(doors: Array) -> String:
	const SIDES := {0: "sud", 90: "est", 180: "nord", -90: "oest", -180: "nord", 270: "oest"}
	var out := PackedStringArray()
	for door: Dictionary in doors:
		var at: Vector3 = door["position"]
		out.append("%.1f, %.1f, %.1f %s" % [at.x, at.y, at.z, SIDES.get(int(door["yaw"]), "%d°" % int(door["yaw"]))])
	return "; ".join(out) if not out.is_empty() else "–"


## Nom de la peça -> primer comentari de la seva funció al generador.
func _notes() -> Dictionary:
	var found := {}
	var text_of := RegEx.create_from_string("def \\w+\\([^)]*\\):\\s*\"\"\"([\\s\\S]*?)\"\"\"")
	var spaces := RegEx.create_from_string("\\s+")
	for folder in SOURCES:
		for name in DirAccess.get_files_at(folder):
			if not name.ends_with(".py"):
				continue
			for block in FileAccess.get_file_as_string(folder + name).split("@asset(\"").slice(1):
				var hit := text_of.search(block)
				if hit != null:
					found[block.get_slice("\"", 0)] = spaces.sub(hit.get_string(1).strip_edges(), " ", true).replace("|", "/")
	return found
