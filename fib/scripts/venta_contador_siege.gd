extends Node3D
## El que va quedar de l'última nit de l'Alcalde a la Venta del Contador: tres androides de la Guàrdia a terra (es
## poden escorcollar), els mobles apilats contra el forat de la paret, la sang i els tres llocs que es miren amb
## [E]. Si la ventera ja l'ha enterrat, la tomba és sota els xiprers.

const ANDROID := "res://scripts/guardia_android.gd"
## [id, posició, gir]. El primer és el que arriba més lluny; el tercer va entrar per la paret.
const WRECKS := [
	[&"venta_contador_android_1", Vector3(9.4, 0.0, -2.2), 0.6],
	[&"venta_contador_android_2", Vector3(12.4, 0.0, 6.6), 2.5],
	[&"venta_contador_android_3", Vector3(21.2, 0.05, 7.4), -1.9],
]
## [peça, posició, gir, sòlida]
const REMAINS := [
	["RV_BarricadeFurniture", Vector3(20.6, 0.05, 4.2), 180.0, true],
	["RV_BentwoodChairFallen", Vector3(23.4, 0.05, 1.9), 40.0, false],
	["RV_RoofTileHeap", Vector3(24.3, 0.05, 7.8), 20.0, true],
	["RV_RoofTileHeap", Vector3(15.5, 0.0, 9.0), 110.0, true],
	["RV_BeamsCrossed", Vector3(15.6, 0.0, 12.6), 35.0, true],
	["RV_DuffelBag", Vector3(17.35, 0.0, 5.0), 78.0, false],
]
const GRAVE := Vector3(30.6, 0.0, -14.6)
## [mena, posició, mida, gir]
const STAINS := [
	["blood_splat", Vector3(20.2, 0.06, 2.0), Vector2(1.3, 1.3), 20.0],
	["blood_stain", Vector3(18.6, 0.06, 0.2), Vector2(0.8, 1.2), 80.0],
	["blood_stain", Vector3(17.1, 0.03, 2.0), Vector2(0.7, 1.1), 10.0],
	["blood_stain", Vector3(17.25, 0.03, 3.8), Vector2(1.5, 1.7), 0.0],
	["oil_stain", Vector3(9.4, 0.03, -2.2), Vector2(2.4, 2.2), 30.0],
	["oil_stain", Vector3(12.4, 0.03, 6.6), Vector2(2.2, 2.4), 0.0],
	["oil_stain", Vector3(21.2, 0.06, 7.4), Vector2(2.0, 2.0), 60.0],
]
## On descansa l'arma: a la falda.
const LAP := Vector3(17.02, 0.36, 3.86)
const LAP_TURN := Vector3(0.0, 14.0, 90.0)
const DRY_BLOOD := Color(0.30, 0.10, 0.08)


func _ready() -> void:
	for row: Array in WRECKS:
		_wreck(row[0], row[1], row[2])
	for row: Array in REMAINS:
		var piece := ReservaAssets.spawn(self, row[0], row[1], row[2], 1.0, row[3])
		if piece != null and row[3]:
			PropCollision.add_for_prop(piece, MansionAssets.local_aabb(piece.get_child(0)), row[0])
	for row: Array in STAINS:
		var stain := DecalDresser.make_floor(row[0], row[1], row[2], deg_to_rad(row[3]))
		if String(row[0]).begins_with("blood"):
			stain.modulate = DRY_BLOOD
		add_child(stain)
	DialoguePoint.place(self, Vector3(8.3, 0.0, -1.2), "[E] Mirar la màquina", &"venta_maquina", {}, Vector3(0.0, 0.6, 0.0))
	DialoguePoint.place(self, Vector3(21.0, 0.0, 2.6), "[E] Mirar la sala", &"venta_dins")
	var buried := bool(DialogueManager.get_flag("alcalde_enterrat", false))
	if buried:
		ReservaAssets.spawn(self, "RV_GraveMakeshift", GRAVE, 90.0)
	else:
		DialoguePoint.place(self, Vector3(17.2, 0.0, 4.95), "[E] Mirar la porta", &"alcalde_rastre", {},
			Vector3(0.0, 0.3, 0.0))
		_weapon_on_his_lap()


func _wreck(id: StringName, at: Vector3, yaw: float) -> void:
	# Per ruta, no per `class_name`: així funciona també sense la caché global.
	var android: Node3D = load(ANDROID).new()
	android.name = String(id)
	android.persistent_id = id
	android.porta_clau = false
	android.spawn_as_corpse = true
	android.position = at
	android.rotation.y = yaw
	add_child(android)


## L'arma és botí del cos: la que es veu desapareix quan algú se l'endú.
func _weapon_on_his_lap() -> void:
	var body := get_parent().get_node_or_null("AlcaldeVenta") as NPC
	if body == null or body._corpse.corpse_loot == null:
		return
	var loot: CorpseLoot = body._corpse.corpse_loot
	var id := NpcWeaponLibrary.default_for(&"alcalde", &"alcalde")
	if not loot.loot_entries().any(func(entry: Dictionary) -> bool: return StringName(String(entry["id"])) == id):
		return
	var gun := HeroWeaponLibrary.make_world(ItemDB.by_id(id).model_id())
	gun.name = "ArmaAlcalde"
	gun.position = LAP
	gun.rotation_degrees = LAP_TURN
	add_child(gun)
	loot.item_taken.connect(func(taken: StringName, _count: int) -> void:
		if taken == id and is_instance_valid(gun):
			gun.queue_free())
