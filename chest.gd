extends Area2D

@export var reward := 1
var opened := false

@onready var icon: Sprite2D = $Icon

# координаты кадров: Rect(pos, size) в пикселях листа
@export var closed_rect := Rect2(0, 0, 16, 16)      # подставьте свой
@export var open_rect := Rect2(0, 48, 16, 16)       # нижняя строка, тот же столбец

func _ready() -> void:
	_apply(closed_rect)
	input_pickable = true

func _input_event(_viewport, event, _shape_idx) -> void:
	if opened or not (event is InputEventScreenTouch and event.pressed):
		return
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	# открываем, только если человечек подошёл близко
	if position.distance_to(player.position) <= 60.0:
		open()

func open() -> void:
	opened = true
	_apply(open_rect)
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("add_gold"):
		player.add_gold(reward)

func _apply(r: Rect2) -> void:
	var at := AtlasTexture.new()
	at.atlas = icon.texture
	at.region = r
	icon.texture = at
