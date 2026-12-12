extends Node

const MENU_MUSIC := "res://song/menu_music.wav"
const BATTLE_MUSIC := "res://song/music_in_game.mp3"

var _player: AudioStreamPlayer
var _current := ""

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = AudioStreamPlayer.new()
	_player.bus = "Master"
	_player.volume_db = -6.0
	add_child(_player)
	# страховка: если поток всё же доиграл до конца — запускаем заново
	_player.finished.connect(_on_finished)
	print("музыка: автозагрузка на связи")

func play(track: String) -> void:
	if _current == track and _player.playing:
		return
	if not ResourceLoader.exists(track):
		print("музыка: файл не найден — ", track)
		return
	_current = track
	var stream: AudioStream = load(track)
	_make_looping(stream)
	_player.stream = stream
	_player.play()
	print("музыка: играю ", track, ", зациклено: ", _is_looping(stream))

func stop() -> void:
	_current = ""
	_player.stop()

func set_volume(percent: float) -> void:
	_player.volume_db = linear_to_db(clampf(percent / 100.0, 0.0, 1.0))

func _make_looping(stream: AudioStream) -> void:
	if stream is AudioStreamMP3:
		(stream as AudioStreamMP3).loop = true
	elif stream is AudioStreamWAV:
		var wav := stream as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)

func _is_looping(stream: AudioStream) -> bool:
	if stream is AudioStreamMP3:
		return (stream as AudioStreamMP3).loop
	if stream is AudioStreamWAV:
		return (stream as AudioStreamWAV).loop_mode != AudioStreamWAV.LOOP_DISABLED
	return false

func _on_finished() -> void:
	# сюда попадаем, только если поток не зациклился сам
	if _current != "":
		print("музыка: трек доиграл, запускаю заново — ", _current)
		_player.play()

