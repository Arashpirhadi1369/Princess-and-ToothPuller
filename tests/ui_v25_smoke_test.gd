extends SceneTree
## Headless Godot UI smoke test. Does not touch user save.
## Run: godot --headless --path . --import
##      godot --headless --path . --script res://tests/ui_v25_smoke_test.gd

const HUD_SCRIPT = preload("res://scripts/hud.gd")
var failures: int = 0

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, title: String) -> void:
	print(("PASS " if ok else "FAIL ") + title)
	if not ok:
		failures += 1

func _run() -> void:
	var hud = HUD_SCRIPT.new()
	root.add_child(hud)
	await process_frame
	_check(hud.overlay_mode == "start", "starts at main menu")
	_check(hud.stage_buttons.size() == 5, "five stage cards")
	_check(hud.stage_thumbnails.size() == 5, "five stage images")
	_check(hud.shop_previews.size() == 4, "four shop previews")
	_check(hud.main_menu_skin.bottom_buttons.size() == 6 and hud.main_menu_skin.bottom_buttons[5].visible, "native quit control available on main menu")
	_check(hud.stage_buttons[0].disabled == false, "first stage unlocked")
	_check(hud.stage_buttons[1].disabled, "later stage initially locked")

	hud.unlocked_level = 2
	hud.best_rating = [3, 2, 1, 0, 0]
	hud.chosen_level = 1
	hud.show_start()
	_check(not hud.stage_buttons[1].disabled, "unlocked second stage selectable")
	_check(hud.stage_buttons[4].disabled, "final stage remains locked")
	_check(hud.stage_captions[0].text.contains("★"), "rating stars displayed")
	_check(hud.stage_picker_label.text.contains("باغ"), "selected stage label updated")

	hud.show_shop()
	_check(hud.overlay_mode == "shop", "shop opens")
	_check(hud.shop_previews[0].visible, "shop art visible")
	_check(hud.costume_buttons[3].visible, "all cosmetic choices visible")
	hud._on_shop_tab(1)
	_check(hud.shop_tab == 1, "trail tab switches")
	_check(hud.shop_names[1].text == "رنگین‌کمان", "trail preview label updated")
	hud.set_shop_message("تست بازخورد")
	_check(hud.hint_label.text == "تست بازخورد", "purchase feedback label works")

	hud.show_paused()
	_check(hud.quit_button.visible and hud.handed_button.visible, "pause actions visible")
	_check(hud.music_button.visible and hud.effects_button.visible, "pause audio settings accessible")
	hud.show_story(0, "فصل اول", "شروع داستان")
	_check(not hud.stage_thumbnails[0].visible, "stage cards hidden on story")
	_check(not hud.shop_previews[0].visible, "shop previews hidden on story")
	_check(not hud.quit_button.visible, "quit button hidden on story")

	print("UI v2.5 SMOKE TEST:", failures, "failure(s)")
	quit(0 if failures == 0 else 1)
