---
tags: [assets, blender, guia, documentacio]
---

# Assets de reserva

Kit de peces **fetes per avançat** que encara no són a cap escena: mobles, vehicles, mobiliari urbà, rètols, plantes, runa, objectes... Són per agafar-ne quan es facin o es decorin zones noves. La llista completa, amb mides i etiquetes, és a [[Catàleg dels assets de reserva]].

Tot està modelat aquí amb scripts de Blender. L'única base externa són els cossos CC0 de MakeHuman que el joc ja feia servir, al bust i a l'estàtua del carrer (`furn_figures.py`). Les textures impreses (rètols, cartells, etiquetes) també són pròpies; la resta de materials surten de les textures CC0 d'ambientCG que el joc ja tenia.

## Posar una peça en una zona

```gdscript
ReservaAssets.spawn(self, "RV_SofaCorner", Vector3(4, 0, 2), 90.0, 1.0, true)
```

Els paràmetres són els de `RasoAssets.spawn`: pare, nom, posició, gir en graus, escala i si ha de tenir col·lisió. Sense gir, el davant mira cap a +Z (als vehicles, cap a -Z). L'origen és la base; a les peces de **paret**, el pla de la paret (z = 0, i surten cap a +Z); a les de **sostre**, el punt d'on pengen.

- **Buscar:** `ReservaAssets.find("bar")` torna les peces d'una família o amb aquella etiqueta.
- **Un altre color:** l'últim paràmetre canvia materials pel nom, sense tocar el model: `{"MAT_RvCarCream": "MAT_RvCarSky"}`. Els colors són a `ReservaMaterialLibrary` (`ROWS`, `CARS`, `GLASS`, `GLOW`).
- La peça porta el metacamp `fib_asset`, i per tant les auditories d'encavalcaments i de flotants ja la veuen.
- Els llums de la família `llums` són **només el model**: el `Light3D` s'hi afegeix a l'escena.
- Els vehicles no es condueixen ni els mobles s'obren: són decorat.

## Veure-les

```
godot --path fib --resolution 480x400 --script res://tools/reserva_showroom.gd -- --sortida=C:/captures --tria=mar,RV_ButaneOrange
```

Fa fulls de 20 peces amb els materials reals del joc.

## Afegir-ne o canviar-ne

1. Cada mòdul `assets/models/reserva_source/res_*.py` declara la família i la llista de peces. El `README.md` d'aquella carpeta explica com es construeixen.
2. Construir amb Blender, comprovar amb `tools/reserva_check.gd` i importar a Godot.
3. Tornar a generar el catàleg: `godot --headless --path fib --script res://tools/reserva_catalog.gd`.
4. Passar la suite `reserva_assets`.

| Límit | Valor |
|---|---|
| Triangles | 15.000 (vehicles, 30.000) |
| Materials per peça | 17 |
| Base | a menys de 3 cm de l'origen |
| Cares coplanars | cap (`ZfightGuard`) |

## Text i iconografia per validar

Els rètols, cartells i etiquetes porten noms **inventats per IA**, en castellà. Cal que algú els validi abans de fer-los servir (vegeu [[TO DO]]).

| On és | Què hi diu o què s'hi veu |
|---|---|
| Cartell de l'Alcalde | «EL ALCALDE VELA POR EL RASO · ORDEN · AGUA · LUZ», amb un retrat en silueta (barret i estrella). **El més delicat pel cànon** |
| Cartells i columna de cartells | Cine Gloria, Teatro Gloria, «La sombra del puerto» (Elvira Cano, Tomás Ledesma), Circo Maximino, Vermut Don Hilario, Levante Expreso, Aeroclub del Sureste, plaça de toros, fira d'El Raso de l'1 al 9 de setembre, balneari del Mar Menor, Cooperativa de El Raso |
| Carrers i senyals | Calle Mayor, Plaza de la Gloria, Calle del Mar, Paseo de la Sal, Callejón del Azahar, Avenida de la Huerta; Murcia 32, Cartagena 41, San Pedro 9, El Raso 4, C-3319 km 12; Camping El Pinar |
| Cartells de supervivents | «REFUGIO · 2 noches · agua», «TRUEQUE · se cambia de todo», AGUA |
| Pissarra de bar | menú i preus en pessetes |
| Furgonetes i camions | PANADERÍA / PAN DE LEÑA, HELADOS / Fríos y horchata, CHURROS / Chocolate y buñuelos, MUDANZAS / Guardamuebles |
| Fira i espectacle | TAQUILLA, TIRO AL BLANCO, LA ADIVINA, ALGODÓN DE AZÚCAR; la màquina de força (CAMPEÓN, FORZUDO, HOMBRE, CHAVAL, FLOJO, MOSQUITO); partitura «PASODOBLE» |
| Ràdios | dial amb MADRID, MURCIA, PARIS i LISBOA |
| Laboratori | pissarra amb «MUESTRA 7-B» i «NO se detiene en frío»; radiografies datades el 14-3-62 |
| Obra i indústria | PELIGRO / ALTA TENSIÓN, CEMENTO PORTLAND, OBRA / PROHIBIDO EL PASO, ASEO, ACEITE |
| Setmana Santa i falles | caputxa de natzarè, pas amb creu i corona, gegant de processó; falla d'un ric assegut a la caixa forta. Pot ser sensible |
| Esquelets i tombes | quatre esquelets amb roba i botes (potser massa sencers per a 150 anys), una tomba amb casc de tipus militar i tres tombes amb la pala clavada |
| Plantes mutants | gerres amb dents, bulbs que fan llum i un girasol carnós: disseny inventat |
| Menjar fresc | nevera plena, pa, peix, pastissos: només té sentit en llocs habitats |
| Terminal verd i consola | «CENTRO DE CALCULO», llistat d'expedients amb cens, racions i un expedient «SIN TITULO» amb clau d'accés. **Insinua lore** |
| Diari | «EL ECO DE LEVANTE»: «CIERRAN EL PUERTO. Las familias esperan noticias del último barco»; anunci de «Jabón La Palmera». **Insinua lore** |
| Mapa, cartes i papers | pobles i costa inventats (La Sierra, Los Llanos, Torre Alta, Puerto Viejo) amb una creu vermella al sud; carta de Ginés a Amparo Ruiz; bitllets del «Banco de Levante»; tabac «La Almenara», «Hotel Palmeras», «Agua de Azahar» |
| Escola | pissarra amb «Lunes, 12 de mayo» i «El agua es de todos» com a càstig; noms ANA, LUIS, PEPE, ROSA i JUAN al penja-robes |
| Màquina d'escriure | marca «HISPANIA», inventada; no s'ha comprovat que no n'hi hagués cap de real |
| Presó | cadira elèctrica, cadira de contenció, grillons i picota. Contingut sensible |
| Bust de bronze i estàtua | placa «A LOS VECINOS DE ESTA VILLA QUE LA LEVANTARON CON SUS MANOS 1934» sota un home barbut sense nom; dona amb torxa sense placa |
| Quiosc | «EL ECO DE LEVANTE: SIN NOTICIAS DE LA CAPITAL» i la revista «HOGAR»; cartells de ball, circ i costa. **Insinua lore** |
| Pissarra de guàrdies | «TURNOS DE GUARDIA» (Torre, Puerta, Pozo) amb Inés, Tomás, Rosa i Chelo. **Rosa ja és una veïna de l'Arrabal** |
| Taula del mapa | El Raso amb una «Cantera» que no existeix al joc, una creu vermella i una ruta de punts que semblen una pista. **Insinua lore** |
| Bandera i memorial | sol sobre dues onades, pensada com a neutral (es pot llegir com una facció nova); memorial amb casc i plaques, sense noms |
| Premsa i postals del bar | «LA VOZ DEL SEGURA», «EL HERALDO» (nom de diari molt comú), «CINE Y RADIO», «TOROS Y FERIA»; El Raso com a destinació turística; milió «VIAJE LUNAR»; preus en pessetes (1 PTA) |
| Casino | dotze cançons inventades a la gramola («La noche en El Raso», «Tango del Segura»...), regles als tapets, GUARDARROPA |
| Cotxes | matrícules «MU·…»; la patrulla porta «PGE·1147» (PGE era el prefix real del Parc de Govern) i «POLICÍA»; la berlina oficial, «MU·0001» i banderins sense escut; taxi núm. 27 |
| Mar | medusa i peix mutants inventats; minisubmarí groc i vermell, molt més viu que la paleta del joc |
