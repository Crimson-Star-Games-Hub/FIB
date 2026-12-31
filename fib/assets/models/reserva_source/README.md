# Font del kit de reserva

Scripts de Blender que generen `../reserva/`: peces fetes per avançat, encara sense lloc a cap escena.
Guia d'ús al joc: `documentation/FIB/Assets de reserva.md`.

## Construir

Des de `fib/`, amb Blender 5.3:

```
blender --background --python assets/models/reserva_source/build_reserva.py -- RV_Nom res_modul familia
blender --background --python assets/models/reserva_source/preview_reserva.py -- sortida.png RV_Nom@angle@zoom
```

`build_reserva.py` troba sol tots els `res_*.py`. Cada mòdul declara:

```python
FAMILY = "mobiliari"
ASSETS = {"RV_Nom": (funcio, "Descripció en català", "terra|paret|sostre|sobretaula", ["etiquetes"])}
```

La funció afegeix peces amb els ajudants de `../furniture_source/furn_lib.py`. El GLB va a
`../reserva/<familia>/` i la fitxa a `../reserva/cataleg/<modul>.json`. `RV_` és el prefix de les peces.

- **Orientació:** el davant mira a -Y de Blender (els vehicles, a +Y). Base a z = 0; paret al pla y = 0; sostre penjant de z = 0.
- **`*_lib.py`:** ajudants compartits d'una família (entapissats, rodes, plantes, rètols...). Mireu-los abans de fer-ne de nous.
- **`pinta_*.ps1` i `res_cartells_posters.ps1`:** pinten amb PowerShell les textures impreses d'`assets/materials/reserva/`.
- **Materials:** només noms que ja existeixin a `scripts/reserva_material_library.gd` (`MAT_Rv*`) o `furniture_material_library.gd` (`MAT_Fn*`). La vista prèvia de Blender en pinta alguns de magenta perquè no els coneix; els bons són els de Godot.

## Comprovar

```
godot --headless --path fib --script res://tools/reserva_check.gd -- RV_Nom familia
```

Límits: 15.000 triangles (vehicles, 30.000), 17 materials, base a l'origen i cap cara coplanar.
Llicència: obra pròpia del projecte. El bust i l'estàtua de `res_carrer_c.py` surten dels cossos CC0 de MakeHuman (`furn_figures.py`).

## Paranys coneguts

- **Lletres del revés:** un text de Blender amb `offset` i extrusió pot deixar la cara de davant sense soldar; en unir la peça, les normals es giren i Godot no la dibuixa (Cycles sí, i ho amaga). Feu servir `letters()` de `res_retols_lib.py`, que tanca el volum.
- **Peces de paret:** no aplaneu a z = 0 el que en penja per sota; l'origen hi és al mig, no a la base.
- **Or sobre negre:** el llautó pur reflecteix el fons fosc i no es llegeix. Per a lletres, `MAT_RvSignGold`.
- **Fusta pintada:** sobre `wood066` els colors tiren a verd; feu servir `wood051`.
