extends Control

var output := Vector2.ZERO
var _finger := false

func _ready() -> void:
	print("джойстик: на связи, позиция ", global_position, ", размер ", size)

func _input(event: InputEvent) -> void:
	var pos := Vector2.ZERO
	var down := false
	var up := false
	var move := false

	if event is InputEventScreenTouch:
		pos = event.position
		down = event.pressed
		up = not event.pressed
	elif event is InputEventScreenDrag:
		pos = event.position
		move = true
	elif event is InputEventMouseButton:
		pos = event.position
		down = event.pressed
		up = not event.pressed
	elif event is InputEventMouseMotion:
		pos = event.position
		move = true
	else:
		return

	var center: Vector2 = global_position + size / 2.0

	if down:
		var d := pos.distance_to(center)
		print("джойстик: нажатие в ", pos, ", центр ", center, ", расстояние ", int(d))
		_finger = d <= size.x / 2.0 + 40.0
		if _finger:
			_track(pos)
	elif up:
		if _finger:
			print("джойстик: палец убрал, ручка в центр")
		_finger = false
		output = Vector2.ZERO
		queue_redraw()
	elif move and _finger:
		_track(pos)

func _track(pos: Vector2) -> void:
	var center: Vector2 = global_position + size / 2.0
	var v := pos - center
	if v.length() > size.x / 2.0:
		v = v.normalized() * size.x / 2.0
	var new_output := v / (size.x / 2.0)
	if (new_output - output).length() > 0.15:
		print("джойстик: ручка ", new_output)
	output = new_output
	queue_redraw()

func _draw() -> void:
	var c := size / 2.0
	draw_circle(c, size.x / 2.0, Color(1, 0, 0, 0.5))
	draw_arc(c, size.x / 2.0, 0.0, TAU, 48, Color(1, 0, 0, 1.0), 3.0)
	draw_circle(c + output * (size.x / 2.0 - 30.0), 30.0, Color(1, 0, 0, 1.0))
