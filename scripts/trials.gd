extends Node
## The three cliff-top trials occupy distances 185..323 along the original route.
## Permanent solves use the game's flags. Transient timers reset at a flag.

const FLOOR_Y := 6.2
const ECHOES := [[0, 2, 1, 2], [2, 1, 0, 2, 0]]
const BELLS := ["SUN", "MOON", "STAR"]
const AXES := [239.0, 251.0, 261.0, 272.0]
const LANES := [-1, 0, 1, 0, 1, 0]
const GAP := 4.5
const FIRST_ROW := 288.0
const LANE_WIDTH := 2.8

var game
var w
var lamps: Array[OmniLight3D] = []
var notes: Array[AudioStreamPlayer] = []
var axes: Array[Node3D] = []
var tiles := []
var stage := 0
var playback := -1.0
var played := 0
var entered := 0
var armed := false
var blind_time := 0.0
var timer := -1.0
var swings := 0.0
var steps := 0
var collapsed := false


func setup(owner_game) -> void:
	game = owner_game
	w = game.world
	_souk()
	_aqueduct()
	_mirror()


func p(x: float, d: float, h := 0.0) -> Vector3:
	return Vector3(x, FLOOR_Y + h, -d)


func _souk() -> void:
	w.ground(185, 231, 18, w.STONE, FLOOR_Y)
	w.box(p(0, 208, .01), Vector3(3, .02, 46), "883741", false, true)
	for side in [-1, 1]:
		for i in 7:
			var d := 189 + i * 6
			w.model("loom", p(side * 6.3, d), 1, side * PI / 2)
			w.model("urn", p(side * 4.95, d + .95), 1 + i * .05)
			w.model("crate", p(side * 5.55, d - 1))
			w.model("basket", p(side * 5.55, d - 1, 1))
			w.model("lantern", p(side * 4.5, d - 2.15, 2.53))
			w.box(p(side * 6.6, d, .58), Vector3(4, 1.16, 4.9), "", true)
		w.model("palm", p(side * 4.8, 207))
		w.model("obelisk", p(side * 4.5, 217))
	for i in 3:
		var x := (i - 1) * 3.5
		var pos := p(x, 201 - absf(x) * .45)
		var yaw := -.15 * x
		w.model("gong", pos, 1, yaw)
		w.box(pos + Vector3.UP, Vector3(1.75, 2, .45), "", true).rotation.y = yaw
		w.letter(BELLS[i], pos + Vector3.UP * 2.7, .007, yaw)
		w.target("trial_bell" + str(i), "Strike " + BELLS[i], pos + Vector3.UP * 1.34, null, .48)
		var light := OmniLight3D.new()
		w.add_child(light)
		light.position = pos + Vector3(0, 1.45, 1)
		light.light_color = Color("ffcb52")
		light.omni_range = 3.0
		light.light_energy = 0.0
		lamps.append(light)
		var sound := AudioStreamPlayer.new()
		add_child(sound)
		sound.stream = preload("res://assets/kenney/weapon_change.ogg")
		sound.volume_db = -5
		sound.pitch_scale = [.62, 1, 1.46][i]
		notes.append(sound)
	w.model("urn", p(0, 194))
	w.target("trial_listen", "Listen / replay", p(0, 194, .96))
	w.signpost(p(-2.9, 193), "ROUND 1\nCOPY THE BELLS", .35)
	w.signpost(p(2.9, 193), "ROUND 2\nPLAY BACKWARDS", -.35)
	w.gate("trial_echo", 209, 20, FLOOR_Y)
	w.letter("PAY WITH A SONG", p(0, 208.8, 1.6), .006, 0, w.gates.trial_echo)
	# The apparent refuge is a timed airlock.
	w.signpost(p(-3.1, 213), "SAFE ROOM\nNO REFUNDS", .45)
	w.signpost(p(3.1, 213), "LIGHT THE LAMP\nLOOK BACK", -.45)
	w.model("crate", p(1.9, 217))
	w.model("lantern", p(1.9, 217, 1))
	w.target("trial_lamp", "Light the lamp", p(1.9, 217, 1.3))
	w.model("urn", p(-1.9, 217))
	w.target("trial_fake", "Instant exit?", p(-1.9, 217, 1))
	w.gate("trial_shutter", 220, 20, FLOOR_Y)
	w.gate("trial_exit", 228, 20, FLOOR_Y)
	w.letter("DON'T WATCH ME", p(0, 219.8, 1.6), .006, 0, w.gates.trial_shutter)
	w.letter("SECOND SHIFT", p(0, 227.8, 1.6), .006, 0, w.gates.trial_exit)
	w.box(p(0, 224, .48), Vector3(6, .96, .8), "", true)
	for i in 6:
		w.model("crate", p(i - 2.5, 224), Vector3(1, .96, .8))


func _aqueduct() -> void:
	for span in [
		[231, 235, 8], [235, 245, 3], [247, 253, 3], [253, 257, 8], [257, 265, 3], [268, 277, 3]
	]:
		w.ground(span[0], span[1], span[2], w.TEAL, FLOOR_Y)
		for side in [-1, 1]:
			var offset: float = side * (span[2] * .5 - .08)
			w.box(
				p(offset, (span[0] + span[1]) * .5, .012),
				Vector3(.14, .02, span[1] - span[0]),
				"dcb35e"
			)
	for d in AXES:
		for side in [-1, 1]:
			w.model("obelisk", p(side * 4.75, d, -1.25), 1.45)
			w.model("rock", p(side * 4.75, d, -7.5), Vector3(2.2, 4.8, 2.1))
		w.box(p(0, d, 5.52), Vector3(9.7, .31, .36), w.WOOD)
		w.box(p(0, d, .012), Vector3(3, .024, .55), "cc4147")
		axes.append(w.model("pendulum", p(0, d, 5.47)))
	w.signpost(p(2.5, 233), "RED STRIPES\nTIME YOUR RUN", -.3)
	for d in [234, 244.6, 247.4, 254, 256, 264.6, 268.4, 276.6]:
		for side in [-1, 1]:
			w.model("lantern", p(side * 1.34, d), .58)


func _mirror() -> void:
	w.ground(277, 285, 13, w.SLATE, FLOOR_Y)
	w.ground(313, 323, 13, w.SLATE, FLOOR_Y)
	w.gate("trial_mirror", 316, 16, FLOOR_Y)
	w.letter("SIX TRUE STEPS", p(0, 315.8, 1.5), .006, 0, w.gates.trial_mirror)
	w.signpost(p(-3, 283), "BRASS LIES\nFOLLOW AMBER", .35)
	w.signpost(p(3, 283), "THE MIRROR\nSWAPS SIDES", -.35)
	for side in [-1, 1]:
		w.box(p(side * 6.45, 299.5, 1.6), Vector3(.8, 8, 32), w.SLATE, true, true)
		for row in 7:
			w.model("obelisk", p(side * 5.65, 285.75 + row * GAP))
	w.box(p(0, 299.5, 5.25), Vector3(13, .5, 32), w.SLATE)
	for row in LANES.size():
		var d := FIRST_ROW + row * GAP
		var lane: int = LANES[row]
		var strip := []
		for col in [-1, 0, 1]:
			var x: float = col * LANE_WIDTH
			var tile = w.box(p(x, d, -.21), Vector3(2.7, .42, 3.55), w.TEAL, true, true)
			# The ceiling reflects the path with left and right exchanged.
			var hue := "ffbc45" if col == -lane else "29676d"
			w.box(p(x, d, 4.93), Vector3(2.65, .16, 1.2), hue)
			if col == -lane:
				w.model("lantern", p(x, d, 4.18), 1.2)
			var inlay = w.box(p(x, d, .015), Vector3(1.2, .03, 1.2), "efbe62")
			inlay.rotation.y = PI / 4
			# Brass diamonds point to the wrong lane. On the return, surviving
			# tiles instead light up to show the route from the opposite end.
			strip.append(
				{
					"tile": tile,
					"inlay": inlay,
					"safe": col == lane,
					"decoy": col == (lane + 2) % 3 - 1
				}
			)
		tiles.append(strip)
		w.letter("0" + str(row + 1), p(-5.98, d, 1.5), .011, PI / 2)


func sync() -> void:
	for id in w.targets:
		if id.begins_with("trial"):
			var lock := "trial_exit" if id in ["trial_lamp", "trial_fake"] else "trial_echo"
			w.targets[id].marker.visible = not game.chasing and lock not in game.flags
	var opened: bool = game.chasing or "trial_exit" in game.flags
	w.set_solid(w.gates.trial_shutter, not opened and timer < 0)
	w.set_solid(w.gates.trial_exit, not opened and timer < 1.4)


func reset() -> void:
	stage = 1 if "encore" in game.flags else 0
	playback = -1
	played = 0
	entered = 0
	timer = -1
	armed = false
	blind_time = 0
	swings = 0
	collapsed = false
	steps = 0
	for light in lamps:
		light.light_energy = 0
	for strip in tiles:
		for item in strip:
			item.inlay.visible = (
				item.safe if game.chasing or "trial_mirror" in game.flags else item.decoy
			)
			w.set_solid(item.tile, not game.chasing or item.safe)
	sync()


func area(d: float) -> String:
	if d < 231:
		return "05   BELL SOUK"
	if d < 277:
		return "06   KNIFE AQUEDUCT"
	return "07   HALL OF LIES"


func goal(d: float) -> String:
	if d < 231:
		if "trial_echo" not in game.flags:
			if playback >= 0:
				return "Listen     /     Watch for the flashing gong"
			if played == 0:
				return "Use the blue urn by the gongs to hear the pattern"
			var order := "REVERSE" if stage else "REPEAT"
			return (
				"%s the pattern   %d / %d     Urn to replay"
				% [order, entered, ECHOES[stage].size()]
			)
		if "trial_exit" not in game.flags:
			if timer >= 0:
				return "VAULT   /   Run and jump the crates!    %.1f s" % (4.5 - timer)
			return "Look back toward the beach" if armed else "Find the real exit switch"
	if d < 277:
		return "Time the swinging blades   /   Jump the two broken spans"
	if "trial_mirror" not in game.flags:
		return "Mirror the hanging lamps   /   Land on each row   %d / 6" % steps
	return "Follow the path to the villa"


func use(id: String) -> void:
	if game.chasing:
		return
	if id == "trial_lamp" or id == "trial_fake":
		if "trial_exit" in game.flags or timer >= 0:
			return
		armed = id == "trial_lamp"
		blind_time = 0
		game.hud.notice(
			(
				"The door refuses to open while watched."
				if armed
				else "7afozli9  /  Instant disappointment. Try the lamp."
			)
		)
		return
	if "trial_echo" in game.flags or playback >= 0:
		return
	if id == "trial_listen":
		entered = 0
		played = 0
		playback = 0
		return
	if not id.begins_with("trial_bell") or played == 0:
		game.hud.notice("Play the blue urn first.")
		return
	var index := int(id.right(1))
	_strike(index)
	var pattern: Array = ECHOES[stage]
	var expected: int = pattern[-1 - entered] if stage else pattern[entered]
	if index != expected:
		entered = 0
		game.hud.notice("Wrong bell. Try again or replay the urn.")
		return
	entered += 1
	if entered == pattern.size():
		entered = 0
		if stage == 0:
			stage = 1
			played = 0
			game._grant("encore")
			game.hud.notice("7afozli9  /  Encore! Play the next pattern BACKWARDS.", 4)
		else:
			game._grant("trial_echo")
			game.hud.notice("The night market is open!")


func _strike(index: int) -> void:
	lamps[index].light_energy = 9.0
	notes[index].play()


func tick(delta: float, d: float) -> bool:
	for light in lamps:
		light.light_energy = maxf(0, light.light_energy - delta * 18)
	if playback >= 0:
		playback += delta
		if played == ECHOES[stage].size():
			if playback >= played * .86:
				playback = -1
		elif playback >= played * .86:
			var index: int = ECHOES[stage][played]
			_strike(index)
			game.hud.notice(BELLS[index], .58)
			played += 1

	if armed:
		blind_time = blind_time + delta if game.player.camera.global_basis.z.z < -.5 else 0.0
		if blind_time >= .35:
			armed = false
			timer = 0.0
			sync()
			game.hud.notice("Run! The second gate opens late.", 1.4)
	if timer >= 0:
		timer += delta
		if d > 229:
			game._grant("trial_exit")
			timer = -1
		elif timer >= 4.5:
			game._fail("spike", "7afozli9  /  Safe room warranty expired.")
			return true
		else:
			sync()

	swings += delta
	for i in axes.size():
		var blade: Node3D = axes[i]
		blade.rotation.z = sin(swings * (1.75 + i * .19) + i * 1.27) * .93
		if absf(d - AXES[i]) > .39:
			continue
		var center := blade.to_global(Vector3(0, -4.6, 0))
		var feet: Vector3 = game.player.position
		var nearest := clampf(center.y, feet.y + .32, feet.y + 1.48)
		if Vector2(feet.x - center.x, nearest - center.y).length() < 1.08:
			game._fail("pebble", "7afozli9  /  I asked for a shortcut. They heard CUT.")
			return true

	if d > 285 and d < 313 and not collapsed:
		_floor_step(d)
	if d >= 313 and d < 316 and steps < 6 and not game.chasing and "trial_mirror" not in game.flags:
		game._fail("fall", "You missed a seal. Touch all six rows.")
		return true
	return false


func _floor_step(d: float) -> void:
	if not game.player.is_on_floor() or game.chasing or "trial_mirror" in game.flags:
		return
	var row := roundi((d - FIRST_ROW) / GAP)
	var lane := roundi(game.player.position.x / LANE_WIDTH)
	if row < 0 or row >= LANES.size() or absi(lane) > 1 or absf(d - (FIRST_ROW + row * GAP)) > 2:
		return
	if row < steps:
		return
	if row != steps or LANES[row] != lane:
		collapsed = true
		for item in tiles[row]:
			w.set_solid(item.tile, false)
			item.inlay.hide()
		game.hud.notice("7afozli9  /  You trusted my brass? Look UP.", 1.5)
		return
	for item in tiles[row]:
		item.inlay.visible = item.safe
	steps += 1
	_strike((lane + 1) % 3)
	if steps == LANES.size():
		game._grant("trial_mirror")
		game.hud.notice("Six seals. The last door is open.")
