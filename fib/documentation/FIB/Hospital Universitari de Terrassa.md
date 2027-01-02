---
tags: [ubicacio, barcelona, hospital]
---

# Hospital Universitari de Terrassa

L'Hospital Universitari de Terrassa (Consorci Sanitari de Terrassa, carrer de Torrebonica), entre Terrassa i Sabadell: el primer node provincial satèl·lit de la província de Barcelona, a tocar de la capital. Terrassa i Sabadell seran dues ubicacions més de la mateixa província, a banda i banda de l'hospital ([[TO DO]]).

- **Ids:** `hospital_universitari` (exterior) i `hospital_universitari_interior` (planta baixa). El `provincial` de les dues fitxes és `hospital_universitari`, perquè el mapa provincial el reconegui com a node propi i no com la capital.
- **Descobriment:** es descobreix automàticament en descobrir Barcelona (`GameState.discover_provincial_location()`), a 1 ració de la capital. S'hi viatja des del mapa provincial amb `fast_travel_hospital_universitari`; l'exterior té porta de camí cap al mapa com les capitals. A les partides desades abans que existís, Barcelona ja hi era descoberta sense l'hospital: en carregar-les s'hi afegeix (migració a `game_state.gd`, amb lectura defensiva a les consultes de descoberta).
- **Exterior** (`maqueta_hospital_universitari.gd`): un bloc de nou plantes i 76 m de llarg fet a partir de fotos de l'hospital de debò, amb un segle i mig d'abandonament. Dues ales d'arrebossat salmó, amb la pintura saltada fins al totxo, i la caixa d'escala entremig; al terrat, el nom en lletres de volum amb alguna lletra caiguda; al davant, el cos d'entrada de formigó amb aletes verticals i la marquesina, ensorrada al costat de llevant.
  - **Esfondraments:** a ponent han caigut les plantes de dalt de la cantonada i del tram del costat (es veuen els forjats trencats i les habitacions), i a l'ala de llevant falta un tram de les dues últimes plantes. La runa és al peu de cada forat, sense tapar cap pas.
  - **Terra Lliure:** dues banderes que onegen amb el vent com les altres (`FlagWind`), una al màstil de l'explanada i una sobre el cos d'entrada.
  - **Recinte:** x ±54, z -72 a 68, tancat amb runa al nord i marges de terra a la resta (`PERIMETRE`). A més del bloc hi ha el vial d'accés, el tòtem `HUT_Totem`, l'ambulància, l'aparcament a llevant, el magatzem de servei a ponent i la subestació amb el grup electrogen. S'entra a l'interior per les portes principals, amb `[E]`.
- **Interior** (`maqueta_hospital_universitari_interior.gd`, maqueta interior com el metro de Barcelona): vestíbul i recepció (amb la placa `HUT_Placa` a la paret del sud), consultes externes, laboratori i farmàcia, passadís central i les dues sales de llits amb la llitera moderna `HUT_Llitera`. No es fa servir `HospitalShell` perquè la seva planta està lligada a la de l'Hospital Central d'El Raso.
- **Gent:** la Doctora Vila és l'única NPC amb nom i model propi (`doctora_vila`, diàleg `dialogues/hospital_doctora.json`), i respon per Terra Lliure. La resta és personal genèric del Consorci (porta, recepció i passadís; pacients i visitants) amb el diàleg genèric `dialogues/hospital_universitari.json`; si Terra Lliure queda exposada, també hi apareix un guàrdia de la CdE.
- **Kit `HUT_`:** els trams del bloc, l'escala, els caps, el cos d'entrada, les versions esfondrades, els rètols, les banderes i la llitera. Generadors a `assets/models/hospital_universitari_source/` (el `README.md` diu com es munta), models a `assets/models/hospital_universitari/` i textures a `assets/materials/hospital_universitari/`.
- **Kit `HOS_`:** el primer edifici que es va fer per a aquest lloc, modern i de formigó clar, ara **sense cap nom** i a `assets/models/hospital_generic/`, per a qualsevol hospital inventat. El nom s'hi posa a l'ancoratge `sign` de `HOS_Entrada`.
- Tots dos són a `CityKit.KITS`; el catàleg el regenera `tools/city_kit_catalog.gd`. Vegeu [[Workflow OpenCode + Claude (gràfics)]].

Proves: `fib/tests/test_hospital_universitari.gd` (ubicació, bloc sense forats, pas lliure, bandera i kits), l'auditoria `tests/audit_city_kit.gd -- HUT_` (i `-- HOS_`), i els comprovadors `maqueta.bat hospital_universitari` i `maqueta.bat hospital_universitari_interior` a `DEFECTES 0`.
