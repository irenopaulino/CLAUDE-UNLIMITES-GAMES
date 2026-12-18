extends "res://framework/world.gd"
const Controls = preload("res://framework/controls.gd")
const Audio = preload("res://framework/audio.gd")
const Juice = preload("res://framework/juice.gd")
const Progress = preload("res://framework/progress.gd")
const Platformer = preload("res://examples/platformer.gd")
const Flight = preload("res://examples/flight.gd")
const TITLE = preload("res://source_assets/title.ttf")
const NAMES = ["GOLDEN WOODS","MARSH","FIREFLY VALLEY","SPRING GARDEN","RAIN BRIDGE"]
var controls := Controls.new()
var audio := Audio.new()
var juice := Juice.new()
var progress := Progress.new("pixel_art_framework")
var mechanic: RefCounted
var flying := false
var selected := 0
var menu := true
var paused := false
var camera_x := 0.0
var targets: Array[Vector2] = []
var collected := 0
var started := false

func _ready():
	add_child(controls)
	add_child(audio)
	controls.bind("left",[KEY_A, KEY_LEFT],Rect2(8,221,42,42))
	controls.bind("right",[KEY_D, KEY_RIGHT],Rect2(56,221,42,42))
	controls.bind("up",[KEY_W, KEY_UP],Rect2(104,221,42,42))
	controls.bind("down",[KEY_S, KEY_DOWN],Rect2(152,221,42,42))
	controls.bind("action",[KEY_SPACE],Rect2(416,221,56,42))
	load_biome(0)
	transition = 1.0
	audio.set_music_enabled(progress.get_value("audio","music",true))

func start_mode(mode: bool):
	menu = false
	paused = false
	flying = mode
	mechanic = Flight.new() if flying else Platformer.new()
	load_biome(selected)
	mechanic.reset(biome.terrain)
	camera_x = 0
	targets = [Vector2(160,105 if flying else 195),Vector2(260,110 if flying else 154),Vector2(370,78 if flying else 120)]
	collected = 0
	juice.particles.clear()
	if started:
		play_track()

func play_track():
	var stream: AudioStreamOggVorbis = load(ASSET_ROOT + "music%d.ogg" % (selected+1))
	stream.loop = true
	audio.play_music(stream)

func _physics_process(delta):
	advance_visuals(delta)
	if not menu and not paused:
		var dt := juice.tick(delta)
		if dt > 0:
			mechanic.update(dt, controls)
			camera_x = clampf(mechanic.pos.x-150,0,1600)
			view_origin = Vector2(camera_x,0).round() + juice.shake_offset()
			for i in range(targets.size()-1,-1,-1):
				if mechanic.pos.distance_to(targets[i]) < 17:
					juice.burst(targets[i],24,ui_color("cream"))
					juice.impact()
					audio.sfx("collect")
					targets.remove_at(i)
					collected += 1
	controls.commit_frame()
	queue_redraw()

func _input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		started = true
		match event.keycode:
			KEY_1: start_mode(false)
			KEY_2: start_mode(true)
			KEY_B: change_biome()
			KEY_ESCAPE:
				if not menu: paused = not paused
			KEY_M: toggle_music()
			KEY_F:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed) or (event is InputEventScreenTouch and event.pressed):
		started = true
		var p: Vector2 = event.position
		if menu:
			if Rect2(150,113,180,25).has_point(p): start_mode(false)
			elif Rect2(150,145,180,25).has_point(p): start_mode(true)
			elif Rect2(150,177,180,25).has_point(p): change_biome()
		elif Rect2(376,7,41,19).has_point(p): change_biome()
		elif Rect2(421,7,51,19).has_point(p): toggle_music()
		elif Rect2(337,7,35,19).has_point(p): paused = not paused
		elif paused and Rect2(150,137,180,26).has_point(p):
			paused = false
			menu = true
			view_origin = Vector2.ZERO

func change_biome():
	selected = (selected+1)%5
	if menu:
		load_biome(selected)
	else:
		start_mode(flying)

func toggle_music():
	audio.set_music_enabled(not audio.music_enabled)
	progress.set_value("audio","music",audio.music_enabled)

func _draw():
	if biome.is_empty():
		return
	draw_environment()
	if not menu:
		for p in targets:
			var q := world_to_screen(p)
			pixel(q+Vector2(-2,-3),Vector2(4,6),ui_color("honey"))
			pixel(q+Vector2(-3,-2),Vector2(6,4),ui_color("honey"))
			pixel(q+Vector2(-1,-2),Vector2(2,2),ui_color("cream"))
		for p in juice.particles:
			pixel(world_to_screen(p.pos),Vector2(2,1),p.col)
		if flying:
			var prefix: String = ["eagle","hawk","owl","wasp","crow"][palette_index]
			centered_sprite("enemy_%s_%d"%[prefix,int(visual_clock*11)%6],world_to_screen(mechanic.pos),Vector2.ONE*.65,mechanic.face<0)
		else:
			centered_sprite("frog%d"%(0 if mechanic.grounded else 1),world_to_screen(mechanic.pos),Vector2.ONE,mechanic.face<0)
	draw_weather()
	if menu:
		draw_rect(Rect2(Vector2.ZERO,VIEW),Color("#20273588"))
		panel(Rect2(90,43,300,177))
		var title := "PIXEL ART FRAMEWORK"
		var font_size := 15
		var width := TITLE.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x
		draw_string(TITLE,Vector2(roundf((480-width)/2),72),title,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,CREAM)
		ui_text("BLUE LAKE STYLE",Vector2(240,91),1,Color.TRANSPARENT,1)
		button(Rect2(150,113,180,25),"PLATFORMER 1",true)
		button(Rect2(150,145,180,25),"FLIGHT 2")
		button(Rect2(150,177,180,25),NAMES[selected])
	else:
		panel(Rect2(8,7,155,22))
		ui_text(("FLIGHT" if flying else "PLATFORM")+"  "+str(collected)+"/3",Vector2(14,21))
		button(Rect2(337,7,35,19),"II")
		button(Rect2(376,7,41,19),"BIOME")
		button(Rect2(421,7,51,19),"MUSIC" if audio.music_enabled else "OFF")
		for name in ["left","right","up","down","action"] if flying else ["left","right","action"]:
			button(controls.touch_regions[name],{"left":"<","right":">","up":"W","down":"S","action":"BOOST" if flying else "JUMP"}[name].replace("<","L").replace(">","R"),controls.held(name))
		if paused:
			draw_rect(Rect2(Vector2.ZERO,VIEW),Color("#202735aa"))
			panel(Rect2(125,90,230,91))
			ui_text("PAUSED",Vector2(240,115),2,Color.TRANSPARENT,1)
			button(Rect2(150,137,180,26),"MENU",true)
	draw_transition()
