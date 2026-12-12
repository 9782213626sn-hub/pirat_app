extends Node2D

@onready var cam: Camera2D = $Camera2D

const ZOOM_MIN := 0.4   # максимальная отдалённость
const ZOOM_MAX := 2.5   # максимальное приближение

var touches := {}        # палец -> позиция
var pinch_dist := 0.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
		else:
			touches.erase(event.index)
		if touches.size() == 2:
			pinch_dist = _pinch_dist()
	elif event is InputEventScreenDrag:
		touches[event.index] = event.position
		if touches.size() == 1:
			# один палец — тянем карту
			cam.position -= event.relative / cam.zoom.x
		elif touches.size() == 2 and pinch_dist > 0.0:
			# два пальца — зум щипком
			var d := _pinch_dist()
			var z := clampf(cam.zoom.x * d / pinch_dist, ZOOM_MIN, ZOOM_MAX)
			cam.zoom = Vector2.ONE * z
			pinch_dist = d
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		cam.position -= event.relative / cam.zoom.x   # мышь: зажать и тянуть
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_step(1.2)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_step(1.0 / 1.2)

func _pinch_dist() -> float:
	var pts := touches.values()
	return pts[0].distance_to(pts[1])

func _zoom_step(k: float) -> void:
	var z := clampf(cam.zoom.x * k, ZOOM_MIN, ZOOM_MAX)
	cam.zoom = Vector2.ONE * z
