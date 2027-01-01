extends RefCounted

const CODE := "openme"
const MARKS := ["SUN", "EYE", "WAVE", "MOON", "STAR", "FISH"]
const INKS := ["ff765d", "63e5ff", "c3ff79", "ffe26d", "e79fff", "ff96d5"]
var game
var field := LineEdit.new()
var notes: Label
var journal := false


func setup(owner) -> void:
	game = owner
	var w = game.world
	# The order on the walls and in the notebook is deliberately unrelated to the solution.
	var sites := [[-4, 56, 1], [4, 67, 5], [-4, 73, 3], [4, 53, 2], [-4, 64, 0], [4, 57, 4]]
	var numbers := [[4, 71, 0], [-4, 59, 3], [4, 75, 4], [-4, 51, 5], [4, 63, 1], [-4, 69, 2]]
	for i in 6:
		_plaque(sites[i], false)
		_plaque(numbers[i], true)
	for side in [-1, 1]:
		w.signpost(w.at(side * 2.8, 50), "MATCH THE SEALS\nIGNORE X MARKS", -side * .35)
	w.signpost(w.at(-2, 66), "X   /   8\nX   /   Q")
	for d in [70, 78]:
		var x := 2.6 if d == 70 else 0.0
		var parent = w.toll if d == 78 else w
		var pos = w.at(x, d + .28, 1.32)
		var panel = w.box(parent.to_local(pos), Vector3(1, .7, .12), "122320", false, false, parent)
		for n in 9:
			w.box(
				Vector3((n % 3 - 1) * .23, (1 - floori(n / 3.0)) * .18, -.08),
				Vector3(.18, .12, .04),
				"e7c977" if n == 8 else "63ad9c",
				false,
				false,
				panel
			)
	var hud = game.hud
	hud.modal.add_child(field)
	field.set_anchors_preset(Control.PRESET_CENTER)
	field.offset_left = -175
	field.offset_right = 175
	field.offset_top = -15
	field.offset_bottom = 43
	field.alignment = HORIZONTAL_ALIGNMENT_CENTER
	field.add_theme_font_override("font", hud.PIXEL)
	field.add_theme_font_size_override("font_size", 42)
	field.placeholder_text = "type code"
	field.max_length = 18
	field.context_menu_enabled = false
	field.shortcut_keys_enabled = false
	field.text_submitted.connect(submit)
	field.hide()
	notes = hud.label(hud.modal, .02, .46, .96, 25, "fff5db")
	notes.hide()


func _plaque(site: Array, number: bool) -> void:
	var x: int = site[0]
	var i: int = site[2]
	var w = game.world
	var pos = w.at(x, site[1], 1.55 if number else 1.18)
	var angle := -signi(x) * PI / 2
	w.box(pos - Vector3.UP * .66, Vector3(.12, 1.4, .12), "58412d")
	w.box(pos, Vector3(1.15, .68, .1), "192535").rotation.y = angle
	var word: String = MARKS[i] + "  " + (str(i + 1) if number else CODE[i].to_upper())
	var label = w.letter(word, pos - Vector3.RIGHT * signi(x) * .065, .0058, angle)
	label.modulate = Color(INKS[i])
	var id := ("index_" if number else "glyph_") + str(i)
	w.target(id, "Copy inscription", pos)
	w.targets[id].marker.modulate = Color.TRANSPARENT


func entry(id: String) -> String:
	var i := int(id.right(1))
	return MARKS[i] + " " + (str(i + 1) if id.begins_with("index_") else CODE[i].to_upper())


func notebook() -> String:
	var words := PackedStringArray()
	for id in game.flags:
		if id.begins_with("glyph_") or id.begins_with("index_"):
			words.append(entry(id))
	var rows := PackedStringArray()
	for i in range(0, words.size(), 4):
		rows.append("     ".join(words.slice(i, i + 4)))
	return "\n".join(rows)


func open(book := false) -> void:
	journal = book
	game._modal("terminal")
	var h = game.hud
	h.overlay(
		(
			"FIELD NOTES"
			if book
			else "MEDINA   /   LOCK II" if game.chasing else "MEDINA   /   LOCK I"
		),
		(
			"Pair seals with positions. Ignore crossed-out graffiti."
			if book
			else "Six letters, no spaces. Same lock, same code."
		),
		"[Esc]  Close" if book else "[Enter]  Submit    [Delete]  Clear    [Esc]  Cancel"
	)
	notes.text = notebook()
	notes.anchor_top = .46 if book else .60
	notes.show()
	if not book:
		field.clear()
		field.show()
		field.grab_focus()


func close() -> void:
	field.release_focus()
	field.hide()
	notes.hide()
	game._resume()


func submit(value: String) -> void:
	if game.mode != "terminal" or journal:
		return
	if value.to_lower() != CODE:
		game.hud.detail.text = "ACCESS DENIED   /   Check the seals and try again."
		field.clear()
		field.grab_focus()
		return
	close()
	if game.chasing:
		game.world.set_solid(game.world.toll, false)
		game.toll_prompt = false
		game.escape_delay = 1.5
		game._sound(game.PICK)
		game.hud.notice("Same password. He never changed it.")
	else:
		game._grant("password")
		game._remark("password", "See? It opens a completely different door.")
