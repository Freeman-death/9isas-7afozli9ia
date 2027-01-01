extends RefCounted
## Contextual conversations share the main game's voice player. Major conversations
## use the usual next-line control, while pursuit lines never take movement away.

const Story := preload("res://scripts/story.gd")
const COLORS := {"Player": "a3fcf3", "Zarzour": "ffa38b", "7afozli9": "ddf996"}
var next_chat := 0.0
var next_fall := 0.0
var last_checkpoint := -1
var stood_still := 0.0
var last_cue := ""
var near_exit := false
var pending_fall := false
var caption: Label
var caption_end := 0.0
var tumble: Tween


func _caption(game, words: String, seconds: float) -> void:
	if not is_instance_valid(caption):
		caption = game.hud.label(game.hud, 0, .72, 1, 23, "fff5db")
		caption.add_theme_font_override("font", game.hud.ARABIC)
		game.hud.move_child(caption, game.hud.curtain.get_index())
	caption.text = words
	caption.visible = true
	caption_end = game.time + seconds


func quest(game) -> void:
	_caption(game, Story.QUEST, 4.5)


func present(game, row: Array) -> void:
	if is_instance_valid(caption):
		caption.hide()
		caption_end = 0.0
	var ui = game.hud
	ui.speaker.add_theme_color_override("font_color", Color(COLORS.get(row[0], "ffd481")))
	ui.subtitle.add_theme_font_size_override("font_size", 22 if row[1].length() > 65 else 26)
	ui.show_line(row)
	game.voice.say(row[3])
	match row[3]:
		"trip04":
			var hero: Node3D = game.world.hero
			tumble = hero.create_tween()
			(
				tumble
				. tween_property(hero, "rotation:z", PI * .45, .38)
				. set_trans(Tween.TRANS_QUAD)
				. set_ease(Tween.EASE_IN)
			)
			tumble.tween_callback(game._sound.bind(game.HIT, .7))
			tumble.tween_interval(.65)
			tumble.tween_property(hero, "rotation:z", 0.0, .35)
		"fight_scene10":
			game.music.stop()
			game.world.hero.rotation.x = .22
		"fight_scene14":
			game.world.hero.rotation.x = 0.0
		"fight_scene16":
			game.jitter = .65
		"betray12":
			var beast: Node3D = game.world.beast
			var direction: Vector3 = beast.position.direction_to(game.player.position)
			beast.create_tween().tween_property(
				beast, "position", beast.position + direction * .42, .7
			)
		"sand04":
			var beast: Node3D = game.world.beast
			beast.position = game.player.position - game.player.global_basis.z * 6
			beast.position.y = 0
			beast.look_at(
				Vector3(game.player.position.x, 0, game.player.position.z), Vector3.UP, true
			)
			beast.show()
			game._animate(beast, "Idle")


func _conversation(game, id: String, rows: Array) -> void:
	var hero: Node3D = game.world.hero
	var player = game.player
	var original: Vector3 = hero.position
	if id in ["rest", "trip", "leap"]:
		hero.position = player.position - player.global_basis.z * 2.3 + player.global_basis.x * .5
		hero.position.y = player.position.y
		hero.look_at(
			Vector3(player.position.x, hero.position.y, player.position.z), Vector3.UP, true
		)
		player.face(hero.position + Vector3.UP * 1.48 - player.camera.global_position)
		game._animate(hero, "Idle")
	elif original.distance_to(player.position) < 4:
		player.face(original + Vector3.UP * 1.48 - player.camera.global_position)
	game.flags[id + "_heard"] = true
	game.player.velocity = Vector3.ZERO
	game.idle = 0
	next_chat = game.time + 35
	game._talk(id, rows)


func tick(game, delta: float, d: float) -> void:
	if is_instance_valid(caption):
		caption.visible = game.mode == "play" and game.time < caption_end
	if game.mode != "play":
		return
	if game.chasing:
		stood_still = stood_still + delta if game.player.velocity.length() < .35 else 0.0
		return
	if "friend" not in game.flags or not game.player.is_on_floor():
		return
	if d >= 120.5 and d < 124 and "rest_heard" not in game.flags:
		_conversation(game, "rest", Story.REST)
	elif game.time >= next_chat and not game.voice.playing:
		if d >= 41.5 and d < 42.8 and "leap_heard" not in game.flags:
			_conversation(game, "leap", Story.JUMP)
		elif game.idle > 34 and "wait_heard" not in game.flags:
			_conversation(game, "wait", Story.WAIT)


func fall(game) -> void:
	if game.chasing:
		pending_fall = true
	elif "friend" in game.flags and game.time >= maxf(next_fall, next_chat) and randf() < .4:
		next_fall = game.time + 70
		_conversation(game, "trip", Story.FALL)


func chase(game, d: float) -> void:
	var gap: float = game.enemy_d - d
	var options := []
	if pending_fall:
		options.append(Story.HUNT[2])
		pending_fall = false
	elif d < 26 and not near_exit:
		options.append(Story.HUNT[6])
		near_exit = true
	else:
		if gap > 13:
			options.append(Story.HUNT[0])
		if stood_still > 1.3:
			options.append(Story.HUNT[1])
		if gap < 6:
			options.append(Story.HUNT[3])
		if game.checkpoint != last_checkpoint:
			options.append(Story.HUNT[4])
		if stood_still > 2.0:
			options.append(Story.HUNT[5])
		if options.is_empty() or randf() < .45:
			options.append_array(Story.PANIC.slice(0, 3) if d > 105 else Story.PANIC.slice(3))
	last_checkpoint = game.checkpoint
	var choices := options.filter(func(line): return line[3] != last_cue)
	if choices.is_empty():
		return
	var line: Array = choices.pick_random()
	last_cue = line[3]
	game.voice.say(last_cue)
	_caption(game, line[0] + "   /   " + line[1], 3.1)
