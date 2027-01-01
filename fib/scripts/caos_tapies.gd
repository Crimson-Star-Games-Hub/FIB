extends "res://scripts/caos_pas.gd"
## Tàpies que tanquen els forats per on es podria sortir d'un districte de Ciudad Caos.
##
## El límit de cada districte són les façanes: la caixa invisible (`_build_bounds`) queda més enllà i no s'hi
## arriba mai. Només cal tapar els llocs on no hi ha cap casa: els molls, un carreró i la sortida de la
## carretera. Ho comprova `test_caos_perimetre.gd`.
##
## Fila: [from, to, alçada]. La cara apedaçada mira a la dreta de qui va de `from` a `to`.

const FILES := {
	"caos_arrabal": [
		# Ales del control: qui passa el pòrtic no pot fer la volta a la sortida.
		[Vector2(-6.35, 47.6), Vector2(-6.35, 43.5), 2.7],
		[Vector2(6.35, 43.5), Vector2(6.35, 47.6), 2.7],
	],
	"caos_casco": [
		[Vector2(-44.4, 50.0), Vector2(-44.4, 41.3), 3.4],
		[Vector2(-44.4, 92.6), Vector2(-44.4, 78.0), 3.4],
		[Vector2(44.4, 41.3), Vector2(44.4, 50.0), 3.4],
		[Vector2(44.4, 78.0), Vector2(44.4, 92.6), 3.4],
	],
	"caos_ensanche": [
		[Vector2(13.9, -28.3), Vector2(15.3, -28.3), 3.6],
	],
	"caos_estacion": [
		[Vector2(-43.95, 30.75), Vector2(-47.4, 30.75), 2.9],
		[Vector2(47.4, 30.75), Vector2(43.95, 30.75), 2.9],
	],
}


static func build(world: Node3D, builder, id: String) -> void:
	for i in (FILES.get(id, []) as Array).size():
		var work := new()
		work._b = builder
		work._tapia(world, i, FILES[id][i])


func _tapia(world: Node3D, index: int, row: Array) -> void:
	var a: Vector2 = row[0]
	var b: Vector2 = row[1]
	var tall: float = row[2]
	var along := Vector3(b.x - a.x, 0.0, b.y - a.y)
	var half := along.length() * 0.5
	along = along.normalized()
	_node = Node3D.new()
	_node.name = "Tapia%d" % index
	_node.transform = Transform3D(Basis(along, Vector3.UP, along.cross(Vector3.UP)), Vector3(a.x + b.x, 0.0, a.y + b.y) * 0.5)
	world.add_child(_node)
	_solid = StaticBody3D.new()
	_solid.name = "ColisioTapiaLimit"
	_node.add_child(_solid)
	_box(&"bloc", Transform3D.IDENTITY, Vector3(0.0, tall * 0.5 - 0.15, 0.0), Vector3(half * 2.0, tall + 0.3, THICK), PLASTER)
	_commit()
	var rng := RandomNumberGenerator.new()
	rng.seed = 90 + index
	var mesh = MESH.new(_node, "Planxes", MATERIALS.pieces())
	_sheets(mesh, rng, -half, half, tall, 0.0, Vector2(INF, INF))
	_wire(mesh, -half, half, tall, 0.0)
	mesh.commit()
