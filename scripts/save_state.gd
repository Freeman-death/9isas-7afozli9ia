extends Node

const SAVE_PATH := "res://scenes/save.tscn"
const TEMP_PATH := "res://scenes/save_temp.tscn"
const BACKUP_PATH := "res://scenes/save_backup.tscn"

const AUTOSAVE_INTERVAL := 1800.0  # 30 minutes

var autosave_timer: Timer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	autosave_timer = Timer.new()
	autosave_timer.wait_time = AUTOSAVE_INTERVAL
	autosave_timer.one_shot = false
	autosave_timer.ignore_time_scale = true

	add_child(autosave_timer)
	autosave_timer.timeout.connect(save_game)
	autosave_timer.start()


func save_game() -> bool:
	var current_scene = get_tree().current_scene

	if current_scene == null:
		return false

	var scene_name = current_scene.scene_file_path.get_file().get_basename()

	# Only save gameplay scenes or a previously loaded save.
	if scene_name not in ["first", "last", "save", "save_backup"]:
		if not current_scene.has_meta("saved_from"):
			return false

	if scene_name in ["first", "last"]:
		current_scene.set_meta("saved_from", scene_name)

	var packed_scene = PackedScene.new()

	# Include dynamically created nodes.
	var added_nodes: Array[Node] = []
	prepare_nodes(current_scene, current_scene, added_nodes)

	var error = packed_scene.pack(current_scene)

	# Restore original ownership.
	for child in added_nodes:
		child.owner = null

	if error != OK:
		push_error("Failed to pack the current scene.")
		return false

	# Write a temporary save before replacing the old one.
	error = ResourceSaver.save(packed_scene, TEMP_PATH)

	if error != OK:
		push_error("Failed to write save file.")
		return false

	var directory = DirAccess.open("res://")

	if directory == null:
		push_error("Could not open save directory.")
		return false

	# Keep the previous save as a backup.
	if FileAccess.file_exists(SAVE_PATH):
		error = directory.rename(SAVE_PATH, BACKUP_PATH)

		if error != OK:
			push_error("Failed to create save backup.")
			return false

	error = directory.rename(TEMP_PATH, SAVE_PATH)

	if error != OK:
		push_error("Failed to replace save file.")
		return false

	print("Game saved successfully!")
	return true


func prepare_nodes(parent: Node, root: Node, added: Array[Node]) -> void:
	for child in parent.get_children():
		if child.owner == null:
			child.owner = root
			added.append(child)

		prepare_nodes(child, root, added)


func save_and_exit() -> void:
	if save_game():
		get_tree().quit()
	else:
		push_error("Could not save. Game will remain open.")


func load_game() -> void:
	for path in [SAVE_PATH, BACKUP_PATH]:
		if not FileAccess.file_exists(path):
			continue

		var saved_scene = ResourceLoader.load(
			path,
			"PackedScene",
			ResourceLoader.CACHE_MODE_IGNORE
		) as PackedScene

		if saved_scene == null:
			continue

		if not saved_scene.can_instantiate():
			continue

		var error = get_tree().change_scene_to_packed(saved_scene)

		if error == OK:
			get_tree().paused = false
			autosave_timer.start()
			print("Game loaded successfully!")
			return

	push_error("No valid save file found.")


func has_save() -> bool:
	return (
		FileAccess.file_exists(SAVE_PATH)
		or FileAccess.file_exists(BACKUP_PATH)
	)
