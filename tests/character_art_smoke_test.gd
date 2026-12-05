extends SceneTree
## Godot 4.7 runtime test: godot --headless --path . --script res://tests/character_art_smoke_test.gd
## Leaves save files and player profile untouched.

var failures: int = 0


func _initialize() -> void:
	call_deferred("run_checks")


func check(ok: bool, description: String) -> void:
	print(("PASS " if ok else "FAIL ") + description)
	if not ok:
		failures += 1


func run_checks() -> void:
	var player_scene: PackedScene = load("res://scenes/player.tscn")
	var chaser_scene: PackedScene = load("res://scenes/chaser.tscn")
	check(player_scene != null, "princess scene opens")
	check(chaser_scene != null, "tooth puller scene opens")
	if player_scene == null or chaser_scene == null:
		quit(1)
		return
	var princess = player_scene.instantiate()
	var chaser = chaser_scene.instantiate()
	root.add_child(princess)
	root.add_child(chaser)
	await process_frame
	for actor in [princess, chaser]:
		check(actor.has_node("GlowSprite"), "character has glow sprite")
		check(actor.has_node("CharacterFXBack") and actor.has_node("CharacterFXFront"), "character FX both layers exist")
		check(actor.sprite.region_enabled and actor.glow.region_enabled, "sprite and glow use matching regions")
		actor.set_reduced_character_fx(true)
		check(actor.character_fx_back.reduced_effects, "mobile low FX setting propagates")
		actor.set_reduced_character_fx(false)
		actor.reset_at(Vector2(190, 550))
		check(actor.sprite.region_rect == actor.glow.region_rect, "outline matches animation frame")
	princess.set_costume(3)
	check(princess.costume == 3, "purchased outfit sprite remains selectable")
	princess.start_caught_showcase(1.0)
	princess._update_visual(0.016)
	check(princess.character_fx_front.state == "caught", "caught reaction visible")
	princess.reset_at(Vector2(190, 550))
	princess.celebrate()
	princess._update_visual(0.016)
	check(princess.character_fx_front.state == "victory", "victory FX visible")
	chaser.start_tease_showcase(1.0)
	chaser._update_visual(0.016)
	check(chaser.character_fx_front.state == "laugh", "tooth puller laugh animation")
	chaser.reset_at(Vector2(980, 550))
	chaser.stun(2.0)
	chaser._update_visual(0.016)
	check(chaser.character_fx_front.state == "stun", "tooth puller stun animation")
	print("CHARACTER ART SMOKE TEST COMPLETE: ", failures, " failures")
	quit(0 if failures == 0 else 1)
