extends Node2D
## PIXEL HORDE - pixel-art roguelite survivor. All art and sound are generated in code.

enum S { MENU, PLAY, LEVELUP, DEAD, SHOP, PAUSE, HEROES }
const PX := 3.0
const D = preload("res://data.gd")
const BOSS := 30
var ENEMY := []
var biomes := []
var powers := []
var stats := {"regen": 0.0, "armor": 0.0, "cd": 0.0, "xp": 0.0, "gold": 0.0, "chg": 0.0, "critd": 0.0}
var won := false
var boss_done := false
var tab := 0
var freeze_t := 0.0
var rage_t := 0.0
var fast_t := 0.0
var burn_t := 0.0
var slow_t := 0.0
const WEAPON_INFO = {
	"bolt": {"name": "Magic Bolt", "desc": "Fires at the nearest foe"},
	"orbit": {"name": "Spin Blades", "desc": "Blades circle around you"},
	"aura": {"name": "Fire Aura", "desc": "Burns everything close"},
	"nova": {"name": "Frost Nova", "desc": "Blast that hurts and pushes"},
	"zap": {"name": "Lightning", "desc": "Strikes random foes"},
}
var vs := Vector2(540, 960)
var state := S.MENU
var rng := RandomNumberGenerator.new()
var hud: Control
var cam: Camera2D
var tex := {}
var sounds := {}
var players := []
var pi := 0
var sfx_t := 0.0

var save := {"gold": 0, "best": 0.0, "up_dmg": 0, "up_hp": 0, "up_spd": 0, "level": 0, "sel": 0, "ab": {0: 1, 1: 1, 2: 1}, "pw": [0], "eq": 0,
	"hero": 0, "owned": [0], "day": 0, "streak": 0, "m0": 0, "m1": 0, "m2": 0, "l0": 0, "l1": 0, "l2": 0}

var p_pos := Vector2.ZERO
var p_hp := 100.0
var p_max := 100.0
var p_speed := 120.0
var p_magnet := 60.0
var p_dmg := 1.0
var p_xp := 0.0
var p_need := 5.0
var p_level := 1
var p_inv := 0.0
var face := 1.0
var weapons := {}
var passives := {}
var t := 0.0
var kills := 0
var gold_run := 0
var revived := false
var claimed := false
var enemies := []
var gems := []
var shots := []
var fx := []
var blades := []
var spawn_acc := 0.0
var boss_next := 60.0
var orbit_ang := 0.0
var bolt_cd := 0.0
var aura_cd := 0.0
var nova_cd := 3.0
var next_id := 0
var choices := []
var joy_id := -1
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var buttons := []
var shake := 0.0
var lock_t := 0.0
var combo := 0
var best_combo := 0
var combo_t := 0.0
var chest = null
var charge := 0
var ebul := []
var punch := 0.0
var ui_t := 0.0
var biome := {}
var p_crit := 0.1
var page := 0
var last_state := -1
var tap_id := ""
var tap_t := 0.0
var chest_t := 20.0
const MISSIONS = [["Kill %d monsters", 100], ["Beat %d bosses", 2], ["Open %d chests", 3]]
var flash := 0.0
var area := 0
var area_t := 0.0
var glow_tex: GradientTexture2D
var dark_tex: GradientTexture2D
const AREAS = [
	{"name": "DARK FOREST", "a": Color("22382a"), "b": Color("263f2e"), "d": Color("4f8a4a"), "tint": Color.WHITE},
	{"name": "GRAVEYARD", "a": Color("2a2638"), "b": Color("2f2a40"), "d": Color("8a86a0"), "tint": Color(0.8, 0.9, 1.3)},
	{"name": "LAVA LAND", "a": Color("35201c"), "b": Color("3d241f"), "d": Color("ff7a2a"), "tint": Color(1.4, 0.8, 0.6)},
	{"name": "FROZEN PEAK", "a": Color("9fb8cc"), "b": Color("a9c2d6"), "d": Color("eef8ff"), "tint": Color(0.7, 1.1, 1.5)},
	{"name": "THE VOID", "a": Color("110a1e"), "b": Color("160d26"), "d": Color("c04cff"), "tint": Color(1.3, 0.6, 1.5)},
]
var warn_t := 0.0
var zap_cd := 1.0

var PAL: Dictionary = {
	"h": Color("8a4fd6"), "s": Color("f0c090"), "e": Color("222222"), "b": Color("3b6fd6"),
	"f": Color("6b4a2b"), "d": Color("4a2a6a"), "y": Color("ffe14a"), "w": Color("f2f2f2"),
	"k": Color("111111"), "g": Color("4caf50"), "r": Color("d6403b"), "c": Color("39c5ff"),
}


func _ready() -> void:
	rng.randomize()
	cam = Camera2D.new()
	add_child(cam)
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Control.new()
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	hud.draw.connect(_draw_hud)
	build_textures()
	glow_tex = radial(Color(1, 1, 1, 0.7), Color(1, 1, 1, 0), 0.0, 128)
	dark_tex = radial(Color(0, 0, 0, 0), Color(0, 0, 0, 0.75), 0.45, 256)
	build_sfx()
	load_save()
	save["sel"] = mini(int(save["sel"]), int(save["level"]))
	for i in D.MON.size():
		var m = D.MON[i]
		tex["m%d" % i] = mk(Array(m[1].split("|")))
		ENEMY.append({"hp": float(m[3]), "spd": float(m[4]), "r": 10.0, "dmg": float(m[5]), "xp": 1 + i / 6, "tex": "m%d" % i, "ai": m[6]})
	ENEMY.append({"hp": 350.0, "spd": 34.0, "r": 22.0, "dmg": 20.0, "xp": 50, "tex": "boss", "ai": 0})
	for b in D.BIOMES.split(","):
		biomes.append({"name": b.left(-7), "a": Color(b.right(6)), "b": Color(b.right(6)).lightened(0.05), "d": Color(b.right(6)).lightened(0.45), "weather": biomes.size() / 10})
	for w in D.PW.split(","):
		powers.append(w.split(":"))
	biome = biomes[save["sel"]]
	build_music()


# ---------------------------------------------------------------- assets
func mk(rows: Array) -> ImageTexture:
	var h := rows.size()
	var w: int = rows[0].length()
	var img := Image.create(w + 2, h + 2, false, Image.FORMAT_RGBA8)
	for y in h:
		for x in w:
			var ch: String = rows[y][x]
			if PAL.has(ch):
				var c: Color = PAL[ch]
				img.set_pixel(x + 1, y + 1, c.darkened(0.25) if y > h * 0.65 else c)
	var out: Image = img.duplicate()
	for y in h + 2:
		for x in w + 2:
			if img.get_pixel(x, y).a > 0.0:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + o
				if q.x >= 0 and q.y >= 0 and q.x < w + 2 and q.y < h + 2 and img.get_pixel(q.x, q.y).a > 0.0:
					out.set_pixel(x, y, Color("0b0b12"))
	img = out
	return ImageTexture.create_from_image(img)


func build_textures() -> void:
	tex["player"] = mk(["..hhhh..", ".hhhhhh.", ".ssssss.", ".sesses.", "..ssss..", ".bbbbbb.", ".bbbbbb.", "..f..f.."])
	tex["bat"] = mk(["d.......d", "dd.ddd.dd", "ddddddddd", ".dydddyd.", "..ddddd..", "...ddd..."])
	tex["skel"] = mk(["..wwww..", ".wwwwww.", ".wkwwkw.", ".wwwwww.", "..wkkw..", ".wwwwww.", "..w..w.."])
	tex["brute"] = mk(["..gggggg..", ".gggggggg.", "gggrggrggg", "gggggggggg", "gg.gggg.gg", "gggggggggg", ".gggggggg.", "..gg..gg.."])
	tex["boss"] = mk(["r..........r", "rr........rr", ".rrrrrrrrrr.", ".rrrrrrrrrr.", ".rwwrrrrwwr.", ".rwkrrrrkwr.", ".rrrrrrrrrr.", ".rrddddddrr.", "..rrrrrrrr..", "..rr....rr..", "..rr....rr.."])
	tex["gem"] = mk(["..c..", ".ccc.", "ccwcc", ".ccc.", "..c.."])
	tex["heart"] = mk([".r.r.", "rwrrr", "rrrrr", ".rrr.", "..r.."])
	tex["ghost"] = mk(["..cccc..", ".cccccc.", ".ckcckc.", ".cccccc.", "cccccccc", "cccccccc", "c.cc.cc."])


func radial(a: Color, b: Color, start: float, size: int) -> GradientTexture2D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([start, 1.0])
	g.colors = PackedColorArray([a, b])
	var tx := GradientTexture2D.new()
	tx.gradient = g
	tx.fill = GradientTexture2D.FILL_RADIAL
	tx.fill_from = Vector2(0.5, 0.5)
	tx.fill_to = Vector2(1.0, 0.5)
	tx.width = size
	tx.height = size
	return tx


func glow(p: Vector2, r: float, c: Color) -> void:
	draw_texture_rect(glow_tex, Rect2(p - Vector2(r, r), Vector2(r, r) * 2.0), false, c)


func synth(freq: float, dur: float, vol: float, sweep: float, noise: bool) -> AudioStreamWAV:
	var n := int(22050.0 * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	var ph := 0.0
	for i in n:
		var k := float(i) / n
		ph += (freq + sweep * k) / 22050.0
		var s := sin(ph * TAU) * 0.8 + (0.2 if fmod(ph, 1.0) < 0.5 else -0.2)
		if noise:
			s = rng.randf() * 2.0 - 1.0
		s *= vol * (1.0 - k) * (1.0 - k) * minf(1.0, i / 60.0) * 1.6
		data.encode_s16(i * 2, int(s * 32000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = data
	return w


func build_sfx() -> void:
	sounds["shoot"] = synth(700.0, 0.06, 0.25, -300.0, false)
	sounds["hit"] = synth(300.0, 0.05, 0.3, 0.0, true)
	sounds["gem"] = synth(900.0, 0.07, 0.3, 500.0, false)
	sounds["level"] = synth(500.0, 0.3, 0.35, 700.0, false)
	sounds["hurt"] = synth(160.0, 0.18, 0.5, -80.0, false)
	sounds["die"] = synth(220.0, 0.6, 0.5, -170.0, false)
	for i in 6:
		var p := AudioStreamPlayer.new()
		add_child(p)
		players.append(p)


func add_note(buf: PackedFloat32Array, step_i: int, f: float, dur: float, vol: float, kind: int) -> void:
	var start := int(step_i * 0.125 * 22050.0)
	var n := int(dur * 22050.0)
	var ph := 0.0
	for i in n:
		if start + i >= buf.size():
			return
		var k := float(i) / n
		ph += (f * (1.0 - 0.7 * k) if kind == 3 else f) / 22050.0
		var v := sin(ph * TAU)
		if kind == 1:
			v = absf(fmod(ph, 1.0) - 0.5) * 4.0 - 1.0
		elif kind == 2:
			v = rng.randf() * 2.0 - 1.0
		buf[start + i] += v * vol * (1.0 - k) * minf(1.0, i / 80.0)


func build_music() -> void:
	var buf := PackedFloat32Array()
	buf.resize(int(64 * 0.125 * 22050.0))
	var chords := [[220.0, 261.6, 329.6], [174.6, 220.0, 261.6], [261.6, 329.6, 392.0], [196.0, 246.9, 293.7]]
	var arp := [0, 1, 2, 1, 2, 0, 2, 1]
	for i in 64:
		var c: Array = chords[i / 16]
		if i % 4 == 0:
			add_note(buf, i, 130.0, 0.18, 0.7, 3)
		if i % 8 == 4:
			add_note(buf, i, 0.0, 0.14, 0.22, 2)
		if i % 4 == 2:
			add_note(buf, i, 0.0, 0.04, 0.12, 2)
		if i % 2 == 0:
			add_note(buf, i, c[0] * 0.5, 0.22, 0.3, 1)
		add_note(buf, i, c[arp[i % 8]] * (4.0 if i >= 32 and i % 8 > 3 else 2.0), 0.2, 0.11, 0)
	var data := PackedByteArray()
	data.resize(buf.size() * 2)
	for i in buf.size():
		data.encode_s16(i * 2, int(clampf(buf[i], -1.0, 1.0) * 30000.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = 22050
	w.data = data
	var p := AudioStreamPlayer.new()
	add_child(p)
	p.stream = w
	p.volume_db = -12.0
	p.finished.connect(p.play)
	p.play()


func sfx(n: String) -> void:
	if n == "hit":
		if sfx_t > 0.0:
			return
		sfx_t = 0.05
	var p: AudioStreamPlayer = players[pi]
	pi = (pi + 1) % players.size()
	p.stream = sounds[n]
	p.volume_db = -7.0
	p.pitch_scale = 1.0 + 0.04 * mini(combo, 24) if n == "gem" else rng.randf_range(0.9, 1.1)
	p.play()


# ---------------------------------------------------------------- save
func load_save() -> void:
	var cf := ConfigFile.new()
	if cf.load("user://save.cfg") == OK:
		for k in save.keys():
			save[k] = cf.get_value("s", k, save[k])


func write_save() -> void:
	var cf := ConfigFile.new()
	for k in save.keys():
		cf.set_value("s", k, save[k])
	cf.save("user://save.cfg")


# ---------------------------------------------------------------- run control
func start_run() -> void:
	state = S.PLAY
	p_pos = Vector2.ZERO
	p_max = 100.0
	p_hp = p_max
	p_speed = 125.0
	p_dmg = 1.0
	p_magnet = 60.0
	p_xp = 0.0
	p_need = 5.0
	p_level = 1
	p_inv = 1.0
	t = 0.0
	kills = 0
	revived = false
	claimed = false
	enemies.clear()
	gems.clear()
	shots.clear()
	fx.clear()
	blades.clear()
	weapons = {"bolt": 1}
	stats = {"regen": 0.0, "armor": 0.0, "cd": 0.0, "xp": 0.0, "gold": 0.0, "chg": 0.0, "critd": 0.0}
	won = false
	boss_done = false
	freeze_t = 0.0
	rage_t = 0.0
	fast_t = 0.0
	burn_t = 0.0
	slow_t = 0.0
	combo = 0
	best_combo = 0
	combo_t = 0.0
	chest = null
	chest_t = 20.0
	charge = 0
	ebul.clear()
	p_crit = 0.1
	biome = biomes[save["sel"]]
	passives = {}
	spawn_acc = 0.0
	boss_next = 60.0
	bolt_cd = 0.3
	aura_cd = 0.0
	nova_cd = 3.0
	joy_id = -1
	zap_cd = 1.0
	warn_t = 0.0
	flash = 0.0
	area = 0
	area_t = 2.5
	boss_next = 60.0
	joy_vec = Vector2.ZERO


func die() -> void:
	state = S.DEAD
	lock_t = 0.6
	gold_run = int((kills * 0.5 + t * 0.4 + best_combo * 0.5) * (1.0 + stats["gold"] / 100.0))
	if t > float(save["best"]):
		save["best"] = t
	write_save()
	sfx("die")
	shake = 12.0


func claim(mult: int) -> void:
	if claimed:
		return
	claimed = true
	save["gold"] += gold_run * mult
	write_save()


func revive() -> void:
	revived = true
	p_hp = p_max * 0.6
	p_inv = 2.5
	var keep := []
	for e in enemies:
		if e.p.distance_to(p_pos) > 220.0:
			keep.append(e)
	enemies = keep
	ebul.clear()
	state = S.PLAY


func _cb_revive(ok: bool) -> void:
	if ok:
		revive()


func _cb_x2(ok: bool) -> void:
	if ok:
		claim(2)


func _cb_free(ok: bool) -> void:
	if ok:
		save["gold"] += 100
		write_save()


func make_choices() -> void:
	var pool := []
	for k in WEAPON_INFO.keys():
		var lv: int = weapons.get(k, 0)
		if lv < 12:
			pool.append({"id": "w:" + k, "title": "%s  Lv%d" % [WEAPON_INFO[k]["name"], lv + 1], "desc": WEAPON_INFO[k]["desc"]})
	for i in save["ab"].keys():
		var lv: int = passives.get(i, 0)
		if lv < 5:
			pool.append({"id": "a:%d" % i, "title": "%s  Lv%d" % [D.AB[i][0], lv + 1], "desc": ab_text(i)})
	pool.shuffle()
	choices = pool.slice(0, 3)


func ab_text(i: int) -> String:
	var row = D.AB[i]
	var out := []
	var names := {"dmg": "damage", "hp": "HP", "spd": "speed", "mag": "magnet", "crit": "strong hit", "regen": "heal/sec", "armor": "armor", "cd": "faster attack", "xp": "XP", "gold": "gold", "chg": "power charge", "critd": "strong damage"}
	var power: float = 1.0 + 0.25 * (int(save["ab"].get(i, 1)) - 1)
	for j in range(1, row.size(), 2):
		out.append("%+d %s" % [roundi(row[j + 1] * power), names[row[j]]])
	return ", ".join(out)


func level_up() -> void:
	p_xp -= p_need
	p_level += 1
	p_need = 4.0 + p_level * 2.8
	make_choices()
	if choices.is_empty():
		p_hp = minf(p_max, p_hp + 20.0)
		return
	state = S.LEVELUP
	lock_t = 0.45
	joy_id = -1
	joy_vec = Vector2.ZERO
	sfx("level")
	punch = 0.1


func apply_choice(i: int) -> void:
	if i >= choices.size():
		return
	var parts: PackedStringArray = String(choices[i]["id"]).split(":")
	if parts[0] == "w":
		weapons[parts[1]] = int(weapons.get(parts[1], 0)) + 1
	else:
		var a := int(parts[1])
		passives[a] = int(passives.get(a, 0)) + 1
		var row = D.AB[a]
		var power: float = 1.0 + 0.25 * (int(save["ab"][a]) - 1)
		for j in range(1, row.size(), 2):
			var v: float = row[j + 1] * power
			match row[j]:
				"dmg": p_dmg += v / 100.0
				"hp":
					p_max = maxf(20.0, p_max + v)
					p_hp = clampf(p_hp + v, 1.0, p_max)
				"spd": p_speed *= 1.0 + v / 100.0
				"mag": p_magnet += v
				"crit": p_crit += v / 100.0
				_: stats[row[j]] += v
	state = S.PLAY
	p_inv = maxf(p_inv, 0.5)


# ---------------------------------------------------------------- simulation
func _process(delta: float) -> void:
	vs = get_viewport_rect().size
	sfx_t = maxf(0.0, sfx_t - delta)
	lock_t = maxf(0.0, lock_t - delta)
	if state == S.PLAY:
		step(delta)
	cam.position = p_pos
	punch = maxf(0.0, punch - delta * 0.4)
	cam.zoom = Vector2.ONE * (1.0 + punch)
	ui_t += delta
	tap_t = maxf(0.0, tap_t - delta)
	if state != last_state:
		last_state = state
		ui_t = 0.0
	cam.offset = Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake))
	shake = maxf(0.0, shake - delta * 30.0)
	queue_redraw()
	hud.queue_redraw()


func pick_type() -> int:
	var lv: int = save["sel"]
	var w: int = lv / 10
	var top: int = 1 + mini(2, (lv % 10) / 3 + int(t / 35.0))
	if w > 0 and rng.randf() < 0.15:
		return rng.randi() % (w * 3)
	return w * 3 + rng.randi() % mini(top, 3)


func spawn_enemy(typ: int) -> void:
	var a := rng.randf() * TAU
	var hp: float = ENEMY[typ]["hp"] * (1.0 + t / 150.0) * (1.0 + (int(save["sel"]) % 10) * 0.08 + int(save["sel"]) / 10 * 0.12)
	if typ == BOSS:
		hp = 350.0 + save["sel"] * 45.0
	enemies.append({"id": next_id, "p": p_pos + Vector2.from_angle(a) * maxf(vs.x, vs.y) * 0.62, "hp": hp, "max": hp, "t": typ, "born": t,
		"cd": 2.0, "f": 0.0, "kb": Vector2.ZERO, "oh": 0.0, "sv": rng.randf_range(0.9, 1.1), "col": Color.WHITE, "sz": 1.3 if typ == BOSS else 1.0, "tr": 0})
	next_id += 1


func use_power() -> void:
	var w: PackedStringArray = powers[save["eq"]]
	var fxs := w[1]
	var n := float(w[2])
	charge = 0
	punch = 0.1
	shake = 12.0
	sfx("die")
	if "F" in fxs: freeze_t = n
	if "R" in fxs: rage_t = n
	if "V" in fxs: fast_t = n
	if "N" in fxs: burn_t = n
	if "W" in fxs: slow_t = n
	if "S" in fxs: p_inv = n
	if "H" in fxs: p_hp = minf(p_max, p_hp + n * 12.0)
	if "C" in fxs: ebul.clear()
	if "X" in fxs:
		save["gold"] += int(n) * 10
		write_save()
	if "M" in fxs:
		for g in gems:
			g.p = p_pos
	for e in enemies:
		var away: Vector2 = (e.p - p_pos).normalized()
		if "B" in fxs: hurt(e, n * 20.0 * p_dmg, away, 100.0)
		if "Z" in fxs:
			hurt(e, n * 15.0 * p_dmg, away, 0.0)
			fx.append({"k": "zap", "p": e.p, "life": 0.2, "max": 0.2, "c": Color("fff38a")})
		if "P" in fxs: e.kb = away * (200.0 + n * 50.0)
		if "G" in fxs: e.kb = -away * 250.0
		if "E" in fxs and e.t != BOSS and e.hp < e.max * (0.3 + n * 0.1): e.hp = 0.0
	fx.append({"k": "ring", "p": p_pos, "r": 320.0, "life": 0.5, "max": 0.5, "c": Color("ffe14a")})


func nearest_enemy():
	var best = null
	var bd := 1e12
	for e in enemies:
		var d: float = e.p.distance_squared_to(p_pos)
		if d < bd:
			bd = d
			best = e
	return best


func hurt(e, d: float, dir: Vector2, kb: float) -> void:
	var crit := rng.randf() < p_crit
	if crit:
		d *= 2.0 + stats["critd"] / 100.0
	if rage_t > 0.0:
		d *= 2.0
	e.hp -= d
	if fx.size() < 250:
		fx.append({"k": "num", "p": e.p + Vector2(rng.randf_range(-8, 8), -12), "s": str(int(d)), "life": 0.5, "max": 0.5,
			"c": Color("ffe14a") if crit else Color.WHITE})
	e.f = 0.08
	if e.t == BOSS:
		kb *= 0.2
	e.kb += dir * kb
	sfx("hit")


func hit_player(d: float) -> void:
	p_hp -= d * maxf(0.3, 1.0 - stats["armor"] / 100.0)
	p_inv = 0.45
	shake = 7.0
	flash = 0.25
	sfx("hurt")
	Input.vibrate_handheld(40)


func burst(pos: Vector2, col: Color, n: int) -> void:
	if fx.size() > 300:
		return
	for i in n:
		fx.append({"k": "dot", "p": pos, "v": Vector2.from_angle(rng.randf() * TAU) * rng.randf_range(30.0, 110.0),
			"life": 0.4, "max": 0.4, "c": col})


func kill_enemy(i: int) -> void:
	var e = enemies[i]
	gems.append({"p": e.p, "v": ENEMY[e.t]["xp"]})
	kills += 1
	charge = mini(charge + 1, 40)
	if rng.randf() < stats["chg"] / 100.0:
		charge = mini(charge + 1, 40)
	fx.append({"k": "pop", "p": e.p, "tex": ENEMY[e.t]["tex"], "life": 0.22, "max": 0.22, "c": Color.WHITE})
	combo += 1
	combo_t = 2.0
	best_combo = maxi(best_combo, combo)
	mission(0)
	if e.t == BOSS:
		mission(1)
	burst(e.p, Color.WHITE, 8)
	var ai: int = ENEMY[e.t]["ai"]
	if e.t == BOSS:
		won = true
	elif rng.randf() < 0.012:
		gems.append({"p": e.p + Vector2(14, 0), "v": 0, "h": true})
	enemies.remove_at(i)
	if ai == 4 and e.sz == 1.0:
		for k in 2:
			spawn_enemy(e.t)
			enemies.back().p = e.p + Vector2(k * 24 - 12, 0)
			enemies.back().sz = 0.7
			enemies.back().hp = e.max * 0.3
	elif ai == 5:
		for k in 6:
			ebul.append({"p": e.p, "v": Vector2.from_angle(TAU * k / 6.0) * 80.0, "life": 1.5})


func mission_goal(i: int) -> int:
	return MISSIONS[i][1] * (int(save["l%d" % i]) + 1)


func mission(i: int) -> void:
	var k := "m%d" % i
	save[k] += 1
	if save[k] >= mission_goal(i):
		save["gold"] += 100 * (int(save["l%d" % i]) + 1)
		save[k] = 0
		save["l%d" % i] += 1
		write_save()
		fx.append({"k": "num", "p": p_pos + Vector2(-60, -60), "s": "MISSION DONE!", "life": 1.5, "max": 1.5, "c": Color("6bff8a")})
		sfx("level")


func today() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)


func daily() -> void:
	if today() <= int(save["day"]):
		return
	save["streak"] = int(save["streak"]) + 1 if today() == int(save["day"]) + 1 else 1
	save["day"] = today()
	save["gold"] += 50 * mini(save["streak"], 7)
	write_save()
	sfx("level")


func open_chest() -> void:
	chest = null
	chest_t = 30.0
	mission(2)
	save["gold"] += 20
	write_save()
	var roll := rng.randi() % 3
	var msg := "FREE LEVEL!"
	if roll == 0:
		p_xp += p_need
	elif roll == 1:
		p_hp = p_max
		msg = "FULL HEALTH!"
	else:
		msg = "BOOM!"
		shake = 14.0
		for i in range(enemies.size() - 1, -1, -1):
			if enemies[i].t != 3:
				kill_enemy(i)
	fx.append({"k": "num", "p": p_pos + Vector2(-40, -40), "s": msg, "life": 1.5, "max": 1.5, "c": Color("ffe14a")})
	sfx("level")


func gold_run_bonus() -> void:
	save["gold"] += 25
	write_save()
	fx.append({"k": "num", "p": p_pos + Vector2(-40, -40), "s": "BOSS DOWN! +25 GOLD", "life": 1.5, "max": 1.5, "c": Color("ffe14a")})
	fx.append({"k": "ring", "p": p_pos, "r": 260.0, "life": 0.6, "max": 0.6, "c": Color("ffe14a")})


func step(delta: float) -> void:
	t += delta
	flash = maxf(0.0, flash - delta)
	combo_t -= delta
	if combo_t <= 0.0:
		combo = 0
	if chest == null:
		chest_t -= delta
		if chest_t <= 0.0:
			chest = p_pos + Vector2.from_angle(rng.randf() * TAU) * 500.0
	elif p_pos.distance_to(chest) < 28.0:
		open_chest()
	area_t = maxf(0.0, area_t - delta)
	var dir: Vector2 = joy_vec
	var kb := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	if kb != Vector2.ZERO:
		dir = kb
	p_pos += dir * p_speed * (1.5 if fast_t > 0.0 else 1.0) * delta
	if absf(dir.x) > 0.1:
		face = signf(dir.x)
	p_inv = maxf(0.0, p_inv - delta)

	spawn_acc += (0.8 + t * 0.022 + save["sel"] * 0.006) * delta
	while spawn_acc >= 1.0:
		spawn_acc -= 1.0
		if enemies.size() < 150:
			spawn_enemy(pick_type())
	if t >= 75.0 and not boss_done:
		boss_done = true
		warn_t = 2.5
		spawn_enemy(BOSS)
	warn_t = maxf(0.0, warn_t - delta)
	freeze_t -= delta
	rage_t -= delta
	fast_t -= delta
	burn_t -= delta
	slow_t -= delta
	p_hp = minf(p_max, p_hp + stats["regen"] * delta)

	run_weapons(delta)

	for i in range(ebul.size() - 1, -1, -1):
		var bl: Dictionary = ebul[i]
		bl.p += bl.v * delta
		bl.life -= delta
		if bl.p.distance_to(p_pos) < 12.0 and p_inv <= 0.0:
			hit_player(10.0)
			bl.life = 0.0
		if bl.life <= 0.0:
			ebul.remove_at(i)

	for e in enemies:
		var to: Vector2 = p_pos - e.p
		var dist := to.length()
		var info = ENEMY[e.t]
		var ai: int = info["ai"]
		var go := to / maxf(dist, 0.01)
		var spd: float = info["spd"] * e.sv
		e.f = maxf(0.0, e.f - delta)
		e.oh = maxf(0.0, e.oh - delta)
		if burn_t > 0.0:
			e.hp -= 12.0 * delta
		if freeze_t > 0.0:
			continue
		e.cd -= delta
		if ai == 1: go = go.rotated(sin(t * 5.0 + e.id) * 0.9)
		if ai == 2: spd *= 2.4 if fmod(t + e.id, 2.5) < 0.6 else 0.6
		if ai == 3 and dist < 190.0: spd = 0.0
		if ai == 8 and dist < 150.0: go = go.rotated(1.2)
		if e.cd <= 0.0:
			e.cd = 2.8
			if ai == 3 and dist < 320.0:
				ebul.append({"p": e.p, "v": go * 110.0, "life": 4.0})
			if ai == 6: e.p += go * minf(90.0, dist - 40.0)
			if ai == 7: e.hp = minf(e.max, e.hp + e.max * 0.3)
			if e.t == BOSS:
				var count: int = 8 + save["sel"] / 10
				for i in count:
					ebul.append({"p": e.p, "v": Vector2.from_angle(TAU * i / count + t) * 95.0, "life": 4.0})
		e.p += (go * spd * (0.4 if slow_t > 0.0 else 1.0) + e.kb) * delta
		e.kb = e.kb.move_toward(Vector2.ZERO, 500.0 * delta)
		if dist < info["r"] * e.sz + 6.0 and p_inv <= 0.0:
			hit_player(info["dmg"] * minf(0.65 + save["sel"] * 0.008, 1.4))

	var si := shots.size() - 1
	while si >= 0:
		var s = shots[si]
		s.p += s.v * delta
		s.life -= delta
		var dead: bool = s.life <= 0.0
		if not dead:
			for e in enemies:
				if s.hit.has(e.id):
					continue
				var r: float = ENEMY[e.t]["r"] + 4.0
				if s.p.distance_squared_to(e.p) < r * r:
					s.hit.append(e.id)
					hurt(e, s.d, s.v.normalized(), 40.0)
					s.pierce -= 1
					if s.pierce <= 0:
						dead = true
						break
		if dead:
			shots.remove_at(si)
		si -= 1

	var ei := enemies.size() - 1
	while ei >= 0:
		if enemies[ei].hp <= 0.0:
			kill_enemy(ei)
		ei -= 1

	var gi := gems.size() - 1
	while gi >= 0:
		var g = gems[gi]
		var d: float = g.p.distance_to(p_pos)
		if d < p_magnet:
			g.p += (p_pos - g.p).normalized() * 260.0 * delta
		if d < 10.0:
			p_xp += float(g.v) * (1.0 + stats["xp"] / 100.0)
			if g.has("h"):
				p_hp = minf(p_max, p_hp + 25.0)
			gems.remove_at(gi)
			sfx("gem")
		gi -= 1

	var fi := fx.size() - 1
	while fi >= 0:
		var f = fx[fi]
		f.life -= delta
		if f.k == "dot":
			f.p += f.v * delta
		elif f.k == "num":
			f.p.y -= 30.0 * delta
		if f.life <= 0.0:
			fx.remove_at(fi)
		fi -= 1

	if won:
		save["level"] = maxi(save["level"], mini(save["sel"] + 1, 99))
		save["gold"] += 60 + save["sel"] * 5
		die()
	elif p_hp <= 0.0:
		die()
	elif p_xp >= p_need:
		level_up()


func run_weapons(delta: float) -> void:
	if weapons.has("bolt"):
		var L: int = weapons["bolt"]
		bolt_cd -= delta * (1.0 + stats["cd"] / 100.0)
		if bolt_cd <= 0.0 and enemies.size() > 0:
			bolt_cd = maxf(0.25, 0.85 - 0.08 * L)
			var tgt = nearest_enemy()
			var base: float = (tgt.p - p_pos).angle()
			var n: int = 1 + int(L / 3)
			for i in n:
				var a: float = base + (i - (n - 1) / 2.0) * 0.18
				shots.append({"p": p_pos, "v": Vector2.from_angle(a) * 260.0, "life": 1.6,
					"d": (4.0 + 2.0 * L) * p_dmg, "pierce": 1 + int(L / 2), "hit": []})
			sfx("shoot")
	blades.clear()
	if weapons.has("orbit"):
		var L: int = weapons["orbit"]
		orbit_ang += delta * (2.6 + 0.25 * L)
		var n: int = mini(1 + int((L + 1) / 2), 6)
		for i in n:
			var bp := p_pos + Vector2.from_angle(orbit_ang + TAU * i / n) * (48.0 + 3.0 * L)
			blades.append(bp)
			for e in enemies:
				if e.oh > 0.0:
					continue
				var r: float = ENEMY[e.t]["r"] + 6.0
				if bp.distance_squared_to(e.p) < r * r:
					e.oh = 0.35
					hurt(e, (3.0 + 1.5 * L) * p_dmg, (e.p - p_pos).normalized(), 120.0)
	if weapons.has("aura"):
		var L: int = weapons["aura"]
		aura_cd -= delta
		if aura_cd <= 0.0:
			aura_cd = 0.45
			var rad := 55.0 + 9.0 * L
			for e in enemies:
				if e.p.distance_squared_to(p_pos) < rad * rad:
					hurt(e, (2.0 + 1.2 * L) * p_dmg, Vector2.ZERO, 0.0)
	if weapons.has("nova"):
		var L: int = weapons["nova"]
		nova_cd -= delta
		if nova_cd <= 0.0:
			nova_cd = maxf(1.8, 4.6 - 0.35 * L)
			var rad := 100.0 + 12.0 * L
			for e in enemies:
				if e.p.distance_squared_to(p_pos) < rad * rad:
					hurt(e, (9.0 + 4.0 * L) * p_dmg, (e.p - p_pos).normalized(), 260.0)
			fx.append({"k": "ring", "p": p_pos, "r": rad, "life": 0.35, "max": 0.35, "c": Color("8fe3ff")})

	if weapons.has("zap") and enemies.size() > 0:
		var L: int = weapons["zap"]
		zap_cd -= delta
		if zap_cd <= 0.0:
			zap_cd = maxf(0.7, 1.8 - 0.14 * L)
			for i in 1 + int(L / 2):
				var e = enemies[rng.randi() % enemies.size()]
				if e.p.distance_to(p_pos) < 420.0:
					hurt(e, (10.0 + 4.0 * L) * p_dmg, Vector2.ZERO, 0.0)
					fx.append({"k": "zap", "p": e.p, "life": 0.15, "max": 0.15, "c": Color("fff38a")})

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and state == S.PLAY:
		act("pause")


# ---------------------------------------------------------------- input
func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.pressed:
			if state == S.PLAY and not buttons.any(func(b): return b["r"].has_point(ev.position)):
				joy_id = ev.index
				joy_origin = ev.position
				joy_vec = Vector2.ZERO
			else:
				press(ev.position)
		elif ev.index == joy_id:
			joy_id = -1
			joy_vec = Vector2.ZERO
	elif ev is InputEventScreenDrag and ev.index == joy_id:
		var d: Vector2 = ev.position - joy_origin
		if d.length() > 60.0:
			joy_origin = ev.position - d.normalized() * 60.0
			d = ev.position - joy_origin
		joy_vec = (d / 60.0).limit_length(1.0)


func press(pos: Vector2) -> void:
	if lock_t > 0.0:
		return
	for b in buttons:
		if b["r"].has_point(pos):
			tap_id = b["id"]
			tap_t = 0.12
			sfx("shoot")
			act(b["id"])
			return


func act(id: String) -> void:
	match id:
		"play": start_run()
		"ult":
			if charge >= 40:
				use_power()
		"tabA":
			tab = 0
			page = 0
		"tabP":
			tab = 1
			page = 0
		"lv-": save["sel"] = maxi(0, save["sel"] - 1)
		"lv+": save["sel"] = mini(save["level"], save["sel"] + 1)
		"prev": page = maxi(0, page - 1)
		"next": page = mini(9, page + 1)
		"daily": daily()
		"share": DisplayServer.clipboard_set("I survived %s and killed %d monsters in Pixel Horde. Can you beat me?" % [fmt_time(t), kills])
		"pause":
			state = S.PAUSE
			joy_id = -1
			joy_vec = Vector2.ZERO
		"resume": state = S.PLAY
		"quit": die()
		"shop":
			page = 0
			state = S.SHOP
		"back": state = S.MENU
		"menu":
			claim(1)
			Monetization.on_run_end()
			state = S.MENU
		"retry":
			claim(1)
			Monetization.on_run_end()
			start_run()
		"x2": Monetization.show_rewarded(_cb_x2)
		"revive": Monetization.show_rewarded(_cb_revive)
		"free": Monetization.show_rewarded(_cb_free)
		"rem": Monetization.buy_remove_ads()
		_:
			if id.begins_with("pick"):
				apply_choice(int(id.substr(4)))
			elif id.begins_with("ab:"):
				var i := int(id.substr(3))
				var lv := int(save["ab"].get(i, 0))
				var cost := (100 + i * 25) * (lv + 1)
				if lv < 5 and save["gold"] >= cost:
					save["gold"] -= cost
					save["ab"][i] = lv + 1
					write_save()
			elif id.begins_with("pw:"):
				var i := int(id.substr(3))
				if not save["pw"].has(i):
					if save["gold"] < 150 + i * 60:
						return
					save["gold"] -= 150 + i * 60
					save["pw"].append(i)
				save["eq"] = i
				write_save()


# ---------------------------------------------------------------- world drawing
func dtex(name: String, pos: Vector2, flip: bool = false, mod: Color = Color.WHITE, scl: Vector2 = Vector2.ONE) -> void:
	var tx: Texture2D = tex[name]
	var sz := tx.get_size() * PX
	draw_set_transform(pos.round(), 0.0, Vector2(-scl.x if flip else scl.x, scl.y))
	draw_texture_rect(tx, Rect2(-sz * 0.5, sz), false, mod)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _draw() -> void:
	var cs := 48
	var A: Dictionary = biome
	var now := Time.get_ticks_msec() / 1000.0
	var tl := p_pos - vs * 0.5
	var x0 := int(floor(tl.x / cs)) - 1
	var y0 := int(floor(tl.y / cs)) - 1
	for ix in range(x0, x0 + int(vs.x / cs) + 4):
		for iy in range(y0, y0 + int(vs.y / cs) + 4):
			var o := Vector2(ix * cs, iy * cs)
			var h := absi((ix * 73856093) ^ (iy * 19349663))
			draw_rect(Rect2(o, Vector2(cs, cs)), A["a"] if (ix + iy) % 2 == 0 else A["b"])
			var q := o + Vector2(8 + h % 28, 10 + (h / 7) % 28)
			var dc: Color = A["d"]
			if h % 4 == 0:
				for k in 3:
					draw_rect(Rect2(q + Vector2(k * 4, -3 if k == 1 else 0), Vector2(2, 7)), dc.darkened(0.35))
			if h % 17 == 0:
				draw_rect(Rect2(q + Vector2(-2, 2), Vector2(18, 10)), Color(0, 0, 0, 0.3))
				draw_rect(Rect2(q + Vector2(0, -4), Vector2(14, 12)), Color("6d6f7a"))
				draw_rect(Rect2(q + Vector2(2, -6), Vector2(8, 3)), Color("9a9ca8"))
			elif h % 23 == 0:
				glow(q, 22.0, Color(dc.r, dc.g, dc.b, 0.45 + 0.2 * sin(now * 3.0 + h % 7)))
				draw_rect(Rect2(q - Vector2(3, 3), Vector2(6, 6)), dc.lightened(0.4))
	if state != S.MENU:
		glow(p_pos, 120.0, Color(1.0, 0.9, 0.6, 0.3))
	for e in enemies:
		var rr: float = ENEMY[e.t]["r"]
		draw_set_transform(e.p + Vector2(0, rr + 4.0), 0.0, Vector2(1.0, 0.4))
		draw_circle(Vector2.ZERO, rr, Color(0, 0, 0, 0.35))
	draw_set_transform(p_pos + Vector2(0, 14), 0.0, Vector2(1.0, 0.4))
	draw_circle(Vector2.ZERO, 12.0, Color(0, 0, 0, 0.4))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	for g in gems:
		glow(g.p, 16.0, Color(1.0, 0.3, 0.3, 0.8) if g.has("h") else Color(0.3, 0.8, 1.0, 0.7))
	for g in gems:
		dtex("heart" if g.has("h") else "gem", g.p)
	if chest != null and state != S.MENU:
		glow(chest, 50.0, Color(1.0, 0.85, 0.2))
		draw_rect(Rect2(chest - Vector2(15, 11), Vector2(30, 22)), Color("0b0b12"))
		draw_rect(Rect2(chest - Vector2(12, 8), Vector2(24, 16)), Color("a06a2a"))
		draw_rect(Rect2(chest - Vector2(12, 2), Vector2(24, 4)), Color("ffe14a"))
	for e in enemies:
		var info = ENEMY[e.t]
		if e.t == BOSS:
			glow(e.p, 70.0, Color(1.0, 0.1, 0.1, 0.7))
		var hop := Vector2(0, -absf(sin(t * 8.0 + e.id)) * 4.0)
		dtex(info["tex"], e.p + hop, e.p.x > p_pos.x, Color(3, 3, 3) if e.f > 0.0 else e.col,
			Vector2.ONE * e.sz * minf(1.0, (t - e.born) * 4.0) * (Vector2(1.3, 0.75) if e.f > 0.0 else Vector2.ONE))
		if e.t == BOSS:
			var w := 60.0
			draw_rect(Rect2(e.p.x - w / 2, e.p.y - 40, w, 6), Color.BLACK)
			draw_rect(Rect2(e.p.x - w / 2, e.p.y - 40, w * clampf(e.hp / e.max, 0.0, 1.0), 6), Color("d6403b"))
	for bl in ebul:
		glow(bl.p, 16.0, Color(1.0, 0.1, 0.2))
		draw_circle(bl.p, 5.0, Color("ffd0d0"))
	for s in shots:
		glow(s.p, 18.0, Color(0.2, 0.7, 1.0))
		draw_line(s.p - s.v * 0.06, s.p, Color(0.3, 0.8, 1.0, 0.6), 4.0)
		draw_rect(Rect2(s.p - Vector2(4, 4), Vector2(8, 8)), Color("39c5ff"))
		draw_rect(Rect2(s.p - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)
	for b in blades:
		glow(b, 24.0, Color(1.0, 0.6, 0.1))
		draw_circle(b, 9.0, Color("ffb347"))
		draw_circle(b, 5.0, Color.WHITE)
	if weapons.has("aura") and state != S.MENU:
		var L: int = weapons["aura"]
		draw_arc(p_pos, 55.0 + 9.0 * L, 0.0, TAU, 48, Color(1.0, 0.5, 0.1, 0.5), 3.0)
	for f in fx:
		var a: float = f.life / f.max
		if f.k == "ring":
			draw_arc(f.p, f.r * (1.0 - a), 0.0, TAU, 48, Color(f.c.r, f.c.g, f.c.b, a), 4.0)
		elif f.k == "num":
			draw_string_outline(ThemeDB.fallback_font, f.p, f.s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, 4, Color.BLACK)
			draw_string(ThemeDB.fallback_font, f.p, f.s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 14, f.c)
		elif f.k == "pop":
			dtex(f.tex, f.p, false, Color(3, 3, 3, a), Vector2.ONE * (2.0 - a))
		elif f.k == "zap":
			draw_polyline(PackedVector2Array([f.p + Vector2(6, -200), f.p + Vector2(-10, -130), f.p + Vector2(9, -65), f.p]), f.c, 4.0)
		else:
			draw_rect(Rect2(f.p - Vector2(2, 2), Vector2(4, 4)), Color(f.c.r, f.c.g, f.c.b, a))
	if state != S.DEAD and not (p_inv > 0.0 and int(t * 20.0) % 2 == 0):
		dtex("player", p_pos + Vector2(0, -absf(sin(t * 11.0)) * 3.0), face < 0.0, Color.WHITE, Vector2(1.0 + 0.09 * sin(t * 22.0), 1.0 - 0.09 * sin(t * 22.0)))


# ---------------------------------------------------------------- HUD
func text_c(s: String, x: float, y: float, size: int, col: Color = Color.WHITE) -> void:
	var f := ThemeDB.fallback_font
	hud.draw_string_outline(f, Vector2(x - 400.0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 800.0, size, 8, Color.BLACK)
	hud.draw_string(f, Vector2(x - 400.0, y), s, HORIZONTAL_ALIGNMENT_CENTER, 800.0, size, col)


func text_l(s: String, x: float, y: float, size: int, col: Color = Color.WHITE) -> void:
	var f := ThemeDB.fallback_font
	hud.draw_string_outline(f, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, 8, Color.BLACK)
	hud.draw_string(f, Vector2(x, y), s, HORIZONTAL_ALIGNMENT_LEFT, -1.0, size, col)


func btn(id: String, label: String, r: Rect2, col: Color = Color("3b6fd6"), sub: String = "") -> void:
	buttons.append({"id": id, "r": r})
	if state != S.PLAY:
		var k := clampf(ui_t * 4.0 - buttons.size() * 0.15, 0.0, 1.0)
		r.position.x += pow(1.0 - k, 3.0) * 600.0
	if id == "play":
		r = r.grow(sin(Time.get_ticks_msec() / 180.0) * 4.0)
	if id == tap_id and tap_t > 0.0:
		r = r.grow(-6.0)
	var box := StyleBoxFlat.new()
	box.bg_color = col
	box.set_corner_radius_all(18)
	box.border_color = col.lightened(0.45)
	box.set_border_width_all(3)
	box.border_width_bottom = 8
	box.border_blend = true
	box.shadow_color = Color(0, 0, 0, 0.5)
	box.shadow_size = 8
	box.shadow_offset = Vector2(0, 5)
	hud.draw_style_box(box, r)
	var cx := r.position.x + r.size.x * 0.5
	if sub == "":
		text_c(label, cx, r.position.y + r.size.y * 0.5 + 9.0, 26)
	else:
		text_c(label, cx, r.position.y + 48.0, 28)
		text_c(sub, cx, r.position.y + 88.0, 20, Color("e0e0e0"))


func fmt_time(sec: float) -> String:
	return "%d:%02d" % [int(sec) / 60, int(sec) % 60]


func _draw_hud() -> void:
	buttons.clear()
	var cx := vs.x * 0.5
	match state:
		S.MENU: hud_menu(cx)
		S.SHOP: hud_shop(cx)
		S.PLAY: hud_play(cx)
		S.LEVELUP:
			hud_play(cx)
			hud_levelup(cx)
		S.DEAD:
			hud_play(cx)
			hud_dead(cx)
		S.PAUSE:
			hud_play(cx)
			hud.draw_rect(Rect2(0, 0, vs.x, vs.y), Color(0, 0, 0, 0.7))
			text_c("PAUSED", cx, vs.y * 0.3, 56, Color("ffe14a"))
			btn("resume", "RESUME", Rect2(cx - 165, vs.y * 0.42, 330, 80), Color("3ba84a"))
			btn("quit", "END RUN", Rect2(cx - 165, vs.y * 0.42 + 104.0, 330, 70), Color("6b6b6b"))
	if state == S.PLAY and joy_id >= 0:
		hud.draw_circle(joy_origin, 60.0, Color(1, 1, 1, 0.12))
		hud.draw_circle(joy_origin + joy_vec * 60.0, 26.0, Color(1, 1, 1, 0.35))


func hud_play(cx: float) -> void:
	var wx: int = biome["weather"]
	if wx > 0:
		var wc := Color.from_hsv(wx / 10.0, 0.3, 1.0, 0.45)
		for i in 30:
			var px := fmod(i * 97.0 + t * wx * 9.0, vs.x)
			var py := fmod(i * 173.0 + t * (60.0 + wx * 20.0), vs.y)
			hud.draw_rect(Rect2(px, py, 3, 3 + wx), wc)
	hud.draw_texture_rect(dark_tex, Rect2(Vector2.ZERO, vs), false)
	if flash > 0.0:
		hud.draw_rect(Rect2(Vector2.ZERO, vs), Color(1, 0, 0, flash))
	text_c("LEVEL %d  -  %s" % [save["sel"] + 1, biome["name"]], cx, vs.y - 24.0, 20)
	if area_t > 0.0 and state == S.PLAY:
		text_c(biome["name"], cx, vs.y * 0.33, 46, Color("ffe14a"))
	var top := 30.0
	hud.draw_rect(Rect2(0, 0, vs.x, 12), Color(0, 0, 0, 0.5))
	hud.draw_rect(Rect2(0, 0, vs.x * clampf(p_xp / p_need, 0.0, 1.0), 12), Color("39c5ff"))
	hud.draw_rect(Rect2(16, top, 220, 20), Color.BLACK)
	hud.draw_rect(Rect2(18, top + 2, 216.0 * clampf(p_hp / p_max, 0.0, 1.0), 16), Color("d6403b"))
	text_l("LV %d" % p_level, 16, top + 52, 26)
	text_c(fmt_time(t), cx, top + 36, 34)
	text_c("%d kills" % kills, vs.x - 90.0, top + 20, 22)
	if state == S.PLAY:
		var full := charge >= 40
		btn("ult", "USE!" if full else "%d/40" % charge, Rect2(vs.x - 136.0, vs.y - 170.0, 112, 92), Color("ff5a1e") if full else Color("444455"))
		btn("pause", "II", Rect2(vs.x - 76.0, 70, 60, 52), Color("6b6b6b"))
		if combo >= 5:
			text_c("COMBO x%d" % combo, cx, 110.0, 30, Color("ff9a2a"))
		if chest != null and p_pos.distance_to(chest) > 250.0:
			var d: Vector2 = (chest - p_pos).normalized()
			var c := vs * 0.5 + d * 190.0
			hud.draw_colored_polygon(PackedVector2Array([c + d * 18.0, c + d.orthogonal() * 11.0, c - d.orthogonal() * 11.0]), Color("ffe14a"))
		if t < 6.0:
			text_c("Drag to move. Follow the arrow to chests!", cx, vs.y * 0.7, 22)
		if warn_t > 0.0:
			text_c("BOSS IS COMING!", cx, vs.y * 0.25, 40, Color("d6403b"))


func hud_menu(cx: float) -> void:
	hud.draw_rect(Rect2(0, 0, vs.x, vs.y), Color(0, 0, 0, 0.55))
	var wob := sin(Time.get_ticks_msec() / 300.0) * 6.0
	text_c("PIXEL HORDE", cx, vs.y * 0.22 + wob, 64, Color("ffe14a"))
	text_c("Survive the night", cx, vs.y * 0.22 + 50.0, 26)
	text_c("Best: %s     Gold: %d" % [fmt_time(float(save["best"])), int(save["gold"])], cx, vs.y * 0.22 + 100.0, 24)
	var y := vs.y * 0.45
	btn("play", "PLAY", Rect2(cx - 160, y, 320, 80), Color("3ba84a"))
	btn("shop", "SHOP", Rect2(cx - 160, y + 100, 154, 70))
	btn("lv-", "< LV", Rect2(cx + 6, y + 100, 74, 70), Color("d6403b"))
	btn("lv+", "LV >", Rect2(cx + 86, y + 100, 74, 70), Color("d6403b"))
	biome = biomes[save["sel"]]
	text_c("Level %d: %s" % [save["sel"] + 1, biome["name"]], cx, y - 16.0, 22, Color("ffe14a"))
	var gift_ok := today() > int(save["day"])
	btn("daily", "DAILY GIFT!" if gift_ok else "Gift: come back tomorrow", Rect2(cx - 160, y + 370, 320, 70), Color("3ba84a") if gift_ok else Color("555555"))
	for i in 3:
		text_c("%s  (%d/%d)" % [MISSIONS[i][0] % mission_goal(i), save["m%d" % i], mission_goal(i)], cx, vs.y * 0.22 + 134.0 + i * 24.0, 18, Color("9fe8ff"))
	if Monetization.rewarded_available():
		btn("free", "WATCH AD: +100 GOLD", Rect2(cx - 160, y + 190, 320, 70), Color("c98a1e"))


func hud_shop(cx: float) -> void:
	hud.draw_rect(Rect2(Vector2.ZERO, vs), Color(0, 0, 0, 0.88))
	text_c("SHOP   Gold: %d" % int(save["gold"]), cx, 70.0, 32, Color("ffe14a"))
	btn("tabA", "ABILITIES", Rect2(cx - 210, 100, 205, 64), Color("3b6fd6") if tab == 0 else Color("444455"))
	btn("tabP", "POWERS", Rect2(cx + 5, 100, 205, 64), Color("d6403b") if tab == 1 else Color("444455"))
	var y := 190.0
	for n in 5:
		var i := page * 5 + n
		if tab == 0 and i < D.AB.size():
			var lv := int(save["ab"].get(i, 0))
			var price := "MAX" if lv >= 5 else "%d gold" % ((100 + i * 25) * (lv + 1))
			btn("ab:%d" % i, "%s  Lv%d" % [D.AB[i][0], lv], Rect2(cx - 230, y, 460, 112), Color("3b6fd6") if lv > 0 else Color("555566"), "%s | %s" % [ab_text(i), price])
		elif tab == 1 and i < powers.size():
			var words := {"F": "freeze", "B": "blast", "P": "push", "G": "pull", "H": "heal", "S": "shield", "R": "rage", "V": "speed", "Z": "lightning", "C": "clear shots", "M": "take gems", "X": "gold", "E": "finish weak", "N": "burn", "W": "slow"}
			var list := []
			for c in powers[i][1]:
				list.append(words[c])
			var info := "%d gold" % (150 + i * 60)
			if save["pw"].has(i):
				info = "IN USE" if save["eq"] == i else "Tap to use"
			btn("pw:%d" % i, powers[i][0], Rect2(cx - 230, y, 460, 112), Color("a0402a"), "%s | %s" % [", ".join(list), info])
		y += 124.0
	btn("prev", "<", Rect2(cx - 230, y, 110, 60))
	btn("back", "BACK", Rect2(cx - 100, y, 200, 60), Color("6b6b6b"))
	btn("next", ">", Rect2(cx + 120, y, 110, 60))


func hud_levelup(cx: float) -> void:
	hud.draw_rect(Rect2(0, 0, vs.x, vs.y), Color(0, 0, 0, 0.72))
	text_c("LEVEL UP!", cx, vs.y * 0.2, 56, Color("ffe14a"))
	var y := vs.y * 0.3
	for i in choices.size():
		btn("pick%d" % i, choices[i]["title"], Rect2(cx - 220, y, 440, 120), Color("3b6fd6"), choices[i]["desc"])
		y += 150.0


func hud_dead(cx: float) -> void:
	hud.draw_rect(Rect2(0, 0, vs.x, vs.y), Color(0, 0, 0, 0.75))
	text_c("LEVEL COMPLETE!" if won else "YOU DIED", cx, vs.y * 0.18, 60, Color("d6403b"))
	text_c("Survived %s   -   %d kills" % [fmt_time(t), kills], cx, vs.y * 0.18 + 50.0, 26)
	text_c("+%d GOLD" % gold_run, cx, vs.y * 0.18 + 92.0, 34, Color("ffe14a"))
	var y := vs.y * 0.38
	if not claimed and Monetization.rewarded_available():
		if not revived and not won:
			btn("revive", "REVIVE (watch ad)", Rect2(cx - 165, y, 330, 70), Color("3ba84a"))
			y += 84.0
		btn("x2", "DOUBLE GOLD (watch ad)", Rect2(cx - 165, y, 330, 70), Color("c98a1e"))
		y += 84.0
	btn("retry", "RETRY", Rect2(cx - 165, y, 330, 70))
	btn("menu", "MENU", Rect2(cx - 165, y + 84.0, 330, 70), Color("6b6b6b"))
	btn("share", "COPY SCORE FOR FRIENDS", Rect2(cx - 165, y + 168.0, 330, 70), Color("8a4fd6"))


