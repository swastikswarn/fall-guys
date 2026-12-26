extends Node

var _sounds: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next_idx: int = 0
var _bgm_player: AudioStreamPlayer
var _current_bgm: String = ""
var music_muted: bool = false

const SFX_MAP := {
	"jump": "res://assets/sfx/jump.wav",
	"dive": "res://assets/sfx/dive.wav",
	"bonk": "res://assets/sfx/bonk.wav",
	"bounce": "res://assets/sfx/bounce.wav",
	"door_break": "res://assets/sfx/door_break.wav",
	"slime_splash": "res://assets/sfx/slime_splash.wav",
	"ui_click": "res://assets/sfx/ui_click.wav",
	"countdown": "res://assets/sfx/countdown_beep.wav",
	"go": "res://assets/sfx/go_horn.wav",
	"win": "res://assets/sfx/win_fanfare.wav",
}

const BGM_MAP := {
	"lobby": "res://assets/sfx/bgm_lobby.wav",
	"race": "res://assets/sfx/bgm_race.wav",
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in range(10):
		var p := AudioStreamPlayer.new()
		p.volume_db = -4.0
		add_child(p)
		_players.append(p)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -14.0
	_bgm_player.finished.connect(func() -> void:
		if not music_muted and _current_bgm != "":
			_bgm_player.play()
	)
	add_child(_bgm_player)

	for key in SFX_MAP.keys():
		var path: String = SFX_MAP[key]
		if ResourceLoader.exists(path):
			_sounds[key] = load(path)


func play(sfx_name: String, pitch_jitter: float = 0.06, vol_db: float = -4.0) -> void:
	if not _sounds.has(sfx_name):
		return
	var p := _players[_next_idx]
	_next_idx = (_next_idx + 1) % _players.size()
	p.stream = _sounds[sfx_name]
	p.pitch_scale = randf_range(1.0 - pitch_jitter, 1.0 + pitch_jitter)
	p.volume_db = vol_db
	p.play()


func play_bgm(track_name: String) -> void:
	if music_muted or not BGM_MAP.has(track_name):
		return
	if _current_bgm == track_name and _bgm_player.playing:
		return
	var path: String = BGM_MAP[track_name]
	if ResourceLoader.exists(path):
		_current_bgm = track_name
		_bgm_player.stream = load(path)
		_bgm_player.play()


func stop_bgm() -> void:
	_current_bgm = ""
	if _bgm_player:
		_bgm_player.stop()
