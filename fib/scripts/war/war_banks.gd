class_name WarBanks
extends RefCounted
## Qui guarda cada riba de Zaragoza entre batalla i batalla, per a `WarOccupation`. Només taules.

## Riba nord, amb la Horda: [x, z] dels que miren al riu i dels que vigilen el campament.
const NORTH_BANK: Array = [[43.4, -54.6], [48.8, -54.8], [40.6, -57.6], [51.8, -57.4], [26.0, -55.0], [4.0, -55.4], [-6.0, -58.4],
	[-38.0, -55.0], [-44.0, -58.0], [-50.0, -56.0]]
const NORTH_CAMP: Array = [[43.0, -106.0], [44.6, -114.6], [23.6, -109.6], [-4.0, -117.6], [-30.0, -115.0], [-44.6, -99.0]]
## Metralladora de la Horda al cap del pont, quan vas amb la Confederació, i la segona torre de tiradors.
const NORTH_GUN := Vector3(46.0, 5.0, -50.6)
const NORTH_TOWER_WEST := Vector3(-13.0, 5.0, -56.0)
## Terra de ningú: del primer parapet de l'altra banda cap enllà, i la riba de cadascú.
const NORTH_FIELD := Vector2(-150.0, -10.0)
const NORTH_GROUND := Vector2(-150.0, -51.5)
const SOUTH_FIELD := Vector2(-45.0, 106.0)
const SOUTH_GROUND := Vector2(-1.0, 106.0)


## Més al nord d'aquí, ja és campament.
const CAMP_Z := -90.0


static func north_bank() -> Array:
	var out: Array = []
	for i in NORTH_BANK.size():
		var at := Vector3(NORTH_BANK[i][0], 5.1, NORTH_BANK[i][1])
		var side := PresaForces.POST_BRIDGE if at.x > 0.0 else PresaForces.POST_GATES
		out.append({"kind": &"matador" if i % 5 == 4 else &"horda", "at": at, "yaw": PI,
			"from": PresaGround.from_camp(side, i) + [(PresaGround.MARCH_IN[side] as Array)[1 if side == PresaForces.POST_BRIDGE else 0]]})
	return out


## Abans que hi hagi tendes arriben pel camí.
static func north_bank_early() -> Array:
	var out := north_bank()
	for row: Dictionary in out:
		row["from"] = RibaNord.way_in(row["at"])
	return out


static func north_camp() -> Array:
	var out: Array = []
	for i in NORTH_CAMP.size():
		var at := Vector3(NORTH_CAMP[i][0], 5.1, NORTH_CAMP[i][1])
		out.append({"kind": &"matador" if i == 0 else &"horda", "at": at, "yaw": PI,
			"from": [PresaGround.from_camp(PresaForces.POST_BRIDGE if at.x > 0.0 else PresaForces.POST_GATES, i + 2)[0]]})
	return out


static func north_sources(early: bool) -> Array:
	if early:
		return [RibaNord.ROAD, RibaNord.BREACH]
	var out: Array = []
	for i in 4:
		for post in [PresaForces.POST_BRIDGE, PresaForces.POST_GATES]:
			out.append(PresaGround.from_camp(post, i))
	return out


## Els mateixos que defensaran cada lloc a la batalla, i al mateix lloc.
static func south_bank(flags: Dictionary, post: StringName) -> Array:
	var squad: Array = PresaForces.garrison(flags)[post]
	var out: Array = []
	for i in squad.size():
		out.append({"kind": squad[i], "at": PresaGround.stand(post, i), "yaw": 0.0, "from": PresaGround.from_city(post)})
	return out


static func south_sources() -> Array:
	return PresaForces.POSTS.map(func(post: StringName) -> Array: return PresaGround.from_city(post))
