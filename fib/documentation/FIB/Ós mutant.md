---
tags: [assets, enemics, animals, animacions, viatges]
---

# Ós mutant

L'ós bru mutat de la carretera (escena `os`, vegeu [[Escriure esdeveniments de viatge]]). Es menja una vaca enmig del pas, d'esquena al món.

## Com viu i com lluita

- **És cec de l'ull esquerre.** Per aquella banda només hi veu a 5 m; per l'altra, a 17. Mentre no et troba es pot passar ajupit, i no cal matar-lo.
- **Tot el que fa s'anuncia:**
  - **Rugit** (2,5 s): quan et troba s'alça dret. És el temps que tens per triar.
  - **Càrrega:** de 6 a 20 m, en línia recta i gairebé sense poder girar. Si no et toca, passa de llarg i li costa 1,7 s refer-se: és el moment de tornar-s'hi.
  - **Urpada:** de prop, alça la pota mig segon abans de colpejar.
- **Vida 290, 25 de mal per urpada, 130 d'experiència.** La pell gruixuda li dona 14 de resistència a Plom, 12 a Violència i 6 a Rovell. Només un cop fort el fa encongir.

Els valors són constants a dalt de `scripts/mutant_bear.gd` (vida, vista, resistències) i de `scripts/bear_fight.gd` (temps i distàncies). `bear_fight.gd` decideix sense tocar la física, i per això es pot provar sol.

## Model

- **GLB:** `assets/models/creatures/bear_mutant.glb`, uns 33.000 triangles, 21 ossos i vuit moviments (`Idle`, `Walk`, `Run`, `Eat`, `Roar`, `Attack`, `Hit`, `Death`). Fet amb Blender sense assets externs, amb els ajudants de la vaca.
- **Pelatge:** `shaders/creature_fur.gdshader` dibuixa dotze còpies inflades de la malla que només conserven els brins. S'apaguen a més de 26 m. Serveix per a qualsevol altra criatura.
- **Mutacions:** l'espatlla dreta inflada, espines d'os al llom, clapes de pell nua i un ull cec.
- **Com es torna a generar:** `assets/models/bear_source/README.md`.

## Proves

`tests/test_mutant_bear.gd` (model, costat cec i decisions) i `tests/test_carretera.gd` (l'escena).
