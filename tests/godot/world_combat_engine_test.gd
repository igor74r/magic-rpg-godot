extends SceneTree

const Combat = preload("res://godot/scripts/world_combat_engine.gd")
const WorldState = preload("res://godot/scripts/world_state.gd")
const ClassCatalog = preload("res://godot/scripts/world_class_catalog.gd")
const RandomScript = preload("res://godot/scripts/world_random.gd")

func _seed_without_enemy_avoidance(seed_hint: int, persistent_id: String, hero: Dictionary) -> int:
	var defense: Dictionary = Combat._combat_defense_stats(hero)
	for candidate in range(maxi(1, seed_hint), maxi(1, seed_hint) + 10000):
		var rng := RandomScript.new(RandomScript.derive_seed([candidate, "combat-defense", persistent_id, 1]))
		if rng.next_float() >= float(defense.get("dodgeChance", 0.0)) and rng.next_float() >= float(defense.get("blockChance", 0.0)):
			return candidate
	return seed_hint

func _seed_without_critical(seed_hint: int, persistent_id: String, hero: Dictionary) -> int:
	var chance := Combat.critical_chance(hero)
	for candidate in range(maxi(1, seed_hint), maxi(1, seed_hint) + 10000):
		var rng := RandomScript.new(RandomScript.derive_seed([candidate, "combat-crit", persistent_id, 0]))
		if rng.next_float() >= chance:
			return candidate
	return seed_hint

func _initialize() -> void:
	var failures: Array[String] = []
	if Combat.mitigate_incoming_damage(100.0, 20.0) != 76 or Combat.mitigate_incoming_damage(100.0, 0.0) != 100 or Combat.mitigate_incoming_damage(100.0, -20.0) != 100:
		failures.append("incoming damage mitigation must match the browser 100 / (100 + defense * 1.5) formula and clamp negative defense")
	var rarity_hero := {"inventory":[{"id":"root-fiber","qty":2}]}
	if not Combat.add_item(rarity_hero,"root-fiber",1,"rare") or rarity_hero.inventory.size()!=1 or int(rarity_hero.inventory[0].get("qty",0))!=3 or rarity_hero.inventory[0].has("rarity"):
		failures.append("stackable rewards must merge into the plain browser-compatible stack regardless of rarity option")
	if not Combat.add_item(rarity_hero,"root-fiber",2,"rare") or int(rarity_hero.inventory[0].get("qty",0))!=5:
		failures.append("subsequent stackable rewards must continue merging into the same plain stack")
	var unsafe_quantity_hero := {"str":1000000000000000,"inventory":[]}
	if Combat.add_item(unsafe_quantity_hero,"root-fiber",9007199254740992):
		failures.append("inventory grants must reject quantities above JavaScript's safe-integer limit")

	# Inventory capacity mirrors the browser's weight and 30-slot limits.
	var weight_limited_hero := {"str":10,"inventory":[]}
	for index in range(10):
		weight_limited_hero.inventory.append({"id":"ring-wolf-eye","qty":1})
	if Combat.add_item(weight_limited_hero,"root-fiber",1):
		failures.append("item grants must reject additions that exceed carrying weight")
	var slot_limited_hero := {"str":1000,"inventory":[]}
	for index in range(30):
		slot_limited_hero.inventory.append({"id":"ring-wolf-eye","qty":1})
	if Combat.add_item(slot_limited_hero,"ring-quiet-tide",1):
		failures.append("item grants must reject additions beyond the 30 inventory slot limit")
	var quest_capacity_hero := {"str":1,"inventory":[]}
	for index in range(35):
		quest_capacity_hero.inventory.append({"id":"root-fiber","qty":1})
	if not Combat.add_item(quest_capacity_hero,"shard-ice",1):
		failures.append("quest items must remain exempt from inventory capacity restrictions")

	var overflow_hero := {"str":1000,"inventory":[],"pendingLoot":[]}
	for index in range(30):
		overflow_hero.inventory.append({"id":"ring-wolf-eye","qty":1})
	var stored_reward := Combat.add_item_or_store(overflow_hero,"health-potion",2)
	if not bool(stored_reward.get("ok",false)) or not bool(stored_reward.get("stored",false)) or overflow_hero.pendingLoot.size()!=1 or int(overflow_hero.pendingLoot[0].get("qty",0))!=2:
		failures.append("overflow rewards must be preserved in pending loot instead of disappearing")
	var blocked_claim := Combat.claim_pending_loot(overflow_hero,0)
	if bool(blocked_claim.get("ok",true)) or overflow_hero.pendingLoot.size()!=1:
		failures.append("pending rewards must remain claimable when inventory capacity is still full")
	overflow_hero.inventory.clear()
	var successful_claim := Combat.claim_pending_loot(overflow_hero,0)
	if not bool(successful_claim.get("ok",false)) or not overflow_hero.pendingLoot.is_empty() or overflow_hero.inventory.size()!=1 or int(overflow_hero.inventory[0].get("qty",0))!=2:
		failures.append("pending rewards must transfer into inventory exactly once when capacity becomes available")

	# Pending reward quantities follow JavaScript safe-integer rules, including integral floats.
	var float_pending := {"str":1000,"inventory":[],"pendingLoot":[{"id":"iron-sword","qty":2.0,"rarity":"rare","seed":0.12345,"allowMythic":true,"isRift":true}]}
	var float_claim := Combat.claim_pending_loot(float_pending,0)
	if not bool(float_claim.get("ok",false)) or not float_pending.pendingLoot.is_empty() or float_pending.inventory.size()!=2 or not is_equal_approx(float(float_pending.inventory[0].get("seed",-1)),0.12345) or str(float_pending.inventory[0].get("rarity",""))!="rare" or str(float_pending.inventory[1].get("rarity",""))!="rare" or not bool(float_pending.inventory[0].get("allowMythic",false)):
		failures.append("claiming pending equipment must accept safe integral float quantities and preserve rarity and generation metadata")

	var rift_pending_hero := {"str":1000,"inventory":[],"pendingLoot":[]}
	for index in range(30):
		rift_pending_hero.inventory.append({"id":"ring-wolf-eye","qty":1})
	var rift_stored := Combat.add_item_or_store(rift_pending_hero,"iron-sword",1,"",-1.0,true,true)
	var rift_seed := float(rift_pending_hero.pendingLoot[0].get("seed",-1)) if rift_pending_hero.pendingLoot.size()==1 else -1.0
	if not bool(rift_stored.get("stored",false)) or not bool(rift_pending_hero.pendingLoot[0].get("allowMythic",false)) or not bool(rift_pending_hero.pendingLoot[0].get("isRift",false)) or not is_finite(rift_seed) or rift_seed < 0.0 or rift_seed > 1.0:
		failures.append("deferred boss Rift equipment must retain its mythic authorization, Rift weighting context and valid seed")
	rift_pending_hero.inventory.clear()
	var rift_claim := Combat.claim_pending_loot(rift_pending_hero,0)
	if not bool(rift_claim.get("ok",false)) or rift_pending_hero.inventory.size()!=1 or not bool(rift_pending_hero.inventory[0].get("allowMythic",false)) or not is_equal_approx(float(rift_pending_hero.inventory[0].get("seed",-1)),rift_seed):
		failures.append("claiming deferred boss Rift equipment must use its preserved generation permissions")
	for invalid_quantity in ["2",true,1.5,-1,9007199254740992]:
		var invalid_pending := {"str":1000,"inventory":[],"pendingLoot":[{"id":"iron-sword","qty":invalid_quantity}]}
		var invalid_claim := Combat.claim_pending_loot(invalid_pending,0)
		if bool(invalid_claim.get("ok",true)) or invalid_pending.pendingLoot.size()!=1 or not invalid_pending.inventory.is_empty():
			failures.append("pending rewards must reject malformed or unsafe quantities without mutation")
			break
	var malformed_seed := {"str":1000,"inventory":[],"pendingLoot":[{"id":"iron-sword","qty":1,"seed":1.5}]}
	var malformed_seed_claim := Combat.claim_pending_loot(malformed_seed,0)
	if bool(malformed_seed_claim.get("ok",true)) or malformed_seed.pendingLoot.size()!=1:
		failures.append("pending rewards must reject malformed generation seeds without losing the reward")

	# Seeded xorshift values must exactly match systems/inventory.js createSeededRandom.
	var parity_rng := WorldLootGenerator.create_state(0.314159)
	if not is_equal_approx(WorldLootGenerator._next_float(parity_rng),0.18462002417072654) or not is_equal_approx(WorldLootGenerator._next_float(parity_rng),0.6541682125534862):
		failures.append("equipment seed initialization and xorshift stream must match the browser's seeded random generator")
	# Browser's stable remainder allocation preserves source stat-key order on ties.
	var tied_bonus := WorldLootGenerator._scale_bonus({"attack":1,"defense":1},"common",WorldLootGenerator.create_state(0.314159))
	if int(tied_bonus.get("attack",0)) != 1 or int(tied_bonus.get("defense",0)) != 0:
		failures.append("equal stat-allocation remainders must preserve browser Object.keys order")
	# Equipment generation must be reproducible and obey rarity/affix tiers.
	var generated_item := WorldLootGenerator.generate(preload("res://godot/scripts/world_item_catalog.gd").get_item("iron-sword"),0.25,false,{},false,"legendary")
	var repeated_item := WorldLootGenerator.generate(preload("res://godot/scripts/world_item_catalog.gd").get_item("iron-sword"),0.25,false,{},false,"legendary")
	if generated_item.is_empty() or generated_item.rarity != "legendary" or generated_item.affixes.size()!=4 or generated_item.bonus.attack < 1 or generated_item != repeated_item:
		failures.append("equipment rarity, scaled stats and affixes must be deterministic for a fixed seed")
	var bundled_seed := 0.314159
	var bundled_state := WorldLootGenerator.create_state(bundled_seed)
	var expected_bundle_first := WorldLootGenerator.generate_with_state(preload("res://godot/scripts/world_item_catalog.gd").get_item("iron-sword"),bundled_state,false,{},false,"rare",bundled_seed)
	var expected_bundle_second := WorldLootGenerator.generate_with_state(preload("res://godot/scripts/world_item_catalog.gd").get_item("iron-sword"),bundled_state,false,{},false,"rare",bundled_seed)
	var bundled_hero := {"str":1000,"inventory":[]}
	if not Combat.add_item(bundled_hero,"iron-sword",2,"rare",bundled_seed) or bundled_hero.inventory.size()!=2 or bundled_hero.inventory[0].get("affixes",[])!=expected_bundle_first.affixes or bundled_hero.inventory[1].get("affixes",[])!=expected_bundle_second.affixes or bundled_hero.inventory[0].get("bonus",{})!=expected_bundle_first.bonus or bundled_hero.inventory[1].get("bonus",{})!=expected_bundle_second.bonus:
		failures.append("multi-equipment grants must consume one continuous seeded random stream like the browser")
	var mythic_blocked := WorldLootGenerator.generate(preload("res://godot/scripts/world_item_catalog.gd").get_item("iron-sword"),0.99999,false,{},false,"mythic")
	var mythic_allowed := WorldLootGenerator.generate(preload("res://godot/scripts/world_item_catalog.gd").get_item("iron-sword"),0.99999,true,{},false,"mythic")
	if not mythic_blocked.is_empty() or mythic_allowed.is_empty() or mythic_allowed.rarity != "mythic" or mythic_allowed.affixes.size()!=5:
		failures.append("mythic equipment must require explicit boss-authorized permission and receive five affixes")
	var generated_hero := {"str":100,"inventory":[],"pendingLoot":[]}
	var generated_result := Combat.add_item_or_store(generated_hero,"iron-sword",1,"",-1.0,true)
	if not bool(generated_result.get("ok",false)) or generated_hero.inventory.size()!=1 or not WorldLootGenerator.RARITIES.has(str(generated_hero.inventory[0].get("rarity",""))) or not (generated_hero.inventory[0].get("affixes",[]) is Array):
		failures.append("equipment grants must create a rarity-bearing item instance with generated affix metadata")

	if Combat.progression_exp_next(1) != 125 or Combat.progression_exp_next(11) != 259 or Combat.progression_exp_next(21) != 269 or Combat.progression_exp_next(31) != 369 or Combat.progression_exp_next(41) != 535 or Combat.progression_exp_next(51) != int(floor(535.0 * pow(51.0 / 50.0, 1.5))):
		failures.append("native XP thresholds must match browser progression bands")
	var progression_hero := {"class":"warrior","level":1,"exp":0,"expNext":125,"maxHp":170,"maxMp":100,"hp":170,"mp":100,"attack":22,"defense":16,"str":18,"int":4,"wis":7,"con":16,"dex":6,"statPoints":0,"passivePoints":0,"luck":5.0}
	if Combat._grant_experience(progression_hero, 125) != 1 or int(progression_hero.level) != 2 or int(progression_hero.statPoints) != 1 or int(progression_hero.passivePoints) != 1 or int(progression_hero.maxHp) != 184 or int(progression_hero.str) != 20 or int(progression_hero.con) != 17 or int(progression_hero.dex) != 7:
		failures.append("warrior level-up must apply browser XP threshold, class growth and points")
	var mage_growth := {"class":"mage","level":1,"exp":0,"expNext":125,"maxHp":105,"maxMp":180,"hp":105,"mp":100,"attack":12,"defense":7,"str":4,"int":20,"wis":14,"con":7,"dex":8,"statPoints":0,"passivePoints":0,"luck":5.0}
	if Combat._grant_experience(mage_growth, 125) != 1 or int(mage_growth.int) != 22 or int(mage_growth.wis) != 15 or int(mage_growth.con) != 8 or int(mage_growth.maxMp) != 193 or int(mage_growth.mp) != 193:
		failures.append("mage level-up must grow intelligence, wisdom, constitution and restore mana")
	var archer_growth := {"class":"archer","level":1,"exp":0,"expNext":125,"maxHp":125,"maxMp":100,"hp":125,"mp":50,"attack":20,"defense":10,"str":12,"int":7,"wis":9,"con":10,"dex":18,"statPoints":0,"passivePoints":0,"luck":5.0}
	if Combat._grant_experience(archer_growth, 125) != 1 or int(archer_growth.dex) != 20 or int(archer_growth.str) != 13 or int(archer_growth.con) != 11 or int(archer_growth.maxHp) != 135:
		failures.append("archer level-up must grow dexterity, strength and constitution")
	var class_stats_world := WorldState.create(990)
	Combat.select_class(class_stats_world, "mage")
	if int(class_stats_world.hero.str) != 4 or int(class_stats_world.hero.int) != 20 or int(class_stats_world.hero.wis) != 14 or int(class_stats_world.hero.con) != 7 or int(class_stats_world.hero.dex) != 8 or Combat.effective_stat(class_stats_world.hero, "magic") != 20:
		failures.append("native class attributes and derived magic must match browser class base stats")
	var world := WorldState.create(991)
	world["currentRegionId"] = "forest"
	var hero := Combat.ensure_hero(world)
	var enemy := {"name": "Тестовый гоблин", "persistentId": "enemy-0", "hp": 10, "maxHp": 10, "attack": 1, "defense": 0, "exp": 25, "gold": 15, "boss": false, "dead": false}
	var fight := Combat.begin(enemy)
	var result := Combat.player_attack(world, fight)
	if not result.ok or fight.result != "victory":
		failures.append("player attack must defeat a low-health enemy")
	if int(world.hero.exp) != 25 or int(world.hero.gold) != 5:
		failures.append("victory must award experience and gold")
	if not WorldState.is_enemy_defeated(world, "forest", "enemy-0", 0.0):
		failures.append("regular enemy defeat must be persisted with respawn deadline")
	var hard_respawn_world := WorldState.create(9911)
	hard_respawn_world["difficulty"] = "hard"
	hard_respawn_world["currentRegionId"] = "forest"
	var hard_respawn_enemy := {"name":"Враг","enemyId":"goblin","persistentId":"enemy-hard-respawn","hp":1,"maxHp":1,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":11}
	var hard_respawn_fight := Combat.begin(hard_respawn_enemy)
	Combat.player_attack(hard_respawn_world, hard_respawn_fight)
	var hard_respawn_record: Dictionary = WorldState.get_region_record(hard_respawn_world, "forest")
	if not is_equal_approx(float(hard_respawn_record.get("defeatedEnemies", {}).get("enemy-hard-respawn", -1.0)), 1.0):
		failures.append("hard difficulty must persist a sixty-second respawn deadline in world-clock minutes")
	var boss := {"name": "Босс", "persistentId": "boss-test", "hp": 10, "maxHp": 10, "attack": 1, "defense": 0, "exp": 100, "gold": 50, "boss": true, "dead": false}
	var boss_fight := Combat.begin(boss)
	Combat.player_attack(world, boss_fight)
	if not world.regions.forest.defeatedBosses.has("boss-test"):
		failures.append("boss victory must be persisted permanently")
	# Browser parity: class critical chance and catLuck affect real attack damage.
	var crit_hero := {"class":"warrior","level":1,"exp":0,"gold":0,"hp":170,"maxHp":170,"mp":0,"maxMp":100,"str":22,"con":16,"dex":6,"inventory":[],"equipped":{},"buffs":[],"effects":[],"passives":["start"],"talents":[]}
	var base_crit := Combat.critical_chance(crit_hero)
	crit_hero["buffs"] = [{"id":"catLuck","duration":1}]
	var cat_crit := Combat.critical_chance(crit_hero, 0.05)
	if not is_equal_approx(base_crit, 0.086) or not is_equal_approx(cat_crit, 0.136):
		failures.append("warrior critical chance must include browser Dexterity scaling and the cat's five-point bonus")
	var archer_crit_hero := {"class":"archer","dex":18,"passives":["start"],"talents":[],"equipped":{"weapon":{"id":"hunter-bow","bonus":{"attack":9,"dex":2,"critChance":0.03,"armorPen":1},"runes":[]}}}
	if not is_equal_approx(Combat.critical_chance(archer_crit_hero), 0.23):
		failures.append("equipped item base bonuses must be overridden, not double-counted, while Dexterity and critChance both contribute")
	var equipped_stat_hero := {"class":"warrior","str":18,"int":4,"con":16,"dex":6,"passives":["start"],"talents":[],"equipped":{"weapon":{"id":"iron-sword","bonus":{"attack":8},"runes":["rune-ember"]}}}
	if Combat.effective_stat(equipped_stat_hero, "attack") != 29:
		failures.append("equipped item bonuses must not be counted twice and rune attack bonuses must be included")
	var equipped_dex_hero := {"class":"archer","str":12,"int":7,"con":10,"dex":18,"passives":["start"],"talents":[],"equipped":{"weapon":{"id":"hunter-bow","bonus":{"attack":9,"dex":2,"critChance":0.03,"armorPen":1},"runes":[]}}}
	if Combat.effective_stat(equipped_dex_hero, "dex") != 20:
		failures.append("equipped Dexterity must contribute to the effective Dexterity stat")
	var forged_armor_hero := {"class":"warrior","con":10,"passives":["start"],"talents":[],"equipped":{"chest":{"id":"leather-armor","bonus":{"armor":5},"forgeLevel":2,"runes":[]}}}
	if Combat.effective_stat(forged_armor_hero, "defense") != 14:
		failures.append("effective defense must include browser armor aliases and the chest forge bonus")
	var aliased_armor_hero := {"class":"warrior","con":10,"passives":["start"],"talents":[],"equipped":{"chest":{"id":"leather-armor","bonus":{"defense":0,"armor":5},"forgeLevel":2,"runes":[]}}}
	if Combat.effective_stat(aliased_armor_hero, "defense") != 14:
		failures.append("a zero defense override must fall back to the non-zero browser armor alias")
	var status_effect_hero := {"class":"warrior","str":18,"con":10,"effects":[{"id":"strength"}],"passives":["start"],"talents":[]}
	if Combat.effective_stat(status_effect_hero, "attack") != 23:
		failures.append("browser strength status effect must add five effective attack points")
	status_effect_hero["effects"] = [{"id":"slow"}]
	if not is_equal_approx(Combat._effect_multiplier(status_effect_hero, "atkMult"), 0.75):
		failures.append("browser slow status effect must apply its 0.75 attack multiplier")
	status_effect_hero["effects"] = [{"id":"defBuff"}]
	if not is_equal_approx(Combat._effect_multiplier(status_effect_hero, "defMult"), 1.5):
		failures.append("browser defense status effect must apply its 1.5 defense multiplier")
	var crit_seed := 1
	var found_cat_roll := false
	for candidate_seed in range(1, 100000):
		var candidate_rng := preload("res://godot/scripts/world_random.gd").new(preload("res://godot/scripts/world_random.gd").derive_seed([candidate_seed, "combat-crit", "cat-crit-test", 0]))
		var candidate_roll := candidate_rng.next_float()
		if candidate_roll >= base_crit and candidate_roll < cat_crit:
			crit_seed = candidate_seed
			found_cat_roll = true
			break
	if not found_cat_roll:
		failures.append("test seed search must find a deterministic roll inside the cat-only critical chance interval")
	else:
		var cat_combat_world := WorldState.create(crit_seed)
		cat_combat_world["hero"] = crit_hero.duplicate(true)
		var cat_enemy := {"name":"Цель для кошачьей удачи","enemyId":"goblin","persistentId":"cat-crit-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":1}
		var cat_fight := Combat.begin(cat_enemy)
		var cat_damage_seed := preload("res://godot/scripts/world_random.gd").derive_seed([crit_seed, "combat-damage", "cat-crit-test", 0])
		var cat_damage_rng := preload("res://godot/scripts/world_random.gd").new(cat_damage_seed)
		var cat_base_damage := Combat.effective_stat(cat_combat_world.hero, "attack") + cat_damage_rng.next_int(5)
		Combat.player_attack(cat_combat_world, cat_fight)
		if int(cat_enemy.hp) != 100 - int(floor(float(cat_base_damage) * 1.5)):
			failures.append("catLuck must affect actual native critical damage, not only persist a marker")
		var cat_finish_enemy := {"name":"Цель завершения кошачьей удачи","persistentId":"cat-luck-consume","hp":1,"maxHp":1,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
		var cat_finish_fight := Combat.begin(cat_finish_enemy)
		Combat.player_attack(cat_combat_world, cat_finish_fight)
		if not cat_combat_world.hero.buffs.is_empty():
			failures.append("catLuck must be consumed after victorious combat")
	var guarded_world := WorldState.create(9912)
	guarded_world["factions"] = {"schemaVersion":1,"reputation":{"hub-guardians":90}}
	var guarded_hero := Combat.ensure_hero(guarded_world)
	guarded_world["seed"] = _seed_without_enemy_avoidance(9912, "enemy-guarded", guarded_hero)
	var guarded_enemy := {"name":"Проверка удара","persistentId":"enemy-guarded","hp":1000,"maxHp":1000,"attack":20,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
	var guarded_fight := Combat.begin(guarded_enemy)
	var guarded_hp_before := int(guarded_hero.hp)
	Combat.player_attack(guarded_world, guarded_fight)
	var guarded_damage := guarded_hp_before - int(guarded_hero.hp)
	var expected_raw := Combat._calculate_incoming_damage(guarded_world, guarded_hero, guarded_enemy, 1)
	var expected_guarded := maxi(1, int(floor(float(expected_raw) * 0.85)))
	if guarded_damage != expected_guarded:
		failures.append("allied Hub Guardians must reduce incoming native combat damage by 15 percent")

	var guarded_ability_world := WorldState.create(99121)
	guarded_ability_world["factions"] = {"schemaVersion":1,"reputation":{"hub-guardians":90}}
	Combat.select_class(guarded_ability_world, "archer")
	var guarded_ability_hero := Combat.ensure_hero(guarded_ability_world)
	guarded_ability_world["seed"] = _seed_without_enemy_avoidance(99121, "enemy-ability-guarded", guarded_ability_hero)
	var guarded_ability_enemy := {"name":"Удар по способности","persistentId":"enemy-ability-guarded","hp":1000,"maxHp":1000,"attack":40,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
	var guarded_ability_fight := Combat.begin(guarded_ability_enemy)
	var guarded_ability_hp := int(guarded_ability_hero.hp)
	Combat.use_ability(guarded_ability_world, guarded_ability_fight, "aimed-shot")
	var ability_raw := Combat._calculate_incoming_damage(guarded_ability_world, guarded_ability_hero, guarded_ability_enemy, 1)
	if guarded_ability_hp - int(guarded_ability_hero.hp) != maxi(1, int(floor(float(ability_raw) * 0.85))):
		failures.append("allied Hub Guardians must reduce counterattacks after damaging abilities")
	var guarded_spell_world := WorldState.create(99122)
	guarded_spell_world["factions"] = {"schemaVersion":1,"reputation":{"hub-guardians":90}}
	guarded_spell_world["hero"] = {"class":"mage","maxHp":105,"hp":105,"maxMp":180,"mp":180,"attack":12,"defense":7,"level":1,"exp":0,"gold":0}
	var guarded_spell_hero := Combat.ensure_hero(guarded_spell_world)
	guarded_spell_world["seed"] = _seed_without_enemy_avoidance(99122, "enemy-spell-guarded", guarded_spell_hero)
	var guarded_spell_enemy := {"name":"Удар по заклинанию","persistentId":"enemy-spell-guarded","hp":1000,"maxHp":1000,"attack":40,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
	var guarded_spell_fight := Combat.begin(guarded_spell_enemy)
	var guarded_spell_hp := int(guarded_spell_hero.hp)
	Combat.cast_spell(guarded_spell_world, guarded_spell_fight, "fireball")
	var spell_raw := Combat._calculate_incoming_damage(guarded_spell_world, guarded_spell_hero, guarded_spell_enemy, 1)
	if guarded_spell_hp - int(guarded_spell_hero.hp) != maxi(1, int(floor(float(spell_raw) * 0.85))):
		failures.append("allied Hub Guardians must reduce counterattacks after damaging spells")
	var strong := {"name": "Сильный враг", "persistentId": "enemy-strong", "hp": 100, "maxHp": 100, "attack": 999, "defense": 0, "exp": 1, "gold": 1, "boss": false, "dead": false}
	var loss_fight := Combat.begin(strong)
	var hp_before := int(world.hero.hp)
	Combat.player_attack(world, loss_fight)
	if loss_fight.result != "defeat" or int(world.hero.hp) != 1 or bool(strong.dead):
		failures.append("defeat must leave enemy alive and hero at one HP")
	# Enemy damage-over-time effects tick after a player action, before the retaliation.
	var dot_world := WorldState.create(11201)
	Combat.select_class(dot_world, "warrior")
	var dot_enemy := {"name":"Горящий враг","enemyId":"goblin","persistentId":"player-action-dot","hp":1000,"maxHp":1000,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":12,"effects":[{"id":"burn","duration":2}]}
	var dot_fight := Combat.begin(dot_enemy)
	Combat.player_attack(dot_world, dot_fight)
	if int(dot_enemy.effects[0].duration) != 1 or int(dot_enemy.hp) >= 1000 - 8:
		failures.append("enemy burn must tick once after a successful player attack before retaliation")
	var poisoned := {"hp": 50, "effects": []}
	Combat.apply_effect(poisoned, "poison")
	var poison_tick := Combat.tick_effects(poisoned)
	if int(poison_tick.damage) != 5 or poisoned.effects[0].duration != 2:
		failures.append("poison must damage and decrement duration")
	var phase_enemy := {"name":"Теневой маг","enemyId":"shadow-mage","persistentId":"phase-boss","hp":40,"maxHp":100,"attack":30,"defense":0,"exp":1,"gold":1,"boss":true,"dead":false,"phases":[{"atHp":0.5,"atkMult":1.4,"msg":"Босс ярится!","specialEvery":1}],"special":{"type":"snipe","every":3,"mult":1.8,"name":"Тёмная стрела","effect":"burn"}}
	var phase_messages := Combat._update_boss_phase(phase_enemy)
	if int(phase_enemy.get("phase",0)) != 1 or float(phase_enemy.get("phaseAttackMult",1.0)) != 1.4 or int(phase_enemy.get("phaseSpecialEvery",0)) != 1 or phase_messages.is_empty():
		failures.append("boss phase transition must update attack and special cadence")
	var modifier_world := WorldState.create(9901)
	var modifier_hero := Combat.ensure_hero(modifier_world)
	modifier_world["seed"] = _seed_without_enemy_avoidance(9901, "enemy-vamp", modifier_hero)
	var vamp_enemy := {"name":"Вампир","persistentId":"enemy-vamp","hp":40,"maxHp":100,"attack":10,"defense":0,"exp":1,"gold":1,"boss":false,"dead":false,"modifierEffect":"vampiric"}
	var vamp_fight := Combat.begin(vamp_enemy)
	var vamp_before := int(vamp_enemy.hp)
	Combat.player_attack(modifier_world, vamp_fight)
	if not str(vamp_fight.get("log", "")).contains("Вампирский враг поглощает") or str(vamp_fight.get("log", "")).contains("поглощает 0 HP"):
		failures.append("vampiric modifier must restore enemy health after its counterattack")
	modifier_world["seed"] = _seed_without_enemy_avoidance(9902, "enemy-regen", modifier_hero)
	var regen_enemy := {"name":"Страж регенерации","persistentId":"enemy-regen","hp":40,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":1,"boss":false,"dead":false,"modifierEffect":"regenerate"}
	var regen_fight := Combat.begin(regen_enemy)
	Combat.player_attack(modifier_world, regen_fight)
	if not str(regen_fight.get("log", "")).contains("Враг восстанавливает 5 HP"):
		failures.append("regenerating modifier must restore enemy health each turn")
	var poison_enemy := {"name":"Ядовитый","persistentId":"enemy-poison","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":1,"boss":false,"dead":false,"modifierEffect":"poison"}
	var poison_fight := Combat.begin(poison_enemy)
	Combat.player_attack(modifier_world, poison_fight)
	if not modifier_world.hero.effects.any(func(effect): return str(effect.get("id","")) == "poison"):
		failures.append("poisonous modifier must apply a poison status")
	var special_enemy := {"name":"Шаман","persistentId":"enemy-shaman","hp":100,"maxHp":100,"attack":10,"defense":0,"exp":1,"gold":1,"boss":false,"dead":false,"special":{"type":"snipe","every":1,"mult":2.0,"name":"Ядовитые споры","effect":"poison"}}
	var special_fight := Combat.begin(special_enemy)
	var special_result := Combat.player_attack(world, special_fight)
	if not special_result.ok or not str(special_result.message).contains("Особый приём") or world.hero.effects.is_empty():
		failures.append("enemy special attack must apply its status effect")
	var mage_world := WorldState.create(992)
	mage_world["hero"] = {"class":"mage","maxHp":105,"hp":105,"maxMp":180,"mp":180,"attack":12,"defense":7,"level":1,"exp":0,"gold":0}
	var mage := Combat.ensure_hero(mage_world)
	mage_world["seed"] = _seed_without_critical(992, "enemy-spell", mage)
	var spell_enemy := {"name":"Тестовый враг","persistentId":"enemy-spell","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":1,"boss":false,"dead":false}
	var spell_fight := Combat.begin(spell_enemy)
	var spell_result := Combat.cast_spell(mage_world, spell_fight, "fireball")
	var expected_fireball_damage := int(floor(25.0 + floor(float(Combat.effective_stat(mage_world.hero, "magic")) / 2.0)))
	if not spell_result.ok or int(mage_world.hero.mp) != 165 or int(spell_enemy.hp) != 100 - expected_fireball_damage - 8:
		failures.append("fireball damage must add half effective Intelligence, matching the browser formula, and spend mana")
	var spell_crit_world := WorldState.create(9921)
	Combat.select_class(spell_crit_world, "mage")
	var spell_crit_chance := Combat.critical_chance(spell_crit_world.hero)
	var spell_crit_seed := 1
	var spell_crit_found := false
	for candidate_seed in range(1, 100000):
		var candidate_rng := preload("res://godot/scripts/world_random.gd").new(preload("res://godot/scripts/world_random.gd").derive_seed([candidate_seed, "combat-crit", "spell-crit-test", 0]))
		if candidate_rng.next_float() < spell_crit_chance:
			spell_crit_seed = candidate_seed
			spell_crit_found = true
			break
	if not spell_crit_found:
		failures.append("test seed search must find a deterministic spell critical roll")
	else:
		spell_crit_world["seed"] = spell_crit_seed
		var spell_crit_enemy := {"name":"Цель критического заклинания","persistentId":"spell-crit-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
		var spell_crit_fight := Combat.begin(spell_crit_enemy)
		var spell_crit_result := Combat.cast_spell(spell_crit_world, spell_crit_fight, "fireball")
		var expected_critical_spell_damage := int(floor(float(25 + floor(float(Combat.effective_stat(spell_crit_world.hero, "magic")) / 2.0)) * 1.5))
		if not spell_crit_result.ok or int(spell_crit_enemy.hp) != 100 - expected_critical_spell_damage - 8 or not str(spell_crit_result.message).contains("КРИТ!"):
			failures.append("native damaging spells must use browser-compatible critical chance and critical damage")
	var reaction_world := WorldState.create(9922)
	Combat.select_class(reaction_world, "mage")
	var reaction_enemy := {"name":"Замедлённая цель","persistentId":"spell-fire-reaction","enemyId":"goblin","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"effects":[{"id":"slow","duration":2}]}
	var reaction_fight := Combat.begin(reaction_enemy)
	var reaction_result := Combat.cast_spell(reaction_world,reaction_fight,"fireball")
	if not reaction_result.ok or Combat._has_effect(reaction_enemy,"slow"):
		failures.append("fire spells must consume slow through the browser-compatible elemental reaction")
	var weakness_world := WorldState.create(9923)
	Combat.select_class(weakness_world, "mage")
	weakness_world["seed"] = _seed_without_critical(9923, "spell-weakness", weakness_world.hero)
	var weakness_enemy := {"name":"Скелет","persistentId":"spell-weakness","enemyId":"skeleton","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
	var weakness_fight := Combat.begin(weakness_enemy)
	var weakness_result := Combat.cast_spell(weakness_world,weakness_fight,"fireball")
	var expected_weakness_damage := int(floor(float(25 + floor(float(Combat.effective_stat(weakness_world.hero, "magic")) / 2.0)) * Combat.enemy_damage_multiplier(weakness_enemy, "magic")))
	if not weakness_result.ok or int(weakness_enemy.hp) != 100 - expected_weakness_damage - 8:
		failures.append("magic weakness must increase spell damage by the browser multiplier")
	# Physical matchup parity: ghost-family enemies are weak to physical damage,
	# while armored magma/dark/royal enemies resist it.
	var physical_base_world := WorldState.create(9924)
	Combat.select_class(physical_base_world, "warrior")
	var physical_base_enemy := {"name":"Учебная цель","persistentId":"physical-matchup","enemyId":"goblin","hp":1000,"maxHp":1000,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
	var physical_base_fight := Combat.begin(physical_base_enemy)
	var physical_base_result := Combat.player_attack(physical_base_world, physical_base_fight)
	var physical_base_damage := 1000 - int(physical_base_enemy.hp)
	var physical_weak_world := WorldState.create(9924)
	Combat.select_class(physical_weak_world, "warrior")
	var physical_weak_enemy := {"name":"Призрак","persistentId":"physical-matchup","enemyId":"ghost","hp":1000,"maxHp":1000,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
	var physical_weak_fight := Combat.begin(physical_weak_enemy)
	var physical_weak_result := Combat.player_attack(physical_weak_world, physical_weak_fight)
	if not physical_base_result.ok or not physical_weak_result.ok or 1000 - int(physical_weak_enemy.hp) != int(floor(float(physical_base_damage) * 1.25)):
		failures.append("physical weakness must increase melee damage by the browser multiplier")
	var physical_resist_world := WorldState.create(9924)
	Combat.select_class(physical_resist_world, "warrior")
	var physical_resist_enemy := {"name":"Магмовый голем","persistentId":"physical-matchup","enemyId":"magma-golem","hp":1000,"maxHp":1000,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false}
	var physical_resist_fight := Combat.begin(physical_resist_enemy)
	var physical_resist_result := Combat.player_attack(physical_resist_world, physical_resist_fight)
	if not physical_resist_result.ok or 1000 - int(physical_resist_enemy.hp) != int(floor(float(physical_base_damage) * 0.8)):
		failures.append("physical resistance must reduce melee damage by the browser multiplier")
	# Adaptive enemy AI: three recent player actions with a 2-of-3 style majority
	# cause a temporary defense counter on the enemy's next turn.
	var adaptive_enemy := {"enemyId":"goblin","defense":20,"boss":false}
	var adaptive_combat := {"playerStyleHistory":["melee","magic","melee"]}
	var adaptation_message := Combat.prepare_enemy_adaptation(adaptive_combat, adaptive_enemy)
	if adaptation_message.is_empty() or adaptive_enemy.get("adaptiveCounter", {}).get("style", "") != "melee" or int(adaptive_enemy.adaptiveCounter.remaining) != 1:
		failures.append("regular enemies must adapt to a repeated player attack style")
	if Combat.enemy_defense_for_style(adaptive_enemy, 0.0, "melee") != 24 or Combat.enemy_defense_for_style(adaptive_enemy, 0.0, "magic") != 20:
		failures.append("adaptive defense must only mitigate the style the enemy learned")
	if not Combat.consume_enemy_adaptation(adaptive_enemy, "melee") or adaptive_enemy.get("adaptiveCounter", null) != null:
		failures.append("regular enemy adaptation must be consumed by one matching attack")
	var adaptive_boss := {"enemyId":"grave-king","defense":20,"boss":true}
	var adaptive_boss_combat := {"playerStyleHistory":["ranged","ranged","magic"]}
	if Combat.prepare_enemy_adaptation(adaptive_boss_combat, adaptive_boss).is_empty() or int(adaptive_boss.adaptiveCounter.remaining) != 2:
		failures.append("bosses must retain a weaker adaptive counter for two matching attacks")
	if Combat.enemy_defense_for_style(adaptive_boss, 0.0, "ranged") != 22 or not Combat.consume_enemy_adaptation(adaptive_boss, "ranged") or int(adaptive_boss.adaptiveCounter.remaining) != 1:
		failures.append("boss adaptive defense must use the reduced multiplier and two-charge duration")
	var mixed_adaptive_combat := {"playerStyleHistory":["melee","ranged","magic"]}
	var mixed_adaptive_enemy := {"enemyId":"goblin","defense":20,"boss":false}
	if not Combat.prepare_enemy_adaptation(mixed_adaptive_combat, mixed_adaptive_enemy).is_empty():
		failures.append("enemy adaptation must not trigger without a repeated style majority")
	var warrior_world := WorldState.create(993)
	var warrior := Combat.ensure_hero(warrior_world)
	var ability_enemy := {"name":"Манекен","persistentId":"enemy-ability","hp":1000,"maxHp":1000,"attack":1,"defense":0,"exp":1,"gold":1,"boss":false,"dead":false}
	var ability_fight := Combat.begin(ability_enemy)
	var ability_result := Combat.use_ability(warrior_world, ability_fight, "charge")
	if not ability_result.ok or int(warrior_world.hero.mp) != 80 or warrior_world.hero.buffs.is_empty():
		failures.append("warrior abilities must consume resource and apply buffs")
	var invalid_spell := Combat.cast_spell(warrior_world, ability_fight, "fireball")
	if invalid_spell.ok:
		failures.append("classes must not cast spells they do not know")
	var inventory_world := WorldState.create(994)
	var inventory_hero := Combat.ensure_hero(inventory_world)
	if inventory_hero.inventory.size() != 3:
		failures.append("new warrior must receive the three authored starting items")
	var initial_hp := int(inventory_hero.hp)
	var potion_result := Combat.use_item(inventory_world,"health-potion")
	if not potion_result.ok or int(inventory_world.hero.hp) < initial_hp:
		failures.append("health potion must be consumed and restore health")
	var equip_result := Combat.equip_item(inventory_world,0)
	if not equip_result.ok or inventory_world.hero.equipped.get("weapon",null) == null:
		failures.append("weapon must equip into its matching slot")
	if Combat.effective_stat(inventory_world.hero,"attack") <= int(inventory_world.hero.attack):
		failures.append("equipped weapon bonus must affect effective attack")

	# With both ring slots occupied, equip replaces the lower-scored ring (browser parity).
	var ring_world := WorldState.create(997)
	var ring_hero: Dictionary = Combat.ensure_hero(ring_world)
	ring_hero["inventoryInitialized"] = true
	ring_hero["inventory"] = [{"id":"ring-wolf-eye","qty":1,"runes":[],"bonus":{}}]
	ring_hero["equipped"] = {
		"ring1":{"id":"ring-quiet-tide","qty":1,"runes":[],"bonus":{}},
		"ring2":{"id":"ring-wolf-eye","qty":1,"runes":[],"bonus":{}}
	}
	ring_world["hero"] = ring_hero
	var ring_result: Dictionary = Combat.equip_item(ring_world, 0)
	if not ring_result.ok or str(ring_world.hero.equipped.ring1.get("id","")) != "ring-wolf-eye" or str(ring_world.hero.equipped.ring2.get("id","")) != "ring-wolf-eye":
		failures.append("equipping a third ring must replace the lower-scored ring and preserve the stronger ring")
	var scroll_world := WorldState.create(995)
	var scroll_hero := Combat.ensure_hero(scroll_world)
	Combat.add_item(scroll_hero,"scroll-lightning",1)
	var scroll_result := Combat.use_item(scroll_world,"scroll-lightning")
	if not scroll_result.ok or not scroll_world.hero.spells.has("lightning"):
		failures.append("spell scroll must teach a spell and be consumed")
	var class_choice_world := WorldState.create(996)
	var class_choice := Combat.select_class(class_choice_world,"mage")
	if not class_choice.ok or class_choice_world.hero.class != "mage" or class_choice_world.hero.inventory.size() != 3:
		failures.append("class selection must initialize the chosen class and starter loadout")
	var class_reselect := Combat.select_class(class_choice_world,"archer")
	if class_reselect.ok:
		failures.append("class selection must be locked after character creation")
	var slow_target := {"hp":100,"effects":[]}
	Combat.apply_effect(slow_target,"slow")
	if slow_target.effects.is_empty():
		failures.append("slow status effect must be supported")
	var thorn_drops: Dictionary = preload("res://godot/scripts/world_enemy_catalog.gd").get_enemy("thorn-stalker")
	if thorn_drops.get("drops", []).is_empty():
		failures.append("thorn-stalker loot must be exposed as top-level enemy drops")
	var loot_world := WorldState.create(997)
	var loot_hero := Combat.ensure_hero(loot_world)
	var loot_boss := {"name":"Босс с добычей","enemyId":"shadow-mage","persistentId":"boss-loot","hp":1,"maxHp":1,"attack":1,"defense":0,"exp":1,"gold":1,"boss":true,"dead":false,"drops":["mana-potion","apprentice-staff"],"dropSeed":12345}
	var loot_fight := Combat.begin(loot_boss)
	var loot_result := Combat.player_attack(loot_world,loot_fight)
	if not loot_result.ok or not loot_hero.inventory.any(func(item): return str(item.get("id","")) == "mana-potion"):
		failures.append("boss victory must guarantee its first signature drop")
	if not loot_hero.inventory.any(func(item): return str(item.get("id","") ) in ["herb-life", "herb-moon"] and int(item.get("qty", 0)) >= 2):
		failures.append("boss victory must award a deterministic two-herb bundle when its seeded herb roll succeeds")
	var ability_reward_world := WorldState.create(998)
	ability_reward_world["currentRegionId"] = "forest"
	var ability_reward_hero := Combat.ensure_hero(ability_reward_world)
	var ability_boss := {"name":"Босс от способности","enemyId":"shadow-mage","persistentId":"boss-ability-reward","hp":1,"maxHp":1,"attack":1,"defense":0,"exp":37,"gold":19,"boss":true,"dead":false,"drops":["mana-potion"],"dropSeed":6789}
	var ability_reward_fight := Combat.begin(ability_boss)
	var ability_kill := Combat.use_ability(ability_reward_world, ability_reward_fight, "shield-bash")
	if not ability_kill.ok or ability_reward_fight.result != "victory" or int(ability_reward_world.hero.exp) != 37 or int(ability_reward_world.hero.gold) != 6 or not ability_reward_world.hero.inventory.any(func(item): return str(item.get("id","")) == "mana-potion") or not ability_reward_world.regions.forest.defeatedBosses.has("boss-ability-reward"):
		failures.append("ability victory must award XP, gold, guaranteed boss loot and persist boss defeat")
	var spell_reward_world := WorldState.create(999)
	spell_reward_world["currentRegionId"] = "forest"
	spell_reward_world["hero"] = {"class":"mage","maxHp":105,"hp":105,"maxMp":180,"mp":180,"attack":12,"defense":7,"level":1,"exp":0,"gold":0}
	var spell_reward_hero := Combat.ensure_hero(spell_reward_world)
	var spell_boss := {"name":"Босс от заклинания","enemyId":"shadow-mage","persistentId":"boss-spell-reward","hp":1,"maxHp":1,"attack":1,"defense":0,"exp":41,"gold":23,"boss":true,"dead":false,"drops":["mana-potion"],"dropSeed":9876}
	var spell_reward_fight := Combat.begin(spell_boss)
	var spell_kill := Combat.cast_spell(spell_reward_world, spell_reward_fight, "fireball")
	if not spell_kill.ok or spell_reward_fight.result != "victory" or int(spell_reward_world.hero.exp) != 41 or int(spell_reward_world.hero.gold) != 6 or not spell_reward_world.hero.inventory.any(func(item): return str(item.get("id","")) == "mana-potion") or not spell_reward_world.regions.forest.defeatedBosses.has("boss-spell-reward"):
		failures.append("spell victory must award XP, gold, guaranteed boss loot and persist boss defeat")

	var dragon_world := WorldState.create(1001)
	dragon_world["currentRegionId"] = "obsidian-fields"
	dragon_world["hero"] = {"class":"warrior","level":30,"exp":0,"expNext":125,"maxHp":170,"hp":170,"maxMp":100,"mp":100,"attack":22,"defense":16,"str":18,"int":4,"wis":7,"con":16,"dex":6,"gold":0,"inventory":[],"equipped":{},"activeCampaignMission":"a3-m5","campaignKills":{},"campaignClaimed":{}}
	var dragon_hero := Combat.ensure_hero(dragon_world)
	var dragon_boss := {"name":"Пепельный Вестник","enemyId":"flame-lord","persistentId":"story-dragon-test","hp":1,"maxHp":1,"attack":1,"defense":0,"exp":10,"gold":5,"boss":true,"dead":false,"drops":[],"dropSeed":123}
	var dragon_fight := Combat.begin(dragon_boss)
	var dragon_result := Combat.player_attack(dragon_world,dragon_fight)
	if not dragon_result.ok or dragon_world.get("storyDragons",{}).get("ash-herald",false)!=true or dragon_world.get("storyShards",{}).get("flame",false)!=true or dragon_hero.get("storyShards",{}).get("flame",false)!=true or not dragon_hero.inventory.any(func(item): return str(item.get("id",""))=="shard-flame"):
		failures.append("accepted Ash Herald finale must grant its story flag, flame shard and quest item")
	var repeat_dragon := Combat._claim_story_dragon_reward(dragon_world,dragon_hero,"flame-lord","obsidian-fields")
	if not repeat_dragon.is_empty() or dragon_hero.inventory.filter(func(item): return str(item.get("id",""))=="shard-flame").size()!=1:
		failures.append("story dragon shard must not be awarded twice")
	var wrong_mission_world := WorldState.create(1002)
	wrong_mission_world["currentRegionId"]="obsidian-fields"
	wrong_mission_world["hero"]={"class":"warrior","level":30,"activeCampaignMission":"a3-m4","inventory":[]}
	var wrong_hero := Combat.ensure_hero(wrong_mission_world)
	if not Combat._claim_story_dragon_reward(wrong_mission_world,wrong_hero,"flame-lord","obsidian-fields").is_empty():
		failures.append("story dragon must not grant a shard outside its finale mission")

	var remaining_dragons := [
		{"enemy":"ice-queen","region":"frost-citadel","mission":"a4-m5","flag":"ice-grasp","shard":"ice","item":"shard-ice"},
		{"enemy":"ancient-dragon","region":"dragon-lair","mission":"a5-m5","flag":"blood-crown","shard":"blood","item":"shard-blood"}
	]
	for i in range(remaining_dragons.size()):
		var spec: Dictionary = remaining_dragons[i]
		var story_world := WorldState.create(1010+i)
		story_world["currentRegionId"] = str(spec.region)
		story_world["hero"] = {"class":"warrior","level":50,"inventory":[],"activeCampaignMission":str(spec.mission)}
		var normalized_hero := Combat.ensure_hero(story_world)
		var story_enemy := {"name":"Story dragon","enemyId":str(spec.enemy),"persistentId":"story-test-%s" % str(spec.shard),"hp":1,"maxHp":1,"attack":1,"defense":0,"exp":10,"gold":5,"boss":true,"dead":false,"drops":[],"dropSeed":1010+i}
		var story_fight := Combat.begin(story_enemy)
		var story_result := Combat.player_attack(story_world,story_fight)
		if not bool(story_result.get("ok",false)) or story_world.get("storyDragons",{}).get(str(spec.flag),false)!=true or story_world.get("storyShards",{}).get(str(spec.shard),false)!=true or normalized_hero.get("storyShards",{}).get(str(spec.shard),false)!=true or not normalized_hero.inventory.any(func(item): return str(item.get("id",""))==str(spec.item)):
			failures.append("finale %s combat victory must grant its matching story flag, shard and quest item" % str(spec.mission))
		var CampaignProgress = preload("res://godot/scripts/world_campaign_engine.gd")
		var shard_gate := CampaignProgress.progress(normalized_hero, {"id":"test-%s" % str(spec.shard),"count":1,"shardId":str(spec.shard)})
		if not bool(shard_gate.shardFound):
			failures.append("dragon reward must be visible to campaign shard requirements")

	var tower_reward_world := WorldState.create(1003)
	tower_reward_world["currentRegionId"] = "obsidian-fields"
	tower_reward_world["hero"] = {"class":"warrior","level":30,"exp":0,"expNext":125,"maxHp":170,"hp":170,"maxMp":100,"mp":100,"attack":22,"defense":16,"str":18,"int":4,"wis":7,"con":16,"dex":6,"gold":0,"inventory":[],"equipped":{},"activeCampaignMission":"a3-m5","campaignKills":{},"campaignClaimed":{}}
	var tower_reward_enemy := {"name":"Башенный Вестник","enemyId":"flame-lord","persistentId":"tower-reward-test","towerMode":true,"towerFloor":5,"hp":1,"maxHp":1,"attack":1,"defense":0,"exp":31,"gold":17,"boss":true,"dead":false,"drops":["shard-flame"],"dropSeed":222}
	var tower_reward_fight := Combat.begin(tower_reward_enemy)
	var tower_reward_result := Combat.player_attack(tower_reward_world,tower_reward_fight)
	if not tower_reward_result.ok or int(tower_reward_world.hero.exp) != 31 or int(tower_reward_world.hero.gold) != 50:
		failures.append("Tower victory must still award its authored XP and gold")
	if tower_reward_world.get("storyDragons",{}).get("ash-herald",false) or tower_reward_world.get("storyShards",{}).get("flame",false) or tower_reward_world.hero.get("storyShards",{}).get("flame",false):
		failures.append("Tower boss must not trigger campaign dragon story rewards")
	if tower_reward_world.get("regions",{}).get("obsidian-fields",{}).get("defeatedBosses",[]).has("tower-reward-test"):
		failures.append("Tower boss must not mark a regional campaign boss as defeated")

	var PhaseCatalog = preload("res://godot/scripts/world_enemy_catalog.gd")
	var authored_phase_ids := ["shadow-mage","grave-king","archmage","flame-lord","ice-queen","sand-king","ancient-dragon","fire-drake","elder-treant","bone-colossus","bone-tyrant","void-harbinger","root-court-executioner","drowned-queen","oath-forge-warden","mirror-icekeeper","echo-devourer"]
	for phase_id in authored_phase_ids:
		var phase_definition: Dictionary = PhaseCatalog.get_enemy(phase_id)
		if phase_definition.is_empty() or phase_definition.get("phases", []).is_empty():
			failures.append("browser phase data must be present for %s" % phase_id)
	var ability_phase_world := WorldState.create(1004)
	var ability_phase_enemy := {"name":"Фазовый босс","enemyId":"elder-treant","persistentId":"phase-ability","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":1,"boss":true,"dead":false,"phases":[{"atHp":0.9,"atkMult":1.3,"msg":"Фаза способности","specialEvery":1}]}
	var ability_phase_fight := Combat.begin(ability_phase_enemy)
	var ability_phase_result := Combat.use_ability(ability_phase_world,ability_phase_fight,"shield-bash")
	if not ability_phase_result.ok or int(ability_phase_enemy.get("phase",0)) != 1:
		failures.append("ability damage must trigger a boss phase transition")
	var spell_phase_world := WorldState.create(1005)
	spell_phase_world["hero"] = {"class":"mage","level":1,"hp":105,"maxHp":105,"mp":180,"maxMp":180,"inventory":[],"spells":["fireball"]}
	var spell_phase_enemy := {"name":"Фазовый босс","enemyId":"elder-treant","persistentId":"phase-spell","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":1,"boss":true,"dead":false,"phases":[{"atHp":0.9,"atkMult":1.3,"msg":"Фаза заклинания","specialEvery":1}]}
	var spell_phase_fight := Combat.begin(spell_phase_enemy)
	var spell_phase_result := Combat.cast_spell(spell_phase_world,spell_phase_fight,"fireball")
	if not spell_phase_result.ok or int(spell_phase_enemy.get("phase",0)) != 1:
		failures.append("spell damage must trigger a boss phase transition")
	var retreat_fight := Combat.begin(strong)
	if not Combat.retreat(retreat_fight) or retreat_fight.result != "retreat":
		failures.append("retreat must close combat without killing enemy")

	var PassiveTree = preload("res://godot/scripts/world_passive_tree.gd")
	var PassiveEngine = preload("res://godot/scripts/world_passive_engine.gd")
	for class_id in ["warrior","mage","archer"]:
		var passive_tree: Dictionary = PassiveTree.get_tree(class_id)
		if passive_tree.nodes.size()!=31: failures.append("%s tree must contain 30 nodes and start" % class_id)
	var passive_hero := {"class":"warrior","level":1,"passivePoints":2,"passives":["start"],"gold":1000}
	if PassiveEngine.can_allocate(passive_hero,"warrior-might-1"): failures.append("passive must enforce level requirement")
	passive_hero["level"]=2
	if not PassiveEngine.can_allocate(passive_hero,"warrior-might-1"): failures.append("first passive must unlock at level 2")
	var purchase: Dictionary = PassiveEngine.allocate(passive_hero,"warrior-might-1")
	if not purchase.ok or int(passive_hero.passivePoints)!=1 or not passive_hero.passives.has("warrior-might-1"): failures.append("passive allocation must consume one point")
	if int(PassiveEngine.get_bonus(passive_hero).atkFlat)!=3: failures.append("might passive must grant +3 attack")
	var mage_tree_hero := {"class":"mage","level":2,"passivePoints":1,"passives":["start","mage-fire-1"]}
	if not is_equal_approx(float(PassiveEngine.get_bonus(mage_tree_hero).spellMult),1.06): failures.append("mage fire passive must multiply spell damage by 1.06")
	if Combat.effective_stat({"class":"warrior","str":18,"passives":["start","warrior-might-1"]},"attack") != 21: failures.append("passive flat attack bonus must feed combat effective stats")
	if PassiveEngine.can_allocate(passive_hero,"warrior-might-2"): failures.append("second passive must require level 5")
	passive_hero["level"]=5
	if not PassiveEngine.can_allocate(passive_hero,"warrior-might-2"): failures.append("second connected passive must unlock at level 5")
	var purchase_two: Dictionary = PassiveEngine.allocate(passive_hero,"warrior-might-2")
	if not purchase_two.ok or int(passive_hero.passivePoints)!=0: failures.append("second passive must spend final point")
	var reset_result: Dictionary = PassiveEngine.reset(passive_hero)
	if not reset_result.ok or int(reset_result.refunded)!=2 or int(passive_hero.passivePoints)!=2 or int(passive_hero.gold)!=500 or passive_hero.passives!=["start"]: failures.append("reset must cost 500 gold and refund all points")
	var mage_passive := {"class":"mage","level":50,"passivePoints":1,"passives":["start"]}
	if PassiveEngine.can_allocate(mage_passive,"warrior-might-1") or not PassiveEngine.can_allocate(mage_passive,"mage-fire-1"): failures.append("passive trees must be class-specific")
	var talent_hero := {"class":"warrior","level":4,"gold":1000,"hp":100,"maxHp":100,"mp":0,"maxMp":0,"talents":[]}
	if PassiveEngine.can_take_talent(talent_hero,"w-berserker"): failures.append("class talent must enforce level tier")
	talent_hero["level"]=5
	if not PassiveEngine.can_take_talent(talent_hero,"w-berserker") or not PassiveEngine.can_take_talent(talent_hero,"w-guardian"): failures.append("both talent choices must be available before spending tier")
	var talent_pick: Dictionary = PassiveEngine.take_talent(talent_hero,"w-guardian")
	if not talent_pick.ok or int(talent_hero.maxHp)!=120 or not talent_hero.talents.has("w-guardian"): failures.append("guardian talent must apply HP multiplier")
	if not is_equal_approx(float(PassiveEngine.get_bonus(talent_hero).defMult),1.0): failures.append("guardian legacy talent should not invent a defense multiplier")
	var berserker_bonus_hero := {"class":"warrior","talents":["w-berserker"]}
	if not is_equal_approx(float(PassiveEngine.get_bonus(berserker_bonus_hero).dmgMult),1.15): failures.append("legacy class talent damage modifier must feed shared bonuses")
	if PassiveEngine.can_take_talent(talent_hero,"w-berserker"): failures.append("only one talent may be chosen per tier")
	var talent_reset: Dictionary = PassiveEngine.reset_talents(talent_hero)
	if not talent_reset.ok or int(talent_hero.maxHp)!=100 or int(talent_hero.gold)!=500 or not talent_hero.talents.is_empty(): failures.append("talent reset must reverse HP multiplier and cost 500 gold")
	var legacy_priest := {"class":"priest","level":5,"talents":[]}
	if not PassiveEngine.can_take_talent(legacy_priest,"p-light"): failures.append("legacy priest talents must remain supported")

	var DailyQuest = preload("res://godot/scripts/world_daily_quest_engine.gd")
	var daily_world := {"seed":12345,"hero":{"class":"warrior","level":1,"exp":0,"expNext":125,"gold":0,"hp":100,"maxHp":100,"maxMp":0,"mp":0,"str":18,"int":0,"wis":0,"con":12,"dex":5,"statPoints":0,"passivePoints":0}}
	var daily_list: Array = DailyQuest.get_quests(daily_world)
	if daily_list.size()!=3: failures.append("daily quest generator must create three tasks")
	DailyQuest.update_progress(daily_world,"kill","goblin",1)
	var goblin_quest: Dictionary={}
	for q in daily_world.dailyQuests.list:
		if q.id=="q-kill-goblin":goblin_quest=q
	if not goblin_quest.is_empty() and int(goblin_quest.current)!=1: failures.append("daily kill progress must track target enemy")
	var claim_world := {"seed":12345,"hero":{"class":"warrior","level":1,"exp":0,"expNext":125,"gold":0,"hp":100,"maxHp":100,"maxMp":0,"mp":0,"str":18,"int":0,"wis":0,"con":12,"dex":5,"statPoints":0,"passivePoints":0},"dailyQuests":{"date":DailyQuest.today_key(),"list":[{"id":"q-kill-any","current":10,"completed":true,"claimed":false,"gold":8,"exp":50},{"id":"q-kill-goblin","current":0},{"id":"q-kill-skeleton","current":0}]}}
	var daily_claim: Dictionary=DailyQuest.claim(claim_world,"q-kill-any")
	if not daily_claim.ok or int(claim_world.hero.gold)!=8 or int(claim_world.hero.exp)!=50: failures.append("daily quest claim must award gold and experience")
	if DailyQuest.claim(claim_world,"q-kill-any").ok: failures.append("daily quest reward must not be claimed twice")

	var Campaign = preload("res://godot/scripts/world_campaign_engine.gd")
	var campaign_hero := {"level":1,"gold":0,"campaignKills":{},"campaignClaimed":{},"activeCampaignMission":""}
	var campaign_next: Dictionary = Campaign.get_next(campaign_hero)
	if str(campaign_next.id)!="a1-m1" or Campaign.Catalog.all_missions().size()!=25: failures.append("campaign catalog must preserve all 25 story missions")
	if not Campaign.accept(campaign_hero,"a1-m1"): failures.append("first story mission must be accepted")
	if Campaign.accept(campaign_hero,"a1-m2"): failures.append("later story mission must remain locked")
	var campaign_world := {"hero":campaign_hero,"currentRegionId":"briar-hollow"}
	for i in range(3): Campaign.record_kill(campaign_world,"briar-hollow","goblin")
	var campaign_progress: Dictionary=Campaign.progress(campaign_hero,campaign_next)
	if int(campaign_progress.current)!=3 or not bool(campaign_progress.complete): failures.append("story mission kill progress must match region and enemy")
	var campaign_reward: Dictionary=Campaign.claim(campaign_hero)
	if not campaign_reward.ok or not bool(campaign_hero.campaignClaimed.get("a1-m1",false)): failures.append("completed campaign mission must be claimable once")
	if Campaign.claim(campaign_hero).ok or str(Campaign.get_next(campaign_hero).id)!="a1-m2": failures.append("campaign must advance after claimed mission")
	var briar_access: Dictionary=Campaign.can_enter_location(campaign_hero,"briar-hollow")
	var forest_access: Dictionary=Campaign.can_enter_location(campaign_hero,"forest")
	if not bool(briar_access.allowed): failures.append("first story region must be open at the beginning")
	if bool(forest_access.allowed) or str(forest_access.reason)!="level": failures.append("next story region must enforce its recommended level")
	campaign_hero.level=3
	campaign_hero.campaignClaimed["a1-m1"] = false
	forest_access=Campaign.can_enter_location(campaign_hero,"forest")
	if bool(forest_access.allowed) or str(forest_access.reason)!="campaign" or str(forest_access.requiredMissionId)!="a1-m1": failures.append("story region must remain locked until its preceding mission is claimed")
	campaign_hero.campaignClaimed["a1-m1"]=true
	forest_access=Campaign.can_enter_location(campaign_hero,"forest")
	if not bool(forest_access.allowed): failures.append("claiming the previous story mission must unlock the next region")
	if not bool(Campaign.can_enter_location(campaign_hero,"village").allowed): failures.append("non-story hub regions must remain accessible")

	var NpcEngine = preload("res://godot/scripts/world_npc_engine.gd")
	var npc_world := {"seed":17,"hero":{"class":"warrior","level":1,"gold":30,"hp":50,"maxHp":100,"mp":0,"maxMp":0,"exp":0,"expNext":125,"str":18,"int":0,"wis":0,"con":12,"dex":5,"statPoints":0,"passivePoints":0,"inventory":[],"buffs":[],"effects":[]}}
	var healer_result: Dictionary=NpcEngine.heal(npc_world)
	if not healer_result.ok or int(npc_world.hero.hp)!=100 or int(npc_world.hero.gold)!=22: failures.append("healer must fully restore hero for 8 gold")
	var bard_result: Dictionary=NpcEngine.pay_bard(npc_world)
	if not bard_result.ok or int(npc_world.hero.gold)!=7 or not NpcEngine.has_entry(npc_world.hero,"bardBuff"): failures.append("bard must charge 15 gold and grant three-battle buff")
	var blessing_result: Dictionary=NpcEngine.take_blessing(npc_world)
	if not blessing_result.ok or not NpcEngine.has_entry(npc_world.hero,"elderBlessing","effects"): failures.append("elder must grant ten-battle experience blessing")
	var well_world := {"hero":{"class":"mage","hp":10,"maxHp":100,"mp":0,"maxMp":80,"gold":0}}
	if not NpcEngine.use_well(well_world,100000).ok or int(well_world.hero.hp)!=100 or int(well_world.hero.mp)!=80: failures.append("well must restore HP and MP")
	if NpcEngine.use_well(well_world,100001).ok: failures.append("well must enforce 24-hour cooldown")

	var NpcCatalog = preload("res://godot/scripts/world_npc_catalog.gd")
	if NpcCatalog.ids().size()!=12: failures.append("NPC catalog must preserve all twelve village NPC definitions")
	var buff_hero := {"class":"warrior","level":1,"exp":0,"expNext":125,"maxHp":100,"maxMp":0,"hp":100,"mp":0,"str":18,"int":0,"wis":0,"con":12,"dex":5,"statPoints":0,"passivePoints":0,"gold":0,"inventory":[],"buffs":[{"id":"bardBuff","duration":3}],"effects":[{"id":"elderBlessing","duration":10}]}
	var buff_world := {"seed":23,"currentRegionId":"village","hero":buff_hero}
	Combat._award_victory(buff_world,{"enemyId":"goblin","persistentId":"npc-buff-test","exp":100,"gold":0,"hp":0,"maxHp":1,"dead":false,"boss":false,"drops":[],"dropSeed":1})
	if int(buff_world.hero.exp)!=7 or int(buff_world.hero.level)!=2: failures.append("bard and elder buffs must multiply XP reward to 132 before level-up")
	if int(buff_world.hero.buffs[0].duration)!=2 or int(buff_world.hero.effects[0].duration)!=9: failures.append("bard and elder buffs must consume one charge per victory")

	var economy_world := {"seed":31,"hero":{"class":"warrior","level":1,"gold":200,"hp":100,"maxHp":100,"mp":0,"maxMp":0,"inventory":[],"inventoryInitialized":true,"equipped":{},"buffs":[],"effects":[],"campaignClaimed":{}}}
	var economy_purchase: Dictionary=NpcEngine.buy_item(economy_world,"health-potion")
	if not economy_purchase.ok or int(economy_world.hero.gold)!=190: failures.append("merchant purchase must use act-one item price")
	var allied_trade_world := {"seed":32,"factions":{"reputation":{"free-traders":90}},"hero":{"class":"warrior","level":1,"gold":100,"hp":100,"maxHp":100,"mp":0,"maxMp":0,"inventory":[],"equipped":{},"buffs":[],"effects":[],"campaignClaimed":{}}}
	var allied_purchase: Dictionary = NpcEngine.buy_item(allied_trade_world,"health-potion")
	if not allied_purchase.ok or not is_equal_approx(float(allied_purchase.get("discount",0.0)),0.15) or int(allied_trade_world.hero.gold) != 91:
		failures.append("allied Free Traders must apply the canonical fifteen percent discount to the actual purchase")
	var sale: Dictionary=NpcEngine.sell_item(economy_world,0)
	if not sale.ok or int(economy_world.hero.gold)!=193: failures.append("merchant sale must return 35 percent of item price")
	var craft_world := {"hero":{"class":"warrior","level":1,"gold":0,"inventory":[{"id":"herb-life","qty":3}],"inventoryInitialized":true,"equipped":{},"campaignClaimed":{}}}
	var craft_result: Dictionary=NpcEngine.craft(craft_world,"r-hp","alchemist")
	if not craft_result.ok or str(craft_world.hero.inventory[0].id)!="health-potion": failures.append("alchemist must consume three life herbs and create a health potion")
	var rarity_world := {"hero":{"class":"warrior","level":1,"gold":0,"inventory":[{"id":"briar-court-mantle","qty":1,"rarity":"common"},{"id":"root-court-seal","qty":1},{"id":"root-fiber","qty":2}],"inventoryInitialized":true,"equipped":{},"campaignClaimed":{}}}
	var rarity_result: Dictionary=NpcEngine.craft(rarity_world,"r-briar-court-mantle","blacksmith")
	if not rarity_result.ok or str(rarity_world.hero.inventory[0].get("rarity",""))!="common" or rarity_world.hero.inventory.size()!=2 or str(rarity_world.hero.inventory[1].get("rarity",""))!="uncommon":
		failures.append("crafting a duplicate named item must apply recipe rarity only to the newly created equipment")
	var forge_world := {"hero":{"class":"warrior","level":1,"gold":30,"inventory":[],"equipped":{"weapon":{"id":"iron-sword","bonus":{"attack":8},"forgeLevel":0}},"campaignClaimed":{}}}
	var forge_result: Dictionary=NpcEngine.upgrade_equipment(forge_world,"weapon")
	if not forge_result.ok or int(forge_world.hero.gold)!=0 or int(forge_world.hero.equipped.weapon.forgeLevel)!=1 or int(forge_world.hero.equipped.weapon.bonus.attack)!=8: failures.append("blacksmith upgrade must charge 30 gold and apply five-percent bonus rounding")

	var dialogue_world := {"hero":{"class":"warrior","level":1,"gold":2,"inventory":[],"equipped":{},"campaignClaimed":{}}}
	var greeting_a: Dictionary=NpcEngine.talk(dialogue_world,"guard")
	var greeting_b: Dictionary=NpcEngine.talk(dialogue_world,"guard")
	if str(greeting_a.message)==str(greeting_b.message): failures.append("NPC greetings must rotate instead of repeating a fixed line")
	if not str(greeting_a.message).contains("\n"): failures.append("NPC name and greeting must render on separate lines")
	if int(dialogue_world.npcDialogueCounts.guard)!=2: failures.append("NPC dialogue counters must persist in world state")
	var rumor: Dictionary=NpcEngine.choose_dialogue(dialogue_world,"herald","treasure")
	if not rumor.ok or not str(rumor.message).contains("тайникам"): failures.append("herald treasure choice must return its matching dialogue branch")
	var invalid_choice: Dictionary=NpcEngine.choose_dialogue(dialogue_world,"guard","not-a-choice")
	if invalid_choice.ok: failures.append("unknown dialogue branches must be rejected")
	if not NpcEngine.dialogue_choices("kids", dialogue_world).is_empty() or NpcEngine.choose_dialogue(dialogue_world, "kids", "coin").ok:
		failures.append("children must remain a flavor-only NPC, matching the browser interaction")
	if NpcCatalog.map_locations().size()!=NpcCatalog.ids().size(): failures.append("all village NPCs must have authored map coordinates")

	# Buff abilities consume a real combat turn; only the dodge effect prevents damage.
	var npc_buff_world := WorldState.create(1101)
	npc_buff_world["hero"] = {"class":"mage","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":10,"con":0,"dex":0,"gold":0,"inventory":[],"equipped":{},"buffs":[],"effects":[],"cooldowns":{}}
	npc_buff_world["seed"] = _seed_without_enemy_avoidance(1101, "buff-turn-test", npc_buff_world.hero)
	var buff_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"buff-turn-test","hp":100,"maxHp":100,"attack":20,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":1}
	var buff_fight := Combat.begin(buff_enemy)
	var buff_result: Dictionary = Combat.use_ability(npc_buff_world,buff_fight,"mana-shield")
	var buff_expected_damage := Combat._calculate_incoming_damage(npc_buff_world, npc_buff_world.hero, buff_enemy, 1)
	if not buff_result.ok or int(npc_buff_world.hero.hp) != 100 - buff_expected_damage or str(buff_fight.turn) != "player":
		failures.append("mana shield must consume the player's turn and allow one enemy response")
	if not npc_buff_world.hero.effects.any(func(entry): return str(entry.get("id","")) == "defBuff") or not is_equal_approx(Combat._effect_multiplier(npc_buff_world.hero,"defMult"),1.5):
		failures.append("mana shield must apply the actual defensive combat effect")
	var dodge_world := WorldState.create(1102)
	dodge_world["hero"] = {"class":"archer","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":0,"con":0,"dex":10,"gold":0,"inventory":[],"equipped":{},"buffs":[],"effects":[],"cooldowns":{}}
	var dodge_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"dodge-turn-test","hp":100,"maxHp":100,"attack":20,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":2}
	var dodge_fight := Combat.begin(dodge_enemy)
	var dodge_result: Dictionary = Combat.use_ability(dodge_world,dodge_fight,"evasion")
	if not dodge_result.ok or int(dodge_world.hero.hp) != 100 or str(dodge_fight.turn) != "player":
		failures.append("evasion must consume the enemy response without allowing damage")
	if dodge_world.hero.buffs.any(func(entry): return str(entry.get("id","")) == "dodge"):
		failures.append("evasion charge must be consumed by the skipped enemy attack")


	# Stun must suppress the enemy response for both abilities and spells.
	var stun_world := WorldState.create(1108)
	stun_world["hero"] = {"class":"warrior","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":0,"con":0,"dex":0,"gold":0,"inventory":[],"equipped":{},"buffs":[],"effects":[],"cooldowns":{}}
	var stun_enemy := {"name":"Оглушённый враг","enemyId":"goblin","persistentId":"stun-ability-test","hp":100,"maxHp":100,"attack":20,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":8}
	var stun_fight := Combat.begin(stun_enemy)
	var stun_result: Dictionary = Combat.use_ability(stun_world,stun_fight,"shield-bash")
	if not stun_result.ok or int(stun_enemy.hp) >= 100 or int(stun_world.hero.hp) != 100 or str(stun_fight.turn) != "player" or Combat._has_effect(stun_enemy,"stun"):
		failures.append("shield bash must stun the enemy, consume its response, and clear the one-turn stun")
	# A skipped enemy turn must still tick damage-over-time effects and cooldowns.
	var stun_tick_world := WorldState.create(1110)
	stun_tick_world["hero"] = {"class":"warrior","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":0,"con":0,"dex":0,"gold":0,"inventory":[],"equipped":{},"buffs":[],"effects":[{"id":"poison","duration":2}],"cooldowns":{"shield-bash":2}}
	var stun_tick_enemy := {"name":"Отравленный враг","enemyId":"goblin","persistentId":"stun-tick-test","hp":100,"maxHp":100,"attack":20,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":10,"effects":[{"id":"stun","duration":1},{"id":"burn","duration":2}]}
	var stun_tick_fight := Combat.begin(stun_tick_enemy)
	stun_tick_fight["turn"] = "enemy"
	var stun_tick_lines: Array[String] = []
	Combat._resolve_enemy_response(stun_tick_world,stun_tick_fight,stun_tick_world.hero,stun_tick_enemy,stun_tick_lines)
	if int(stun_tick_world.hero.hp) != 95 or int(stun_tick_world.hero.cooldowns["shield-bash"]) != 1 or int(stun_tick_enemy.hp) != 92 or int(stun_tick_enemy.effects[0].duration) != 1 or int(stun_tick_enemy.turnCount) != 1:
		failures.append("stunned enemy turns must tick both sides' effects, reduce player cooldowns, and advance turn counters")
	# Normal enemy turns must also decrement cooldowns and advance the shared turn counter.
	var normal_tick_world := WorldState.create(1111)
	normal_tick_world["hero"] = {"class":"warrior","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":0,"con":0,"dex":0,"gold":0,"inventory":[],"equipped":{},"buffs":[],"effects":[],"cooldowns":{"shield-bash":2}}
	var normal_tick_enemy := {"name":"Обычный враг","enemyId":"goblin","persistentId":"normal-tick-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":11}
	var normal_tick_fight := Combat.begin(normal_tick_enemy)
	normal_tick_fight["turn"] = "enemy"
	var normal_tick_lines: Array[String] = []
	Combat._resolve_enemy_response(normal_tick_world,normal_tick_fight,normal_tick_world.hero,normal_tick_enemy,normal_tick_lines)
	if int(normal_tick_world.hero.cooldowns["shield-bash"]) != 1 or int(normal_tick_fight.get("turnCount", -1)) != 1 or normal_tick_fight.turn != "player":
		failures.append("normal enemy turns must decrement ability cooldowns and advance the shared turn counter")
	var nova_world := WorldState.create(1109)
	nova_world["hero"] = {"class":"mage","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":4,"int":10,"con":0,"dex":8,"gold":0,"inventory":[],"equipped":{},"spells":["frost-nova"],"buffs":[],"effects":[],"cooldowns":{}}
	var nova_enemy := {"name":"Оглушённый враг","enemyId":"goblin","persistentId":"stun-spell-test","hp":100,"maxHp":100,"attack":20,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":9}
	var nova_fight := Combat.begin(nova_enemy)
	var nova_result: Dictionary = Combat.cast_spell(nova_world,nova_fight,"frost-nova")
	if not nova_result.ok or int(nova_enemy.hp) >= 100 or int(nova_world.hero.hp) != 100 or str(nova_fight.turn) != "player" or Combat._has_effect(nova_enemy,"stun"):
		failures.append("frost nova must stun the enemy and prevent its response for that turn")

	# A damage-over-time kill during a defensive/buff action must suppress retaliation.
	var buff_dot_world := WorldState.create(1112)
	buff_dot_world["hero"] = {"class":"mage","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":4,"int":10,"con":0,"dex":8,"gold":0,"inventory":[],"equipped":{},"spells":["heal"],"buffs":[],"effects":[],"cooldowns":{}}
	var buff_dot_enemy := {"name":"Догорающий враг","enemyId":"goblin","persistentId":"buff-dot-kill-test","hp":5,"maxHp":5,"attack":40,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":13,"effects":[{"id":"burn","duration":1}]}
	var buff_dot_fight := Combat.begin(buff_dot_enemy)
	var buff_dot_result: Dictionary = Combat.use_ability(buff_dot_world,buff_dot_fight,"mana-shield")
	if not buff_dot_result.ok or buff_dot_fight.result != "victory" or int(buff_dot_world.hero.hp) != 100 or int(buff_dot_enemy.hp) != 0:
		failures.append("an enemy killed by burn during a buff action must not retaliate")

	# Defensive abilities must still trigger the enemy turn when no adaptation message is produced.
	var buff_turn_world := WorldState.create(1113)
	buff_turn_world["hero"] = {"class":"mage","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":4,"int":10,"con":0,"dex":8,"gold":0,"inventory":[],"equipped":{},"spells":["heal"],"buffs":[],"effects":[],"cooldowns":{}}
	var buff_turn_enemy := {"name":"Враг","enemyId":"goblin","persistentId":"buff-turn-test","hp":100,"maxHp":100,"attack":10,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":14}
	var buff_turn_fight := Combat.begin(buff_turn_enemy)
	var buff_turn_result: Dictionary = Combat.use_ability(buff_turn_world,buff_turn_fight,"mana-shield")
	if not buff_turn_result.ok or int(buff_turn_world.hero.hp) >= 100 or buff_turn_fight.turn != "player":
		failures.append("a defensive buff must allow the enemy response even when adaptation is inactive")

	# Class combat profiles, gear, runes and passive bonuses contribute to dodge/block.
	var defense_profile_hero := {"class":"warrior","dex":10,"equipped":{},"passives":["start"],"talents":[]}
	var defense_profile: Dictionary = Combat._combat_defense_stats(defense_profile_hero)
	if not is_equal_approx(float(defense_profile.dodgeChance),0.06) or not is_equal_approx(float(defense_profile.blockChance),0.16) or not is_equal_approx(float(defense_profile.blockPower),0.66):
		failures.append("warrior automatic dodge and block profile must match browser class combat stats")

	# Legacy Priest class, abilities and one-time resurrection remain available to old saves.
	var priest_world := WorldState.create(1114)
	priest_world["hero"] = {"class":"priest","level":1,"hp":40,"maxHp":115,"mp":100,"maxMp":160,"str":6,"int":15,"wis":18,"con":10,"dex":7,"gold":0,"inventory":[],"equipped":{},"spells":["heal","holy-light"],"buffs":[],"effects":[],"cooldowns":{},"talents":[],"passives":["start"]}
	var priest_hero: Dictionary = Combat.ensure_hero(priest_world)
	if str(priest_hero.get("class","")) != "priest" or int(priest_hero.get("maxHp",0)) != 115 or not priest_hero.get("spells",[]).has("holy-light") or ClassCatalog.class_ids().has("priest"):
		failures.append("legacy Priest save must preserve class stats while remaining hidden from new character selection")
	var prayer_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"priest-prayer-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":15}
	priest_world.hero.effects = [{"id":"poison","duration":2},{"id":"atkBuff","duration":2}]
	var prayer_fight := Combat.begin(prayer_enemy)
	var prayer_result: Dictionary = Combat.use_ability(priest_world,prayer_fight,"prayer")
	if not prayer_result.ok or int(priest_world.hero.hp) <= 40 or prayer_fight.turn != "player" or Combat._has_effect(priest_world.hero,"poison") or not Combat._has_effect(priest_world.hero,"atkBuff"):
		failures.append("Priest prayer must heal, clear debuffs without removing buffs and resolve the enemy turn")
	var sanctify_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"priest-sanctify-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":18}
	var sanctify_fight := Combat.begin(sanctify_enemy)
	var sanctify_result: Dictionary = Combat.use_ability(priest_world,sanctify_fight,"sanctify")
	if not sanctify_result.ok or int(sanctify_enemy.hp) >= 100 or not Combat._has_effect(sanctify_enemy,"burn"):
		failures.append("Priest sanctify must deal magic damage and apply burn")
	var revive_world := WorldState.create(1116)
	revive_world["hero"] = priest_world.hero.duplicate(true)
	revive_world["hero"]["hp"] = 1
	var revive_enemy := {"name":"Сильный враг","enemyId":"goblin","persistentId":"priest-revive-test","hp":100,"maxHp":100,"attack":1000,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":17}
	var revive_fight := Combat.begin(revive_enemy)
	var revive_lines: Array[String] = []
	Combat._resolve_enemy_response(revive_world,revive_fight,revive_world.hero,revive_enemy,revive_lines)
	if int(revive_world.hero.hp) <= 0 or revive_fight.turn != "player" or not revive_fight.playerResurrectionUsed or not "\n".join(revive_lines).contains("Воскрешение"):
		failures.append("Priest must resurrect once when a combat response would defeat them")

	# Manual block is an explicit combat action, with the elite/boss counterattack.
	var block_world := WorldState.create(1115)
	block_world["hero"] = {"class":"warrior","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":0,"con":0,"dex":0,"gold":0,"inventory":[],"equipped":{},"spells":[],"buffs":[],"effects":[],"cooldowns":{},"talents":[],"passives":["start"]}
	var block_enemy := {"name":"Проверочный босс","enemyId":"goblin","persistentId":"manual-block-test","hp":100,"maxHp":100,"attack":40,"defense":0,"exp":1,"gold":0,"boss":true,"dead":false,"drops":[],"dropSeed":16}
	var block_fight := Combat.begin(block_enemy)
	var block_result: Dictionary = Combat.block(block_world,block_fight)
	if not block_result.ok or int(block_world.hero.hp) >= 100 or int(block_world.hero.hp) < 80 or bool(block_fight.get("blocking",true)) or not str(block_result.message).contains("защитную стойку") or not str(block_result.message).contains("Контратака"):
		failures.append("manual guard must mitigate boss damage, counterattack and reset its state")

	var heal_world := WorldState.create(1103)
	heal_world["hero"] = {"class":"mage","level":1,"hp":50,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":10,"con":0,"dex":0,"gold":0,"inventory":[],"equipped":{},"spells":["heal"],"buffs":[],"effects":[],"cooldowns":{}}
	heal_world["seed"] = _seed_without_enemy_avoidance(1103, "heal-turn-test", heal_world.hero)
	var heal_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"heal-turn-test","hp":100,"maxHp":100,"attack":20,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":3}
	var heal_fight := Combat.begin(heal_enemy)
	var heal_result: Dictionary = Combat.cast_spell(heal_world,heal_fight,"heal")
	var expected_heal_response_damage := Combat._calculate_incoming_damage(heal_world, heal_world.hero, heal_enemy, 1)
	if not heal_result.ok or int(heal_world.hero.hp) != 100 - expected_heal_response_damage or str(heal_fight.turn) != "player":
		failures.append("healing spells must resolve the enemy response before returning the player turn")


	var lifesteal_world := WorldState.create(1104)
	lifesteal_world["hero"] = {"class":"warrior","level":1,"hp":50,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":0,"con":0,"dex":0,"gold":0,"inventory":[],"equipped":{},"buffs":[],"effects":[{"id":"lifesteal","duration":2}],"cooldowns":{}}
	var lifesteal_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"lifesteal-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":4}
	var lifesteal_fight := Combat.begin(lifesteal_enemy)
	var lifesteal_result: Dictionary = Combat.player_attack(lifesteal_world,lifesteal_fight)
	if not lifesteal_result.ok or int(lifesteal_world.hero.hp) <= 50:
		failures.append("lifesteal must restore health from actual damage dealt")

	var charge_world := WorldState.create(1105)
	charge_world["hero"] = {"class":"warrior","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":10,"int":0,"con":0,"dex":0,"gold":0,"inventory":[],"equipped":{},"buffs":[{"id":"double_next","duration":1}],"effects":[],"cooldowns":{}}
	var charge_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"charge-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":5}
	var charge_fight := Combat.begin(charge_enemy)
	var charge_result: Dictionary = Combat.player_attack(charge_world,charge_fight)
	if not charge_result.ok or int(charge_enemy.hp) > 80 or charge_world.hero.buffs.any(func(entry): return str(entry.get("id","")) == "double_next"):
		failures.append("charge must double the next basic attack and consume its one-use buff")


	var fire_world := WorldState.create(1106)
	fire_world["hero"] = {"class":"mage","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":4,"int":10,"con":0,"dex":8,"gold":0,"inventory":[],"equipped":{},"spells":["fireball"],"buffs":[],"effects":[],"cooldowns":{}}
	var fire_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"fire-reaction-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":6,"effects":[{"id":"slow","duration":2}]}
	var fire_fight := Combat.begin(fire_enemy)
	var fire_result: Dictionary = Combat.cast_spell(fire_world,fire_fight,"fireball")
	if not fire_result.ok or Combat._has_effect(fire_enemy,"slow") or not Combat._has_effect(fire_enemy,"burn"):
		failures.append("fireball must consume slow and apply burn according to its fire element")
	var ice_world := WorldState.create(1107)
	ice_world["hero"] = {"class":"mage","level":1,"hp":100,"maxHp":100,"mp":100,"maxMp":100,"str":4,"int":10,"con":0,"dex":8,"gold":0,"inventory":[],"equipped":{},"spells":["ice-bolt"],"buffs":[],"effects":[],"cooldowns":{}}
	var ice_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"ice-reaction-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":7,"effects":[{"id":"burn","duration":2}]}
	var ice_fight := Combat.begin(ice_enemy)
	var ice_result: Dictionary = Combat.cast_spell(ice_world,ice_fight,"ice-bolt")
	if not ice_result.ok or Combat._has_effect(ice_enemy,"burn") or not Combat._has_effect(ice_enemy,"slow"):
		failures.append("ice bolt must consume burn and apply slow according to its ice element")

	# Invalid Sacrifice must not consume mana or advance combat state.
	var sacrifice_world := WorldState.create(1120)
	sacrifice_world["hero"] = {"class":"mage","level":1,"hp":20,"maxHp":100,"mp":90,"maxMp":100,"str":4,"int":10,"con":0,"dex":8,"gold":0,"inventory":[],"equipped":{},"spells":["sacrifice"],"buffs":[],"effects":[],"cooldowns":{}}
	var sacrifice_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"sacrifice-invalid-test","hp":100,"maxHp":100,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":20}
	var sacrifice_fight := Combat.begin(sacrifice_enemy)
	var sacrifice_result: Dictionary = Combat.cast_spell(sacrifice_world,sacrifice_fight,"sacrifice")
	if bool(sacrifice_result.get("ok",true)) or int(sacrifice_world.hero.hp) != 20 or int(sacrifice_world.hero.mp) != 90 or str(sacrifice_fight.turn) != "player":
		failures.append("an unaffordable Sacrifice must reject before mutating health, mana or turn state")
	# Mana Shield mirrors the browser free-cast path without changing the mana balance.
	var free_spell_world := WorldState.create(1121)
	free_spell_world["hero"] = {"class":"mage","level":1,"hp":100,"maxHp":100,"mp":0,"maxMp":100,"str":4,"int":10,"con":0,"dex":8,"gold":0,"inventory":[],"equipped":{},"spells":["fireball"],"buffs":[],"effects":[{"id":"manaShield","duration":2}],"cooldowns":{}}
	var free_spell_enemy := {"name":"Проверочный враг","enemyId":"goblin","persistentId":"free-mana-spell-test","hp":1000,"maxHp":1000,"attack":1,"defense":0,"exp":1,"gold":0,"boss":false,"dead":false,"drops":[],"dropSeed":21}
	var free_spell_fight := Combat.begin(free_spell_enemy)
	var free_spell_result: Dictionary = Combat.cast_spell(free_spell_world,free_spell_fight,"fireball")
	if not bool(free_spell_result.get("ok",false)) or int(free_spell_world.hero.mp) != 0:
		failures.append("Mana Shield must permit a spell cast without spending mana")

	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return
	print("World combat engine checks passed")
	quit(0)
