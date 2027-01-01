extends AudioStreamPlayer
## One foreground voice. Dialogue advances interrupt the current cue.
## The score keeps its playback position and pitch through every line.

@onready var music: AudioStreamPlayer = $"../Music"
var music_level := -13.0
var reduction := 0.0


func say(cue: String) -> void:
	stop()
	if SaveState.voice_volume <= 0:
		return
	var path := "res://assets/voice/%s.mp3" % cue
	if not ResourceLoader.exists(path):
		return
	stream = load(path)
	volume_db = linear_to_db(SaveState.voice_volume) - 1.0
	play()


func _process(delta: float) -> void:
	var target := 8.0 if playing else 0.0
	# Fast attack for the first consonant, slow release between sentences.
	reduction = move_toward(reduction, target, delta * (110.0 if playing else 16.0))
	music.volume_db = music_level - reduction
