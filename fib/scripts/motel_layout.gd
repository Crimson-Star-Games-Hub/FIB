class_name MotelLayout
extends RefCounted
## Constants compartides de l'interior del Motel de El Raso: mides, límits,
## alçades i la llista d'habitacions. Les fan servir `motel_world.gd` (estructura)
## i `motel_props.gd` (mobiliari, portes, rètols i llums) perquè el plànol
## coincideixi amb el món.

const FLOOR_H := 4.0
const WALL_T := 0.3
const X0 := -18.0
const X1 := 15.0
const Z0 := -14.0
const Z1 := 14.0
const CORRIDOR_Z := 3.0
const CORRIDOR_X0 := -6.0
const CORRIDOR_X1 := 15.0
const DOOR_W := 1.2
const DOOR_H := 2.3
const ROOM_CENTERS: Array[float] = [-2.5, 4.5, 11.5]

## Segona planta: el sostre de la planta baixa fa de forjat i la planta alta
## arrenca a `UPPER_FLOOR_Y` amb una alçada lliure de `UPPER_FLOOR_H`. El
## perímetre i el passadís són els mateixos que a baix.
const UPPER_FLOOR_Y := 4.4
const UPPER_FLOOR_H := 3.6
const UPPER_ROOF_T := 0.2

## Escala interior darrere la recepció (racó nord-oest), encastada al buit del
## forjat. Puja cap a l'est des d'un petit replà d'entrada fins al replà alt.
const STAIR_HOLE_X0 := -18.0
const STAIR_HOLE_X1 := -11.9
const STAIR_HOLE_Z0 := -14.0
const STAIR_HOLE_Z1 := -11.25
const STAIR_RUN_X0 := -16.6
const STAIR_RUN_X1 := -11.9
const STAIR_Z0 := -13.8
const STAIR_Z1 := -11.35
const STAIR_STEPS := 14
const STAIR_RISE := UPPER_FLOOR_Y / float(STAIR_STEPS)

## Porta de sortida al balcó de la planta alta (façana oest).
const UPPER_BALCONY_DOOR_Z := 10.0

## [número, x0, x1, costat (+1 sud, −1 nord), color del cobrellit, variant]
const ROOMS: Array = [
	{"num": 1, "x0": -6.0, "x1": 1.0, "side": 1, "color": Color(0.36, 0.09, 0.08), "variant": "desk"},
	{"num": 2, "x0": 1.0, "x1": 8.0, "side": 1, "color": Color(0.09, 0.25, 0.21), "variant": "wardrobe"},
	{"num": 3, "x0": 8.0, "x1": 15.0, "side": 1, "color": Color(0.46, 0.14, 0.10), "variant": "messy"},
	{"num": 4, "x0": -6.0, "x1": 1.0, "side": -1, "color": Color(0.18, 0.20, 0.31), "variant": "wardrobe"},
	{"num": 5, "x0": 1.0, "x1": 8.0, "side": -1, "color": Color(0.30, 0.25, 0.11), "variant": "desk"},
	{"num": 6, "x0": 8.0, "x1": 15.0, "side": -1, "color": Color(0.27, 0.10, 0.26), "variant": "broken"},
]

## Habitació on el jugador pot construir (vegeu `MotelBuildRoom`).
const BUILD_ROOM := 6

## Habitacions de la planta alta (7..12), amb la mateixa planta que les de
## baix però una combinació pròpia de colors i variants.
const UPPER_ROOMS: Array = [
	{"num": 7, "x0": -6.0, "x1": 1.0, "side": 1, "color": Color(0.20, 0.16, 0.10), "variant": "wardrobe"},
	{"num": 8, "x0": 1.0, "x1": 8.0, "side": 1, "color": Color(0.12, 0.20, 0.26), "variant": "desk"},
	{"num": 9, "x0": 8.0, "x1": 15.0, "side": 1, "color": Color(0.28, 0.12, 0.16), "variant": "broken"},
	{"num": 10, "x0": -6.0, "x1": 1.0, "side": -1, "color": Color(0.16, 0.24, 0.13), "variant": "desk"},
	{"num": 11, "x0": 1.0, "x1": 8.0, "side": -1, "color": Color(0.26, 0.18, 0.30), "variant": "wardrobe"},
	{"num": 12, "x0": 8.0, "x1": 15.0, "side": -1, "color": Color(0.11, 0.11, 0.13), "variant": "messy"},
]
