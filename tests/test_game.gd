extends SceneTree

const Board = preload("res://src/board.gd")
const Progress = preload("res://src/progress.gd")
const Main = preload("res://main.tscn")
var total := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, description: String) -> void:
	total += 1
	if not condition:
		failed += 1
		printerr("FAIL: ", description)

func solve(model) -> void:
	# Rotate by the inverse of each authored scramble.
	for index in Board.LEVELS[model.level_id].turns:
		for ignored in range(4 - Board.LEVELS[model.level_id].turns[index]):
			model.rotate_at(index)

func open_game(path: String):
	var game = Main.instantiate()
	game.progress = Progress.new(path)
	root.add_child(game)
	return game

func _run() -> void:
	for original in range(16):
		var mask := original
		for i in range(4):
			mask = Board.rotate_mask(mask)
		check(mask == original, "four rotations restore mask %d" % original)
	var board := Board.new()
	check(board.wet_tiles().size() == 1, "flow requires reciprocal connections")
	check(not board.rotate_at(10) and not board.rotate_at(-1) and not board.rotate_at(25), "source and invalid positions cannot rotate")
	var initial: Array = board.masks.duplicate()
	check(board.rotate_at(11) and board.undo() and board.masks == initial, "undo restores tile")
	check(not board.undo(), "empty history is a no-op")
	for id in Board.LEVELS:
		var level := Board.new(id)
		check(not level.wet_tiles().has(level.goals().values()[0]), id + " starts unsolved")
		solve(level)
		for index in level.goals().values():
			check(level.wet_tiles().has(index), id + " has a route to its goal")
	solve(board)
	board.rotate_at(7)
	check(not board.wet_tiles().has(2) and board.wet_tiles().has(14), "burrow alone is reachable")
	board.undo()
	board.rotate_at(13)
	check(board.wet_tiles().has(2) and not board.wet_tiles().has(14), "reed alone is reachable")
	check(Board.next_level("classic", "reed") == Board.next_level("classic", "burrow"), "classic routes share a board")
	check(Board.next_level("living", "reed") != Board.next_level("living", "burrow"), "living routes diverge")

	var sandbox := "user://wonder-test-%d.cfg" % OS.get_process_id()
	var game = open_game(sandbox)
	await process_frame
	check(game.cells.size() == 25 and game.destination_a.disabled, "main scene loads a real board with destinations gated")
	game.cells[11].pressed.emit()
	check(game.board.moves.size() == 1 and not game.undo_button.disabled, "button rotates tile and enables undo")
	game.undo_button.pressed.emit()
	check(game.board.moves.is_empty(), "undo is wired to UI")
	game.language_button.pressed.emit()
	check(game.region_label.text == "دره را بیدار کن", "Persian UI switches")
	if ResourceLoader.exists("res://assets/fonts/NotoSansArabic-Game.ttf"):
		var font: Font = load("res://assets/fonts/NotoSansArabic-Game.ttf")
		check(font.has_char("گ".unicode_at(0)) and font.has_char("پ".unicode_at(0)), "bundled font provides Persian glyphs")
	for index in [11, 12, 7]:
		for i in range(3):
			game.cells[index].pressed.emit()
	check(not game.destination_a.disabled and game.destination_b.disabled, "UI enables only watered reed bed")
	game.destination_a.pressed.emit()
	check(game.board.level_id == "bridge", "reed choice opens bridge")
	check(game.board.locked(2) and game.board.masks[2] == 10, "bridge has fixed crossing")
	game.free()
	game = open_game(sandbox)
	await process_frame
	check(game.board.level_id == "bridge" and game.progress.state.language == "fa", "resume and language persist across a fresh scene")
	solve(game.board)
	game.call("_refresh")
	game.destination_a.pressed.emit()
	check(game.finished and "bridge" in game.progress.state.completed, "completion is tracked")
	game.back_button.pressed.emit()
	solve(game.board)
	game.call("_refresh")
	game.destination_b.pressed.emit()
	check(game.board.level_id == "tunnel", "replay can take the tunnel branch")
	game.mode_button.pressed.emit()
	solve(game.board)
	game.call("_refresh")
	game.destination_b.pressed.emit()
	check(game.board.level_id == "plain", "classic mode uses the shared follow-on")
	game.free()
	var invalid := ConfigFile.new()
	invalid.set_value("game", "mode", "bad")
	invalid.set_value("game", "route", 123)
	invalid.set_value("game", "completed", ["bridge", "bogus", "bridge"])
	var result := invalid.save(sandbox)
	check(result == OK, "test can write malformed save fixture")
	var restored := Progress.new(sandbox)
	restored.load_game()
	check(restored.state.mode == "living" and restored.state.route == "" and restored.state.completed == ["bridge"], "invalid save fields are sanitized")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(sandbox))
	print("Wonder World: %d/%d checks passed" % [total - failed, total])
	quit(0 if failed == 0 else 1)
