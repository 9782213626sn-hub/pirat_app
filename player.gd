extends CharacterBody2D

const SPEED := 150.0

var active := false   # true = сидим на корабле

var _anim: AnimatedSprite2D
var _spr: Sprite2D
var _bob := 0.0
var _warned := false

@onready var island: TileMapLayer = get_node_or_null("../island")
@onready var pier: TileMapLayer = get_node_or_null("../Pier")
@onready var water: TileMapLayer = get_node_or_null("../water")

func _ready() -> void:
	add_to_group("player")
	_anim = get_node_or_null("AnimatedSprite2D")
	_spr = get_node_or_null("Sprite2D")
	if get_node_or_null("CollisionShape2D") == null:
		var cs := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = Vector2(36, 48)
		cs.shape = shape
		add_child(cs)
		print("player: коллизию создал автоматически")
	else:
		print("player: коллизия на месте")
	print("player: остров ", "найден" if island else "НЕ найден",
		", пирс ", "найден" if pier else "НЕ найден",
		", вода ", "найдена" if water else "НЕ найдена")

# можно ли стоять в этой точке: есть земля (остров) или пирс
func _can_stand(pos: Vector2) -> bool:
	if island and island.get_cell_source_id(island.local_to_map(pos)) != -1:
		return true
	if pier and pier.get_cell_source_id(pier.local_to_map(pos)) != -1:
		return true
	return false

func _physics_process(delta: float) -> void:
	if active:
		velocity = Vector2.ZERO
		return

	var dir: Vector2 = get_node("%Joystick").output
	if Input.is_key_pressed(KEY_A): dir.x -= 1
	if Input.is_key_pressed(KEY_D): dir.x += 1
	if Input.is_key_pressed(KEY_W): dir.y -= 1
	if Input.is_key_pressed(KEY_S): dir.y += 1
	dir = dir.limit_length(1.0)

	velocity = dir * SPEED

	if velocity != Vector2.ZERO:
		var next := global_position + velocity * delta
		if not _can_stand(next):
			var ok_x := _can_stand(global_position + Vector2(velocity.x, 0) * delta)
			var ok_y := _can_stand(global_position + Vector2(0, velocity.y) * delta)
			if ok_x:
				velocity.y = 0.0   # скользим вдоль берега
			elif ok_y:
				velocity.x = 0.0
			else:
				velocity = Vector2.ZERO
			if not _warned:
				_warned = true
				print("player: дальше вода, купаться не буду")

	move_and_slide()
	_update_visuals(dir, delta)

func _update_visuals(dir: Vector2, delta: float) -> void:
	var moving := dir.length() > 0.05

	if moving and absf(dir.x) > 0.1:
		if _anim: _anim.flip_h = dir.x < 0
		elif _spr: _spr.flip_h = dir.x < 0

	if _anim != null and _anim.sprite_frames != null:
		var anim_name := "walk" if moving else "idle"
		if _anim.sprite_frames.has_animation(anim_name) and _anim.animation != anim_name:
			_anim.play(anim_name)
	elif _spr != null:
		if moving:
			_bob += delta * 10.0
			_spr.offset.y = -absf(sin(_bob)) * 4.0
		else:
			_spr.offset.y = 0.0

# посадка: прячу человечка на палубе
func board(ship_pos: Vector2) -> void:
	active = true
	global_position = ship_pos
	visible = false

# высадка: ставлю человечка прямо на пирс (на маркер Dock)
func disembark(_ship_pos: Vector2) -> void:
	var dock := get_node_or_null("../Dock")
	if dock:
		global_position = dock.global_position
	else:
		global_position = _ship_pos + Vector2(0, -64)
	visible = true
	active = false
