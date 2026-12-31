extends SceneTree
## Genera `assets/ui/fib_theme.tres`, el tema global de la interfície.
##
## Ús: godot --headless --path . --script res://tools/build_ui_theme.gd


func _initialize() -> void:
	_build.call_deferred()


func _build() -> void:
	# `UiTheme` fa servir autoloads: es carrega quan ja existeixen.
	var maker: GDScript = load("res://scripts/ui_theme.gd")
	var path: String = maker.PATH
	var error := ResourceSaver.save(maker.build(), path)
	print("Tema desat a %s" % path if error == OK else "ERROR en desar el tema: %d" % error)
	quit(0 if error == OK else 1)
