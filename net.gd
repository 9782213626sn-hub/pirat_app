extends Node

const PORT := 8910

func host_game() -> void:
	var peer := ENetMultiplayerPeer.new()
	peer.create_server(PORT, 4)
	multiplayer.multiplayer_peer = peer
	print("хост: жду игроков на порту ", PORT)

func join_game(ip: String) -> void:
	var peer := ENetMultiplayerPeer.new()
	peer.create_client(ip, PORT)
	multiplayer.multiplayer_peer = peer
	print("клиент: подключаюсь к ", ip)
