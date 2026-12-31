---
tags: [guia, ciutats, maquetes, opencode]
---

# Guia per muntar les ciutats

Per a qui continuï la feina sense Claude: l'usuari o una altra IA (**OpenCode amb DeepSeek**). Tot el que cal és al repositori. **No s'ha de modelar res:** les 259 peces estan fetes i una ciutat és només una taula que diu on va cada una.

**Les cinc ciutats ja estan muntades, en tretze districtes.** El que queda és a la secció 8: fer-les jugables, una per una.

| Ciutat | Id | Districte | Serveix d'exemple de |
| --- | --- | --- | --- |
| Granada | `granada` | La Alhambra i el Albaicín | terrasses i rampes |
| | `granada_vega` | La Vega | camps, fileres i fita de fons sobre un turó |
| | `granada_sacromonte` | El Sacromonte | sala i galeria dins d'un turó |
| Puerto Hundido | `puerto_hundido` | El Cabanyal i La Isla | aigua i passeres |
| | `puerto_hundido_cauce` | El Cauce | riu ample amb un banc de fang |
| | `puerto_hundido_dique` | El Dique | port, vaixell i passeres llargues |
| M-Zero | `m_zero` | La Vía de los Trofeos i la Zona Cero | avinguda i peces en cercle |
| | `m_zero_monumental` | La Monumental i Los Corrales | plaça de toros sencera |
| Zaragoza | `zaragoza` | La Ribera i el Foro | riu entre dues ribes altes |
| | `zaragoza_aljaferia` | La Aljafería | fossat amb pont i quadrícula |
| Barcelona | `barcelona` | L'Eixample | cruïlla amb voreres, metro i pati d'illa |
| | `barcelona_vella` | La Ciutat Vella | carrerons coberts i mercat |
| | `barcelona_port` | El Port | molls, espigó i vaixells amarrats |

## 1. Començar amb OpenCode

1. Obriu un terminal a l'arrel del repositori, on hi ha `AGENTS.md`. OpenCode el llegeix sol.
2. Feu una branca nova: `git switch main`, `git pull` i `git switch -c maqueta-<ciutat>`.
3. Obriu `opencode`, trieu el model i enganxeu-hi l'encàrrec de la [[#8. Encàrrecs per enganxar|secció 8]].
4. **Un encàrrec, una ciutat o un districte.** En acabar, commit i sessió nova.

## 2. Els fitxers

| Fitxer | Què fa | Es toca? |
| --- | --- | --- |
| `scripts/ciutats/maqueta_<ciutat>.gd` | La taula: terres, peces, vistes | **Sí, és l'únic** |
| `scenes/maquetes/<ciutat>.tscn` | Escena; només diu quina taula fa servir | Copiar-la de Granada i canviar la ruta |
| `scripts/ciutats/maqueta_world.gd` | Llegeix la taula i ho munta tot. A dalt hi ha el format | No |
| `scripts/ciutats/maqueta_builder.gd`, `maqueta_far.gd` | Terres, aigua i ciutat llunyana | No |
| `scripts/ciutats/maqueta_check.gd` | Troba els errors de la taula | No |
| [[Catàleg dels kits de ciutats]] | Totes les peces: petjada, portes, com encaixen | Es genera sol |

## 3. L'ordre que ho comprova tot

```powershell
.\maqueta.bat granada
```

Primer escriu els defectes i després deixa les captures a `temp\maquetes`. Una sola vista: `.\maqueta.bat granada --vistes=planta`. Un punt de vista qualsevol: `--lliure=camX,camY,camZ,miraX,miraY,miraZ`.

**El comprovador no necessita veure les captures.** Una IA sense visió pot treballar només amb això i demanar a l'usuari que miri la `planta`.

| Paraula | Què vol dir | Com s'arregla |
| --- | --- | --- |
| `FALTA` | El nom no existeix | Copieu-lo del catàleg |
| `FLOTA` | Hi ha aire a sota | Poseu la `y` de la terra on va. Si va damunt d'uns pilars, `{"clavada": true}` |
| `ENTERRADA` | Una terrassa més alta la talla | Allunyeu-la del mur de contenció. Si és volgut (molls, fonaments), `{"clavada": true}` |
| `ENCAVALCADA` | Dues peces es claven | Separeu-les els metres que diu, i 0,3 m més |
| `FORA` | Surt dels `LIMITS` | Entreu-la o poseu-hi `{"fons": true}` (decorat: sense col·lisió ni comprovacions) |
| `TANCADA` | No s'hi arriba a peu | Hi ha una peça davant la porta, o falta una escala |

Una ciutat està bé quan diu `DEFECTES 0` i `run_tests.bat maquetes` surt en verd.

## 4. Coordenades

- **X** cap a l'est, **Z** cap al sud, **Y** amunt. Tot en metres.
- Amb **gir 0** la peça mira al **sud** (+Z). Gir 90: a l'est. Gir 180: al nord. Gir -90: a l'oest.
- La **petjada** del catàleg (`x -3.8 a 3.8 / z -3.4 a 3.9`) és el que ocupa amb gir 0 al voltant del seu punt. Amb gir 180 canvien els signes; amb gir 90, la x passa a ser la z de la petjada i la z passa a ser la x canviada de signe.

**Exemple.** Carrer d'est a oest amb la calçada de z 44 a z 52. `TEC_CasaDosPlantes` té la petjada z -3.4 a 3.9.

- Costat nord, mirant al sud: el davant és a +3.9, per tant z = 44 - 3.9 = **40.1**, gir 0.
- Costat sud, mirant al nord: gir 180 i z = 52 + 3.9 = **55.9**.
- La casa següent: la petjada fa 7,6 m d'ample; x + **7.6**.

## 5. Fer una ciutat pas a pas

1. **Copieu** `maqueta_granada.gd` i `granada.tscn` amb el nom nou, i a l'escena canvieu la ruta de l'script.
2. **Dibuixeu-la abans en paraules** al comentari de dalt: quina franja de z és cada cosa. Llegiu la ciutat a [[Pla dels kits de ciutats]], secció 6. **Copieu la taula que s'hi assembli més** (la llista és a dalt).
3. **`TERRES`**: una caixa per a cada tros de terra pla: `[x0, x1, z0, z1, dalt, material, baix, material_costats]`. Una terrassa alta és una caixa que comença a -0,5. Si dues es toquen, que no tinguin la mateixa cota. On hi hagi un forat (metro, cràter, riu) no hi poseu terra.
4. **L'eix**: el carrer principal, amb la fita al final. És el que es veu en arribar.
5. **Fites**, després **edificis en filera**, després **mobiliari**. Passeu el comprovador cada 10 o 15 peces, no al final.
6. **`TIRES`** per a tot el que es repeteix: murs, vies, paviments, voreres.
7. **`FONS`**: el color del terra llunyà, la ciutat llunyana (`barri`) i la serra, si n'hi ha.
8. **`VISTES`**: cinc o més. La primera, des de l'arribada, a 1,7 m d'alçada.
9. Comprovador a zero, captures, changelog, commit.

**Mides que funcionen:** carrer de vianants 6 a 8 m; avinguda 14 a 20 m; plaça 25 a 35 m; entre edificis que no es toquen, 1,5 m o bé res. Districte sencer: uns 90 m d'ample i de 90 a 130 de llarg.

**Pressupost:** fins a 1,5 milions de triangles sumant les peces (ho diu el comprovador). Les fites grosses en fan 25.000 cada una. Les pitjors vistes de les maquetes fan de 2 a 3 milions de triangles i unes 2.300 crides de dibuix, comptant-hi les ombres.

## 6. Materials de terra

| Lloc | Material |
| --- | --- |
| Granada, barri / palaus | `MAT_KcBrickAragon` / `MAT_KcLimestone` |
| Asfalt vell | `MAT_KcAsphalt` |
| Terra, sorra d'arena | `MAT_KcEarth`, `MAT_KcArenaSand` |
| Llosa de granit fumat (Madrid) | `MAT_KcStoneSmoked` |
| Formigó net de la CdE | `MAT_KcCdeConcrete` |
| Panot de Barcelona | `MAT_KcPanot` |
| Plaça i molls de Zaragoza | `MAT_KcLimestone` |
| Pedra d'altres ciutats | `MAT_KcStoneGodella`, `MAT_KcStoneMontjuic`, `MAT_KcStoneAlabaster` |

La llista sencera és a `scripts/city_style_materials.gd` i `scripts/city_material_library.gd`; el nom porta `MAT_Kc` al davant.

## 7. Peces que van juntes

| Conjunt | Com es posa |
| --- | --- |
| Sala del Consell | `GRX_SalaConsejo`, `GRX_SalaConsejoCupula` i `GRX_SalaConsejoEstrado`, mateix punt i mateix gir |
| Palau de Carles V | `GRX_PalacioCarlosV` i `GRX_PatioCarlosV`, mateix punt |
| Carmen | `GRX_Carmen` i `GRX_CarmenJardin`, mateix punt |
| Muralla de Granada | trams de 8 m i torres que n'ocupen 6,4; el pas de ronda les travessa |
| Rampes | `GRX_RampaEmpedrada` fa 12 m i puja 2,08; `GRX_CalleEscaleras` fa 8 m i puja 1,92. Totes dues pugen cap al nord amb gir 0 |
| Cràter | setze `MZ_BordeCrater` cada 22,5° i `MZ_SueloVitrificado` a dins |
| Túnel de metro | `MZ_TunelMetro` a y -5,6, sense `TERRES` a sobre |
| Boca de metro de Barcelona | `BCN_EntradaMetro` necessita un forat de 3,1 × 6 m a `TERRES` |

| Basílica del Pilar | `ZGZ_Pilar` i quatre `ZGZ_PilarTorre` a (±32, ±8) del seu punt |
| Assut i riu | `ZGZ_Assut`: aigua a 4 pel darrere i a 1 pel davant; les ribes, a cota 5. `ZGZ_MurRiba` i `ZGZ_PontPedra`, sempre a y 0 |
| Aqüeducte de la CdE | `CDE_Aqueducte` a 5 m del terra, cada 8 m, i un `CDE_SuportAlt` a cada junta |
| Cantonada de l'Eixample | `BCN_Xamfra…` al centre d'un quadrat de 8 × 8 m, girat 45°; les façanes hi arriben a tocar |
| Plaça de toros | `MZ_PlazaFachada` i `MZ_PlazaGradas` en cercle amb `RODES`, radi 27. La façana ocupa dos trams de 22,5°; vegeu `maqueta_m_zero_monumental.gd` |

El detall de cada kit és a `assets/models/ciutats_source/README.md`.

## 8. Encàrrecs per enganxar

### 8.1. Fer jugable una maqueta

És el pas següent i el més útil. Una ciutat per sessió, en aquest ordre recomanat: Granada (els diàlegs ja hi envien el jugador), Zaragoza, Puerto Hundido, Barcelona i M-Zero.

> Llegeix `AGENTS.md`, `fib/documentation/FIB/Afegir una ubicació nova.md` i `fib/documentation/FIB/Guia per muntar les ciutats.md`. Converteix la maqueta de **\<ciutat\>** en una ubicació del joc.
> 1. Crea `fib/scenes/<id>.tscn` copiant `fib/scenes/maquetes/<id>.tscn`: conserva-hi el node `World` amb la mateixa taula, i a l'arrel posa-hi `location_scene.gd` i els nodes que porti `fib/scenes/caos_ensanche.tscn` (jugador, HUD, `SkyWeather`, `PostProcess`).
> 2. Crea la fitxa `fib/scripts/locations/<id>.gd` copiant `caos_ensanche.gd`. L'arribada és `ARRIBADA` de la taula; el plànol surt de `TERRES` i de la petjada dels edificis de `PECES`.
> 3. Registra-la a `location_registry.gd` i afegeix el viatge a `provincial_map_data.gd`.
> 4. No toquis la taula de la maqueta si no és per arreglar un defecte.
> 5. Passa `run_tests.bat` sencer i `maqueta.bat <id>`. Escriu el changelog, `Inici.md` i `TO DO.md`. Fes commit.

Després, en sessions a part: NPCs ([[Afegir un NPC nou]]), so (`soundscape` de la fitxa) i missions. **No ho demaneu tot de cop.**

### 8.2. Muntar un districte nou

> Llegeix `AGENTS.md` i `fib/documentation/FIB/Guia per muntar les ciutats.md`. Munta la maqueta del districte **\<districte\>** de **\<ciutat\>**, amb l'id `<id>`.
> 1. Mira la secció 8.3 i la ciutat a `Pla dels kits de ciutats.md`, secció 6.
> 2. Copia la taula del districte que s'hi assembli més i canvia-la. Fes servir només peces del catàleg i comprova'n la petjada i les portes abans de posar-les.
> 3. Executa `maqueta.bat <id>` cada 10 o 15 peces. No acabis fins que digui `DEFECTES 0`.
> 4. Executa `run_tests.bat maquetes`, escriu el changelog i fes commit.
> No modelis res, no toquis cap altre script i no inventis noms de peces. Quan acabis, digues-me quines captures he de mirar.

### 8.3. El que encara no té maqueta

- **Montjuïc (Barcelona):** guarnició petita de la CdE amb antena i dipòsit. No hi ha cap peça de castell: s'ha de fer només amb `CDE_`. Copieu `zaragoza_aljaferia` amb les terrasses de `granada_sacromonte`. Id: `barcelona_montjuic`.
- **Interiors amb peces ja fetes i sense lloc:** hemicicle de l'Assemblea (`ZGZ_Hemicicle` quatre cops, girats 45°, i `ZGZ_Estrada`), sala de columnes de la Llotja (`VLC_SalaLlotja`, trams de 6 × 6 m) i túnel de metro (`MZ_TunelMetro`). Van en una escena pròpia, com els altres interiors del joc.

### 8.4. Errors típics d'una IA en aquesta feina

- **Inventar-se noms de peces.** El comprovador ho diu amb `FALTA`.
- **Girar al revés.** Si una façana queda d'esquena al carrer, canvieu el signe del gir (90 per -90).
- **Omplir-ho tot.** Una plaça buida amb una fita es llegeix millor que una plaça amb vint coses.
- **Tocar el motor per arreglar una taula.** Si sembla que cal, gairebé sempre és una coordenada.
- **Barrejar faccions.** Banyes i vermell només on hi ha la Horda; formigó numerat, on hi ha la CdE; vidre turquesa, al Tecnat; ratlles verdes, al Sindicat.
- **Rètols en la llengua que no toca:** castellà a Granada, M-Zero i Zaragoza; català i castellà a Barcelona; valencià i castellà a Puerto Hundido.
- **Dir que està fet sense haver passat el comprovador.** Demaneu-li la sortida.
