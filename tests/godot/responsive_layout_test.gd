extends SceneTree


func _initialize() -> void:
	var packed := load("res://godot/scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("main scene must load for responsive layout validation")
		quit(1)
		return
	var scene := packed.instantiate() as Control
	var routes := GridContainer.new()
	var map := Control.new()
	scene.set("routes_container", routes)
	scene.set("map_view", map)
	var failures: Array[String] = []
	var cases := [
		{ "size": Vector2(320, 740), "columns": 1, "map": Vector2(240, 180) },
		{ "size": Vector2(390, 844), "columns": 1, "map": Vector2(240, 180) },
		{ "size": Vector2(768, 1024), "columns": 2, "map": Vector2(320, 240) },
		{ "size": Vector2(1440, 900), "columns": 3, "map": Vector2(320, 240) }
	]
	for test_case in cases:
		scene.size = test_case.size
		scene.call("_update_responsive_layout")
		if routes.columns != int(test_case.columns):
			failures.append("route grid must adapt to viewport width %s" % str(test_case.size))
		if map.custom_minimum_size != test_case.map:
			failures.append("world map minimum size must fit the viewport class %s" % str(test_case.size))
	scene.free()
	if failures.is_empty():
		print("PASS: native Godot layout breakpoints cover small mobile, mobile, tablet and desktop")
		quit(0)
	else:
		for failure in failures:
			push_error(failure)
		quit(1)
