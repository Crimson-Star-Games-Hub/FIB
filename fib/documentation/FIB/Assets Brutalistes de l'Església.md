---
tags: [art, assets, esglesia, església, blender, brutalisme]
---

# Assets Brutalistes de l'Església

Kit **Brutalista/Racionalista** de l'interior de l'Església catòlica de El Raso, fet a Blender per substituir la pedra, les voltes de canó, els arcs i els daurats antics per formigó vist, geometria funcional, roure fosc i bronze envellit. L'Art Deco queda reservat a les zones d'elit; l'Església forma part de les zones populars **Brutalistes/Racionalistes** d'El Raso.

## Rutes, llicència i organització

- **Llicència:** els 21 models i els scripts que els generen són obra pròpia del projecte; les textures PBR són CC0 d'AmbientCG (`fib/assets/materials/ambientcg/`). No s'ha fet servir Tripo3D.
- **Models finals (GLB + `.import`):** `fib/assets/models/church_brutalist/` — 21 fitxers.
- **Font Blender i script:** `fib/assets/models/church_brutalist_source/` (amb `.gdignore`):
  - `church_brutalist_source.blend` — showroom amb els assets.
  - `build_church_assets.py` — constructor paramètric; reutilitza `mansion_builder_lib.py` (bisells dirigits, torns, barres, màscares de vèrtex, exportació GLB).
- **Carregador:** `fib/scripts/mansion_assets.gd` (`MansionAssets.CHURCH_MODELS` i `spawn_church()`).
- **Materials:** `fib/scripts/hero_material_library.gd` + `fib/shaders/hero_pbr.gdshader` (materials `MAT_Church*`) i `fib/scripts/pbr_material_library.gd` (`church_terrazzo`, `church_terrazzo_dark`, `church_runner`, `church_oak`, `church_bronze` per a l'arquitectura procedural).
- **Interior:** `fib/scripts/church_shell.gd` (arquitectura, vitralls, oculus, rètols i llums) i `fib/scripts/church_props.gd` (mobiliari, capella i sagristia); `fib/scripts/esglesia_world.gd` és un orquestrador prim amb les portes de El Raso i de les catacumbes.
- **Exterior:** la façana d'El Raso es construeix a `fib/scripts/raso_world.gd` amb la peça Brutalista de l'església del kit d'El Raso; el kit interior conserva `CH_SlitWindow` com a peça de finestra estreta de vitrall.

## Convencions

- Escala real en metres; Blender Z amunt i **front a −Y → +Z a Godot**.
- Origen a la base (`Y=0`) per a peces de terra; el crucifix, les plaques del Via Crucis i els aplics tenen l'origen a la cara posterior per encastar-se a la paret; `CH_NavePendant` i `CH_SanctuaryLamp` pengen del sostre (origen a dalt).
- Malla neta: només quads i triangles, sense n-gons, sense arestes no-manifold, sense cares degenerades, volum signat positiu. Color de vèrtex `COLOR_0`: **R** desgast d'arestes, **G** brutícia baixa, **B** variació de to.
- Materials hero: `MAT_ChurchConcrete`, `MAT_ChurchConcreteDark`, `MAT_ChurchOak`, `MAT_ChurchOakWorn`, `MAT_ChurchBronze`, `MAT_ChurchStone`, `MAT_ChurchTerrazzo`, `MAT_ChurchPlaster`, `MAT_ChurchFabricRed`, `MAT_ChurchFabricPurple`, `MAT_ChurchLinen`, `MAT_ChurchWax`; especials `MAT_ChurchFlame`, `MAT_ChurchLampWarm`, `MAT_ChurchGlassBlue`, `MAT_ChurchGlassAmber`, `MAT_ChurchGlassRed`, `MAT_ChurchWater`.

## Catàleg

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `pew` | `CH_Pew.glb` | 3,05 × 1,10 × 1,07 | Banc de roure massís de tres taulons amb respatller inclinat, prestatge de llibres i genollera encoixinada |
| `confessional` | `CH_Confessional.glb` | 1,84 × 3,02 × 2,06 | Confessionari de formigó i roure amb porta central, reixetes de bronze, cortina lila i creu al capdamunt |
| `altar` | `CH_Altar.glb` | 3,36 × 1,10 × 1,31 | Altar major: monolit de formigó, llosa de pedra, frontal de bronze amb creu i raigs, drap de lli i faixa negra |
| `tabernacle` | `CH_Tabernacle.glb` | 0,72 × 1,06 × 0,62 | Sagrari de bronze amb porta daurada, creu, raigs i coronament esglaonat |
| `crucifix` | `CH_Crucifix.glb` | 2,30 × 4,40 × 0,47 | Crucifix de paret de roure fosc amb corpus de bronze, corona d'espines i placa INRI |
| `candelabra` | `CH_Candelabra.glb` | 0,88 × 1,90 × 0,50 | Canelobre de peu de bronze amb cinc braços i cinc espelmes enceses |
| `altar_candlestick` | `CH_AltarCandlestick.glb` | 0,21 × 1,11 × 0,20 | Ciri d'altar amb peu de bronze tornejat i flama emissiva |
| `votive_rack` | `CH_VotiveRack.glb` | 1,21 × 1,17 × 0,62 | Ciri votiu d'acer de tres graons amb divuit vasos de vidre ambre/vermell i caixa de donatius |
| `baptismal_font` | `CH_BaptismalFont.glb` | 1,18 × 1,04 × 1,18 | Pica baptismal octogonal de pedra amb aigua quieta, faixa i placa de bronze |
| `holy_water_stoup` | `CH_HolyWaterStoup.glb` | 0,40 × 1,00 × 0,40 | Pila d'aigua beneita de peu, octogonal, amb aigua i escut de bronze |
| `ambo` | `CH_Ambo.glb` | 1,10 × 1,61 × 0,86 | Ambo de formigó amb frontal de bronze, faristol de roure, evangeliari obert i llum de lectura |
| `celebrant_chair` | `CH_CelebrantChair.glb` | 0,70 × 1,78 × 0,88 | Cadira del celebrant de roure amb respatller alt, seient vermell, reposapeus i creu de bronze |
| `madonna` | `CH_Madonna.glb` | 0,76 × 2,12 × 0,76 | Verge Maria amb el Nen: escultura modernista de pedra sobre peanya de formigó, corona i creixent de bronze |
| `christ_statue` | `CH_ChristStatue.glb` | 1,33 × 2,31 × 0,76 | Crist Redemptor amb braços oberts, halo i Cor de bronze, sobre peanya de formigó |
| `station_plaque` | `CH_StationPlaque.glb` | 0,62 × 0,84 × 0,22 | Placa del Via Crucis: marc de formigó i relleu de bronze amb creu, corpus i dues figures orants |
| `wall_sconce` | `CH_WallSconce.glb` | 0,20 × 0,40 × 0,27 | Aplic de paret brutalista amb suport de bronze i cilindre de vidre càlid |
| `nave_pendant` | `CH_NavePendant.glb` | 2,50 × 3,32 × 0,34 | Llum penjada lineal de la nau: carcassa de formigó, suspensions d'acer i difusor càlid |
| `sanctuary_lamp` | `CH_SanctuaryLamp.glb` | 0,34 × 6,75 × 0,33 | Llàntia del Santíssim amb cadena de bronze i vidre vermell emissiu |
| `debris_pile` | `CH_DebrisPile.glb` | 1,43 × 0,63 × 0,99 | Munt de runa de formigó i guix amb ferros rovellats |
| `slit_window` | `CH_SlitWindow.glb` | 1,31 × 5,40 × 0,51 | Finestra estreta de vitrall amb marc de formigó, perfils d'acer, panys de colors i un pany taulat |
| `sacristy_cabinet` | `CH_SacristyCabinet.glb` | 2,44 × 2,23 × 0,69 | Armari de vestiments de roure fosc amb tres portes altes, calaixos, tiradors i frontisses de bronze (saquejable via `LootPropCatalog`) |

## Interior (`esglesia.tscn`)

> Refet el 2026-12-30. Ara té parets de calç que salta fins al totxo, arcs de mig punt sobre pilars quadrats, embigat de fusta, vitralls de colors, sòcol de rajola pintada i terra d'escacs de marbre i fang cuit; al presbiteri hi ha un retaule de fusta daurada amb el crucifix. La descripció de peces de sota val per a la distribució; on parla de formigó, terratzo, claristori o oculus, mana aquesta nota.

- **Estructura:** `RB_ChurchInterior` (`raso_brutalist_source/pilot_church_inside.py`). Materials a `scripts/church_finishes.gd`, vitralls a `shaders/stained_glass.gdshader` i col·lisions a `church_shell.gd`.
- **Mobiliari i imatgeria:** `furniture_source/furn_church.py` i `furn_figures.py`. Nous: `CH_Retable`, `CH_TabernaclePlinth`, `CH_SideAltar`, `CH_CredenceTable` i `CH_SacristyTable`. Les figures parteixen del cos humà del joc (MakeHuman, CC0).
- El generador antic (`church_brutalist_source/`) ja no s'ha d'executar per a les peces refetes.

- **Arquitectura (`church_shell.gd`):** caixa de formigó vist de 24 × 32 m (X −12..+12, Z −16..+16). Nau central de 10,6 m d'alçada amb **claristori** de set finestres estretes de vitrall per banda i **claraboia lineal** central de 2,4 m entre bigues de formigó, conductes i safates de cables penjats. Naus laterals a 5,2 m amb **pòrtics de formigó** (pilars de 0,72 m i bigues longitudinals) en lloc d'arcs, capitells o columnes. Llosanes de formigó amb nervis transversals, juntes d'encofrat, esquerdes, humitats i molsa.
- **Terra:** terratzo de formigó en lloses de 2 m (banda central fosca, peces substituïdes per formigó enrasat), catifa burdeus de 2,2 m fins als graons, franges de bronze, bassal sota una fuita i molsa a les cantonades.
- **Presbiteri:** plataforma elevada de 0,60 m amb tres graons amples, rerecor de formigó darrere del crucifix, altar, sagrari sobre sòcol, cadira del celebrant, ambo, dos canelobres, dos ciris d'altar i tauleta de credència.
- **Devocions:** catorze plaques del Via Crucis a les parets laterals, Verge Maria a la nau oest i Crist Redemptor a la nau est, tres ciris votius (capella i naus), piques d'aigua beneita a l'entrada, confessionaris a les capelles laterals sud, pila baptismal i dos munts de runa.
- **Capella del Santíssim i sagristia:** sales tancades amb obertures des de les naus laterals; la capella té un altar petit de formigó, crucifix reduït, ciris i ciri votiu; la sagristia té armari de vestiments de roure `CH_SacristyCabinet` (saquejable via `LootPropCatalog`), taula amb palangana, calze i gerres.
- **Vitralls i oculus:** set finestres estretes per banda a les naus laterals (a sobre de les estacions), set finestres de claristori a cada costat de la nau i un **oculus** de formigó de 3,3 m amb vidres ambre/vermell/blau i creu de bronze a la paret sud interior.
- **Rètols de placa d'acer (en castellà):** `CAPILLA DEL SANTÍSIMO`, `SACRISTÍA` i `CATACUMBAS`. No hi ha rètol d'«Iglesia de El Raso»: el temple és evident per si sol.
- **Il·luminació:** claraboia amb quatre focus freds, oculus amb focus blau, quatre feixos laterals del claristori, sis llums penjats càlids, vint aplics de paret, focus càlid amb ombra sobre l'altar, llum de ciris i llàntia vermella del Santíssim amb parpelleig suau, i ompliment càlid de capella i sagristia.
- **Portes:** la porta sud (`PortaSortidaElRaso`, 2,7 × 3,3 m) torna a El Raso; la porta nord (`PortaCatacumbes`, 2,2 × 2,6 m, sobre la plataforma a Y=0,60) baixa a les catacumbes. Els marcs d'acer i el llindar de bronze formen part del llenguatge racionalista.
- **NPCs:** el Rector Andrés continua darrere l'altar (`PRIEST_POSITION.y = 0,60`, sobre la plataforma) i la congregació és de nou Habitants del Raso genèrics i la Pilar, que normalment només són a l'església a les hores de pregària; durant l'assemblea de Successió (`RasoCommunity.church_assembly_pending()`) s'hi queden a qualsevol hora fins que el jugador surt de l'escena. L'acte públic i les proclamacions del Rector es presenten com una conversa ambiental amb `ActePublicDirector` (`scripts/acte_public_director.gd`, beats a `dialogues/acte_public_andres.json`) i sense narrador. L'arribada des de les catacumbes passa a `Vector3(4.0, 0.8, -13.8)` perquè el jugador surti sobre la plataforma.

## Pendent

- Segona passada de desgast i detall: vitralls trencats addicionals, humitats més marcades a la llosa, decoració de la sagristia i variants de les estacions.
- Les catacumbes (`catacumbes.tscn`) continuen amb `sacred_builder.gd` i pedra humida; la seva migració queda per a una altra sessió.
