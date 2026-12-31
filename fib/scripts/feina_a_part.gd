class_name FeinaAPart
extends RefCounted
## Càlcul pur en un altre fil mentre el joc continua: `await FeinaAPart.fes(tree, func(): ...)`.
##
## `work` no pot tocar cap node, ni crear ni llegir malles del `RenderingServer`: només dades. El resultat
## es deixa en un `Array` o un `Dictionary` capturat, que no es pot fer servir fins que `fes` torna.


static func fes(tree: SceneTree, work: Callable) -> void:
	var id := WorkerThreadPool.add_task(work)
	while not WorkerThreadPool.is_task_completed(id):
		await tree.process_frame
	WorkerThreadPool.wait_for_task_completion(id)
