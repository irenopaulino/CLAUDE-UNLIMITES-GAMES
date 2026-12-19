extends Node
var music_enabled := true
var sound_enabled := true
var qa := false
var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sounds := {}
var sfx_cursor := 0
func _ready():
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name)<0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus_name)
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Music"
	music_player.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	music_player.volume_db = -15.0
	add_child(music_player)
	for i in range(12):
		var voice := AudioStreamPlayer.new()
		voice.bus = "SFX"
		voice.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		voice.volume_db = -5.0
		add_child(voice)
		sfx_players.append(voice)
	sounds["jump"] = make_sound(210,570,.16)
	sounds["collect"] = make_sound(520,980,.15)
	sounds["impact"] = make_cue([[75.,36.,0.,.26,.68],[190.,65.,0.,.16,.32]])
func play_music(stream: AudioStream):
	music_player.stop()
	music_player.stream = stream
	if stream != null and music_enabled:
		music_player.play()
func set_music_enabled(enabled: bool):
	music_enabled = enabled
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Music"), not enabled)
	if enabled and music_player.stream != null and not music_player.playing:
		music_player.play()
func set_sound_enabled(enabled: bool):
	sound_enabled = enabled
	AudioServer.set_bus_mute(AudioServer.get_bus_index("SFX"), not enabled)
func make_sound(start: float, end: float, duration: float) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	var count := int(duration*22050)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var phase := 0.0
	for i in range(count):
		var u := float(i)/count
		phase += TAU*lerpf(start,end,u)/22050
		var level := (sin(phase)*.8+sin(phase*2.01)*.14)*sin(PI*pow(u,.55))*pow(1-u,1.2)
		bytes.encode_s16(i*2,int(level*11000))
	stream.data = bytes
	return stream

func make_cue(notes: Array) -> AudioStreamWAV:
	var stream:=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=22050
	var duration:=0.0
	for n in notes: duration=maxf(duration,n[2]+n[3])
	var count:=ceili(duration*22050)
	var pcm:=PackedByteArray()
	pcm.resize(count*2)
	for i in range(count):
		var sample:=0.0
		var time:=float(i)/22050.0
		for n in notes:
			var age:float=time-n[2]
			if age<0 or age>=n[3]: continue
			var u:float=age/n[3]
			var phase:float=TAU*(n[0]*age+(n[1]-n[0])*age*age/(2*n[3]))
			var env:=minf(1,age/.012)*pow(1-u,1.6)
			sample+=(sin(phase)*.78+sin(phase*2)*.16+sin(phase*3)*.06)*env*n[4]
		pcm.encode_s16(i*2,roundi(clampf(sample,-.96,.96)*30000))
	stream.data=pcm
	return stream

func sfx(name: String):
	if not sound_enabled or qa or not sounds.has(name): return
	var voice:AudioStreamPlayer=null
	for candidate in sfx_players:
		if not candidate.playing:
			voice=candidate
			break
	if voice==null:
		voice=sfx_players[sfx_cursor]
		sfx_cursor=(sfx_cursor+1)%sfx_players.size()
		voice.stop()
	voice.stream=sounds[name]
	voice.play()

