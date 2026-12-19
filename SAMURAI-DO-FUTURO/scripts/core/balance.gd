extends RefCounted
## Balanceamento central. Unidades = as do prototipo HTML aprovado
## (mundo 960x540 logico, renderizado a metade: 480x270 nativo).
## Timers em frames de 60fps, identicos aos do HTML.

const W := 960.0
const H := 540.0
const WORLD := 3850.0
const GRAV_RISE := 0.62
const GRAV_FALL := 0.9
const GRAV_ENEMY := 0.78
const MAX_FALL := 17.5

const RUN_MAX_GROUND := 7.6
const RUN_MAX_AIR := 8.0
const JUMP_VY := -14.6
const DJUMP_VY := -13.2
const JUMP_CUT := -6.0
const DASH_SPEED := 15.0
const DASH_FRAMES := 10
const DASH_CD := 36
const PLAYER_HP := 100

# Combo de katana: 1 horizontal -> 2 ascendente (levanta) -> 3 finalizador.
# air = juggle, dash = investida. dur/active/cancel em frames (HTML).
const ATK := {
	"1": {"dur": 16, "active": 4, "active_end": 8, "cancel": 9, "dmg": 2, "kb": 5.0, "vy": -1.0, "hs": 2, "shk": 2.0, "lunge": 4.4, "poses": ["atk1a", "atk1b", "atk1c"], "arc": [-2.3, 0.5], "sfx": "slash"},
	"2": {"dur": 17, "active": 5, "active_end": 9, "cancel": 10, "dmg": 2, "kb": 4.0, "vy": -6.8, "hs": 2, "shk": 2.0, "lunge": 3.8, "poses": ["atk2a", "atk2b", "atk2c"], "arc": [1.0, -1.5], "sfx": "slash2"},
	"3": {"dur": 24, "active": 7, "active_end": 12, "cancel": 15, "dmg": 4, "kb": 11.0, "vy": -7.5, "hs": 5, "shk": 6.0, "lunge": 5.2, "poses": ["atk3a", "atk3b", "atk3c"], "arc": [-1.6, 1.15], "sfx": "slash3"},
	"air": {"dur": 16, "active": 4, "active_end": 9, "cancel": 10, "dmg": 2, "kb": 5.0, "vy": -5.5, "hs": 2, "shk": 2.0, "lunge": 4.6, "poses": ["airAtkA", "airAtkB", "airAtkB"], "arc": [-2.2, 1.0], "sfx": "slash2"},
	"dash": {"dur": 18, "active": 3, "active_end": 10, "cancel": 11, "dmg": 3, "kb": 9.0, "vy": -4.0, "hs": 4, "shk": 4.0, "lunge": 11.0, "poses": ["dashAtk", "dashAtk", "dashAtk"], "arc": [-1.2, 0.7], "sfx": "slash3"},
}
const KICK := {"dur": 22, "active": 7, "active_end": 12, "cancel": 14, "dmg": 3, "kb": 12.5, "vy": -6.0, "hs": 4, "shk": 5.0}
const AIRKICK := {"dur": 18, "active": 5, "active_end": 11, "cancel": 12, "dmg": 3, "kb": 6.0, "vy": 11.0, "hs": 4, "shk": 5.0}

const ENEMY_STATS := {
	"robot": {"hp": 15, "spd": 1.35, "dmg": 16, "w": 38.0, "h": 56.0},
	"android": {"hp": 7, "spd": 3.0, "dmg": 12, "w": 32.0, "h": 50.0},
	"mercenary": {"hp": 7, "spd": 2.1, "dmg": 8, "w": 32.0, "h": 50.0},
}
const GENERATOR_HP := 12
const MUSIC_BPM := 140
