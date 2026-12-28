extends Node

var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_idx: int = 0
var _cache: Dictionary = {}

func _ready() -> void:
	_bgm_player = AudioStreamPlayer.new()
	add_child(_bgm_player)
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		_sfx_players.append(p)
	play_bgm("res://assets/audio/bgm_fantasy.wav")

func _load_wav(path: String) -> AudioStream:
	if _cache.has(path):
		return _cache[path]
	var s = load(path)
	if s:
		_cache[path] = s
	return s

func play_bgm(path: String) -> void:
	var stream := _load_wav(path)
	if not stream:
		return
	if stream is AudioStreamWAV:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	_bgm_player.stream = stream
	sync_volumes()
	if not _bgm_player.playing:
		_bgm_player.play()

func sync_volumes() -> void:
	var m: float = clampf(GameData.music_volume, 0.001, 1.0)
	_bgm_player.volume_db = linear_to_db(m) if GameData.music_volume > 0.01 else -80.0

func play_sfx(name: String) -> void:
	if GameData.sfx_volume <= 0.01:
		return
	var stream := _load_wav("res://assets/audio/%s.wav" % name)
	if not stream:
		return
	var p := _sfx_players[_sfx_idx]
	_sfx_idx = (_sfx_idx + 1) % _sfx_players.size()
	p.stream = stream
	p.volume_db = linear_to_db(clampf(GameData.sfx_volume, 0.01, 1.0))
	p.play()
