extends Control

func _ready() -> void:
	# меню-тема: если она уже играет (например, вернулись с Game Over),
	# автозагрузка это поймёт и не начнёт трек заново
	Music.play(Music.MENU_MUSIC)

	$ColorRect/Panel/VBox/Play.pressed.connect(_on_play)
	$ColorRect/Panel/VBox/Quit.pressed.connect(_on_quit)
	$ColorRect/Panel/VBox/Host.pressed.connect(_on_host)
	$ColorRect/Panel/VBox/Join.pressed.connect(_on_join)

func _on_play() -> void:
	get_tree().change_scene_to_file("res://main.tscn")   # ваш путь к игровой сцене

func _on_quit() -> void:
	get_tree().quit()

func _on_host() -> void:
	Net.host_game()
	get_tree().change_scene_to_file("res://main.tscn")

func _on_join() -> void:
	Net.join_game("127.0.0.1")   # пока подключаемся к себе, потом впишем IP телефона
	get_tree().change_scene_to_file("res://main.tscn")
