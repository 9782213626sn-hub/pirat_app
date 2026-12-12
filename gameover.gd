extends Control

func _ready() -> void:
	# на экране поражения снова меню-тема
	Music.play(Music.MENU_MUSIC)
	print("game over: экран на связи, тапните в любую точку")

func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://mainmenu.tscn")
