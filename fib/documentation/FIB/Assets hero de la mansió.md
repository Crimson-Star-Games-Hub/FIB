---
tags: [art, assets, mansió, blender]
---

# Assets hero de la mansió

Primera passa de la migració de la mansió (`scenes/main.tscn`) cap a una estètica Art Deco ibèrica decadent d'aspecte modern: **30 models 3D fets a Blender** (script procedimental, sense crèdits de Tripo3D) que substitueixen tots els packs PSX/retro que decoraven la mansió.

> [!info] Refets el 2026-12-30 (Fase 4 gràfica)
> Els 30 models d'aquesta pàgina s'han tornat a modelar amb el mateix nom, mides i origen, i s'hi ha afegit `piano` (`AD_GrandPiano.glb`, 1,52 × 1,85 × 2,76 m). També hi ha vuit models d'obra: `AD_MansionHall`, `Stairs`, `Banquet`, `Ballroom`, `Service`, `Gallery`, `SuitesWest` i `SuitesEast`.
> - **Generadors vigents (obra pròpia):** `assets/models/furniture_source/furn_deco.py` i `furn_deco_home.py` (mobles i llums), `assets/models/raso_brutalist_source/pilot_mansion_inside.py` i `pilot_deco_kit.py` (obra). Els de `mansion_hero_source/` són els antics.
> - **Materials:** `MAT_Fn*` (`FurnitureMaterialLibrary`) i `MansionFinishes`, en lloc de `HeroMaterialLibrary`.
> - **Textures noves (obra pròpia):** papers `paperfans`, `paperscales` i `paperlilies`, rajola `metrotile` i catifa `rug_deco_color.jpg`, pintades per `paint_mansion.py`.

## Rutes, llicència i organització

- **Llicència:** els 30 models i els scripts que els generen són obra pròpia del projecte (sense llicències de tercers); les textures PBR són CC0 d'AmbientCG, ja presents al projecte.
- **Models finals (GLB + `.import`):** `fib/assets/models/mansion_hero/` — 30 fitxers, ~5,31 MB en total.
- **Font Blender i scripts:** `fib/assets/models/mansion_hero_source/` (carpeta amb `.gdignore` perquè Godot no els importi):
  - `mansion_artdeco_source.blend` — showroom amb els assets col·locats en graella.
  - `mansion_builder_lib.py` — llibreria de geometria (bisells dirigits, torns, fusts estriats, prismes, sols radiants, màscares de vèrtex, exportació GLB).
  - `build_batch1.py`, `build_batch2.py`, `build_batch3.py` — constructors dels assets.
- **Carregador a Godot:** `fib/scripts/mansion_assets.gd` (`MansionAssets`: àlies → GLB, instanciació amb origen autoritzat i col·lisió opcional).
- **Materials:** `fib/scripts/hero_material_library.gd` + `fib/shaders/hero_pbr.gdshader`.
- **Col·locació:** `fib/scripts/prop_dresser.gd` (interior i pati exterior) i `fib/scripts/art_deco_builder.gd` (peces lligades a l'arquitectura: columnes, monument, aranyes, aplics, relleus, taules, cadires, llits, caixa forta).

## Convencions dels models

- Escala real en metres (Blender unitat = 1 m), Z amunt i **front cap a −Y a Blender → +Z a Godot**.
- Origen col·locat a la base (`Y=0` a Godot) per a peces de terra, o al punt de muntatge per a peces de paret/sostre (`AD_WallSconce`, `AD_WallRelief`, `AD_Chandelier`).
- Peces modulars: `AD_BanquetTable4m` (4 m), `AD_KitchenCounter` / `AD_SinkCounter` (2 m), `AD_PantryShelf` (2 m).
- Malla neta: només quads i triangles, sense n-gons, sense arestes no-manifold, sense cares degenerades i amb volum signat positiu (normals cap enfora). Validat amb bmesh després de cada exportació.
- Cada vèrtex porta una màscara de color `COLOR_0`: **R** = desgast d'arestes, **G** = brutícia acumulada a la part baixa, **B** = variació de to.

## Materials PBR

Tots els GLB porten materials amb nom `MAT_*`. En importar-se a Godot, `HeroMaterialLibrary` els substitueix per material PBR real:

- `MAT_MarbleDark`, `MAT_MarbleCream`, `MAT_Stone`, `MAT_StoneDark`, `MAT_Wood`, `MAT_WoodWarm`, `MAT_Leather`, `MAT_LeatherGreen`, `MAT_FabricEmerald`, `MAT_FabricBurgundy`, `MAT_Linen`, `MAT_Brass`, `MAT_BrassAged`, `MAT_CopperPatina`, `MAT_Steel`, `MAT_Iron`, `MAT_PaintedMetal`, `MAT_PaintedCream`, `MAT_Ceramic`, `MAT_Mirror`: `ShaderMaterial` amb `hero_pbr.gdshader` (triplanar local d'albedo, normal, rugositat i metall; tints; desgast d'arestes; brutícia; variació de to).
- `MAT_GlassDirty`, `MAT_GlassFrosted`, `MAT_Glow`: `StandardMaterial3D` (vidre brut translúcid, vidre glaçat amb emissió i llum daurat emissiu).

Les textures són les mapes CC0 d'AmbientCG que ja hi havia al projecte a `fib/assets/materials/ambientcg/` (`marble012`, `plaster001`, `wood066`, `brass048a`, `steel032`, `leather037`, `fabric030`); no s'han afegit imatges externes noves.

## Catàleg

| Àlies | GLB | Mides aprox. (Godot X × Y × Z, m) | Ús |
| --- | --- | --- | --- |
| `column` | `AD_Column_11m.glb` | 2,40 × 11,00 × 2,40 | Columna de marbre estriat amb basament, capitell escalonat i llanterna (escala 0,5 per a les columnes de 5,5 m del saló de ball) |
| `monument` | `AD_Monument.glb` | 8,50 × 12,39 × 8,50 | Obelisc central amb graons, incrustacions i punta daurada |
| `chandelier` | `AD_Chandelier.glb` | 2,66 × 2,71 × 2,79 | Aranya de dues corones amb globus de vidre glaçat (origen al sostre) |
| `sconce` | `AD_WallSconce.glb` | 1,11 × 1,17 × 0,51 | Aplic de paret en ventall |
| `relief` | `AD_WallRelief.glb` | 3,08 × 3,62 × 0,31 | Relleu de paret de sol radiant amb marc escalonat |
| `table` | `AD_BanquetTable4m.glb` | 4,07 × 0,90 × 3,07 | Mòdul de taula de banquet amb marbre fosc i incrustacions de llautó |
| `chair` | `AD_DiningChair.glb` | 0,48 × 1,03 × 0,52 | Cadira Art Deco amb respatller encoixinat de canals i medalló radiant |
| `candelabra` | `AD_Candelabra.glb` | 0,57 × 0,68 × 0,20 | Canelobre de tres braços amb flames emissores |
| `bed` | `AD_Bed.glb` | 2,24 × 1,58 × 2,34 | Llit doble amb capçal escalonat i sol radiant |
| `desk` | `AD_DeskVIP.glb` | 2,50 × 0,85 × 1,12 | Escriptori executiu amb marbre, calaixos i tapi de cuir |
| `safe` | `AD_Safe.glb` | 1,29 × 2,00 × 1,22 | Caixa forta amb porta, sol radiant, dial i volant |
| `sofa` | `AD_Sofa.glb` | 2,28 × 0,94 × 0,95 | Sofà de tres places amb canals encoixinats i estructura de fusta |
| `armchair` | `AD_Armchair.glb` | 0,96 × 0,93 × 0,92 | Butaca Art Deco de cuir |
| `coffee_table` | `AD_CoffeeTable.glb` | 1,39 × 0,41 × 0,74 | Taula de centre baixa de marbre fosc i llautó |
| `console` | `AD_ConsoleCabinet.glb` | 2,08 × 0,83 × 0,59 | Consola de tres portes amb reedes i sobre de marbre |
| `display` | `AD_DisplayCabinet.glb` | 1,88 × 2,42 × 0,57 | Vitrina amb portes de vidre brut, prestatges i peces decoratives |
| `planter` | `AD_Planter.glb` | 1,12 × 2,04 × 1,09 | Test de marbre amb palmera geomètrica de llautó i coure |
| `rug` | `AD_Rug.glb` | 4,40 × 0,04 × 2,60 | Catifa de motius rombals i escalonats |
| `nightstand` | `AD_Nightstand.glb` | 0,61 × 0,59 × 0,50 | Tauleta de nit amb calaix i sobre de marbre |
| `table_lamp` | `AD_TableLamp.glb` | 0,34 × 0,61 × 0,30 | Llum de taula (també escala com a llum de peu a 2,35×) |
| `plate` | `AD_PlateSetting.glb` | 0,43 × 0,04 × 0,31 | Servei individual: plat amb vora daurada, tovalló i coberts |
| `books` | `AD_BookStack.glb` | 0,34 × 0,16 × 0,25 | Pila de llibres enquadernats |
| `counter` | `AD_KitchenCounter.glb` | 2,06 × 1,12 × 0,71 | Mòdul de cuina amb portes reeded, calaixos, sobre de pedra i panell posterior |
| `sink` | `AD_SinkCounter.glb` | 2,06 × 1,38 × 0,71 | Mòdul de cuina amb pica d'acer, vora de llautó i aixeta de coll de cigne |
| `range` | `AD_RangeOven.glb` | 1,54 × 1,19 × 0,79 | Cuina econòmica de ferro amb quatre fogons, forn i comandaments |
| `fridge` | `AD_Refrigerator.glb` | 0,86 × 1,86 × 0,80 | Nevera streamline moderne d'esmalt crema amb nanses i motllures de llautó |
| `pantry` | `AD_PantryShelf.glb` | 2,08 × 2,62 × 0,56 | Prestatgeria amb cornisa escalonada, sol radiant i queviures |
| `wardrobe` | `AD_Wardrobe.glb` | 1,27 × 2,03 × 0,77 | Armari Art Deco de dues portes amb reedes, diamants de llautó i coronament escalonat (saquejable via `LootPropCatalog`) |
| `streetlamp` | `AD_StreetLamp.glb` | 0,58 × 4,40 × 0,58 | Fanal de carrer Art Deco amb llanterna de vidre glaçat |
| `gate_pillar` | `AD_GatePillar.glb` | 1,10 × 3,66 × 1,10 | Pilona del portal amb panell fluted, placa i llanterna |

## Ús i límits

- `MansionAssets.spawn()` aplica els materials hero i, si es demana, afegeix col·lisió amb `PropCollision.add_for_prop`.
- Els assets es van crear amb **Blender** perquè tots són peces arquitectòniques, de mobiliari o industrials resoltes amb geometria paramètrica neta. **No s'ha fet servir Tripo3D** en aquesta sessió: qualsevol peça orgànica complexa (escultura, cadàver, vegetació realista) requerirà demanar permís explícit a l'usuari abans de gastar crèdits.
- La resta de zones del joc (hospital, El Raso, clavegueram, búnquer, ajuntament, església, catacumbes, motel, fàbriques, casa i platja) encara fan servir els packs anteriors; la migració continua pendent a [[TO DO]].
