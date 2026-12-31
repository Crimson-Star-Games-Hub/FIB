extends SceneTree
## Escriu la pàgina «Catàleg dels assets de reserva» a partir de les fitxes del kit.
##   Godot --headless --path fib --script res://tools/reserva_catalog.gd
## No s'edita a mà: es torna a generar quan s'hi afegeixen peces.

const PAGE := "res://documentation/FIB/Catàleg dels assets de reserva.md"
const TITLES := {
	"arquitectura": "Portes, tanques i façana", "artdeco": "Luxe art déco i casino", "carrer": "Carrer i parc",
	"comerc": "Bars i botigues", "cuina": "Cuina i menjar", "espectacle": "Fira, teatre, música i processó",
	"industria": "Indústria i obra", "institucional": "Escola, oficina i presó", "llums": "Il·luminació",
	"mar": "Port, barques i platja", "medic": "Laboratori i mèdic", "mobiliari": "Sala, dormitori i bany",
	"natura": "Plantes i jardí", "objectes": "Objectes, eines i equipatge", "refugi": "Refugi i defensa",
	"retols": "Rètols, neons i cartells", "runa": "Runa, deixalles i restes", "vehicles": "Vehicles",
	"vehicles_lleugers": "Motos, bicis i recanvis", "vida": "Bombones de butà",
}


func _process(_delta: float) -> bool:
	var assets: GDScript = load("res://scripts/reserva_assets.gd")
	var catalog: Dictionary = assets.catalog()
	var lines := PackedStringArray([
		"---", "tags: [assets, reserva, cataleg]", "---", "", "# Catàleg dels assets de reserva", "",
		"%d peces sense col·locar. Com es fan servir i com se n'afegeixen: [[Assets de reserva]]." % catalog.size(), "",
		"Pàgina generada amb `tools/reserva_catalog.gd`: no s'edita a mà. Mida en metres: ample × alt × fons.", "",
	])
	for family: String in assets.families():
		var ids := PackedStringArray(catalog.keys().filter(func(id: String) -> bool: return catalog[id].familia == family))
		ids.sort()
		lines.append_array(["## %s (`%s`, %d)" % [TITLES.get(family, family), family, ids.size()], "",
			"| Peça | Què és | Muntatge | Mida | Triangles | Etiquetes |", "|---|---|---|---|---|---|"])
		for id in ids:
			var sheet: Dictionary = catalog[id]
			lines.append("| `%s` | %s | %s | %.2f × %.2f × %.2f | %d | %s |" % [id, String(sheet.descripcio).replace("|", "/"),
				sheet.muntatge, sheet.mida[0], sheet.mida[1], sheet.mida[2], sheet.triangles, ", ".join(PackedStringArray(sheet.etiquetes))])
		lines.append("")
	var file := FileAccess.open(PAGE, FileAccess.WRITE)
	file.store_string("\n".join(lines))
	file.close()
	print("Catàleg: %d peces de %d famílies" % [catalog.size(), assets.families().size()])
	return true
