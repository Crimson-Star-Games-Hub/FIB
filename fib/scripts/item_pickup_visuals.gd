extends RefCounted
## Paletes i materials dels pickups d'objectes. Els models són GLB de Blender
## (`item_pickup_assets.gd`); aquest mòdul tria l'asset de cada `item_id`,
## assigna la paleta PBR (colors, metall, rugositat i transparència) als
## materials de rol `MAT_Pickup*` del GLB i els deixa a l'arrel del pickup.
##
## Els materials es guarden a `_mat_cache` perquè tots els pickups del mateix
## tipus comparteixin material i textures.

const ItemPickupAssetsScript := preload("res://scripts/item_pickup_assets.gd")
const MaterialFactoryScript := preload("res://scripts/material_factory.gd")
const SupplyPalettes := preload("res://scripts/item_supply_palettes.gd")

## item_id -> àlies d'asset a `ItemPickupAssets.MODELS`.
const ITEM_ASSETS := {
	&"vi_blanc": &"wine_bottle",
	&"vi_negre": &"wine_bottle",
	&"cervesa": &"beer_bottle",
	&"champagne": &"champagne_bottle",
	&"cognac": &"liquor_bottle",
	&"whiskey": &"liquor_bottle",
	&"whisky": &"liquor_bottle",
	&"vodka": &"liquor_bottle",
	&"caviar": &"caviar_tin",
	&"filets": &"meat_plate",
	&"xocolates": &"chocolate_box",
	&"xocolata": &"chocolate_box",
	&"ampolla_buida": &"empty_bottle",
	&"llauna_rovellada": &"crushed_can",
	&"paper_vell": &"wet_paper",
	&"nota_contracte": &"contract_note",
	&"paper_contrasenya": &"paper_note",
	&"registre_estacion": &"paper_note",
	&"vaines": &"coin_pile",
	&"drap_brut": &"dirty_rag",
	&"pila_esgotada": &"dead_battery",
	&"tassa_trencada": &"broken_cup",
	&"banda_medicinal": &"bandage",
	&"bateria": &"battery",
	&"cargols": &"screws",
	&"cuir": &"leather",
	&"ferralla": &"scrap_mix",
	&"ferro_vell": &"scrap_iron",
	&"formatge": &"cheese",
	&"kit_primers_auxilis": &"first_aid",
	&"kit_reparacio": &"toolbox",
	&"llet": &"milk",
	&"municio_escopeta": &"shells",
	&"municio_plom": &"ammo_box",
	&"nucli_sentinella": &"sentinel_core",
	&"ous": &"eggs",
	&"plastic": &"plastic",
	&"polvora": &"powder",
	&"racio": &"ration",
	&"radio_alt_rang": &"radio",
	&"remei_cassola": &"remedy",
	&"sant_crist_del_raso": &"crucifix",
	&"tiza": &"chalk",
	&"verdures": &"vegetables",
}

static var _mat_cache: Dictionary = {}
static var _palette_cache: Dictionary = {}

const ROLES: Array[String] = [
	"MAT_PickupGlass", "MAT_PickupLiquid", "MAT_PickupLabel", "MAT_PickupFoil",
	"MAT_PickupCork", "MAT_PickupBody", "MAT_PickupAccent", "MAT_PickupDark",
	"MAT_PickupFood", "MAT_PickupPaper", "MAT_PickupInk", "MAT_PickupStain",
	"MAT_PickupSeal", "MAT_PickupGold", "MAT_PickupRust",
]


static func asset_for(item_id: StringName) -> StringName:
	return ITEM_ASSETS.get(item_id, &"generic_parcel")


## Crea el node visual del pickup i l'afegeix a `parent`. Retorna el model o
## null si el GLB no s'ha pogut carregar.
static func build(parent: Node, item_id: StringName) -> Node3D:
	var asset := asset_for(item_id)
	var model := ItemPickupAssetsScript.make(String(asset))
	if model == null:
		push_warning("ItemPickupVisuals: falta el model '%s' per a '%s'" % [asset, item_id])
		return null
	apply_palette(model, palette_for(item_id))
	parent.add_child(model)
	return model


## Aplica els materials de la paleta a totes les superfícies `MAT_Pickup*`.
static func apply_palette(node: Node, palette: Dictionary) -> void:
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for i in range(mi.mesh.get_surface_count()):
				var src := mi.mesh.surface_get_material(i)
				var mat_name := String(src.resource_name) if src != null else ""
				var spec: Array = palette.get(mat_name, [])
				if spec.is_empty():
					continue
				mi.set_surface_override_material(i, _mat_from_spec(spec))
	for child in node.get_children():
		apply_palette(child, palette)


static func _spec(albedo: Color, metallic := 0.0, roughness := 0.5,
		transparent := false, emission := Color(0, 0, 0)) -> Array:
	return [albedo, metallic, roughness, transparent, emission]


static func _mat_from_spec(spec: Array) -> StandardMaterial3D:
	var albedo: Color = spec[0]
	var metallic: float = spec[1]
	var roughness: float = spec[2]
	var transparent: bool = spec[3]
	var emission: Color = spec[4]
	var key := "%s|%.3f|%.3f|%s|%s" % [
		albedo.to_html(), metallic, roughness, transparent, emission.to_html()
	]
	var cached: StandardMaterial3D = _mat_cache.get(key)
	if cached != null:
		return cached
	var seed := int(albedo.r * 101.0) + int(albedo.g * 59.0) + int(albedo.b * 31.0)
	var m := MaterialFactoryScript.make_material(albedo, roughness, metallic, 0.4, 3.0, seed)
	if transparent:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.refraction_enabled = true
		m.refraction_scale = 0.08
	if emission != Color(0, 0, 0):
		m.emission_enabled = true
		m.emission = emission
		m.emission_energy_multiplier = 1.0
	_mat_cache[key] = m
	return m


static func default_palette() -> Dictionary:
	return {
		"MAT_PickupGlass": _spec(Color(0.35, 0.45, 0.35, 0.7), 0.0, 0.12, true),
		"MAT_PickupLiquid": _spec(Color(0.50, 0.30, 0.10), 0.0, 0.20),
		"MAT_PickupLabel": _spec(Color(0.82, 0.78, 0.64), 0.0, 0.90),
		"MAT_PickupFoil": _spec(Color(0.68, 0.52, 0.20), 0.85, 0.30),
		"MAT_PickupCork": _spec(Color(0.38, 0.25, 0.14), 0.0, 0.86),
		"MAT_PickupBody": _spec(Color(0.45, 0.38, 0.28), 0.0, 0.55),
		"MAT_PickupAccent": _spec(Color(0.72, 0.56, 0.22), 0.40, 0.40),
		"MAT_PickupDark": _spec(Color(0.10, 0.08, 0.06), 0.0, 0.82),
		"MAT_PickupFood": _spec(Color(0.38, 0.18, 0.10), 0.0, 0.68),
		"MAT_PickupPaper": _spec(Color(0.70, 0.64, 0.48), 0.0, 0.94),
		"MAT_PickupInk": _spec(Color(0.12, 0.10, 0.09), 0.0, 0.95),
		"MAT_PickupStain": _spec(Color(0.26, 0.18, 0.10), 0.0, 0.90),
		"MAT_PickupSeal": _spec(Color(0.42, 0.07, 0.05), 0.0, 0.52),
		"MAT_PickupGold": _spec(Color(0.82, 0.64, 0.22), 0.85, 0.28),
		"MAT_PickupRust": _spec(Color(0.42, 0.24, 0.11), 0.30, 0.82),
	}


## Paleta completa per a un objecte (rols per defecte + els seus colors).
static func palette_for(item_id: StringName) -> Dictionary:
	if _palette_cache.has(item_id):
		return _palette_cache[item_id]
	var p := default_palette()
	match String(item_id):
		"vi_blanc":
			p["MAT_PickupGlass"] = _spec(Color(0.85, 0.92, 0.75, 0.55), 0.0, 0.08, true)
			p["MAT_PickupLabel"] = _spec(Color(0.95, 0.95, 0.88), 0.0, 0.90)
			p["MAT_PickupAccent"] = _spec(Color(0.55, 0.36, 0.14), 0.45, 0.46)
			p["MAT_PickupFoil"] = _spec(Color(0.45, 0.38, 0.20), 0.85, 0.25)
			p["MAT_PickupCork"] = _spec(Color(0.35, 0.22, 0.12), 0.0, 0.85)
		"vi_negre":
			p["MAT_PickupGlass"] = _spec(Color(0.18, 0.05, 0.08, 0.85), 0.0, 0.08, true)
			p["MAT_PickupLabel"] = _spec(Color(0.95, 0.92, 0.85), 0.0, 0.90)
			p["MAT_PickupAccent"] = _spec(Color(0.36, 0.10, 0.10), 0.40, 0.48)
			p["MAT_PickupFoil"] = _spec(Color(0.45, 0.38, 0.20), 0.85, 0.25)
			p["MAT_PickupCork"] = _spec(Color(0.35, 0.22, 0.12), 0.0, 0.85)
		"cervesa":
			p["MAT_PickupGlass"] = _spec(Color(0.18, 0.28, 0.12, 0.80), 0.0, 0.10, true)
			p["MAT_PickupLabel"] = _spec(Color(0.92, 0.85, 0.55), 0.0, 0.90)
			p["MAT_PickupAccent"] = _spec(Color(0.50, 0.14, 0.08), 0.0, 0.65)
			p["MAT_PickupFoil"] = _spec(Color(0.70, 0.68, 0.62), 0.90, 0.20)
		"champagne":
			p["MAT_PickupGlass"] = _spec(Color(0.12, 0.30, 0.15, 0.80), 0.0, 0.10, true)
			p["MAT_PickupLabel"] = _spec(Color(0.95, 0.93, 0.88), 0.0, 0.90)
			p["MAT_PickupAccent"] = _spec(Color(0.90, 0.76, 0.38), 0.85, 0.25)
			p["MAT_PickupFoil"] = _spec(Color(0.83, 0.65, 0.25), 0.90, 0.20)
			p["MAT_PickupCork"] = _spec(Color(0.40, 0.28, 0.15), 0.0, 0.90)
		"cognac":
			p["MAT_PickupGlass"] = _spec(Color(0.88, 0.92, 0.95, 0.45), 0.0, 0.05, true)
			p["MAT_PickupLiquid"] = _spec(Color(0.55, 0.30, 0.10, 0.90), 0.0, 0.15, false)
			p["MAT_PickupLabel"] = _spec(Color(0.85, 0.78, 0.60), 0.0, 0.90)
			p["MAT_PickupAccent"] = _spec(Color(0.62, 0.42, 0.22), 0.25, 0.42)
			p["MAT_PickupFoil"] = _spec(Color(0.15, 0.12, 0.10), 0.60, 0.30)
		"whiskey", "whisky":
			p["MAT_PickupGlass"] = _spec(Color(0.88, 0.92, 0.95, 0.45), 0.0, 0.05, true)
			p["MAT_PickupLiquid"] = _spec(Color(0.62, 0.34, 0.08, 0.90), 0.0, 0.15, false)
			p["MAT_PickupLabel"] = _spec(Color(0.80, 0.72, 0.55), 0.0, 0.90)
			p["MAT_PickupAccent"] = _spec(Color(0.50, 0.30, 0.12), 0.20, 0.45)
			p["MAT_PickupFoil"] = _spec(Color(0.15, 0.12, 0.10), 0.60, 0.30)
		"vodka":
			p["MAT_PickupGlass"] = _spec(Color(0.88, 0.92, 0.95, 0.45), 0.0, 0.05, true)
			p["MAT_PickupLiquid"] = _spec(Color(0.95, 0.97, 1.0, 0.35), 0.0, 0.15, true)
			p["MAT_PickupLabel"] = _spec(Color(0.92, 0.92, 0.95), 0.0, 0.90)
			p["MAT_PickupAccent"] = _spec(Color(0.65, 0.72, 0.85), 0.30, 0.38)
			p["MAT_PickupFoil"] = _spec(Color(0.15, 0.12, 0.10), 0.60, 0.30)
		"caviar":
			p["MAT_PickupBody"] = _spec(Color(0.08, 0.10, 0.18), 0.30, 0.35)
			p["MAT_PickupAccent"] = _spec(Color(0.83, 0.65, 0.25), 0.90, 0.20)
			p["MAT_PickupFood"] = _spec(Color(0.05, 0.08, 0.05), 0.0, 0.60)
		"filets":
			p["MAT_PickupBody"] = _spec(Color(0.92, 0.90, 0.85), 0.0, 0.25)
			p["MAT_PickupFood"] = _spec(Color(0.45, 0.18, 0.12), 0.0, 0.75)
			p["MAT_PickupAccent"] = _spec(Color(0.25, 0.45, 0.18), 0.0, 0.80)
			p["MAT_PickupDark"] = _spec(Color(0.16, 0.08, 0.05), 0.0, 0.80)
		"xocolates", "xocolata":
			p["MAT_PickupBody"] = _spec(Color(0.22, 0.12, 0.08), 0.0, 0.70)
			p["MAT_PickupAccent"] = _spec(Color(0.30, 0.16, 0.10), 0.0, 0.60)
			p["MAT_PickupFoil"] = _spec(Color(0.83, 0.65, 0.25), 0.80, 0.25)
			p["MAT_PickupFood"] = _spec(Color(0.18, 0.10, 0.06), 0.0, 0.60)
		"ampolla_buida":
			p["MAT_PickupGlass"] = _spec(Color(0.24, 0.35, 0.20, 0.65), 0.0, 0.18, true)
			p["MAT_PickupLabel"] = _spec(Color(0.52, 0.48, 0.36), 0.0, 0.95)
			p["MAT_PickupAccent"] = _spec(Color(0.45, 0.40, 0.30), 0.0, 0.90)
			p["MAT_PickupRust"] = _spec(Color(0.30, 0.20, 0.12), 0.10, 0.90)
		"llauna_rovellada":
			p["MAT_PickupBody"] = _spec(Color(0.44, 0.25, 0.13), 0.55, 0.78)
			p["MAT_PickupAccent"] = _spec(Color(0.60, 0.52, 0.34), 0.35, 0.72)
			p["MAT_PickupRust"] = _spec(Color(0.52, 0.20, 0.08), 0.20, 0.90)
		"paper_vell":
			p["MAT_PickupPaper"] = _spec(Color(0.46, 0.43, 0.36), 0.0, 0.95)
			p["MAT_PickupInk"] = _spec(Color(0.22, 0.21, 0.19), 0.0, 0.95)
			p["MAT_PickupAccent"] = _spec(Color(0.55, 0.48, 0.36), 0.0, 0.95)
			p["MAT_PickupStain"] = _spec(Color(0.27, 0.18, 0.09, 0.50), 0.0, 0.90, true)
		"nota_contracte":
			p["MAT_PickupPaper"] = _spec(Color(0.74, 0.67, 0.50), 0.0, 0.94)
			p["MAT_PickupAccent"] = _spec(Color(0.53, 0.45, 0.33), 0.0, 0.96)
			p["MAT_PickupInk"] = _spec(Color(0.12, 0.10, 0.085), 0.0, 0.95)
			p["MAT_PickupStain"] = _spec(Color(0.27, 0.18, 0.09, 0.42), 0.0, 0.90, true)
			p["MAT_PickupSeal"] = _spec(Color(0.42, 0.07, 0.05), 0.0, 0.52)
		"paper_contrasenya":
			p["MAT_PickupPaper"] = _spec(Color(0.86, 0.83, 0.75), 0.0, 0.93)
			p["MAT_PickupInk"] = _spec(Color(0.10, 0.10, 0.12), 0.0, 0.95)
			p["MAT_PickupSeal"] = _spec(Color(0.55, 0.08, 0.06), 0.0, 0.55)
		"vaines":
			p["MAT_PickupGold"] = _spec(Color(0.80, 0.62, 0.22), 0.85, 0.30)
			p["MAT_PickupAccent"] = _spec(Color(0.52, 0.38, 0.12), 0.80, 0.45)
		"drap_brut":
			p["MAT_PickupBody"] = _spec(Color(0.24, 0.22, 0.18), 0.0, 0.98)
			p["MAT_PickupStain"] = _spec(Color(0.12, 0.10, 0.08), 0.0, 0.95)
		"pila_esgotada":
			p["MAT_PickupBody"] = _spec(Color(0.18, 0.19, 0.18), 0.65, 0.45)
			p["MAT_PickupLabel"] = _spec(Color(0.46, 0.36, 0.16), 0.0, 0.60)
			p["MAT_PickupAccent"] = _spec(Color(0.75, 0.58, 0.16), 0.20, 0.50)
			p["MAT_PickupFoil"] = _spec(Color(0.55, 0.50, 0.38), 0.80, 0.32)
			p["MAT_PickupRust"] = _spec(Color(0.40, 0.20, 0.09), 0.30, 0.85)
		"tassa_trencada":
			p["MAT_PickupBody"] = _spec(Color(0.66, 0.60, 0.50), 0.0, 0.72)
			p["MAT_PickupAccent"] = _spec(Color(0.34, 0.30, 0.25), 0.0, 0.85)
	p.merge(SupplyPalettes.palette_for(item_id), true)
	_palette_cache[item_id] = p
	return p
