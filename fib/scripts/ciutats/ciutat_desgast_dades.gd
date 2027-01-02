extends RefCounted
## Quant acusa cada lloc un segle i mig d'abandonament. Qui no hi surt es queda net
## (Granada: el Tecnat la manté). Les peces les reparteix `ciutat_desgast.gd`.
##
##   "decay"     desgast dels materials: regalims, sutge, pintura que salta, esquerdes (0-1)
##   "molsa"     verd a peu de paret i de terra (0-1)
##   "cota"      alçada del terra, per saber on és el peu de paret
##   "runa", "brossa", "verd", "cotxes", "flota"   multiplicadors de cada família de `PECES`
##   "net"       [[x0, x1, z0, z1], ...] on no s'escampa res
##   "net_solids" el mateix, però només per al que fa nosa: hi creixen mates, i cap runa ni cap cotxe

const CIUTATS := {
	"zaragoza": {"decay": 0.9, "molsa": 0.6, "runa": 1.4, "brossa": 0.7, "verd": 1.6, "cotxes": 0.5,
		"net_solids": [[-66, 42, -148, -90], [-52, -40, -92, -52], [41, 60, -106, -90]]},
	"zaragoza_aljaferia": {"decay": 0.8, "molsa": 0.5, "runa": 0.9, "brossa": 0.4, "verd": 1.2, "cotxes": 0.6,
		"net_solids": [[-52, -26, 55, 66], [29.5, 43, 51, 61]]},
	"zaragoza_asamblea": {"decay": 0.22, "molsa": 0.0},
	"puerto_hundido": {"decay": 1.0, "molsa": 1.0, "runa": 1.0, "brossa": 1.0, "verd": 1.3, "flota": 1.0},
	"puerto_hundido_cauce": {"decay": 1.0, "molsa": 1.0, "cota": 0.5, "runa": 1.1, "brossa": 0.9, "verd": 1.5, "flota": 1.0},
	"puerto_hundido_dique": {"decay": 0.8, "molsa": 0.7, "cota": 0.5, "runa": 0.7, "brossa": 0.6, "verd": 0.9, "flota": 0.8, "cotxes": 0.4},
	"puerto_hundido_llotja": {"decay": 0.5, "molsa": 0.8, "flota": 0.7},
	"m_zero": {"decay": 1.0, "molsa": 0.1, "runa": 1.5, "brossa": 1.1, "verd": 0.25, "cotxes": 1.5},
	"m_zero_monumental": {"decay": 1.0, "molsa": 0.15, "runa": 1.3, "brossa": 1.2, "verd": 0.4, "cotxes": 1.2},
	"m_zero_metro": {"decay": 0.9, "molsa": 0.3, "runa": 0.9, "brossa": 1.3},
	"barcelona": {"decay": 0.95, "molsa": 0.6, "runa": 1.7, "brossa": 1.4, "verd": 1.6, "cotxes": 1.2},
	"barcelona_vella": {"decay": 0.95, "molsa": 0.7, "runa": 1.7, "brossa": 1.2, "verd": 1.2},
	"barcelona_port": {"decay": 0.9, "molsa": 0.5, "runa": 1.0, "brossa": 1.1, "verd": 1.0, "cotxes": 0.9},
	"barcelona_montjuic": {"decay": 0.75, "molsa": 0.8, "runa": 0.7, "brossa": 0.4, "verd": 2.0, "cotxes": 0.3},
	"barcelona_metro": {"decay": 0.95, "molsa": 0.4, "runa": 0.9, "brossa": 1.4},
	"caos_arrabal": {"runa": 1.5, "brossa": 1.8, "verd": 1.0, "cotxes": 1.2},
	"caos_casco": {"runa": 1.5, "brossa": 1.0, "verd": 1.2, "cotxes": 0.5},
	"caos_ensanche": {"runa": 1.8, "brossa": 1.2, "verd": 1.0, "cotxes": 1.3,
		"net": [[-42.0, -11.5, -34.0, -21.0]]},
	"caos_estacion": {"runa": 1.4, "brossa": 1.4, "verd": 1.3, "cotxes": 0.9},
}

## Peces que es repinten senceres: la sorra de la reserva és de platja i aquí hi ha terra.
const PINTA := {"RV_SandDrift": "MAT_KcRubblework"}

## [peça, família, lloc, quantes per cada 1.000 m², escala mínima, màxima, topa].
## Lloc: "paret" (arrambada, d'esquena al mur), "mur" (enfilada), "obert", "aigua".
const PECES := [
	["RV_RubbleLarge", "runa", "paret", 1.2, 0.8, 1.15, true],
	["RV_RubbleMedium", "runa", "paret", 3.2, 0.8, 1.3, true],
	["RV_RubbleSmall", "runa", "paret", 5.0, 0.7, 1.5, false],
	["RV_RubbleSmall", "runa", "obert", 2.4, 0.5, 1.1, false],
	["RV_BrickHeap", "runa", "paret", 2.4, 0.8, 1.3, false],
	["RV_RoofTileHeap", "runa", "paret", 1.0, 0.9, 1.2, false],
	["RV_CorniceFallen", "runa", "paret", 1.1, 0.8, 1.2, false],
	["RV_SlabFallen", "runa", "paret", 0.5, 0.8, 1.0, true],
	["RV_ColumnBroken", "runa", "paret", 0.3, 0.8, 1.0, true],
	["RV_BeamsCrossed", "runa", "paret", 0.6, 0.8, 1.0, true],
	["RV_SteelBeamBent", "runa", "obert", 0.4, 0.8, 1.0, false],
	["RV_AsphaltRubble", "runa", "obert", 1.3, 0.7, 1.2, false],
	["RV_PlasterDust", "runa", "paret", 4.0, 0.9, 1.8, false],
	["RV_GlassShards", "runa", "paret", 3.0, 0.9, 1.5, false],
	["RV_WindowTornOut", "runa", "paret", 1.0, 0.9, 1.1, false],
	["RV_DoorFallen", "runa", "paret", 0.6, 0.9, 1.0, false],
	["RV_SandDrift", "runa", "paret", 2.2, 0.8, 1.7, false],
	["RV_TrashHeap", "brossa", "paret", 1.0, 0.8, 1.1, false],
	["RV_TrashBags", "brossa", "paret", 1.0, 0.8, 1.1, false],
	["RV_FurniturePile", "brossa", "paret", 0.6, 0.9, 1.0, true],
	["RV_MattressRotten", "brossa", "paret", 0.4, 1.0, 1.0, false],
	["RV_TVBurst", "brossa", "paret", 0.4, 0.9, 1.0, false],
	["RV_ShelfCollapsed", "brossa", "paret", 0.4, 0.9, 1.0, false],
	["RV_CardboardFlat", "brossa", "obert", 1.0, 0.8, 1.2, false],
	["RV_CansBottles", "brossa", "paret", 1.6, 0.9, 1.1, false],
	["RV_PapersScattered", "brossa", "obert", 1.6, 0.8, 1.3, false],
	["RV_NewspapersScattered", "brossa", "obert", 0.9, 0.8, 1.2, false],
	["RV_CrackWeeds", "verd", "paret", 9.0, 0.8, 1.9, false],
	["RV_CrackWeeds", "verd", "obert", 9.0, 0.7, 1.5, false],
	["RV_ThistlesDry", "verd", "obert", 0.9, 0.6, 1.0, false],
	["RV_ThistlesDry", "verd", "paret", 3.0, 0.6, 1.1, false],
	["RV_Esparto", "verd", "paret", 1.3, 0.5, 0.9, false],
	["RV_SurfaceRoots", "verd", "paret", 0.4, 0.7, 1.1, false],
	["RV_IvyWallWide", "verd", "mur", 2.2, 0.9, 1.7, false],
	["RV_IvyWallNarrow", "verd", "mur", 1.6, 0.9, 1.6, false],
	["KC_CocheQuemado", "cotxes", "obert", 0.75, 1.0, 1.0, true],
	["RV_TrafficLightFallen", "cotxes", "obert", 0.35, 1.0, 1.0, false],
	["RV_LampFallen", "cotxes", "paret", 0.5, 1.0, 1.0, false],
	["RV_DoorFallen", "flota", "aigua", 1.0, 0.9, 1.0, false],
	["RV_CardboardFlat", "flota", "aigua", 2.0, 0.8, 1.2, false],
	["RV_CansBottles", "flota", "aigua", 2.6, 0.9, 1.3, false],
	["RV_TrashBags", "flota", "aigua", 1.0, 0.7, 0.9, false],
]
