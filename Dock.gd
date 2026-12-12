extends Node2D

@onready var ship: Node2D = $Ship
@onready var player: CharacterBody2D = $player

var cam: Camera2D

const TILE_ON_SCREEN := 128.0   # какого размера клетку хотим видеть на экране
const FOLLOW_SPEED := 0.2       # насколько быстро камера догоняет цель

func _ready() -> void:
	print("док: на связи, тапайте по воде")

	# ищем камеру: сначала по прямому пути, потом любую активную в сцене
	cam = get_node_or_null("../Camera2D")
	if cam == null:
		cam = get_viewport().get_camera_2d()
	if cam == null:
		print("док: камера в сцене не найдена вовсе — добавьте Camera2D в main")
		return

	# настраиваем масштаб и границы камеры по слою воды
	var water := $water as TileMapLayer
	var ts: float = water.tile_set.tile_size.x
	var k := TILE_ON_SCREEN / ts
	cam.zoom = Vector2(k, k)
	var r := water.get_used_rect()
	cam.limit_left = int(r.position.x * ts)
	cam.limit_top = int(r.position.y * ts)
	cam.limit_right = int(r.end.x * ts)
	cam.limit_bottom = int(r.end.y * ts)

	# боевая тема на весь уровень
	Music.play(Music.BATTLE_MUSIC)

func _process(_delta: float) -> void:
	if cam == null:
		return
	# камера смотрит на человечка, а когда он на борту — на корабль
	var target := ship.global_position if player.active else player.global_position
	cam.global_position = cam.global_position.lerp(target, FOLLOW_SPEED)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		var tap_world: Vector2 = get_canvas_transform().affine_inverse() * event.position
		var tap_near_ship := tap_world.distance_to(ship.global_position) < 60.0
		var player_near_ship := player.global_position.distance_to(ship.global_position) < 120.0

		if player.active and tap_near_ship:
			# сойти на берег можно только рядом с пирсом
			if ship.global_position.distance_to($Dock.global_position) < 250.0:
				player.disembark(ship.global_position)
			else:
				print("док: в открытом море не высадишься, подплыви к пирсу")
		elif not player.active and tap_near_ship and player_near_ship:
			player.board(ship.global_position)
