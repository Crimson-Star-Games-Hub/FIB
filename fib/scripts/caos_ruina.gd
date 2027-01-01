extends RefCounted
## On i com està destruïda Ciudad Caos. Les mides dels edificis són a `caos_<districte>_blocks.gd`.
##
##   FERIDES: edifici -> [[cara, lloc al llarg (0-1), cota del centre, mig ample, mig alt, radi de la runa], ...]
##     Una runa de radi 0 no n'hi posa. Davant d'una porta, d'un pas o d'algú que hi treballa, 0.
##   La mateixa taula val per a tots els districtes: cap nom d'edifici es repeteix.

const MAX_WOUNDS := 4
## De 0 (ciutat habitada i cuidada) a 1: vidres trencats, sutge i guix caigut de totes les façanes.
const ESTAT := 0.62

const FERIDES := {
	# El Arrabal
	"BlocNordOest": [["e", 0.30, 22.0, 4.6, 6.4, 3.6]],
	"BlocSudOest": [["e", 0.55, 19.0, 4.4, 6.5, 0.0]],
	"BlocSudEst": [["w", 0.45, 25.0, 4.2, 7.0, 0.0]],
	"LinealNordEst": [["s", 0.42, 12.0, 4.2, 4.6, 3.2]],
	"TorrePati": [["w", 0.35, 25.5, 2.6, 5.4, 0.0]],
	"BlocLlevant": [["w", 0.50, 30.0, 4.0, 7.5, 0.0]],
	"BlocPosada": [["w", 0.85, 17.5, 3.0, 4.0, 0.0]],
	# El Casco Viejo
	"MayorEstSud": [["s", 0.72, 18.5, 3.4, 5.2, 0.0]],
	"MayorOestNord": [["n", 0.30, 12.0, 3.6, 4.4, 3.0]],
	"PonentNord": [["s", 0.35, 13.5, 3.2, 5.0, 0.0], ["e", 0.72, 14.0, 4.4, 5.6, 3.4]],
	"CosoEst": [["w", 0.35, 13.5, 4.2, 5.2, 3.4]],
	"RiberaEstB": [["s", 0.45, 14.5, 3.8, 5.0, 0.0]],
	"FonsPalacio": [["s", 0.80, 14.0, 4.5, 5.5, 0.0]],
	"RibaSudB": [["n", 0.45, 17.0, 4.5, 6.0, 0.0]],
	"RibaSudC": [["n", 0.60, 21.5, 4.0, 6.5, 0.0]],
	# El Ensanche
	"AvenidaNordB": [["s", 0.30, 33.0, 4.4, 7.5, 0.0]],
	"AvenidaSudB": [["n", 0.62, 30.0, 3.8, 7.0, 0.0]],
	"AvenidaSudC": [["e", 0.50, 26.0, 4.0, 6.5, 3.4]],
	"PlazaSudEst": [["w", 0.40, 22.0, 3.6, 6.0, 0.0]],
	"PlazaNordEst": [["n", 0.55, 16.0, 4.4, 5.6, 3.2]],
	"LlevantEst": [["w", 0.28, 24.0, 4.6, 6.2, 0.0]],
	"PopularSudOest": [["n", 0.66, 20.0, 3.4, 6.5, 0.0]],
	"PopularSudEst": [["n", 0.33, 24.0, 3.6, 7.5, 0.0]],
	"CasinoEnRuines": [["s", 0.24, 11.0, 5.6, 7.0, 5.2], ["s", 0.86, 9.5, 3.4, 4.2, 3.4]],
	# La Estación
	"DarreresPonent": [["e", 0.50, 20.0, 4.0, 7.0, 0.0], ["e", 0.90, 15.0, 3.6, 5.0, 3.0]],
	"DarreresLlevant": [["w", 0.30, 25.0, 4.2, 7.0, 0.0], ["w", 0.70, 15.0, 3.8, 5.6, 0.0]],
	"EnsancheOest": [["s", 0.62, 21.0, 4.0, 5.6, 0.0]],
	"EnsancheEst": [["s", 0.38, 26.0, 4.0, 6.6, 0.0]],
}


static func of(id: String) -> Array:
	return FERIDES.get(id, [])
