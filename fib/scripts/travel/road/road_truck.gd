class_name RoadTruck
extends StaticBody3D
## El camió de la caravana que es defensa en una escorta: qui porta arma de foc hi dispara
## (`npc_hostility.gd`, grup `defended`). Fumeja quan va malament i, si es perd, s'encén.

const MODEL := "SCO_CamionCaravana"
const CAMP_FIRE := preload("res://scripts/camp_fire.gd")
const SMOKE_AT := 0.6
const WARN_AT: Array[float] = [0.6, 0.3]
## Motor i caixa, en coordenades del camió.
const ENGINE := Vector3(0.0, 1.9, 3.0)
const CARGO := Vector3(0.0, 2.6, -0.8)
const LABEL_HEIGHT := 4.1

signal lost

var max_hp := 1.0
var hp := 1.0
var _label: Label3D
var _warned := 0


func setup(health: float) -> void:
	name = "CamioCaravana"
	max_hp = health
	hp = health
	add_to_group("defended")
	CityKit.spawn(self, MODEL, Vector3.ZERO, 0.0, false)
	for raw: Array in CityKit.catalog()[MODEL]["solids"]:
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(raw[3], raw[4], raw[5])
		shape.shape = box
		shape.position = Vector3(raw[0], raw[1], raw[2])
		add_child(shape)
	_label = Label3D.new()
	_label.font_size = 26
	_label.outline_size = 8
	# Es llegeix igual de lluny que de prop: en ple combat cal saber quant aguanta.
	_label.fixed_size = true
	_label.no_depth_test = true
	_label.pixel_size = 0.0012
	_label.modulate = LookTarget.PROMPT_COLOR
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.position = Vector3.UP * LABEL_HEIGHT
	add_child(_label)
	_refresh()


func is_dead() -> bool:
	return hp <= 0.0


## Els trets del jugador i dels guardes no li fan res: el que compta és aturar els altres.
func take_damage_from(_damage_type: StringName, amount: float, attacker_team: StringName = &"player") -> float:
	if is_dead() or attacker_team == &"player":
		return 0.0
	var before := hp
	hp = maxf(0.0, hp - amount)
	_refresh()
	if hp <= max_hp * SMOKE_AT and before > max_hp * SMOKE_AT:
		CAMP_FIRE.add_particles(self, ENGINE, 0.9, true, 6)
	if _warned < WARN_AT.size() and hp <= max_hp * WARN_AT[_warned] and not is_dead():
		_warned += 1
		SoundCues.notify(self, "Disparen al camió", global_position)
		get_tree().call_group("hud", "show_feedback", "EL CAMIÓ NO AGUANTARÀ GAIRE", "damage")
	if is_dead():
		_burn()
	return before - hp


func _refresh() -> void:
	_label.text = "CAMIÓ · %d %%" % ceili(hp / max_hp * 100.0)


func _burn() -> void:
	_label.visible = false
	remove_from_group("defended")
	SoundCues.notify(self, "El camió s'encén", global_position)
	for at: Vector3 in [ENGINE, CARGO]:
		CAMP_FIRE.add_flame(self, at, 2.4, at.z)
		CAMP_FIRE.add_particles(self, at, 1.6, true, 30)
		DistrictShadows.limit_light(CAMP_FIRE.add_light(self, at + Vector3.UP * 1.4, Color(1.0, 0.5, 0.2), 6.0, 18.0, true))
	lost.emit()
