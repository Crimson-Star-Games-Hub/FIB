---
tags: [guia, ciutats, maquetes, opencode]
---

# Guia per muntar les ciutats

Per a qui continuï la feina sense Claude: l'usuari o una altra IA (**OpenCode amb DeepSeek**). Tot el que cal és al repositori. **No s'ha de modelar res:** les 301 peces estan fetes i una ciutat és només una taula que diu on va cada una.

**Les cinc ciutats ja són jugables: catorze districtes i quatre interiors connectats, cada ciutat al centre de la seva província.** El que hi falta és gent, botí i missions (vegeu [[TO DO]]). La secció 8 serveix per afegir-hi districtes, interiors i ciutats noves.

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
| | `barcelona_montjuic` | Montjuïc | castell fet només amb `TERRES`, i ciutat als peus d'una muntanya |

Interiors (escena que hereta de `maqueta_interior.tscn`):

| Id | Lloc | Serveix d'exemple de |
| --- | --- | --- |
| `zaragoza_asamblea` | L'Assemblea de Zaragoza | sala tancada amb claraboia i pilastres |
| `puerto_hundido_llotja` | La Llotja de Puerto Hundido | sala de mòduls repetits, finestres i aigua |
| `m_zero_metro` | El metro de M-Zero | tres estacions, túnels, esllavissada i galeria de servei |
| `barcelona_metro` | El metro de Barcelona | tres estacions i túnels |
| `hospital_universitari_interior` | Planta baixa de l'Hospital Universitari de Terrassa | interior amb passadís central i sales de llits |

A banda de les ciutats, **l'Hospital Universitari de Terrassa** (`hospital_universitari`, exterior amb taula pròpia) és el primer **node provincial satèl·lit**: no és un districte de Barcelona sinó una ubicació pròpia de la seva província, descoberta en descobrir la capital. La seva fitxa declara `provincial = &"hospital_universitari"`, no la capital. Vegeu [[Hospital Universitari de Terrassa]].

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
| `TANCADA` | No s'hi arriba a peu ni nedant | Hi ha una peça davant la porta, o falta una escala |
| `VORA` | Es pot sortir del lloc sense que res visible ho aturi | Poseu un tram a `PERIMETRE` |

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
8. **`PERIMETRE`**: què tanca cada costat, a la vista. Mai un mur invisible. **`RELLEU`**: una o dues pujades suaus, si la ciutat real en té.
9. **`VISTES`**: cinc o més. La primera, des de l'arribada, a 1,7 m d'alçada.
10. Comprovador a zero, captures, commit i PR.

**Un interior** es fa igual, amb quatre camps més: `INTERIOR := true` (llums sempre encesos), `SOL` (alçada, gir i energia del sol que entra), `LLUMS` (llums solts) i `PASSOS` (quatre punts o més on s'ha de poder arribar a peu). Parets i sostres són caixes de `TERRES`; el que es repeteix, com pilastres o bigues, va a `FILERES`. Copieu `maqueta_interior.tscn`, no `maqueta_base.tscn`.

**Mides que funcionen:** carrer de vianants 6 a 8 m; avinguda 14 a 20 m; plaça 25 a 35 m; entre edificis que no es toquen, 1,5 m o bé res. Districte sencer: uns 90 m d'ample i de 90 a 130 de llarg.

**Pressupost:** fins a 1,5 milions de triangles sumant les peces (ho diu el comprovador). Les fites grosses en fan 25.000 cada una. Les pitjors vistes de les maquetes fan de 2 a 3 milions de triangles i unes 2.300 crides de dibuix, comptant-hi les ombres.

### 5.1. Vores, relleu, aigua i camps

| Camp | Format | Què fa |
| --- | --- | --- |
| `PERIMETRE` | `{"nord": "runa", "ponent": [["terra", -58, 10], ["roques", 10, 66, {"alt": 4.0}]], "sud": ""}` | Tanca cada costat de `LIMITS`. Estils: `runa`, `terra`, `roques` (també dins de l'aigua), `estacada` (pals, per a l'aigua), `filat` i `mur` (una peça repetida). Buit, només si ja hi ha edificis o un mur. Davant de cada sortida hi queda el pas lliure |
| `RELLEU` | `[[x, z, radi x, radi z, alçada], ...]` | Pujades, i clots amb alçada negativa. Tot hi puja sol; sota cada edifici queda una esplanada, i prop de les sortides torna a zero |
| `LLIT` | `{"fons": -1.7, "riba": 6.0, "vora": 0.24, "bancs": [[x, z, radi x, radi z, cota]]}` | Fons de l'aigua: fondària, metres fins a arribar-hi des de terra, i sorra acumulada a la vora. `bancs` són illes de fang. Sense `LLIT`, el fons és pla |
| `CAMPS` | `[[x0, x1, z0, z1, conreu], ...]` | Solcs i plantes: `col`, `blat`, `faves` o `guaret`. Els de fora de `LIMITS` fan que els camps no s'acabin de cop |
| `FONS.serra` | `"neu": 0.74` | A partir de quina part de l'alçada hi ha neu |

- **Porta d'edifici:** un novè valor `"porta"` a la fila de `SORTIDES`. S'hi entra amb [E].
- **Peces de reserva (`RV_`) que han d'aturar el jugador:** `{"solida": true}`.
- **Peces que suren** (barques, plataformes): si en feu de noves, afegiu-les a `AFLOAT` de `ciutat_relleu.gd`, o s'hi farà una illa de fang a sota.
- **Gent:** camp `people` de la fitxa. `puerto_hundido_spawner.gd` n'és un exemple curt.

Totes cinc es veuen a `maqueta_puerto_hundido_cauce.gd` (aigua), `maqueta_granada_vega.gd` (camps) i `maqueta_barcelona.gd` (relleu).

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

> Les disset maquetes d'ara ja ho són. Aquest encàrrec és per a les que afegiu a partir d'ara.

Una ciutat per sessió.

> Llegeix `AGENTS.md`, `fib/documentation/FIB/Afegir una ubicació nova.md` i `fib/documentation/FIB/Guia per muntar les ciutats.md`. Converteix la maqueta de **\<ciutat\>** en una ubicació del joc.
> **Granada i Zaragoza són els exemples: copia el que tenen i canvia'n les dades.** Per a un interior connectat amb la plaça, mira `zaragoza_asamblea`.
> 1. A la taula `maqueta_<id>.gd`, afegeix `SORTIDES` (passos cap a altres llocs) i, al districte principal, `DESCOBREIX`. Posa una porta amb tanca a cada pas i mou `LIMITS` perquè el pas hi quedi a dins. Una sortida cap a fora de la ciutat és una porta de camí, que obre el mapa global: fila `["mapa", &"", "", x, y, z, ample, fons]`, i `_cami(x, z)` a la fitxa.
> 2. Copia `fib/scenes/granada.tscn` a `fib/scenes/<id>.tscn` i canvia'n el nom, la taula, `weather_zone` i les dues `zone`.
> 3. Copia `fib/scripts/locations/granada.gd` a `<id>.gd`: noms, colors, plànol (surt de `TERRES` i de la petjada dels edificis), arribades, portal i sons. Les arribades han de ser a 2,5 m o més de qualsevol pas. L'`ARRIBADA` de la taula, també: si no, la maqueta et treu en obrir-la.
> 4. Registra-la a `location_registry.gd`. A `provincial_map_data.gd`, **cada ciutat és el centre d'una província nova**: una fila a `PROVINCES` (amb el lloc que li toca al mapa global), una a `LOCATIONS` i una a `ARRIVALS` (el cost del viatge surt sol de la distància). No la posis mai dins de la província de Ciudad Caos.
> 5. Posa un `TravelLandmark` allà on el jugador descobreix la ciutat (a `CITY_LANDMARKS` de `caos_ensanche_world.gd`, si és a El Ensanche).
> 6. Actualitza els números de les proves que compten zones i llocs, copia `test_zaragoza.gd`, i afegeix el nou lloc a `SCENES` de `test_asset_phase_d.gd`.
> 7. Passa `run_tests.bat` sencer i `maqueta.bat <id>`. Actualitza `Inici.md`, `TO DO.md` i `Mecàniques del joc.md`. Fes commit i un PR que digui què has fet, per què i quines proves has passat.

Després, en sessions a part: NPCs ([[Afegir un NPC nou]]), so (`soundscape` de la fitxa) i missions. **No ho demaneu tot de cop.**

### 8.2. Muntar un districte nou

> Llegeix `AGENTS.md` i `fib/documentation/FIB/Guia per muntar les ciutats.md`. Munta la maqueta del districte **\<districte\>** de **\<ciutat\>**, amb l'id `<id>`.
> 1. Mira la secció 8.3 i la ciutat a `Pla dels kits de ciutats.md`, secció 6.
> 2. Copia la taula del districte que s'hi assembli més i canvia-la. Fes servir només peces del catàleg i comprova'n la petjada i les portes abans de posar-les.
> 3. Executa `maqueta.bat <id>` cada 10 o 15 peces. No acabis fins que digui `DEFECTES 0`.
> 4. Executa `run_tests.bat maquetes`, fes commit i explica-ho a la descripció del PR.
> No modelis res, no toquis cap altre script i no inventis noms de peces. Quan acabis, digues-me quines captures he de mirar.

### 8.3. El que encara no té maqueta

Tot el que tenia peces ja està muntat. El que queda és connectar els tres interiors amb una porta quan la seva ciutat sigui jugable:

- L'Assemblea s'obre des de `ZGZ_Assemblea`; la Llotja, des de `VLC_LlotjaSeda`; el metro, des de `MZ_BocaMetro`. Ja estan connectats: serveixen d'exemple.

### 8.4. Errors típics d'una IA en aquesta feina

- **Inventar-se noms de peces.** El comprovador ho diu amb `FALTA`.
- **Girar al revés.** Si una façana queda d'esquena al carrer, canvieu el signe del gir (90 per -90).
- **Fer desnivells a mà.** Les taules s'escriuen planes. El relleu ja puja cada casa, cada persona i cada llum.
- **Omplir-ho tot.** Una plaça buida amb una fita es llegeix millor que una plaça amb vint coses.
- **Tocar el motor per arreglar una taula.** Si sembla que cal, gairebé sempre és una coordenada.
- **Barrejar faccions.** Banyes i vermell només on hi ha la Horda; formigó numerat, on hi ha la CdE; vidre turquesa, al Tecnat; ratlles verdes, al Sindicat.
- **Rètols en la llengua que no toca:** castellà a Granada, M-Zero i Zaragoza; català i castellà a Barcelona; valencià i castellà a Puerto Hundido.
- **Dir que està fet sense haver passat el comprovador.** Demaneu-li la sortida.
