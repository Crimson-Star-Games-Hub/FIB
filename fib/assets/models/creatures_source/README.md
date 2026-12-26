# Gos mutant del clavegueram (Tripo Studio + Blender)

Pipeline del model realista i animat dels **gossos mutants** del clavegueram i del búnquer. El GLB final és a `../creatures/dog_mutant.glb` i el controla `scripts/mutant_dog_model.gd` des de `MutantDog`.

## Origen i llicències

- **Model base generat amb Tripo Studio MCP** (compte personal de l'usuari; sense crèdits de tercers ni assets externs CC-BY). El resultat de la generació pertany al compte de Tripo de l'usuari i es regeix pels termes de Tripo Studio; el projecte no en desa cap URL signada ni cap credencial.
- **Text:** «Post-apocalyptic mutant guard dog from the sewers: a large scarred mongrel wolfhound with matted dirty grey-brown fur, exposed raw flesh and old scars on its ribs and shoulder, glowing orange-red eyes, torn ears, and a rusted studded leather collar with a short broken chain. Realistic AAA game creature, muscular quadruped anatomy, four legs, long tail, menacing snarling expression, standing neutral pose, full body, four paws on the ground. Detailed skin and fur texture.»
- **Generació (text_to_model):** tasca `01a28e89-7e35-7aff-819b-c6fef8c208aa`, model `v3.1-20260211`, `face_limit=16000`, `texture=true`, `pbr=false`, `texture_quality=standard`; model resultant `01a28e8a-3551-7d8e-ac7b-4cb220fd92ce` (10.879 vèrtexs, 15.848 triangles, textura 2048² original).
- **Esquelet (rig_model):** tasca `01a28e8a-a72c-7e33-baeb-f709272ee592`, `topology=quadruped`, `spec` per defecte de Tripo; model rigat `01a28e8b-0550-7bde-95d1-020c423f1306`, 38 ossos (Root, Spine_0..4, Tail_0..3, Head_0..3, mandíbula, orelles, potes davanteres i del darrere).
- **Exportació en brut:** tasca `01a28e8b-5b0d-77e1-8ea8-5db14af0a7ca` (`export_id 01a28e8b-5b21-7ecf-bfb5-45e83131c49c`) → `dog_mutant_raw.glb` (1,25 MB, GLB Meshopt de Tripo). Aquest fitxer es guarda aquí per poder reconstruir el GLB final sense tornar a gastar crèdits.
- **Animacions i material PBR:** fetes a Blender 5.2.3 amb `build_dog.py` (no es van generar ni pagar moviments de Tripo); les textures optimitzades surten de `prepare_dog_textures.py` (Pillow/numpy).

## Fitxers

- `dog_mutant_raw.glb` — GLB rigat de Tripo en estat de repòs, sense animacions.
- `prepare_dog_textures.py` — extreu la textura JPEG del GLB, la redueix a 1024² i en deriva mapa de normals i mapa de rugositat (pels/brutícia ~0,90; zones humides ~0,55).
- `opt_textures/` — `dog_mutant_diff.jpg`, `dog_mutant_norm.jpg`, `dog_mutant_rough.jpg` (3 fitxers, ~1,1 MB).
- `build_dog.py` — importa el GLB brut, posa el material PBR i hi crea les 6 accions, i exporta el GLB final amb textures incrustades.
- `../creatures/dog_mutant.glb` — GLB final (2,7 MB): 1 malla, 38 ossos, 6 animacions, 3 textures incrustades; `.import` amb `gltf/embedded_image_handling=2` (Basis Universal).

## Animacions

| Acció | Durada | Mode | Contingut |
| --- | --- | --- | --- |
| `Idle` | 3,0 s | bucle | respiració, balanceig, cua, orella i mandíbula |
| `Walk` | 1,0 s | bucle | trot quadrúpede suau (diagonal FL+RR / FR+RL) |
| `Run` | 0,533 s | bucle | trot ràpid i més obert, amb rebot del tronc |
| `Attack` | 0,8 s | un sol cop | ajupida enrere, salt endavant i mossegada |
| `Hit` | 0,433 s | un sol cop | sotragada lateral, cap cot i pota aixecada |
| `Death` | 1,2 s | un sol cop | cambaleig, potes que cedeixen i caiguda de costat |

Totes les accions fan servir les mateixes articulacions quadrúpedes i comencen a `t=0`. El darrer fotograma de `Death` deixa el gos tombat; `MutantDogModel.show_death_pose()` el fixa directament per als cadàvers persistents.

## Construcció

```bash
# 1) Generar textures optimitzades a partir del GLB brut
python prepare_dog_textures.py dog_mutant_raw.glb opt_textures

# 2) Muntar PBR + animacions i exportar el GLB final
blender -b --python build_dog.py

# 3) Importar a Godot i assegurar que el .glb.import tinga gltf/embedded_image_handling=2
godot --headless --path ../../.. --import
```

Si l'importació ha extret imatges soltes a `../creatures/` (perquè el `.import` s'ha creat amb el valor per defecte `1`), cal posar `gltf/embedded_image_handling=2`, esborrar els `.jpg`/`.png` extrets i tornar a importar. El test `test_mutant_dog_animations.gd` comprova el material PBR i les sis animacions.

## Integració a Godot

- `MutantDog` (hereta `Enemy`) crea un `MutantDogModel`, que escala el GLB a 1,55× (~1,55 m de llarg, ~0,94 m d'alçada) i el gira 90° perquè el cap mire cap a -Z (la direcció de `Enemy.look_at`).
- `MutantDog._physics_process()` actualitza la locomoció segons la velocitat real de l'actor: `Run` a partir de 2,4 m/s, `Walk` a partir d'1,0 m/s i `Idle` aturat.
- `_deal_damage_to_player()` reprodueix `Attack` i el rugit `AudioDirector.play_dog_attack()`; `_on_damaged()` reprodueix `Hit` si el cop no és mortal.
- En morir, `_apply_corpse_pose()` (nou ganxo d'`Enemy`) reprodueix `Death` o fixa la pose final si el cadàver es reconstrueix en carregar l'escena (`spawn_as_corpse`). El node ja no es gira 75° com feia el cos procedural: la caiguda és dins l'animació.
