extends SceneTree
## Escriu la pàgina «Catàleg dels kits de ciutats» a partir de les fitxes i de la
## descripció que porta cada peça al seu generador de Blender.
##   Godot --headless --path fib --script res://tools/city_kit_catalog.gd
## No s'edita a mà: es torna a generar quan s'hi afegeixen peces.

const PAGE := "res://documentation/FIB/Catàleg dels kits de ciutats.md"
const SOURCES := "res://assets/models/ciutats_source/"
const TITLES := {
	"CDE_": "Confederació de l'Ebre", "HOR_": "Segona Gran Horda", "TEC_": "Tecnat d'Al-Andalus",
	"SCO_": "Sindicat Comercial de l'Onyer", "GRX_": "Granada", "VLC_": "Puerto Hundido (València)",
	"MZ_": "M-Zero (Madrid)", "ZGZ_": "Zaragoza", "BCN_": "Barcelona",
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
			"| Peça | Què és | Grup | Mida | Triangles | Portes | Descripció |", "|---|---|---|---|---|---|---|"])
		for id: String in ids:
			var spec: Dictionary = catalog[id]
			var size: Vector3 = kit.bounds(id).size
			body.append("| `%s` | %s | %s | %.1f × %.1f × %.1f | %d | %d | %s |" % [id, spec["title"], spec["group"],
				size.x, size.y, size.z, spec["tris"], kit.anchors(id, "door").size(), notes.get(id, "")])
		body.append("")
	var head := PackedStringArray([
		"---", "tags: [assets, ciutats, cataleg]", "---", "", "# Catàleg dels kits de ciutats", "",
		"%d peces per a les cinc ciutats futures i les quatre faccions, encara sense lloc a cap escena. El disseny i els districtes són a [[Pla dels kits de ciutats]]." % total, "",
		"Pàgina generada amb `tools/city_kit_catalog.gd`: no s'edita a mà. Mida en metres: ample × alt × fons. A les descripcions, les coordenades són les de Blender: la z és l'alçada i el davant mira a -Y.", "",
	])
	var file := FileAccess.open(PAGE, FileAccess.WRITE)
	file.store_string("\n".join(head + body))
	file.close()
	print("Catàleg: %d peces, %d amb descripció" % [total, notes.size()])
	return true


## Nom de la peça -> primer comentari de la seva funció al generador.
func _notes() -> Dictionary:
	var found := {}
	var text_of := RegEx.create_from_string("def \\w+\\([^)]*\\):\\s*\"\"\"([\\s\\S]*?)\"\"\"")
	var spaces := RegEx.create_from_string("\\s+")
	for name in DirAccess.get_files_at(SOURCES):
		if not name.ends_with(".py"):
			continue
		for block in FileAccess.get_file_as_string(SOURCES + name).split("@asset(\"").slice(1):
			var hit := text_of.search(block)
			if hit != null:
				found[block.get_slice("\"", 0)] = spaces.sub(hit.get_string(1).strip_edges(), " ", true).replace("|", "/")
	return found
