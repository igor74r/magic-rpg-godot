extends Control

const WorldStateScript = preload("res://godot/scripts/world_state.gd")
const WorldStateRepositoryScript = preload("res://godot/scripts/world_state_repository.gd")
const WorldMapGeneratorScript = preload("res://godot/scripts/world_map_generator.gd")
const WorldMapViewScript = preload("res://godot/scripts/world_map_view.gd")
const EncounterGeneratorScript = preload("res://godot/scripts/world_encounter_generator.gd")
const RegionCatalogScript = preload("res://godot/scripts/world_region_catalog.gd")
const CombatEngineScript = preload("res://godot/scripts/world_combat_engine.gd")
const ClassCatalogScript = preload("res://godot/scripts/world_class_catalog.gd")
const WorldItemCatalogScript = preload("res://godot/scripts/world_item_catalog.gd")
const PassiveEngineScript = preload("res://godot/scripts/world_passive_engine.gd")
const PassiveTreeScript = preload("res://godot/scripts/world_passive_tree.gd")
const DailyQuestScript = preload("res://godot/scripts/world_daily_quest_engine.gd")
const AchievementEngineScript = preload("res://godot/scripts/world_achievement_engine.gd")
const ChroniclesCatalogScript = preload("res://godot/scripts/world_chronicles_catalog.gd")
const FactionEngineScript = preload("res://godot/scripts/world_faction_engine.gd")
const WorldEventEngineScript = preload("res://godot/scripts/world_event_engine.gd")
const CampaignScript = preload("res://godot/scripts/world_campaign_engine.gd")
const RiftEngineScript = preload("res://godot/scripts/world_rift_engine.gd")
const TowerEngineScript = preload("res://godot/scripts/world_tower_engine.gd")
const NpcCatalogScript = preload("res://godot/scripts/world_npc_catalog.gd")
const NpcEngineScript = preload("res://godot/scripts/world_npc_engine.gd")
const SaveRepositoryScript = preload("res://godot/scripts/save_repository.gd")

@onready var content: VBoxContainer = $MarginContainer/ScrollContainer/Content
@onready var status_label: Label = $MarginContainer/ScrollContainer/Content/StatusLabel

var world: Dictionary = {}
var routes_container: GridContainer
var region_label: Label
var detail_label: Label
var map_view: Control
var encounters_container: VBoxContainer
var combat_container: VBoxContainer
var inventory_container: VBoxContainer
var passives_container: VBoxContainer
var achievements_container: VBoxContainer
var chronicles_container: VBoxContainer
var factions_container: VBoxContainer
var world_events_container: VBoxContainer
var _event_save_elapsed := 0.0
var daily_quests_container: VBoxContainer
var campaign_container: VBoxContainer
var rift_container: VBoxContainer
var tower_container: VBoxContainer
var npc_container: VBoxContainer
var combat_state: Dictionary = {}
var merchant_stock: Array = []
var wandering_merchant_cell := Vector2i(-1, -1)
var browser_import_dialog: FileDialog
var browser_export_dialog: FileDialog


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_responsive_layout()


func _ready() -> void:
	world = WorldStateRepositoryScript.load_world()
	DailyQuestScript.get_quests(world)
	_build_exploration_ui()
	_refresh_exploration()


func _build_exploration_ui() -> void:
	_build_browser_save_controls()
	region_label = Label.new()
	region_label.add_theme_font_size_override("font_size", 24)
	_insert_before_spacer(region_label)
	detail_label = Label.new()
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_insert_before_spacer(detail_label)

	map_view = WorldMapViewScript.new()
	map_view.custom_minimum_size = Vector2(240, 180)
	map_view.connect("npc_clicked", Callable(self, "_on_map_npc_clicked"))
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_insert_before_spacer(map_view)

	var route_title := Label.new()
	route_title.text = "ДОСТУПНЫЕ ПУТИ"
	route_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(route_title)

	routes_container = GridContainer.new()
	routes_container.columns = 3
	routes_container.add_theme_constant_override("h_separation", 12)
	routes_container.add_theme_constant_override("v_separation", 12)
	_insert_before_spacer(routes_container)

	var encounter_title := Label.new()
	encounter_title.text = "ПРОТИВНИКИ РЕГИОНА"
	encounter_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(encounter_title)
	encounters_container = VBoxContainer.new()
	encounters_container.add_theme_constant_override("separation", 6)
	_insert_before_spacer(encounters_container)
	var inventory_title := Label.new()
	inventory_title.text = "ИНВЕНТАРЬ И СНАРЯЖЕНИЕ"
	inventory_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(inventory_title)
	inventory_container = VBoxContainer.new()
	inventory_container.add_theme_constant_override("separation", 4)
	_insert_before_spacer(inventory_container)
	var achievements_title := Label.new()
	achievements_title.text = "ДОСТИЖЕНИЯ"
	achievements_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(achievements_title)
	achievements_container = VBoxContainer.new()
	achievements_container.add_theme_constant_override("separation", 3)
	_insert_before_spacer(achievements_container)
	var chronicles_title := Label.new()
	chronicles_title.text = "ХРОНИКИ РАСКОЛОТОЙ ЗАРИ"
	chronicles_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(chronicles_title)
	chronicles_container = VBoxContainer.new()
	chronicles_container.add_theme_constant_override("separation", 8)
	_insert_before_spacer(chronicles_container)
	var factions_title := Label.new()
	factions_title.text = "РЕПУТАЦИЯ ФРАКЦИЙ"
	factions_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(factions_title)
	factions_container = VBoxContainer.new()
	factions_container.add_theme_constant_override("separation", 5)
	_insert_before_spacer(factions_container)
	var world_events_title := Label.new()
	world_events_title.text = "СОБЫТИЯ МИРА"
	world_events_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(world_events_title)
	world_events_container = VBoxContainer.new()
	world_events_container.add_theme_constant_override("separation", 5)
	_insert_before_spacer(world_events_container)
	var passives_title := Label.new()
	passives_title.text = "ДРЕВО ПАССИВНЫХ НАВЫКОВ"
	passives_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(passives_title)
	passives_container = VBoxContainer.new()
	passives_container.add_theme_constant_override("separation", 4)
	_insert_before_spacer(passives_container)
	var daily_title := Label.new()
	daily_title.text = "ЕЖЕДНЕВНЫЕ ПОРУЧЕНИЯ"
	daily_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(daily_title)
	daily_quests_container = VBoxContainer.new()
	daily_quests_container.add_theme_constant_override("separation", 4)
	_insert_before_spacer(daily_quests_container)
	var campaign_title := Label.new()
	campaign_title.text = "СЮЖЕТНАЯ КАМПАНИЯ"
	campaign_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(campaign_title)
	campaign_container = VBoxContainer.new()
	campaign_container.add_theme_constant_override("separation", 4)
	_insert_before_spacer(campaign_container)
	var rift_title := Label.new()
	rift_title.text = "РАЗЛОМ · ПОСЛЕСЮЖЕТНОЕ ИСПЫТАНИЕ"
	rift_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(rift_title)
	rift_container = VBoxContainer.new()
	rift_container.add_theme_constant_override("separation", 4)
	_insert_before_spacer(rift_container)
	var tower_title := Label.new()
	tower_title.text = "БАШНЯ ИСПЫТАНИЙ · 40 ЭТАЖЕЙ"
	tower_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(tower_title)
	tower_container = VBoxContainer.new()
	tower_container.add_theme_constant_override("separation", 4)
	_insert_before_spacer(tower_container)
	var npc_title := Label.new()
	npc_title.text = "ЖИТЕЛИ И СЛУЖБЫ РЕГИОНА"
	npc_title.add_theme_font_size_override("font_size", 16)
	_insert_before_spacer(npc_title)
	npc_container = VBoxContainer.new()
	npc_container.add_theme_constant_override("separation", 4)
	_insert_before_spacer(npc_container)
	combat_container = VBoxContainer.new()
	combat_container.add_theme_constant_override("separation", 6)
	_insert_before_spacer(combat_container)

	var hint := Label.new()
	hint.text = "Выбирай открытый путь, чтобы исследовать соседний регион. Прогресс сохраняется локально."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size", 13)
	_insert_before_spacer(hint)
	_update_responsive_layout()


func _update_responsive_layout() -> void:
	if routes_container == null or map_view == null:
		return
	var content_width := maxf(0.0, size.x - 48.0)
	routes_container.columns = 1 if content_width < 480.0 else (2 if content_width < 900.0 else 3)
	map_view.custom_minimum_size = Vector2(240, 180) if content_width < 480.0 else Vector2(320, 240)


func _build_browser_save_controls() -> void:
	var save_controls := HBoxContainer.new()
	save_controls.add_theme_constant_override("separation", 10)
	var import_button := Button.new()
	import_button.text = "Импорт браузерного сохранения"
	import_button.pressed.connect(_open_browser_import_dialog)
	save_controls.add_child(import_button)
	var export_button := Button.new()
	export_button.text = "Экспорт сохранения для браузера"
	export_button.pressed.connect(_open_browser_export_dialog)
	save_controls.add_child(export_button)
	_insert_before_spacer(save_controls)

	browser_import_dialog = FileDialog.new()
	browser_import_dialog.title = "Импорт сохранения Shards of the Rift"
	browser_import_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	browser_import_dialog.access = FileDialog.ACCESS_FILESYSTEM
	browser_import_dialog.filters = PackedStringArray(["*.json ; Browser save (*.json)"])
	browser_import_dialog.file_selected.connect(_on_browser_import_selected)
	add_child(browser_import_dialog)

	browser_export_dialog = FileDialog.new()
	browser_export_dialog.title = "Экспорт сохранения Shards of the Rift"
	browser_export_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	browser_export_dialog.access = FileDialog.ACCESS_FILESYSTEM
	browser_export_dialog.filters = PackedStringArray(["*.json ; Browser save (*.json)"])
	browser_export_dialog.current_file = "shards-of-the-rift-save.json"
	browser_export_dialog.file_selected.connect(_on_browser_export_selected)
	add_child(browser_export_dialog)


func _open_browser_import_dialog() -> void:
	browser_import_dialog.popup_centered_ratio(0.8)


func _open_browser_export_dialog() -> void:
	var payload := WorldStateRepositoryScript.to_browser_payload(world)
	if payload.is_empty() or not SaveRepositoryScript.is_browser_v18_payload(payload):
		status_label.text = "Экспорт недоступен: текущее состояние не удалось преобразовать в совместимое сохранение v18."
		return
	browser_export_dialog.popup_centered_ratio(0.8)


func _on_browser_import_selected(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		status_label.text = "Не удалось открыть файл сохранения: %s" % error_string(FileAccess.get_open_error())
		return
	var serialized := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(serialized)
	if not parsed is Dictionary:
		status_label.text = "Импорт отменён: файл не содержит корректное сохранение."
		return
	var source_version_label := str(parsed.get("version", 0))
	var migrated: Dictionary = SaveRepositoryScript.migrate_payload(parsed)
	if migrated.is_empty() or not SaveRepositoryScript.is_browser_v18_payload(migrated):
		status_label.text = "Импорт отменён: сохранение повреждено или его версия не поддерживается."
		return
	var imported: Dictionary = WorldStateRepositoryScript.from_browser_payload(migrated)
	if imported.is_empty():
		status_label.text = "Импорт отменён: не удалось преобразовать данные сохранения."
		return
	var save_error: Error = WorldStateRepositoryScript.save_world(imported)
	if save_error != OK:
		status_label.text = "Не удалось сохранить импортированные данные: %s" % error_string(save_error)
		return
	world = imported
	DailyQuestScript.get_quests(world)
	_refresh_exploration()
	status_label.text = "Браузерное сохранение v%s успешно импортировано и обновлено до v18." % source_version_label


func _on_browser_export_selected(path: String) -> void:
	var write_error: Error = WorldStateRepositoryScript.export_browser_payload(path, world)
	if write_error != OK:
		status_label.text = "Не удалось безопасно экспортировать сохранение: %s" % error_string(write_error)
		return
	status_label.text = "Сохранение браузерного формата v18 экспортировано: %s" % path


func _save_world_or_restore(snapshot: Dictionary, failure_prefix: String) -> bool:
	var save_error: Error = WorldStateRepositoryScript.save_world(world)
	if save_error == OK:
		return true
	world = snapshot
	status_label.text = "%s: %s" % [failure_prefix, error_string(save_error)]
	return false


func _save_combat_or_restore(world_snapshot: Dictionary, combat_snapshot: Dictionary, failure_prefix: String) -> bool:
	if _save_world_or_restore(world_snapshot, failure_prefix):
		return true
	combat_state = combat_snapshot
	return false


func _insert_before_spacer(node: Control) -> void:
	content.add_child(node)
	var spacer := content.get_node("Spacer")
	content.move_child(node, spacer.get_index())


func _refresh_exploration() -> void:
	var current := str(world.get("currentRegionId", "village"))
	var visits: Dictionary = world.get("regionVisits", {})
	var discovered: Array = world.get("discoveredRegions", [])
	region_label.text = "Текущий регион: %s" % _region_title(current)
	detail_label.text = "Посещений: %d    Открыто регионов: %d / %d" % [
		int(visits.get(current, 0)), discovered.size(), WorldGraph.region_ids().size()
	]
	status_label.text = "Мир сохранён. Исследуй открытые направления и возвращайся в уже посещённые места."
	var world_seed := int(world.get("seed", 1))
	var visit_index := int(visits.get(current, 1))
	var map_grid := WorldMapGeneratorScript.generate_map(current, 40, 30, world_seed, int(world.get("generatorVersion", 1)), visit_index)
	map_view.call("set_map", map_grid)
	_refresh_map_npcs(current, map_grid)
	
	_refresh_encounters(current, map_grid, world_seed, visit_index)
	_refresh_inventory()
	_refresh_chronicles()
	_refresh_factions()
	_refresh_world_events()
	for child in routes_container.get_children():
		child.queue_free()
	var exits := WorldGraph.neighbors(current)
	var available := 0
	var hero := CombatEngineScript.ensure_hero(world)
	for region_id in exits:
		if not WorldStateScript.can_travel(world, current, region_id):
			continue
		available += 1
		var route_button := Button.new()
		var story_access: Dictionary = CampaignScript.can_enter_location(hero,region_id)
		route_button.text = _region_title(region_id)
		if not bool(story_access.get("allowed",true)):
			var requirement: Dictionary = story_access.get("requirement",{})
			if str(story_access.get("reason",""))=="level":
				route_button.text += " · уровень %d" % int(requirement.get("requiredLevel",1))
			else:
				var required_mission := CampaignScript.get_mission(str(story_access.get("requiredMissionId","")))
				route_button.text += " · после: %s" % str(required_mission.get("title",story_access.get("requiredMissionId","сюжет")))
			route_button.disabled = true
		route_button.custom_minimum_size = Vector2(190, 48)
		route_button.pressed.connect(_travel_to.bind(region_id))
		routes_container.add_child(route_button)
	if available == 0:
		var no_routes := Label.new()
		no_routes.text = "Нет открытых путей."
		routes_container.add_child(no_routes)


func _refresh_encounters(region_id: String, map_grid: Array, world_seed: int, visit_index: int) -> void:
	for child in encounters_container.get_children():
		child.queue_free()
	if RegionCatalogScript.is_safe(region_id):
		var safe_label := Label.new()
		safe_label.text = "Здесь безопасно. Противников нет."
		encounters_container.add_child(safe_label)
		return
	var record := WorldStateScript.get_region_record(world, region_id)
	var threat := int(record.get("securityThreat", 0))
	var hero := CombatEngineScript.ensure_hero(world)
	var enemies := EncounterGeneratorScript.generate(
		region_id, map_grid, world_seed, int(world.get("generatorVersion", 1)),
		visit_index, Vector2i(20, 15), threat, str(world.get("difficulty", "normal")),
		int(hero.get("ngPlus", 0)), str(hero.get("activeCampaignMission", "")), int(hero.get("level", 1))
	)
	WorldStateScript.apply_region_persistence(world, region_id, enemies, [])
	var alive_count := 0
	for enemy in enemies:
		if enemy.get("dead", false):
			continue
		alive_count += 1
		var enemy_button := Button.new()
		enemy_button.text = "%s %s — HP %d / ATK %d" % [str(enemy.get("emoji", "👾")), str(enemy.get("name", enemy.get("enemyId", "Противник"))), int(enemy.get("hp", 0)), int(enemy.get("attack", 0))]
		enemy_button.pressed.connect(_begin_combat.bind(enemy))
		encounters_container.add_child(enemy_button)
		var tags: Array[String] = []
		if enemy.get("boss", false):
			tags.append("БОСС")
		elif enemy.get("elite", false):
			tags.append("ЭЛИТА")
		if not str(enemy.get("modifier", "")).is_empty():
			tags.append(str(enemy.modifier).to_upper())
		if not tags.is_empty():
			var enemy_label := Label.new()
			enemy_label.text = "[%s]" % ", ".join(tags)
			enemy_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			encounters_container.add_child(enemy_label)
	if alive_count == 0:
		var cleared := Label.new()
		cleared.text = "В этом посещении активных противников нет."
		encounters_container.add_child(cleared)
	var summary := Label.new()
	summary.text = "Активных противников: %d" % alive_count
	summary.add_theme_font_size_override("font_size", 12)
	encounters_container.add_child(summary)



func _refresh_inventory() -> void:
	for child in inventory_container.get_children():
		child.queue_free()
	var hero := CombatEngineScript.ensure_hero(world)
	if not bool(hero.get("classChosen", false)):
		var class_title := Label.new()
		class_title.text = "ВЫБЕРИ КЛАСС ГЕРОЯ"
		inventory_container.add_child(class_title)
		for class_id in ClassCatalogScript.class_ids():
			var class_data: Dictionary = ClassCatalogScript.get_class_definition(str(class_id))
			var class_button := Button.new()
			class_button.text = "%s %s — HP %d / ресурс %d" % [str(class_data.emoji),str(class_data.name),int(class_data.maxHp),int(class_data.maxMp)]
			class_button.pressed.connect(_select_hero_class.bind(str(class_id)))
			inventory_container.add_child(class_button)
	var heading := Label.new()
	heading.text = "HP %d/%d · Ресурс %d/%d · Предметов: %d" % [int(hero.hp),int(hero.maxHp),int(hero.mp),int(hero.maxMp),hero.inventory.size()]
	inventory_container.add_child(heading)
	var pending_loot: Array = hero.get("pendingLoot", []) if hero.get("pendingLoot", []) is Array else []
	if not pending_loot.is_empty():
		var pending_heading := Label.new()
		pending_heading.text = "ОТЛОЖЕННЫЕ НАГРАДЫ · %d" % pending_loot.size()
		inventory_container.add_child(pending_heading)
		for pending_index in range(pending_loot.size()):
			var pending_entry: Variant = pending_loot[pending_index]
			if not pending_entry is Dictionary:
				continue
			var pending_item := WorldItemCatalogScript.get_item(str(pending_entry.get("id", "")))
			if pending_item.is_empty():
				continue
			var pending_button := Button.new()
			pending_button.text = "Забрать: %s ×%d" % [str(pending_item.get("name", "Предмет")), int(pending_entry.get("qty", 1))]
			pending_button.pressed.connect(_claim_pending_loot.bind(pending_index))
			inventory_container.add_child(pending_button)
	for index in range(hero.inventory.size()):
		var instance: Dictionary = hero.inventory[index]
		var item := WorldItemCatalogScript.get_item(str(instance.get("id","")))
		if item.is_empty():
			continue
		var button := Button.new()
		button.text = "%s %s ×%d" % [str(item.get("icon","")),str(item.get("name","Предмет")),int(instance.get("qty",1))]
		var item_type := str(item.get("type",""))
		if item_type in ["weapon","head","shoulders","chest","gloves","legs","boots","shield","ring","amulet","cloak","armor"]:
			button.pressed.connect(_equip_inventory_item.bind(index))
		elif item_type in ["consumable","scroll"]:
			button.pressed.connect(_use_inventory_item.bind(str(instance.id)))
		else:
			button.disabled = true
		inventory_container.add_child(button)
	_refresh_daily_quests()
	_refresh_campaign()
	_refresh_rift()
	_refresh_tower()
	_refresh_npcs()
	_refresh_passives()
	_refresh_achievements()



func _refresh_tower() -> void:
	for child in tower_container.get_children():
		child.queue_free()
	var hero := CombatEngineScript.ensure_hero(world)
	var best := TowerEngineScript.best_floor(hero)
	var summary := Label.new()
	summary.text = "Лучший этаж: %d/40 · Стражи на каждом пятом этаже" % best
	tower_container.add_child(summary)
	var run := TowerEngineScript.get_run(world)
	if bool(run.get("active", false)):
		var queue: Array = run.get("enemies", [])
		var label := Label.new()
		label.text = "Активно: этаж %d · противник %d/%d" % [int(run.get("floor", 1)), int(run.get("enemyIndex", 0)) + 1, queue.size()]
		tower_container.add_child(label)
		var resume := Button.new()
		resume.text = "Продолжить Башню"
		resume.pressed.connect(_resume_tower)
		tower_container.add_child(resume)
		var abandon := Button.new()
		abandon.text = "Покинуть Башню"
		abandon.pressed.connect(_abandon_tower)
		tower_container.add_child(abandon)
	else:
		var start := Button.new()
		start.text = "Начать испытание · этаж %d" % TowerEngineScript.start_floor(hero)
		start.disabled = not bool(hero.get("classChosen", false))
		start.pressed.connect(_start_tower)
		tower_container.add_child(start)


func _start_tower() -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary = TowerEngineScript.begin_floor(world)
	if not bool(result.get("ok", false)):
		status_label.text = str(result.get("message", "Не удалось начать Башню."))
		return
	if not _save_world_or_restore(snapshot, "Вход в Башню отменён"):
		_refresh_tower()
		return
	status_label.text = str(result.message)
	_begin_combat(result.enemy)
	_refresh_tower()


func _resume_tower() -> void:
	var run := TowerEngineScript.get_run(world)
	var queue: Array = run.get("enemies", [])
	var index := int(run.get("enemyIndex", -1))
	if index < 0 or index >= queue.size():
		status_label.text = "Сохранённый этаж повреждён."
		return
	_begin_combat(queue[index])


func _abandon_tower() -> void:
	var snapshot := world.duplicate(true)
	if TowerEngineScript.abandon(world):
		if not _save_world_or_restore(snapshot, "Выход из Башни отменён"):
			_refresh_tower()
			return
		status_label.text = "Вы покинули Башню. Рекорд не изменён."
	_refresh_tower()


func _complete_tower_victory(enemy: Dictionary) -> void:
	var result: Dictionary = TowerEngineScript.complete_encounter(world, enemy)
	if not bool(result.get("ok", false)):
		status_label.text += "\n" + str(result.get("message", ""))
		return
	status_label.text += "\n" + str(result.message)
	if not bool(result.get("floorComplete", false)):
		_begin_combat(result.enemy)
	else:
		_refresh_tower()


func _refresh_rift() -> void:
	for child in rift_container.get_children():
		child.queue_free()
	var hero := CombatEngineScript.ensure_hero(world)
	var cleared := CampaignScript.get_rift_cleared_count(hero)
	var best := int(hero.get("riftBest", 0))
	var summary := Label.new()
	summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	summary.text = "Очищено областей: %d/30 · лучший этаж: %d" % [cleared, best]
	rift_container.add_child(summary)
	if not RiftEngineScript.is_available(world):
		var locked := Label.new()
		locked.text = "Разлом откроется после победы над Кровавой Короной."
		rift_container.add_child(locked)
		return
	var run := RiftEngineScript.get_run(world)
	if bool(run.get("active", false)):
		var active := Label.new()
		active.text = "Прохождение активно: этаж %d · %s" % [int(run.get("floor", 1)), str(CampaignScript.get_rift_location(str(run.get("locationId", ""))).get("name", ""))]
		rift_container.add_child(active)
		var resume := Button.new()
		resume.text = "Продолжить бой в Разломе"
		resume.pressed.connect(_resume_rift)
		rift_container.add_child(resume)
		var abandon := Button.new()
		abandon.text = "Покинуть Разлом"
		abandon.pressed.connect(_abandon_rift)
		rift_container.add_child(abandon)
		return
	for location in RiftEngineScript.get_locations(world):
		var button := Button.new()
		var cleared_ids: Variant = hero.get("riftClearedLocations", [])
		var is_cleared: bool = cleared_ids is Array and cleared_ids.has(str(location.id))
		button.text = "%s %s%s" % ["✓" if is_cleared else "🌀", str(location.name), " · ур. %d" % int(location.minLevel) if not bool(location.unlocked) else ""]
		button.disabled = not bool(location.unlocked)
		button.pressed.connect(_start_rift_area.bind(str(location.id)))
		rift_container.add_child(button)


func _start_rift_area(location_id: String) -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary = RiftEngineScript.begin_area(world, location_id)
	if not bool(result.get("ok", false)):
		status_label.text = str(result.get("message", "Не удалось войти в Разлом."))
		return
	if not _save_world_or_restore(snapshot, "Вход в Разлом отменён"):
		_refresh_rift()
		return
	status_label.text = str(result.message)
	_begin_combat(result.enemy)
	_refresh_rift()


func _resume_rift() -> void:
	var run := RiftEngineScript.get_run(world)
	var enemy: Dictionary = run.get("enemy", {}) if run.get("enemy", {}) is Dictionary else {}
	if enemy.is_empty():
		status_label.text = "Сохранённый бой Разлома не найден. Покиньте Разлом и начните новый заход."
		return
	_begin_combat(enemy)


func _abandon_rift() -> void:
	var snapshot := world.duplicate(true)
	if RiftEngineScript.abandon(world):
		if not _save_world_or_restore(snapshot, "Выход из Разлома отменён"):
			_refresh_rift()
			return
		status_label.text = "Вы покинули Разлом. Рекорд не изменён."
	_refresh_rift()

func _refresh_daily_quests() -> void:
	for child in daily_quests_container.get_children():
		child.queue_free()
	var quests: Array = DailyQuestScript.get_quests(world)
	var title := Label.new()
	title.text = "ЕЖЕДНЕВНЫЕ ЗАДАНИЯ · %s" % str(world.dailyQuests.date)
	daily_quests_container.add_child(title)
	var chest_row := HBoxContainer.new()
	var chest_label := Label.new()
	chest_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var chest_remaining := DailyQuestScript.daily_chest_time_remaining(world)
	chest_label.text = "Ежедневный сундук · +8 золота и случайное зелье" if chest_remaining == 0 else "Следующий ежедневный сундук через %s" % _format_duration(chest_remaining)
	chest_row.add_child(chest_label)
	var chest_button := Button.new()
	chest_button.text = "Открыть сундук" if chest_remaining == 0 else "Ожидание"
	chest_button.disabled = not DailyQuestScript.can_open_daily(world)
	chest_button.pressed.connect(_open_daily_chest)
	chest_row.add_child(chest_button)
	daily_quests_container.add_child(chest_row)
	for quest in quests:
		var row := HBoxContainer.new()
		var label := Label.new()
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.text = "%s — %d/%d · +%d золота / %d опыта" % [str(quest.text),int(quest.current),int(quest.max),int(quest.gold),int(quest.exp)]
		row.add_child(label)
		var button := Button.new()
		button.text = "Получено" if bool(quest.claimed) else "Забрать" if bool(quest.completed) else "Выполняется"
		button.disabled = not bool(quest.completed) or bool(quest.claimed)
		button.pressed.connect(_claim_daily_quest.bind(str(quest.id)))
		row.add_child(button)
		daily_quests_container.add_child(row)



func _open_daily_chest() -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary = DailyQuestScript.open_daily_chest(world)
	if not bool(result.get("ok", false)):
		status_label.text = str(result.get("message", "Ежедневный сундук недоступен."))
		return
	var save_error: Error = WorldStateRepositoryScript.save_world(world)
	if save_error != OK:
		world = snapshot
		status_label.text = "Ежедневная награда отменена: не удалось сохранить мир (%s)." % error_string(save_error)
		return
	status_label.text = str(result.get("message", "Ежедневная награда получена."))
	for achievement in result.get("achievements", []):
		status_label.text += "\n🏆 %s (+%d золота)." % [str(achievement.get("name", "")), int(achievement.get("reward", 0))]
	_refresh_inventory()


func _format_duration(milliseconds: int) -> String:
	var total_minutes := int(ceil(float(maxi(0, milliseconds)) / 60000.0))
	var hours := int(total_minutes / 60)
	var minutes := total_minutes % 60
	return "%dч %dм" % [hours, minutes]


func _claim_daily_quest(quest_id: String) -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary = DailyQuestScript.claim(world, quest_id)
	if not bool(result.get("ok", false)):
		status_label.text = str(result.get("message", "Награда недоступна."))
		return
	if not _save_world_or_restore(snapshot, "Получение ежедневной награды отменено"):
		_refresh_inventory()
		return
	status_label.text = str(result.get("message", "Награда получена."))
	for achievement in result.get("achievements", []):
		status_label.text += "\n🏆 %s (+%d золота)." % [str(achievement.get("name", "")), int(achievement.get("reward", 0))]
	_refresh_inventory()


func _refresh_campaign() -> void:
	for child in campaign_container.get_children():
		child.queue_free()
	var hero := CombatEngineScript.ensure_hero(world)
	CampaignScript.ensure_state(hero)
	var totals: Dictionary = CampaignScript.campaign_progress(hero)
	var summary := Label.new()
	summary.text = "Пройдено сюжетных заданий: %d/%d (%d%%)" % [int(totals.completed),int(totals.total),int(totals.percent)]
	campaign_container.add_child(summary)
	var mission: Dictionary = CampaignScript.get_next(hero)
	if mission.is_empty():
		var finished := Label.new()
		finished.text = "Основная кампания завершена."
		campaign_container.add_child(finished)
		var finale := Label.new()
		finale.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		if CampaignScript.can_complete_main_quest(world):
			finale.text = "Все 25 заданий пройдены, три осколка собраны, Кровавая Корона повержена. Главная сюжетная развязка готова к переносу в игровой интерфейс."
		elif CampaignScript.is_rift_unlocked_by_story(world):
			finale.text = "Кровавая Корона повержена: сюжетное условие открытия Разлома выполнено."
		else:
			finale.text = "Для главной развязки нужны все 25 наград за задания, три осколка и победа над Кровавой Короной."
		campaign_container.add_child(finale)
		var rift_info := Label.new()
		rift_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rift_info.text = "Разлом: %d областей · последние 10 требуют 50 уровень · лучший этаж: %d" % [CampaignScript.rift_locations(int(hero.get("level",1))).size(),int(hero.get("riftBest",0))]
		campaign_container.add_child(rift_info)
		return
	var progress: Dictionary = CampaignScript.progress(hero,mission)
	var description := Label.new()
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.text = "%s\n%s\nПодсказка: %s\nЦель: %s · %d/%d" % [str(mission.title),str(mission.desc),str(mission.get("briefing","")),str(mission.objective),int(progress.current),int(progress.required)]
	campaign_container.add_child(description)
	if bool(progress.complete):
		var aftermath := Label.new()
		aftermath.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		aftermath.text = "Итог: %s\nРазгадка: %s" % [str(mission.get("aftermath","")),str(mission.get("clue",""))]
		campaign_container.add_child(aftermath)
	if str(hero.get("activeCampaignMission","")).is_empty():
		var accept_button := Button.new()
		accept_button.text = "Принять сюжетное задание"
		accept_button.pressed.connect(_accept_campaign_mission.bind(str(mission.id)))
		campaign_container.add_child(accept_button)
	else:
		var claim_button := Button.new()
		claim_button.text = "Забрать награду" if bool(progress.complete) else "Задание выполняется"
		claim_button.disabled = not bool(progress.complete)
		claim_button.pressed.connect(_claim_campaign_mission)
		campaign_container.add_child(claim_button)


func _accept_campaign_mission(mission_id: String) -> void:
	var snapshot := world.duplicate(true)
	var hero := CombatEngineScript.ensure_hero(world)
	var accepted := CampaignScript.accept(hero, mission_id)
	if not accepted:
		status_label.text = "Нельзя принять это задание."
		return
	if not _save_world_or_restore(snapshot, "Принятие задания отменено"):
		_refresh_inventory()
		return
	status_label.text = "Сюжетное задание принято."
	_refresh_inventory()


func _claim_campaign_mission() -> void:
	var snapshot := world.duplicate(true)
	var hero := CombatEngineScript.ensure_hero(world)
	var result: Dictionary = CampaignScript.claim(hero)
	if not bool(result.get("ok", false)):
		status_label.text = str(result.get("message", ""))
		return
	var reward: Dictionary = result.reward
	var item_result: Dictionary = CombatEngineScript.add_item_or_store(hero, str(reward.itemId), 1)
	if not bool(item_result.get("ok", false)):
		world = snapshot
		status_label.text = "Награда не получена: предмет не удалось сохранить."
		return
	hero["gold"] = mini(2147483647, int(hero.get("gold", 0)) + int(reward.gold))
	CombatEngineScript.grant_experience(hero, int(reward.exp))
	world["hero"] = hero
	if not _save_world_or_restore(snapshot, "Получение сюжетной награды отменено"):
		_refresh_inventory()
		return
	var item_note := " (предмет отложен из-за заполненной сумки)" if bool(item_result.get("stored", false)) else ""
	status_label.text = "%s · +%d золота, +%d опыта, материал: %s%s" % [str(result.message), int(reward.gold), int(reward.exp), str(reward.itemId), item_note]
	_refresh_inventory()


func _refresh_npcs() -> void:
	for child in npc_container.get_children(): child.queue_free()
	if str(world.get("currentRegionId","village"))!="village":
		if wandering_merchant_cell.x >= 0:
			var trader_button := Button.new()
			trader_button.text="🧳 Странствующий торговец"
			trader_button.pressed.connect(_talk_to_npc.bind("wandering-merchant"))
			npc_container.add_child(trader_button)
		else:
			var note:=Label.new()
			note.text="В этом регионе пока нет перенесённых NPC."
			npc_container.add_child(note)
		return
	for npc_id in ["elder","healer","well","bard","blacksmith","alchemist","merchant","guard","cat","kids","herald","questBoard"]:
		var npc: Dictionary=NpcCatalogScript.get_npc(npc_id)
		if npc.is_empty(): continue
		var button:=Button.new()
		button.text="%s %s" % [str(npc.get("emoji","✦")),str(npc.get("name",npc_id))]
		button.pressed.connect(_talk_to_npc.bind(npc_id))
		npc_container.add_child(button)


func _talk_to_npc(npc_id: String) -> void:
	var snapshot := world.duplicate(true)
	for child in npc_container.get_children():
		if child is Button and child.name=="NpcAction": child.queue_free()
	var is_wandering_merchant := npc_id == "wandering-merchant"
	var service_npc_id := "merchant" if is_wandering_merchant else npc_id
	var result: Dictionary=NpcEngineScript.talk(world,service_npc_id)
	status_label.text=str(result.get("message",""))
	if is_wandering_merchant:
		status_label.text = "Путник остановился ненадолго. В запасе — редкие находки из дальних земель.\n" + status_label.text
	for choice in result.get("choices",[]):
		_add_dialogue_choice(npc_id,str(choice.get("id","")),str(choice.get("label","")))
	var hero:=CombatEngineScript.ensure_hero(world)
	if npc_id=="elder":
		var mission: Dictionary=CampaignScript.get_next(hero)
		if not mission.is_empty():
			var progress: Dictionary=CampaignScript.progress(hero,mission)
			status_label.text+="\nПоручение: %s — %d/%d" % [str(mission.title),int(progress.current),int(progress.required)]
			if str(hero.get("activeCampaignMission","")).is_empty():
				_add_npc_action("Принять сюжетное поручение","accept")
			elif bool(progress.complete):
				_add_npc_action("Сдать поручение и получить награду","claim")
		if not NpcEngineScript.has_entry(hero,"elderBlessing","effects"):
			_add_npc_action("Принять благословение (+20% опыта)","blessing")
	elif npc_id=="healer":
		_add_npc_action("Полное исцеление · 8 золота","heal")
	elif npc_id=="well":
		_add_npc_action("Испить воду · полное восстановление","well")
	elif npc_id=="bard":
		_add_npc_action("Заплатить 15 золота · +10% опыта","bard")
	elif npc_id=="cat" and not NpcEngineScript.has_entry(hero, "catLuck"):
		_add_npc_action("Погладить · +5% критического шанса на 1 бой", "cat")
	elif npc_id=="merchant" or is_wandering_merchant:
		merchant_stock = NpcEngineScript.get_merchant_stock(is_wandering_merchant)
		_add_npc_action("Открыть редкие находки и товары" if is_wandering_merchant else "Открыть ассортимент торговца","shop")
	elif npc_id=="blacksmith":
		_add_npc_action("Открыть кузницу и улучшения","forge")
	elif npc_id=="alchemist":
		_add_npc_action("Открыть алхимические рецепты","alchemy")
	if not _save_world_or_restore(snapshot, "Разговор отменён"):
		_refresh_inventory()
		_refresh_npcs()
		return



func _refresh_map_npcs(region_id: String, map_grid: Array) -> void:
	merchant_stock.clear()
	wandering_merchant_cell = Vector2i(-1, -1)
	var markers: Array=[]
	if region_id=="village":
		var locations: Dictionary=NpcCatalogScript.map_locations()
		for npc_id in NpcCatalogScript.ids():
			if not locations.has(npc_id): continue
			var npc: Dictionary=NpcCatalogScript.get_npc(str(npc_id))
			markers.append({"id":str(npc_id),"cell":locations[npc_id],"emoji":str(npc.get("emoji","✦")),"short":str(npc.get("name",npc_id)).split(" ")[0]})
	else:
		var visits: Dictionary=world.get("regionVisits",{})
		wandering_merchant_cell = WorldMapGeneratorScript.wandering_merchant_cell(
			region_id, 40, 30, int(world.get("seed",1)),
			int(world.get("generatorVersion",1)), int(visits.get(region_id,1)), map_grid
		)
		if wandering_merchant_cell.x >= 0:
			markers.append({"id":"wandering-merchant","cell":wandering_merchant_cell,"emoji":"🧳","short":"Торговец"})
	map_view.call("set_npcs",markers)


func _on_map_npc_clicked(npc_id: String) -> void:
	_talk_to_npc(npc_id)


func _add_dialogue_choice(npc_id: String,choice_id: String,label_text: String) -> void:
	var button:=Button.new()
	button.name="NpcAction"
	button.text="↳ "+label_text
	button.pressed.connect(_choose_npc_dialogue.bind(npc_id,choice_id))
	npc_container.add_child(button)


func _choose_npc_dialogue(npc_id: String,choice_id: String) -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary=NpcEngineScript.choose_dialogue(world,npc_id,choice_id)
	status_label.text=str(result.get("message",""))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Ответ отменён"):
		_refresh_inventory()
		_refresh_npcs()
		return
	if not bool(result.get("ok", false)):
		world = snapshot
	_refresh_inventory()
	for child in npc_container.get_children():
		if child is Button and child.name=="NpcAction": child.queue_free()


func _add_npc_action(label_text: String,action: String) -> void:
	var button:=Button.new()
	button.name="NpcAction"
	button.text=label_text
	button.pressed.connect(_perform_npc_action.bind(action))
	npc_container.add_child(button)


func _perform_npc_action(action: String) -> void:
	# Opening a service is UI-only. Do not rebuild the NPC panel immediately,
	# or the shop/forge/alchemy controls disappear in the same frame.
	match action:
		"shop":
			_show_npc_shop()
			return
		"forge":
			_show_npc_forge()
			return
		"alchemy":
			_show_npc_alchemy()
			return
	var snapshot := world.duplicate(true)
	var result: Dictionary = {}
	match action:
		"accept": result = NpcEngineScript.campaign_action(world, false)
		"claim": result = NpcEngineScript.campaign_action(world, true)
		"blessing": result = NpcEngineScript.take_blessing(world)
		"heal": result = NpcEngineScript.heal(world)
		"well": result = NpcEngineScript.use_well(world)
		"bard": result = NpcEngineScript.pay_bard(world)
		"cat": result = NpcEngineScript.pet_cat(world)
	status_label.text = str(result.get("message", ""))
	if not bool(result.get("ok", false)):
		world = snapshot
		_refresh_inventory()
		_refresh_npcs()
		return
	if not _save_world_or_restore(snapshot, "Действие NPC отменено"):
		_refresh_inventory()
		_refresh_npcs()
		return
	_refresh_inventory()
	_refresh_npcs()



func _clear_npc_service_controls() -> void:
	for child in npc_container.get_children():
		if child.name in ["NpcAction", "NpcCraftingJobs", "NpcReforgeHeading"]:
			child.queue_free()


func _show_npc_shop() -> void:
	_clear_npc_service_controls()
	var hero:=CombatEngineScript.ensure_hero(world)
	if merchant_stock.is_empty():
		merchant_stock = NpcEngineScript.get_merchant_stock(false)
	for item_id in merchant_stock:
		var item: Dictionary=WorldItemCatalogScript.get_item(str(item_id))
		if item.is_empty(): continue
		var price: int = NpcEngineScript.get_buy_price(world, str(item_id))
		if price <= 0: continue
		var button:=Button.new()
		button.name="NpcAction"
		button.text="%s %s · %d золота" % [str(item.get("icon","📦")),str(item.get("name",item_id)),price]
		button.disabled=int(hero.get("gold",0))<price
		button.pressed.connect(_buy_from_npc.bind(str(item_id)))
		npc_container.add_child(button)
	for i in range(hero.inventory.size()):
		var instance: Dictionary=hero.inventory[i]
		var item:=WorldItemCatalogScript.get_item(str(instance.get("id","")))
		var price: int = NpcEngineScript.get_sell_price(world, instance)
		if price <= 0: continue
		var button:=Button.new()
		button.name="NpcAction"
		button.text="Продать: %s · %d золота" % [str(item.get("name",instance.id)),price]
		button.pressed.connect(_sell_to_npc.bind(i, false))
		npc_container.add_child(button)
	var buyback_items: Array = NpcEngineScript.get_buyback_items(world)
	for index in range(buyback_items.size()):
		var record: Dictionary = buyback_items[index]
		var old_item: Dictionary = WorldItemCatalogScript.get_item(str(record.item.get("id", "")))
		var buyback_button := Button.new()
		buyback_button.name = "NpcAction"
		buyback_button.text = "Выкупить обратно: %s · %d золота" % [str(old_item.get("name", record.item.get("id", "Предмет"))), int(record.price)]
		buyback_button.disabled = int(hero.get("gold", 0)) < int(record.price)
		buyback_button.pressed.connect(_buyback_from_npc.bind(index))
		npc_container.add_child(buyback_button)


func _buy_from_npc(item_id: String) -> void:
	var previous_world := world.duplicate(true)
	var result: Dictionary = NpcEngineScript.buy_item(world, item_id)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)):
		var save_error := WorldStateRepositoryScript.save_world(world)
		if save_error != OK:
			world = previous_world
			status_label.text = "Покупка отменена: не удалось сохранить изменения (%s)." % error_string(save_error)
	_refresh_inventory()
	_show_npc_shop()


func _sell_to_npc(index: int, confirmed: bool = false) -> void:
	var previous_world := world.duplicate(true)
	var result: Dictionary = NpcEngineScript.sell_item(world, index, confirmed)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("requiresConfirmation", false)):
		var confirm_button := Button.new()
		confirm_button.name = "NpcAction"
		confirm_button.text = "Подтвердить продажу · %d золота" % int(result.get("price", 0))
		confirm_button.pressed.connect(_sell_to_npc.bind(index, true))
		npc_container.add_child(confirm_button)
		return
	if bool(result.get("ok", false)):
		var save_error := WorldStateRepositoryScript.save_world(world)
		if save_error != OK:
			world = previous_world
			status_label.text = "Продажа отменена: не удалось сохранить изменения (%s)." % error_string(save_error)
	_refresh_inventory()
	_show_npc_shop()


func _buyback_from_npc(index: int) -> void:
	var previous_world := world.duplicate(true)
	var result: Dictionary = NpcEngineScript.buyback_item(world, index)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)):
		var save_error := WorldStateRepositoryScript.save_world(world)
		if save_error != OK:
			world = previous_world
			status_label.text = "Обратный выкуп отменён: не удалось сохранить изменения (%s)." % error_string(save_error)
	_refresh_inventory()
	_show_npc_shop()


func _refresh_crafting_jobs() -> void:
	for child in npc_container.get_children():
		if child.name == "NpcCraftingJobs":
			child.queue_free()
	var previous_world := world.duplicate(true)
	var claimed: Array = NpcEngineScript.collect_crafting_jobs(world)
	if not claimed.is_empty():
		var save_error := WorldStateRepositoryScript.save_world(world)
		if save_error != OK:
			world = previous_world
			status_label.text = "Готовые заказы не получены: сохранение не удалось (%s)." % error_string(save_error)
		else:
			status_label.text = "Получено готовых заказов: %d." % claimed.size()
	var jobs: Array = NpcEngineScript.get_crafting_jobs(world)
	if jobs.is_empty():
		return
	var now_ms := int(Time.get_unix_time_from_system() * 1000.0)
	var pending := Label.new()
	pending.name = "NpcCraftingJobs"
	pending.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var lines: Array[String] = ["Заказы лагеря:"]
	for job in jobs:
		if not job is Dictionary:
			continue
		var item := WorldItemCatalogScript.get_item(str(job.get("result", "")))
		var remaining_ms := maxi(0, int(job.get("readyAt", 0)) - now_ms)
		var remaining_minutes := int(ceil(float(remaining_ms) / 60000.0))
		var time_text := "готов к получению" if remaining_ms == 0 else "осталось %d ч %d мин" % [int(remaining_minutes / 60), remaining_minutes % 60]
		lines.append("• %s ×%d — %s" % [str(item.get("name", job.get("result", "Предмет"))), int(job.get("qty", 1)), time_text])
	pending.text = "\n".join(lines)
	npc_container.add_child(pending)


func _show_npc_alchemy() -> void:
	_clear_npc_service_controls()
	_refresh_crafting_jobs()
	for recipe_id in ["r-hp","r-mp","r-shp","r-smp","r-rune-root","r-rune-ember","r-rune-tide","r-rune-frost","r-rune-void"]:
		_add_recipe_button(recipe_id, "alchemist")
	var hero := CombatEngineScript.ensure_hero(world)
	var inventory: Array = hero.get("inventory", []) if hero.get("inventory", []) is Array else []
	var heading := Label.new()
	heading.name = "NpcReforgeHeading"
	heading.text = "ПЕРЕКОВКА ЭКИПИРОВКИ"
	npc_container.add_child(heading)
	var found_equipment := false
	for index in range(inventory.size()):
		var instance: Variant = inventory[index]
		if not instance is Dictionary:
			continue
		var item_id := str(instance.get("id", ""))
		if not WorldItemCatalogScript.is_equipment(item_id):
			continue
		found_equipment = true
		var item := WorldItemCatalogScript.get_item(item_id)
		var check: Dictionary = NpcEngineScript.can_reforge_item(world, index)
		var button := Button.new()
		button.name = "NpcAction"
		var cost: Dictionary = check.get("cost", {})
		if cost.is_empty():
			button.text = "Перековать: %s — %s" % [str(item.get("name", item_id)), str(check.get("message", "Недоступно"))]
		else:
			var material := WorldItemCatalogScript.get_item(str(cost.get("id", "")))
			button.text = "Перековать: %s · %s ×%d" % [str(item.get("name", item_id)), str(material.get("name", cost.get("id", ""))), int(cost.get("qty", 0))]
		button.disabled = not bool(check.get("ok", false))
		button.tooltip_text = str(check.get("message", "Сохранит руны, гнёзда и уровень ковки."))
		button.pressed.connect(_reforge_npc_item.bind(index))
		npc_container.add_child(button)
	if not found_equipment:
		var empty := Label.new()
		empty.text = "В сумке нет экипировки для перековки."
		npc_container.add_child(empty)


func _show_npc_forge() -> void:
	_clear_npc_service_controls()
	_refresh_crafting_jobs()
	var hero:=CombatEngineScript.ensure_hero(world)
	var equipped: Dictionary=hero.get("equipped",{})
	var costs: Array=[30,75,140]
	for slot in equipped:
		var instance=equipped[slot]
		if not instance is Dictionary: continue
		var level:=clampi(int(instance.get("forgeLevel",0)),0,3)
		if level>=3: continue
		var button:=Button.new()
		button.name="NpcAction"
		button.text="Улучшить %s до +%d · %d золота" % [str(slot),level+1,int(costs[level])]
		button.disabled=int(hero.get("gold",0))<int(costs[level])
		button.pressed.connect(_upgrade_npc_equipment.bind(str(slot)))
		npc_container.add_child(button)
	for recipe_id in ["r-briar-court-mantle","r-mourner-signet","r-oathfire-cleaver","r-mirrorweave-cloak","r-echo-prism-amulet","r5-dragon-blade","r5-dragon-plate","r5-astral-staff"]:
		_add_recipe_button(recipe_id, "blacksmith" if not recipe_id.begins_with("r5-") else "final-forge")


func _add_recipe_button(recipe_id: String, station: String) -> void:
	var recipe: Dictionary = NpcEngineScript.RECIPES.get(recipe_id, {})
	if recipe.is_empty(): return
	var item := WorldItemCatalogScript.get_item(str(recipe.result))
	var button := Button.new()
	button.name = "NpcAction"
	button.text = "Создать: %s ×%d" % [str(item.get("name", recipe.result)), int(recipe.get("qty", 1))]
	button.pressed.connect(_craft_npc_recipe.bind(recipe_id, station))
	npc_container.add_child(button)


func _craft_npc_recipe(recipe_id: String, station: String) -> void:
	var previous_world := world.duplicate(true)
	var result: Dictionary = NpcEngineScript.craft(world, recipe_id, station)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)):
		var save_error := WorldStateRepositoryScript.save_world(world)
		if save_error != OK:
			world = previous_world
			status_label.text = "Создание отменено: не удалось сохранить изменения (%s)." % error_string(save_error)
	_refresh_inventory()
	for child in npc_container.get_children():
		if child is Button and child.name == "NpcAction":
			child.queue_free()
	if recipe_id in ["r-hp","r-mp","r-shp","r-smp","r-rune-root","r-rune-ember","r-rune-tide","r-rune-frost","r-rune-void"]:
		_show_npc_alchemy()
	else:
		_show_npc_forge()


func _reforge_npc_item(index: int) -> void:
	var previous_world := world.duplicate(true)
	var result: Dictionary = NpcEngineScript.reforge_item(world, index)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)):
		var save_error := WorldStateRepositoryScript.save_world(world)
		if save_error != OK:
			world = previous_world
			status_label.text = "Перековка отменена: не удалось сохранить изменения (%s)." % error_string(save_error)
	_refresh_inventory()
	_show_npc_alchemy()


func _upgrade_npc_equipment(slot: String) -> void:
	var previous_world := world.duplicate(true)
	var result: Dictionary = NpcEngineScript.upgrade_equipment(world, slot)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)):
		var save_error := WorldStateRepositoryScript.save_world(world)
		if save_error != OK:
			world = previous_world
			status_label.text = "Улучшение отменено: не удалось сохранить изменения (%s)." % error_string(save_error)
	_refresh_inventory()
	_show_npc_forge()


func _refresh_achievements() -> void:
	for child in achievements_container.get_children():
		child.queue_free()
	var hero := CombatEngineScript.ensure_hero(world)
	var unlocked: Array = hero.get("achievements", []) if hero.get("achievements", []) is Array else []
	var count := AchievementEngineScript.unlocked_count(hero)
	var heading := Label.new()
	heading.text = "Открыто: %d / %d" % [count, AchievementEngineScript.DEFINITIONS.size()]
	achievements_container.add_child(heading)
	for definition in AchievementEngineScript.DEFINITIONS:
		var id := str(definition.get("id", ""))
		var progress: Dictionary = AchievementEngineScript.get_progress(world, definition)
		var is_unlocked := unlocked.has(id)
		var icon := str(AchievementEngineScript.ICONS.get(id, "🏅"))
		var reward := int(definition.get("reward", 0))
		var row := Label.new()
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var state_text := "✓ получено" if is_unlocked else "%d/%d" % [int(progress.current), int(progress.target)]
		row.text = "%s %s — %s · %s · награда %d золота" % [icon, str(definition.get("name", id)), str(definition.get("desc", "")), state_text, reward]
		if is_unlocked:
			row.modulate = Color(0.65, 0.9, 0.7)
		achievements_container.add_child(row)



func _refresh_chronicles() -> void:
	for child in chronicles_container.get_children():
		child.queue_free()

	var hero := Label.new()
	hero.text = "✦  АРХИВ АВРОРЫ\n%s\n%s" % [ChroniclesCatalogScript.TITLE, ChroniclesCatalogScript.SUBTITLE]
	hero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hero.add_theme_font_size_override("font_size", 19)
	hero.modulate = Color(0.94, 0.84, 0.63)
	chronicles_container.add_child(hero)

	var archive_note := Label.new()
	archive_note.text = ChroniclesCatalogScript.NOTE
	archive_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	archive_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	archive_note.modulate = Color(0.72, 0.70, 0.65)
	chronicles_container.add_child(archive_note)

	for chapter in ChroniclesCatalogScript.CHAPTERS:
		var section_title := "ГЛАВА %s · %s · %s" % [str(chapter.id), str(chapter.title), str(chapter.period)]
		var section := _add_chronicle_section(section_title, chronicles_container)
		var summary := Label.new()
		summary.text = str(chapter.summary)
		summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		summary.modulate = Color(0.88, 0.81, 0.68)
		section.add_child(summary)
		for entry in chapter.entries:
			var entry_card := PanelContainer.new()
			entry_card.add_theme_stylebox_override("panel", _make_chronicle_panel_style(Color(0.075, 0.085, 0.105, 0.96), Color(0.42, 0.34, 0.23, 0.7), 7))
			section.add_child(entry_card)
			var entry_content := VBoxContainer.new()
			entry_content.add_theme_constant_override("separation", 5)
			entry_card.add_child(entry_content)
			var entry_title := Label.new()
			entry_title.text = str(entry.title)
			entry_title.add_theme_font_size_override("font_size", 15)
			entry_title.modulate = Color(0.91, 0.78, 0.53)
			entry_content.add_child(entry_title)
			var note := Label.new()
			note.text = str(entry.text)
			note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			note.modulate = Color(0.82, 0.81, 0.77)
			entry_content.add_child(note)

	var factions_section := _add_chronicle_section("Знамёна старого мира", chronicles_container)
	for faction in ChroniclesCatalogScript.LORE_FACTIONS:
		var faction_card := PanelContainer.new()
		faction_card.add_theme_stylebox_override("panel", _make_chronicle_panel_style(Color(0.09, 0.085, 0.065, 0.96), Color(0.55, 0.43, 0.25, 0.72), 7))
		factions_section.add_child(faction_card)
		var faction_note := Label.new()
		faction_note.text = "%s  %s — %s\n%s" % [str(faction.symbol), str(faction.name), str(faction.tone), str(faction.text)]
		faction_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		faction_note.modulate = Color(0.86, 0.82, 0.71)
		faction_card.add_child(faction_note)

	var stories_section := _add_chronicle_section("Нити побочных историй", chronicles_container)
	for story in ChroniclesCatalogScript.SIDE_STORIES:
		var story_card := PanelContainer.new()
		story_card.add_theme_stylebox_override("panel", _make_chronicle_panel_style(Color(0.065, 0.08, 0.095, 0.96), Color(0.30, 0.43, 0.43, 0.72), 7))
		stories_section.add_child(story_card)
		var story_note := Label.new()
		story_note.text = "%s\n%s\n%s" % [str(story.place), str(story.title), str(story.hook)]
		story_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		story_note.modulate = Color(0.80, 0.85, 0.82)
		story_card.add_child(story_note)


func _add_chronicle_section(title: String, parent: VBoxContainer) -> VBoxContainer:
	var toggle := Button.new()
	toggle.text = "▶  " + title
	toggle.toggle_mode = true
	toggle.alignment = HORIZONTAL_ALIGNMENT_LEFT
	toggle.custom_minimum_size.y = 42
	toggle.add_theme_stylebox_override("normal", _make_chronicle_panel_style(Color(0.12, 0.105, 0.08, 0.98), Color(0.62, 0.48, 0.27, 0.8), 7))
	toggle.add_theme_stylebox_override("hover", _make_chronicle_panel_style(Color(0.17, 0.14, 0.095, 0.98), Color(0.82, 0.66, 0.37, 0.95), 7))
	toggle.add_theme_stylebox_override("pressed", _make_chronicle_panel_style(Color(0.19, 0.15, 0.09, 0.98), Color(0.88, 0.72, 0.43, 1.0), 7))
	toggle.add_theme_stylebox_override("focus", _make_chronicle_panel_style(Color(0.12, 0.105, 0.08, 0.98), Color(0.9, 0.78, 0.5, 1.0), 7))
	parent.add_child(toggle)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _make_chronicle_panel_style(Color(0.045, 0.055, 0.07, 0.96), Color(0.30, 0.27, 0.21, 0.65), 8))
	panel.visible = false
	parent.add_child(panel)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 9)
	panel.add_child(body)
	toggle.toggled.connect(_set_chronicle_section.bind(panel, toggle, title))
	return body


func _set_chronicle_section(expanded: bool, panel: PanelContainer, toggle: Button, title: String) -> void:
	panel.visible = expanded
	toggle.text = ("▼  " if expanded else "▶  ") + title


func _make_chronicle_panel_style(background_color: Color, border_color: Color, corner_radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background_color
	style.border_color = border_color
	style.set_border_width_all(1)
	style.set_corner_radius_all(corner_radius)
	style.content_margin_left = 12
	style.content_margin_top = 10
	style.content_margin_right = 12
	style.content_margin_bottom = 10
	return style


func _refresh_factions() -> void:
	for child in factions_container.get_children():
		child.queue_free()
	var state := FactionEngineScript.ensure_state(world)
	for faction_id in FactionEngineScript.FACTIONS:
		var faction: Dictionary = FactionEngineScript.FACTIONS[faction_id]
		var reputation := int(state.reputation.get(faction_id, 0))
		var row := Label.new()
		row.text = "%s %s · %s · репутация %+d (%s)" % [str(faction.symbol), str(faction.name), str(faction.description), reputation, FactionEngineScript.get_rank(reputation)]
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		factions_container.add_child(row)
	var benefit := Label.new()
	benefit.text = "Бонусы: торговцы %d%% · стража %d%% снижения урона · кочевники %d%% добычи · культисты %d%% золота событий" % [roundi(FactionEngineScript.get_trade_discount(world) * 100.0), roundi(FactionEngineScript.get_damage_reduction(world) * 100.0), roundi(FactionEngineScript.get_loot_bonus(world) * 100.0), roundi(FactionEngineScript.get_event_gold_bonus(world, "rift-cult") * 100.0)]
	benefit.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	factions_container.add_child(benefit)


func _process(delta: float) -> void:
	if world.is_empty() or (not combat_state.is_empty() and not bool(combat_state.get("over", false))):
		return
	var had_events := world.has("events")
	var had_faction_campaigns := world.has("factionCampaigns")
	var event_snapshot: Dictionary = world.get("events", {}).duplicate(true) if world.get("events", {}) is Dictionary else {}
	var clock_snapshot: Variant = world.get("clockMinutes", 0.0)
	var campaign_snapshot: Dictionary = world.get("factionCampaigns", {}).duplicate(true) if world.get("factionCampaigns", {}) is Dictionary else {}
	var event_result: Dictionary = WorldEventEngineScript.advance_time(world, delta, str(world.get("currentRegionId", "village")))
	_event_save_elapsed += delta
	if bool(event_result.get("changed", false)):
		var save_error := WorldStateRepositoryScript.save_world(world)
		if save_error != OK:
			if had_events:
				world["events"] = event_snapshot
			else:
				world.erase("events")
			world["clockMinutes"] = clock_snapshot
			if had_faction_campaigns:
				world["factionCampaigns"] = campaign_snapshot
			else:
				world.erase("factionCampaigns")
			status_label.text = "Не удалось сохранить событие мира: %s" % error_string(save_error)
		_refresh_world_events()
	elif _event_save_elapsed >= 10.0:
		_event_save_elapsed = 0.0
		WorldStateRepositoryScript.save_world(world)


func _refresh_world_events() -> void:
	if world_events_container == null:
		return
	for child in world_events_container.get_children():
		child.queue_free()
	var region_id := str(world.get("currentRegionId", "village"))
	var visible: Array = WorldEventEngineScript.get_visible(world, region_id)
	if visible.is_empty():
		var note := Label.new()
		note.text = "В регионе пока нет активных событий. Новые поручения появляются по ходу исследования."
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		world_events_container.add_child(note)
		return
	for event in visible:
		var is_claimable := str(event.get("status", "")) == "completed"
		var progress := int(event.get("progress", 0))
		var target := int(event.get("targetCount", 1))
		var remaining := maxi(0, int(ceil(float(event.get("expiresAt", 0.0)) - float(world.get("clockMinutes", 0.0)))))
		var row := Label.new()
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.text = "%s %s · %s\n%s\nПрогресс: %d/%d · осталось %d мин · награда %d золота" % [
			"✓" if is_claimable else "✦", str(event.get("name", "Событие")),
			"награда готова" if is_claimable else ("принято" if bool(event.get("accepted", false)) else "можно принять"),
			str(event.get("objectiveText", "")), progress, target, remaining,
			int(event.get("reward", {}).get("gold", 0))
		]
		world_events_container.add_child(row)
		var action := Button.new()
		if is_claimable:
			action.text = "Забрать награду"
			action.pressed.connect(_claim_world_event.bind(str(event.get("id", ""))))
		elif bool(event.get("accepted", false)):
			action.text = "Задание принято"
			action.disabled = true
		else:
			action.text = "Принять событие"
			action.pressed.connect(_accept_world_event.bind(str(event.get("id", ""))))
		world_events_container.add_child(action)


func _accept_world_event(event_id: String) -> void:
	var snapshot := world.duplicate(true)
	if not WorldEventEngineScript.accept_event(world, event_id):
		status_label.text = "Событие уже принято или больше недоступно."
		return
	var save_error := WorldStateRepositoryScript.save_world(world)
	if save_error != OK:
		world = snapshot
		status_label.text = "Принятие события отменено: сохранение не удалось (%s)." % error_string(save_error)
		return
	status_label.text = "Событие принято. Выполните указанную цель до истечения срока."
	_refresh_world_events()


func _claim_world_event(event_id: String) -> void:
	var snapshot := world.duplicate(true)
	var hero := CombatEngineScript.ensure_hero(world)
	var reward: Dictionary = WorldEventEngineScript.claim_reward(world, event_id)
	if reward.is_empty():
		status_label.text = "Эта награда уже получена или недоступна."
		return
	var raw_gold: Variant = reward.get("gold", 0)
	var current_gold: Variant = hero.get("gold", 0)
	if not (raw_gold is int or raw_gold is float) or not is_finite(float(raw_gold)) or floor(float(raw_gold)) != float(raw_gold) or float(raw_gold) < 0.0 or float(raw_gold) > 2147483647.0 or not (current_gold is int) or int(current_gold) < 0 or int(current_gold) > 2147483647 - int(raw_gold):
		world = snapshot
		status_label.text = "Награда события не получена: проверьте целостность награды и баланс золота."
		return
	hero["gold"] = int(current_gold) + int(raw_gold)
	world["hero"] = hero
	var save_error := WorldStateRepositoryScript.save_world(world)
	if save_error != OK:
		world = snapshot
		status_label.text = "Получение награды отменено: сохранение не удалось (%s)." % error_string(save_error)
		return
	status_label.text = "Получено за событие: %d золота." % int(raw_gold)
	_refresh_inventory()
	_refresh_world_events()


func _record_world_event_victory(enemy: Dictionary) -> void:
	if bool(enemy.get("riftMode", false)) or bool(enemy.get("towerMode", false)):
		return
	var completed: Array = WorldEventEngineScript.record_kill(world, str(world.get("currentRegionId", "village")), enemy)
	for event in completed:
		status_label.text += "\nСобытие выполнено: %s. Награда доступна в разделе событий мира." % str(event.get("name", ""))
	_refresh_world_events()


func _refresh_passives() -> void:
	for child in passives_container.get_children():
		child.queue_free()
	var hero := CombatEngineScript.ensure_hero(world)
	PassiveEngineScript.ensure_passives(hero)
	var tree: Dictionary = PassiveTreeScript.get_tree(str(hero.get("class", "warrior")))
	var learned := maxi(0, hero.passives.size() - 1)
	var heading := Label.new()
	heading.text = "Очки: %d · Изучено узлов: %d · Уровень: %d" % [int(hero.passivePoints), learned, int(hero.level)]
	passives_container.add_child(heading)
	for node_id in tree.nodes:
		if not PassiveEngineScript.can_allocate(hero, str(node_id)):
			continue
		var node: Dictionary = tree.nodes[node_id]
		var button := Button.new()
		button.text = "%s %s — %s (ур. %d)" % [str(node.get("icon", "✦")), str(node.get("name", node_id)), str(node.get("desc", "")), int(node.get("levelReq", 1))]
		button.pressed.connect(_allocate_passive.bind(str(node_id)))
		passives_container.add_child(button)
	var reset_button := Button.new()
	reset_button.text = "Сбросить пассивки · 500 золота"
	reset_button.disabled = learned == 0 or int(hero.gold) < 500
	reset_button.pressed.connect(_reset_passives)
	passives_container.add_child(reset_button)
	var talent_title := Label.new()
	talent_title.text = "КЛАССОВЫЕ ТАЛАНТЫ"
	passives_container.add_child(talent_title)
	var chosen_talents: Array = hero.get("talents", [])
	var talent_summary := Label.new()
	talent_summary.text = "Выбрано: %d · Тиры: уровни 5, 10, 15 и 20" % chosen_talents.size()
	passives_container.add_child(talent_summary)
	for talent in PassiveEngineScript.available_talents(hero):
		var talent_button := Button.new()
		talent_button.text = "%s %s — %s (ур. %d)" % [str(talent.icon),str(talent.name),str(talent.desc),int(talent.tier)]
		talent_button.pressed.connect(_take_class_talent.bind(str(talent.id)))
		passives_container.add_child(talent_button)
	var reset_talents_button := Button.new()
	reset_talents_button.text = "Сбросить таланты · 500 золота"
	reset_talents_button.disabled = chosen_talents.is_empty() or int(hero.gold)<500
	reset_talents_button.pressed.connect(_reset_class_talents)
	passives_container.add_child(reset_talents_button)


func _allocate_passive(node_id: String) -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary = PassiveEngineScript.allocate(CombatEngineScript.ensure_hero(world), node_id)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Изучение навыка отменено"):
		_refresh_inventory()
		return
	_refresh_inventory()


func _reset_passives() -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary = PassiveEngineScript.reset(CombatEngineScript.ensure_hero(world))
	status_label.text = str(result.get("message", "Пассивки сброшены."))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Сброс пассивных навыков отменён"):
		_refresh_inventory()
		return
	_refresh_inventory()


func _take_class_talent(talent_id: String) -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary = PassiveEngineScript.take_talent(CombatEngineScript.ensure_hero(world), talent_id)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Выбор таланта отменён"):
		_refresh_inventory()
		return
	_refresh_inventory()


func _reset_class_talents() -> void:
	var snapshot := world.duplicate(true)
	var result: Dictionary = PassiveEngineScript.reset_talents(CombatEngineScript.ensure_hero(world))
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Сброс талантов отменён"):
		_refresh_inventory()
		return
	_refresh_inventory()


func _select_hero_class(class_id: String) -> void:
	var snapshot := world.duplicate(true)
	var result := CombatEngineScript.select_class(world, class_id)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Выбор класса отменён"):
		_refresh_inventory()
		return
	_refresh_inventory()


func _claim_pending_loot(index: int) -> void:
	var snapshot := world.duplicate(true)
	var hero := CombatEngineScript.ensure_hero(world)
	var result: Dictionary = CombatEngineScript.claim_pending_loot(hero, index)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Получение награды отменено"):
		_refresh_inventory()
		return
	_refresh_inventory()

func _use_inventory_item(item_id: String) -> void:
	var snapshot := world.duplicate(true)
	var result := CombatEngineScript.use_item(world, item_id)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Использование предмета отменено"):
		_refresh_inventory()
		return
	if not bool(result.get("ok", false)):
		world = snapshot
	_refresh_inventory()


func _equip_inventory_item(index: int) -> void:
	var snapshot := world.duplicate(true)
	var result := CombatEngineScript.equip_item(world, index)
	status_label.text = str(result.get("message", ""))
	if bool(result.get("ok", false)) and not _save_world_or_restore(snapshot, "Экипировка отменена"):
		_refresh_inventory()
		return
	if not bool(result.get("ok", false)):
		world = snapshot
	_refresh_inventory()


func _begin_combat(enemy: Dictionary) -> void:
	combat_state = CombatEngineScript.begin(enemy)
	_refresh_combat_ui()


func _refresh_combat_ui() -> void:
	for child in combat_container.get_children():
		child.queue_free()
	if combat_state.is_empty():
		return
	var hero := CombatEngineScript.ensure_hero(world)
	var enemy: Dictionary = combat_state.get("enemy", {})
	var status := Label.new()
	status.text = "Герой: HP %d/%d · Ур. %d · ATK %d · DEF %d\n%s: HP %d/%d" % [
		int(hero.hp), int(hero.maxHp), int(hero.level), int(hero.attack), int(hero.defense),
		str(enemy.get("name", "Противник")), int(enemy.get("hp", 0)), int(enemy.get("maxHp", 0))
	]
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	combat_container.add_child(status)
	var log_label := Label.new()
	log_label.text = str(combat_state.get("log", ""))
	log_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	combat_container.add_child(log_label)
	if not combat_state.get("over", false):
		var attack_button := Button.new()
		attack_button.text = "Атаковать"
		attack_button.pressed.connect(_combat_attack)
		combat_container.add_child(attack_button)
		var block_button := Button.new()
		block_button.text = "Защитная стойка"
		block_button.pressed.connect(_combat_block)
		combat_container.add_child(block_button)
		var class_data: Dictionary = ClassCatalogScript.get_class_definition(str(hero.get("class", "warrior")))
		for ability in class_data.get("abilities", []):
			if bool(ability.get("passive", false)):
				continue
			var ability_button := Button.new()
			ability_button.text = "%s (%d)" % [str(ability.name), int(ability.cost)]
			ability_button.pressed.connect(_use_combat_ability.bind(str(ability.id)))
			combat_container.add_child(ability_button)
		for spell_id in hero.get("spells", []):
			var spell: Dictionary = ClassCatalogScript.get_spell(str(spell_id))
			if spell.is_empty():
				continue
			var spell_button := Button.new()
			spell_button.text = "%s (%d маны)" % [str(spell.name), int(spell.cost)]
			spell_button.pressed.connect(_cast_combat_spell.bind(str(spell_id)))
			combat_container.add_child(spell_button)
		var retreat_button := Button.new()
		retreat_button.text = "Отступить"
		retreat_button.pressed.connect(_combat_retreat)
		combat_container.add_child(retreat_button)
	else:
		var close_button := Button.new()
		close_button.text = "Закрыть бой"
		close_button.pressed.connect(_close_combat)
		combat_container.add_child(close_button)


func _handle_combat_victory(defeated_enemy: Dictionary) -> void:
	_record_world_event_victory(defeated_enemy)
	if bool(defeated_enemy.get("riftMode", false)):
		var rift_result: Dictionary = RiftEngineScript.complete_area(world, defeated_enemy)
		if bool(rift_result.get("ok", false)):
			status_label.text += "\n" + str(rift_result.message)
	elif bool(defeated_enemy.get("towerMode", false)):
		_complete_tower_victory(defeated_enemy)


func _combat_block() -> void:
	var world_snapshot := world.duplicate(true)
	var combat_snapshot := combat_state.duplicate(true)
	var result := CombatEngineScript.block(world, combat_state)
	status_label.text = str(result.get("message", ""))
	if not bool(combat_state.get("over", false)):
		RiftEngineScript.sync_encounter(world, combat_state.get("enemy", {}))
		TowerEngineScript.sync_encounter(world, combat_state.get("enemy", {}))
	elif str(result.get("result", "")) == "victory":
		_handle_combat_victory(combat_state.get("enemy", {}))
	if not _save_combat_or_restore(world_snapshot, combat_snapshot, "Ход боя отменён"):
		_refresh_combat_ui()
		_refresh_inventory()
		return
	_refresh_combat_ui()
	_refresh_inventory()
	if combat_state.get("over", false):
		_refresh_exploration()


func _combat_attack() -> void:
	var world_snapshot := world.duplicate(true)
	var combat_snapshot := combat_state.duplicate(true)
	var result := CombatEngineScript.player_attack(world, combat_state)
	status_label.text = str(result.get("message", ""))
	if not bool(combat_state.get("over", false)):
		RiftEngineScript.sync_encounter(world, combat_state.get("enemy", {}))
		TowerEngineScript.sync_encounter(world, combat_state.get("enemy", {}))
	if str(result.get("result", "")) == "victory":
		_handle_combat_victory(combat_state.get("enemy", {}))
	if not _save_combat_or_restore(world_snapshot, combat_snapshot, "Ход боя отменён"):
		_refresh_combat_ui()
		_refresh_inventory()
		return
	_refresh_combat_ui()
	_refresh_inventory()
	if combat_state.get("over", false):
		_refresh_exploration()


func _use_combat_ability(ability_id: String) -> void:
	var world_snapshot := world.duplicate(true)
	var combat_snapshot := combat_state.duplicate(true)
	var result := CombatEngineScript.use_ability(world, combat_state, ability_id)
	status_label.text = str(result.get("message", ""))
	if not bool(combat_state.get("over", false)):
		RiftEngineScript.sync_encounter(world, combat_state.get("enemy", {}))
		TowerEngineScript.sync_encounter(world, combat_state.get("enemy", {}))
	elif str(result.get("result", "")) == "victory":
		_handle_combat_victory(combat_state.get("enemy", {}))
	if not _save_combat_or_restore(world_snapshot, combat_snapshot, "Способность отменена"):
		_refresh_combat_ui()
		_refresh_inventory()
		return
	_refresh_combat_ui()
	_refresh_inventory()


func _cast_combat_spell(spell_id: String) -> void:
	var world_snapshot := world.duplicate(true)
	var combat_snapshot := combat_state.duplicate(true)
	var result := CombatEngineScript.cast_spell(world, combat_state, spell_id)
	status_label.text = str(result.get("message", ""))
	if not bool(combat_state.get("over", false)):
		RiftEngineScript.sync_encounter(world, combat_state.get("enemy", {}))
		TowerEngineScript.sync_encounter(world, combat_state.get("enemy", {}))
	elif str(result.get("result", "")) == "victory":
		_handle_combat_victory(combat_state.get("enemy", {}))
	if not _save_combat_or_restore(world_snapshot, combat_snapshot, "Заклинание отменено"):
		_refresh_combat_ui()
		_refresh_inventory()
		return
	_refresh_combat_ui()
	_refresh_inventory()


func _combat_retreat() -> void:
	CombatEngineScript.retreat(combat_state)
	_refresh_combat_ui()


func _close_combat() -> void:
	combat_state = {}
	_refresh_combat_ui()
	_refresh_exploration()


func _travel_to(region_id: String) -> void:
	var hero := CombatEngineScript.ensure_hero(world)
	var story_access: Dictionary = CampaignScript.can_enter_location(hero,region_id)
	if not bool(story_access.get("allowed",true)):
		var requirement: Dictionary = story_access.get("requirement",{})
		if str(story_access.get("reason",""))=="level":
			status_label.text = "Для этого региона нужен уровень %d." % int(requirement.get("requiredLevel",1))
		else:
			var required_mission := CampaignScript.get_mission(str(story_access.get("requiredMissionId","")))
			status_label.text = "Сначала завершите сюжетное задание: %s." % str(required_mission.get("title","предыдущее задание"))
		return
	var snapshot := world.duplicate(true)
	var previous := str(world.get("currentRegionId", "village"))
	var was_discovered: bool = world.get("discoveredRegions", []).has(region_id)
	if not WorldStateScript.enter_region(world, region_id, previous):
		status_label.text = "Не удалось пройти по этому пути."
		return
	if not was_discovered:
		WorldEventEngineScript.record_discovery(world, region_id)
	if not _save_world_or_restore(snapshot, "Переход отменён"):
		_refresh_exploration()
		return
	_refresh_exploration()


func _region_title(region_id: String) -> String:
	var titles := {
		"village": "Тихая деревня", "forest": "Шепчущий лес",
		"briar-hollow": "Терновая лощина", "ruins": "Древние руины",
		"shadow": "Теневые земли", "swamp": "Затонувшие топи",
		"graveyard": "Старое кладбище", "library": "Забытая библиотека",
		"sunken-necropolis": "Затонувший некрополь", "wasteland": "Пустошь",
		"volcano": "Пепельный вулкан", "obsidian-fields": "Обсидиановые поля",
		"ice-peaks": "Ледяные пики", "frost-citadel": "Морозная цитадель",
		"dragon-lair": "Логово дракона", "void-crater": "Кратер Бездны"
	}
	return str(titles.get(region_id, region_id))
