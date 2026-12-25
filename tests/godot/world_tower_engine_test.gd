extends SceneTree
const Tower=preload("res://godot/scripts/world_tower_engine.gd")
const WorldState=preload("res://godot/scripts/world_state.gd")
func _initialize()->void:
	var failures:Array[String]=[]
	if Tower.multipliers(1).hpMult!=1.0 or Tower.multipliers(40).hpMult<4.0: failures.append("tower multiplier curve")
	if not bool(Tower.floor_definition(5).guardian) or bool(Tower.floor_definition(4).guardian): failures.append("guardian every fifth floor")
	var browser_floor_one:Array=Tower.floor_definition(1).get("enemyIds",[])
	if browser_floor_one != ["goblin","goblin","skeleton","thorn-stalker"]:
		failures.append("Tower floor one must preserve browser source roster ordering and duplicate goblins")
	var EnemyCatalog = preload("res://godot/scripts/world_enemy_catalog.gd")
	var RegionCatalog = preload("res://godot/scripts/world_region_catalog.gd")
	var tower_seed_world := WorldState.create(9900)
	for floor_number in range(1, Tower.MAX_FLOOR + 1):
		var definition: Dictionary = Tower.floor_definition(floor_number)
		if not RegionCatalog.REGIONS.has(str(definition.get("sourceId", ""))):
			failures.append("floor %d must reference a real region" % floor_number)
		var generated_ids: Array[String] = []
		for enemy_index in range(definition.get("enemyIds", []).size()):
			var generated_enemy: Dictionary = Tower._enemy(tower_seed_world, str(definition.enemyIds[enemy_index]), floor_number, enemy_index)
			var generated_id := str(generated_enemy.get("persistentId", ""))
			if generated_enemy.is_empty() or generated_id.is_empty() or generated_ids.has(generated_id):
				failures.append("floor %d must generate unique, valid enemy identities" % floor_number)
			generated_ids.append(generated_id)
			if int(generated_enemy.get("hp", 0)) != int(generated_enemy.get("maxHp", -1)) or int(generated_enemy.get("towerFloor", 0)) != floor_number:
				failures.append("floor %d enemy must start with full health and correct floor metadata" % floor_number)
		for enemy_id in definition.get("enemyIds", []):
			if EnemyCatalog.get_enemy(str(enemy_id)).is_empty():
				failures.append("floor %d references missing enemy %s" % [floor_number, str(enemy_id)])
		if bool(definition.get("guardian", false)) and definition.get("enemyIds", []).size() != 5:
			failures.append("guardian floor %d must contain four regular enemies and one guardian" % floor_number)
		if not bool(definition.get("guardian", false)) and definition.get("enemyIds", []).size() != 4:
			failures.append("regular floor %d must contain exactly four enemies" % floor_number)
	var reward_world:=WorldState.create(4400)
	reward_world["hero"]={"level":60,"ngPlus":2,"towerBest":0,"campaignClaimed":{}}
	var reward_enemy:Dictionary=Tower._enemy(reward_world,"goblin",5,0)
	var reward_base:Dictionary=EnemyCatalog.get_enemy("goblin")
	var reward_mult:Dictionary=Tower.multipliers(5)
	var expected_tower_exp:=int(round(float(reward_base.get("exp",0))*float(reward_mult.expMult)*1.6))
	var expected_tower_hp:=int(round(float(reward_base.get("hp",1))*float(reward_mult.hpMult)*2.0))
	var expected_tower_attack:=int(round(float(reward_base.get("attack",1))*float(reward_mult.atkMult)*1.6))
	if int(reward_enemy.get("hp",0))!=expected_tower_hp or int(reward_enemy.get("attack",0))!=expected_tower_attack:
		failures.append("Tower enemy HP and attack must include New Game Plus and floor scaling")
	var expected_tower_gold:=int(round(float(reward_base.get("gold",0))*0.15*1.0*1.6*float(reward_mult.goldMult)))
	if int(reward_enemy.get("exp",0))!=expected_tower_exp:
		failures.append("Tower experience must include both floor and New Game Plus multipliers")
	if int(reward_enemy.get("gold",0))!=expected_tower_gold:
		failures.append("Tower gold must include 15 percent base reward, act economy, NG+ and floor multipliers")
	var world:=WorldState.create(4455)
	world["hero"]={"level":1,"classChosen":true,"towerBest":0,"class":"warrior","hp":100,"maxHp":100,"attack":1000,"defense":10,"inventory":[],"gold":0,"exp":0}
	var entered:=Tower.begin_floor(world)
	if not bool(entered.get("ok",false)) or int(entered.get("floor",0))!=1: failures.append("new hero enters floor one")
	var run:=Tower.get_run(world)
	if not bool(run.get("active",false)) or run.get("enemies",[]).is_empty(): failures.append("floor queue persisted")
	var enemy:Dictionary=run.enemies[0]
	if not Tower.sync_encounter(world,enemy): failures.append("enemy state sync")
	var forged:=enemy.duplicate(true)
	forged["persistentId"]="forged-tower-enemy"
	if Tower.sync_encounter(world,forged): failures.append("forged Tower enemy identity must not sync")
	var wrong_enemy_id:=enemy.duplicate(true)
	wrong_enemy_id["enemyId"]="forged-enemy"
	if bool(Tower.complete_encounter(world,wrong_enemy_id).get("ok",false)): failures.append("forged Tower enemy type must not complete an encounter")
	var wrong_floor:=enemy.duplicate(true)
	wrong_floor["towerFloor"]=2
	if bool(Tower.complete_encounter(world,wrong_floor).get("ok",false)): failures.append("enemy from another Tower floor must not complete an encounter")
	if bool(Tower.complete_encounter(world,enemy).get("ok",false)): failures.append("live Tower enemy must not complete an encounter")
	enemy["hp"]=0
	enemy["dead"]=true
	var result:=Tower.complete_encounter(world,enemy)
	if not bool(result.get("ok",false)): failures.append("victory advances floor queue")
	if bool(Tower.complete_encounter(world,enemy).get("ok",false)): failures.append("the same Tower victory must not advance the queue twice")
	var resumed_state:=WorldState.normalize(world,4455)
	if not bool(resumed_state.towerRun.get("active",false)) or int(resumed_state.towerRun.get("enemyIndex",0))!=1:
		failures.append("active tower save must allow already defeated enemies in its queue")
	var corrupted := resumed_state.duplicate(true)
	corrupted.towerRun.enemies[0]["hp"] = 1
	corrupted.towerRun.enemies[0]["dead"] = false
	var rejected := WorldState.normalize(corrupted, 4455)
	if bool(rejected.towerRun.get("active", false)):
		failures.append("tower save must reject a queue whose prior encounter is not defeated")
	var wrong_composition := resumed_state.duplicate(true)
	wrong_composition.towerRun.enemies[1]["enemyId"] = "forged-enemy"
	if bool(WorldState.normalize(wrong_composition, 4455).towerRun.get("active", false)):
		failures.append("tower save must reject an enemy outside the canonical floor composition")
	var wrong_region := resumed_state.duplicate(true)
	wrong_region.towerRun["sourceId"] = "unknown-region"
	if bool(WorldState.normalize(wrong_region, 4455).towerRun.get("active", false)):
		failures.append("tower save must reject a mismatched floor region")
	var guardian_world:=WorldState.create(5566)
	guardian_world["hero"]={"level":10,"classChosen":true,"towerBest":4,"class":"warrior","hp":100,"maxHp":100,"attack":100,"defense":10,"inventory":[],"gold":0,"exp":0}
	var guardian_entry:=Tower.begin_floor(guardian_world)
	if not bool(guardian_entry.get("ok",false)) or not bool(Tower.get_run(guardian_world).get("guardian",false)):
		failures.append("fifth floor must include a guardian encounter")
	var bad:=WorldState.create(7788)
	bad["hero"]={"towerBest":99}
	bad["towerRun"]={"active":true,"floor":99,"enemyIndex":0,"enemies":[]}
	var normalized:=WorldState.normalize(bad,7788)
	if int(normalized.hero.towerBest)!=40 or bool(normalized.towerRun.get("active",false)): failures.append("invalid tower save sanitized")
	if failures.is_empty():
		print("PASS: tower floor scaling, guardians, queue and save validation")
		quit(0)
	else:
		for failure in failures: push_error(failure)
		quit(1)
