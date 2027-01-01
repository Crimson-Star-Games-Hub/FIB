extends RefCounted
## Tria el model de cada objecte solt (`item_id`) i li posa els materials PBR.
## Els models són GLB de Blender (`item_pickup_assets.gd`) i porten els mateixos
## noms de material `MAT_*` que els mobles i l'equipament, de manera que el
## vidre, el paper o el llautó d'un objecte són els de la resta del joc.

const ItemPickupAssetsScript := preload("res://scripts/item_pickup_assets.gd")
const BrutalistAssetsScript := preload("res://scripts/brutalist_assets.gd")

## Objectes sense model propi.
const FALLBACK_ASSET := &"generic_parcel"
## Qualsevol peça de `ClothingLibrary` deixada a terra.
const CLOTHING_ASSET := &"folded_clothes"
## Equipament més alt que això (m): no s'aguanta dret a terra i s'hi estira.
const MAX_STANDING_HEIGHT := 0.36

## item_id -> àlies d'asset a `ItemPickupAssets.MODELS`.
const ITEM_ASSETS := {
	# Begudes
	&"vi_blanc": &"white_wine",
	&"vi_negre": &"wine_bottle",
	&"cervesa": &"beer_bottle",
	&"champagne": &"champagne_bottle",
	&"cognac": &"cognac_bottle",
	&"whiskey": &"whisky_bottle",
	&"whisky": &"whisky_bottle",
	&"vodka": &"vodka_bottle",
	&"llet": &"milk_can",
	# Menjar
	&"caviar": &"caviar_tin",
	&"filets": &"meat_plate",
	&"xocolates": &"chocolate_box",
	&"xocolata": &"chocolate_box",
	&"ous": &"eggs",
	&"formatge": &"cheese",
	&"verdures": &"vegetables",
	&"racio": &"ration",
	# Medicina i substàncies
	&"kit_primers_auxilis": &"first_aid_kit",
	&"banda_medicinal": &"bandage",
	&"remei_cassola": &"home_remedy",
	&"tiza": &"tiza_dose",
	# Munició i energia
	&"municio_plom": &"bullets",
	&"municio_escopeta": &"shells",
	&"bateria": &"car_battery",
	&"combustible": &"fuel_can",
	&"corretja_motor": &"engine_belt",
	&"polvora": &"gunpowder",
	# Materials i brossa
	&"ferro_vell": &"scrap_iron",
	&"ferralla": &"scrap_metal",
	&"cargols": &"screws",
	&"kit_reparacio": &"repair_kit",
	&"plastic": &"plastic_waste",
	&"cuir": &"leather_roll",
	&"ampolla_buida": &"empty_bottle",
	&"llauna_rovellada": &"crushed_can",
	&"paper_vell": &"wet_paper",
	&"drap_brut": &"dirty_rag",
	&"pila_esgotada": &"dead_battery",
	&"tassa_trencada": &"broken_cup",
	# Papers, diners i objectes de missió
	&"nota_contracte": &"contract_note",
	&"paper_contrasenya": &"password_note",
	&"registre_estacion": &"paper_note",
	&"itinerari_alcalde": &"paper_note",
	&"full_quadern_bord": &"wet_paper",
	&"vaines": &"coin_pile",
	&"radio_alt_rang": &"field_radio",
	&"nucli_sentinella": &"sentinel_core",
	# Provisional: model propi per a la clau orbital pendent del kit de pickups.
	&"clau_orbital": &"sentinel_core",
	&"sant_crist_del_raso": &"crucifix",
	&"ganzua": &"lock_picks",
	&"clau_motel_3": &"motel_key_3",
	&"clau_motel_6": &"motel_key_6",
}


static func asset_for(item_id: StringName) -> StringName:
	if ITEM_ASSETS.has(item_id):
		return ITEM_ASSETS[item_id]
	return CLOTHING_ASSET if ClothingLibrary.is_clothing(item_id) else FALLBACK_ASSET


## Crea el node visual del pickup i l'afegeix a `parent`. Retorna el model o
## null si el GLB no s'ha pogut carregar.
static func build(parent: Node, item_id: StringName) -> Node3D:
	if GearLibrary.is_gear(item_id):
		return _lay_gear(parent, item_id)
	var asset := asset_for(item_id)
	var model := ItemPickupAssetsScript.make(String(asset))
	if model == null:
		push_warning("ItemPickupVisuals: falta el model '%s' per a '%s'" % [asset, item_id])
		return null
	BrutalistAssetsScript.apply_brutalist_materials(model)
	parent.add_child(model)
	return model


## Equipament deixat a terra: el mateix model que es porta posat, centrat i
## arran de terra. Les armadures i la bufanda s'estiren, que dretes semblarien
## penjades d'un maniquí.
static func _lay_gear(parent: Node, item_id: StringName) -> Node3D:
	var gear := CharacterGear.instance_for(item_id, CharacterStyleLibrary.GENDER_MALE)
	if gear == null:
		push_warning("ItemPickupVisuals: falta el model de l'equipament '%s'" % item_id)
		return null
	var root := Node3D.new()
	root.add_child(gear)
	if ItemModel.bounds(root).size.y > MAX_STANDING_HEIGHT:
		gear.rotation.x = -PI * 0.5
	var box := ItemModel.bounds(root)
	gear.position = -Vector3(box.get_center().x, box.position.y, box.get_center().z)
	parent.add_child(root)
	return root
