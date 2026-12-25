extends SceneTree

const WorldState = preload("res://godot/scripts/world_state.gd")
const WorldGraph = preload("res://godot/scripts/world_graph.gd")
const ClassCatalog = preload("res://godot/scripts/world_class_catalog.gd")
const Combat = preload("res://godot/scripts/world_combat_engine.gd")
const Campaign = preload("res://godot/scripts/world_campaign_engine.gd")
const CampaignCatalog = preload("res://godot/scripts/world_campaign_catalog.gd")
const Tower = preload("res://godot/scripts/world_tower_engine.gd")
const Rift = preload("res://godot/scripts/world_rift_engine.gd")
const SaveRepository = preload("res://godot/scripts/save_repository.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures: Array[String] = []

	# Verify every playable class can be selected and complete a real combat turn.
	for class_id in ClassCatalog.class_ids():
		var class_world := WorldState.create(26001226)
		var selection: Dictionary = Combat.select_class(class_world, class_id)
		if not bool(selection.get("ok", false)):
			failures.append("class selection failed: %s" % class_id)
			continue
		var class_hero: Dictionary = class_world.get("hero", {})
		class_hero["str"] = 50000
		class_hero["hp"] = int(class_hero.get("maxHp", 1))
		class_hero["mp"] = int(class_hero.get("maxMp", 0))
		class_world["hero"] = class_hero
		class_world["currentRegionId"] = "village"
		var class_enemy := {
			"enemyId":"goblin", "persistentId":"class-smoke-%s" % class_id,
			"name":"Проверочный гоблин", "hp":1, "maxHp":1, "attack":1,
			"defense":0, "exp":1, "gold":1, "drops":[], "dropSeed":1,
			"boss":false, "elite":false, "dead":false, "state":"idle"
		}
		var class_combat: Dictionary = Combat.begin(class_enemy)
		var class_result: Dictionary = Combat.player_attack(class_world, class_combat)
		if not bool(class_result.get("ok", false)) or str(class_combat.get("result", "")) != "victory":
			failures.append("class could not finish combat: %s" % class_id)

	# Play the authored five-act campaign by defeating mission enemies through
	# the actual combat victory/reward path, not by incrementing counters directly.
	var world := WorldState.create(26001226)
	var selected: Dictionary = Combat.select_class(world, "warrior")
	if not bool(selected.get("ok", false)):
		failures.append("warrior campaign character could not be created")
	var hero: Dictionary = world.get("hero", {})
	hero["str"] = 50000
	hero["con"] = 50000
	hero["hp"] = int(hero.get("maxHp", 1))
	hero["gold"] = 0
	world["hero"] = hero
	var defeated_missions := 0
	var battle_number := 0
	for mission in CampaignCatalog.all_missions():
		var mission_id := str(mission.get("id", ""))
		var location_id := str(mission.get("locationId", ""))
		var enemy_id := str(mission.get("enemyId", ""))
		if not Campaign.accept(world.hero, mission_id):
			failures.append("mission could not be accepted in order: %s" % mission_id)
			continue
		world["currentRegionId"] = location_id
		for kill_index in range(maxi(1, int(mission.get("count", 1)))):
			battle_number += 1
			var is_dragon := ["flame-lord", "ice-queen", "ancient-dragon"].has(enemy_id)
			var enemy := {
				"enemyId":enemy_id, "persistentId":"playthrough-%s-%d" % [mission_id, kill_index],
				"name":enemy_id, "hp":1, "maxHp":1, "attack":1, "defense":0,
				"exp":0, "gold":0, "drops":[], "dropSeed":battle_number,
				"boss":is_dragon, "elite":false, "dead":false, "state":"idle"
			}
			var combat: Dictionary = Combat.begin(enemy)
			var result: Dictionary = Combat.player_attack(world, combat)
			if not bool(result.get("ok", false)) or str(combat.get("result", "")) != "victory":
				failures.append("real combat victory failed for %s kill %d" % [mission_id, kill_index + 1])
				break
		var claim: Dictionary = Campaign.claim(world.hero)
		if not bool(claim.get("ok", false)) or world.hero.get("campaignClaimed", {}).get(mission_id, false) != true:
			failures.append("mission reward could not be claimed: %s" % mission_id)
		else:
			defeated_missions += 1

	var progress: Dictionary = Campaign.campaign_progress(world.hero)
	if defeated_missions != 25 or int(progress.get("completed", 0)) != 25 or not bool(progress.get("complete", false)):
		failures.append("campaign did not complete all 25 missions")
	if not Campaign.can_complete_main_quest(world):
		failures.append("main story ending gate did not unlock after the three dragon victories")
	if not Campaign.is_rift_ready(world):
		failures.append("Rift did not unlock after the Blood Crown victory")

	# Exercise the connected world graph from the real starting region.
	var reachable: Array = WorldGraph.reachable_from("village")
	if reachable.size() != WorldGraph.region_ids().size():
		failures.append("world graph contains regions unreachable from the starting village")
	for region_id in WorldGraph.region_ids():
		for neighbor_id in WorldGraph.neighbors(str(region_id)):
			if not WorldGraph.is_route(str(region_id), str(neighbor_id)):
				failures.append("world route is not bidirectional: %s -> %s" % [region_id, neighbor_id])

	# Complete every canonical Tower floor queue and validate its persisted record.
	world.hero["level"] = 100
	world.hero["towerBest"] = 0
	for floor_number in range(1, Tower.MAX_FLOOR + 1):
		world.hero["towerBest"] = floor_number - 1
		var entry: Dictionary = Tower.begin_floor(world)
		if not bool(entry.get("ok", false)) or int(entry.get("floor", 0)) != floor_number:
			failures.append("Tower could not begin floor %d" % floor_number)
			break
		var guard := 0
		while bool(Tower.get_run(world).get("active", false)) and guard < 6:
			guard += 1
			var run: Dictionary = Tower.get_run(world)
			var queue: Array = run.get("enemies", [])
			var index := int(run.get("enemyIndex", 0))
			if index < 0 or index >= queue.size():
				failures.append("Tower floor %d has an invalid encounter index" % floor_number)
				break
			var enemy: Dictionary = queue[index].duplicate(true)
			enemy["hp"] = 0
			enemy["dead"] = true
			var completed: Dictionary = Tower.complete_encounter(world, enemy)
			if not bool(completed.get("ok", false)):
				failures.append("Tower rejected defeated encounter on floor %d" % floor_number)
				break
		if bool(Tower.get_run(world).get("active", false)) or int(world.hero.get("towerBest", 0)) != floor_number:
			failures.append("Tower floor %d did not persist completion" % floor_number)
	if int(world.hero.get("towerBest", 0)) != Tower.MAX_FLOOR:
		failures.append("Tower 40-floor completion record missing")

	# Clear all 30 post-campaign Rift locations using the canonical run lifecycle.
	world["riftEnding"] = "open"
	var locations: Array = Campaign.rift_locations(100)
	if locations.size() != 30:
		failures.append("Rift catalog does not contain 30 locations")
	var cleared_locations := 0
	for location in locations:
		var location_id := str(location.get("id", ""))
		var started: Dictionary = Rift.begin_area(world, location_id)
		if not bool(started.get("ok", false)):
			failures.append("Rift area could not start: %s" % location_id)
			continue
		var rift_enemy: Dictionary = started.get("enemy", {}).duplicate(true)
		rift_enemy["hp"] = 0
		rift_enemy["dead"] = true
		var cleared: Dictionary = Rift.complete_area(world, rift_enemy)
		if not bool(cleared.get("ok", false)):
			failures.append("Rift area could not be completed: %s" % location_id)
		else:
			cleared_locations += 1
	if cleared_locations != 30 or Campaign.get_rift_cleared_count(world.hero) != 30:
		failures.append("not all 30 Rift locations were recorded as cleared")

	# Verify that campaign, ending, Tower and Rift progression survive normalization.
	var restored := WorldState.normalize(world, 26001226)
	var restored_progress: Dictionary = Campaign.campaign_progress(restored.get("hero", {}))
	if int(restored_progress.get("completed", 0)) != 25:
		failures.append("campaign progress was lost during world normalization")
	if int(restored.get("hero", {}).get("towerBest", 0)) != 40:
		failures.append("Tower record was lost during world normalization")
	if Campaign.get_rift_cleared_count(restored.get("hero", {})) != 30:
		failures.append("Rift area records were lost during world normalization")
	if not Campaign.is_rift_ready(restored):
		failures.append("Rift ending state was lost during world normalization")

	if failures.is_empty():
		print("PASS: all playable classes selected and won a real combat encounter")
		print("PASS: all 25 story missions completed through combat victory and reward claiming")
		print("PASS: all three story dragons defeated and the main story/Rift gates unlocked")
		print("PASS: all world regions are reachable through the connected region graph")
		print("PASS: all 40 Tower floor queues completed and the record persisted")
		print("PASS: all 30 Rift locations cleared and the records survived normalization")
		print("PASS: campaign and endgame progress survived world-state normalization")
		print("full_playthrough_test: OK")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
