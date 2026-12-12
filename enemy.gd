extends CharacterBody2D

const SPEED := 80.0
const ROTATION_OFFSET := -PI / 2   # нос спрайта смотрит вниз — как у корабля игрока

const SHOOT_RANGE := 500.0        # с какого расстояния открываем огонь
const SHOOT_COOLDOWN := 3.0       # базовая перезарядка

var hp := 3
var can_shoot := true

@export var patrol_offset := Vector2(120, 0)  # длина рейса от точки старта

var _start: Vector2
var _target: Vector2

var Canonball: PackedScene = preload("res://canonball.tscn")
var Explosion: PackedScene = preload("res://explosion.tscn")
var Splash: GDScript = preload("res://splash.gd")
var Wreck: PackedScene = preload("res://wreck.tscn")

func _ready() -> void:
	_start = global_position
	_target = _start + patrol_offset
	collision_layer = 2
	collision_mask = 0

func _shoot(target: Vector2) -> void:
	can_shoot = false
	var ball := Canonball.instantiate() as Area2D
	ball.hits_players = true
	ball.dir = (target - global_position).normalized()
	get_parent().add_child(ball)
	ball.global_position = global_position
	await get_tree().create_timer(SHOOT_COOLDOWN + randf_range(0.0, 2.0)).timeout
	can_shoot = true

func take_hit() -> void:
	hp -= 1
	modulate = Color(2, 1, 1)
	if hp <= 0:
		die()
	else:
		await get_tree().create_timer(0.15).timeout
		modulate = Color.WHITE

func die() -> void:
	set_physics_process(false)
	remove_from_group("ship")
	print("враг: пошёл ко дну")

	var boom := Explosion.instantiate()
	get_parent().add_child(boom)
	boom.global_position = global_position

	var splash: Node2D = Splash.new()
	get_parent().add_child(splash)
	splash.global_position = global_position

	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "rotation", rotation + randf_range(-0.9, 0.9), 2.5)
	tw.tween_property(self, "scale", scale * 0.55, 2.5)
	tw.tween_property(self, "modulate:a", 0.0, 2.5)
	tw.chain().tween_callback(_spawn_wreck)

func _spawn_wreck() -> void:
	var wreck := Wreck.instantiate()
	get_parent().add_child(wreck)
	wreck.global_position = global_position
	wreck.rotation = rotation
	queue_free()
