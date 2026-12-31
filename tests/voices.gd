extends SceneTree
## Run in isolation. No writing to the player's settings or checkpoint slot.

const Story := preload("res://scripts/story.gd")
var failed := false


func _initialize() -> void:
	call_deferred("run")


func check(condition: bool, reason: String) -> void:
	if not condition:
		printerr(reason)
		failed = true


func run() -> void:
	var save = root.get_node("SaveState")
	save.save_path = "user://voice-test.json"
	save.voice_volume = 1.0
	change_scene_to_file("res://scenes/first.tscn")
	await scene_changed
	var game = current_scene
	var voice = game.voice
	var cues := {}
	for scene in [
		Story.INTRO, Story.FISH, Story.REUNION, Story.FIGHT, Story.LOVE, Story.TURN, Story.THIRST
	]:
		for line in scene:
			check(not cues.has(line[3]), "Duplicate dialogue ID " + line[3])
			cues[line[3]] = true
	for id in game.TAUNTS:
		cues[id] = true
	for d in [17, 52, 83, 101, 132, 169, 187]:
		cues["prank" + str(d)] = true
	for trap in game.world.ambushes:
		cues["drop" + str(trap.d)] = true
	for id in [
		"album",
		"bridge",
		"caught",
		"check",
		"credits",
		"doors",
		"exam",
		"fall",
		"fuse",
		"password",
		"pebble",
		"plate",
		"run",
		"skip",
		"spike",
		"stone",
		"toll",
		"water",
		"wind"
	]:
		cues[id] = true
	for id in cues:
		var clip = load("res://assets/voice/%s.mp3" % id)
		check(
			clip is AudioStreamMP3 and not clip.loop and clip.get_length() > .5, "Invalid cue " + id
		)

	game._use("friend")
	await create_timer(.16).timeout
	check(voice.playing and voice.stream.resource_path.ends_with("intro0.mp3"), "Intro silent")
	check(game.music.volume_db < voice.music_level, "Score did not duck")
	game._next_line()
	check(voice.stream.resource_path.ends_with("intro1.mp3"), "Speech did not advance")
	save.voice_volume = 0.0
	game._next_line()
	check(
		not voice.playing and game.hud.subtitle.text == Story.INTRO[2][1], "Muted dialogue failed"
	)
	await create_timer(.65).timeout
	check(is_equal_approx(game.music.volume_db, voice.music_level), "Score did not recover")
	save.voice_volume = .5
	game._reunion()
	while game.mode == "talk":
		game._next_line()
	check(game.chasing and voice.stream.resource_path.ends_with("/run.mp3"), "Missing chase scream")
	check(is_equal_approx(voice.volume_db, linear_to_db(.5) - 1), "Voice setting ignored")
	game._reset()
	check(not voice.playing, "Stale audio on checkpoint reset")
	for i in game.TAUNTS.size():
		game.taunt = -1
		game._pursue(.01, 207)
		check(voice.playing, "Missing pursuit taunt")
		voice.stop()
	check(game.unheard.is_empty(), "Taunts repeated before playing all variants")
	save.clear()
	game._menu()
	await scene_changed
	await create_timer(.5).timeout
	print(cues.size(), " cues checked. Playback checks passed: ", not failed)
	quit(1 if failed else 0)
