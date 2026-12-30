extends "res://scripts/npc_roster_spawner.gd"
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

## De nit els convidats i el servei tornen a la seva habitació (el punt on
## apareixen); els guàrdies privats no dormen i es queden vigilant.
const ROSTER: Array[Dictionary] = [
	# President (VIP) tancat al despatx de la planta primera.
	{
		"display_name": "President", "dialogue_id": &"vip_magnat",
		"position": Vector3(-20, 7, -28), "home_position": Vector3(-20, 7, -28),
	},
	# ...i la directora volta la pista de ball del saló.
	{
		"display_name": "Directora Cendra", "dialogue_id": &"vip_directora",
		"position": Vector3(20, 0, 1), "home_position": Vector3(20, 0, 1),
		"patrol_route": [Vector3(20, 0, 1), Vector3(28, 0, 1), Vector3(28, 0, 17), Vector3(20, 0, 17)],
		"patrol_speed": 1.2, "patrol_wait": 1.5,
	},
	# Guàrdies: volta de vigilància al sud del monument...
	{
		"display_name": "Guàrdia de Seguretat", "dialogue_id": &"guarda_vip",
		"position": Vector3(-9, 0, 16.5), "home_position": Vector3(-9, 0, 16.5),
		"patrol_route": [Vector3(-9, 0, 16.5), Vector3(9, 0, 16.5), Vector3(9, 0, 18.5), Vector3(-9, 0, 18.5)],
		"patrol_speed": 1.0, "patrol_wait": 3.0,
		"sleeps_at_night": false,
	},
	# Guarda just a fora de la porta de l'habitació VIP (planta primera).
	{
		"display_name": "Guàrdia del Despatx", "dialogue_id": &"guarda_despatx",
		"position": Vector3(0, 7, -21), "home_position": Vector3(0, 7, -21),
		"patrol_route": [Vector3(0, 7, -21), Vector3(-2, 7, -21)],
		"patrol_speed": 0.6, "patrol_wait": 4.0,
		"sleeps_at_night": false,
	},
	# Servei: el cambrer amunt i avall pel carrer oest del banquet...
	{
		"display_name": "Cambrer", "dialogue_id": &"cambrer",
		"position": Vector3(-27, 0, 2), "home_position": Vector3(-27, 0, 2),
		"patrol_route": [Vector3(-27, 0, 2), Vector3(-27, 0, 20)],
		"patrol_speed": 1.8, "patrol_wait": 0.8,
	},
	# ...i la cuinera volta entre els fogons de la cuina i treu el nas al
	# banquet per la porta de servei (així pot xerrar amb el cambrer).
	{
		"display_name": "Cuinera", "dialogue_id": &"cuiner",
		"position": Vector3(-30, 0, -23), "home_position": Vector3(-30, 0, -23),
		"patrol_route": [Vector3(-30, 0, -23), Vector3(-5, 0, -23), Vector3(-5, 0, -17),
			Vector3(-25.5, 0, -17), Vector3(-25.5, 0, -3), Vector3(-25.5, 0, -17),
			Vector3(-5, 0, -17), Vector3(-5, 0, -23)],
		"patrol_speed": 1.7, "patrol_wait": 1.0,
	},
	# Primer infectat: arrossega els peus pel carrer est del vestíbul.
	{
		"display_name": "Convidat Nerviós", "dialogue_id": &"mutant",
		"position": Vector3(8, 0, 1), "home_position": Vector3(8, 0, 1),
		"patrol_route": [Vector3(8, 0, 1), Vector3(8, 0, 18)],
		"patrol_speed": 0.7, "patrol_wait": 2.5,
	},
	# Mostra: la mercadera creua el fons sud del banquet...
	{
		"display_name": "Mercadera", "dialogue_id": &"mercader",
		"position": Vector3(-27, 0, 25.5), "home_position": Vector3(-27, 0, 25.5),
		"patrol_route": [Vector3(-27, 0, 25.5), Vector3(-16, 0, 25.5)],
		"patrol_speed": 1.3, "patrol_wait": 1.5,
	},
	# ...el guarda vigila el rebedor d'entrada...
	{
		"display_name": "Guarda", "dialogue_id": &"guarda",
		"position": Vector3(-5, 0, 24), "home_position": Vector3(-5, 0, 24),
		"patrol_route": [Vector3(-5, 0, 24), Vector3(5, 0, 24)],
		"patrol_speed": 1.0, "patrol_wait": 2.5,
		"sleeps_at_night": false,
	},
	# ...i la viatgera passeja pel carrer est del saló de ball.
	{
		"display_name": "Viatgera", "dialogue_id": &"viatger",
		"position": Vector3(32, 0, 0), "home_position": Vector3(32, 0, 0),
		"patrol_route": [Vector3(32, 0, 0), Vector3(32, 0, 18)],
		"patrol_speed": 1.4, "patrol_wait": 1.2,
	},
	# Taverner (hostaler) de Greyhollow: patrulla pel saló de ball.
	{
		"display_name": "Taverner", "dialogue_id": &"innkeeper",
		"position": Vector3(26, 0, 4), "home_position": Vector3(26, 0, 4),
		"patrol_route": [Vector3(26, 0, 4), Vector3(26, 0, 16)],
		"patrol_speed": 1.2, "patrol_wait": 1.5,
	},
]


func roster() -> Array:
	return ROSTER
