extends RefCounted
## Save isolado por jogo via framework/progress.gd do PIXEL-ART-FRAMEWORK.

const Progress := preload("res://framework/progress.gd")

var wins := 0
var muted := false
var _progress: RefCounted

func _init() -> void:
	_progress = Progress.new("samurai_do_futuro")

func load_save() -> void:
	wins = int(_progress.get_value("progress", "wins", 0))
	muted = bool(_progress.get_value("settings", "muted", false))

func store() -> void:
	_progress.set_value("progress", "wins", wins)
	_progress.set_value("settings", "muted", muted)
