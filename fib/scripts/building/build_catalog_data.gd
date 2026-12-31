extends RefCounted
## Dades del catàleg de construcció (`BuildCatalog`): categories i kits. Les
## files són a les taules `build_catalog_*.gd`, agrupades per procedència.
##
## Cada fila és [àlies, nom, categoria, muntatge, material, opcions]:
## - muntatge: `floor` (a terra o a sobre d'una altra peça), `wall` o `ceiling`;
## - material: una clau de `BuildCosts.RECIPES`;
## - opcions: `light` (posició local i ja escalada, color, energia i abast),
##   `function` (`bed` o `crafting`), `front` (-1 si una peça de paret mira cap
##   a -Z) i `scale` (peces massa grans per a una habitació).

const Interiors := preload("res://scripts/building/build_catalog_interiors.gd")
const PublicPlaces := preload("res://scripts/building/build_catalog_public.gd")
const Yard := preload("res://scripts/building/build_catalog_yard.gd")

const CATEGORIES: Array = [
	{"id": &"structure", "label": "Estructura"},
	{"id": &"beds", "label": "Dormitori"},
	{"id": &"seats", "label": "Seients"},
	{"id": &"tables", "label": "Taules"},
	{"id": &"storage", "label": "Emmagatzematge"},
	{"id": &"lights", "label": "Llums"},
	{"id": &"walls", "label": "Parets"},
	{"id": &"decor", "label": "Decoració"},
	{"id": &"small", "label": "Objectes petits"},
	{"id": &"kitchen", "label": "Cuina i bany"},
	{"id": &"medical", "label": "Hospital"},
	{"id": &"church", "label": "Església i catacumbes"},
	{"id": &"industry", "label": "Indústria"},
	{"id": &"outdoor", "label": "Exterior i hort"},
	{"id": &"ruins", "label": "Runa i deixalles"},
]

## Kit -> files. L'ordre és el de presentació dins de cada categoria.
const KITS := {
	&"struct": Yard.STRUCT,
	&"raso": Interiors.RASO,
	&"casa": Interiors.CASA,
	&"mansion": Interiors.MANSION,
	&"ajuntament": Interiors.AJUNTAMENT,
	&"extra": Yard.EXTRA,
	&"hospital": PublicPlaces.HOSPITAL,
	&"church": PublicPlaces.CHURCH,
	&"catacumbes": PublicPlaces.CATACUMBES,
	&"bunker": PublicPlaces.BUNKER,
	&"clavegueram": PublicPlaces.CLAVEGUERAM,
	&"factories": Yard.FACTORIES,
	&"platja": Yard.PLATJA,
	&"ranch": Yard.RANCH,
	&"camp": Yard.CAMP,
}
