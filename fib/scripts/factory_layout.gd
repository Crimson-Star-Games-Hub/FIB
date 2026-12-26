class_name FactoryLayout
extends RefCounted
## Mides i zones compartides per les **tres fàbriques bessones** del polígon
## industrial de El Raso. Les tres naus exteriors són gairebé iguals
## (`raso_world.gd`); els interiors comparteixen aquesta planta i només canvien
## la producció i la decoració.
##
## Convenció: X cap a l'est, Z cap al sud, Y amunt. L'entrada és a la cantonada
## nord-oest (X = −11,5, Z = −10), igual que la porta de la façana exterior.
## La nau ocupa X −15..15 i Z −10..10, amb una franja de serveis al nord
## (oficina, vestidor, moll de càrrega i sala tècnica) i la gran nau al sud.
##
## Les mides han de coincidir amb les definicions de `MapScreen` per a cada
## fàbrica; si es mou una paret, actualitzeu totes dues bandes.

const FLOOR_H := 10.0
const WALL_T := 0.5
const X_HALF := 15.0
const Z_HALF := 10.0
const INNER_X := X_HALF - WALL_T * 0.5
const INNER_Z := Z_HALF - WALL_T * 0.5

## Paret que separa la franja de serveis de la nau principal.
const SERVICE_Z := -5.0

## Porta d'entrada i sortida cap a El Raso (façana nord).
const ENTRANCE_X := -11.5
const DOOR_W := 2.0
const DOOR_H := 2.8

## Moll de càrrega: obertura ampla al nord, tancada amb persiana metàl·lica.
const DOCK_X := 0.0
const DOCK_W := 8.0
const DOCK_H := 6.0

## Particions de la franja de serveis.
const OFFICE_X := -9.0
const VESTIDOR_X := -4.0
const TECH_X := 4.0
const OFFICE_DOOR_X := -11.5
const VESTIDOR_DOOR_X := -6.5
const TECH_DOOR_X := 9.5
const INNER_DOOR_W := 1.8
const INNER_DOOR_H := 2.6

## Dades de cada fàbrica: títol, escena, identificador de tornada i noms de les
## zones específiques que també es fan servir al mapa i als rètols.
const THEMES := {
	"conserves": {
		"title": "CONSERVAS DEL MAR",
		"scene_id": "fabrica_conserves",
		"return_arrival": &"raso_from_fabrica_conserves",
		"tech_name": "Cambra freda",
		"hall_name": "Nau d'enllaunat",
	},
	"hierros": {
		"title": "HIERROS DEL MAR",
		"scene_id": "fabrica_hierros",
		"return_arrival": &"raso_from_fabrica_hierros",
		"tech_name": "Tall de ferro",
		"hall_name": "Nau de forja",
	},
	"textiles": {
		"title": "TEXTILES RUIZ",
		"scene_id": "fabrica_textiles",
		"return_arrival": &"raso_from_fabrica_textiles",
		"tech_name": "Tintoreria",
		"hall_name": "Nau de telers",
	},
}
