extends SceneTree
## Run with godot --headless --fixed-fps 60 --script tests/trials.gd.
## Retain the real player's checkpoint by using a separate test slot.

var game
var save
var failures := 0


func _initialize() -> void:
	call_deferred("run")


func check(condition: bool, message: String) -> void:
	if not condition:
		printerr("FAIL: ", message)
		failures += 1


func load_game(resume := false) -> void:
	save.resume = resume
	change_scene_to_file("res://scenes/first.tscn")
	await scene_changed
	game = current_scene
	await physics_frame
	await physics_frame


func use(id: String) -> void:
	var pos: Vector3 = game.world.targets[id].pos
	game.player.position = pos + Vector3(0, 0, 1.4)
	game.player.position.y = game.world.height(-pos.z)
	game.player.face(pos - game.player.camera.global_position)
	game._aim()
	check(game.focus == id, "Looking at %s targeted %s" % [id, game.focus])
	game._use(id)
	while game.mode == "talk":
		game._next_line()


func listen(t):
	use("trial_listen")
	for i in 320:
		t.tick(1. / 60, 194)
	check(t.playback < 0 and t.played > 0, "Completed playback")


func land(t, x, d):
	game.player.position = t.p(x, d, .05)
	game.player.velocity = Vector3.ZERO
	for i in 10:
		await physics_frame
	check(game.player.is_on_floor(), "Landed at %s" % d)
	t.tick(.01, d)


func run():
	save = root.get_node("SaveState")
	save.save_path = "user://test-trials.json"
	await load_game()
	game.set_physics_process(false)
	game.checkpoint = 189
	game._reset()
	var t = game.trials
	var gates = game.world.gates
	listen(t)
	use("trial_bell0")
	use("trial_bell1")
	check(t.entered == 0 and gates.trial_echo.visible, "Wrong note resets phrase")
	for note in [0, 2, 1, 2]:
		use("trial_bell" + str(note))
	game._reset()
	check(t.stage == 1 and gates.trial_echo.visible, "Encore persists")
	listen(t)
	for note in [0, 2, 0, 1, 2]:
		use("trial_bell" + str(note))
	check(not gates.trial_echo.visible, "Reverse phrase unlocks market")
	use("trial_fake")
	check(not t.armed, "Decoy lamp")
	use("trial_lamp")
	t.tick(.4, 216)
	check(gates.trial_shutter.visible, "Cannot watch shutter")
	game.player.face(Vector3.BACK)
	t.tick(.4, 216)
	check(not gates.trial_shutter.visible and gates.trial_exit.visible, "Staggered gates")
	check(t.tick(4.2, 222) and gates.trial_shutter.visible, "Timeout")
	use("trial_lamp")
	game.player.face(Vector3.BACK)
	t.tick(.4, 216)
	t.tick(1.2, 224)
	check(not gates.trial_exit.visible, "Second shutter opens")
	t.tick(.8, 230)
	game.checkpoint = 233
	game._reset()
	check(not gates.trial_exit.visible, "Permanent gate unlock")
	game.player.position = t.p(0, 239)
	check(t.tick(.01, 239), "Blade hits center")
	game.player.position = t.p(0, 239)
	check(not t.tick(.9, 239), "Blade misses at apex")
	game.checkpoint = 282
	await land(t, 0, 288)
	check(t.collapsed and not t.tiles[0][1].tile.visible, "False tile falls")
	game._reset()
	check(t.tiles[0][1].tile.visible, "Floor restored")
	for row in 6:
		await land(t, [-1, 0, 1, 0, 1, 0][row] * 2.8, 288 + row * 4.5)
	check(not gates.trial_mirror.visible, "Mirror seals")
	game.chasing = true
	game.checkpoint = 318
	game._sync()
	game._reset()
	check(t.tiles[0][0].tile.visible and not t.tiles[0][1].tile.visible, "Chase route marked")
	save.clear()
	change_scene_to_file("res://scenes/main_menu_ui.tscn")
	await scene_changed
	await create_timer(.4).timeout
	OS.delay_msec(180)
	print("Trial failures: ", failures)
	quit(1 if failures else 0)
