extends Node2D

@export var big := Rect2(0, 0, 74, 75)       # большой взрыв (слева вверху листа)
@export var mid := Rect2(544, 145, 60, 59)   # средний (справа в середине)
@export var small := Rect2(544, 426, 42, 41) # маленький (внизу, у бочек)

var spr: Sprite2D

func _ready() -> void:
	spr = Sprite2D.new()
	spr.texture = preload("res://shipsMiscellaneous_sheet@2.png")
	spr.region_enabled = true
	spr.region_rect = big
	add_child(spr)

	var tw := create_tween()
	tw.tween_callback(_set_frame.bind(big, 0.5))
	tw.tween_property(spr, "scale", Vector2(1.6, 1.6), 0.16)
	tw.tween_callback(_set_frame.bind(mid, 1.0))
	tw.tween_callback(_set_frame.bind(small, 1.4))
	tw.tween_property(spr, "modulate:a", 0.0, 0.25)
	tw.tween_callback(queue_free)

func _set_frame(r: Rect2, s: float) -> void:
	spr.region_rect = r
	spr.scale = Vector2(s, s)
	spr.modulate.a = 1.0
