extends RefCounted
## Save isolado por jogo (ideia do progress.gd do framework).

const PATH := "user://samurai_do_futuro_save.cfg"
var wins := 0
var muted := false

func load_save() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		wins = int(cfg.get_value("progress", "wins", 0))
		muted = bool(cfg.get_value("settings", "muted", false))

func store() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "wins", wins)
	cfg.set_value("settings", "muted", muted)
	cfg.save(PATH)
