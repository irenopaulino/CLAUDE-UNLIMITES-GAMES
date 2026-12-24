extends Node
## Som do jogo. Tudo sintetizado por arte/som/fonte/som.py e guardado em
## assets/som/ (efeitos .wav, musicas .ogg): nada e gerado com o jogo aberto.
## Efeitos tem vozes limitadas, tom que varia um pouco e volume pela distancia
## da camera. Cada lugar tem a sua musica e o seu ambiente, com troca suave.

const Watch = preload("res://scripts/audio/sound_watch.gd")
const DIR := "res://assets/som/"
const VOICES := 14
const SAME_GAP := 45          # ms: o mesmo som nao se empilha
const SFX_DB := -5.0
const MUSIC_DB := -11.0
const AMBIENT_DB := -13.0
const SILENCE_DB := -60.0
const FADE := 1.2

const EFFECTS := ["passo0", "passo1", "passo2", "jump", "air_jump", "land", "portal", "portal_close",
	"passa_azul", "passa_laranja", "portal_nega", "cast", "magia_bate", "hit", "escudo", "hurt", "morte",
	"some", "volta", "die", "goblin_dor", "goblin_morre", "skeleton_dor", "skeleton_morre", "bat_dor",
	"bat_morre", "spider_dor", "spider_morre", "cultist_dor", "cultist_morre", "hound_dor", "hound_morre",
	"eyelet_dor", "eyelet_morre", "guardian_dor", "guardian_morre", "eye_dor", "eye_morre",
	"skeleton_mira", "cultist_mira", "guardian_mira", "eye_mira", "tiro", "raio", "devolve", "dardo",
	"caixa", "caixa_volta", "placa_baixa", "placa_sobe", "grade_abre", "grade_fecha", "alavanca", "lacre",
	"corrente", "runa_liga", "runa_apaga", "fogo", "lava", "gem", "bau", "segredo", "saida", "gate", "win", "menu",
	"rugido", "laser", "coracao", "porta_bate", "parede", "chefe_cai"]
## Variacao de tom: quanto mais o som se repete, mais ele muda.
const WOBBLE := {"passo0": 0.10, "passo1": 0.10, "passo2": 0.10, "cast": 0.06, "hit": 0.07, "land": 0.07,
	"jump": 0.04, "caixa": 0.06, "tiro": 0.05, "dardo": 0.05, "fogo": 0.05, "lava": 0.07, "escudo": 0.03}
## lugar -> [musica, ambiente]
const PLACES := {"Cela": ["cela", "amb_pedra"], "Corredor": ["corredor", "amb_pedra"],
	"Depósito": ["deposito", "amb_pedra"], "Guardião": ["guardiao", ""], "Posto": ["posto", "amb_pedra"],
	"Fornalha": ["fornalha", "amb_fogo"], "Olho-Polvo": ["olho", ""], "Desvios": ["desvios", "amb_pedra"]}

var enabled := true: set = set_enabled
var music_enabled := true: set = set_music_enabled
var _voices: Array[AudioStreamPlayer] = []
var _sounds: Dictionary = {}
var _last: Dictionary = {}     # som -> quando tocou, em ms
var _cursor := 0
var _step := 0
var _music: AudioStreamPlayer
var _ambient: AudioStreamPlayer
var _playing := {}             # player -> nome da faixa
var _tracks := {}              # nome da faixa -> som
var _fades := {}               # player -> Tween
var _place := ""
var _watch: RefCounted

func _ready() -> void:
	for i in range(VOICES):
		var v := AudioStreamPlayer.new()
		add_child(v)
		_voices.append(v)
	_music = AudioStreamPlayer.new()
	_ambient = AudioStreamPlayer.new()
	for p in [_music, _ambient]:
		p.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	add_child(_music)
	add_child(_ambient)
	for n in EFFECTS:
		_sounds[n] = load(DIR + n + ".wav")
		_ready_to_play(_sounds[n])
	_watch = Watch.new(self)
	get_tree().node_added.connect(_on_node)

# ------------------------------------------------------------ efeitos

## Toca ja. Com `at`, enfraquece longe da camera e cala fora da tela.
func sfx(sound_name: String, at: Vector2 = Vector2.INF, volume_db: float = 0.0) -> void:
	if not enabled or not _sounds.has(sound_name):
		return
	var now := Time.get_ticks_msec()
	if now - int(_last.get(sound_name, -1000)) < SAME_GAP:
		return
	if at != Vector2.INF:
		var g := get_parent()
		var far: float = absf(at.x - g.cam_x) - g.view_w * 0.5
		if far > 60.0:
			return
		volume_db -= clampf(far + 160.0, 0.0, 220.0) * 0.05
	_last[sound_name] = now
	var voice := _free_voice()
	voice.stream = _sounds[sound_name]
	voice.volume_db = SFX_DB + volume_db
	var w: float = WOBBLE.get(sound_name, 0.02)
	voice.pitch_scale = randf_range(1.0 - w, 1.0 + w)
	voice.play()

## Todo botao de menu estala ao ser tocado, sem a interface precisar pedir.
func _on_node(n: Node) -> void:
	if n is Button:
		n.pressed.connect(sfx.bind("menu"))

## No navegador o Godot decodifica o som inteiro na primeira vez que toca.
## Fazemos isso ao abrir, nunca no jogo. So os efeitos: a musica vai em fluxo,
## porque o modo do navegador emenda o laco com um buraco e gasta muita memoria.
func _ready_to_play(stream: AudioStream) -> void:
	if OS.has_feature("web") and not AudioServer.is_stream_registered_as_sample(stream):
		AudioServer.register_stream_as_sample(stream)

func _track(track: String) -> AudioStream:
	if not _tracks.has(track):
		var stream: AudioStreamOggVorbis = load(DIR + track + ".ogg")
		stream.loop = true
		_tracks[track] = stream
	return _tracks[track]

func step() -> void:
	_step = (_step + 1 + randi() % 2) % 3
	sfx("passo%d" % _step)

func _free_voice() -> AudioStreamPlayer:
	for v in _voices:
		if not v.playing:
			return v
	_cursor = (_cursor + 1) % _voices.size()
	return _voices[_cursor]

## Uma vez por quadro de jogo: percebe o que mudou (placa, runa, fogo, passo...).
func watch() -> void:
	if enabled:
		_watch.look(get_parent())

# ------------------------------------------------------------ musica

## Jogo antigo e menu: se nada toca, toca a primeira.
func start_music() -> void:
	if _place == "":
		place("Cela")
	else:
		_refresh()

## Entrou num lugar: troca a musica so se ela mudou.
func place(where: String) -> void:
	_place = where
	_watch.forget()
	_refresh()

func _refresh() -> void:
	var want: Array = PLACES.get(_place, ["", ""]) if enabled else ["", ""]
	_swap(_music, want[0] if music_enabled else "", MUSIC_DB)
	_swap(_ambient, want[1], AMBIENT_DB)

func _swap(p: AudioStreamPlayer, track: String, db: float) -> void:
	if _playing.get(p, "") == track:
		return
	var old: bool = _playing.get(p, "") != ""
	_playing[p] = track
	if _fades.has(p):
		_fades[p].kill()
	var t := create_tween()
	_fades[p] = t
	if old:
		t.tween_property(p, "volume_db", SILENCE_DB, FADE * 0.5)
		t.tween_callback(p.stop)
	if track == "":
		return
	var stream := _track(track)
	t.tween_callback(func() -> void:
		p.stream = stream
		p.volume_db = db - 24.0
		p.play())
	t.tween_property(p, "volume_db", db, FADE)

func set_enabled(on: bool) -> void:
	enabled = on
	if not is_inside_tree():
		return
	if not on:
		for v in _voices:
			v.stop()
	_refresh()

func set_music_enabled(on: bool) -> void:
	music_enabled = on
	if is_inside_tree():
		_refresh()
