class_name FeinaAPart
extends RefCounted
## Feina en un altre fil mentre el joc continua: `await FeinaAPart.fes(tree, func(): ...)`.
##
## `work` no pot tocar cap node, ni crear ni llegir malles del `RenderingServer`: només dades. El resultat
## es deixa en un `Array` o un `Dictionary` capturat, que no es pot fer servir fins que `fes` torna.
##
## Tota tasca de fons del joc s'ha de començar aquí: en sortir, `QuitGuard` crida `acaba_tot()`. Si el
## motor es desmunta amb una tasca en marxa, el joc peta o es queda penjat.

static var _en_marxa: Array[int] = []
## Fitxer que s'està llegint. N'hi ha un com a molt: vegeu `llegeix()`.
static var _llegint := ""
## La pantalla de càrrega llegeix una escena sencera: mentrestant, aquí no es comença res.
static var en_pausa := false


static func fes(tree: SceneTree, work: Callable) -> void:
	var id := comenca(work)
	while not acabada(id):
		await tree.process_frame
	recull(id)


## Llegeix un recurs en un altre fil. Sempre d'un en un, encara que ho demanin de llocs diferents: amb
## uns quants `load_threaded_request()` alhora, Godot 4.6 crea materials des de diversos fils, corromp la
## memòria i el joc peta més tard, en qualsevol altre lloc (o en sortir).
static func llegeix(tree: SceneTree, path: String) -> Resource:
	while _llegint != "" or en_pausa:
		await tree.process_frame
	if ResourceLoader.has_cached(path):
		return load(path)
	if ResourceLoader.load_threaded_request(path) != OK:
		return null
	_llegint = path
	while _llegint == path and ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await tree.process_frame
	if _llegint != path:
		return null
	_llegint = ""
	return ResourceLoader.load_threaded_get(path)


static func comenca(work: Callable, nom := "") -> int:
	var id := WorkerThreadPool.add_task(work, false, nom)
	_en_marxa.append(id)
	return id


## Cert si ja es pot recollir. També ho és si `acaba_tot()` ja l'ha recollida.
static func acabada(id: int) -> bool:
	return not _en_marxa.has(id) or WorkerThreadPool.is_task_completed(id)


static func recull(id: int) -> void:
	if _en_marxa.has(id):
		_en_marxa.erase(id)
		WorkerThreadPool.wait_for_task_completion(id)


## Espera totes les tasques. Les que llegeixen malles depenen del fil principal: `force_sync()` les atén.
static func acaba_tot() -> void:
	for id: int in _en_marxa.duplicate():
		while not WorkerThreadPool.is_task_completed(id):
			RenderingServer.force_sync()
			OS.delay_msec(1)
		recull(id)
	acaba_lectura()


static func acaba_lectura() -> void:
	if _llegint == "":
		return
	while ResourceLoader.load_threaded_get_status(_llegint) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		RenderingServer.force_sync()
		OS.delay_msec(1)
	ResourceLoader.load_threaded_get(_llegint)
	_llegint = ""
