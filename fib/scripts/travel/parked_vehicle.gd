class_name ParkedVehicle
extends LookTarget
## Vehicle del jugador aparcat al món. [E] n'obre el panell (`VehicleScreen`). Els crea `VehicleYard`.

const LOOK_MARGIN := 0.15

var vehicle: StringName


func setup(id: StringName) -> void:
	vehicle = id
	name = "Vehicle_%s" % id
	var model := ReservaAssets.spawn(self, String(VehicleCatalog.TYPES[id]["model"]), Vector3.ZERO, 0.0, 1.0, true)
	var box := MansionAssets.local_aabb(model.get_child(0))
	prompt = "%s [E]" % VehicleCatalog.display_name(id)
	look_center = box.get_center()
	look_half = box.size * 0.5 - Vector3.ONE * LOOK_MARGIN
	prompt_height = box.end.y + 0.25
	reach = box.size.z * 0.5 + 1.4


func interact() -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud != null and hud.has_method("open_vehicle"):
		hud.call("open_vehicle", vehicle)
