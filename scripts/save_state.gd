extends Node

var save_path := "user://reunion.json"
const OPTIONS := "user://options.cfg"
var resume := false
var sensitivity := 1.0
var volume := 0.72
var voice_volume := 1.0
var shake := true


func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(OPTIONS) == OK:
		sensitivity = config.get_value("game", "look", sensitivity)
		volume = config.get_value("game", "volume", volume)
		voice_volume = config.get_value("game", "voice_volume", voice_volume)
		shake = config.get_value("game", "shake", shake)
	AudioServer.set_bus_volume_db(0, linear_to_db(volume))


func settings_changed() -> void:
	var config := ConfigFile.new()
	config.set_value("game", "look", sensitivity)
	config.set_value("game", "volume", volume)
	config.set_value("game", "shake", shake)
	config.set_value("game", "voice_volume", voice_volume)
	config.save(OPTIONS)
	AudioServer.set_bus_volume_db(0, linear_to_db(volume))


func checkpoint(data: Dictionary) -> void:
	var file := FileAccess.open(save_path + ".tmp", FileAccess.WRITE)
	if not file:
		push_warning("Could not save checkpoint.")
		return
	file.store_string(JSON.stringify(data))
	var error := file.get_error()
	file.close()
	if error == OK:
		error = DirAccess.rename_absolute(save_path + ".tmp", save_path)
	if error != OK:
		push_warning("Could not replace checkpoint.")


func read_save() -> Dictionary:
	if FileAccess.file_exists(save_path):
		var data = JSON.parse_string(FileAccess.get_file_as_string(save_path))
		if (
			data is Dictionary
			and data.get("version") == 1
			and data.get("flags") is Dictionary
			and data.get("point") is float
			and data.get("thirst") is float
			and data.get("chase") is bool
		):
			return data
	return {}


func clear() -> void:
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
