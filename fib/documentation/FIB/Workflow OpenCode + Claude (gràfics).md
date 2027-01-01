---
tags: [workflow, ia, assets, blender, guia]
---

# Workflow OpenCode + Claude (gràfics)

El joc es fa amb dues IA que es reparteixen el treball **per domini**, no per torns: cada fitxer té un sol propietari en cada moment, i l'entrega entre les dues es fa amb un brief escrit i una PR. L'usuari és l'àrbitre visual i de lore: cap de les dues IA no valida gustos ni textos sensibles sense ell.

## Qui fa què

| Domini | Propietari | Exemples |
|---|---|---|
| Disseny d'assets 3D | **Claude** | Generadors Blender (`assets/models/<família>_source/*.py`, `*_lib.py`), GLB, textures PBR font, esquelets i animacions |
| Materials nous (definició) | **Claude** | Textures font, noms `MAT_*` proposats |
| Integració a Godot | **OpenCode** | Loaders/catàlegs (`city_kit`, `ReservaAssets`…), `MaterialFactory`, escenes, `SurfaceLift`, `ImpactSurface`, tests, auditories |
| Codi de joc i lògica | **OpenCode** | Mecàniques, UI, diàlegs, missions, balance |
| Rètols i textos físics | **Claude** els pinta, **usuari** els valida | Cartells en castellà a El Raso; res de lore inventat sense validació |

**Regla d'or:** abans de modelar res, Claude cerca al catàleg corresponent i als `*_lib.py` existents. Si la peça ja hi és o una variant d'un `*_lib.py` la cobreix, s'amplia la peça existent en lloc de crear-ne una de nova (vegeu «Reutilització de codi» a `AGENTS.md`).

## Branques i paral·lelisme

Les dues IA poden treballar **a la vegada**, però **mai al mateix checkout ni sobre el mateix fitxer**:

- Cada sessió, en el seu propi **worktree** i branca des d'`origin/main` actualitzat (`git pull --rebase` abans de començar):

  ```
  grafic/<família>-<slug>     # Claude
  codi/<slug>                  # OpenCode
  ```

- Commits petits i sovints, en català i descriptius. Cada branca es tanca amb una **PR a `main`**; la PR d'un domini la revisa la IA de l'altre domini abans de fusionar.
- **Append-only en fitxers compartits:** files noves a catàlegs, loaders i biblioteques de materials s'hi afegeixen al final, sense reordenar-ne les existent. Això evita conflictes quan les dues branques toquen el mateix fitxer.
- Si la integració exigeix tocar un generador de Claude, OpenCode ho fa mínim i ho anota a la PR, o torna el punt com a brief nou a Claude. Mai no es reescriu en silenci la feina de l'altre.
- Els dos ordinadors i el directori git separat (`D:\FIB.git`) es tracten com diu «Control de versions» a `AGENTS.md`.

## El cicle d'una peça gràfica

### 1. Brief (OpenCode o usuari → Claude)

Cap encàrrec gràfic comença sense un brief escrit a la PR/issue, amb aquesta plantilla:

```text
Peça:            <nom llegible> (prefix i família, p. ex. RV_ del kit de reserva)
Lloc/ús:         <escena o kit on anirà; decorat, interactiu, hero…>
Mides i origen:  <ample × alt × fondo reals; origen a la base / pla de paret / punt de penjament>
Orientació:      <cap on mira: -Y de Blender, vehicles a +Y…>
Pressupost:      <tris (15.000; vehicles 30.000; animals hero 20–35k), materials màxims>
Materials:       <MAT_* existents a reutilitzar, o proposta nova a justificar>
Textures:        <PBR periòdiques? triplanar? incrustades al GLB?>
Col·lisió:       <cal que en tingui? on ha de quedar l'obertura transitable?>
Animació:        <cap / Idle·Walk·Graze·Death… amb ossos i pesos explícits>
Text físic:      <què hi ha escrit, en castellà si és un rètol d'El Raso; "validar amb l'usuari">
Referències:     <peça semblant del catàleg o *_lib.py a ampliar, i per què no n'hi ha prou>
```

El brief també ha de dir què **no** s'ha de fer (per exemple: «no hi posis rètol», «no toquis el loader»).

### 2. Disseny (Claude, a la seva branca)

- Escriu o amplia el generador a `assets/models/<família>_source/` seguint el patró de la família (`reserva_source/README.md`, `cow_source/README.md`): els ajudants `*_lib.py` es **reutilitzen abans d'escriure'n de nous**.
- Materials **PBR sempre**: albedo + normal + rugositat; mai color pla. Noms de material només dels que ja existeixen a la biblioteca de la família, o proposats explícitament al brief.
- Genera el GLB i les captures de revisió (fora del repo, a la carpeta temporal): llum neutra forta **i** a l'escena real, cos sencer i primers plans. Per als kits hi ha les eines del projecte: `tools/reserva_showroom.gd`, `tools/city_kit_showroom.gd`, `tools/material_showroom.gd`, `tools/character_showroom.gd`, `tools/animation_showroom.gd`, `tools/screen_showroom.gd`.
- Comprova els límits de la família abans d'entregar: `tools/reserva_check.gd` (reserva), `ZfightGuard` (cap cara coplanar), origen i mides reals de l'AABB.
- **No toca** escenes, loaders ni lògica de joc. Si per provar la peça cal un lloc al joc, ho demana al brief de tornada.

### 3. Entrega (PR de Claude)

La descripció de la PR és el contracte d'entrega i ha de contenir:

1. **Què s'ha fet i per què**, quines peces existents s'han reutilitzat o ampliat.
2. **Com es reprodueix**: comanda exacta de Blender (i de textures, si n'hi ha) que regenera el GLB des de zero.
3. **Mesures reals**: triangles, materials, mida del GLB, captures revisades (ruta local, no commitegades).
4. **Proves fetes**: check de la família, `ZfightGuard`, què falta comprovar a Godot.
5. **Per integrar**: materials nous proposats, files a afegir a loaders/catàlegs, text de rètols pendent de validació de l'usuari, paranys coneguts.

### 4. Integració (OpenCode)

- Importa el GLB i conserva `.import` i `.uid`; registra la peça al loader/catàleg que toca (fila nova, append-only) i regenera el catàleg corresponent (`tools/reserva_catalog.gd`, `tools/city_kit_catalog.gd`…).
- Materials nous: passen per `MaterialFactory` i `SurfaceLift`; tot material nou s'hi registra també a `ImpactSurface`.
- Col·loca la peça respectant les regles de col·locació (sense encavalcaments, portes transitables, llums lluny de rètols) i passa les auditories que toquin.
- Afegeix o amplia el `test_*.gd` corresponent i deixa la suite en verd (`run_tests.bat`).
- Actualitza la documentació: pàgina de la zona/família, [[Inici]] si és pàgina nova, [[Mecàniques del joc]] si la peça porta mecànica, i [[TO DO]] per a tot el que quedi pendent de validació.

### 5. Tancament

- L'usuari mira la peça **al joc**, no només les captures: si no li agrada, el comentari torna al brief (pas 1) com a iteració nova sobre el generador, mai com a retoc manual del GLB.
- Qualsevol retoc posterior es fa **al generador `.py`**, mai editant el GLB a mà: el GLB és una sortida, la font és el script. Si una peça antiga no té generador, el primer pas és reconstruir-lo abans de tocar-la.

## Control de qualitat compartit

| Comprovació | Eina | Quan |
|---|---|---|
| Tris, materials, origen, coplanars | `tools/reserva_check.gd` o el check de la família + `ZfightGuard` | Claude, abans d'entregar |
| Materials i `SurfaceLift` | `test_asset_materials.gd`, `tools/material_showroom.gd` | OpenCode, en integrar |
| Encavalcaments i portes bloquejades | `fib/tests/audit_overlaps_all.gd` | Quan es mouen props |
| Peces flotants | `fib/tests/audit_floating_all.gd` (0) | Quan es penja alguna cosa |
| Llums dins de rètols | `fib/tests/audit_light_signs_all.gd` | Quan es mouen llums o rètols |
| Cortines vs cartells | `fib/tests/audit_curtains_posters_all.gd` | Quan es mouen cortines o decals |
| Suite completa | `run_tests.bat` | Abans de fusionar cada PR |

Cap PR gràfica es fusiona amb una auditoria en vermell nova; si la fallada ve d'abans, es documenta a la PR.

## Errors típics a evitar entre les dues IA

- **Modelar sense mirar el catàleg:** duplica una peça o ignora un `*_lib.py` que ja ho fa. La cerca prèvia va al brief.
- **Tocar el domini de l'altre sense avisar:** Claude no col·loca peces a escenes; OpenCode no remodela generadors. El que cal de l'altre domini va escrit a la PR.
- **Editar el GLB en comptes del generador:** la propera regeneració ho esborraria tot.
- **Materials plans o noms inventats:** tot material nou neix com a textura PBR i amb nom a la biblioteca de la família.
- **Rètols de lore sense validar:** el text físic en castellà i amb sentit és de Claude; si insinua lore, el valida l'usuari abans d'entrar al joc.
- **Captures i exports al repo:** mai es commitegen `.godot/`, captures ni sortides; les captures de revisió viuen a la carpeta temporal.
