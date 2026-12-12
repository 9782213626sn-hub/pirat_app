extends Node2D

@export var texture: Texture2D
@export var wreck_region := Rect2(0, 0, 90, 120)  # рамка на серый корабль с черепом

var spr: Sprite2D

func _ready() -> void:
	spr = Sprite2D.new()
	spr.texture = texture
	spr.region_enabled = true
	spr.region_rect = wreck_region
	add_child(spr)
	spr.modulate.a = 0.0

	# обломок «выплывает» из воды и остаётся покачиваться
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(spr, "modulate:a", 0.6, 1.0)
	tw.tween_property(self, "rotation", randf_range(-0.3, 0.3), 1.0)
	tw.chain().tween_property(spr, "scale", spr.scale * 1.05, 0.4)
