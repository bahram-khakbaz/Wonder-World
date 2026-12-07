extends RefCounted
## Pure game rules. Grid masks encode N/E/S/W as 1/2/4/8.
const WIDTH := 5
const DELTAS := [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
const LEVELS := {
	"fork": {
		"masks": [3, 5, 4, 3, 10, 5, 9, 5, 6, 5, 2, 10, 11, 10, 8, 6, 3, 5, 9, 12, 5, 6, 10, 3, 9],
		"turns": {7: 1, 11: 1, 12: 1, 13: 1}, "source": 10, "goals": {"reed": 2, "burrow": 14}},
	"plain": {
		"masks": [5, 3, 10, 5, 3, 6, 9, 5, 6, 12, 2, 10, 10, 10, 8, 3, 5, 9, 6, 5, 5, 3, 6, 9, 10],
		"turns": {11: 1, 12: 1, 13: 1}, "source": 10, "goals": {"grove": 14}},
	"bridge": {
		"masks": [2, 10, 10, 12, 5, 3, 6, 9, 5, 6, 5, 9, 3, 3, 12, 6, 5, 10, 5, 5, 5, 3, 6, 3, 9],
		"turns": {1: 1, 3: 2, 8: 1, 13: 3, 14: 1, 19: 1}, "source": 0, "goals": {"grove": 24}, "fixed": [2]},
	"tunnel": {
		"masks": [6, 3, 5, 9, 6, 5, 6, 9, 3, 5, 5, 3, 6, 10, 9, 3, 5, 5, 6, 9, 2, 10, 9, 3, 5],
		"turns": {21: 1, 22: 2, 17: 1, 12: 3, 13: 1}, "source": 20, "goals": {"grove": 9}, "fixed": [14]}
}
var level_id: String
var masks: Array
var moves: Array[Array] = []

func _init(id: String = "fork") -> void:
	level_id = id if LEVELS.has(id) else "fork"
	masks = LEVELS[level_id].masks.duplicate()
	for index in LEVELS[level_id].turns:
		for ignored in range(LEVELS[level_id].turns[index]):
			masks[index] = rotate_mask(masks[index])

static func rotate_mask(mask: int) -> int:
	return ((mask << 1) & 15) | ((mask >> 3) & 1)

static func next_level(mode: String, route: String) -> String:
	if mode != "living":
		return "plain"
	return "bridge" if route == "reed" else "tunnel"

func source() -> int:
	return LEVELS[level_id].source

func goals() -> Dictionary:
	return LEVELS[level_id].goals

func locked(index: int) -> bool:
	return index == source() or index in goals().values() or index in LEVELS[level_id].get("fixed", [])

func rotate_at(index: int) -> bool:
	if index < 0 or index >= masks.size() or locked(index):
		return false
	moves.append([index, masks[index]])
	masks[index] = rotate_mask(masks[index])
	return true

func undo() -> bool:
	if moves.is_empty():
		return false
	var previous: Array = moves.pop_back()
	masks[previous[0]] = previous[1]
	return true

func wet_tiles() -> Dictionary:
	var start := source()
	var wet := {start: true}
	var queue: Array[int] = [start]
	var cursor := 0
	while cursor < queue.size():
		var index := queue[cursor]
		cursor += 1
		var pos := Vector2i(index % WIDTH, index / WIDTH)
		for direction in range(4):
			var other: Vector2i = pos + DELTAS[direction]
			if other.x < 0 or other.y < 0 or other.x >= WIDTH or other.y >= WIDTH:
				continue
			var target: int = other.y * WIDTH + other.x
			if wet.has(target) or not (masks[index] & (1 << direction)):
				continue
			if not (masks[target] & (1 << ((direction + 2) % 4))):
				continue
			wet[target] = true
			queue.append(target)
	return wet
