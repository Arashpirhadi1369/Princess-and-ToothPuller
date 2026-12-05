extends SceneTree
## Run: godot --headless --path . --script res://tests/smoke_test.gd
## No save/currency changes; checks scene boot, stage layout, navigation, menu, pause.

var failures: int = 0

func _initialize() -> void:
	call_deferred("run_checks")


func check(value: bool, description: String) -> void:
	if value:
		print("PASS: " + description)
	else:
		failures += 1
		push_error("FAIL: " + description)


func run_checks() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	if scene == null:
		check(false, "Main scene loads")
		quit(1)
		return
	var game = scene.instantiate()
	root.add_child(game)
	await process_frame
	check(game.princess != null and game.chaser != null, "Characters instantiate")
	check(game.ui != null and game.profile != null, "UI and save profile instantiate")
	for idx in range(5):
		game._prepare_stage(idx)
		await process_frame
		check(game.current_level == idx, "Stage %d loads" % (idx+1))
		check(game.pickups.size() == 5 and game.coin_pickups.size() == 8, "Stage %d collectibles exist" % (idx+1))
		check(not game.room.is_walk_blocked(game.princess.global_position, 19.0), "Stage %d player spawn is walkable" % (idx+1))
		check(not game.room.is_walk_blocked(game.chaser.global_position, 19.0), "Stage %d enemy spawn is walkable" % (idx+1))
		check(not game.room.is_walk_blocked(game.room.exit_position, 19.0), "Stage %d exit is walkable" % (idx+1))
		var from_cell: Vector2i = game.chaser._closest_walkable(game.chaser._world_to_cell(game.princess.global_position))
		for star in game.pickups:
			var to_cell: Vector2i = game.chaser._closest_walkable(game.chaser._world_to_cell(star.global_position))
			check(game.chaser.grid.get_id_path(from_cell, to_cell).size() > 0, "Stage %d star is navigable" % (idx+1))
		check(is_instance_valid(game.crown) == (idx == 4), "Stage %d crown setup" % (idx+1))
		game.start_game()
		check(game.ui.overlay.visible == false, "Stage %d starts" % (idx+1))
		game.toggle_pause()
		check(game.ui.overlay_mode == "pause", "Stage %d pauses" % (idx+1))
		game.resume_game()
		check(game.ui.overlay.visible == false, "Stage %d resumes" % (idx+1))
	game._show_main_menu()
	check(game.ui.overlay_mode == "start", "Main menu returns")
	game._open_shop()
	check(game.ui.overlay_mode == "shop", "Shop opens")
	game._show_main_menu()
	check(game.profile.unlocked_level >= 0, "Progress profile remains valid")
	print("SMOKE TEST COMPLETED — %d failure(s)." % failures)
	quit(0 if failures == 0 else 1)
