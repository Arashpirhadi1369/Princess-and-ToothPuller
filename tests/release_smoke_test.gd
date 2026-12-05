extends SceneTree
## Godot runtime smoke test v2.0 — does not award coins or edit profile.
## godot --headless --path . --script res://tests/release_smoke_test.gd

var failures: int = 0

func _initialize() -> void:
	call_deferred("run_checks")

func check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1

func run_checks() -> void:
	var scene: PackedScene = load("res://scenes/main.tscn")
	check(scene != null, "main scene loads")
	if scene == null:
		quit(1)
		return
	var game = scene.instantiate()
	root.add_child(game)
	await process_frame
	check(game.princess != null and game.chaser != null and game.ui != null, "world & UI exist")
	check(game.princess.sprite.region_enabled, "princess uses walk strip region")
	check(game.chaser.sprite.region_enabled, "chaser uses walk strip region")
	check(game.ui.touch_buttons.size() == 4, "touch buttons count")
	check(game.ui.touch_meter != null and game.ui.joystick != null, "joystick & cooldown meters")
	check(game.profile.best_rating.size() == 5 and game.profile.mission_done.size() == 5, "profile migration schema")
	check(game.profile.owned_trails.size() == 4, "trail ownership")
	for i in range(5):
		game._prepare_stage(i)
		await process_frame
		check(game.current_level == i, "stage %d loaded" % (i+1))
		check(game.pickups.size() == 5 and game.coin_pickups.size() == 8, "stage %d pickups" % (i+1))
		check(game.stage_data.has("mission_type"), "stage %d mission" % (i+1))
		check(not game.room.is_walk_blocked(game.princess.global_position, 19.0), "stage %d spawn" % (i+1))
		check(game.chaser.grid != null, "stage %d AI navigation" % (i+1))
		game.start_game()
		check(game.ui.overlay.visible == false, "stage %d play" % (i+1))
		game.toggle_pause()
		check(game.ui.overlay_mode == "pause", "stage %d pause" % (i+1))
		game.resume_game()
		check(game.ui.overlay.visible == false, "stage %d resume" % (i+1))
		if i == 1:
			check(game.room.slow_at(Vector2(517,391)), "candy sticky floor")
		if i == 2:
			check(game._mission_done(), "no damage mission begins unbroken")
		if i == 4:
			game.room.set_boss_warning(Vector2(500,400),0.5,true)
			check(game.room.boss_warning_active, "boss warning")
			game.room.set_boss_warning(Vector2.ZERO,0.0,false)
		game._set_world_running(false)
	game._show_main_menu()
	check(game.ui.overlay_mode == "start", "main menu")
	game._open_shop()
	check(game.ui.overlay_mode == "shop", "shop")
	game.ui._on_shop_tab(1)
	check(game.ui.shop_tab == 1, "trails tab")
	game._show_main_menu()
	print("GODOT RUNTIME TEST COMPLETE: ", failures, " failures")
	quit(0 if failures == 0 else 1)
