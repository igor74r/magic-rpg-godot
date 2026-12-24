extends SceneTree

const AchievementEngine = preload("res://godot/scripts/world_achievement_engine.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures: Array[String] = []
	var world := {"hero":{
		"level":10,"gold":100,"riftBest":50,
		"storyShards":{"flame":true,"ice":true,"blood":true},
		"stats":{"kills":{"goblin":10,"skeleton":10,"wolf":5,"ancient-dragon":1},
			"goldEarned":1000,"eliteKills":5,"bossKills":2,"chestsOpened":10,"dailyChestsOpened":3}
	}}
	var unlocked := AchievementEngine.evaluate(world)
	if unlocked.size() != AchievementEngine.DEFINITIONS.size():
		failures.append("all achievement conditions must unlock exactly once when every objective is met")
	if AchievementEngine.unlocked_count(world.hero) != AchievementEngine.DEFINITIONS.size():
		failures.append("unlocked count must include only known achievement ids")
	var expected_gold := 100
	for entry in AchievementEngine.DEFINITIONS:
		expected_gold += int(entry.reward)
	if int(world.hero.gold) != expected_gold:
		failures.append("achievement rewards must be credited exactly once")
	if not AchievementEngine.evaluate(world).is_empty():
		failures.append("already unlocked achievements must never pay twice")
	if int(world.hero.gold) != expected_gold:
		failures.append("repeat evaluation must not change gold")

	var partial := {"hero":{"level":1,"gold":0,"stats":{"kills":{}}}}
	var partial_unlocks := AchievementEngine.evaluate(partial)
	if partial_unlocks.size() != 0 or partial.hero.achievements.size() != 0:
		failures.append("progress below every achievement objective must not unlock an achievement")
	var overflow := {"hero":{"level":1,"gold":2147483646,"stats":{"kills":{"goblin":1}}}}
	var overflow_unlocks := AchievementEngine.evaluate(overflow)
	if overflow_unlocks.size() != 0 or overflow.hero.achievements.size() != 0:
		failures.append("reward overflow must not grant an achievement without its reward")


	var progress_world := {"hero":{"level":4,"gold":0,"stats":{"kills":{"goblin":6}}}}
	var goblin_definition: Dictionary = {}
	for definition in AchievementEngine.DEFINITIONS:
		if str(definition.id) == "goblin-slayer":
			goblin_definition = definition
	var progress := AchievementEngine.get_progress(progress_world, goblin_definition)
	if int(progress.get("current", -1)) != 6 or int(progress.get("target", -1)) != 10 or bool(progress.get("complete", true)):
		failures.append("achievement progress view must expose accurate partial progress")
	progress_world.hero.stats.kills.goblin = 10
	progress = AchievementEngine.get_progress(progress_world, goblin_definition)
	if int(progress.get("current", -1)) != 10 or not bool(progress.get("complete", false)):
		failures.append("achievement progress must clamp at target and report completion")
	if AchievementEngine.ICONS.size() != AchievementEngine.DEFINITIONS.size():
		failures.append("every achievement must have a native UI icon")

	# Browser parity: achievement counters accept only nonnegative safe integers.
	var malformed_counts := ["10", true, -1, 1.5, 9007199254740992]
	for invalid_count in malformed_counts:
		var invalid_world := {"hero":{"level":1,"gold":0,"stats":{"kills":{"goblin":invalid_count},"goldEarned":invalid_count}}}
		var invalid_progress := AchievementEngine.progress_value(invalid_world, goblin_definition)
		if invalid_progress != 0:
			failures.append("malformed kill counters must not be coerced into achievement progress: %s" % str(invalid_count))
		if not AchievementEngine.evaluate(invalid_world).is_empty():
			failures.append("malformed achievement counters must not unlock rewards: %s" % str(invalid_count))
	var invalid_gold_world := {"hero":{"level":10,"gold":"0","stats":{"kills":{"goblin":10}}}}
	var invalid_gold_unlocks := AchievementEngine.evaluate(invalid_gold_world)
	if not invalid_gold_unlocks.is_empty() or str(invalid_gold_world.hero.gold) != "0" or invalid_gold_world.hero.has("achievements"):
		failures.append("malformed gold must reject achievement evaluation without overwriting save data")
	var fractional_gold_world := {"hero":{"level":10,"gold":0.5,"stats":{"kills":{"goblin":10}}}}
	if not AchievementEngine.evaluate(fractional_gold_world).is_empty() or float(fractional_gold_world.hero.gold) != 0.5:
		failures.append("fractional gold must not be truncated during achievement evaluation")
	var safe_total_world := {"hero":{"gold":0,"stats":{"kills":{"goblin":9007199254740991,"wolf":10}}}}
	if AchievementEngine.progress_value(safe_total_world, {"metric":"total_kills","key":""}) != 9007199254740991:
		failures.append("total kill progress must saturate at the JavaScript safe-integer limit")

	if failures.is_empty():
		print("PASS: native achievement conditions, one-time rewards and overflow safety")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
