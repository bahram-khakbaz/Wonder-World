extends Button

var mask := 0
var wet := false
var fixed := false
var marker := ""
const DIRS := [Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT]
const WATER := Color("#63e8c8")

func _draw() -> void:
	var center := size * 0.5
	var width := minf(size.x, size.y)
	var line := WATER if wet else Color("#829ea3")
	for d in range(4):
		if mask & (1 << d):
			var tip: Vector2 = center + DIRS[d] * (width * 0.43)
			draw_line(center, tip, Color("#092329"), width * 0.25, true)
			draw_line(center, tip, line, width * 0.12, true)
	draw_circle(center, width * 0.065, line)
	if marker == "source":
		draw_circle(center, width * 0.17, Color("#d4fff7"))
		draw_circle(center, width * 0.09, Color("#1e897b"))
	elif marker == "reed" or marker == "burrow" or marker == "grove":
		var accent := Color("#f4bd73") if marker == "burrow" else Color("#a9eb88")
		draw_circle(center, width * 0.19, accent if wet else Color("#29454c"))
		draw_arc(center, width * 0.19, 0, TAU, 30, accent, 2, true)
		if marker == "burrow":
			draw_circle(center, width * 0.075, Color("#1b2f36"))
		else:
			draw_line(center + Vector2(-4, 4), center + Vector2(5, -5), Color("#2b6254") if wet else accent, 2, true)
	elif fixed:
		draw_rect(Rect2(6, 6, 6, 6), Color("#f4bd73"))
