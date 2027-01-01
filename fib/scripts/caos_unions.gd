extends RefCounted
## Passos entre els districtes de Ciudad Caos, que es travessen caminant (`districte_transit.gd`).
##
## Cada pas és el mateix passadís cobert vist des dels dos districtes (`caos_pas.gd`): fa dues girades i des
## del mig no es veu cap de les dues boques. Allà és on es canvia de districte.
##   a        districte on porta
##   arrival  on s'apareix si encara no era a punt i cal passar per la pantalla de càrrega
##   node     nom del node de la sortida
##   at       centre del passadís, a terra
##   cap      cap on se surt
##   buit     amplada que hi ha entre els edificis del costat: el que sobra es tapia

const PASSOS := {
	"caos_arrabal": [
		{"a": "caos_casco", "arrival": &"caos_casco_from_arrabal", "title": "CASCO VIEJO", "node": "SortidaCascoViejo",
			"at": Vector3(0.0, 0.0, -48.8), "cap": Vector3.FORWARD, "buit": 10.6},
	],
	"caos_casco": [
		{"a": "caos_arrabal", "arrival": &"caos_arrabal_from_casco", "title": "EL ARRABAL", "node": "SortidaElArrabal",
			"at": Vector3(0.0, 0.0, 102.8), "cap": Vector3.BACK, "buit": 14.2},
		{"a": "caos_ensanche", "arrival": &"caos_ensanche_from_casco", "title": "EL ENSANCHE", "node": "SortidaEnsanche",
			"at": Vector3(-54.8, 0.0, -3.0), "cap": Vector3.LEFT, "buit": 14.2},
	],
	"caos_ensanche": [
		{"a": "caos_casco", "arrival": &"caos_casco_from_ensanche", "title": "CASCO VIEJO", "node": "SortidaCascoViejo",
			"at": Vector3(-54.8, 0.0, 0.0), "cap": Vector3.LEFT, "buit": 18.2},
		{"a": "caos_estacion", "arrival": &"caos_estacion_from_ensanche", "title": "LA ESTACIÓN", "node": "SortidaEstacion",
			"at": Vector3(0.0, 0.0, 53.4), "cap": Vector3.BACK, "buit": 18.2},
	],
	"caos_estacion": [
		{"a": "caos_ensanche", "arrival": &"caos_ensanche_from_estacion", "title": "EL ENSANCHE", "node": "SortidaElEnsanche",
			"at": Vector3(0.0, 0.0, -55.4), "cap": Vector3.FORWARD, "buit": 18.2},
	],
}
## Mitja fondària del tram que va de costat, que és on hi ha el pla del canvi.
const HALF := 1.5


## La dreta de qui surt: s'hi entra per aquest costat i es creua cap a l'esquerra.
static func dreta(pas: Dictionary) -> Vector3:
	return (pas["cap"] as Vector3).cross(Vector3.UP)


## Com a unió de `districte_unio.gd`, sense l'altre costat.
static func porta(pas: Dictionary) -> Dictionary:
	return {"at": pas["at"], "out": -dreta(pas), "half": HALF}


static func tornada(id: String, pas: Dictionary) -> Dictionary:
	for other: Dictionary in PASSOS[pas["a"]]:
		if other["a"] == id:
			return other
	return {}
