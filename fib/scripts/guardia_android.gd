class_name GuardiaAndroid
extends Sentinel
## Android de la Guàrdia Atlàntica: la variant avançada de la Sentinella que
## va matar l'Alcalde. Immune als inhibidors (no l'afecta cap interferència:
## no es deixa intimidar, com tots els robots), xapa més gruixuda, més abast
## i l'ull vermell. Duu la clau orbital al xassís de transport: és el botí
## segur del cadàver. Vegeu [[Missions principals]].

const ANDROID_HP := 240.0
const ANDROID_DAMAGE := 26.0
const ANDROID_XP := 150
const ANDROID_SIGHT := 18.0
const ANDROID_RANGE := 17.0
const ANDROID_COOLDOWN := 1.8
const PLATING_ANDROID := {Attribute.PLOM: 18, Attribute.VIOLENCIA: 12, Attribute.VOLTAGE: 55}
const EYE_RED := Color(1.0, 0.16, 0.10)
const BODY_DARK := Color(0.13, 0.14, 0.17)

## Només la que va tornar de la venta porta la peça: les que hi van quedar, no.
var porta_clau := true


func _init() -> void:
	super()
	setup("Android de la Guàrdia", ANDROID_HP, ANDROID_DAMAGE, Attribute.VOLTAGE,
		ANDROID_XP, 0, PLATING_ANDROID)
	enemy_id = &"guardia_android"
	aggro_range = ANDROID_SIGHT
	attack_range = ANDROID_RANGE
	attack_cooldown = ANDROID_COOLDOWN
	chase_speed = 3.0
	patrol_speed = 1.2
	hearing_range = 14.0
	_eye_normal_color = EYE_RED


func _ready() -> void:
	super()
	if is_instance_valid(_eye_light):
		_eye_light.light_color = EYE_RED


## Mateix cos de sentinella, materials de campanya: xapa fosca, ull vermell.
func _build_visuals() -> void:
	super()
	if _body_mat != null:
		_body_mat.albedo_color = BODY_DARK
	if _eye_mat != null:
		_eye_mat.albedo_color = EYE_RED
		_eye_mat.emission = EYE_RED


func corpse_sure_loot() -> Array:
	if not porta_clau:
		# La càrrega que els quedava la van gastar tirant.
		return [{"id": &"bateria", "count": 1}]
	return [{"id": &"bateria", "count": 3},
		{"id": &"nucli_sentinella", "count": 1},
		{"id": &"clau_orbital", "count": 1}]
