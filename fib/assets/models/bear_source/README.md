# Ós bru mutat

Font de `assets/models/creatures/bear_mutant.glb` i `bear_strands.png`. Geometria i
textures pròpies, sense assets externs. Es construeix amb Blender 5.3 sense finestra:

```
blender -b --factory-startup --python prepare_bear_textures.py
blender -b --factory-startup --python build_bear.py
```

- `build_bear.py` fa servir els ajudants de `../cow_source/build_cow.py` (lofts,
  Remesh Voxel, esquelet, exportació): si els canvies, torna a generar els dos animals.
- ~33.000 triangles, 21 ossos (`Root`, `Spine`, `Chest`, `Neck`, `Head`, `Jaw`,
  `EarL/R`, `Tail1` i `*_Upper/_Lower/_Paw` per pota), 3 MB.
- Accions: `Idle`, `Walk`, `Run`, `Eat` (bucle); `Roar`, `Attack`, `Hit`, `Death` (un cop).
- Mutacions: espatlla dreta inflada, espines d'os al llom, clapes de pell nua, un ull cec.

## El pèl

No és una textura pintada: `shaders/creature_fur.gdshader` dibuixa 12 còpies inflades de la
malla que només conserven els brins de `bear_strands.png`. `BearModel` les munta amb
`next_pass` i les apaga a més de 26 m.

Cada vèrtex porta la seva posició i normal **en repòs** a les UV (UV, UV2.x i UV3), i per
això el triplanar no llisca quan l'animal camina. UV2.y és la foscor (nas, boca, orelles) i
UV4, la pell nua i la llargada del pèl. glTF desa la V girada: el shader la redreça.

El `.import` del GLB ha de tenir `gltf/embedded_image_handling=2` i el de
`bear_strands.png`, `mipmaps/generate=true`.
