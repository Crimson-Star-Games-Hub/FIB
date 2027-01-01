---
tags: [ubicacio, barcelona, hospital]
---

# Hospital Universitari de Terrassa

L'Hospital Universitari de Terrassa (Consorci Sanitari de Terrassa, carrer de Torrebonica), entre Terrassa i Sabadell: el primer node provincial satèl·lit de la província de Barcelona, a tocar de la capital. Terrassa i Sabadell seran dues ubicacions més de la mateixa província, a banda i banda de l'hospital ([[TO DO]]).

- **Ids:** `hospital_universitari` (exterior) i `hospital_universitari_interior` (planta baixa). El `provincial` de les dues fitxes és `hospital_universitari`, perquè el mapa provincial el reconegui com a node propi i no com la capital.
- **Descobriment:** es descobreix automàticament en descobrir Barcelona (`GameState.discover_provincial_location()`), a 1 ració de la capital. S'hi viatja des del mapa provincial amb `fast_travel_hospital_universitari`; l'exterior té porta de camí cap al mapa com les capitals. A les partides desades abans que existís, Barcelona ja hi era descoberta sense l'hospital: en carregar-les s'hi afegeix (migració a `game_state.gd`, amb lectura defensiva a les consultes de descoberta).
- **Exterior** (`maqueta_hospital_universitari.gd`): campus amb vial d'accés des de Barcelona, tòtem `HUT_Totem` a l'entrada, explanada amb font i ambulància, l'edifici principal muntat amb el kit `HUT_` del PR 33 (bloc de 40 × 16 m: façanes de 8 m alternades, entrada amb marquesina i el nom en lletres de volum, cantonades i cobertes a 14,4 m; les unions s'encavalquen ~0,4 m de disseny, com diu el README del kit, i són a `TOGETHER` de `maqueta_check.gd`), l'estructura d'aparcament a llevant, el magatzem de servei a ponent i la subestació amb el grup electrogen.
- **Interior** (`maqueta_hospital_universitari_interior.gd`, maqueta interior com el metro de Barcelona): vestíbul i recepció (amb la placa `HUT_Placa` a la paret del sud), consultes externes, laboratori i farmàcia, passadís central i les dues sales de llits amb la llitera moderna `HUT_Llitera`. No es fa servir `HospitalShell` perquè la seva planta està lligada a la de l'Hospital Central d'El Raso.
- **Gent:** només NPCs genèrics del Consorci (personal de porta, recepció i passadís; pacients i visitants) amb un diàleg genèric (`dialogues/hospital_universitari.json`). Els personatges únics de l'hospital queden per a una sessió posterior.
- **Kit `HUT_`:** generadors a `assets/models/hospital_universitari_source/` (i el seu `README.md`, que diu com es munta un bloc), models a `assets/models/hospital_universitari/` i textures dels rètols a `assets/materials/hospital_universitari/`. Registrat a `CityKit.KITS` com els altres kits; el catàleg el regenera `tools/city_kit_catalog.gd`. Vegeu [[Workflow OpenCode + Claude (gràfics)]].
- **Pendent:** els personatges únics de l'hospital (vegeu [[TO DO]]).

Proves: `fib/tests/test_hospital_universitari.gd` (ubicació i kit `HUT_`), l'auditoria `tests/audit_city_kit.gd -- HUT_`, i els comprovadors `maqueta.bat hospital_universitari` i `maqueta.bat hospital_universitari_interior` a `DEFECTES 0`.
