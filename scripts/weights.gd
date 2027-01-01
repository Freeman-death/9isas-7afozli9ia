extends RefCounted

var game
var held: RigidBody3D
var crates := {}
var scales := []
var readings := []
var lights := []
var angles := [1, 3]


func setup(owner) -> void:
	game = owner
	var w = game.world
	for i in 2:
		var x := -3.0 if i == 0 else 2.6
		var pad: Vector3 = w.at(x, 123)
		scales.append(pad)
		if i:
			w.box(pad, Vector3(1.8, .12, 1.8), "d9be67", true)
		readings.append(w.letter("", w.at(x, 125.9, 2.1), .009))
		var lamp := SpotLight3D.new()
		w.add_child(lamp)
		lamp.position = w.at(x, 120, 3.25)
		# A rotating shutter casts a bar between the two gold studs.
		w.box(Vector3(0, 0, -1), Vector3(.32, .038, .045), "251b22", false, false, lamp)
		w.box(w.at(x, 126.3, 3.25), Vector3(3.1, 2.32, .1), "ebe0c8")
		for side in [-1, 1]:
			var offset: Vector3 = Vector3.RIGHT.rotated(Vector3.BACK, i * PI / 2) * side * 1.08
			w.box(w.at(x, 126.2, 3.25) + offset, Vector3.ONE * .14, "ffb900")
		lamp.rotation.z = angles[i] * PI / 4
		lamp.shadow_enabled = true
		lamp.spot_range = 9
		lamp.spot_angle = 24
		lamp.light_energy = 5
		lights.append(lamp)
	for i in 4:
		var body := RigidBody3D.new()
		body.mass = [2, 1, 3, 1][i]
		body.continuous_cd = true
		body.position = w.at(-3.3 + 2.2 * i, 120.6, .42)
		body.angular_damp = 4
		var hit := CollisionShape3D.new()
		hit.shape = BoxShape3D.new()
		hit.shape.size = Vector3.ONE * .8
		body.add_child(hit)
		w.add_child(body)
		w.model("crate", Vector3.DOWN * .4, .8, 0, body)
		var tag = w.letter("%d kg" % body.mass, body.position + Vector3.UP * .58, .006, 0, body)
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		crates[body] = body.position


func reset() -> void:
	if held:
		release(false)
	for body in crates:
		body.position = crates[body]
		body.rotation = Vector3.ZERO
		body.linear_velocity = Vector3.ZERO
		body.angular_velocity = Vector3.ZERO
		body.visible = not game.chasing
		body.freeze = game.chasing
		body.collision_layer = int(not game.chasing)
	balanced()


func toggle() -> void:
	if held:
		release(false)
		return
	var cam: Camera3D = game.player.camera
	var ray := PhysicsRayQueryParameters3D.create(
		cam.global_position,
		cam.global_position - cam.global_basis.z * 3.7,
		1,
		[game.player.get_rid()]
	)
	var result := cam.get_world_3d().direct_space_state.intersect_ray(ray)
	if result.get("collider") in crates:
		held = result.collider
		held.add_collision_exception_with(game.player)
		held.gravity_scale = 0
		held.angular_velocity = Vector3.ZERO
		held.rotation = Vector3.ZERO


func release(throw_it: bool) -> void:
	held.gravity_scale = 1
	held.remove_collision_exception_with(game.player)
	held.linear_velocity = -game.player.camera.global_basis.z * 10 if throw_it else Vector3.ZERO
	held = null


func tick(delta: float) -> void:
	if game.chasing:
		return
	if held:
		var cam: Camera3D = game.player.camera
		var point := cam.global_position - cam.global_basis.z * 1.85
		point.y = maxf(.55, point.y - .22)
		held.linear_velocity = (point - held.position).limit_length(1) * minf(14, 1 / delta)
		if held.position.distance_to(cam.global_position) > 3.5:
			release(false)
	for body in crates:
		if body != held and (body.position.y < -.4 or body.position.distance_to(crates[body]) > 9):
			body.position = crates[body]
			body.linear_velocity = Vector3.ZERO
			body.angular_velocity = Vector3.ZERO
	if absf(game.player.position.z + 123) < 10:
		balanced()


func rotate_lamp() -> void:
	var pos: Vector3 = game.player.position
	if game.chasing or absf(pos.z + 123) > 6 or "plate" in game.flags:
		return
	var i := 0 if pos.x < -.2 else 1
	angles[i] = (angles[i] + 1) % 4
	lights[i].rotation.z = angles[i] * PI / 4
	game._sound(game.PICK)
	balanced()


func balanced() -> bool:
	var success := true
	for i in 2:
		var mass := 0
		for body in crates:
			var v: Vector3 = body.position - scales[i]
			if (
				body != held
				and absf(v.x) < .94
				and absf(v.z) < .94
				and v.y < 1.45
				and body.linear_velocity.length() < .3
			):
				mass += int(body.mass)
		var ok: bool = mass == 3 + i and angles[i] == 2 * i
		success = success and ok
		readings[i].text = "%d / %d kg   %s" % [mass, 3 + i, "OK" if angles[i] == 2 * i else "G"]
		lights[i].light_color = Color.GREEN if ok else Color.ORANGE
	return success
