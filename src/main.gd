extends Control

const Board = preload("res://src/board.gd")
const Progress = preload("res://src/progress.gd")
const Tile = preload("res://src/tile.gd")
const PersianFont = preload("res://assets/fonts/NotoSansArabic-Game.ttf")
const COPY := {
	"tag": ["WONDER WORLD  /  PLAYABLE PROTOTYPE", "دنیای شگفتی‌ها  /  نسخهٔ آزمایشی"],
	"title": ["The sleeping valley", "درهٔ خفته"],
	"fork": ["Wake the valley", "دره را بیدار کن"],
	"plain": ["The quiet grove", "بیشهٔ آرام"],
	"bridge": ["The reed bridge", "پل نیزار"],
	"tunnel": ["The hidden tunnel", "تونل پنهان"],
	"fork_help": ["Tap to turn the paths. Bring water to a destination, then choose it below.", "برای چرخاندن، روی مسیر بزن. آب را به یک مقصد برسان، بعد همان مقصد را انتخاب کن."],
	"next_help": ["Link the spring to the grove. Gold corners mark paths that can't turn.", "چشمه را به بیشه وصل کن. مسیرهای گوشه‌طلایی نمی‌چرخند."],
	"living": ["Living world", "دنیای پویا"],
	"classic": ["Classic world", "دنیای کلاسیک"],
	"living_hint": ["Your choice changes the next puzzle.", "انتخابت معمای بعدی را عوض می‌کند."],
	"classic_hint": ["Both choices lead to the same next puzzle.", "هر دو انتخاب به یک معمای مشترک می‌رسند."],
	"reed": ["Reed bed → bridge", "نیزار ← مسیر پل"],
	"burrow": ["Burrow → tunnel", "لانه ← مسیر تونل"],
	"reed_plain": ["Restore reeds", "احیای نیزار"],
	"burrow_plain": ["Restore burrow", "احیای لانه"],
	"grove": ["Restore the grove", "بیشه را احیا کن"],
	"undo": ["Undo", "برگردان"],
	"reset": ["Reset board", "شروع دوباره"],
	"back": ["Valley", "بازگشت به دره"],
	"ready": ["Water reached its destination!", "آب به مقصد رسید!"],
	"done": ["The grove is alive. Try the other route!", "بیشه زنده شد. مسیر دیگر را هم امتحان کن!"],
	"moves": ["Turns: %d", "چرخش‌ها: %d"],
	"offline": ["OFFLINE  /  NO ACCOUNT  /  NO ADS", "آفلاین  /  بدون حساب و تبلیغ"],
	"tile": ["Tile %d, %d", "خانهٔ %d، %d"],
	"save_error": ["Could not save on this device.", "ذخیره روی این دستگاه انجام نشد."]
}

var progress = Progress.new()
var board = Board.new()
var cells: Array[Button] = []
var destination_a: Button
var destination_b: Button
var undo_button: Button
var reset_button: Button
var back_button: Button
var language_button: Button
var mode_button: Button
var tag_label: Label
var region_label: Label
var help_label: Label
var mode_label: Label
var status_label: Label
var footer_label: Label
var grid: GridContainer
var col: VBoxContainer
var base_font: Font
var localized_font: FontVariation
var finished := false
var save_failed := false

func tr_copy(key: String) -> String:
	return COPY[key][1 if progress.state.language == "fa" else 0]

func style(fill: Color, rim: Color, radius: int = 12) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = rim
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	box.content_margin_left = 10
	box.content_margin_right = 10
	return box

func label(size_px: int, tint: Color) -> Label:
	var node := Label.new()
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.text_direction = Control.TEXT_DIRECTION_AUTO
	node.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	node.add_theme_font_size_override("font_size", size_px)
	node.add_theme_color_override("font_color", tint)
	return node

func button(parent: Control, callback: Callable) -> Button:
	var node := Button.new()
	node.text_direction = Control.TEXT_DIRECTION_AUTO
	node.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	node.custom_minimum_size.y = 50
	node.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	node.add_theme_font_size_override("font_size", 16)
	node.pressed.connect(callback)
	parent.add_child(node)
	return node

func row() -> HBoxContainer:
	var node := HBoxContainer.new()
	node.add_theme_constant_override("separation", 8)
	col.add_child(node)
	return node

func _ready() -> void:
	progress.load_game()
	if progress.state.route != "":
		board = Board.new(Board.next_level(progress.state.mode, progress.state.route))
	base_font = ThemeDB.fallback_font
	localized_font = FontVariation.new()
	localized_font.base_font = PersianFont
	localized_font.fallbacks = [base_font]
	var theme_base := Theme.new()
	theme_base.default_font_size = 18
	theme_base.set_stylebox("normal", "Button", style(Color("#193941"), Color("#305b60")))
	theme_base.set_stylebox("hover", "Button", style(Color("#244b51"), Color("#70b9ae")))
	theme_base.set_stylebox("pressed", "Button", style(Color("#335e59"), Color("#8debcf")))
	theme_base.set_stylebox("disabled", "Button", style(Color("#13282e"), Color("#263e44")))
	theme_base.set_color("font_disabled_color", "Button", Color("#93b0b4"))
	theme_base.set_stylebox("focus", "Button", style(Color.TRANSPARENT, Color("#f4bd73")))
	theme = theme_base
	var scroll := ScrollContainer.new()
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(center)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14)
	center.add_child(margin)
	col = VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	margin.add_child(col)
	tag_label = label(13, Color("#a2d0cb"))
	col.add_child(tag_label)
	var header := row()
	mode_button = button(header, _switch_mode)
	language_button = button(header, _switch_language)
	mode_label = label(14, Color("#acd0cc"))
	col.add_child(mode_label)
	region_label = label(31, Color("#f6e6cb"))
	col.add_child(region_label)
	help_label = label(17, Color("#d0e8e4"))
	help_label.custom_minimum_size.y = 50
	col.add_child(help_label)
	var grid_center := CenterContainer.new()
	col.add_child(grid_center)
	grid = GridContainer.new()
	grid.columns = Board.WIDTH
	grid.layout_direction = Control.LAYOUT_DIRECTION_LTR
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	grid_center.add_child(grid)
	for i in range(Board.WIDTH * Board.WIDTH):
		var tile := Tile.new()
		tile.pressed.connect(_rotate.bind(i))
		grid.add_child(tile)
		cells.append(tile)
	var destinations := row()
	destination_a = button(destinations, _pick_a)
	destination_b = button(destinations, _pick_b)
	status_label = label(16, Color("#f4d49f"))
	col.add_child(status_label)
	var actions := row()
	undo_button = button(actions, _undo)
	reset_button = button(actions, _reset)
	back_button = button(actions, _back)
	footer_label = label(12, Color("#92b6b8"))
	col.add_child(footer_label)
	resized.connect(_fit)
	_fit()
	_refresh()

func _fit() -> void:
	if col == null:
		return
	var width := maxf(235, minf(430, size.x - 40))
	col.custom_minimum_size.x = width
	# Keep the two destination labels from forcing a wider layout on narrow phones.
	for text_node in [tag_label, mode_label, region_label, help_label, status_label, footer_label]:
		text_node.custom_minimum_size.x = 1
	var cell_size := floorf(clampf((width - 20) / Board.WIDTH, 43, 66))
	for tile in cells:
		tile.custom_minimum_size = Vector2(cell_size, cell_size)

func _save() -> void:
	save_failed = progress.save_game() != OK

func _switch_language() -> void:
	progress.state.language = "fa" if progress.state.language == "en" else "en"
	_save()
	_refresh()

func _switch_mode() -> void:
	progress.state.mode = "classic" if progress.state.mode == "living" else "living"
	_back()

func _back() -> void:
	progress.state.route = ""
	_save()
	board = Board.new()
	finished = false
	_refresh()

func _reset() -> void:
	board = Board.new(board.level_id)
	finished = false
	_refresh()

func _rotate(index: int) -> void:
	if not finished and board.rotate_at(index):
		_refresh()

func _undo() -> void:
	if not finished and board.undo():
		_refresh()

func _pick_a() -> void:
	_choose("reed" if board.level_id == "fork" else "grove")

func _pick_b() -> void:
	_choose("burrow")

func _choose(route: String) -> void:
	if finished or not board.goals().has(route) or not board.wet_tiles().has(board.goals()[route]):
		return
	if board.level_id == "fork":
		progress.state.route = route
		board = Board.new(Board.next_level(progress.state.mode, route))
	else:
		finished = true
		if board.level_id not in progress.state.completed:
			progress.state.completed.append(board.level_id)
		# A relaunch returns to the valley after completion.
		progress.state.route = ""
	_save()
	_refresh()

func _refresh() -> void:
	var desired_font: Font = localized_font if progress.state.language == "fa" else base_font
	if theme.default_font != desired_font:
		theme.default_font = desired_font
	# The language toggle must also render “فارسی” in English mode.
	language_button.add_theme_font_override("font", localized_font if progress.state.language == "en" else base_font)
	var fork: bool = board.level_id == "fork"
	var living: bool = progress.state.mode == "living"
	var wet: Dictionary = board.wet_tiles()
	var goals: Dictionary = board.goals()
	tag_label.text = tr_copy("tag")
	region_label.text = tr_copy(board.level_id)
	help_label.text = tr_copy("fork_help" if fork else "next_help")
	mode_button.text = tr_copy(progress.state.mode)
	language_button.text = "English" if progress.state.language == "fa" else "فارسی"
	mode_label.text = tr_copy("living_hint" if living else "classic_hint")
	destination_a.text = tr_copy(("reed" if living else "reed_plain") if fork else "grove")
	destination_b.text = tr_copy("burrow" if living else "burrow_plain")
	destination_b.visible = fork
	var first_goal: String = "reed" if fork else "grove"
	destination_a.disabled = finished or not wet.has(goals[first_goal])
	destination_b.disabled = not fork or not wet.has(goals.get("burrow"))
	undo_button.text = tr_copy("undo")
	undo_button.disabled = finished or board.moves.is_empty()
	reset_button.text = tr_copy("reset")
	back_button.text = tr_copy("back")
	back_button.visible = not fork
	footer_label.text = tr_copy("offline")
	status_label.text = tr_copy("moves") % board.moves.size()
	if save_failed:
		status_label.text += "  ·  " + tr_copy("save_error")
	elif finished:
		status_label.text = tr_copy("done")
	elif not destination_a.disabled or not destination_b.disabled:
		status_label.text += "  ·  " + tr_copy("ready")
	for i in range(cells.size()):
		var tile = cells[i]
		tile.mask = board.masks[i]
		tile.wet = wet.has(i)
		tile.fixed = board.locked(i)
		tile.disabled = tile.fixed or finished
		tile.marker = "source" if i == board.source() else ""
		for key in goals:
			if goals[key] == i:
				tile.marker = key
		tile.tooltip_text = tr_copy("tile") % [i / Board.WIDTH + 1, i % Board.WIDTH + 1]
		if not tile.marker.is_empty():
			tile.tooltip_text += " · " + (tr_copy(tile.marker) if tile.marker != "source" else ("چشمه" if progress.state.language == "fa" else "Spring"))
		tile.accessibility_name = tile.tooltip_text
		tile.queue_redraw()
