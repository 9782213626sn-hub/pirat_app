@tool
extends BTAction
class_name BTShootPlayer
## Стреляем по кораблю игрока

func _tick(_delta: float) -> Status:
	if not agent.can_shoot:
		return RUNNING   # перезарядка — ждём, но из ветки не выходим
	var ship := agent.get_tree().get_first_node_in_group("ship") as Node2D
	if ship == null:
		return FAILURE
	agent._shoot(ship.global_position)
	return RUNNING
