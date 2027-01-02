# Kits de ciutats i de faccions: generadors

Fan els models de `assets/models/ciutats/<prefix>/` amb Blender 5.3 i el mateix motor que el Kit Ciudad (`../ciudad_kit_source/`). El disseny, les llistes de peces i el criteri de cada lloc són a `fib/documentation/FIB/Pla dels kits de ciutats.md`.

| Prefix | Kit | | Prefix | Kit |
| --- | --- | --- | --- | --- |
| `CDE_` | Confederació de l'Ebre | | `GRX_` | Granada |
| `HOR_` | Segona Gran Horda | | `VLC_` | Puerto Hundido |
| `TEC_` | Tecnat d'Al-Andalus | | `MZ_` | M-Zero |
| `SCO_` | Sindicat Comercial de l'Onyer | | `ZGZ_` | Zaragoza |
| | | | `BCN_` | Barcelona |

## Ordres (des de `fib/`)

```
blender --background --python assets/models/ciudad_kit_source/build_city_kit.py -- tec_obra          # un mòdul
blender --background --python assets/models/ciudad_kit_source/build_city_kit.py -- TEC_MurEstuc      # una peça
godot --path . --resolution 480x270 --script res://tools/city_kit_showroom.gd -- --sortida=C:/captures --peces=TEC_MurEstuc
blender --background --python assets/models/ciutats_source/paint_ciutats.py -- panot                 # una textura
godot --headless --path . --import                                                                   # abans de provar-ho al joc
godot --headless --path . --script res://tests/audit_city_kit.gd -- 0/1 TEC_                         # cares que parpellegen: 0
```

## Afegir una peça

1. Una funció amb `@asset("TEC_Nom", "Títol en català", grup, estil, budget=...)` en un mòdul `<prefix>_<tema>.py`. El mòdul comença amb `from ciutats_parts import *`. Els mòduls que acaben en `_parts.py` són ajudants, no peces.
2. Grups: `edifici`, `ruina`, `modul`, `carrer`, `vehicle`, `infra`, `natura`, `interior`. Estils: `cde`, `horda`, `tecnat`, `sindicat`, `granada`, `valencia`, `madrid`, `zaragoza`, `barcelona`.
3. Un mòdul nou s'ha d'afegir a `CityKit.KITS` (`scripts/city_kit.gd`); un material nou, a `scripts/city_style_materials.gd`.
4. Mireu la captura de davant i de darrere, comproveu l'auditoria i passeu `test_city_kit.gd`.

## Regles de modelatge

- Metres; base a z = 0; el davant mira a **-Y**; origen centrat. Els murs i mòduls tenen l'origen al mig de la base, al pla de fora, i van cap endins (+Y).
- Quadrícula de 4 m i plantes de 3,2 m, com els `KC_Mod*`. Les fites molt grans, a 2/3 de la mida real.
- Pressupost: 15.000 triangles per edifici o mòdul, 26.000 com a màxim per a una fita única, i 24 materials per peça. Si no hi cap, es parteix en dues peces que encaixin.
- `solid()` per a cada volum que s'ha de poder tocar (caixes, sense sortir del model), deixant els passos lliures. `anchor()` per a portes, llums, rètols, fum i llocs de personatge.
- Cap cara al mateix pla que una altra d'un altre material: encasteu o separeu 1 cm. El generador avisa de les peces soltes («AVIS peça solta»): tot ha de tocar alguna cosa.
- Rètols físics en castellà a Granada, Madrid i Zaragoza; català i castellà a Barcelona; valencià i castellà a Puerto Hundido. Cap rètol que digui el que ja es veu, cap marca real i **cap text en àrab**.
- Els edificis moderns són dissenys propis inspirats en el lloc, no còpies.

## Ajudants

- `cde_guerra.py`: metralladora de trípode amb escut, en dues peces perquè l'arma giri sobre el peu (`CDE_Metralladora`, `CDE_MetralladoraPeu`).
- `ciutats_parts.py`: arcs de sis menes (`arch_panel`, `arch_band`), columnetes, estels i gelosies (`star_*`), merlets, cúpules, banyes i cranis, foc, banderes, emblemes de facció (`emblem_cde`, `emblem_tec`, `emblem_sco`; el de la Horda és `bull_skull`), plaques d'inventari, crosta de musclos i fullatge (`leafage`, amb silueta de plàtan o parra, o ovalada).
- `casco_parts.py`, `city_parts.py` i `kit_lib.py` (`../ciudad_kit_source/`): parets amb forats, finestres, balcons, motllures, cornises, portes, persianes, columnes, frontons, teulades, escales, runa, bastides i lletres.
- `coplanar.py` (`../ciudad_kit_source/`): el crida el generador a cada peça, i separa 4 mm les cares de materials diferents que cauen al mateix pla. No cal fer res, però és millor modelar-les ja separades.

## Abans de picar-hi de cap: límits dels ajudants

- `horn()` de `ciutats_parts` es torça si la corba passa per la vertical: feu servir la de `hor_parts.py`.
- `turn()` tanca els perfils oberts amb una tapa. Per fer un anell foradat (pneumàtic, cèrcol), el perfil ha d'acabar al mateix punt on comença.
- `solid()` i `anchor()` no segueixen `group()`: s'hi escriuen les coordenades finals.
- Una làmina oberta (sense gruix) es pot veure del revés en unir les peces. Marqueu-la amb `L.FACING`, com fa `face_now()` a `vlc_parts.py`.
- `text()` pren la z com a línia de base, no com a centre. A partir de 26 cm d'alçada fa corbes més fines; `res=0` ho evita si la peça va justa de triangles.
- `boxes()` i `bars()` peten amb una llista buida, i `bars()` només accepta 3 o 4 costats.
- `sheet()` amb ombrejat suau aplana les ones fines: a les teules, angle d'uns 15°.
- El generador no avisa si una peça passa de 24 materials; ho comprova `test_city_kit.gd`.
- Si moveu una peça d'un mòdul a un altre, esborreu el JSON del mòdul vell i torneu-lo a generar.
- `kit_lib.finish` infla les peces uns 4 mm: no compteu amb cotes més fines que això.

## Peces que van juntes

Es col·loquen al mateix origen i gir, si no es diu una altra cosa. La resta de cotes surten a la columna «Descripció» del `Catàleg dels kits de ciutats.md`.

| Conjunt | Peces |
| --- | --- |
| Sala del Consell | `GRX_SalaConsejo` + `GRX_SalaConsejoCupula` + `GRX_SalaConsejoEstrado` |
| Palau de Carles V | `GRX_PalacioCarlosV` + `GRX_PatioCarlosV` |
| Carmen de l'Albaicín | `GRX_Carmen` + `GRX_CarmenJardin` |
| Cràter de M-Zero | 16 `MZ_BordeCrater`, un cada 22,5°, amb `MZ_SueloVitrificado` a dins, girat de 90 en 90° |

`MZ_TunelMetro` es fa a nivell de terra: s'ha d'enfonsar 5,6 m i cal obrir-hi el terreny. `BCN_EntradaMetro` ja baixa sola fins a 3 m sota el carrer: necessita un forat de 3,1 × 6 m al terreny. `BCN_VestibulModernista` i `BCN_PortalModernista` són interiors: per fora són caixes llises i han d'anar dins d'un edifici.
