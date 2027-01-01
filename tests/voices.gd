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
	var missing := PackedStringArray()
	for scene in [
		Story.INTRO,
		Story.FISH,
		Story.JUMP,
		Story.FALL,
		Story.WAIT,
		Story.REST,
		Story.REUNION,
		Story.FIGHT,
		Story.LOVE,
		Story.TURN,
		Story.HUNT,
		Story.PANIC,
		Story.THIRST
	]:
		for line in scene:
			check(not cues.has(line[3]), "Duplicate dialogue ID " + line[3])
			cues[line[3]] = true
			if line[3] in ["pause", "strike_pause"]:
				continue
			if not ResourceLoader.exists("res://assets/voice/%s.mp3" % line[3]):
				missing.append(line[3])
	var recordings := 0
	for file in DirAccess.get_files_at("res://assets/voice"):
		if file.ends_with(".mp3"):
			recordings += 1
			var clip = load("res://assets/voice/" + file)
			check(
				clip is AudioStreamMP3 and not clip.loop and clip.get_length() > .15,
				"Invalid clip " + file
			)
	print("Recordings checked: ", recordings, " / subtitle-only lines: ", missing.size())
	check(missing.is_empty(), "Dialogue missing")
	if not missing.is_empty():
		print("Recording slots awaiting takes: ", ", ".join(missing))
	voice.say("check")
	await create_timer(.16).timeout
	check(voice.playing, "Fisherman warning silent")
	check(game.music.volume_db < voice.music_level, "Score did not duck")
	voice.say("no_such_take")
	check(not voice.playing, "Missing cue replayed stale audio")
	game._use("friend")
	check(game.hud.subtitle.text == Story.INTRO[0][1], "Missing opening line")
	game._next_line()
	check(game.hud.subtitle.text == Story.INTRO[1][1], "Dialogue did not advance")
	if "beach02" not in missing:
		check(
			voice.playing and voice.stream.resource_path.ends_with("beach02.mp3"),
			"Speech did not advance"
		)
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
	var prior := ""
	for i in 12:
		game.taunt = -1
		game._pursue(.01, -game.player.position.z)
		check(game.banter.last_cue != prior and game.banter.last_cue in cues, "Invalid pursuit cue")
		prior = game.banter.last_cue
		voice.stop()
	save.clear()
	game.music.stop()
	await create_timer(.35).timeout
	game._menu()
	await scene_changed
	await create_timer(.5).timeout
	print(cues.size(), " cues checked. Playback checks passed: ", not failed)
	quit(1 if failed else 0)
