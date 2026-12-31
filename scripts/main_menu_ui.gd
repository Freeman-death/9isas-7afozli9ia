extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_continue_pressed() -> void:
	if SaveState.has_save():
		if FileAccess.file_exists(SaveState.SAVE_PATH):
			get_tree().change_scene_to_file(SaveState.SAVE_PATH)
		elif FileAccess.file_exists(SaveState.BACKUP_PATH):
			get_tree().change_scene_to_file(SaveState.BACKUP_PATH)
	else:
		get_tree().change_scene_to_file("res://scenes/first.tscn")
		
		


func _on_new_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/first.tscn")


func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")

func _on_exit_pressed() -> void:
	get_tree().quit()
