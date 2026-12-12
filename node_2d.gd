extends CharacterBody2D

const SPEED := 200.0
const TURN_SPEED := 5.0
const ROTATION_OFFSET := -PI / 2
const MIN_STICK := 0.2      # мёртвая зона джойстика
const SHOOT_COOLDOWN := 1.0

var can_shoot := true
var hp := 3

var Canonball: PackedScene = preload("res://canonball.tscn")
var Explosion: PackedScene = preload("res://explosion.tscn")
var Splash: GDScript = preload("res://splash.gd")
var Wreck: PackedScene = preload("res://wreck.tscn")

@onready var water: TileMapLayer = get_node_or_null("../water")
@onready var island: TileMapLayer = get_node_or_null("../island")
@onready var pier: TileMapLayer = get_node_or_null("../Pier")

func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	add_to_group("ship")   # ядра находят корабль по группе
	print("корабль: готов, руль и пушки на связи")

func _physics_process(delta: float) -> void:
	# кораблём рулим, только когда человечек сидит на нём
	var player := get_node("../player") as CharacterBody2D
	if not player.active:
		velocity = Vector2.ZERO
		return

	var dir: Vector2 = get_node("%Joystick").output
	if Input.is_key_pressed(KEY_A): dir.x -= 1
	if Input.is_key_pressed(KEY_D): dir.x += 1
	if Input.is_key_pressed(KEY_W): dir.y -= 1
	if Input.is_key_pressed(KEY_S): dir.y += 1

	if dir.length() <= MIN_STICK:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	rotation = lerp_angle(rotation, dir.angle() + ROTATION_OFFSET, TURN_SPEED * delta)

	var next := global_position + dir * SPEED * delta

	if _is_water(next):
		velocity = dir * SPEED          # вода есть — плывём
	else:
		var ok_x := _is_water(global_position + Vector2(dir.x, 0) * SPEED * delta)
		var ok_y := _is_water(global_position + Vector2(0, dir.y) * SPEED * delta)
		if ok_x:
			velocity = Vector2(dir.x, 0) * SPEED   # скользим вдоль берега
		elif ok_y:
			velocity = Vector2(0, dir.y) * SPEED
		else:
			velocity = Vector2.ZERO                # носом в берег — стоим

	move_and_slide()

func _is_water(pos: Vector2) -> bool:
	# сверху суша — не плывём, даже если под ней вода
	if island and island.get_cell_source_id(island.local_to_map(pos)) != -1:
		return false
	# пирс тоже не глотаем
	if pier and pier.get_cell_source_id(pier.local_to_map(pos)) != -1:
		return false
	if water == null:
		return true
	return water.get_cell_source_id(water.local_to_map(pos)) != -1

func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventScreenTouch and event.pressed):
		return
	# тап по джойстику — не пушка
	var js := get_node("%Joystick") as Control
	var js_center: Vector2 = js.global_position + js.size / 2.0
	if event.position.distance_to(js_center) <= js.size.x / 2.0 + 40.0:
		return
	# тап по самому кораблю — не пушка (это посадка/высадка у Dock.gd)
	var tap_world: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * event.position
	if tap_world.distance_to(global_position) < 60.0:
		return
	shoot(tap_world)

func shoot(target_pos: Vector2) -> void:
	if not can_shoot:
		return
	can_shoot = false
	var ball := Canonball.instantiate() as Node2D
	get_parent().add_child(ball)
	ball.global_position = global_position
	if "dir" in ball:
		ball.dir = (target_pos - global_position).normalized()
	print("корабль: бах по ", target_pos)
	await get_tree().create_timer(SHOOT_COOLDOWN).timeout
	can_shoot = true

func take_hit() -> void:
	hp -= 1
	modulate = Color(2, 1, 1)   # мигнём красным
	if hp <= 0:
		die()
	else:
		await get_tree().create_timer(0.15).timeout
		modulate = Color.WHITE

func die() -> void:
	can_shoot = false
	set_physics_process(false)
	remove_from_group("ship")
	print("корабль: пошёл ко дну")

	# если человечек был на борту — он тонет вместе с кораблём
	var player := get_node_or_null("../player") as CharacterBody2D
	if player and player.active:
		player.active = false
		player.visible = false

	# взрыв: три кадра с листа
	var boom := Explosion.instantiate()
	get_parent().add_child(boom)
	boom.global_position = global_position

	# всплеск: расходящиеся круги на воде
	var splash: Node2D = Splash.new()
	get_parent().add_child(splash)
	splash.global_position = global_position

	# корпус кренится, скукоживается и растворяется
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(self, "rotation", rotation + randf_range(-0.9, 0.9), 2.5)
	tw.tween_property(self, "scale", scale * 0.55, 2.5)
	tw.tween_property(self, "modulate:a", 0.0, 2.5)
	tw.chain().tween_callback(_spawn_wreck)

	# конец заезда: через 4 секунды — на экран поражения
	await get_tree().create_timer(4.0).timeout
	get_tree().change_scene_to_file("res://game_over.tscn")

func _spawn_wreck() -> void:
	var wreck := Wreck.instantiate()
	get_parent().add_child(wreck)
	wreck.global_position = global_position
	wreck.rotation = rotation
	# узел не освобождаем: queue_free убил бы ожидающий await выше,
	# и переход на экран поражения не состоялся бы
	visible = false
