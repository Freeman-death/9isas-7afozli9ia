extends Node
## Behaviour independent of the authored dialogue and route milestones.
## Jump interception is deterministic. Only harmless apparitions use randomness.

var game
var world
var player
var specter: Node3D
var sound := AudioStreamPlayer3D.new()
var cooldown := 0.0
var haunt := 0.0
var last_scare := -1
var intercept := -1
var airborne := 0.0
var landing := 0.0
var landing_point := Vector3.ZERO
var shift := 0.0
const SHIFTS := {1: .76, 3: .68, 5: -.72}
var shifted := {}
var warnings := {}
var actor_shape: CollisionShape3D


func setup(owner_game) -> void:
	game = owner_game
	world = game.world
	player = game.player
	world.env.adjustment_enabled = true
	world.env.adjustment_saturation = 1.09
	world.env.adjustment_contrast = 1.04
	world.sun.light_angular_distance = .68
	world.sun.shadow_blur = 1.45
	world.sun.directional_shadow_blend_splits = true
	actor_shape = _capsule(world.hero, 1.85, .42)
	_capsule(world.lover, 1.8, .33)
	_capsule(world.beast, 3.0, .59)
	specter = world.model("friend", Vector3.ZERO)
	specter.hide()
	world.add_child(sound)
	sound.unit_size = 5
	sound.max_distance = 25
	# A permanently marked edge and a short warning pulse telegraph the
	# landing shift. Marked platforms never move on the return trip.
	for i in SHIFTS:
		var pad: Node3D = world.platforms[i].body
		var side := signf(SHIFTS[i])
		var lamp: Node3D = world.model("lantern", Vector3(1.73 * side, .175, 0), .58, 0, pad)
		var pulse := OmniLight3D.new()
		lamp.add_child(pulse)
		pulse.position.y = .42
		pulse.omni_range = 2.65
		pulse.light_color = Color("ff8245")
		pulse.light_energy = 0
		warnings[i] = pulse
	player.jumped.connect(_jumped)
	game.hud.panel.visibility_changed.connect(_cut_scare)


func _cut_scare() -> void:
	if game.hud.panel.visible:
		if game.cinematic and not world.beast.visible:
			world.hero.show()
		haunt = 0
		sound.stop()
		specter.hide()


func _capsule(actor: Node3D, height: float, radius: float) -> CollisionShape3D:
	# Kinematic actors move with their rig. Keep their colliders on the NPC
	# layer so a scripted interception can't lock the player inside a wall.
	var body := AnimatableBody3D.new()
	body.sync_to_physics = false
	body.collision_layer = 2
	body.collision_mask = 1
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = radius
	capsule.height = height
	collider.shape = capsule
	collider.position.y = height * .5
	body.add_child(collider)
	actor.add_child(body)
	actor.visibility_changed.connect(func(): body.collision_layer = 2 if actor.visible else 0)
	body.collision_layer = 2 if actor.visible else 0
	return collider


func reset() -> void:
	specter.hide()
	sound.stop()
	haunt = 0
	cooldown = randf_range(11, 20)
	intercept = -1
	airborne = 0
	landing = 0
	for i in warnings:
		warnings[i].light_energy = 0
	for i in shifted:
		var pad: Dictionary = world.platforms[i]
		pad.start.x -= shifted[i]
		pad.body.position = pad.start
	shifted.clear()


func _jumped() -> void:
	if game.chasing or "friend" not in game.flags:
		return
	intercept = -1
	airborne = .001
	landing = 0
	var aim: Vector3 = -player.camera.global_basis.z
	aim.y = 0
	var velocity: Vector3 = player.velocity
	velocity.y = 0
	if velocity.length() < 2:
		return
	var best := 3.2
	for i in world.platforms.size():
		var pad: Dictionary = world.platforms[i]
		var center: Vector3 = pad.body.position + Vector3.UP * .175
		var offset: Vector3 = center - player.position
		var discriminant: float = player.velocity.y ** 2 - 40 * offset.y
		if discriminant <= 0 or offset.dot(velocity.normalized()) < 2.5:
			continue
		var flight: float = (player.velocity.y + sqrt(discriminant)) / 20
		if pad.move:
			center.x = pad.start.x + sin((game.time + flight) * 1.6 + center.z) * 1.05
		var predicted: Vector3 = (
			player.position + velocity.lerp(aim.normalized() * velocity.length(), .13) * flight
		)
		predicted.y = center.y
		var error := center.distance_to(predicted)
		if error < best:
			best = error
			intercept = i
			landing_point = predicted
			landing_point.x = clampf(predicted.x, center.x - 1.4, center.x + 1.4)
			landing_point.z = clampf(predicted.z, center.z - 1, center.z + 1)
			shift = flight - .24

	if intercept in warnings and not shifted.has(intercept):
		var pulse: OmniLight3D = warnings[intercept]
		pulse.light_energy = 6
		var fade := create_tween()
		fade.tween_property(pulse, "light_energy", 0., .7)


func gait(walking: bool) -> String:
	if airborne > 0:
		return "Jump" if player.velocity.y > 0 else "Fall"
	if landing > 0:
		return "Land"
	if walking:
		return "Run" if player.velocity.length() > 5.7 else "Walk"
	return "Idle"


func _intercept(delta: float) -> void:
	landing = maxf(0, landing - delta)
	if airborne <= 0:
		return
	airborne += delta
	if player.is_on_floor() and airborne > .12:
		landing = .22
		airborne = 0
		if intercept == 3:
			_move_pad(3)
		intercept = -1
		return
	if intercept < 0 or airborne < .17:
		return
	# Only the second planks of the pier and wind pass move before touchdown.
	if airborne >= shift and intercept in [1, 5]:
		_move_pad(intercept)
	if player.velocity.y < -4.4:
		world.hero.hide()
		return
	world.hero.show()
	world.hero.position = landing_point
	var gaze: Vector3 = player.position
	gaze.y = landing_point.y
	if gaze.distance_to(landing_point) > .1:
		world.hero.look_at(gaze, Vector3.UP, true)


func _move_pad(i: int) -> void:
	var amount: float = SHIFTS[i]
	if i in shifted:
		return
	var pad: Dictionary = world.platforms[i]
	shifted[i] = amount
	pad.start.x += amount
	pad.body.position = pad.start
	game.glitch = .19
	game._sound(game.PICK, 1.6)


func _ground(actor: Node3D) -> void:
	var start := actor.position + Vector3.UP * 1.15
	var ray := PhysicsRayQueryParameters3D.create(start, start - Vector3.UP * 2.4, 1)
	ray.exclude = [player.get_rid()]
	var hit := actor.get_world_3d().direct_space_state.intersect_ray(ray)
	if not hit.is_empty():
		actor.position.y = hit.position.y
		actor.show()
	else:
		actor.hide()


func tick(delta: float, d: float) -> void:
	if game.cinematic:
		sound.stop()
		specter.hide()
		return
	if not game.chasing and "friend" in game.flags:
		actor_shape.shape.height = 1.85
		actor_shape.position.y = .925
		_ground(world.hero)
		_intercept(delta)
	elif not game.chasing:
		actor_shape.shape.height = 1.08
		actor_shape.position.y = .54
	if game.chasing:
		sound.stop()
		specter.hide()
		return
	if haunt > 0:
		haunt -= delta
		if haunt <= 0 or specter.position.distance_to(player.position) < 1.7 and last_scare != 0:
			specter.hide()
			haunt = 0
			sound.stop()
		return
	cooldown -= delta
	if cooldown > 0 or game.voice.playing or not player.is_on_floor():
		return
	# Never blind a jumping player or interrupt a timed hazard.
	if not (
		(d > 51 and d < 73)
		or (d > 83 and d < 95)
		or (d > 118 and d < 127)
		or (d > 168 and d < 181)
		or (d > 188 and d < 206)
		or (d > 325 and d < 337)
	):
		return
	cooldown = randf_range(19, 31)
	var choice := randi_range(0, 4)
	if choice == last_scare:
		choice = (choice + 1) % 5
	last_scare = choice
	var direction: Vector3 = -player.global_basis.z
	var origin: Vector3 = player.position
	sound.position = origin - direction * 3
	sound.pitch_scale = randf_range(.6, .8)
	sound.volume_db = -8
	haunt = 2.8
	match choice:
		0:
			if get_node("/root/SaveState").shake:
				specter.position = (
					player.camera.global_position
					- player.camera.global_basis.z * 1.41
					- Vector3.UP * 1.55
				)
				specter.show()
				haunt = .24
				game.glitch = .42
				game.jitter = .19
				sound.stream = game.HIT
				sound.play()
		1, 2:
			specter.position = origin + direction * (8 if choice == 1 else -3)
			_ground(specter)
			sound.stream = game.CRASH if choice == 1 else game.PICK
			sound.play()
		3:
			sound.stream = preload("res://assets/kenney/walking.ogg")
			sound.play()
		4:
			# False alarm.
			game.glitch = .18
	if specter.visible:
		specter.look_at(Vector3(origin.x, specter.position.y, origin.z), Vector3.UP, true)
