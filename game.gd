extends Node2D

const ICE = Color("63ffea")
const HOT = Color("ff9876")
const WHITE = Color("eaf5ff")
var ship = Vector2(270,740)
var rocks = []
var shots = []
var sparks = []
var stars = []
var score = 0
var lives = 3
var mode = 0
var cooldown = 0.0
var spawn = 0.0
var shield = 0.0
var elapsed = 0.0
var drag = false
var target = ship
var best = 0

func _ready():
	setup_audio()
	for i in 160:
		stars.append(Vector3(randf()*540,randf()*960,randf_range(0.4,1.8)))
	for p in [Vector2(76,260),Vector2(462,560),Vector2(358,130),Vector2(105,670)]:
		rock(p,randf_range(26,52),Vector2.ZERO)

func rock(p,r,v):
	var pts = PackedVector2Array()
	for i in 12:
		pts.append(Vector2.RIGHT.rotated(i*TAU/12)*r*randf_range(0.8,1.16))
	rocks.append({"p":p,"v":v,"r":r,"pts":pts,"a":randf()*TAU,"spin":randf_range(-1.4,1.4)})

func _input(e):
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		drag = e.pressed
		target = e.position
	if e is InputEventMouseMotion and drag:
		target = e.position
	if mode != 1 and ((e is InputEventMouseButton and e.pressed) or (e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ENTER])):
		mode = 1
		play_fx('start')
		rocks.clear()
		shots.clear()
		sparks.clear()
		score = 0
		lives = 3
		ship = Vector2(270,740)
		elapsed = 0
		spawn = 0
		shield = 1

func burst(p,c):
	for i in 15:
		sparks.append([p,Vector2.RIGHT.rotated(randf()*TAU)*randf_range(45,235),0.4,c])

func _process(dt):
	queue_redraw()
	for i in stars.size():
		stars[i].y = fmod(stars[i].y+dt*stars[i].z*45,960)
	for s in sparks.duplicate():
		s[0] += s[1]*dt
		s[2] -= dt
		if s[2] <= 0:
			sparks.erase(s)
	if mode != 1:
		for r in rocks:
			r.a += dt*r.spin*0.35
		return
	elapsed += dt
	shield -= dt
	spawn -= dt
	cooldown -= dt
	var dir = Input.get_vector("ui_left","ui_right","ui_up","ui_down")
	if drag:
		ship = ship.move_toward(target,600*dt)
	else:
		ship += dir*420*dt
	ship = ship.clamp(Vector2(20,106),Vector2(520,924))
	if cooldown <= 0:
		shots.append(ship-Vector2(0,24))
		cooldown = 0.155
		play_fx('laser')
	if spawn <= 0:
		rock(Vector2(randf_range(35,505),-50),randf_range(22,49),Vector2(randf_range(-84,84),randf_range(125,205)+min(elapsed*3,230)))
		spawn = max(0.28,0.82-elapsed*0.012)
	for i in range(shots.size()-1,-1,-1):
		shots[i].y -= dt*760
		if shots[i].y < 0:
			shots.remove_at(i)
	for r in rocks.duplicate():
		r.p += r.v*dt
		r.a += dt*r.spin
		r.p.x = wrapf(r.p.x,-r.r,540+r.r)
		if r.p.y > 960+r.r:
			rocks.erase(r)
			continue
		var hit = false
		for b in shots:
			if b.distance_to(r.p) < r.r+3:
				shots.erase(b)
				rocks.erase(r)
				burst(r.p,HOT)
				play_fx('break')
				score += 100
				best = max(score,best)
				if r.r > 34:
					for side in [-1,1]:
						rock(r.p+Vector2(side*17,0),r.r*0.49,r.v+Vector2(side*108,32))
				hit = true
				break
		if not hit and shield <= 0 and ship.distance_to(r.p) < r.r+11:
			rocks.erase(r)
			burst(ship,ICE)
			lives -= 1
			play_fx('hit')
			shield = 1.6
			if lives == 0:
				mode = 2
				play_fx('end')
				break

func label(t,y,size,c):
	draw_string(ThemeDB.fallback_font,Vector2(0,y),t,HORIZONTAL_ALIGNMENT_CENTER,540,size,c)

func _draw():
	draw_rect(Rect2(0,0,540,960),Color("080f23"))
	for s in stars:
		draw_circle(Vector2(s.x,s.y),s.z,Color(0.55,0.8,1,s.z*0.42))
	for r in rocks:
		draw_set_transform(r.p,r.a)
		draw_colored_polygon(r.pts,Color("382639"))
		var outline = r.pts.duplicate()
		outline.append(outline[0])
		draw_polyline(outline,HOT,2.4,true)
		for i in [1,5,9]:
			draw_line(outline[i],outline[i+2]*0.46,Color("925364"),2,true)
		draw_circle(Vector2(-0.16,0.2)*r.r,r.r*0.24,Color("231e33"))
	draw_set_transform(Vector2.ZERO)
	for b in shots:
		draw_line(b,b+Vector2(0,18),ICE,5,true)
	for s in sparks:
		draw_line(s[0],s[0]+s[1]*0.045,s[3],2,true)
	if mode != 2:
		draw_set_transform(ship)
		draw_colored_polygon(PackedVector2Array([Vector2(-7,10),Vector2(0,32+sin(Time.get_ticks_msec()*0.04)*6),Vector2(7,10)]),ICE)
		draw_colored_polygon(PackedVector2Array([Vector2(0,-26),Vector2(21,19),Vector2(0,10),Vector2(-21,19)]),WHITE)
		draw_colored_polygon(PackedVector2Array([Vector2(0,-12),Vector2(7,10),Vector2(-7,10)]),Color("187e9d"))
		if shield > 0:
			draw_arc(Vector2.ZERO,32,0,TAU,48,ICE,2,true)
		draw_set_transform(Vector2.ZERO)
	if mode == 1:
		draw_rect(Rect2(0,0,540,72),Color("101c34"))
		draw_string(ThemeDB.fallback_font,Vector2(24,47),"%06d" % score,HORIZONTAL_ALIGNMENT_LEFT,-1,30,WHITE)
		for i in 3:
			draw_rect(Rect2(397+i*40,31,30,10),ICE if i < lives else Color("354059"))
	else:
		if mode == 2:
			draw_rect(Rect2(0,0,540,960),Color(0.02,0.04,0.1,0.78))
		label("O R B I T A L    /    0 1" if mode == 0 else "S I G N A L   L O S T",328,18,ICE)
		label("ION DRIFT" if mode == 0 else "%06d" % score,424,78,WHITE)
		label("Drag or use arrows  /  Auto-fire" if mode == 0 else "Session best   %06d" % best,480,22,WHITE)
		draw_rect(Rect2(104,554,332,64),ICE)
		label("TAP OR PRESS SPACE" if mode == 0 else "TAP TO RETRY  /  SPACE",594,21,Color("08162d"))


var effects = {}
var muted = false

func setup_audio():
	make_fx("laser", 0.095, 980, 290, 0.0, -22)
	make_fx("break", 0.23, 205, 52, 0.73, -10)
	make_fx("hit", 0.42, 325, 44, 0.34, -10)
	make_fx("start", 0.32, 330, 990, 0.0, -15)
	make_fx("end", 1.1, 440, 65, 0.0, -13)

func make_fx(key, duration, high, low, grit, gain):
	var wav = AudioStreamWAV.new()
	wav.mix_rate = 22050
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var count = int(duration * wav.mix_rate)
	var data = PackedByteArray()
	data.resize(count * 2)
	var phase = 0.0
	var noise = 0.0
	var rng = RandomNumberGenerator.new()
	rng.seed = 37
	for i in count:
		var t = float(i) / count
		phase += TAU * lerpf(high, low, t) / wav.mix_rate
		noise = lerpf(noise, rng.randf_range(-1,1), 0.42)
		var tone = sin(phase) * 0.8 + sin(phase * 2) * 0.2
		var envelope = minf(i / 72.0, 1.0) * pow(1.0 - t, 1.45)
		data.encode_s16(i*2, int(32000 * envelope * lerpf(tone, noise, grit)))
	wav.data = data
	var player = AudioStreamPlayer.new()
	player.stream = wav
	player.volume_db = gain
	player.max_polyphony = 4
	add_child(player)
	effects[key] = player

func play_fx(key):
	if not muted:
		effects[key].play()

func _unhandled_key_input(event):
	if event.pressed and not event.echo and event.keycode == KEY_M:
		muted = not muted
		if muted:
			for player in effects.values():
				player.stop()
		else:
			play_fx("start")
