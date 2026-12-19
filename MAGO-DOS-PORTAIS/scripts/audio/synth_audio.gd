extends Node
## Audio 100% sintetizado por codigo (nenhum asset de audio antigo).
## Ideia reaproveitada do audio.gd do framework: vozes independentes de SFX
## + um player de musica, reimplementada para este jogo.

var _voices: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _sounds: Dictionary = {}
var _cursor := 0
var enabled := true

func _ready() -> void:
	for i in range(10):
		var v := AudioStreamPlayer.new()
		v.volume_db = -6.0
		add_child(v)
		_voices.append(v)
	_music = AudioStreamPlayer.new()
	_music.volume_db = -17.0
	add_child(_music)
	_sounds["cast"] = _tone(880.0, 320.0, 0.16, 0.5)
	_sounds["portal"] = _tone(240.0, 980.0, 0.28, 0.55)
	_sounds["portal_close"] = _tone(900.0, 220.0, 0.2, 0.4)
	_sounds["gem"] = _tone(1180.0, 1760.0, 0.18, 0.5)
	_sounds["hit"] = _tone(220.0, 70.0, 0.14, 0.65)
	_sounds["hurt"] = _tone(330.0, 110.0, 0.2, 0.6)
	_sounds["jump"] = _tone(300.0, 620.0, 0.14, 0.35)
	# Som seco e direto, sem ecos (sem reverb/delay), como no HTML.
	_sounds["land"] = _tone(160.0, 70.0, 0.12, 0.4)
	_sounds["die"] = _tone(500.0, 60.0, 0.45, 0.6)
	_sounds["win"] = _melody([523.0, 659.0, 784.0, 1046.0], 0.16)
	_sounds["gate"] = _melody([392.0, 523.0, 659.0], 0.2)
	_music.stream = _music_loop()

func start_music() -> void:
	if enabled and not _music.playing:
		_music.play()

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

func _wav(samples: PackedFloat32Array, mix_rate: int = 22050) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = mix_rate
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		bytes.encode_s16(i * 2, int(clampf(samples[i], -0.95, 0.95) * 28000.0))
	stream.data = bytes
	return stream

func _tone(from_hz: float, to_hz: float, duration: float, volume: float) -> AudioStreamWAV:
	var rate := 22050
	var count := int(duration * rate)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var phase := 0.0
	for i in range(count):
		var u := float(i) / float(maxi(count, 1))
		phase += TAU * lerpf(from_hz, to_hz, u) / rate
		var env := sin(PI * pow(u, 0.6)) * pow(1.0 - u, 0.8)
		samples[i] = (sin(phase) * 0.82 + sin(phase * 2.0) * 0.18) * env * volume
	return _wav(samples, rate)

func _melody(notes: Array, step: float) -> AudioStreamWAV:
	var rate := 22050
	var count := int(step * notes.size() * rate)
	var samples := PackedFloat32Array()
	samples.resize(count)
	for n in range(notes.size()):
		var hz := float(notes[n])
		var start := int(n * step * rate)
		var length := int(step * rate)
		for i in range(length):
			var u := float(i) / float(length)
			var t := float(i) / rate
			samples[start + i] += (sin(TAU * hz * t) * 0.7 + sin(TAU * hz * 2.0 * t) * 0.2) * (1.0 - u * 0.6) * 0.45
	return _wav(samples, rate)

func _music_loop() -> AudioStreamWAV:
	# Arpejo menor simples em loop, gerado por codigo.
	var rate := 22050
	var notes := [220.0, 261.6, 329.6, 440.0, 329.6, 261.6, 196.0, 261.6,
		174.6, 220.0, 261.6, 349.2, 261.6, 220.0, 164.8, 220.0]
	var step := 0.34
	var count := int(step * notes.size() * rate)
	var samples := PackedFloat32Array()
	samples.resize(count)
	for n in range(notes.size()):
		var hz := float(notes[n])
		var start := int(n * step * rate)
		var length := int(step * rate * 1.8)
		for i in range(length):
			var idx := (start + i) % count
			var u := float(i) / float(length)
			var t := float(i) / rate
			samples[idx] += (sin(TAU * hz * t) * 0.55 + sin(TAU * hz * 0.5 * t) * 0.35) * pow(1.0 - u, 1.4) * 0.32
	var stream := _wav(samples, rate)
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = count
	return stream
