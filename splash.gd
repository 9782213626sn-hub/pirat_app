extends Node2D

const DURATION := 1.2
var _t := 0.0

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	if _t >= DURATION:
		queue_free()

func _draw() -> void:
	var k: float = _t / DURATION
	for i in 3:
		var r := 10.0 + k * (30.0 + i * 22.0)
		var a := maxf(0.0, (1.0 - k) * 0.7 - i * 0.15)
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 32, Color(1, 1, 1, a), 3.0)
