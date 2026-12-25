extends SceneTree

const Daily = preload("res://godot/scripts/world_daily_quest_engine.gd")
const WorldState = preload("res://godot/scripts/world_state.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures: Array[String] = []
	var world := WorldState.create(20261108)
	world["hero"] = {"level": 1, "gold": 0, "exp": 0}
	world["dailyQuests"] = {
		"date": Daily.today_key(),
		"list": [
			{"id": "q-rift-floor", "current": 0, "completed": false, "claimed": false},
			{"id": "q-kill-any", "current": 0, "completed": false, "claimed": false},
			{"id": "q-chest", "current": 0, "completed": false, "claimed": false}
		]
	}

	Daily.set_progress(world, "rift", "floor", 2)
	Daily.set_progress(world, "rift", "floor", 1)
	var quests: Array = Daily.get_quests(world)
	var rift_quest: Dictionary = {}
	for quest in quests:
		if str(quest.get("id", "")) == "q-rift-floor":
			rift_quest = quest
	if int(rift_quest.get("current", 0)) != 2:
		failures.append("cumulative floor progress must not move backwards")
	Daily.set_progress(world, "rift", "floor", 3)
	quests = Daily.get_quests(world)
	for quest in quests:
		if str(quest.get("id", "")) == "q-rift-floor":
			rift_quest = quest
	if int(rift_quest.get("current", 0)) != 3 or not bool(rift_quest.get("completed", false)):
		failures.append("reaching the third Rift floor must complete the daily objective")

	Daily.update_progress(world, "kill", "goblin", 2)
	quests = Daily.get_quests(world)
	for quest in quests:
		if str(quest.get("id", "")) == "q-kill-any":
			if int(quest.get("current", 0)) != 2:
				failures.append("generic kill objectives must count specific enemy kills")
		if str(quest.get("id", "")) == "q-chest" and int(quest.get("current", 0)) != 0:
			failures.append("unrelated objective progress must remain unchanged")


	# Daily quests: imported browser Date.now() timestamps must survive
	# exactly 24 hours and rotate only after the rolling window expires.
	var quest_clock := 1700000000000
	var browser_quest_world := WorldState.create(9090)
	browser_quest_world["dailyQuests"] = {
		"date": quest_clock,
		"list": [
			{"id":"q-kill-any","current":4,"claimed":false},
			{"id":"q-kill-goblin","current":2,"claimed":false},
			{"id":"q-chest","current":1,"claimed":false}
		]
	}
	var exact_quest_boundary: Array = Daily.get_quests(browser_quest_world, quest_clock + 86400000)
	if exact_quest_boundary.size() != 3 or str(exact_quest_boundary[0].get("id","")) != "q-kill-any" or int(exact_quest_boundary[0].get("current",0)) != 4:
		failures.append("browser daily quests and progress must persist at exactly 24 hours")
	if int(browser_quest_world.dailyQuests.get("date",0)) != quest_clock:
		failures.append("daily quest normalization must preserve the original browser millisecond timestamp")
	var expired_quest_window: Array = Daily.get_quests(browser_quest_world, quest_clock + 86400001)
	if expired_quest_window.size() != 3 or int(browser_quest_world.dailyQuests.get("date",0)) != quest_clock + 86400001:
		failures.append("daily quests must rotate only after more than 24 hours and save the new millisecond timestamp")
	var malformed_progress_world := WorldState.create(9093)
	malformed_progress_world["dailyQuests"] = {"date": quest_clock, "list": [
		{"id":"q-kill-any","current":2.5,"claimed":true},
		{"id":"q-kill-goblin","current":2,"claimed":false},
		{"id":"q-chest","current":1,"claimed":false}
	]}
	var malformed_progress: Array = Daily.get_quests(malformed_progress_world, quest_clock + 1000)
	if int(malformed_progress[0].get("current",-1)) != 0 or bool(malformed_progress[0].get("claimed",true)):
		failures.append("fractional browser quest progress and an unearned claimed flag must normalize safely")
	var invalid_quest_date_world := WorldState.create(9091)
	invalid_quest_date_world["dailyQuests"] = {"date": quest_clock + 5000, "list": browser_quest_world.dailyQuests.list}
	Daily.get_quests(invalid_quest_date_world, quest_clock)
	if int(invalid_quest_date_world.dailyQuests.get("date",0)) != quest_clock:
		failures.append("future daily quest timestamps must be rejected and safely reset")
	var legacy_quest_world := WorldState.create(9092)
	legacy_quest_world["dailyQuests"] = {"date": Daily.today_key(), "list": [
		{"id":"q-kill-any","current":3},{"id":"q-kill-goblin","current":1},{"id":"q-chest","current":2}
	]}
	var legacy_quests: Array = Daily.get_quests(legacy_quest_world, quest_clock)
	if legacy_quests.size() != 3 or int(legacy_quests[0].get("current",0)) != 3 or int(legacy_quest_world.dailyQuests.get("date",0)) != quest_clock:
		failures.append("legacy native calendar-key quests must migrate without losing progress")

	# Daily quest reward parity: claim updates spendable gold, lifetime earnings,
	# experience and the claimed marker as one validated reward operation.
	var reward_world := WorldState.create(9094)
	reward_world["hero"] = {"level":1,"exp":0,"gold":10,"stats":{"goldEarned":5},"inventory":[],"achievements":[]}
	reward_world["dailyQuests"] = {"date":Daily.today_key(),"list":[
		{"id":"q-kill-any","current":10,"claimed":false},
		{"id":"q-kill-goblin","current":0,"claimed":false},
		{"id":"q-chest","current":0,"claimed":false}
	]}
	var reward_claim := Daily.claim(reward_world,"q-kill-any")
	if not bool(reward_claim.get("ok",false)) or int(reward_world.hero.gold) != 18 or int(reward_world.hero.stats.goldEarned) != 13 or int(reward_world.hero.exp) != 50:
		failures.append("daily quest reward must credit gold, lifetime-earned gold and experience")
	if not bool(reward_world.dailyQuests.list[0].get("claimed",false)):
		failures.append("successful daily quest reward must persist the claimed marker")
	var invalid_reward_world := WorldState.create(9095)
	invalid_reward_world["hero"] = {"level":1,"exp":0,"gold":-1,"stats":{"goldEarned":0},"inventory":[]}
	invalid_reward_world["dailyQuests"] = {"date":Daily.today_key(),"list":[
		{"id":"q-kill-any","current":10,"claimed":false},
		{"id":"q-kill-goblin","current":0,"claimed":false},
		{"id":"q-chest","current":0,"claimed":false}
	]}
	var invalid_reward_claim := Daily.claim(invalid_reward_world,"q-kill-any")
	if bool(invalid_reward_claim.get("ok",true)) or bool(invalid_reward_world.dailyQuests.list[0].get("claimed",false)) or int(invalid_reward_world.hero.gold) != -1:
		failures.append("invalid daily quest reward balance must be rejected without mutating the claim")
	var invalid_earned_world := WorldState.create(9096)
	invalid_earned_world["hero"] = {"level":1,"exp":0,"gold":10,"stats":{"goldEarned":-1},"inventory":[]}
	invalid_earned_world["dailyQuests"] = {"date":Daily.today_key(),"list":[
		{"id":"q-kill-any","current":10,"claimed":false},
		{"id":"q-kill-goblin","current":0,"claimed":false},
		{"id":"q-chest","current":0,"claimed":false}
	]}
	var invalid_earned_claim := Daily.claim(invalid_earned_world,"q-kill-any")
	if bool(invalid_earned_claim.get("ok",true)) or bool(invalid_earned_world.dailyQuests.list[0].get("claimed",false)) or int(invalid_earned_world.hero.gold) != 10:
		failures.append("invalid lifetime-earned gold counter must reject the reward without partial credit")

	# Daily chest: rolling 24-hour cooldown, browser-millisecond timestamp parity,
	# one-time lifetime counters, item reward and achievement unlock.
	var chest_world := WorldState.create(8080)
	chest_world["hero"] = {"level": 1, "gold": 0, "stats": {"dailyChestAt": 0, "dailyChestsOpened": 0, "goldEarned": 0}, "inventory": [], "pendingLoot": []}
	var opened := Daily.open_daily_chest(chest_world, 200000000)
	if not bool(opened.get("ok", false)):
		failures.append("daily chest must open when no cooldown is active")
	if int(chest_world.hero.gold) != 8 or int(chest_world.hero.stats.goldEarned) != 8 or int(chest_world.hero.stats.dailyChestsOpened) != 1:
		failures.append("daily chest must credit gold and lifetime counters exactly once")
	if not ["health-potion", "mana-potion", "strong-health-potion", "strong-mana-potion"].has(str(opened.get("itemId", ""))) or chest_world.hero.inventory.size() != 1:
		failures.append("daily chest must award exactly one valid potion")
	var full_chest_world := WorldState.create(8087)
	var full_inventory: Array = []
	for index in range(30):
		full_inventory.append({"id":"ring-wolf-eye","qty":1})
	full_chest_world["hero"] = {"level":1,"gold":0,"str":1000,"stats":{"dailyChestAt":0,"dailyChestsOpened":0,"goldEarned":0},"inventory":full_inventory,"pendingLoot":[]}
	var full_chest := Daily.open_daily_chest(full_chest_world,200000000)
	if not bool(full_chest.get("ok",false)) or not bool(full_chest.get("itemStored",false)) or int(full_chest_world.hero.gold)!=8 or full_chest_world.hero.pendingLoot.size()!=1 or not ["health-potion","mana-potion","strong-health-potion","strong-mana-potion"].has(str(full_chest_world.hero.pendingLoot[0].get("id",""))):
		failures.append("daily chest must credit its reward and preserve the potion in pending loot when all inventory slots are occupied")
	var blocked := Daily.open_daily_chest(chest_world, 200000001)
	if bool(blocked.get("ok", false)) or int(blocked.get("remainingMs", 0)) != 86399999:
		failures.append("daily chest must enforce a rolling 24-hour cooldown")
	var ready_again := Daily.can_open_daily(chest_world, 286400000)
	if not ready_again:
		failures.append("daily chest must become available at the exact 24-hour boundary")
	var devotee_world := WorldState.create(8081)
	devotee_world["hero"] = {"level": 1, "gold": 0, "stats": {"dailyChestAt": 0, "dailyChestsOpened": 2, "goldEarned": 0}, "inventory": []}
	var devotee := Daily.open_daily_chest(devotee_world, 300000000)
	if not bool(devotee.get("ok", false)) or not devotee_world.hero.get("achievements", []).has("daily-devotee") or int(devotee_world.hero.gold) != 30:
		failures.append("third daily chest must unlock the daily devotee achievement and its reward")

	# Browser Number.isSafeInteger parity for reward balances and cooldown data.
	var float_reward_world := WorldState.create(8082)
	float_reward_world["hero"] = {"level":1,"gold":10.0,"stats":{"goldEarned":5.0},"inventory":[],"achievements":[]}
	float_reward_world["dailyQuests"] = {"date":Daily.today_key(),"list":[{"id":"q-kill-any","current":10,"claimed":false},{"id":"q-kill-goblin","current":0,"claimed":false},{"id":"q-chest","current":0,"claimed":false}]}
	var float_reward := Daily.claim(float_reward_world,"q-kill-any")
	if not bool(float_reward.get("ok",false)) or int(float_reward_world.hero.gold) != 18 or int(float_reward_world.hero.stats.goldEarned) != 13:
		failures.append("safe integral float reward balances must match browser Number.isSafeInteger semantics")
	var malformed_reward_values := ["10", true, -1, 1.5, 9007199254740992]
	for invalid_value in malformed_reward_values:
		var malformed_claim_world := WorldState.create(8083)
		malformed_claim_world["hero"] = {"level":1,"gold":invalid_value,"stats":{"goldEarned":5},"inventory":[]}
		malformed_claim_world["dailyQuests"] = {"date":Daily.today_key(),"list":[{"id":"q-kill-any","current":10,"claimed":false},{"id":"q-kill-goblin","current":0,"claimed":false},{"id":"q-chest","current":0,"claimed":false}]}
		var malformed_claim := Daily.claim(malformed_claim_world,"q-kill-any")
		if bool(malformed_claim.get("ok",true)) or bool(malformed_claim_world.dailyQuests.list[0].get("claimed",false)):
			failures.append("malformed gold must not claim daily quest rewards: %s" % str(invalid_value))
	var malformed_chest_world := WorldState.create(8084)
	malformed_chest_world["hero"] = {"level":1,"gold":0,"stats":{"dailyChestAt":"0","dailyChestsOpened":0,"goldEarned":0},"inventory":[]}
	if Daily.can_open_daily(malformed_chest_world,400000000):
		failures.append("daily chest cooldown checks must reject malformed stored timestamps")
	var malformed_chest_gold_world := WorldState.create(8086)
	malformed_chest_gold_world["hero"] = {"level":1,"gold":"0","stats":{"dailyChestAt":0,"dailyChestsOpened":0,"goldEarned":0},"inventory":[]}
	var malformed_chest_gold := Daily.open_daily_chest(malformed_chest_gold_world,400000000)
	if bool(malformed_chest_gold.get("ok",true)) or str(malformed_chest_gold_world.hero.gold) != "0":
		failures.append("daily chest rewards must reject malformed gold without mutating the balance")
	var unsafe_chest_world := WorldState.create(8085)
	unsafe_chest_world["hero"] = {"level":1,"gold":0,"stats":{"dailyChestAt":0,"dailyChestsOpened":9007199254740992,"goldEarned":0},"inventory":[]}
	var unsafe_chest := Daily.open_daily_chest(unsafe_chest_world,400000000)
	if bool(unsafe_chest.get("ok",true)) or int(unsafe_chest_world.hero.gold) != 0:
		failures.append("unsafe daily chest counters must reject rewards without mutating currency")

	if failures.is_empty():
		print("PASS: daily cumulative Rift progress and kill objective isolation")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
