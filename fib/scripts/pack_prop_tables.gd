class_name PackPropTables
extends RefCounted
## Taules de col·locació dels packs antics (PSX/retro).
##
## Fase E: totes les zones del joc ja fan servir els kits hero fets a Blender
## (`MansionAssets`, `BrutalistAssets`, `RasoAssets`, `HeroExtraAssets`, etc.),
## així que no queda cap entrada de pack antic. Es conserva la interfície
## `for_zone()` (sempre buida) i la constant `SURV` per compatibilitat amb
## `PackPropDresser`, que ja no instal·la cap escena.

const SURV := "res://assets/Survival_Full_Pack/Survival_Pack.glb"


static func for_zone(_zone: StringName) -> Array:
	return []
