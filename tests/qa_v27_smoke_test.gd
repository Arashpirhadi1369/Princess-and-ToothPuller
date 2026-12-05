extends SceneTree
## Isolated runtime QA for v2.7; test save is an independent user:// filename.
## Command: godot --headless --path . --script res://tests/qa_v27_smoke_test.gd

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")
const PROFILE_SCRIPT = preload("res://scripts/profile.gd")
var failed: int = 0


func _initialize() -> void:
	call_deferred("run_qa")


func check(condition: bool, what: String) -> void:
	print(("PASS " if condition else "FAIL ") + what)
	if not condition:
		failed += 1


func run_qa() -> void:
	var game = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	check(game.ui.overlay_mode == "start", "main menu loads")
	check(game.ui.main_menu_skin.bottom_buttons.size() == 6 and game.ui.main_menu_skin.bottom_buttons[5].visible, "native quit button on menu")

	game.ui.show_quit_confirmation()
	check(game.ui.overlay_mode == "quit", "quit confirmation opens")
	check(game.ui.primary_button.text == "بله، خروج", "confirm exit label")
	check(game.ui.secondary_button.text == "انصراف", "cancel label")
	game.ui.cancel_quit_confirmation()
	check(game.ui.overlay_mode == "start", "cancel returns to main menu")

	game._prepare_stage(0)
	await process_frame
	check(game.room.decorations.size() == 8, "stage props unchanged")
	game.start_game()
	check(game.game_mode == 2, "game runs")
	game.toggle_pause()
	check(game.game_mode == 3, "pause keeps game stopped")
	game.ui.show_quit_confirmation()
	check(game.ui.overlay_mode == "quit", "quit confirmation opens from pause")
	game.ui.cancel_quit_confirmation()
	check(game.ui.overlay_mode == "pause", "cancel restores pause")
	check(not game.princess.active and not game.chaser.active, "actors remain paused")
	game.resume_game()
	check(game.game_mode == 2, "resume restores running mode")

	# Confirm Android Back now asks rather than closing the process outright.
	game._show_main_menu()
	game.last_android_back_ms = -100000
	game._on_android_back()
	check(game.ui.overlay_mode == "quit", "Android Back asks before exit")
	game.last_android_back_ms = -100000
	game._on_android_back()
	check(game.ui.overlay_mode == "start", "Android Back cancels exit prompt")

	# Write ONLY an isolated QA file; never change the actual player save.
	var isolated: String = "user://qa_v27_isolated_%d.json" % Time.get_ticks_usec()
	var profile = PROFILE_SCRIPT.new()
	profile.save_path = isolated
	profile.coins = 82
	profile.unlocked_level = 3
	profile.owned_costumes[1] = true
	profile.selected_costume = 1
	profile.save_data()
	check(FileAccess.file_exists(isolated), "isolated save written")
	profile.coins = 95
	profile.save_data()
	check(FileAccess.file_exists(isolated + ".bak"), "previous valid save backed up")
	var corrupt: FileAccess = FileAccess.open(isolated, FileAccess.WRITE)
	if corrupt != null:
		corrupt.store_string("{broken save")
		corrupt.close()
	var recovered = PROFILE_SCRIPT.new()
	recovered.save_path = isolated
	recovered.load_data()
	check(recovered.coins == 82, "corrupt main falls back to backup")
	check(recovered.unlocked_level == 3, "backup keeps progression")
	check(recovered.selected_costume == 1, "backup keeps costume")
	for suffix in ["", ".bak"]:
		var path: String = ProjectSettings.globalize_path(isolated + suffix)
		if FileAccess.file_exists(isolated + suffix):
			DirAccess.remove_absolute(path)
	game.queue_free()
	print("V2.7 RUNTIME QA:", failed, "failure(s)")
	quit(0 if failed == 0 else 1)
