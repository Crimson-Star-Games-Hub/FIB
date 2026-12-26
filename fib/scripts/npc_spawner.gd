extends Node3D
## Fa aparèixer els NPC de la mansió, repartits per les sales de la festa,
## cada un amb la seva ruta de patrulla (volta per la seva sala).
##
## Categories:
##   - Convidats VIP (Burgesia / Executius): vip_magnat, vip_directora
##   - Guàrdies Privats (Seguretat): guarda_vip (porta), guarda_despatx (planta 1)
##   - Personal de Servei: cambrer (banquet), cuiner (cuina)
##   - Primers Infectats (pre-mutació): mutant (vestíbul)
## Més els NPC de mostra originals (Mercader, Guarda, Viatger) i l'hostaler
## nou (personatge modular realista de MakeHuman/MPFB2 amb roba de `ClothingLibrary`).
##
## Les rutes són bucles tancats (o anada-tornada amb 2 punts) per passadissos
## lliures de mobles i columnes: carrers laterals del banquet, perímetre de
## la pista de ball, volta sud del monument, fogons de la cuina (amb una passa
## pel banquet) i despatx.
## Els guàrdies fan voltes curtes amb pauses llargues (vigilància); el servei
## camina ràpid; el mutant arrossega els peus lentament.

## Els guàrdies privats no dormen: es queden vigilant la mansió de nit.
const NON_SLEEPERS: Array[String] = [
	"Guàrdia de Seguretat", "Guàrdia del Despatx", "Guarda",
]

# [nom, dialogue_id, pos_inicial, ruta, velocitat, espera]
const NPCS: Array = [
	# President (VIP) tancat al despatx de la planta primera.
	["President", "vip_magnat", Vector3(-20, 7, -28),
		[Vector3(-20, 7, -28)], 0.0, 999.0],
	# ...i la directora volta la pista de ball del saló.
	["Directora Cendra", "vip_directora", Vector3(20, 0, 1),
		[Vector3(20, 0, 1), Vector3(28, 0, 1), Vector3(28, 0, 17), Vector3(20, 0, 17)], 1.2, 1.5],
	# Guàrdies: volta de vigilància al sud del monument...
	["Guàrdia de Seguretat", "guarda_vip", Vector3(-9, 0, 16.5),
		[Vector3(-9, 0, 16.5), Vector3(9, 0, 16.5), Vector3(9, 0, 18.5), Vector3(-9, 0, 18.5)], 1.0, 3.0],
	# Guarda just a fora de la porta de l'habitació VIP (planta primera).
	["Guàrdia del Despatx", "guarda_despatx", Vector3(0, 7, -21),
		[Vector3(0, 7, -21), Vector3(-2, 7, -21)], 0.6, 4.0],
	# Servei: el cambrer amunt i avall pel carrer oest del banquet...
	["Cambrer", "cambrer", Vector3(-27, 0, 2),
		[Vector3(-27, 0, 2), Vector3(-27, 0, 20)], 1.8, 0.8],
	# ...i la cuinera volta entre els fogons de la cuina i treu el nas al
	# banquet per la porta de servei (així pot xerrar amb el cambrer).
	["Cuinera", "cuiner", Vector3(-30, 0, -23),
		[Vector3(-30, 0, -23), Vector3(-5, 0, -23), Vector3(-5, 0, -17),
			Vector3(-25.5, 0, -17), Vector3(-25.5, 0, -3), Vector3(-25.5, 0, -17),
			Vector3(-5, 0, -17), Vector3(-5, 0, -23)], 1.7, 1.0],
	# Primer infectat: arrossega els peus pel carrer est del vestíbul.
	["Convidat Nerviós", "mutant", Vector3(8, 0, 1),
		[Vector3(8, 0, 1), Vector3(8, 0, 18)], 0.7, 2.5],
	# Mostra: la mercadera creua el fons sud del banquet...
	["Mercadera", "mercader", Vector3(-27, 0, 25.5),
		[Vector3(-27, 0, 25.5), Vector3(-16, 0, 25.5)], 1.3, 1.5],
	# ...el guarda vigila el rebedor d'entrada...
	["Guarda", "guarda", Vector3(-5, 0, 24),
		[Vector3(-5, 0, 24), Vector3(5, 0, 24)], 1.0, 2.5],
	# ...i la viatgera passeja pel carrer est del saló de ball.
	["Viatgera", "viatger", Vector3(32, 0, 0),
		[Vector3(32, 0, 0), Vector3(32, 0, 18)], 1.4, 1.2],
	# Taverner (hostaler) de Greyhollow: patrulla pel saló de ball.
	["Taverner", "innkeeper", Vector3(26, 0, 4),
		[Vector3(26, 0, 4), Vector3(26, 0, 16)], 1.2, 1.5],
]


func _ready() -> void:
	for cfg in NPCS:
		var npc := NPC.new()
		npc.display_name = cfg[0]
		npc.dialogue_id = StringName(cfg[1])
		npc.position = cfg[2]
		# Les rutes són constants compartides: en copiem una per NPC perquè
		# puguin modificar-se (p. ex. en morir o en concentrar-se al voltant d'un cos).
		var route: Array = cfg[3]
		npc.patrol_route = route.duplicate()
		npc.patrol_speed = cfg[4]
		npc.patrol_wait = cfg[5]
		# De nit els convidats i el servei tornen a la seva habitació (el punt
		# on apareixen); els guàrdies es queden de servei.
		npc.sleeps_at_night = not NON_SLEEPERS.has(npc.display_name)
		npc.home_position = cfg[2]
		add_child(npc)
