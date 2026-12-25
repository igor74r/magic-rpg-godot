# Deterministic equipment rarity, stat scaling and affix generation.
# Mirrors data/items.js and systems/inventory.js. Seed is the browser's [0, 1] random seed.
class_name WorldLootGenerator
extends RefCounted

const RARITIES := {
	"common": {"weight":60.0,"range":[1,5],"mods":0,"scale":1.0},
	"uncommon": {"weight":25.0,"range":[6,15],"mods":1,"scale":1.0},
	"rare": {"weight":10.0,"range":[16,30],"mods":2,"scale":1.1},
	"epic": {"weight":4.0,"range":[31,55],"mods":3,"scale":1.25},
	"legendary": {"weight":0.9,"range":[56,90],"mods":4,"scale":1.5},
	"mythic": {"weight":0.1,"range":[91,150],"mods":5,"scale":1.8}
}
const EQUIPMENT_TYPES := ["weapon","head","helmet","shoulders","chest","armor","gloves","bracers","wrists","legs","greaves","boots","shield","offhand","ring","amulet","seal","cloak","back"]
const PERCENT_STATS := ["dodgeChance","blockChance","blockPower","critChance"]
const SCALE_STATS := ["attack","magic","defense","armor","dex","armorPen"]
const AFFIXES := [
	{"id":"keen","name":"Острокованный","types":["weapon"],"bonus":{"attack":2,"armorPen":1}},
	{"id":"arcane","name":"Чародейский","types":["weapon"],"bonus":{"magic":2,"critChance":0.01}},
	{"id":"piercing","name":"Пробивающий","types":["weapon"],"bonus":{"armorPen":2}},
	{"id":"precise","name":"Меткий","types":["weapon","ring","amulet"],"bonus":{"critChance":0.02,"dex":1}},
	{"id":"balanced","name":"Сбалансированный","types":["weapon"],"bonus":{"attack":1,"dex":2}},
	{"id":"warded","name":"Защищённый","types":["head","shoulders","chest","cloak","gloves","legs","boots","shield","amulet"],"bonus":{"defense":2,"blockPower":0.02}},
	{"id":"swift","name":"Стремительный","types":["head","shoulders","chest","cloak","gloves","legs","boots","shield","ring","amulet"],"bonus":{"dex":2,"dodgeChance":0.02}},
	{"id":"fortified","name":"Укреплённый","types":["head","shoulders","chest","cloak","gloves","legs","boots","shield","amulet"],"bonus":{"defense":3,"blockChance":0.01}},
	{"id":"vigilant","name":"Бдительный","types":["head","shoulders","chest","cloak","gloves","legs","boots","shield","ring","amulet"],"bonus":{"critChance":0.01,"blockChance":0.01}},
	{"id":"resolute","name":"Непоколебимый","types":["head","shoulders","chest","cloak","gloves","legs","boots","shield","ring","amulet"],"bonus":{"defense":1,"blockPower":0.04}},
	{"id":"focused","name":"Сосредоточенный","types":["weapon","ring","amulet"],"bonus":{"magic":1,"critChance":0.01}}
]

static func is_equipment(item: Dictionary) -> bool:
	return str(item.get("type","")) in EQUIPMENT_TYPES

static func _next_float(state: Array) -> float:
	var value := int(state[0]) & 0xffffffff
	value = (value ^ ((value << 13) & 0xffffffff)) & 0xffffffff
	value = (value ^ (value >> 17)) & 0xffffffff
	value = (value ^ ((value << 5) & 0xffffffff)) & 0xffffffff
	state[0] = value if value != 0 else 1
	return float(value) / 4294967296.0

static func create_state(seed: float) -> Array:
	var normalized := clampf(seed, 0.0, 1.0)
	var value := int(floor(normalized * 4294967295.0)) & 0xffffffff
	return [value if value != 0 else 1]

static func _roll_rarity(state: Array, allow_mythic: bool, player: Dictionary, is_rift: bool) -> String:
	var keys := ["common","uncommon","rare","epic","legendary"]
	if allow_mythic:
		keys.append("mythic")
	var cleared: Array = player.get("riftClearedLocations",[]) if player.get("riftClearedLocations",[]) is Array else []
	var unique_cleared := {}
	for location in cleared:
		unique_cleared[str(location)] = true
	var tier_bonus := minf(0.30, unique_cleared.size() * 0.10) if is_rift else 0.0
	var total := 0.0
	for key in keys:
		var weight := float(RARITIES[key].weight)
		if int(RARITIES[key].range[0]) >= 31:
			weight *= 1.0 + tier_bonus
		total += weight
	var roll := _next_float(state) * total
	for key in keys:
		var weight := float(RARITIES[key].weight)
		if int(RARITIES[key].range[0]) >= 31:
			weight *= 1.0 + tier_bonus
		roll -= weight
		if roll < 0.0:
			return key
	return "common"

static func _scale_bonus(base_bonus: Dictionary, rarity: String, state: Array) -> Dictionary:
	var bonus := base_bonus.duplicate(true)
	var range_values: Array = RARITIES[rarity].range
	var keys: Array[String] = []
	var total := 0.0
	for key in bonus:
		if str(key) in SCALE_STATS and (bonus[key] is int or bonus[key] is float) and is_finite(float(bonus[key])) and float(bonus[key]) > 0.0:
			keys.append(str(key))
			total += float(bonus[key])
	if total <= 0.0 or keys.is_empty():
		return bonus
	var target := int(range_values[0]) + int(floor(_next_float(state) * (int(range_values[1]) - int(range_values[0]) + 1)))
	var parts: Array[Dictionary] = []
	var allocated := 0
	for key in keys:
		var exact := float(bonus[key]) / total * target
		var value := int(floor(exact))
		parts.append({"key":key,"value":value,"fraction":exact-value})
		allocated += value
	# JavaScript Array.sort is stable: equal fractional remainders retain
	# the original Object.keys order. Select explicitly so Godot's sort
	# implementation cannot reorder ties.
	var remainder := target - allocated
	for _allocation in range(mini(remainder, parts.size())):
		var best_index := -1
		for part_index in range(parts.size()):
			if best_index < 0 or float(parts[part_index].fraction) > float(parts[best_index].fraction):
				best_index = part_index
		if best_index >= 0:
			parts[best_index].value = int(parts[best_index].value) + 1
			parts[best_index].fraction = -1.0
	for part in parts:
		bonus[str(part.key)] = int(part.value)
	return bonus

static func _roll_affixes(item_type: String, rarity: String, state: Array) -> Array:
	var count := int(RARITIES[rarity].mods)
	var pool: Array[Dictionary] = []
	for affix in AFFIXES:
		if item_type in affix.types:
			pool.append(affix)
	var selected: Array[Dictionary] = []
	while selected.size() < count and selected.size() < pool.size():
		var index := mini(int(floor(_next_float(state) * pool.size())),pool.size()-1)
		var candidate: Dictionary = pool[index]
		var duplicate := false
		for chosen in selected:
			if str(chosen.id) == str(candidate.id):
				duplicate = true
				break
		if duplicate:
			var replacement: Dictionary = {}
			for fallback_affix in pool:
				var already_selected := false
				for chosen_affix in selected:
					if str(chosen_affix.id) == str(fallback_affix.id):
						already_selected = true
						break
				if not already_selected:
					replacement = fallback_affix
					break
			if not replacement.is_empty():
				candidate = replacement
		selected.append(candidate)
	var result: Array = []
	var scale := float(RARITIES[rarity].scale)
	for affix in selected:
		var scaled: Dictionary = {}
		for key in affix.bonus:
			var value := float(affix.bonus[key]) * scale
			scaled[key] = snappedf(value,0.001) if str(key) in PERCENT_STATS else int(round(value))
		result.append({"id":affix.id,"name":affix.name,"bonus":scaled})
	return result

static func generate_with_state(item: Dictionary, state: Array, allow_mythic: bool = false, player: Dictionary = {}, is_rift: bool = false, forced_rarity: String = "", seed: float = -1.0) -> Dictionary:
	if item.is_empty() or not is_equipment(item) or state.is_empty():
		return {}
	var rarity := forced_rarity if not forced_rarity.is_empty() else _roll_rarity(state,allow_mythic,player,is_rift)
	if not RARITIES.has(rarity) or (rarity == "mythic" and not allow_mythic):
		return {}
	var bonus := _scale_bonus(item.get("bonus",{}),rarity,state)
	var affixes := _roll_affixes(str(item.get("type","")),rarity,state)
	for affix in affixes:
		for key in affix.bonus:
			bonus[key] = float(bonus.get(key,0)) + float(affix.bonus[key])
	return {"rarity":rarity,"bonus":bonus,"affixes":affixes,"seed":seed,"allowMythic":allow_mythic}

static func generate(item: Dictionary, seed: float, allow_mythic: bool = false, player: Dictionary = {}, is_rift: bool = false, forced_rarity: String = "") -> Dictionary:
	if not is_finite(seed) or seed < 0.0 or seed > 1.0:
		return {}
	var state := create_state(seed)
	return generate_with_state(item,state,allow_mythic,player,is_rift,forced_rarity,seed)
