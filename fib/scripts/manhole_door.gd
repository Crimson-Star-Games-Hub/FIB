extends Door
## Tapa de clavegueram interactiva.
##
## És una `Door` especial: en lloc dels models de porta verticals, la frontissa
## porta el model HERO de Blender `HE_ManholeHatch` (tapa rodona de ferro
## colat amb anella, relleu i nansa) que, en obrir-se, gira cap amunt com una
## escotilla. La resta de la lògica (prompt, detecció del jugador, transició
## d'escena amb `LoadingScreen` i flag d'arribada) és la de `Door`.
##
## S'ha de col·locar girada -90° sobre l'eix X perquè quedi plana al terra:
## la cara del panell (local Z) passa a mirar cap amunt.

const HATCH_STYLE := &"manhole"
## Alçada del prompt sobre la tapa (local Z mirant amunt pel gir de la porta).
const HATCH_PROMPT_HEIGHT := 1.35


func _ready() -> void:
	metal_door = true
	door_style = HATCH_STYLE
	super._ready()
	# El prompt és fill de la porta (girada), així que local Z és la vertical.
	if _prompt != null:
		_prompt.position = Vector3(0.0, 0.0, HATCH_PROMPT_HEIGHT)
