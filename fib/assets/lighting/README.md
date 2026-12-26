# Il·luminació avançada — dades de GI (Fase F)

Aquesta carpeta guarda les dades de **VoxelGI** cuites per als interiors
estàtics del joc:

- `voxel_gi/mansion.res`
- `voxel_gi/hospital.res`
- `voxel_gi/esglesia.res`
- `voxel_gi/ajuntament.res`
- `voxel_gi/motel.res`
- `voxel_gi/casa_raso.res`
- `voxel_gi/catacumbes.res`
- `voxel_gi/clavegueram.res`
- `voxel_gi/bunker.res`
- `voxel_gi/fabrica_conserves.res`
- `voxel_gi/fabrica_hierros.res`
- `voxel_gi/fabrica_textiles.res`
- `voxel_gi/caos_caridad.res`
- `voxel_gi/caos_coso.res`
- `voxel_gi/caos_embajada.res`
- `voxel_gi/caos_almacen.res`

## Com es generen

Godot 4.6 no permet coure `VoxelGI` amb el renderitzador dummy (`--headless`):
cal una GPU real i el renderitzador Forward+. Des de l'arrel del projecte:

```powershell
godot --path fib --script res://tools/bake_voxel_gi.gd
```

Per coure només algunes zones:

```powershell
godot --path fib --script res://tools/bake_voxel_gi.gd -- main esglesia
```

L'eina munta cada escena amb els seus builders, espera que `StaticBatcher`
acabi, baixa un `VoxelGI` amb la mateixa caixa i subdivisió que defineix
`AdvancedLighting.GI_CONFIG` (`scripts/advanced_lighting.gd`), activa
`interior`, `use_two_bounces`, `energy = 1.0` i `dynamic_range = 4.0`, i desa
el `VoxelGIData` a `voxel_gi/<zone>.res`.

## Quan cal tornar a coure

Sempre que es canviï l'arquitectura, l'enllumenat fix o els materials d'una
d'aquestes zones, cal tornar a executar l'eina per a aquella zona. Els canvis
només de decoració petita o de llums dinàmiques no ho requereixen. La suite
`tests/test_lighting_phase_f.gd` comprova que tots els `.res` existeixin, si
són `VoxelGIData` vàlids i que les seves dades tinguin els dos rebots actius.

## Per què no es fa servir LightmapGI

Els mons d'aquest projecte es munten en temps d'execució amb builders GDScript
i `StaticBatcher` fusiona les malles al primer fotograma; a més, Godot 4.6 no
exposa cap API d'script per coure `LightmapGI` (el baker només viu a l'editor)
i caldria una escena estàtica amb UV2. Per això la GI dels mons estàtics es
resol amb `VoxelGI` cuit per zona, que dona rebot indirecte i especular local
sense dependre d'UV2 ni de l'editor. El suport per amagar `LightmapGI` segons
el preset ja queda previst a `GameSettings._apply_quality_node()` per si algun
dia s'afegeix una escena pre-cuita amb editor.
