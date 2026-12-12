extends Area2D

var dir := Vector2.RIGHT
const SPEED := 500.0
const LIFETIME := 4.0

# false — наше ядро, бьёт врагов (слой 2)
# true  — вражеское ядро, бьёт наш корабль и человечка (слой 1)
@export var hits_players := false

func _ready() -> void:
	if get_node_or_null("CollisionShape2D") == null:
		var cs := CollisionShape2D.new()
		var shape := CircleShape2D.new()
		shape.radius = 8.0
		cs.shape = shape
		add_child(cs)
	collision_layer = 0
	collision_mask = 1 if hits_players else 2
	# подключаем сигнал, только если его ещё нет в редакторе
	if not body_entered.is_connected(_on_body_entered):
		body_entered.connect(_on_body_entered)

	# выпрыгиваем из палубы, чтобы не родиться внутри корабля
	global_position += dir * 40.0

	rotation = dir.angle() + PI / 2.0
	get_tree().create_timer(LIFETIME).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	global_position += dir * SPEED * delta

func _on_body_entered(body: Node) -> void:
	print("ядро: попало в ", body.name)
	if body.has_method("take_hit"):
		body.take_hit()
	queue_free()
