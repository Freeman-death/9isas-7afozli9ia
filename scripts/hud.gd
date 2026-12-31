extends CanvasLayer

const PIXEL := preload("res://assets/VT323/VT323-Regular.ttf")
const ARABIC := preload("res://assets/fonts/NotoSansArabic.ttf")
const LIME := "ddf996"
const GOLD := "ffd481"
var area: Label
var task: Label
var stats: Label
var hint: Label
var toast: Label
var dot: Label
var subtitle: Label
var speaker: Label
var translation: Label
var panel: ColorRect
var curtain: ColorRect
var alert: ColorRect
var distortion := ShaderMaterial.new()
var modal: ColorRect
var title: Label
var detail: Label
var achievement: Label
var help: Label
var toast_time := 0.0


func rect(color: Color, top := 0.0, bottom := 1.0) -> ColorRect:
	var node := ColorRect.new()
	node.color = color
	node.anchor_top = top
	node.anchor_bottom = bottom
	node.anchor_right = 1
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(node)
	return node


func label(
	parent: Node,
	x: float,
	y: float,
	width: float,
	size: int,
	color: String,
	align := HORIZONTAL_ALIGNMENT_CENTER
) -> Label:
	var node := Label.new()
	parent.add_child(node)
	node.anchor_left = x
	node.anchor_right = x + width
	node.anchor_top = y
	node.horizontal_alignment = align
	node.add_theme_font_override("font", PIXEL)
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", Color(color))
	node.add_theme_color_override("font_outline_color", Color("10111aed"))
	node.add_theme_constant_override("outline_size", 6)
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return node


func _ready() -> void:
	alert = rect(Color.WHITE)
	distortion.shader = preload("res://scripts/interference.gdshader")
	alert.material = distortion
	alert.hide()
	area = label(self, .03, .028, .5, 30, LIME, HORIZONTAL_ALIGNMENT_LEFT)
	task = label(self, .03, .082, .8, 27, "fff5db", HORIZONTAL_ALIGNMENT_LEFT)
	stats = label(self, .6, .028, .37, 27, "a3fcf3", HORIZONTAL_ALIGNMENT_RIGHT)
	dot = label(self, 0, .477, 1, 26, "ffffff")
	dot.text = "+"
	hint = label(self, 0, .606, 1, 30, GOLD)
	toast = label(self, 0, .84, 1, 28, LIME)
	curtain = rect(Color.BLACK)
	panel = rect(Color("10141af2"), .735, 1)
	speaker = label(panel, .055, .045, .9, 29, GOLD, HORIZONTAL_ALIGNMENT_LEFT)
	subtitle = label(panel, 0, .175, 1, 26, "ffffff")
	subtitle.add_theme_font_override("font", ARABIC)
	translation = label(panel, 0, .64, 1, 27, LIME)
	label(panel, .7, .05, .245, 23, "dfdfce", HORIZONTAL_ALIGNMENT_RIGHT).text = "[E]   NEXT   >"
	panel.hide()
	modal = rect(Color("070c10ec"))
	title = label(modal, 0, .14, 1, 68, LIME)
	detail = label(modal, 0, .31, 1, 31, "fff5db")
	achievement = label(modal, 0, .61, 1, 28, GOLD)
	achievement.add_theme_font_override("font", ARABIC)
	help = label(modal, 0, .82, 1, 28, GOLD)
	modal.hide()


func interference(amount: float, danger: float) -> void:
	alert.visible = amount > .01 or danger > .01
	if alert.visible:
		distortion.set_shader_parameter("instability", amount)
		distortion.set_shader_parameter("danger", danger)


func show_line(row: Array) -> void:
	panel.show()
	speaker.text = row[0]
	subtitle.text = row[1]
	translation.text = row[2]
	hint.hide()
	toast.hide()
	dot.hide()


func notice(words: String, seconds := 3.0) -> void:
	toast.text = words
	toast_time = seconds


func overlay(heading: String, body: String, actions: String, award := "") -> void:
	title.text = heading
	detail.text = body
	help.text = actions
	achievement.text = award
	modal.show()


func update(delta: float, playing: bool) -> void:
	curtain.color.a = move_toward(curtain.color.a, 0, delta * 2)
	toast_time -= delta
	dot.visible = playing
	toast.visible = playing and toast_time > 0
	hint.visible = playing
	area.visible = playing
	task.visible = playing
	stats.visible = playing
