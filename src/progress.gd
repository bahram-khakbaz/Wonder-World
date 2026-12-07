extends RefCounted

var state := {"mode": "living", "route": "", "completed": [], "language": "en"}
var save_path: String

func _init(path: String = "user://wonder-progress.cfg") -> void:
	save_path = path

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	var mode: Variant = config.get_value("game", "mode", "")
	var route: Variant = config.get_value("game", "route", "")
	var language: Variant = config.get_value("game", "language", "")
	var completed: Variant = config.get_value("game", "completed", [])
	state.mode = mode if mode in ["living", "classic"] else "living"
	state.route = route if route in ["reed", "burrow"] else ""
	state.language = language if language in ["en", "fa"] else "en"
	state.completed = []
	if completed is Array:
		for value in completed:
			if value in ["plain", "bridge", "tunnel"] and value not in state.completed:
				state.completed.append(value)

func save_game() -> Error:
	var config := ConfigFile.new()
	for key in state:
		config.set_value("game", key, state[key])
	return config.save(save_path)
