class_name CasaRasoLayout
extends RefCounted
## Mides i zones de l'**interior reutilitzable de les cases de El Raso**.
##
## Totes les cases dels veïns fan servir la mateixa escena (`casa_raso.tscn`) i,
## per tant, la mateixa planta: un menjador a la banda sud, la cuina al nord-oest
## i l'habitació al nord-est. És un pis humil de poble, obert, perquè l'NPC que
## entra empaitant-te pugui caminar en línia recta fins a tu sense encallar-se
## amb parets interiors.
##
## Les mides es fan servir a `casa_raso_shell.gd`, `casa_raso_props.gd`, al
## director de l'escena i (copiades, com ja passa amb el Motel) a
## `map_screen.gd`.

const X0 := -7.2
const X1 := 7.2
const Z0 := -6.2
const Z1 := 6.2
const WALL_T := 0.24
const FLOOR_H := 3.4
const DOOR_W := 1.6
const DOOR_H := 2.4

## Punt on apareix el jugador en entrar (dins del menjador, mirant al fons).
const ENTRANCE_POSITION := Vector3(0.0, 0.2, 4.6)
const ENTRANCE_YAW := 0.0

## Punt on apareix el testimoni que entra darrere del jugador. És just a dins
## de la porta, però separat del punt d'entrada perquè no es tapin els cossos.
const WITNESS_SPAWN := Vector3(0.0, 0.1, 5.7)

## Zones per al mapa. La casa no té parets interiors: són àrees obertes.
const ROOMS: Array = [
	{"name": "Menjador", "floor": 0, "x0": X0, "x1": X1, "z0": 0.0, "z1": Z1},
	{"name": "Cuina", "floor": 0, "x0": X0, "x1": 0.0, "z0": Z0, "z1": 0.0},
	{"name": "Habitació", "floor": 0, "x0": 0.0, "x1": X1, "z0": Z0, "z1": 0.0},
]

const BOUNDS := {"x0": -7.6, "x1": 7.6, "z0": -6.6, "z1": 6.6}

# --- Ancoratges del mobiliari ------------------------------------------------
const TABLE_POS := Vector3(-3.65, 0.0, 2.6)
const RUG_POS := Vector3(-3.65, 0.0, 2.6)
const COUCH_POS := Vector3(-6.66, 0.0, 1.55)
const KITCHEN_POS := Vector3(-6.75, 0.0, -3.88)
const BED_POS := Vector3(5.75, 0.0, -5.08)
const WARDROBE_POS := Vector3(6.76, 0.0, -1.45)
const CRATE_POS := Vector3(-2.4, 0.0, -5.35)

## Dins del menjador, davant de la porta, per rebre el jugador.
const DOORMAT_POS := Vector3(0.0, 0.0, 5.15)
