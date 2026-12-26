# Cartells i rètols — SignLibrary

**82 textures RGBA PNG (21,2 MB) + `manifest.json`** amb les cares pintades i
envellides de tots els rètols físics del joc (`scripts/sign_library.gd`,
`tests/test_signs_art.gd`). Són **obra pròpia del projecte**, generada
proceduralment amb Pillow i numpy pel guió `tools/make_signs.py`; no hi ha cap
imatge de tercers.

Cada textura porta la seva pròpia tipografia (de les fonts del sistema:
Bahnschrift, Impact, Arial Black, Georgia, Bookman Old Style, Garamond,
Franklin Gothic, Segoe Script, Ink Free, Times, Courier…), paleta, emblema o
dibuix vectorial (creu sanitària, escala de mà, roda dentada, enclusa, peix,
fulla de rodet, llamp, gota, creu gòtica, fletxa, carmanyola, llit, clau,
gerro, carretó de mercat, creu de farmàcia, escut, xemeneia de fàbrica, etc.),
marc i desgast propi: pintura escalada, rovell i regalims, ratllades, brutícia,
rivets amb halo de rovell i humitat. Els rètols de fusta i les pintures sobre
buc/far són *overlays* amb alfa (deixen veure la fusta o la xapa de sota).

## Categories

| Estil (`manifest.json`) | Ús | Exemples |
|---|---|---|
| `hospital*` | Hospital Central (interior i façana), farmàcia, senyalització de direcció i directori de plantes | HOSPITAL GENERAL, URGENCIAS, QUIRÓFANO, FARMACIA, DIRECTORIO |
| `civic*` | Ajuntament (bronze i daurat envellit) | SALON DE PLENOS, DESPACHO DEL ALCALDE, SALIDA |
| `church` | Església (fusta fosca i or escalat) | CAPILLA DEL SANTÍSIMO, SACRISTÍA, CATACUMBAS |
| `factory`, `conserves`, `hierros`, `textiles` | Fàbriques i naus industrials | CONSERVAS DEL MAR, HIERROS DEL MAR, TEXTILES RUIZ, ENLATADO, FORJA |
| `bunker*`, `sewer` | Búnker i clavegueram (xapa militar, estampat i franges de perill) | ZONA DE SEGURIDAD, ALMACÉN, GENERADORES, MANTENIMIENTO |
| `motel*` | Motel (retro Googie, habitacions 1..12 amb número i color propis) | RECEPCIÓN, HABITACIÓN 3, NO MOLESTAR, PLANTA ALTA |
| `market`, `gas`, `plaza`, `welcome` | Mercat, antiga gasolinera, plaça i benvinguda a El Raso | MERCADO, ANTIGUA GASOLINERA, PLAZA MAYOR, EL RASO |
| `workshop`, `ranch`, `wood_overlay` | Banc de fabricació, parada de Paco i cartell de fusta de la platja | TALLER DE FABRICACIÓN, FRUTAS Y VERDURAS, PLAYA DEL CAMPO |
| `painted`, `painted_dark` | Pintura directa sobre el buc, el contenidor, el far i la Confraria | CSCL EUROPA, TRANS-IBERIANA, FARO DE EL RASO, COFRADIA DE PESCADORES |

Tots els textos són en **castellà** (són cartells físics d'El Raso). Els `.import`
van amb compressió VRAM BPTC d'alta qualitat (`compress/mode=2`,
`high_quality=true`), mipmaps i `detect_3d/compress_to=0`.

## Regenerar

```powershell
python fib/tools/make_signs.py            # totes les textures + manifest
python fib/tools/make_signs.py hospital   # només les que continguin el filtre
```

Després cal reimportar a Godot (`godot --headless --path fib --import`).
El manifest aparella `estil|TEXT_SENSE_ACCENTS` amb el fitxer i el seu aspecte;
`SignLibrary` en treu la textura i el material `StandardMaterial3D` unshaded amb
*alpha scissor*. Si una textura falta, els constructors mantenen la `Label3D`
antiga com a reserva.
