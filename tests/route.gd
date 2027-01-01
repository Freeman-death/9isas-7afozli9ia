extends SceneTree
## Run with godot --headless --fixed-fps 60 --script tests/route.gd.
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


func type_keys(keys: String) -> void:
	for character in keys:
		var key := InputEventKey.new()
		key.pressed = true
		key.keycode = (
			KEY_ENTER
			if character == "\n"
			else (
				KEY_BACKSPACE
				if character == "<"
				else KEY_DELETE if character == "#" else character.to_upper().unicode_at(0)
			)
		)
		key.unicode = character.unicode_at(0) if not character in "\n<#" else 0
		root.push_input(key)


func run() -> void:
	save = root.get_node("SaveState")
	save.save_path = "user://test-reunion.json"
	await load_game()
	use("rod")
	check("rod" not in game.flags, "Fisher should require meeting 7afozli9")
	use("friend")
	use("rod")
	check(not game.world.gates.rod.collision_layer, "Pier locked")
	await cross(15, 40, [16.2, 21.2, 26.2, 31.2, 36.2], false)
	use("stone")
	check(game.world.bridge.collision_layer == 1, "Bridge missing")
	use("fuse")
	check("fuse" not in game.flags, "Circuit needs three keys")
	for id in ["key0", "key1", "key2", "fuse", "password"]:
		use(id)
	check(game.mode == "play", "Clue bypass")
	for i in 6:
		use("glyph_" + str(i))
		use("index_" + str(i))
	use("password")
	check(
		game.mode == "terminal" and game.world.gates.password.visible,
		"Interaction bypassed password"
	)
	type_keys("bad\n")
	check(
		game.world.gates.password.visible and game.mode == "terminal", "Incorrect password accepted"
	)
	type_keys("xx#openn<me\n")
	check(
		game.mode == "play" and not game.world.gates.password.visible,
		"Manual entry/edit failed: " + game.locks.field.text
	)
	if game.mode != "play":
		quit(1)
		return
	game.checkpoint = 83
	game._save()
	await load_game(true)
	check(game.checkpoint == 83 and "password" in game.flags, "Continue lost progress")
	for i in 4:
		use("switch" + str(i))
	check(game.world.gates.closed.visible, "Bridge prank failed")
	await cross(83, 120, [90, 97.6, 105, 110, 115], false)
	use("plate")
	check("plate" not in game.flags, "Empty plates opened")
	var boxes = game.weights.crates.keys()
	for i in 4:
		boxes[i].position = game.weights.scales[i / 2] + Vector3(.42 if i % 2 else -.42, .48, 0)
		boxes[i].linear_velocity = Vector3.ZERO
	check(not game.weights.balanced(), "Shutter bypass")
	for side in [-1, 1]:
		game.player.position = game.world.at(3 * side, 122)
		for turn in 3:
			game.weights.rotate_lamp()
	use("plate")
	check("plate" in game.flags, "Correct weights rejected")
	use("quit")
	check(game.mode == "leave", "Missing abandonment choice")
	game._ending("THE THIRD WHEEL")
	check(game.mode == "ended" and save.read_save().is_empty(), "Third Wheel failed")
	paused = false
	await load_game()
	for key in ["friend", "rod", "stone", "password", "plate"]:
		game.flags[key] = true
	game._sync()
	await cross(132, 155, [133, 139, 145, 151], true)
	await cross(155, 169, [156, 162.5], false)
	use("door2")
	for i in 3:
		check(not game.world.gates["door" + str(i)].visible, "Three doors should open")
	use("entrance")
	use("memory0")
	check(game.memory == 0, "Wrong wedding order accepted")
	use("memory1")
	game.checkpoint = 340
	game._save()
	await load_game(true)
	check(game.memory == 1, "Album lost on reload")
	for id in ["memory2", "memory0", "heart"]:
		use(id)
	check("heart" in game.flags, "Heart did not unlock")
	for ending in ["THE PROFESSIONAL MEDDLER", "TRUE LOVE"]:
		if ending == "TRUE LOVE":
			await load_game()
			for i in 5:
				use("photo" + str(i))
		game._reunion()
		while game.mode == "talk":
			game._next_line()
		check(game.chasing and game.world.beast.visible, "No chase")
		await load_game(true)
		check(game.chasing and game.checkpoint == 345, "Chase checkpoint lost")
		game.enemy_d = 345
		game._pursue(.016, 345)
		check(game.falls == 1 and game.enemy_d > 345, "No catch recovery")
		if ending == "THE PROFESSIONAL MEDDLER":
			await cross(345, 325, [331], true)
			await cross(181, 156, [175, 167, 161], true)
			await cross(156, 130, [154.4, 148.5, 142.5, 136.5], false)
			await cross(130, 103, [128, 118.5, 113.5, 108.5], false)
			await cross(103, 81, [101.5, 96], true)
			await cross(81, 51, [68], true)
			await cross(51, 41, [], true)
			await cross(41, 15, [39.7, 34.7, 29.7, 24.7, 19.7], false)
			await cross(15, 4, [14.8], true)
		else:
			game._pursue(.016, 4)
		while game.mode == "talk":
			game._next_line()
		check(game.mode == "ended" and ending in game.hud.detail.text, "Missing " + ending)
	save.clear()
	game.get_node("Effect").stop()
	await create_timer(.2).timeout
	print("Route checks complete. Failures: ", failures)
	change_scene_to_file("res://scenes/main_menu_ui.tscn")
	await scene_changed
	quit(1 if failures else 0)


# Drive the actual CharacterBody and Jolt collision surfaces, one flag at a time.
func cross(start: int, finish: int, jumps: Array, sprint: bool) -> void:
	game.flags.rest_heard = true
	game.flags.leap_heard = true
	game.checkpoint = start
	# Start the return crossing with the boulder moving away from the landing.
	if start == 181:
		game.time = 0.0
	game._reset()
	var direction := signi(finish - start)
	var player = game.player
	var original: int = game.falls
	var reached := false
	Input.action_press("move_forward")
	if sprint:
		Input.action_press("sprint")
	for i in 540:
		await physics_frame
		Input.action_release("jump")
		var d: float = -player.position.z
		if game.toll_prompt:
			var press := InputEventAction.new()
			press.action = "interact"
			press.pressed = true
			game._unhandled_input(press)
			type_keys("no\n")
			check(game.world.toll.visible and game.mode == "terminal", "Toll bypass")
			type_keys("openme\n")
			check(not game.world.toll.visible, "Toll still closed")
		if game.falls != original:
			break
		if (d - finish) * direction >= 0 or game.mode == "talk":
			reached = true
			break
		if not jumps.is_empty() and (d - jumps[0]) * direction >= 0:
			Input.action_press("jump")
			jumps.pop_front()
		if i % 6 == 0 and OS.is_stdout_verbose():
			print(start, "  ", i, "  ", player.position)
	Input.action_release("jump")
	Input.action_release("sprint")
	Input.action_release("move_forward")
	check(
		reached,
		"Cross %d to %d, at %s / %s" % [start, finish, player.position, game.hud.toast.text]
	)
	print("Cross ", start, " to ", finish, " ", reached)
