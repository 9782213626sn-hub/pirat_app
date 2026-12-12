@tool
extends BTAction
class_name BTPatrolPath
## Плаваем по точкам пути из Path2D, по кругу

var _index := 0

func _tick(delta: float) -> Status:
	var path := agent.get_node_or_null("../Path2D") as Path2D
	if path == null or path.curve == null or path.curve.point_count == 0:
		return FAILURE   # пути нет — враг не знает, куда грести

	var goal: Vector2 = path.to_global(path.curve.get_point_position(_index))
	var to_goal: Vector2 = goal - agent.global_position
	if to_goal.length() < 8.0:
		# доплыли до точки — следующая, по кругу
		_index = (_index + 1) % path.curve.point_count
		goal = path.to_global(path.curve.get_point_position(_index))
		to_goal = goal - agent.global_position

	agent.velocity = to_goal.normalized() * agent.SPEED
	agent.move_and_slide()
	agent.rotation = lerp_angle(agent.rotation, agent.velocity.angle() + agent.ROTATION_OFFSET, 3.0 * delta)
	return RUNNING
