extends RefCounted
## El que hi ha per trobar a cada fàbrica, a part del botí corrent dels mobles.
## Conserves no en té: allà hi ha gent (`conserves_spawner.gd`).

## Hierros del Mar: material a la sala que ronda la tercera sentinella.
const HIERROS_GUARDED: Array[Dictionary] = [
	{"id": &"kit_reparacio", "count": 2, "at": Vector3(12.6, 0.02, -5.7)},
	{"id": &"bateria", "count": 4, "at": Vector3(13.2, 0.02, -5.9)},
	{"id": &"corretja_motor", "count": 1, "at": Vector3(12.0, 0.02, -5.4)},
]
## Textiles Ruiz: caixa dels Vàndalos al racó sud-est, darrere el teler esclafat.
const STASH_POSITION := Vector3(13.75, 0.0, 9.1)
const STASH_LOCK := 15
const STASH_ID := &"textiles_amagatall"


static func stash_entries() -> Array:
	return [
		{"id": &"casaca_tintorer", "count": 1},
		{"id": ItemDB.VAINES_ITEM_ID, "count": 70},
		{"id": &"municio_plom", "count": 18},
		{"id": &"banda_medicinal", "count": 2},
	]


static func build(theme: String, parent: Node3D) -> void:
	match theme:
		"hierros":
			for spec in HIERROS_GUARDED:
				var pickup := ItemPickup.new()
				pickup.name = "Guardat_%s" % spec["id"]
				pickup.item_id = spec["id"]
				pickup.count = spec["count"]
				pickup.persistent_id = StringName("hierros_%s" % spec["id"])
				pickup.position = spec["at"]
				parent.add_child(pickup)
		"textiles":
			var stash := LootContainer.new()
			stash.name = "AmagatallVandalos"
			stash.kind = LootContainer.Kind.CAIXA
			stash.persistent_id = STASH_ID
			stash.initial_entries = stash_entries()
			stash.lock = SkillLock.new(SkillLock.FORCED, STASH_LOCK)
			stash.position = STASH_POSITION
			stash.rotation.y = 0.2
			parent.add_child(stash)
