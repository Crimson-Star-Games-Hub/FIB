---
tags: [ubicació, missions, viatges]
---

# Venta del Contador

Casa de camí al port, a mig camí entre Ciudad Caos i Granada. És de la província de Ciudad Caos, però tan lluny que al mapa global surt com a punt propi. S'hi va amb vehicle o amb la caravana, que hi para. A peu, no.

És on mor l'Alcalde (vegeu [[Missions principals]]). Abans del setge és una venta oberta: la **ventera** ven vi, sopa i benes. Ningú no sap per a qui comptava el Contador que li dona nom.

## Com és

- Casa emblanquinada d'una planta, amb el nom pintat a la façana. La meitat sud no té teulada des de fa molts anys.
- Davant, l'era: pou, abeurador i carro. Darrere, el corral i dos xiprers.
- Parada del traginer al costat de la carretera i sis places per deixar-hi vehicles, 25 m al sud.

## Què canvia

| Flag | Què es veu |
|---|---|
| cap | Casa oberta, la ventera a dins |
| `alcalde_emboscat` | Tres androides a terra, mobles apilats contra el forat de la paret, sang i l'Alcalde assegut a la porta. La ventera escombra a fora |
| `alcalde_enterrat` | La tomba és sota els xiprers; a la porta ja no hi ha ningú. Si no havies agafat les seves coses, la ventera avisa abans |

Mentre el jugador és a la venta, el setge no passa: es resol quan se'n va.

## Fitxers

| Peça | Fitxer |
|---|---|
| Fitxa (mapa, arribada, parada, aparcament) | `scripts/locations/venta_contador.gd` |
| Edifici i terreny | `scripts/travel/road/lloc_venta_contador.gd` (taula de `road_world.gd`) |
| Gent | `scripts/venta_contador_spawner.gd` |
| Restes del setge | `scripts/venta_contador_siege.gd` |
| Diàlegs | `ventera`, `alcalde_rastre`, `venta_maquina`, `venta_dins` |
| El que es veu passant | `travel_events/venta_del_port.json` |
| Proves | `test_rastre_alcalde`, `test_provincial_map`, `test_travel_events` |

## Com es fa un lloc a mig camí

Dins `LOCATIONS` de `provincial_map_data.gd`, el camp `global` diu on és al mapa global: aleshores surt com a punt propi i les distàncies es compten des d'allà. `stop: true` hi fa parar la caravana. La resta és una fitxa normal ([[Afegir una ubicació nova]]).
