extends Control


func _ready() -> void:
	var shade := ColorRect.new()
	shade.color = Color("10170f")
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var box := VBoxContainer.new()
	box.theme = Theme.new()
	box.theme.default_font = preload("res://assets/VT323/VT323-Regular.ttf")
	box.theme.default_font_size = 30
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)
	var title := Label.new()
	title.text = "7AFOZLI9    /    OPTIONS"
	title.modulate = Color("daee96")
	title.add_theme_font_size_override("font_size", 48)
	box.add_child(title)
	var first := slider(box, "Look speed", SaveState.sensitivity, 0.2, 2.5)
	slider(box, "Master volume", SaveState.volume, 0.0, 1.0)
	slider(box, "Darija voices", SaveState.voice_volume, 0.0, 1.0)
	var shake := CheckButton.new()
	shake.text = "Camera shake"
	shake.button_pressed = SaveState.shake
	shake.toggled.connect(func(on): SaveState.shake = on)
	box.add_child(shake)
	var keys := Label.new()
	keys.text = "WASD  Move     Shift  Run     Space  Jump\nMouse / arrows  Look     E / click  Use\nTab  Bag     R  Retry     Esc  Pause"
	keys.modulate = Color("fbd884")
	box.add_child(keys)
	var back := Button.new()
	back.text = "Back"
	back.pressed.connect(leave)
	box.add_child(back)
	first.grab_focus()


func slider(box: VBoxContainer, title: String, initial: float, low: float, high: float) -> HSlider:
	var label := Label.new()
	box.add_child(label)
	var bar := HSlider.new()
	bar.min_value = low
	bar.max_value = high
	bar.step = 0.05
	box.add_child(bar)
	bar.value_changed.connect(
		func(value):
			label.text = "%s     %d%%" % [title, roundi(value * 100)]
			if title == "Darija voices":
				SaveState.voice_volume = value
			elif title == "Master volume":
				SaveState.volume = value
				AudioServer.set_bus_volume_db(0, linear_to_db(value))
			else:
				SaveState.sensitivity = value
	)
	bar.value = initial
	bar.value_changed.emit(initial)
	return bar


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		leave()


func leave() -> void:
	SaveState.settings_changed()
	get_tree().change_scene_to_file("res://scenes/main_menu_ui.tscn")
