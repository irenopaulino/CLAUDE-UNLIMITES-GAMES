extends Node
## Audio 100% sintetizado por codigo, seco, sem eco (regra do Ireno).
## Musica: loop gerado de 32 colcheias a 140bpm (taiko + baixo + shamisen
## + chimbal), identico ao padrao do HTML. stop_music() PARA de verdade:
## pausa/mudo/vitoria/perder foco silenciam na hora. Nada de nota orfa:
## e um AudioStreamPlayer so, sem scheduler empilhando (bug ja mordeu 2x).

const RATE := 22050
var _voices: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _sounds: Dictionary = {}
var _cursor := 0
var enabled := true

func _ready() -> void:
	for i in range(12):
		var v := AudioStreamPlayer.new()
		v.volume_db = -5.0
		add_child(v)
		_voices.append(v)
	_music = AudioStreamPlayer.new()
	_music.volume_db = -13.0
	add_child(_music)
	# nome: [f0, f1, dur, onda, vol, ruido_hz, ruido_vol]
	_def("slash", 900, 300, 0.12, "saw", 0.16, 2600, 0.5)
	_def("slash2", 1150, 420, 0.11, "saw", 0.16, 3300, 0.48)
	_def("slash3", 620, 140, 0.17, "saw", 0.28, 1900, 0.6)
	_def("kick", 300, 90, 0.14, "tri", 0.4, 1500, 0.45)
	_def("thump", 120, 45, 0.17, "sine", 0.8, 420, 0.7)
	_def("hit", 160, 60, 0.12, "square", 0.45, 700, 0.6)
	_def("clank", 1900, 1500, 0.08, "square", 0.2, 5200, 0.3)
	_def("die", 300, 40, 0.36, "saw", 0.5, 400, 0.45)
	_def("hurt", 220, 90, 0.19, "square", 0.55, 600, 0.3)
	_def("shu", 2400, 1800, 0.08, "sine", 0.1, 4200, 0.35)
	_def("jump", 300, 560, 0.12, "sine", 0.22, 0, 0)
	_def("djump", 520, 920, 0.15, "sine", 0.28, 1800, 0.18)
	_def("land", 110, 55, 0.1, "sine", 0.35, 500, 0.3)
	_def("skid", 900, 500, 0.12, "sine", 0.05, 2400, 0.3)
	_def("dash", 500, 900, 0.16, "sine", 0.12, 1100, 0.4)
	_def("gem", 880, 1320, 0.15, "sine", 0.42, 0, 0)
	_def("tech", 660, 1320, 0.2, "tri", 0.45, 0, 0)
	_def("gate", 140, 520, 0.42, "saw", 0.3, 900, 0.3)
	_def("shot", 1200, 300, 0.1, "square", 0.2, 0, 0)
	_def("tele", 980, 980, 0.1, "square", 0.16, 0, 0)
	_def("aim", 1560, 1560, 0.08, "square", 0.12, 0, 0)
	_def("shock", 90, 38, 0.34, "sine", 0.9, 300, 0.7)
	_def("portal", 440, 1320, 0.8, "sine", 0.45, 0, 0)
	_def("getup", 300, 200, 0.1, "sine", 0.1, 900, 0.25)
	_music.stream = _music_loop()

func start_music() -> void:
	if enabled and not _music.playing:
		_music.play()

func stop_music() -> void:
	_music.stop()

func music_playing() -> bool:
	return _music.playing

func sfx(sound_name: String) -> void:
	if not enabled or not _sounds.has(sound_name):
		return
	var voice: AudioStreamPlayer = null
	for v in _voices:
		if not v.playing:
			voice = v
			break
	if voice == null:
		voice = _voices[_cursor]
		_cursor = (_cursor + 1) % _voices.size()
		voice.stop()
	voice.stream = _sounds[sound_name]
	voice.play()

func _def(nm: String, f0: float, f1: float, dur: float, wave: String, vol: float, noise_hz: float, noise_vol: float) -> void:
	var count := int(RATE * dur)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(nm)
	var lp := 0.0
	var alpha := clampf(noise_hz / RATE, 0.02, 0.9) if noise_hz > 0 else 0.0
	for i in range(count):
		var t := float(i) / RATE
		var k := float(i) / count
		var freq := lerpf(f0, f1, k)
		phase += TAU * freq / RATE
		var s := 0.0
		match wave:
			"sine": s = sin(phase)
			"tri": s = 2.0 * absf(2.0 * fposmod(phase / TAU, 1.0) - 1.0) - 1.0
			"saw": s = 2.0 * fposmod(phase / TAU, 1.0) - 1.0
			"square": s = 1.0 if sin(phase) >= 0.0 else -1.0
		var env := pow(1.0 - k, 1.6)
		var attack := minf(1.0, t / 0.003)
		var value := s * vol * env * attack
		if noise_vol > 0.0:
			lp += alpha * (rng.randf_range(-1.0, 1.0) - lp)
			value += lp * noise_vol * env * attack * 2.2
		samples[i] = clampf(value, -1.0, 1.0)
	_sounds[nm] = _wav(samples)

func _music_loop() -> AudioStreamWAV:
	# Mesmo padrao do HTML: 140bpm, raizes A A C G, melodia pentatonica.
	var spb := 60.0 / 140.0 / 2.0
	var total := int(RATE * spb * 32.0)
	var samples := PackedFloat32Array()
	samples.resize(total)
	var roots := [55.0, 55.0, 65.41, 49.0]
	var mel := [440, 0, 523, 0, 659, 0, 523, 440, 0, 440, 0, 784, 659, 0, 523, 0,
		587, 0, 523, 0, 440, 0, 392, 440, 0, 330, 0, 392, 440, 0, 0, 0]
	var bass_pat := [0, -1, 0, 0, -1, 0, 12, -1]
	var rng := RandomNumberGenerator.new()
	rng.seed = 140140
	for step in range(32):
		var start := int(step * spb * RATE)
		var bar := step / 8
		if step % 8 == 0 or step % 8 == 3 or step % 8 == 6:
			_add_tone(samples, start, 150.0, 45.0, 0.22, "sine", 0.85)
		if step % 2 == 1:
			_add_noise(samples, start, 0.04, 0.10, rng)
		var bp: int = bass_pat[step % 8]
		if bp >= 0:
			_add_tone(samples, start, roots[bar] * pow(2.0, bp / 12.0), roots[bar] * pow(2.0, bp / 12.0), 0.16, "saw", 0.20)
		if mel[step] > 0:
			_add_tone(samples, start, float(mel[step]), float(mel[step]) * 0.99, 0.18, "square", 0.07)
			_add_tone(samples, start, float(mel[step]) * 2.0, float(mel[step]) * 1.98, 0.1, "sine", 0.05)
	for i in range(total):
		samples[i] = clampf(samples[i], -0.95, 0.95)
	var stream := _wav(samples)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = total
	return stream

func _add_tone(samples: PackedFloat32Array, start: int, f0: float, f1: float, dur: float, wave: String, vol: float) -> void:
	var count := int(RATE * dur)
	var phase := 0.0
	for i in range(count):
		var idx := start + i
		if idx >= samples.size():
			break
		var k := float(i) / count
		phase += TAU * lerpf(f0, f1, k) / RATE
		var s := sin(phase)
		if wave == "saw":
			s = 2.0 * fposmod(phase / TAU, 1.0) - 1.0
		elif wave == "square":
			s = 1.0 if sin(phase) >= 0.0 else -1.0
		samples[idx] += s * vol * pow(1.0 - k, 1.4) * minf(1.0, float(i) / 66.0)

func _add_noise(samples: PackedFloat32Array, start: int, dur: float, vol: float, rng: RandomNumberGenerator) -> void:
	var count := int(RATE * dur)
	var hp := 0.0
	for i in range(count):
		var idx := start + i
		if idx >= samples.size():
			break
		var white := rng.randf_range(-1.0, 1.0)
		hp = white - hp * 0.7
		samples[idx] += hp * vol * (1.0 - float(i) / count)

func _wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	stream.data = bytes
	return stream
