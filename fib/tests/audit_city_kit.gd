extends SceneTree
## Auditoria del Kit Ciudad i dels kits de ciutats i faccions, peça a peça: cares coplanars que parpellegen. Les peces
## soltes les avisa el generador de Blender (`loose_parts()` a `kit_lib.py`).
##
## Ús: godot --headless --path . --script res://tests/audit_city_kit.gd [-- 0/4 TEC_]
##     (0/4 = el primer de quatre blocs, per repartir la feina; TEC_ = només aquest prefix)

## Els plans que toquen a terra queden colgats: no compten.
const GROUND := 0.1

var _flicker := 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var share := PackedStringArray(["0", "1"])
	var prefix := ""
	for arg in OS.get_cmdline_user_args():
		if arg.contains("/"):
			share = arg.split("/")
		else:
			prefix = arg
	var assets := CityKit.names().filter(func(n: String) -> bool: return n.begins_with(prefix))
	assets.sort()
	for i in assets.size():
		if i % int(share[1]) == int(share[0]):
			_check(assets[i])
	print("=== Kit Ciudad: %d peces · PARPELLEIGS %d ===" % [assets.size(), _flicker])
	quit(0 if _flicker == 0 else 1)


## Dues cares al mateix pla només es donen per bones si els materials són de famílies
## diferents de `SurfaceLift`: dins d'una família, qui guanya depèn de l'ordre de càrrega.
func _check(asset: String) -> void:
	var model := CityKit.make(asset)
	root.add_child(model)
	var pairs := {}
	for hit in ZfightGuard.find_conflicts(model, {"max_conflicts": 4000}):
		var mats: Array = hit["materials"]
		if SurfaceLift.family_of(mats[0]) == SurfaceLift.family_of(mats[1]) \
				and not (hit["axis"] == 1 and absf(hit["plane"]) < GROUND):
			var key := "%s i %s" % [mats[0], mats[1]]
			if not pairs.has(key):
				pairs[key] = [0, hit["pos"]]
			pairs[key][0] += 1
	for key in pairs:
		_flicker += 1
		print("PARPELLEIG %s: %s, %d cares, a %s" % [asset, key, pairs[key][0], pairs[key][1]])
	model.free()
