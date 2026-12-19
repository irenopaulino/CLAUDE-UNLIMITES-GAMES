extends RefCounted
## A separate save per project; does not read or write FROG progress.
var config := ConfigFile.new()
var path: String

func _init(game_id: String):
	path = "user://%s.cfg" % game_id.validate_filename()
	config.load(path)

func get_value(section: String, key: String, fallback: Variant = null) -> Variant:
	return config.get_value(section,key,fallback)

func set_value(section: String, key: String, value: Variant) -> Error:
	config.set_value(section,key,value)
	return config.save(path)
