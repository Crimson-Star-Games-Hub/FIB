extends SceneTree
## Dibuixa les icones de l'inventari a partir del model 3D de cada objecte.
## Cal fer-ho cada vegada que s'afegeix o es canvia un model:
##   godot --path . --script res://tools/render_item_icons.gd [-- id id ...]
## (sense `--headless`: necessita la targeta gràfica) i després importar.
## Les armes de `WeaponCatalog` ja tenen la seva (`build_weapon_icons.py`).

## Es dibuixa al doble i es retalla a la silueta: totes omplen igual el quadre.
const SIZE := 256
const RENDER_SIZE := 768
const BORDER := 0.04
## Les armes es dibuixen en diagonal, com les del catàleg.
const WEAPON_ROLL := -0.6
## Les mires, de tres quarts: es veu el tub i l'objectiu.
const OPTIC_YAW := 0.9


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var catalog: GDScript = load("res://scripts/weapon_catalog.gd")
	var db: GDScript = load("res://scripts/item_db.gd")
	var models: GDScript = load("res://scripts/item_model.gd")
	var preview: SubViewportContainer = load("res://scripts/item_preview.gd").new()
	preview.size = Vector2(RENDER_SIZE, RENDER_SIZE)
	root.add_child(preview)
	preview.set_process(false)
	var only := OS.get_cmdline_user_args()
	var done := 0
	for def in db.all():
		if catalog.has(def.id) or (not only.is_empty() and not only.has(String(def.id))):
			continue
		if not preview.show_item(def):
			printerr("Sense model: ", def.id)
			continue
		if def.is_weapon():
			preview.viewport().get_camera_3d().rotate_object_local(Vector3.BACK, WEAPON_ROLL)
		await _save(preview, models.icon_path(def.id))
		done += 1
	# Les mires del banc no són objectes de l'inventari, però també tenen icona.
	var optics: GDScript = load("res://scripts/weapon_optics.gd")
	for id in optics.OPTICS:
		if String(optics.OPTICS[id]["piece"]).is_empty() or (not only.is_empty() and not only.has(String(id))):
			continue
		var holder := Node3D.new()
		holder.add_child(optics.make(id))
		preview.show_model(id, holder, OPTIC_YAW)
		await _save(preview, models.icon_path(id))
		done += 1
	print("ICONES: ", done)
	quit()


func _save(preview: SubViewportContainer, path: String) -> void:
	for i in 4:
		await process_frame
	var image: Image = preview.viewport().get_texture().get_image()
	_trim(image).save_png(ProjectSettings.globalize_path(path))


## Retalla a la silueta, la centra en un quadrat i la porta a la mida final.
func _trim(image: Image) -> Image:
	image.convert(Image.FORMAT_RGBA8)
	var used := image.get_used_rect()
	var side := ceili(maxi(used.size.x, used.size.y) * (1.0 + BORDER * 2.0))
	var out := Image.create_empty(side, side, false, Image.FORMAT_RGBA8)
	out.blit_rect(image, used, (Vector2i(side, side) - used.size) / 2)
	out.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
	return out
