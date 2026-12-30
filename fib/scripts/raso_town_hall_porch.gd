class_name RasoTownHallPorch
extends RefCounted
## Col·lisions del porxo de l'**Ajuntament exterior** (`RB_TownHall`).
##
## Les dues columnes de formigó que flanquegen la porta queden per endavant de
## la caixa de col·lisió de l'edifici (`raso_world.gd`, `_build_town_hall()`),
## perquè el porxo imita la mida visible del GLB i no la del volum tancat. Així
## el jugador podia travessar-les. Aquest mòdul hi afegeix el fust i el
## basament de cada columna amb les mateixes mides que el generador
## (`raso_brutalist_source/pilot_town_hall.py`).
##
## Coordenades: centre de l'edifici `(cx, cz)`, origen a terra; el davant de la
## façana és +Z (el GLB té el front a Blender −Y).

## Desplaçament X de cada columna respecte del centre de l'Ajuntament (oest, est).
const COLUMN_XS := [-2.55, 2.55]
## Desplaçament Z de les columnes respecte del centre de l'Ajuntament.
const COLUMN_LOCAL_Z := 12.40
## Fust: 0,62 × 0,62 m de base i 4,60 m d'alçada (de terra a la llosa del porxo).
const SHAFT_SIZE := Vector3(0.62, 4.6, 0.62)
const SHAFT_CENTER_Y := 2.3
## Basament: 0,86 × 0,86 m i 0,28 m d'alçada.
const BASE_SIZE := Vector3(0.86, 0.28, 0.86)
const BASE_CENTER_Y := 0.14


## Crea les col·lisions de les dues columnes sota `parent` (l'edifici) amb el
## constructor de caixes del món (`_collision_box`).
static func build_colliders(world: Node, parent: Node3D, cx: float, cz: float) -> void:
	for i in range(COLUMN_XS.size()):
		var side := "Oest" if i == 0 else "Est"
		var x := cx + float(COLUMN_XS[i])
		var z := cz + COLUMN_LOCAL_Z
		var shaft: StaticBody3D = world._collision_box(SHAFT_SIZE,
			Vector3(x, SHAFT_CENTER_Y, z), parent)
		shaft.name = "ColisioColumnaAjuntament%sFust" % side
		var base: StaticBody3D = world._collision_box(BASE_SIZE,
			Vector3(x, BASE_CENTER_Y, z), parent)
		base.name = "ColisioColumnaAjuntament%sBasament" % side
