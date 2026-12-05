extends SceneTree
## v2.8.2 Godot runtime smoke test; this does not modify the real game save.
## Run after import: godot --headless --path . --script res://tests/menu_v282_smoke_test.gd

const HUD_SCRIPT = preload("res://scripts/hud.gd")
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL ") + what)
	if not ok:
		failures += 1

func _run() -> void:
	var ui = HUD_SCRIPT.new()
	root.add_child(ui)
	await process_frame
	var menu = ui.main_menu_skin
	check(menu != null and menu.visible, "native menu exists")
	check(menu.stage_buttons.size() == 5 and menu.stage_images.size() == 5, "five live stage cards")
	for i in range(5):
		var card: Button = menu.stage_buttons[i]
		var photo: TextureRect = menu.stage_images[i]
		check(card.clip_contents, "card %d clips its children" % (i + 1))
		check(photo.stretch_mode == TextureRect.STRETCH_KEEP_ASPECT_CENTERED, "stage %d shows whole artwork" % (i + 1))
		check(photo.texture.get_width() == 468 and photo.texture.get_height() == 396, "stage %d full art exists" % (i + 1))
		check(card.get_theme_stylebox("normal") is StyleBoxTexture, "stage %d textured card remains interactive" % (i + 1))
	check(menu.start_button.get_theme_stylebox("normal") is StyleBoxFlat, "gold start uses stable native skin")
	check(menu.bottom_buttons[0].get_theme_stylebox("hover") is StyleBoxFlat, "bottom menu uses stable hover state")
	menu._on_difficulty(2)
	var hard: StyleBoxFlat = menu.difficulty_buttons[2].get_theme_stylebox("normal") as StyleBoxFlat
	var normal: StyleBoxFlat = menu.difficulty_buttons[1].get_theme_stylebox("normal") as StyleBoxFlat
	check(hard != null and hard.bg_color.g > hard.bg_color.b, "hard difficulty becomes green")
	check(normal != null and normal.bg_color.b > normal.bg_color.g, "old selection becomes purple")
	ui.unlocked_level = 2
	ui.best_rating = [3, 2, 0, 0, 0]
	ui.show_start()
	menu._on_stage(1)
	check(menu.selected_level == 1 and menu.stage_stars[0].text == "★★★", "saved stars and selected stage are live")
	check(menu.stage_buttons[3].disabled, "locked stage remains inactive")
	ui.queue_free()
	print("v2.8.2 visual-fidelity smoke tests:", failures, "failure(s)")
	quit(0 if failures == 0 else 1)
