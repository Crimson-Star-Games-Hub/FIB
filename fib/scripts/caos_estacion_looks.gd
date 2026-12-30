extends RefCounted
## Aspecte de cada edifici de **La Estación 2.0**. Les mides són a
## `caos_estacion_blocks.gd` i no es toquen des d'aquí; les claus són les de
## `caos_ensanche_looks.gd` i `caos_arrabal_looks.gd`.
##
## Des del pati de vies es veuen les galeries de darrere dels blocs, amb la roba
## estesa; a la plaça hi ha els comerços dels viatgers.

const RAW := Color(0.60, 0.57, 0.51)
const RAW_WARM := Color(0.62, 0.55, 0.45)
const CREAM := Color(0.80, 0.71, 0.54)
const PINK := Color(0.75, 0.55, 0.48)
const SAND := Color(0.70, 0.62, 0.48)
const BRICK := Color(0.50, 0.33, 0.235)
const ALMAGRA := Color(0.60, 0.29, 0.21)
const STONE := Color(0.76, 0.70, 0.58)
const GREEN_CLOTH := Color(0.20, 0.36, 0.24)
const RED_CLOTH := Color(0.52, 0.17, 0.14)
const OCHRE_CLOTH := Color(0.68, 0.48, 0.20)
const BLUE_CLOTH := Color(0.20, 0.32, 0.46)

const LOOKS := {
	"DarreresPonent": {"style": &"popular_guix", "wall": CREAM, "side": SAND, "parapet": Color(0.74, 0.58, 0.44),
		"awning": GREEN_CLOTH, "stairs": {"e": [1]}},
	"DarreresLlevant": {"style": &"popular_formigo", "wall": RAW, "side": PINK, "parapet": Color(0.64, 0.58, 0.49),
		"awning": OCHRE_CLOTH, "stairs": {"w": [1]}},
	"EnsancheOest": {"style": &"popular_mao", "wall": BRICK, "side": SAND, "parapet": Color(0.70, 0.64, 0.52),
		"awning": RED_CLOTH, "base": &"local",
		"shops": {"s": ["PENSIÓN EL VIAJERO", "", "Bar La Vía", "BAR LA VÍA", "", "LAVANDERÍA LA ESPUMA", "", "CERRAJERÍA SOTO"]}},
	"EnsancheEst": {"style": &"popular_guix", "wall": PINK, "side": CREAM, "parapet": Color(0.80, 0.72, 0.58),
		"awning": BLUE_CLOTH, "base": &"local",
		"shops": {"s": ["MALETAS NAVARRO", "ESTANCO 14", "", "ULTRAMARINOS EL CARMEN", "", "ACADEMIA DE CONDUCTORES"]}},
	"EnsancheFons": {"style": &"avinguda_guix", "wall": SAND, "side": CREAM, "parapet": CREAM,
		"awning": GREEN_CLOTH, "balcony": &"parelles", "rail": &"barrots"},
	"OficinasEstacion": {"style": &"historic", "wall": ALMAGRA, "side": SAND, "parapet": STONE, "trim": STONE,
		"awning": GREEN_CLOTH, "shops": {"n": ["GUARDAMUEBLES LEVANTE", "portal", "PAQUETERÍA EXPRÉS"], "s": ["", "portal", ""]}},
}
