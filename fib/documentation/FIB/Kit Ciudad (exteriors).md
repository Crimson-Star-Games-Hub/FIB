---
tags: [assets, blender, exteriors, ciudad-caos]
---

# Kit Ciudad (exteriors)

177 models d'exterior (71 MB) per muntar zones noves: edificis sencers, ruïnes, mòduls, carrer, vehicles, trens, horta, carretera i control de pas. Pensat per a zones futures. Els edificis de Ciudad Caos no surten d'aquí, sinó de les taules de [[Pla de Ciudad Caos 2.0]]; el mobiliari, els vehicles i la vegetació també hi poden servir.

**Encara no hi ha cap peça col·locada a cap escena del joc.** És un magatzem: cada zona n'agafa el que necessita.

## Veure'l

Obre `tools/city_kit_gallery.tscn` a l'editor i prem F6. Hi ha un carrer per estil, amb el nom, les mides i els triangles de cada peça.

- Ratolí i WASD per volar, Q/E per baixar i pujar, Maj per anar de pressa.
- C ensenya les col·lisions, P reparteix els colors, les fletxes canvien de carrer i Esc deixa anar el ratolí.

## Fer-lo servir

```gdscript
CityKit.spawn(root, "KC_CasaBalcones", Vector3(4, 0, -12), 90.0)      # amb col·lisions
var casa := CityKit.spawn(root, "KC_CasaBalcones", Vector3(16, 0, -12))
CityKit.paint(casa, {"MAT_KcWall": "MAT_KcStuccoRose", "MAT_KcPaint": "MAT_KcMetalBlue"})
CityKit.vary(casa, 3)                                                 # una de les vuit combinacions fetes
CityKit.anchors("KC_CasaBalcones", "door")                            # on són les portes
CityKit.names("edifici", "casco")                                     # què hi ha per triar
```

- L'origen és a terra, al mig de la peça, i la façana mira cap a +Z.
- **Repintar:** quatre materials tenen un nom genèric perquè una mateixa casa serveixi per a moltes: `MAT_KcWall` (paret), `MAT_KcJoinery` (fusteria), `MAT_KcPaint` (pintura) i `MAT_KcCloth` (tela). Els colors disponibles són a les taules de `scripts/city_material_library.gd`.
- **Ancoratges:** cada peça diu on té les portes i altres punts útils (tipus, lloc, gir, amplada i alçada). Serveixen per posar-hi una `Door`, un llum o un NPC sense mesurar res.
- **Interiors:** els edificis són només façana i volum. Les portes són tancades: per entrar-hi cal una `Door` de transició a l'ancoratge.
- **Rendiment:** en una escena gran, `StaticBatcher` fusiona les peces com la resta del món.

- **Vies:** el cap del carril és a 0,42 m. Un vagó sobre la via va a Y 0,42. L'andana fa 1,12 m i l'eix de la via va a 1,75 m de la vora. `KC_ViaRecta` porta l'ancoratge `rail`.
- **Mòduls (`KC_Mod*`):** quadrícula de 4 m i 3,2 m per planta. Les regles d'encaix són a dalt de `kit_modulos.py`.
- **Peces que es repeteixen:** porxo cada 4 m, mur de pedra seca i guarda-rail cada 4 m, tanques de xapa cada 3 m, andana, marquesina i via cada 6 m.

## Límits coneguts

- Les escales i rampes tenen col·lisions en graons de 14-20 cm. El jugador en puja de fins a 60 cm, però **no s'han recorregut dins del joc**: cal pujar-hi el primer cop que es facin servir.
- Els taulers del pont (4,6 m) i del pas elevat (6,6 m) acaben a l'aire: el terreny o una rampa hi han d'arribar.
- `KC_PasoSubterraneo` no baixa enlloc: el fons fosc és per posar-hi una transició.
- Els murs amb finestra tenen la col·lisió sencera: ni les bales ni el cos no hi passen.
- L'estació, el palau i el cortijo passen de 20.000 triangles. Són peces úniques: no s'han de repetir.
- `KC_MilTenda` i `KC_MilCaixes` porten la lona blava genèrica; per a un campament, `{"MAT_KcCloth": "MAT_KcTarpGreen"}`.

## Regles

- Mides, col·lisions i ancoratges surten del generador de Blender i van al catàleg (`assets/models/ciudad_kit/catalog/`). No s'escriuen a mà enlloc.
- Els rètols són en castellà i cap no descriu un estat evident.
- Per afegir-hi peces: `assets/models/ciudad_kit_source/README.md`.

## Proves

- `tests/test_city_kit.gd`: catàleg i models quadren, materials coneguts, pressupost, col·lisions dins del model i portes lliures.
- `tests/audit_city_kit.gd`: parpelleig de cares coplanars, peça a peça. Ha de donar 0. És més estricta que `audit_zfight.gd`: no es refia de `SurfaceLift` dins d'una mateixa família de materials, perquè allà el resultat depèn de l'ordre de càrrega.

## Catàleg

### El Casco Viejo (`casco`, 22 peces)

**Edificis** (`edifici`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_CasaBalcones` | Casa de veïns amb balcons i botiga | 9,9 × 13,9 × 11,0 | 13.296 |
| `KC_CasaEstrecha` | Casa estreta de quatre plantes amb sòcol de rajola | 6,0 × 15,6 × 10,2 | 10.652 |
| `KC_CasaMiradores` | Casa de cantonada amb xamfrà i miradors | 10,8 × 17,5 × 10,8 | 16.400 |
| `KC_CasaSoportales` | Casa sobre porxos transitables | 11,8 × 13,6 × 12,7 | 16.906 |
| `KC_Convento` | Convent amb torre mirador de gelosies | 16,9 × 14,5 × 8,2 | 16.920 |
| `KC_PalacioBarroco` | Palauet barroc amb portada, escut | 18,3 × 13,3 × 12,7 | 21.556 |
| `KC_PuertaCiudad` | Porta monumental de la ciutat | 13,6 × 11,7 × 3,9 | 9.960 |

**Ruïnes i obres** (`ruina`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_RuinaCampanario` | Campanar esberlat amb la campana caiguda | 7,6 × 17,4 × 7,7 | 13.940 |
| `KC_RuinaClaustro` | Galeria de claustre amb arcs caiguts | 17,4 × 5,4 × 7,3 | 11.078 |
| `KC_RuinaEsquina` | Casa amb la cantonada caiguda i els pisos a la vista | 11,0 × 12,4 × 11,1 | 15.088 |
| `KC_RuinaFachada` | Façana dempeus apuntalada per darrere | 10,4 × 11,5 × 6,0 | 12.794 |
| `KC_RuinaNave` | Nau d'església sense coberta | 13,1 × 11,1 × 18,3 | 15.322 |

**Mòduls** (`modul`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_CruzTermino` | Creu de terme sobre graons | 3,4 × 6,3 × 3,4 | 1.816 |
| `KC_EstatuaSanto` | Estàtua d'un sant sobre pedestal | 2,5 × 4,8 × 2,5 | 5.760 |
| `KC_FachadaIglesia` | Façana d'església barroca | 13,9 × 18,1 × 2,5 | 16.216 |
| `KC_FuenteTaza` | Font barroca de tassa gallonada | 7,4 × 4,1 × 7,4 | 6.216 |
| `KC_PorcheModulo` | Mòdul de porxo de 4 m | 4,0 × 5,7 × 3,5 | 1.806 |

**Carrer** (`carrer`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_FarolaFundicion` | Fanal de fosa del casc antic | 1,5 × 4,0 × 0,6 | 1.972 |
| `KC_FuentePublica` | Font pública de fosa | 1,1 × 1,5 × 1,2 | 1.908 |
| `KC_PilonasCadena` | Pilones amb cadena | 2,3 × 0,9 × 0,2 | 3.432 |
| `KC_PozoHierro` | Pou de pedra amb arc de forja | 2,9 × 3,5 × 2,9 | 4.618 |
| `KC_VallaFundicion` | Tanca de fosa (2 m) | 2,0 × 1,9 × 0,3 | 2.216 |

### El Ensanche (`ensanche`, 24 peces)

**Edificis** (`edifici`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_Aparcamiento` | Aparcament de tres plantes amb rampes | 25,3 × 12,0 × 16,3 | 5.256 |
| `KC_BloqueGalerias` | Bloc d'habitatges amb galeries corregudes | 22,3 × 21,1 × 12,7 | 17.520 |
| `KC_CasaCambio` | Casa de Cambio | 11,9 × 11,2 × 10,5 | 10.620 |
| `KC_CasinoDeco` | Casino art déco de marbre negre i llautó | 18,5 × 14,3 × 15,3 | 9.908 |
| `KC_CineColiseo` | Cinema Coliseo | 16,1 × 14,9 × 20,9 | 5.984 |
| `KC_EsquinaRedonda` | Bloc de cantonada amb balcons corbs i botigues | 15,7 × 21,1 × 15,7 | 12.284 |
| `KC_EstructuraHormigon` | Estructura de formigó de quatre plantes | 14,4 × 13,7 × 10,0 | 7.740 |
| `KC_GrupoEscolar` | Grup escolar amb porxo | 23,8 × 10,8 × 13,8 | 7.288 |
| `KC_MercadoAbastos` | Mercat d'abastos amb voltes de formigó | 19,7 × 7,3 × 24,0 | 12.208 |
| `KC_ObraTapiada` | Edifici a mig fer, tancat amb totxo i habitat | 11,8 × 11,5 × 9,6 | 9.124 |
| `KC_OficinasCelosia` | Oficines amb façana de gelosia | 14,7 × 17,7 × 11,0 | 11.764 |
| `KC_TorreInacabada` | Torre a mitges amb el nucli a la vista | 14,2 × 30,1 × 14,3 | 10.654 |
| `KC_TorrePunto` | Torre d'habitatges de nou plantes | 13,2 × 36,1 × 15,5 | 17.268 |
| `KC_TorreTelecom` | Delegació de telecomunicacions amb antena | 13,4 × 33,7 × 12,6 | 10.834 |

**Ruïnes i obres** (`ruina`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_BloqueColapsado` | Bloc plegat planta sobre planta | 18,3 × 10,3 × 13,4 | 13.988 |

**Carrer** (`carrer`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_BancoJardinera` | Banc amb jardinera | 2,5 × 1,4 × 1,0 | 2.184 |
| `KC_ColumnaAnuncios` | Columna d'anuncis | 1,8 × 4,1 × 1,8 | 3.852 |
| `KC_ConjuntoObra` | Contenidor, formigonera, encofrats i ferralla | 9,5 × 1,8 × 4,6 | 6.698 |
| `KC_FarolaAvenida` | Fanal d'avinguda de dos braços | 4,9 × 8,3 × 0,6 | 2.528 |
| `KC_PasoSubterraneo` | Boca de pas subterrani | 3,3 × 3,0 × 5,3 | 2.408 |
| `KC_RelojCalle` | Rellotge de carrer | 0,8 × 4,1 × 0,5 | 2.184 |
| `KC_Semaforo` | Semàfor de cantonada | 0,7 × 3,4 × 0,8 | 1.760 |

**Vehicles** (`vehicle`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_Tranvia` | Tramvia urbà | 2,2 × 4,2 × 9,4 | 9.362 |

**Infraestructura** (`infra`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_GruaTorre` | Grua torre rovellada | 34,1 × 36,3 × 4,4 | 7.248 |

### La Estación i indústria (`estacion`, 23 peces)

**Edificis** (`edifici`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_AlmacenMercancias` | Magatzem de mercaderies amb moll de càrrega | 20,6 × 7,9 × 11,8 | 14.092 |
| `KC_CabinaSenales` | Cabina d'agulles sobre pilars | 7,3 × 7,6 × 5,0 | 10.664 |
| `KC_EstacionTren` | Estació de tren amb rellotge i marquesina | 17,4 × 10,5 × 12,1 | 25.438 |
| `KC_TallerSierra` | Taller ferroviari amb coberta de serra | 18,5 × 7,4 × 13,4 | 16.104 |

**Mòduls** (`modul`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_AndenModulo` | Mòdul d'andana de 6 m | 6,0 × 1,1 × 4,4 | 1.742 |
| `KC_MarquesinaAnden` | Mòdul de marquesina d'andana de 6 m | 6,0 × 4,1 × 5,0 | 3.532 |

**Carrer** (`carrer`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_PilaPalets` | Pila de palets | 1,3 × 0,8 × 1,4 | 3.416 |

**Vehicles** (`vehicle`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_CochePasajeros` | Cotxe de viatgers abandonat | 16,4 × 4,1 × 3,0 | 11.748 |
| `KC_Dresina` | Dresina de palanca | 2,1 × 1,6 × 1,9 | 3.148 |
| `KC_LocomotoraManiobras` | Locomotora dièsel de maniobres | 9,2 × 4,1 × 2,9 | 10.664 |
| `KC_VagonBorde` | Vagó de vores baixes amb carbó | 9,4 × 2,3 × 3,2 | 10.504 |
| `KC_VagonCerrado` | Vagó tancat de mercaderies | 9,4 × 3,8 × 3,1 | 9.892 |
| `KC_VagonCisterna` | Vagó cisterna | 9,8 × 4,1 × 2,8 | 10.020 |

**Infraestructura** (`infra`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_ChimeneaLadrillo` | Xemeneia industrial de maó de 23 m | 3,9 × 23,6 × 3,9 | 5.352 |
| `KC_GruaPortico` | Grua pòrtic de l'estació de càrrega | 11,3 × 8,1 × 5,4 | 5.896 |
| `KC_PasarelaVias` | Pas elevat de ferro sobre les vies | 11,4 × 6,9 × 13,6 | 16.644 |
| `KC_SenalLuminosa` | Senyal lluminós de via | 1,2 × 5,1 × 0,7 | 1.524 |
| `KC_SilosCinta` | Parella de sitges amb cinta transportadora | 18,3 × 13,7 × 5,0 | 12.052 |
| `KC_SubestacionElectrica` | Subestació elèctrica tancada | 10,6 × 5,9 × 8,6 | 13.568 |
| `KC_TopeVia` | Final de via amb topera | 3,0 × 1,5 × 4,0 | 2.694 |
| `KC_TorreAgua` | Torre d'aigua per a locomotores | 5,2 × 10,4 × 6,9 | 5.924 |
| `KC_ViaCurva` | Tram de via corba (15 graus, radi 24 m) | 6,7 × 0,5 × 4,8 | 3.718 |
| `KC_ViaRecta` | Tram de via recta de 6 m | 6,0 × 0,5 × 4,1 | 2.934 |

### El Arrabal i barraques (`arrabal`, 27 peces)

**Edificis** (`edifici`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_BarracaChapa` | Barraca baixa de xapa | 5,5 × 3,4 × 4,0 | 7.524 |
| `KC_BarracaLona` | Tenda de lona amb pals i pneumàtics | 6,4 × 2,9 × 5,9 | 6.500 |
| `KC_BarracaMuro` | Barraca aixecada sobre una casa en ruïnes | 7,1 × 3,8 × 5,6 | 11.102 |
| `KC_BarracaPisos` | Barraca de dos pisos amb escala de mà | 4,7 × 5,7 × 4,9 | 11.766 |
| `KC_BarracaPorche` | Barraca de fusta amb porxo | 5,8 × 4,6 × 5,8 | 11.006 |
| `KC_CasaAutobus` | Casa dins d'un autobús vell | 9,5 × 3,7 × 4,6 | 10.806 |
| `KC_CasaContenedores` | Casa de dos contenidors amb escala | 7,5 × 6,4 × 6,8 | 12.524 |
| `KC_Posada` | Posada amb taulell i galeria | 8,6 × 6,8 × 7,3 | 15.242 |
| `KC_Taller` | Taller obert de xapa | 7,3 × 3,5 × 5,6 | 13.392 |

**Mòduls** (`modul`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_EscaleraMadera` | Escala de fusta fins a 1,20 m | 1,7 × 2,2 × 1,4 | 836 |
| `KC_PasarelaMadera` | Passarel·la de fusta, tram de 3 m | 3,0 × 2,2 × 1,4 | 1.364 |
| `KC_VallaChatarra` | Tanca de xapa, tram de 3 m | 3,0 × 2,4 × 1,7 | 1.328 |
| `KC_VallaChatarraB` | Tanca de portes de cotxe i palets, tram de 3 m | 3,0 × 2,3 × 1,1 | 2.740 |

**Carrer** (`carrer`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_BobinaCable` | Bobina de cable | 1,5 × 0,8 × 1,2 | 2.468 |
| `KC_CarroMadera` | Carro de mà de fusta | 1,5 × 1,1 × 2,5 | 5.568 |
| `KC_HornoComun` | Forn i foc comú de cuina | 4,1 × 3,2 × 3,3 | 4.892 |
| `KC_Letrina` | Latrina de fusta | 2,0 × 2,6 × 1,9 | 1.704 |
| `KC_MastilSodio` | Màstil de focus de sodi | 2,0 × 6,7 × 1,2 | 2.362 |
| `KC_PilaNeumaticos` | Pila de pneumàtics | 1,6 × 0,9 × 1,2 | 5.680 |
| `KC_PuestoCarne` | Parada de carn i peix amb ganxos | 3,2 × 2,5 × 2,3 | 8.284 |
| `KC_PuestoChatarra` | Parada de ferralla i eines | 3,5 × 2,6 × 2,5 | 8.006 |
| `KC_PuestoTelas` | Parada de teles i roba | 3,5 × 2,5 × 2,5 | 7.288 |
| `KC_Tendedero` | Estenedor entre pals | 4,5 × 2,3 × 1,4 | 2.368 |

**Infraestructura** (`infra`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_CasetaGenerador` | Caseta del generador | 3,6 × 3,5 × 2,6 | 5.924 |
| `KC_PuertaChatarra` | Porta de l'arrabal feta de ferralla | 6,9 × 4,4 × 2,6 | 7.856 |
| `KC_RecogeAguas` | Recollida d'aigua de pluja amb bidons | 3,4 × 2,9 × 2,4 | 4.488 |
| `KC_TorreChatarra` | Torre de guaita amb escala | 3,4 × 7,3 × 3,5 | 6.998 |

### Horta, carretera i costa (`rural`, 24 peces)

**Edificis** (`edifici`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_Aljibe` | Aljub de volta | 8,3 × 3,1 × 7,5 | 4.822 |
| `KC_BarracaHuertana` | Barraca de l'horta amb sostre de canya | 6,8 × 6,4 × 9,2 | 12.170 |
| `KC_Cortijo` | Cortijo amb pati tancat | 17,7 × 9,1 × 16,8 | 21.152 |
| `KC_Ermita` | Ermita amb espadanya | 7,5 × 9,3 × 11,9 | 10.888 |
| `KC_Invernadero` | Hivernacle de l'horta | 7,0 × 3,4 × 15,2 | 13.010 |
| `KC_MolinoViento` | Molí de vent del camp de Cartagena | 8,1 × 11,7 × 10,1 | 6.822 |
| `KC_NaveAgricola` | Magatzem de la cooperativa agrícola | 14,0 × 7,1 × 19,9 | 14.588 |

**Ruïnes i obres** (`ruina`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_Pajar` | Pallissa de pedra mig sense teulada | 11,4 × 5,5 × 8,1 | 8.958 |
| `KC_TorreVigia` | Torre de guaita medieval | 9,3 × 10,2 × 7,9 | 10.354 |

**Mòduls** (`modul`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_CementerioPortal` | Portal i tàpia de cementiri | 12,4 × 5,0 × 1,5 | 3.888 |
| `KC_MuroPiedraSeca` | Mur de pedra seca, tram de 4 m | 4,0 × 1,1 × 1,4 | 4.728 |
| `KC_NichosModulo` | Mur de nínxols, tram de 3 m | 3,0 × 3,0 × 2,3 | 6.348 |

**Carrer** (`carrer`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_TumbasConjunto` | Grup de tombes antigues | 5,1 × 1,6 × 2,7 | 3.372 |

**Vehicles** (`vehicle`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_Pickup` | Camioneta oberta | 1,9 × 1,8 × 5,1 | 9.078 |
| `KC_Tractor` | Tractor agrícola | 1,9 × 2,3 × 3,5 | 7.992 |

**Infraestructura** (`infra`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_Noria` | Sènia de regar | 8,6 × 5,8 × 4,1 | 10.972 |
| `KC_PuentePiedra` | Pont de pedra de dos ulls | 22,0 × 5,6 × 9,4 | 9.358 |
| `KC_VallaPublicitaria` | Tanca publicitària de carretera | 8,2 × 5,9 × 3,1 | 5.596 |

**Natura** (`natura`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_Agave` | Atzavara amb pitero | 2,4 × 4,6 × 2,3 | 4.764 |
| `KC_Chumbera` | Figuera de pala | 2,4 × 1,6 × 1,7 | 10.100 |
| `KC_Limonero` | Llimoner | 3,6 × 3,2 × 3,5 | 13.052 |
| `KC_Naranjo` | Taronger | 3,4 × 3,2 × 3,2 | 13.052 |
| `KC_PalmeraDatilera` | Palmera datilera | 5,2 × 9,2 × 5,7 | 9.224 |
| `KC_PalmeraSeca` | Estípit de palmera morta | 1,6 × 6,1 × 1,1 | 2.398 |

### Militar i control de pas (`militar`, 14 peces)

**Edificis** (`edifici`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_MilGarita` | Garita de control | 3,5 × 4,8 × 3,3 | 5.744 |
| `KC_MilPavello` | Tendal de comandament | 6,0 × 2,8 × 4,9 | 5.156 |
| `KC_MilTenda` | Tenda militar gran | 7,6 × 3,0 × 9,4 | 6.544 |

**Mòduls** (`modul`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_MilFilat` | Filat d'arç | 4,0 × 1,4 × 1,6 | 5.304 |
| `KC_MilSacsCorba` | Parapet de sacs en angle | 2,1 × 1,2 × 2,1 | 3.344 |
| `KC_MilSacsRecte` | Parapet de sacs recte | 3,1 × 1,2 × 1,3 | 3.496 |

**Carrer** (`carrer`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_MilCaixes` | Pila de subministraments amb lona | 2,8 × 1,4 × 1,5 | 5.144 |

**Vehicles** (`vehicle`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_MilAntena` | Remolc amb antena de ràdio | 5,1 × 9,5 × 4,4 | 5.410 |

**Infraestructura** (`infra`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_MilBarrera` | Barrera de control abatible | 5,7 × 1,2 × 0,6 | 1.688 |
| `KC_MilBarricada` | Barricada de mobles i pneumàtics | 9,4 × 2,1 × 1,9 | 8.932 |
| `KC_MilErico` | Eriçó txec | 1,7 × 1,3 × 1,6 | 612 |
| `KC_MilJersey` | Barrera de formigó | 2,6 × 0,9 × 0,8 | 1.094 |
| `KC_MilNiu` | Niu de metralladora | 3,5 × 2,3 × 3,4 | 9.732 |
| `KC_MilTorre` | Torre de guaita d'acer | 4,0 × 9,2 × 4,0 | 6.088 |

### Comú: carrer, vehicles i mòduls (`comu`, 43 peces)

**Ruïnes i obres** (`ruina`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_ModForjatTrencat` | Mòdul · forjat esfondrat | 4,0 × 0,6 × 4,0 | 1.318 |
| `KC_ModMurTrencat` | Mòdul · paret esfondrada | 4,1 × 3,3 × 3,0 | 2.572 |

**Mòduls** (`modul`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_Guardarrail` | Tanca de seguretat, tram de 4 m | 4,0 × 1,0 × 0,4 | 1.052 |
| `KC_ModAmpit` | Mòdul · ampit de terrat | 4,0 × 1,0 × 0,4 | 104 |
| `KC_ModCarener` | Mòdul · carener de teula | 4,0 × 0,2 × 0,3 | 332 |
| `KC_ModCoberta` | Mòdul · terrat pla de 4 × 4 | 4,0 × 0,8 × 4,0 | 276 |
| `KC_ModEscala` | Mòdul · escala de dos trams | 2,5 × 4,0 × 3,1 | 1.628 |
| `KC_ModForjat` | Mòdul · forjat de 4 × 4 | 4,0 × 0,3 × 4,0 | 84 |
| `KC_ModForjatEscala` | Mòdul · forjat amb forat d'escala | 4,0 × 1,2 × 4,0 | 836 |
| `KC_ModMur` | Mòdul · paret llisa | 4,0 × 3,2 × 0,4 | 64 |
| `KC_ModMurBalco` | Mòdul · paret amb balcó | 4,0 × 3,8 × 1,7 | 2.020 |
| `KC_ModMurBotiga` | Mòdul · paret amb aparador obert | 4,0 × 3,2 × 0,5 | 1.328 |
| `KC_ModMurContencio` | Mòdul · mur de contenció | 4,0 × 2,5 × 0,8 | 2.256 |
| `KC_ModMurFinestra` | Mòdul · paret amb finestra | 4,0 × 3,2 × 0,5 | 1.008 |
| `KC_ModMurPorta` | Mòdul · paret amb porta | 4,0 × 3,2 × 0,9 | 880 |
| `KC_ModPersiana` | Mòdul · paret amb porta de magatzem | 4,0 × 3,2 × 0,5 | 1.220 |
| `KC_ModPilar` | Mòdul · pilar de cantonada | 0,5 × 3,2 × 0,5 | 236 |
| `KC_ModTapia` | Mòdul · tàpia de pati | 4,3 × 2,6 × 0,5 | 564 |
| `KC_ModTapiaReixa` | Mòdul · reixa de pati | 4,1 × 2,6 × 1,7 | 1.564 |
| `KC_ModTendal` | Mòdul · tendal de botiga | 3,7 × 0,9 × 1,3 | 1.224 |
| `KC_ModTester` | Mòdul · tester de teulada de 8 m | 8,0 × 1,5 × 0,4 | 328 |
| `KC_ModTeulada` | Mòdul · vessant de teula | 4,0 × 1,9 × 4,4 | 1.176 |
| `KC_ModVorera` | Mòdul · vorera amb vorada | 4,0 × 0,2 × 2,0 | 1.852 |
| `KC_ModVoreraCantonada` | Mòdul · cantonada de vorera | 2,0 × 0,2 × 2,0 | 1.640 |
| `KC_ModVoreraTrencada` | Mòdul · vorera malmesa | 4,0 × 0,4 × 2,0 | 2.944 |
| `KC_PasoElevado` | Pas elevat d'autopista, tram de 16 m | 16,0 × 7,3 × 10,2 | 3.030 |

**Carrer** (`carrer`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_BuzonCorreos` | Bústia de correus | 0,6 × 1,5 × 0,6 | 1.564 |
| `KC_CabinaTelefono` | Cabina de telèfon | 1,2 × 2,6 × 1,0 | 3.084 |
| `KC_Papelera` | Paperera de carrer | 0,4 × 1,1 × 0,6 | 912 |
| `KC_Quiosco` | Quiosc de premsa | 3,4 × 4,1 × 3,4 | 4.744 |
| `KC_SenalDirecciones` | Pal indicador amb fletxes | 2,4 × 3,4 × 0,8 | 3.880 |
| `KC_SenalProhibido` | Senyal de direcció prohibida | 0,7 × 2,7 × 0,3 | 1.988 |
| `KC_SenalStop` | Senyal de stop | 0,8 × 2,8 × 0,3 | 1.030 |

**Vehicles** (`vehicle`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_AutobusChatarra` | Autobús urbà desballestat | 3,0 × 3,1 × 10,6 | 9.770 |
| `KC_Bicicleta` | Bicicleta de passeig | 0,6 × 1,0 × 1,8 | 4.466 |
| `KC_CamionCaja` | Camió de caixa | 2,6 × 3,3 × 7,6 | 10.172 |
| `KC_CocheQuemado` | Carcassa de cotxe cremat | 1,7 × 1,3 × 4,5 | 7.334 |
| `KC_Furgoneta` | Furgoneta de repartiment | 2,1 × 2,2 × 4,9 | 9.513 |
| `KC_Motocicleta` | Motocicleta de carenat | 0,7 × 1,2 × 1,9 | 5.234 |

**Infraestructura** (`infra`)

| Peça | Què és | Amplada × alçada × fons (m) | Triangles |
|---|---|---|---|
| `KC_BocaTunel` | Boca de túnel de carretera | 17,4 × 7,8 × 15,2 | 5.632 |
| `KC_Peaje` | Peatge d'autopista de dos carrils | 13,5 × 6,0 × 8,9 | 10.324 |
| `KC_PorticoAutopista` | Pòrtic de senyalització d'autopista | 16,7 × 8,2 × 1,1 | 5.912 |
| `KC_TorreElectrica` | Torre d'alta tensió | 8,5 × 23,6 × 4,7 | 7.794 |
