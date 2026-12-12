extends Node
# РЕМОНТНИК: чистит TileSet от тайлов вне сетки и создаёт все
# клетки сетки заново. После первого запуска узел можно удалить.

func _ready() -> void:
	print("ремонтник: старт")
	var fixed_ts := {}
	for layer in get_tree().current_scene.find_children("*", "TileMapLayer", true, false):
		var tml := layer as TileMapLayer
		if tml == null:
			continue
		var ts: TileSet = tml.tile_set
		if ts == null or fixed_ts.has(ts):
			continue
		fixed_ts[ts] = true
		for i in ts.get_source_count():
			var src := ts.get_source(i) as TileSetAtlasSource
			if src == null:
				continue
			var grid := src.get_atlas_grid_size()
			print("ремонтник: атлас ", src.texture.resource_path.get_file(), ", сетка ", grid)
			# 1) сносим все тайлы за границей сетки (братья того самого 42,31)
			for j in range(src.get_tiles_count() - 1, -1, -1):
				var c: Vector2i = src.get_tile_id(j)
				if c.x >= grid.x or c.y >= grid.y:
					src.remove_tile(c)
					print("ремонтник: снёс битый тайл ", c)
			# 2) создаём заново каждую клетку сетки
			for x in range(grid.x):
				for y in range(grid.y):
					var c2 := Vector2i(x, y)
					if not src.has_tile(c2):
						src.create_tile(c2)
			# 3) сохраняем TileSet прямо на диск
			if ts.resource_path != "":
				var err: int = ResourceSaver.save(ts, ts.resource_path)
				print("ремонтник: TileSet сохранён (код ", err, "): ", ts.resource_path)
		# 4) стираем клетки карты, указывающие за сетку
		for cell in tml.get_used_cells():
			var coords: Vector2i = tml.get_cell_atlas_coords(cell)
			var sid: int = tml.get_cell_source_id(cell)
			if sid == -1:
				continue
			var s := ts.get_source(sid) as TileSetAtlasSource
			if s != null:
				var g := s.get_atlas_grid_size()
				if coords.x >= g.x or coords.y >= g.y:
					tml.erase_cell(cell)
					print("ремонтник: стёр битую клетку карты ", cell)
	# 5) сохраняем сцену с вычищенными клетками
	var packed := PackedScene.new()
	if packed.pack(get_tree().current_scene) == OK:
		ResourceSaver.save(packed, get_tree().current_scene.scene_file_path)
		print("ремонтник: сцена сохранена на диск")
	print("ремонтник: готово! Запустите ещё раз и смотрите на ошибки")
