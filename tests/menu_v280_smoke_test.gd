extends SceneTree
## v2.8 native menu runtime smoke test. No game save file is modified.
## Run: godot --headless --path . --script res://tests/menu_v280_smoke_test.gd

const HUD_SCRIPT = preload("res://scripts/hud.gd")
var failures: int = 0


func _initialize() -> void:
	call_deferred("_run")


func check(ok: bool, message: String) -> void:
	print(("PASS " if ok else "FAIL ") + message)
	if not ok:
		failures += 1


func _run() -> void:
	var ui = HUD_SCRIPT.new()
	root.add_child(ui)
	await process_frame
	var menu = ui.main_menu_skin
	check(ui.overlay_mode == "start", "main menu starts")
	check(menu != null and menu.visible and not ui.card.visible, "native menu replaces old start panel")
	check(menu.get_node_or_null("DecorativePalaceBackdrop") != null, "decorative background is present")
	check(menu.get_node_or_null("UserSelectedMainMenuImage") == null, "no image containing baked buttons")
	check(menu.stage_buttons.size() == 5, "five real chapter buttons")
	check(menu.stage_images.size() == 5, "five independent chapter illustrations")
	check(menu.difficulty_buttons.size() == 3, "three interactive difficulty buttons")
	check(menu.bottom_buttons.size() == 6, "six real action buttons")
	check(menu.start_button != null and menu.start_button.text.contains("شروع"), "start is a real labeled button")
	check(not menu.stage_buttons[0].disabled and menu.stage_buttons[1].disabled, "initial locked state")

	# A green normal style must move when difficulty changes.
	menu._on_difficulty(2)
	check(menu.selected_difficulty == 2 and ui.chosen_difficulty == 2, "hard difficulty updates HUD")
	var hard_style: StyleBoxFlat = menu.difficulty_buttons[2].get_theme_stylebox("normal") as StyleBoxFlat
	var normal_style: StyleBoxFlat = menu.difficulty_buttons[1].get_theme_stylebox("normal") as StyleBoxFlat
	check(hard_style != null and hard_style.bg_color.g > hard_style.bg_color.b, "selected hard option turns green")
	check(normal_style != null and normal_style.bg_color.b > normal_style.bg_color.g, "previous normal option returns to purple")
	menu._on_difficulty(0)
	check(menu.difficulty_buttons[0].get_theme_stylebox("normal") != null, "easy style refreshed")
	check(menu.difficulty_value_label.text.contains("آسان"), "live difficulty caption updates")

	ui.unlocked_level = 2
	ui.best_rating = [3, 2, 0, 0, 0]
	ui.chosen_level = 0
	ui.show_start()
	check(not menu.stage_buttons[2].disabled and menu.stage_buttons[3].disabled, "chapter lock state follows save data")
	menu._on_stage(1)
	check(menu.selected_level == 1 and ui.chosen_level == 1, "chapter selection updates HUD")
	check(menu.selected_stage_label.text.contains("باغ"), "selected chapter name is live")
	check(menu.stage_stars[0].text == "★★★", "three stars rendered from saved rating")

	menu._on_bottom(2)
	check(menu.modal_layer.visible, "achievements dialog opens")
	menu.close_dialog()
	menu._on_bottom(4)
	check(menu.modal_layer.visible and menu.settings_controls[0].visible, "settings dialog and options open")
	menu.close_dialog()
	menu._on_bottom(3)
	check(menu.modal_layer.visible, "score dialog opens")
	menu.close_dialog()

	ui.show_shop()
	check(not menu.visible and ui.card.visible, "existing shop retained")
	ui.show_story(0, "داستان", "آغاز")
	check(not menu.visible and ui.card.visible, "existing story retained")
	ui.show_paused()
	check(not menu.visible and ui.card.visible, "existing pause retained")
	ui.show_start()
	check(menu.visible and not ui.card.visible, "return to interactive start menu")
	ui.show_quit_confirmation()
	check(not menu.visible and ui.card.visible, "quit confirmation retained")
	ui.cancel_quit_confirmation()
	check(menu.visible, "cancel quit returns to native menu")
	ui.queue_free()
	print("MENU v2.8 runtime checks:", failures, "failure(s)")
	quit(0 if failures == 0 else 1)
