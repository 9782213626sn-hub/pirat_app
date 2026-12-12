@tool
extends EditorScript
# ЧИСТИЛЬЩИК: удаляет из всех TileMapLayer клетки,
# чьи atlas-координаты вышли за пределы сетки TileSet.

func _run() -> void:
	print("чистильщик: старт")
	_walk(get_scene())
	print("чистильщик: готово, теперь сохраните сцену Ctrl+S")

func _walk(node: Node) -> void:
	if node is TileMapLayer:
		var layer := node as TileMapLayer
		if layer.tile_set != null:
			var bad: Array[Vector2i] = []
			for cell in layer.get_used_cells():
				var sid := layer.get_cell_source_id(cell)
				if sid == -1:
					continue
				var src := layer.tile_set.get_source(sid) as TileSetAtlasSource
				if src == null:
					continue
				var coords := layer.get_cell_atlas_coords(cell)
				if coords.x >= src.get_atlas_grid_size().x or coords.y >= src.get_atlas_grid_size().y:
					bad.append(cell)
			for c in bad:
				print("чистильщик: удаляю битую клетку ", c, " на слое ", layer.name)
				layer.erase_cell(c)
	for child in node.get_children():
		_walk(child)
