extends SceneTree
## Godot 4.7.2 runtime test; safe: never awards coins and never edits user save.
## Run: godot --headless --path . --import
##      godot --headless --path . --script res://tests/polish_v26_smoke_test.gd

const MAIN_SCENE = preload("res://scenes/main.tscn")
const FX_SCRIPT = preload("res://scripts/fx.gd")
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, reason: String) -> void:
	print(("PASS " if condition else "FAIL ") + reason)
	if not condition:
		failures += 1

func _run() -> void:
	var game = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	_check(game.ui != null, "HUD created")
	_check(game.room.dynamic_layer != null, "dynamic overlay exists")
	_check(game.room.dynamic_layer.get("room") == game.room, "dynamic overlay targets room")
	_check(game.room.dynamic_layer.get_parent() == game.room, "overlay renders above static room")
	_check(game.ui.overlay_mode == "start", "menu initially visible")
	_check(FX_SCRIPT.MAX_PARTICLES == 180, "particle cap is active")

	game._prepare_stage(0)
	await process_frame
	_check(game.room.decorations.size() == 8, "stage 1 props retained")
	_check(game.room.hide_spots.size() == 5, "stage 1 hiding spots retained")
	_check(not game.room.exit_open, "exit starts closed")
	game.start_game()
	_check(game.game_mode == 2, "play starts")
	game._pause_for_background()
	_check(game.game_mode == 3, "background pauses gameplay")
	_check(game.ui.overlay_mode == "pause", "pause UI shown")
	_check(not game.princess.active and not game.chaser.active, "actors frozen")
	game.resume_game()
	_check(game.game_mode == 2, "resume restores gameplay")

	game.last_android_back_ms = -100000
	game._on_android_back()
	_check(game.game_mode == 3, "android back opens pause menu")
	game._on_android_back()
	_check(game.game_mode == 3, "duplicate android back ignored")
	game.resume_game()

	game.catch_sequence_running = true
	var old_epoch: int = game.catch_epoch
	game._pause_for_background()
	_check(not game.catch_sequence_running, "interruption cancels catch sequence")
	_check(game.catch_epoch > old_epoch, "pending catch awaits invalidated")
	_check(game.game_mode == 3, "catch interruption shows pause")
	game._set_world_running(false)

	game._prepare_stage(4)
	await process_frame
	_check(game.room.decorations.size() == 8, "boss room props remain")
	game.room.set_boss_warning(Vector2(500, 410), 0.5, true)
	_check(game.room.boss_warning_active, "boss warning retained")
	_check(game.room.dynamic_layer != null, "boss warning has overlay")
	game.room.set_boss_warning(Vector2.ZERO, 0.0, false)
	game._set_world_running(false)
	print("V2.6 POLISH SMOKE TEST:", failures, "failure(s)")
	quit(0 if failures == 0 else 1)
