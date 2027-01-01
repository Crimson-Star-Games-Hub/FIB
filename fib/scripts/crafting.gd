class_name Crafting
## Banc de fabricació: receptes d'objectes i millores d'armes.
##
## Les receptes i les millores són **taules de dades** (constants) perquè el
## contingut es pugui ampliar sense tocar la lògica ni la interfície. Cada
## entrada declara:
##   - els materials que consumeix (`materials`: id → quantitat);
##   - l'habilitat i el nivell mínim (`skill` i `skill_required`);
##   - el resultat (una recepta produeix `output` × `count`; una millora
##     transforma una arma compatible en una variant amb més mal).
##
## Regla d'habilitats: les armes de Plom, Violència i Rovell (cassolanes) i la
## resta d'objectes es fan amb **Mecànica**; les benes amb **Medicina**, els
## remeis cassolans i la roba amb **Supervivència**, i els objectes electrònics i les
## armes de **Voltage** necessiten **Electrònica**.
##
## Les armes modificades no comparteixen el `ItemDef` de l'arma base: es crea
## una variant amb id propi (per exemple `pistola_plom__mira_pistola`) que es
## registra a `ItemDB` i conserva `base_item_id` i la llista de `mods`. Així
## l'inventari, l'equipament i el combat hi funcionen sense casos especials.
##
## Els requisits d'habilitat van per trams (`SKILL_TIERS`: 10, 20, 30, 40 i
## 50; les mires especials, 75 i 80). A més de crear objectes i aplicar millores, el banc permet reanomenar
## una arma i desmuntar-la per recuperar materials.

# --- Ordre de presentació ----------------------------------------------------

const RECIPE_ORDER: Array[StringName] = [
	&"kit_reparacio",
	&"banda_medicinal",
	&"remei_cassola",
	&"municio_plom",
	&"municio_escopeta",
	&"bateria",
	&"corretja_motor",
	&"barra_ferro",
	&"quitapenas",
	&"pistola_casolana",
	&"pantalons_militars",
	&"jaqueta_militar",
]

const MOD_ORDER: Array[StringName] = [
	&"mira_pistola",
	&"canon_allargat",
	&"canon_retallat",
	&"claus_bat",
	&"punta_ferro",
	&"bobina_sobrecarrega",
]

## Escala de requisits d'habilitat. Els objectes més complicats del joc han
## d'anar pujant de trams: bàsic (10), intermedi (20), avançat (30), molt
## avançat (40) i obra mestra (50). Al nivell 8 s'han repartit uns 55 punts
## (`tests/test_progression.gd`): el 40 és per a qui s'hi especialitza, i el 75 i
## el 80 (mires amb visió especial), per al final de la partida.
const SKILL_TIERS: Array[int] = [10, 20, 30, 40, 50, 75, 80]

## Requisit per desmuntar una arma: el tram bàsic.
const DISMANTLE_SKILL_REQUIRED := 10
## Sostre de seguretat per al botó de fabricar el màxim possible d'un cop.
const MAX_CRAFT_BATCH := 999

# --- Receptes de creació -----------------------------------------------------

const RECIPES := {
	&"ganzua": {
		"output": &"ganzua",
		"count": 3,
		"materials": {&"ferralla": 1, &"cargols": 1},
		"skill": Attribute.MECANICA,
		"skill_required": 10,
	},
	&"kit_reparacio": {
		"output": &"kit_reparacio",
		"count": 1,
		"materials": {&"ferralla": 2, &"cargols": 2, &"plastic": 1},
		"skill": Attribute.MECANICA,
		"skill_required": 10,
	},
	&"banda_medicinal": {
		"output": &"banda_medicinal",
		"count": 1,
		"materials": {&"drap_brut": 2, &"vi_blanc": 1, &"ampolla_buida": 1},
		"skill": Attribute.MEDICINA,
		"skill_required": 10,
	},
	&"remei_cassola": {
		"output": &"remei_cassola",
		"count": 1,
		"materials": {&"vi_blanc": 1, &"ampolla_buida": 1, &"paper_vell": 1},
		"skill": Attribute.SUPERVIVENCIA,
		"skill_required": 20,
	},
	&"municio_plom": {
		"output": &"municio_plom",
		"count": 8,
		"materials": {&"ferralla": 2, &"cargols": 1, &"polvora": 1},
		"skill": Attribute.MECANICA,
		"skill_required": 10,
	},
	&"municio_escopeta": {
		"output": &"municio_escopeta",
		"count": 6,
		"materials": {&"ferralla": 2, &"plastic": 1, &"cargols": 1, &"polvora": 1},
		"skill": Attribute.MECANICA,
		"skill_required": 20,
	},
	&"corretja_motor": {
		"output": &"corretja_motor",
		"count": 1,
		"materials": {&"cuir": 2, &"ferralla": 1},
		"skill": Attribute.MECANICA,
		"skill_required": 20,
	},
	&"bateria": {
		"output": &"bateria",
		"count": 1,
		"materials": {&"pila_esgotada": 2, &"ferralla": 1, &"cargols": 1},
		"skill": Attribute.ELECTRONICA,
		"skill_required": 20,
	},
	&"barra_ferro": {
		"output": &"barra_ferro",
		"count": 1,
		"materials": {&"ferro_vell": 1, &"cargols": 2},
		"skill": Attribute.MECANICA,
		"skill_required": 10,
	},
	&"quitapenas": {
		"output": &"quitapenas",
		"count": 1,
		"materials": {&"ferro_vell": 1, &"cargols": 2},
		"skill": Attribute.MECANICA,
		"skill_required": 10,
	},
	&"pistola_casolana": {
		"output": &"pistola_casolana",
		"count": 1,
		"materials": {&"ferralla": 3, &"ferro_vell": 2, &"cargols": 3},
		"skill": Attribute.MECANICA,
		"skill_required": 30,
	},
	# Roba de protecció: el cuir surt sobretot dels gossos mutants.
	&"pantalons_militars": {
		"output": &"pantalons_militars",
		"count": 1,
		"materials": {&"cuir": 3, &"drap_brut": 2},
		"skill": Attribute.SUPERVIVENCIA,
		"skill_required": 10,
	},
	&"jaqueta_militar": {
		"output": &"jaqueta_militar",
		"count": 1,
		"materials": {&"cuir": 5, &"drap_brut": 3, &"plastic": 2},
		"skill": Attribute.SUPERVIVENCIA,
		"skill_required": 20,
	},
}

# --- Racions de viatge -------------------------------------------------------
#
# Qualsevol objecte marcat com a menjar (`ItemDef.food`) es pot convertir en
# racions al banc. La quantitat surt del valor del menjar: com més valuós és,
# més racions en surten. Les racions són la moneda dels viatges de llarg abast
# (teletransport entre destinacions).

const RATION_ID := &"racio"
## Convertir menjar és cuinar i conservar: depèn de Supervivència.
const RATION_SKILL := Attribute.SUPERVIVENCIA
const RATION_SKILL_REQUIRED := 10
## Valor de menjar (en Vaines) necessari per obtenir una ració.
const RATION_VALUE_PER_UNIT := 12
## Sostre de racions per unitat de menjar, perquè un objecte molt valuós no
## converteixi el viatge en un regal desproporcionat.
const RATION_MAX_PER_FOOD := 5


# --- Millores d'armes --------------------------------------------------------

const WEAPON_MODS := {
	&"mira_pistola": {
		"label": "mira",
		"description": "Una mira metàl·lica que ajuda a encertar a distància.",
		"weapon_ids": [
			&"pistola_plom", &"pistola_casolana", &"glock_17", &"colt_1911", &"colt_python",
		],
		"damage_bonus": 4.0,
		"crit_chance_bonus": 0.04,
		"value_bonus": 30,
		"weight_delta": 0.1,
		"materials": {&"cargols": 2, &"ferralla": 1},
		"skill": Attribute.MECANICA,
		"skill_required": 20,
	},
	&"canon_allargat": {
		"label": "canó allargat",
		"description": "Un canó més llarg que dona més potència al tret.",
		"weapon_ids": [&"pistola_plom", &"pistola_casolana", &"glock_17", &"colt_1911"],
		"damage_bonus": 3.0,
		"crit_multiplier_bonus": 0.25,
		"value_bonus": 20,
		"weight_delta": 0.2,
		"materials": {&"ferro_vell": 2, &"cargols": 2},
		"skill": Attribute.MECANICA,
		"skill_required": 30,
	},
	&"canon_retallat": {
		"label": "canó retallat",
		"description": "Canó escurçat a la manera cassolana: brut, curt i letal de prop.",
		"weapon_ids": [&"escopeta_rovell", &"remington_870"],
		"damage_bonus": 5.0,
		"crit_chance_bonus": 0.03,
		"value_bonus": 25,
		"weight_delta": -0.4,
		"materials": {&"ferralla": 2, &"ferro_vell": 1, &"cargols": 2},
		"skill": Attribute.MECANICA,
		"skill_required": 20,
	},
	&"claus_bat": {
		"label": "claus",
		"description": "Claus de ferro soldats a la punta del bat.",
		"weapon_ids": [&"bat_violencia"],
		"damage_bonus": 4.0,
		"crit_chance_bonus": 0.03,
		"value_bonus": 18,
		"weight_delta": 0.6,
		"materials": {&"ferro_vell": 3, &"cargols": 3},
		"skill": Attribute.MECANICA,
		"skill_required": 10,
	},
	&"punta_ferro": {
		"label": "punta de ferro",
		"description": "Una punta d'acer cargolada a la canonada.",
		"weapon_ids": [&"barra_ferro"],
		"damage_bonus": 3.0,
		"crit_multiplier_bonus": 0.25,
		"value_bonus": 10,
		"weight_delta": 0.2,
		"materials": {&"ferro_vell": 1, &"cargols": 1},
		"skill": Attribute.MECANICA,
		"skill_required": 10,
	},
	&"bobina_sobrecarrega": {
		"label": "bobina sobrecarregada",
		"description": "Una bobina elèctrica que dispara l'arc fins al límit.",
		"weapon_ids": [&"arc_voltage"],
		"damage_bonus": 6.0,
		"crit_chance_bonus": 0.05,
		"value_bonus": 55,
		"weight_delta": 0.8,
		"materials": {&"bateria": 2, &"ferralla": 2, &"cargols": 3},
		"skill": Attribute.ELECTRONICA,
		"skill_required": 40,
	},
}

# --- Desmuntatge d'armes -----------------------------------------------------
#
# Desmuntar una arma retorna una part dels materials amb què està feta. És una
# via per reciclar armes que no es faran servir i perquè el banc no sigui només
# un embut de materials. Les armes modificades també retornen una mica de les
# seves millores.

const DISMANTLE_YIELDS := {
	&"pistola_plom": {&"ferralla": 2, &"ferro_vell": 1, &"cargols": 2},
	&"escopeta_rovell": {&"ferralla": 3, &"ferro_vell": 2, &"cargols": 2},
	&"bat_violencia": {&"ferro_vell": 2, &"cuir": 1, &"cargols": 1},
	&"barra_ferro": {&"ferro_vell": 1, &"cargols": 1},
	&"arc_voltage": {&"bateria": 2, &"ferralla": 1, &"cargols": 2},
	&"pistola_casolana": {&"ferralla": 2, &"ferro_vell": 1, &"cargols": 2},
}

const DEFAULT_DISMANTLE_YIELDS := {&"ferralla": 1, &"cargols": 1}

const MOD_DISMANTLE_BONUS := {
	&"mira_pistola": {&"cargols": 1},
	&"canon_allargat": {&"ferro_vell": 1},
	&"canon_retallat": {&"ferralla": 1},
	&"claus_bat": {&"ferro_vell": 1},
	&"punta_ferro": {&"ferro_vell": 1},
	&"bobina_sobrecarrega": {&"bateria": 1},
}

## Comptador per generar ids únics d'armes reanomenades.
static var _custom_serial: int = 0


# --- Consultes de les taules -------------------------------------------------

static func recipe_ids() -> Array[StringName]:
	return RECIPE_ORDER.duplicate()


static func mod_ids() -> Array[StringName]:
	return MOD_ORDER + WeaponModCatalog.ORDER


static func recipe(id: StringName) -> Dictionary:
	return RECIPES.get(id, {})


static func mod(id: StringName) -> Dictionary:
	return WEAPON_MODS.get(id, WeaponModCatalog.MODS.get(id, {}))


static func recipe_output(id: StringName) -> ItemDef:
	return ItemDB.by_id(StringName(recipe(id).get("output", &"")))


static func recipe_output_count(id: StringName) -> int:
	var count := maxi(1, int(recipe(id).get("count", 1)))
	if StringName(recipe(id).get("skill", &"")) == Attribute.ELECTRONICA \
			and GameState.has_talent(Talent.SOLDADURA_FINA):
		count += Talent.EXTRA_CRAFTED
	return count


## Habilitat que cal per fer una arma segons el seu tipus de mal. Les armes de
## Voltage són electrònica; la resta (Plom, Violència i Rovell/cassolanes),
## mecànica.
static func skill_for_weapon(weapon_id: StringName) -> StringName:
	var def := ItemDB.by_id(weapon_id)
	if def != null and def.damage_type == Attribute.VOLTAGE:
		return Attribute.ELECTRONICA
	return Attribute.MECANICA


static func _skill_value(skill: StringName) -> int:
	return GameState.get_attribute(skill)


## Següent tram d'habilitat per sobre de `value` (0 si ja és al màxim de 100).
static func next_skill_tier(value: int) -> int:
	for tier in SKILL_TIERS:
		if tier > value:
			return tier
	return 0


## Nombre màxim de vegades que es pot fabricar una recepta ara mateix, tenint
## en compte l'habilitat, els materials i el pes lliure (0 si no se'n pot fer cap).
static func max_craftable(recipe_id: StringName) -> int:
	var check := check_recipe(recipe_id)
	var rec := recipe(recipe_id)
	if rec.is_empty() or not bool(check.get("skill_ok", false)):
		return 0
	var output: ItemDef = check.get("output_def", null) as ItemDef
	if output == null:
		return 0
	var count := int(check.get("output_count", 1))
	var materials: Dictionary = rec.get("materials", {})
	var max_by_materials := MAX_CRAFT_BATCH
	for id in materials.keys():
		var need := int(materials[id])
		if need <= 0:
			continue
		var have := GameState.inventory.count_of(StringName(id))
		max_by_materials = mini(max_by_materials, have / need)
		if max_by_materials <= 0:
			return 0
	var inv := GameState.inventory
	var delta_weight := output.total_weight(count) - _materials_weight(materials)
	var max_by_weight := MAX_CRAFT_BATCH
	if delta_weight > 0.0001:
		var free := maxf(0.0, inv.max_weight - inv.total_weight())
		max_by_weight = int(floor((free + 0.0001) / delta_weight))
	return maxi(0, mini(max_by_materials, max_by_weight))


static func _materials_weight(materials: Dictionary) -> float:
	var total := 0.0
	for id in materials.keys():
		var def := ItemDB.by_id(StringName(id))
		if def != null:
			total += def.total_weight(int(materials[id]))
	return total


## Files de materials per a la interfície: [{id, name, have, need, ok}].
static func material_rows(materials: Dictionary) -> Array:
	var rows: Array = []
	for id in materials.keys():
		var item_id := StringName(id)
		var def := ItemDB.by_id(item_id)
		var need := int(materials[id])
		var have := GameState.inventory.count_of(item_id)
		rows.append({
			"id": item_id,
			"name": def.display_name if def != null else String(item_id),
			"have": have,
			"need": need,
			"ok": have >= need,
		})
	return rows


static func _missing_materials(materials: Dictionary) -> Dictionary:
	var missing := {}
	for id in materials.keys():
		var item_id := StringName(id)
		var need := int(materials[id])
		var have := GameState.inventory.count_of(item_id)
		if have < need:
			missing[item_id] = need - have
	return missing


static func _missing_text(missing: Dictionary) -> String:
	var parts: Array[String] = []
	for id in missing.keys():
		var def := ItemDB.by_id(StringName(id))
		var name := def.display_name if def != null else String(id)
		parts.append("%s ×%d" % [name, int(missing[id])])
	return ", ".join(parts)


## Resum curt de l'estat d'una recepta per al HUD (recepta fixada).
static func recipe_status_summary(recipe_id: StringName) -> String:
	var check := check_recipe(recipe_id)
	var out: ItemDef = check.get("output_def", null) as ItemDef
	if out == null:
		return ""
	if bool(check.get("ok", false)):
		return "A punt"
	if not bool(check.get("skill_ok", true)):
		return "%s %d/%d" % [
			String(check.get("skill_name", "—")),
			int(check.get("skill_value", 0)),
			int(check.get("skill_required", 0)),
		]
	if not bool(check.get("materials_ok", true)):
		var missing: Dictionary = check.get("missing", {})
		for id in missing.keys():
			var def := ItemDB.by_id(StringName(id))
			var name := def.display_name if def != null else String(id)
			return "falta %s ×%d" % [name, int(missing[id])]
	if not bool(check.get("room_ok", true)):
		return "sense espai"
	return "no disponible"


## Compara el resultat d'una recepta (arma) amb l'arma equipada: mal, crític,
## cadència, carregador, durabilitat i pes, amb els deltes corresponents.
static func compare_with_equipped(candidate: ItemDef) -> Dictionary:
	if candidate == null or not candidate.is_weapon():
		return {}
	var equipped := GameState.equipped_weapon()
	if equipped == null or not equipped.is_weapon():
		return {
			"has_equipped": false,
			"equipped_id": &"",
			"equipped_name": "",
			"lines": [],
			"text": "No portes cap arma equipada per comparar.",
		}
	var delta_damage := candidate.base_damage - equipped.base_damage
	var delta_crit := candidate.crit_percent() - equipped.crit_percent()
	var delta_crit_mult := candidate.crit_multiplier - equipped.crit_multiplier
	var delta_interval := candidate.shot_interval() - equipped.shot_interval()
	var delta_mag := candidate.magazine_size - equipped.magazine_size
	var delta_durability := candidate.max_durability - equipped.max_durability
	var delta_weight := candidate.weight - equipped.weight
	var lines: Array[String] = []
	lines.append("Mal: %.1f → %.1f  (Δ %+.1f)" % [
		equipped.base_damage, candidate.base_damage, delta_damage,
	])
	lines.append("Crític: %d%% → %d%%  (Δ %+d%%)  ·  ×%.2f → ×%.2f  (Δ %+.2f)" % [
		equipped.crit_percent(), candidate.crit_percent(), delta_crit,
		equipped.crit_multiplier, candidate.crit_multiplier, delta_crit_mult,
	])
	lines.append("Cadència: %s → %s  (Δ %+.2f s)" % [
		equipped.cadence_text(), candidate.cadence_text(), delta_interval,
	])
	lines.append("Carregador: %d → %d  (Δ %+d)" % [
		equipped.magazine_size, candidate.magazine_size, delta_mag,
	])
	lines.append("Durabilitat: %d → %d  (Δ %+.0f)" % [
		roundi(equipped.max_durability), roundi(candidate.max_durability), delta_durability,
	])
	lines.append("Pes: %.2f → %.2f  (Δ %+.2f)" % [
		equipped.weight, candidate.weight, delta_weight,
	])
	return {
		"has_equipped": true,
		"equipped_id": equipped.id,
		"equipped_name": equipped.display_name,
		"lines": lines,
		"text": "Equipat: %s\n%s" % [equipped.display_name, "\n".join(lines)],
		"deltas": {
			"damage": delta_damage,
			"crit": delta_crit,
			"crit_multiplier": delta_crit_mult,
			"interval": delta_interval,
			"magazine": delta_mag,
			"durability": delta_durability,
			"weight": delta_weight,
		},
	}


# --- Comprovacions i execució de receptes ------------------------------------

## Comprova si es pot fabricar una recepta. Retorna un diccionari amb `ok`,
## `reason`, les dades de l'habilitat, les files de materials i el resultat.
static func check_recipe(recipe_id: StringName) -> Dictionary:
	var rec := recipe(recipe_id)
	if rec.is_empty():
		return _fail("Recepta desconeguda.")
	var output := ItemDB.by_id(StringName(rec.get("output", &"")))
	if output == null:
		return _fail("Aquest objecte encara no té definició.")
	var count := recipe_output_count(recipe_id)
	var materials: Dictionary = rec.get("materials", {})
	var skill := StringName(rec.get("skill", Attribute.MECANICA))
	var required := int(rec.get("skill_required", 0))
	var skill_value := _skill_value(skill)
	var skill_ok := skill_value >= required
	var rows := material_rows(materials)
	var materials_ok := true
	for row in rows:
		if not bool(row.ok):
			materials_ok = false
			break
	var missing := _missing_materials(materials)
	var inv := GameState.inventory
	var weight_after := inv.total_weight() - _materials_weight(materials) \
		+ output.total_weight(count)
	var room_ok := weight_after <= inv.max_weight + 0.0001
	var reason := ""
	if not skill_ok:
		reason = "Necessites %s %d (en tens %d)." % [
			Attribute.display_name(skill), required, skill_value,
		]
	elif not materials_ok:
		reason = "Et falten materials: " + _missing_text(missing) + "."
	elif not room_ok:
		reason = "No tens prou espai a l'inventari."
	return {
		"ok": skill_ok and materials_ok and room_ok,
		"reason": reason,
		"kind": "recipe",
		"id": recipe_id,
		"output_def": output,
		"output_count": count,
		"skill": skill,
		"skill_name": Attribute.display_name(skill),
		"skill_value": skill_value,
		"skill_required": required,
		"skill_ok": skill_ok,
		"materials": materials,
		"material_rows": rows,
		"materials_ok": materials_ok,
		"missing": missing,
		"room_ok": room_ok,
	}


## Fabrica una recepta si es compleixen tots els requisits. És atòmic: si no
## es pot afegir el resultat, torna a deixar els materials a l'inventari.
static func craft(recipe_id: StringName) -> bool:
	var check := check_recipe(recipe_id)
	if not bool(check.get("ok", false)):
		return false
	var rec := recipe(recipe_id)
	var materials: Dictionary = rec.get("materials", {})
	var output: ItemDef = check.output_def
	var count := int(check.output_count)
	var inv := GameState.inventory
	_consume_materials(materials, inv)
	if inv.add_item(output, count):
		return true
	_restore_materials(materials, inv)
	return false


# --- Conversió de menjar en racions ------------------------------------------

## Racions que dona una unitat de menjar (0 si no és menjar). El valor del
## menjar decideix les racions, amb un mínim d'1 i un sostre de
## `RATION_MAX_PER_FOOD`.
static func ration_yield_for(def: ItemDef) -> int:
	if def == null or not def.is_food() or def.id == RATION_ID:
		return 0
	var value := maxi(1, def.base_value)
	return clampi(
		roundi(float(value) / float(RATION_VALUE_PER_UNIT)),
		1, RATION_MAX_PER_FOOD
	)


## Piles de menjar de l'inventari, en l'ordre de l'inventari.
static func food_stacks() -> Array:
	var out: Array = []
	var stacks := GameState.inventory.stacks()
	for i in range(stacks.size()):
		var stack: Dictionary = stacks[i]
		var def: ItemDef = stack.get("def", null) as ItemDef
		if def != null and def.is_food():
			out.append({
				"index": i,
				"def": def,
				"count": int(stack.get("count", 0)),
			})
	return out


## Comprova si es pot convertir menjar en racions. `count` (-1 = tota la pila)
## permet convertir només una part. Retorna el resultat amb l'habilitat, el
## menjar i les racions que en sortirien.
static func check_ration_at(index: int, count: int = -1) -> Dictionary:
	var inv := GameState.inventory
	var stack := inv.stack_at(index)
	if stack.is_empty():
		return _fail("Aquest menjar ja no és a l'inventari.")
	var food: ItemDef = stack.get("def", null) as ItemDef
	if food == null or not food.is_food():
		return _fail("Aquest objecte no és menjar.")
	var available := int(stack.get("count", 0))
	var take := available if count < 0 else mini(count, available)
	if take <= 0:
		return _fail("No hi ha menjar per convertir.")
	var output := ItemDB.by_id(RATION_ID)
	if output == null:
		return _fail("Aquest objecte encara no té definició.")
	var ration_count := ration_yield_for(food) * take
	var skill := RATION_SKILL
	var required := RATION_SKILL_REQUIRED
	var skill_value := _skill_value(skill)
	var skill_ok := skill_value >= required
	var weight_after := inv.total_weight() - food.total_weight(take) \
		+ output.total_weight(ration_count)
	var room_ok := weight_after <= inv.max_weight + 0.0001
	var reason := ""
	if not skill_ok:
		reason = "Necessites %s %d (en tens %d)." % [
			Attribute.display_name(skill), required, skill_value,
		]
	elif not room_ok:
		reason = "No tens prou espai a l'inventari."
	return {
		"ok": skill_ok and room_ok,
		"reason": reason,
		"kind": "ration",
		"id": food.id,
		"index": index,
		"def": food,
		"count": take,
		"yield_per_unit": ration_yield_for(food),
		"output_def": output,
		"output_count": ration_count,
		"skill": skill,
		"skill_name": Attribute.display_name(skill),
		"skill_value": skill_value,
		"skill_required": required,
		"skill_ok": skill_ok,
		"materials": {},
		"material_rows": [],
		"materials_ok": true,
		"room_ok": room_ok,
	}


## Converteix menjar en racions. És atòmic: si no hi caben les racions, torna
## a deixar el menjar a l'inventari. `count` (-1 = tota la pila).
static func convert_food_at(index: int, count: int = -1) -> Dictionary:
	var check := check_ration_at(index, count)
	if not bool(check.get("ok", false)):
		return {
			"ok": false,
			"reason": String(check.get("reason", "No s'ha pogut convertir el menjar.")),
		}
	var inv := GameState.inventory
	var food: ItemDef = check.get("def", null) as ItemDef
	var take := int(check.get("count", 0))
	var ration_count := int(check.get("output_count", 0))
	var output: ItemDef = check.get("output_def", null) as ItemDef
	if food == null or output == null or take <= 0 or ration_count <= 0:
		return {"ok": false, "reason": "Aquest menjar ja no es pot convertir."}
	if not inv.remove_at(index, take):
		return {"ok": false, "reason": "Aquest menjar ja no és a l'inventari."}
	if inv.add_item(output, ration_count):
		return {
			"ok": true,
			"def": output,
			"count": ration_count,
			"food": food,
			"food_count": take,
			"reason": "",
		}
	inv.force_add_item(food, take)
	return {"ok": false, "reason": "No tens prou espai a l'inventari."}


# --- Millores d'armes --------------------------------------------------------

## Id de l'arma original d'una variant (o el seu propi si no s'ha modificat).
static func weapon_base_id(weapon: ItemDef) -> StringName:
	if weapon == null:
		return &""
	return weapon.base_item_id if weapon.is_modified() else weapon.id


## Ranura que ocupa una modificació (`WeaponOptics.SLOT`), o buit si no en té.
static func slot_of(mod_id: StringName) -> StringName:
	return StringName(mod(mod_id).get("slot", &""))


## Cert si una millora es pot aplicar a una arma concreta.
static func mod_applies_to(mod_id: StringName, weapon: ItemDef) -> bool:
	var m := mod(mod_id)
	if m.is_empty() or weapon == null or not weapon.is_weapon():
		return false
	var weapon_ids: Array = m.get("weapon_ids", [])
	return weapon_ids.has(weapon_base_id(weapon))


## Millores que una arma encara pot rebre, en l'ordre de `MOD_ORDER`.
static func available_mods_for(weapon: ItemDef) -> Array[StringName]:
	var out: Array[StringName] = []
	for id in mod_ids():
		if mod_applies_to(id, weapon) and not weapon.mods.has(id):
			out.append(id)
	return out


## Piles de l'inventari que poden rebre aquesta millora, amb índex i
## durabilitat. Es fa servir per triar l'exemplar exacte.
static func compatible_stacks(mod_id: StringName) -> Array:
	var out: Array = []
	var stacks := GameState.inventory.stacks()
	for i in range(stacks.size()):
		var stack: Dictionary = stacks[i]
		var def: ItemDef = stack.get("def", null) as ItemDef
		if def == null or not def.is_weapon():
			continue
		if mod_applies_to(mod_id, def):
			out.append({
				"index": i,
				"def": def,
				"durability": float(stack.get("durability", def.max_durability)),
			})
	return out


static func _first_mod_candidate_index(mod_id: StringName) -> int:
	for entry in compatible_stacks(mod_id):
		var def: ItemDef = entry.def
		if not def.mods.has(mod_id):
			return int(entry.index)
	return -1


## Comprova una millora sobre una arma concreta de l'inventari (per índex).
static func check_mod_at(index: int, mod_id: StringName) -> Dictionary:
	var stack := GameState.inventory.stack_at(index)
	if stack.is_empty():
		return _fail("Aquesta arma ja no és a l'inventari.")
	var candidate: ItemDef = stack.get("def", null) as ItemDef
	if candidate == null or not candidate.is_weapon():
		return _fail("Aquest objecte no és una arma.")
	var m := mod(mod_id)
	if m.is_empty():
		return _fail("Millora desconeguda.")
	if not mod_applies_to(mod_id, candidate):
		return _fail("Aquesta millora no es pot aplicar a aquesta arma.")
	if candidate.mods.has(mod_id):
		return _fail("Aquesta millora ja està aplicada a l'arma.")
	var preview := make_modified_def(candidate, [mod_id])
	if preview == null:
		return _fail("Aquesta millora no es pot aplicar en aquest moment.")
	# Una mira que ja és a l'armari es torna a muntar sense gastar res.
	var spare := GameState.optics.count(mod_id) > 0
	var materials: Dictionary = {} if spare else m.get("materials", {})
	var skill := StringName(m.get("skill", Attribute.MECANICA))
	var required := int(m.get("skill_required", 0))
	var skill_value := _skill_value(skill)
	var skill_ok := skill_value >= required
	var rows := material_rows(materials)
	var materials_ok := true
	for row in rows:
		if not bool(row.ok):
			materials_ok = false
			break
	var missing := _missing_materials(materials)
	var inv := GameState.inventory
	var durability := float(stack.get("durability", candidate.max_durability))
	var weight_after := inv.total_weight() - candidate.weight \
		- _materials_weight(materials) + preview.weight
	var room_ok := weight_after <= inv.max_weight + 0.0001
	var reason := ""
	if not skill_ok:
		reason = "Necessites %s %d (en tens %d)." % [
			Attribute.display_name(skill), required, skill_value,
		]
	elif not materials_ok:
		reason = "Et falten materials: " + _missing_text(missing) + "."
	elif not room_ok:
		reason = "No tens prou espai a l'inventari."
	return {
		"ok": skill_ok and materials_ok and room_ok,
		"reason": reason,
		"kind": "mod",
		"spare": spare,
		"id": mod_id,
		"index": index,
		"candidate": candidate,
		"candidate_durability": durability,
		"output_def": preview,
		"output_count": 1,
		"skill": skill,
		"skill_name": Attribute.display_name(skill),
		"skill_value": skill_value,
		"skill_required": required,
		"skill_ok": skill_ok,
		"materials": materials,
		"material_rows": rows,
		"materials_ok": materials_ok,
		"missing": missing,
		"room_ok": room_ok,
	}


## Comprova si es pot aplicar una millora a alguna arma de l'inventari.
static func check_mod(mod_id: StringName) -> Dictionary:
	var index := _first_mod_candidate_index(mod_id)
	if index >= 0:
		return check_mod_at(index, mod_id)
	var reason := "No tens cap arma compatible amb aquesta millora."
	if not compatible_stacks(mod_id).is_empty():
		reason = "Aquesta millora ja està aplicada a l'arma."
	return _fail(reason)


## Aplica una millora a una arma concreta de l'inventari. Conserva el desgast.
## Retorna {ok, def, index, reason}.
static func apply_mod_at(index: int, mod_id: StringName) -> Dictionary:
	var check := check_mod_at(index, mod_id)
	if not bool(check.get("ok", false)):
		return {
			"ok": false,
			"reason": String(check.get("reason", "No s'ha pogut aplicar la millora.")),
		}
	var materials: Dictionary = check.materials
	var candidate: ItemDef = check.candidate
	var preview: ItemDef = check.output_def
	var durability := float(check.get("candidate_durability", -1.0))
	var inv := GameState.inventory
	var was_equipped := GameState.is_uid_equipped(int(inv.stack_at(index).get("uid", 0)))
	# Traiem primer l'exemplar concret: consumir materials pot fer desaparèixer
	# piles i desplaçar els índexs. Així l'índex de l'arma continua sent vàlid.
	if not inv.remove_at(index, 1):
		return {"ok": false, "reason": "Aquesta arma ja no és a l'inventari."}
	var consumption := _consume_materials_checked(materials, inv)
	if not bool(consumption.get("ok", false)):
		inv.force_add_item(candidate, 1, durability)
		return {"ok": false, "reason": "Et falten materials per aplicar la millora."}
	if inv.add_item(preview, 1, durability):
		if was_equipped:
			GameState.equip(preview, inv.last_added_uid)
		if bool(check.spare):
			GameState.optics.take(mod_id)
		for old in candidate.mods:
			if not preview.mods.has(old):
				GameState.optics.add(old)
		return {"ok": true, "def": preview, "index": inv.slot_count() - 1, "reason": ""}
	inv.force_add_item(candidate, 1, durability)
	_restore_materials(materials, inv)
	return {"ok": false, "reason": "No tens prou espai a l'inventari."}


## Treu la mira muntada d'una arma i la desa a l'armari. Retorna
## {ok, def, index, reason}.
static func remove_optic_at(index: int) -> Dictionary:
	var inv := GameState.inventory
	var stack := inv.stack_at(index)
	var weapon: ItemDef = stack.get("def", null) as ItemDef
	var optic := WeaponOptics.mounted(weapon)
	if optic.is_empty():
		return {"ok": false, "reason": "Aquesta arma no porta cap mira muntada."}
	var bare := without_mod(weapon, optic)
	var durability := float(stack.get("durability", weapon.max_durability))
	var was_equipped := GameState.is_uid_equipped(int(stack.get("uid", 0)))
	if bare == null or not inv.remove_at(index, 1):
		return {"ok": false, "reason": "Aquesta arma ja no és a l'inventari."}
	# L'arma sense la mira pesa menys: sempre hi cap.
	inv.force_add_item(bare, 1, durability)
	if was_equipped:
		GameState.equip(bare, inv.last_added_uid)
	GameState.optics.add(optic)
	return {"ok": true, "def": bare, "index": inv.slot_count() - 1, "reason": ""}


## Compatibilitat amb el flux antic per id: aplica la millora a la primera
## arma compatible que la pugui rebre.
static func apply_mod(mod_id: StringName) -> bool:
	var index := _first_mod_candidate_index(mod_id)
	if index < 0:
		return false
	return bool(apply_mod_at(index, mod_id).get("ok", false))


## Crea (o recupera) la definició d'una arma amb les millores indicades. L'id
## és únic i estable: `<base>__<mod1>__<mod2>...`, ordenat alfabèticament.
static func make_modified_def(base_def: ItemDef, mod_ids: Array) -> ItemDef:
	if base_def == null or not base_def.is_weapon():
		return null
	var base_id := base_def.base_item_id if base_def.is_modified() else base_def.id
	var pure_base := ItemDB.by_id(base_id)
	if pure_base == null:
		return null
	# Si l'arma ja és una variant, conservem les millores que porta i hi afegim
	# les noves. Així les modificacions són acumulatives.
	var ids: Array[StringName] = base_def.mods.duplicate()
	for raw in mod_ids:
		var id := StringName(raw)
		if mod(id).is_empty():
			return null
		if ids.has(id):
			continue
		# Una ranura només admet una modificació: la nova treu la que hi havia.
		if slot_of(id) != &"":
			for other in ids.duplicate():
				if slot_of(other) == slot_of(id):
					ids.erase(other)
		ids.append(id)
	return _build_variant(base_def, pure_base, ids)


## La mateixa arma sense una de les seves modificacions.
static func without_mod(weapon: ItemDef, mod_id: StringName) -> ItemDef:
	var pure_base := ItemDB.by_id(weapon_base_id(weapon))
	if pure_base == null:
		return null
	var ids: Array[StringName] = weapon.mods.duplicate()
	ids.erase(mod_id)
	return _build_variant(weapon, pure_base, ids)


static func _build_variant(base_def: ItemDef, pure_base: ItemDef, ids: Array[StringName]) -> ItemDef:
	var base_id := pure_base.id
	ids.sort()
	if ids.is_empty() and base_def.custom_name.strip_edges().is_empty():
		return pure_base
	var key := String(base_id)
	# Un nom propi forma part de la identitat de la variant: dues armes amb
	# noms diferents no han de compartir la mateixa definició.
	if not base_def.custom_name.strip_edges().is_empty():
		key += "__named" + str(base_def.custom_name.hash())
	var labels: Array[String] = []
	var descriptions: Array[String] = []
	var damage := pure_base.base_damage
	var crit_chance := pure_base.crit_chance
	var crit_multiplier := pure_base.crit_multiplier
	var value := pure_base.base_value
	var weight := pure_base.weight
	for id in ids:
		var m := mod(id)
		var weapon_ids: Array = m.get("weapon_ids", [])
		if not weapon_ids.has(base_id):
			return null
		key += "__" + String(id)
		labels.append(String(m.get("label", id)))
		descriptions.append(String(m.get("description", "")))
		damage += float(m.get("damage_bonus", 0.0))
		crit_chance += float(m.get("crit_chance_bonus", 0.0))
		crit_multiplier += float(m.get("crit_multiplier_bonus", 0.0))
		value += int(m.get("value_bonus", 0))
		weight += float(m.get("weight_delta", 0.0))
	var variant_id := StringName(key)
	var cached := ItemDB.by_id(variant_id)
	if cached != null:
		return cached
	var display_base := base_def.custom_name
	if display_base.is_empty():
		display_base = pure_base.display_name
	var display := display_base
	if not labels.is_empty():
		display = "%s [%s]" % [display_base, ", ".join(labels)]
	var description := pure_base.description
	if not descriptions.is_empty():
		description += " Millores: " + " ".join(descriptions)
	var def := ItemDef.create(
		variant_id, display, ItemDef.Category.WEAPON,
		maxf(0.05, weight), value, 1,
		pure_base.damage_type, damage, 0.0,
		description, pure_base.icon, pure_base.max_durability, pure_base.throwable,
		clampf(crit_chance, 0.0, 1.0), maxf(1.0, crit_multiplier), pure_base.fire_rate,
		pure_base.magazine_size, pure_base.reload_time
	)
	def.automatic = pure_base.automatic
	WeaponModCatalog.apply_handling(def, ids)
	def.base_item_id = base_id
	def.mods.assign(ids)
	def.custom_name = base_def.custom_name
	ItemDB.register(def)
	return def


# --- Nom propi i desmuntatge -------------------------------------------------

## Copia una definició conservant totes les dades (inclosa la durabilitat
## màxima i les millores).
static func _copy_def(source: ItemDef) -> ItemDef:
	var copy := source.clone_with_id(source.id)
	if not source.is_modified():
		copy.base_item_id = source.id
	return copy


## Genera un id únic per a una arma reanomenada.
static func _unique_custom_id(weapon: ItemDef) -> StringName:
	var base := weapon_base_id(weapon)
	for _i in range(100000):
		_custom_serial += 1
		var candidate := StringName("%s__custom%d" % [base, _custom_serial])
		if ItemDB.by_id(candidate) == null:
			return candidate
	return StringName("%s__custom_%d" % [base, Time.get_ticks_usec()])


## Canvia el nom d'una arma concreta de l'inventari. Crea una variant pròpia
## perquè el nom no afecti altres exemplars del mateix objecte. Retorna
## {ok, def, index, reason}.
static func rename_at(index: int, new_name: String) -> Dictionary:
	var stack := GameState.inventory.stack_at(index)
	if stack.is_empty():
		return {"ok": false, "reason": "Aquesta arma ja no és a l'inventari."}
	var weapon: ItemDef = stack.get("def", null) as ItemDef
	if weapon == null or not weapon.is_weapon():
		return {"ok": false, "reason": "Aquest objecte no és una arma."}
	var clean := new_name.strip_edges()
	if clean.is_empty():
		return {"ok": false, "reason": "El nom no pot estar buit."}
	if clean.length() > 40:
		clean = clean.substr(0, 40).strip_edges()
	if clean == weapon.display_name:
		return {"ok": true, "def": weapon, "index": index, "reason": ""}
	var copy := _copy_def(weapon)
	copy.id = _unique_custom_id(weapon)
	copy.display_name = clean
	copy.custom_name = clean
	ItemDB.register(copy)
	var inv := GameState.inventory
	var durability := float(stack.get("durability", weapon.max_durability))
	var was_equipped := GameState.is_uid_equipped(int(stack.get("uid", 0)))
	if not inv.remove_at(index, 1):
		return {"ok": false, "reason": "Aquesta arma ja no és a l'inventari."}
	if inv.add_item(copy, 1, durability):
		if was_equipped:
			GameState.equip(copy, inv.last_added_uid)
		return {"ok": true, "def": copy, "index": inv.slot_count() - 1, "reason": ""}
	inv.force_add_item(weapon, 1, durability)
	return {"ok": false, "reason": "No tens prou espai a l'inventari."}


## Materials que es recuperen en desmuntar una arma.
static func dismantle_yields(weapon: ItemDef) -> Dictionary:
	if weapon == null:
		return {}
	var out: Dictionary = {}
	var base_id := weapon_base_id(weapon)
	var base_yields: Dictionary = DISMANTLE_YIELDS.get(
		base_id, WeaponModCatalog.DISMANTLE_YIELDS.get(base_id, DEFAULT_DISMANTLE_YIELDS)
	)
	for id in base_yields.keys():
		out[id] = int(base_yields[id])
	for mod_id in weapon.mods:
		var bonus: Dictionary = MOD_DISMANTLE_BONUS.get(
			mod_id, WeaponModCatalog.MOD_DISMANTLE_BONUS.get(mod_id, {})
		)
		for id in bonus.keys():
			out[id] = int(out.get(id, 0)) + int(bonus[id])
	return out


## Comprova si una arma concreta es pot desmuntar.
static func check_dismantle_at(index: int) -> Dictionary:
	var stack := GameState.inventory.stack_at(index)
	if stack.is_empty():
		return _fail("Aquesta arma ja no és a l'inventari.")
	var weapon: ItemDef = stack.get("def", null) as ItemDef
	if weapon == null or not weapon.is_weapon():
		return _fail("Aquest objecte no és una arma.")
	var skill := skill_for_weapon(weapon_base_id(weapon))
	var required := DISMANTLE_SKILL_REQUIRED
	var skill_value := _skill_value(skill)
	var skill_ok := skill_value >= required
	var yields := dismantle_yields(weapon)
	var inv := GameState.inventory
	var weight_after := inv.total_weight() - weapon.weight + _materials_weight(yields)
	var room_ok := weight_after <= inv.max_weight + 0.0001
	var reason := ""
	if not skill_ok:
		reason = "Necessites %s %d (en tens %d)." % [
			Attribute.display_name(skill), required, skill_value,
		]
	elif not room_ok:
		reason = "No tens prou espai a l'inventari."
	return {
		"ok": skill_ok and room_ok,
		"reason": reason,
		"kind": "dismantle",
		"id": weapon.id,
		"index": index,
		"def": weapon,
		"yields": yields,
		"skill": skill,
		"skill_name": Attribute.display_name(skill),
		"skill_value": skill_value,
		"skill_required": required,
		"skill_ok": skill_ok,
		"materials": {},
		"material_rows": [],
		"materials_ok": true,
		"room_ok": room_ok,
	}


## Desmunta una arma concreta i afegeix els materials a l'inventari. Retorna
## {ok, yields, reason}. És atòmic.
static func dismantle_at(index: int) -> Dictionary:
	var check := check_dismantle_at(index)
	if not bool(check.get("ok", false)):
		return {
			"ok": false,
			"reason": String(check.get("reason", "No s'ha pogut desmuntar l'arma.")),
		}
	var weapon: ItemDef = check.get("def", null) as ItemDef
	var yields: Dictionary = check.get("yields", {})
	var inv := GameState.inventory
	var stack := inv.stack_at(index)
	var durability := float(stack.get("durability", weapon.max_durability))
	if not inv.remove_at(index, 1):
		return {"ok": false, "reason": "Aquesta arma ja no és a l'inventari."}
	var added: Dictionary = {}
	for id in yields.keys():
		var def := ItemDB.by_id(StringName(id))
		if def == null:
			continue
		var count := int(yields[id])
		if inv.add_item(def, count):
			added[id] = count
		else:
			for added_id in added.keys():
				inv.remove_item(StringName(added_id), int(added[added_id]))
			inv.force_add_item(weapon, 1, durability)
			return {"ok": false, "reason": "No tens prou espai a l'inventari."}
	return {"ok": true, "yields": yields, "reason": ""}


# --- Reparació d'armes -------------------------------------------------------

## Comprova si una arma concreta de l'inventari es pot reparar. La durabilitat
## actual és per pila, així que es treballa amb l'índex de la pila.
##
## Les armes de Rovell només necessiten matèries primeres; la resta consumeixen
## un Kit de reparació (`WeaponDurability.repair_materials`). Reparar no
## requereix cap habilitat (ni Mecànica ni Electrònica).
static func check_repair_at(index: int) -> Dictionary:
	var inv := GameState.inventory
	var stack := inv.stack_at(index)
	if stack.is_empty():
		return _fail("Aquesta arma ja no és a l'inventari.")
	var def: ItemDef = stack.get("def", null) as ItemDef
	if def == null or not def.is_durable():
		return _fail("Aquest objecte no es pot reparar.")
	var current := float(stack.get("durability", def.max_durability))
	if current >= def.max_durability - 0.0001:
		return _fail("Aquesta arma ja està en bon estat.")
	var materials := WeaponDurability.repair_materials(def)
	var rows := material_rows(materials)
	var materials_ok := true
	for row in rows:
		if not bool(row.ok):
			materials_ok = false
			break
	var missing := _missing_materials(materials)
	var reason := ""
	if not materials_ok:
		reason = "Et falten materials: " + _missing_text(missing) + "."
	return {
		"ok": materials_ok,
		"reason": reason,
		"kind": "repair",
		"id": def.id,
		"index": index,
		"def": def,
		"output_def": def,
		"output_count": 1,
		"current_durability": current,
		"max_durability": def.max_durability,
		"uses_kit": WeaponDurability.uses_kit(def),
		"materials": materials,
		"material_rows": rows,
		"materials_ok": materials_ok,
		"missing": missing,
		"room_ok": true,
	}


## Planifica REPARAR-HO TOT: armes que es poden reparar ara mateix i el cost
## total agregat per material, sense tocar encara l'inventari.
static func repair_all_plan() -> Dictionary:
	var entries: Array = []
	var costs: Dictionary = {}
	var stacks := GameState.inventory.stacks()
	var available := {}
	for stack in stacks:
		var item_def: ItemDef = stack.get("def", null) as ItemDef
		if item_def != null:
			available[item_def.id] = int(available.get(item_def.id, 0)) + int(stack.get("count", 0))
	for index in range(stacks.size()):
		var check := check_repair_at(index)
		if not bool(check.get("ok", false)):
			continue
		var def: ItemDef = check.get("def", null) as ItemDef
		if def == null:
			continue
		var materials: Dictionary = check.get("materials", {})
		var affordable := true
		for id in materials.keys():
			var item_id := StringName(id)
			if int(available.get(item_id, 0)) < int(materials[id]):
				affordable = false
				break
		if not affordable:
			continue
		for id in materials.keys():
			var item_id := StringName(id)
			available[item_id] = int(available.get(item_id, 0)) - int(materials[id])
			costs[item_id] = int(costs.get(item_id, 0)) + int(materials[id])
		entries.append({
			"index": index,
			"def": def,
			"materials": materials.duplicate(true),
			"uses_kit": bool(check.get("uses_kit", false)),
		})
	return {"entries": entries, "costs": costs, "count": entries.size()}


## Text llegible del cost agregat d'una reparació massiva.
static func repair_all_cost_text(costs: Dictionary) -> String:
	if costs.is_empty():
		return "Sense cost"
	var parts: Array[String] = []
	for id in costs.keys():
		var def := ItemDB.by_id(StringName(id))
		var name := def.display_name if def != null else String(id)
		parts.append("%d × %s" % [int(costs[id]), name])
	return " · ".join(parts)


## Repara totes les armes que es puguin pagar i retorna quantes n'ha reparat.
static func repair_all() -> int:
	var repaired := 0
	for _i in range(200):
		var stacks := GameState.inventory.stacks()
		var done := false
		for index in range(stacks.size()):
			var check := check_repair_at(index)
			if bool(check.get("ok", false)) and repair_at(index):
				repaired += 1
				done = true
				break
		if not done:
			break
	return repaired


## Repara una arma de l'inventari: la deixa a durabilitat màxima i consumeix
## els materials o el kit que li toquen. Retorna cert si s'ha pogut fer.
static func repair_at(index: int) -> bool:
	var check := check_repair_at(index)
	if not bool(check.get("ok", false)):
		return false
	var def: ItemDef = check.get("def", null) as ItemDef
	if def == null:
		return false
	var inv := GameState.inventory
	var previous := float(check.get("current_durability", def.max_durability))
	var materials: Dictionary = check.get("materials", {})
	# Reparem primer la pila: si després fallés algun material, la tornem a
	# deixar com era. Així l'operació no regala reparacions.
	if inv.set_durability_at(index, def.max_durability) < 0.0:
		return false
	for id in materials.keys():
		if not inv.remove_item(StringName(id), int(materials[id])):
			inv.set_durability_at(index, previous)
			return false
	return true


# --- Internes ----------------------------------------------------------------

static func _consume_materials(materials: Dictionary, inv: Inventory) -> void:
	for id in materials.keys():
		inv.remove_item(StringName(id), int(materials[id]))


## Consumeix materials i retorna {ok, consumed}. Si en falta algun, restaura
## els que ja s'havien consumit.
static func _consume_materials_checked(materials: Dictionary, inv: Inventory) -> Dictionary:
	var consumed: Dictionary = {}
	for id in materials.keys():
		var count := int(materials[id])
		if inv.remove_item(StringName(id), count):
			consumed[id] = count
			continue
		for consumed_id in consumed.keys():
			var def := ItemDB.by_id(StringName(consumed_id))
			if def != null:
				inv.force_add_item(def, int(consumed[consumed_id]))
		return {"ok": false, "consumed": {}}
	return {"ok": true, "consumed": consumed}


static func _restore_materials(materials: Dictionary, inv: Inventory) -> void:
	for id in materials.keys():
		var def := ItemDB.by_id(StringName(id))
		if def != null:
			inv.force_add_item(def, int(materials[id]))


static func _fail(reason: String) -> Dictionary:
	return {
		"ok": false,
		"reason": reason,
		"material_rows": [],
		"materials_ok": false,
		"skill_ok": false,
		"room_ok": false,
	}
