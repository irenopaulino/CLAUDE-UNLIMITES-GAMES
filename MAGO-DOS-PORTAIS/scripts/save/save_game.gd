extends RefCounted
## Save isolado deste jogo (ideia reaproveitada do progress.gd do framework,
## reimplementada aqui). Abstraido para facilitar port/mobile/console:
## quem chama so usa get_value/set_value, sem conhecer o caminho.

var _config := ConfigFile.new()
var _path := "user://mago_dos_portais.cfg"

func _init() -> void:
	_config.load(_path)

func get_value(section: String, key: String, fallback: Variant = null) -> Variant:
	return _config.get_value(section, key, fallback)

func set_value(section: String, key: String, value: Variant) -> void:
	_config.set_value(section, key, value)
	_config.save(_path)
