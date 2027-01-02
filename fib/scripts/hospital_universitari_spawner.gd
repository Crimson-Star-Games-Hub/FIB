extends "res://scripts/npc_roster_spawner.gd"
## Gent genèrica del **campus de l'Hospital Universitari de Terrassa**: personal
## de porta, un pacient que fa crosses i un visitant. L'única amb nom és la
## Doctora Vila, que respon per Terra Lliure. També hi ha les dues proves de
## la gesta «Sota les benes». Vegeu [[Missions principals]].

const DIA := &"hospital_universitari"

## Armari de la subestació i caixa del moll del magatzem: el que troba qui busca Terra Lliure.
const CABINET := Vector3(-38.6, 0.1, 15.6)
const CRATE := Vector3(-29.0, 1.1, -9.1)
const LOOKING := {"flag": "gesta_terra_iniciada", "value": true}


func _ready() -> void:
	super()
	DialoguePoint.place(self, CABINET, "[E] Mirar l'armari", &"terra_campus", LOOKING)
	ReservaAssets.spawn(self, "RV_CrateStraw", CRATE, 12.0)
	DialoguePoint.place(self, CRATE, "[E] Mirar les caixes", &"terra_magatzem", LOOKING, Vector3(0.0, 0.25, 0.0))


func persistent_prefix() -> String:
	return "hospital_universitari"


func defaults() -> Dictionary:
	return {"faction": &"terra_lliure", "sleeps_at_night": false, "detection_radius": 4.0}


func roster() -> Array:
	var out: Array = [
		{
			"id": "DoctoraVila", "display_name": "Doctora Vila", "model_id": &"doctora_vila",
			"dialogue_id": &"hospital_doctora", "position": Vector3(4.6, 0.05, -31.0), "yaw": PI,
		},
		_staff("InfermeraPorta", "Infermera de porta", 7101, Vector3(-7.3, 0.05, -33.4), PI),
		_person("PacientCrosses", "Pacient", 7102,
			[Vector3(-12.0, 0.0, -28.0), Vector3(-12.0, 0.0, -8.0)]),
		_person("Visitant", "Visitant", 7103,
			[Vector3(6.0, 0.0, -20.0), Vector3(6.0, 0.0, 20.0)]),
	]
	# Conseqüència de l'exposició: la Confederació vigila la porta.
	if bool(DialogueManager.get_flag("terra_lliure_exposada", false)):
		out.append({
			"id": "GuardaHospital", "display_name": "Guàrdia de la CdE",
			"model_id": &"guarda", "dialogue_id": &"",
			"faction": &"confederacio_ebre",
			"position": Vector3(-2.0, 0.05, -31.0), "yaw": PI,
			"sleeps_at_night": false, "faction_guard": true,
			"combat_weapon": &"pistola_plom",
		})
	return out


## Personal amb bata, però cara i roba barrejades com la resta de genèrics.
static func _staff(id: String, nom: String, seed_value: int, at: Vector3, yaw: float) -> Dictionary:
	var profile := CharacterStyleLibrary.habitant_profile(seed_value)
	profile.merge({"top": &"bata_metge", "bottom": &"pantalons_grisos", "dirt": 0.15}, true)
	return {
		"id": id, "display_name": nom,
		"model_id": RasoCommunity.GENERIC_MODEL, "style_profile": profile,
		"dialogue_id": DIA, "position": at, "yaw": yaw,
	}


static func _person(id: String, nom: String, seed_value: int, route: Array) -> Dictionary:
	return {
		"id": id, "display_name": nom,
		"model_id": RasoCommunity.GENERIC_MODEL,
		"style_profile": CharacterStyleLibrary.habitant_profile(seed_value),
		"dialogue_id": DIA, "position": route[0], "yaw": 0.0,
		"patrol_route": route, "patrol_speed": 0.7, "patrol_wait": 5.0,
	}
