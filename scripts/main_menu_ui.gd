extends Control


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	$VBoxContainer/Button.disabled = SaveState.read_save().is_empty()
	$VBoxContainer/Button2.grab_focus()
	for button in $VBoxContainer.get_children():
		button.add_theme_color_override("font_color", Color("dcedae"))
		button.add_theme_color_override("font_focus_color", Color("fcda81"))
		button.add_theme_color_override("font_hover_color", Color("fcda81"))
		button.add_theme_stylebox_override("focus", button.get_theme_stylebox("hover"))


func _on_continue_pressed() -> void:
	SaveState.resume = true
	get_tree().change_scene_to_file("res://scenes/first.tscn")


func _on_new_pressed() -> void:
	SaveState.resume = false
	get_tree().change_scene_to_file("res://scenes/first.tscn")


func _on_settings_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/settings.tscn")


func _on_exit_pressed() -> void:
	get_tree().quit()
