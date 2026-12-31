---
tags: [guia, ciutats, maquetes, opencode]
---

# Guia per muntar les ciutats

Per a qui continuï la feina sense Claude: l'usuari o una altra IA (**OpenCode amb DeepSeek**). Tot el que cal és al repositori. **No s'ha de modelar res:** les 259 peces estan fetes i una ciutat és només una taula que diu on va cada una.

L'exemple acabat és Granada: `scripts/ciutats/maqueta_granada.gd`.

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
| `FLOTA` | Hi ha aire a sota | Poseu la `y` de la terra on va |
| `ENTERRADA` | Una terrassa més alta la talla | Allunyeu-la del mur de contenció |
| `ENCAVALCADA` | Dues peces es claven | Separeu-les els metres que diu, i 0,3 m més |
| `FORA` | Surt dels `LIMITS` | Entreu-la o poseu-hi `{"fons": true}` |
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
2. **Dibuixeu-la abans en paraules** al comentari de dalt: quina franja de z és cada cosa. Llegiu la ciutat a [[Pla dels kits de ciutats]], secció 6.
3. **`TERRES`**: una caixa per a cada tros de terra pla: `[x0, x1, z0, z1, dalt, material, baix, material_costats]`. Una terrassa alta és una caixa que comença a -0,5. Si dues es toquen, que no tinguin la mateixa cota. On hi hagi un forat (metro, cràter, riu) no hi poseu terra.
4. **L'eix**: el carrer principal, amb la fita al final. És el que es veu en arribar.
5. **Fites**, després **edificis en filera**, després **mobiliari**. Passeu el comprovador cada 10 o 15 peces, no al final.
6. **`TIRES`** per a tot el que es repeteix: murs, vies, paviments, voreres.
7. **`FONS`**: el color del terra llunyà, la ciutat llunyana (`barri`) i la serra, si n'hi ha.
8. **`VISTES`**: cinc o més. La primera, des de l'arribada, a 1,7 m d'alçada.
9. Comprovador a zero, captures, changelog, commit.

**Mides que funcionen:** carrer de vianants 6 a 8 m; avinguda 14 a 20 m; plaça 25 a 35 m; entre edificis que no es toquen, 1,5 m o bé res. Districte sencer: uns 90 m d'ample i de 90 a 130 de llarg.

**Pressupost:** fins a 1,5 milions de triangles sumant les peces (ho diu el comprovador). Les fites grosses en fan 25.000 cada una.

## 6. Materials de terra

| Lloc | Material |
| --- | --- |
| Granada, barri / palaus | `MAT_KcBrickAragon` / `MAT_KcLimestone` |
| Asfalt vell | `MAT_KcAsphalt` |
| Terra, sorra d'arena | `MAT_KcEarth`, `MAT_KcArenaSand` |
| Llosa de granit fumat (Madrid) | `MAT_KcStoneSmoked` |
| Formigó net de la CdE | `MAT_KcCdeConcrete` |
| Panot de Barcelona | `MAT_KcPanot` |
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

El detall de cada kit és a `assets/models/ciutats_source/README.md`.
