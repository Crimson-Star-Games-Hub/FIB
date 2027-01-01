class_name WeaponModCatalog
extends RefCounted
## Modificacions i desmuntatge de les armes de `WeaponCatalog`.
##
## `Crafting` hi recorre després de les seves pròpies taules, amb el mateix
## format. A més dels camps de `Crafting.WEAPON_MODS`, una modificació pot portar:
##   - `magazine_factor`: multiplica les bales del carregador.
##   - `fire_rate_factor`: multiplica la cadència.
##   - `reload_factor`: multiplica el temps de recàrrega (< 1 = més ràpid).
##   - `slot`: ranura que ocupa. Dues modificacions de la mateixa ranura no poden
##     conviure: la nova substitueix l'altra (les mires: vegeu `WeaponOptics`).

const ORDER: Array[StringName] = [
	&"silenciador", &"carregador_ampliat", &"tub_ampliat", &"mira_punt_vermell",
	&"mira_telescopica", &"mira_variable", &"mira_nocturna", &"mira_termica", &"gallet_sensible", &"culata_lleugera", &"fil_esmolat",
	&"manec_cuir", &"condensador", &"bateria_rapida",
]

const MODS := {
	&"silenciador": {
		"label": "silenciador",
		"description": "Un tub amb deflectors a la boca del canó: qui rep el tret no sap d'on ve.",
		"weapon_ids": [&"glock_17", &"colt_1911", &"uzi", &"mp5", &"m4a1"],
		"crit_chance_bonus": 0.06, "crit_multiplier_bonus": 0.15,
		"value_bonus": 60, "weight_delta": 0.3,
		"materials": {&"ferro_vell": 2, &"cargols": 2, &"drap_brut": 1},
		"skill": Attribute.MECANICA, "skill_required": 30,
	},
	&"carregador_ampliat": {
		"label": "carregador ampliat",
		"description": "Un carregador més llarg soldat a mà, amb la molla reforçada.",
		"weapon_ids": [&"glock_17", &"colt_1911", &"uzi", &"mp5", &"ak47", &"m4a1", &"cetme_c", &"dragunov_svd"],
		"magazine_factor": 1.5,
		"value_bonus": 45, "weight_delta": 0.3,
		"materials": {&"ferralla": 3, &"cargols": 2},
		"skill": Attribute.MECANICA, "skill_required": 20,
	},
	&"tub_ampliat": {
		"label": "tub ampliat",
		"description": "El tub de munició s'allarga fins a la boca del canó.",
		"weapon_ids": [&"remington_870", &"winchester_94"],
		"magazine_factor": 1.5,
		"value_bonus": 40, "weight_delta": 0.3,
		"materials": {&"ferro_vell": 2, &"cargols": 2},
		"skill": Attribute.MECANICA, "skill_required": 20,
	},
	&"mira_punt_vermell": {
		"label": "punt vermell",
		"description": "Un visor obert amb un punt lluminós: s'apunta amb els dos ulls oberts i de pressa.",
		"slot": WeaponOptics.SLOT,
		"weapon_ids": [&"uzi", &"mp5", &"ak47", &"m4a1", &"cetme_c", &"remington_870"],
		"damage_bonus": 1.0, "crit_chance_bonus": 0.05,
		"value_bonus": 70, "weight_delta": 0.2,
		"materials": {&"plastic": 2, &"pila_esgotada": 1, &"cargols": 2},
		"skill": Attribute.MECANICA, "skill_required": 30,
	},
	&"mira_telescopica": {
		"label": "mira telescòpica",
		"description": "Una mira d'augment collada sobre la caixa del mecanisme.",
		"slot": WeaponOptics.SLOT,
		"weapon_ids": [&"cetme_c", &"mauser_m43", &"winchester_94"],
		"damage_bonus": 4.0, "crit_chance_bonus": 0.08,
		"value_bonus": 90, "weight_delta": 0.5,
		"materials": {&"ampolla_buida": 2, &"ferro_vell": 1, &"cargols": 3},
		"skill": Attribute.MECANICA, "skill_required": 40,
	},
	&"mira_variable": {
		"label": "mira variable",
		"description": "Òptica de precisió amb anell de zoom i un telèmetre que diu a quants metres és el blanc.",
		"slot": WeaponOptics.SLOT,
		"weapon_ids": [&"m4a1", &"cetme_c", &"mauser_m43", &"dragunov_svd", &"winchester_94"],
		"damage_bonus": 2.0, "crit_chance_bonus": 0.10,
		"value_bonus": 190, "weight_delta": 0.7,
		"materials": {&"ampolla_buida": 4, &"ferro_vell": 2, &"ferralla": 3, &"cargols": 5},
		"skill": Attribute.MECANICA, "skill_required": 75,
	},
	&"mira_nocturna": {
		"label": "visió nocturna",
		"description": "Intensificador de llum amb un focus infraroig que només es veu per la mira. De dia enlluerna una mica.",
		"slot": WeaponOptics.SLOT,
		"weapon_ids": [&"mp5", &"ak47", &"m4a1", &"cetme_c", &"mauser_m43", &"dragunov_svd"],
		"crit_chance_bonus": 0.06,
		"value_bonus": 230, "weight_delta": 0.9,
		"materials": {&"ampolla_buida": 3, &"bateria": 2, &"plastic": 3, &"cargols": 4},
		"skill": Attribute.MECANICA, "skill_required": 75,
	},
	&"mira_termica": {
		"label": "mira tèrmica",
		"description": "Veu la calor: la gent i les bèsties brillen encara que hi hagi boira o sigui negra nit. Els morts es refreden.",
		"slot": WeaponOptics.SLOT,
		"weapon_ids": [&"ak47", &"m4a1", &"cetme_c", &"mauser_m43", &"dragunov_svd"],
		"crit_chance_bonus": 0.08,
		"value_bonus": 320, "weight_delta": 0.8,
		"materials": {&"bateria": 4, &"plastic": 5, &"ampolla_buida": 2, &"cargols": 5},
		"skill": Attribute.MECANICA, "skill_required": 80,
	},
	&"gallet_sensible": {
		"label": "gallet sensible",
		"description": "Gallet i molles llimats: el tret surt abans i el mecanisme torna més de pressa.",
		"weapon_ids": [&"colt_1911", &"colt_python", &"mauser_m43", &"dragunov_svd", &"winchester_94", &"remington_870"],
		"fire_rate_factor": 1.2,
		"value_bonus": 50,
		"materials": {&"cargols": 3, &"ferralla": 1},
		"skill": Attribute.MECANICA, "skill_required": 30,
	},
	&"culata_lleugera": {
		"label": "culata lleugera",
		"description": "Culata buidada i embolicada amb cuir: pesa menys i l'arma es maneja millor.",
		"weapon_ids": [&"ak47", &"cetme_c", &"mauser_m43", &"dragunov_svd"],
		"reload_factor": 0.8,
		"value_bonus": 35, "weight_delta": -0.8,
		"materials": {&"cuir": 2, &"cargols": 2},
		"skill": Attribute.MECANICA, "skill_required": 20,
	},
	&"fil_esmolat": {
		"label": "fil esmolat",
		"description": "Esmolat amb pedra fins que talla un paper en l'aire.",
		"weapon_ids": [&"matxet", &"katana"],
		"damage_bonus": 4.0, "crit_chance_bonus": 0.04,
		"value_bonus": 20,
		"materials": {&"ferralla": 1, &"drap_brut": 1},
		"skill": Attribute.MECANICA, "skill_required": 10,
	},
	&"manec_cuir": {
		"label": "mànec de cuir",
		"description": "Mànec refet amb cuir trenat: no rellisca i el cop surt més ràpid.",
		"weapon_ids": [&"matxet", &"katana"],
		"fire_rate_factor": 1.15,
		"value_bonus": 18,
		"materials": {&"cuir": 2},
		"skill": Attribute.MECANICA, "skill_required": 20,
	},
	&"condensador": {
		"label": "condensador",
		"description": "Un condensador de més que descarrega tot el corrent de cop.",
		"weapon_ids": [&"taser_x26"],
		"damage_bonus": 6.0, "crit_multiplier_bonus": 0.4,
		"value_bonus": 60, "weight_delta": 0.2,
		"materials": {&"bateria": 1, &"cargols": 2, &"plastic": 1},
		"skill": Attribute.ELECTRONICA, "skill_required": 30,
	},
	&"bateria_rapida": {
		"label": "bateria ràpida",
		"description": "Una bateria que es recarrega en un moment entre descàrrega i descàrrega.",
		"weapon_ids": [&"taser_x26"],
		"fire_rate_factor": 1.3,
		"value_bonus": 45, "weight_delta": 0.2,
		"materials": {&"bateria": 2, &"cargols": 1},
		"skill": Attribute.ELECTRONICA, "skill_required": 20,
	},
}

const DISMANTLE_YIELDS := {
	&"glock_17": {&"plastic": 2, &"ferralla": 1, &"cargols": 2},
	&"colt_1911": {&"ferralla": 2, &"ferro_vell": 1, &"cargols": 2},
	&"colt_python": {&"ferralla": 2, &"ferro_vell": 1, &"cargols": 3},
	&"uzi": {&"ferralla": 3, &"ferro_vell": 1, &"cargols": 3},
	&"mp5": {&"ferralla": 3, &"plastic": 2, &"cargols": 3},
	&"ak47": {&"ferralla": 3, &"ferro_vell": 3, &"cargols": 4},
	&"m4a1": {&"ferralla": 3, &"plastic": 3, &"cargols": 4},
	&"cetme_c": {&"ferralla": 3, &"ferro_vell": 3, &"cargols": 4},
	&"mauser_m43": {&"ferralla": 2, &"ferro_vell": 3, &"cargols": 2},
	&"dragunov_svd": {&"ferralla": 3, &"ferro_vell": 3, &"cargols": 4},
	&"winchester_94": {&"ferralla": 2, &"ferro_vell": 2, &"cuir": 1, &"cargols": 3},
	&"remington_870": {&"ferralla": 3, &"ferro_vell": 2, &"polvora": 1, &"cargols": 2},
	&"matxet": {&"ferro_vell": 1, &"cargols": 1},
	&"katana": {&"ferro_vell": 2, &"cuir": 1},
	&"taser_x26": {&"plastic": 2, &"bateria": 1, &"cargols": 1},
}

const MOD_DISMANTLE_BONUS := {
	&"silenciador": {&"ferro_vell": 1},
	&"carregador_ampliat": {&"ferralla": 1},
	&"tub_ampliat": {&"ferro_vell": 1},
	&"mira_punt_vermell": {&"plastic": 1},
	&"mira_telescopica": {&"cargols": 1},
	&"mira_variable": {&"ampolla_buida": 2, &"cargols": 2},
	&"mira_nocturna": {&"bateria": 1, &"plastic": 1},
	&"mira_termica": {&"bateria": 2, &"plastic": 2},
	&"gallet_sensible": {&"cargols": 1},
	&"culata_lleugera": {&"cuir": 1},
	&"manec_cuir": {&"cuir": 1},
	&"condensador": {&"cargols": 1},
	&"bateria_rapida": {&"bateria": 1},
}


## Carregador, cadència i recàrrega d'una arma amb aquestes modificacions.
static func apply_handling(def: ItemDef, mods: Array) -> void:
	for id in mods:
		var m := Crafting.mod(id)
		def.magazine_size = roundi(def.magazine_size * float(m.get("magazine_factor", 1.0)))
		def.fire_rate *= float(m.get("fire_rate_factor", 1.0))
		def.reload_time *= float(m.get("reload_factor", 1.0))


## Avantatges d'una modificació, per a la llista del banc de fabricació.
static func bonus_text(m: Dictionary) -> String:
	var parts: Array[String] = []
	if float(m.get("damage_bonus", 0.0)) > 0.0:
		parts.append("Mal +%.1f" % float(m["damage_bonus"]))
	if m.has("magazine_factor"):
		parts.append("Bales +%d%%" % roundi((float(m["magazine_factor"]) - 1.0) * 100.0))
	if m.has("fire_rate_factor"):
		parts.append("Cadència +%d%%" % roundi((float(m["fire_rate_factor"]) - 1.0) * 100.0))
	if m.has("reload_factor"):
		parts.append("Recàrrega -%d%%" % roundi((1.0 - float(m["reload_factor"])) * 100.0))
	if m.has("crit_chance_bonus"):
		parts.append("Crít. +%d%%" % roundi(float(m["crit_chance_bonus"]) * 100.0))
	if m.has("crit_multiplier_bonus"):
		parts.append("Crít. ×+%.2f" % float(m["crit_multiplier_bonus"]))
	return " · ".join(parts)
