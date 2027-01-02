class_name PresaAftermath
extends Node3D
## El que queda a la Presa quan s'ha decidit de qui és: qui hi munta guàrdia,
## quina tela hi penja o, si ha petat, la runa que talla la passera. Es
## reconstrueix dels flags cada cop que s'entra a Zaragoza.

const BANNERS := {"cde": "CDE_Bandera", "horda": "HOR_BanderaCapote"}
const BANNER_SPOTS: Array = [[Vector3(-34.0, 5.05, 8.6), 0.0], [Vector3(-22.0, 5.05, 8.6), 0.0],
	[Vector3(40.0, 5.05, 4.6), 0.0]]
const GUARD_SPOTS: Array = [[Vector3(-31.5, 5.1, 3.4), PI], [Vector3(-24.5, 5.1, 3.4), PI], [Vector3(43.0, 5.1, 1.5), 0.0]]
## Qui guarda la presa segons la decisió.
const GUARDS := {
	"assemblea": [&"cde", &"cde", &"cde"],
	"comuna": [&"cde", &"terra", &"portuari"],
	"tribut": [&"matador", &"horda", &"horda"],
	"purga": [&"penitent", &"penitent", &"horda"],
	"trencada": [],
}
## Runa de l'assut: [peça, posició, gir en graus].
const RUBBLE: Array = [
	["RV_RubbleMedium", Vector3(-45.3, 4.95, -12.0), 80.0],
	["RV_RubbleLarge", Vector3(-45.3, 4.9, -18.0), 90.0],
	["RV_RubbleMedium", Vector3(-45.3, 4.95, -24.5), 95.0],
]
const NpcFactoryScript := preload("res://scripts/npc_factory.gd")
const CAPTAIN_SPOT := Vector3(-27.0, 5.1, 5.4)
const SPRAY_AMOUNT := 260
const SPRAY_SPOTS: Array[Vector3] = [Vector3(-43.0, 2.6, -11.0), Vector3(-43.0, 2.6, -32.0)]

var decision := ""
var winner := "cde"


func _ready() -> void:
	var guards: Array = GUARDS.get(decision, [])
	for i in guards.size():
		var guard := WarFighters.spawn(self, guards[i], "presa_torn_%d" % i, i + 20, GUARD_SPOTS[i][0], GUARD_SPOTS[i][1],
			{"faction": Faction.CONFEDERACIO_EBRE if winner == "cde" else Faction.SEGONA_GRAN_HORDA,
				"proximity_line": _line(), "proximity_speaker": "Guàrdia"})
		if guard != null:
			guard.brother_in_arms = winner == PresaForces.player_side(DialogueManager.flags)
	if winner == "horda" and String(DialogueManager.get_flag("gascon_desti", "")) == "presonera" and decision != "trencada":
		_keep_captain()
	if decision == "trencada":
		_break_walkway()
		return
	if bool(DialogueManager.get_flag("presa_comporta_oberta", false)):
		# Les comportes obertes a mig combat continuen ruixant per damunt de l'assut.
		for at in SPRAY_SPOTS:
			spray(self, at)
	var cloth: String = BANNERS[winner]
	for spot: Array in BANNER_SPOTS:
		CityKit.spawn(self, cloth, spot[0], spot[1], true)


## La Capitana continua a la presa, que ningú més no sap fer anar.
func _keep_captain() -> void:
	if get_parent().get("battle") == null:
		NpcFactoryScript.spawn(self, {"id": "CapitanaPresonera", "display_name": "Capitana Gascón", "model_id": &"capitana_presa",
			"dialogue_id": &"gascon_presonera", "persistent_id": &"presa_oficial", "death_flag": &"presa_oficial_mort",
			"position": CAPTAIN_SPOT, "yaw": PI, "sleeps_at_night": false, "panic_immune": true})


func _line() -> String:
	match decision:
		"comuna": return "Torn de matí, un de cada casa. Encara ens mirem de reüll, però l'aigua surt."
		"tribut": return "Qui vulgui aigua, que porti alguna cosa a canvi."
		"purga": return "Aquí ja no es beu. Aquí es reseca."
	return "Pots passar. La passera, d'un en un."


func _break_walkway() -> void:
	for row: Array in RUBBLE:
		ReservaAssets.spawn(self, row[0], row[1], row[2], 1.0, true)
	for at in SPRAY_SPOTS:
		spray(self, at)


## Aigua que surt sense control per les comportes obertes. La crida també
## `PresaBattle` quan s'obren a mig combat: el mateix ruixat, en viu.
static func spray(parent: Node3D, at: Vector3) -> GPUParticles3D:
	var out := GPUParticles3D.new()
	out.name = "AiguaSenseFre"
	out.position = at
	out.amount = SPRAY_AMOUNT
	out.lifetime = 1.2
	out.preprocess = 1.2
	out.visibility_aabb = AABB(Vector3(-3, -4, -9), Vector3(14, 8, 18))
	out.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(0.4, 0.3, 7.0)
	process.direction = Vector3(1.0, 0.35, 0.0)
	process.spread = 16.0
	process.initial_velocity_min = 4.0
	process.initial_velocity_max = 7.5
	out.process_material = process
	var drop := QuadMesh.new()
	drop.size = Vector2(0.07, 0.34)
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.albedo_color = Color(0.78, 0.84, 0.86, 0.3)
	mat.roughness = 0.15
	drop.material = mat
	out.draw_pass_1 = drop
	parent.add_child(out)
	return out
