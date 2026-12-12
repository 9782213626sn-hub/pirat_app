@tool
extends BTCondition
class_name BTInShootRange
## Успех, если корабль игрока в радиусе обстрела

func _tick(_delta: float) -> Status:
	var ship := agent.get_tree().get_first_node_in_group("ship") as Node2D
	if ship and agent.global_position.distance_to(ship.global_position) <= agent.SHOOT_RANGE:
		return SUCCESS
	return FAILURE
