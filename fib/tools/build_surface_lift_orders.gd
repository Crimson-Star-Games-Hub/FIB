extends SceneTree
## Escriu `scripts/surface_lift_orders.gd`: reparteix els torns de `SurfaceLift` perquè dos materials que
## es toquen en algun lloc no comparteixin mai el mateix, sigui quin sigui l'ordre en què es visiten.
##   godot --headless --path fib --script res://tests/audit_zfight.gd > sortida.txt      (totes les escenes)
##   godot --headless --path fib --script res://tools/build_surface_lift_orders.gd -- sortida.txt [altres...]

const OUT := "res://scripts/surface_lift_orders.gd"
const MARK := "PARELLA "


func _initialize() -> void:
	var near := {}
	for path in OS.get_cmdline_user_args():
		for line in FileAccess.get_file_as_string(path).split("\n"):
			if line.begins_with(MARK):
				var pair := line.strip_edges().trim_prefix(MARK).split("|")
				for k in 2:
					near.get_or_add(pair[k], {})[pair[1 - k]] = true
	var ids := near.keys()
	# Primer els que en toquen més: són els que tenen menys torns per triar.
	ids.sort_custom(func(a: String, b: String) -> bool:
		return near[a].size() > near[b].size() or (near[a].size() == near[b].size() and a < b))
	var orders := {}
	var worst := 0
	for id: String in ids:
		var taken := {}
		for other: String in near[id]:
			if orders.has(other):
				taken[orders[other]] = true
		var n := 1
		while taken.has(n):
			n += 1
		orders[id] = n
		worst = maxi(worst, n)
	if ids.is_empty() or worst >= SurfaceLift.ORDERS:
		printerr("No es pot escriure la taula: %d materials, %d torns" % [ids.size(), worst])
		quit(1)
		return
	ids.sort()
	var lines := PackedStringArray(["## Torns de `SurfaceLift` dels materials que es toquen en algun lloc: \"família/nom\" -> torn.",
		"## L'escriu `tools/build_surface_lift_orders.gd` a partir de l'auditoria; no s'edita a mà.", "", "const ORDERS := {"])
	for id: String in ids:
		lines.append("\t\"%s\": %d," % [id, orders[id]])
	lines.append("}")
	var file := FileAccess.open(OUT, FileAccess.WRITE)
	file.store_string("\n".join(lines) + "\n")
	file.close()
	print("%d materials, %d torns" % [ids.size(), worst])
	quit()
