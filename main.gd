extends Node2D

const Level = preload("res://level.gd")
const WALK := 3.0
const RUN := 6.0
const GRAVITY := 0.4
const TERMINAL := 12.0
const JUMP := -5.7
const HOLD := 20
const W := 1066
var level := Level.new()
var feet := Vector2.ZERO
var speed := Vector2.ZERO
var floor_contact := false
var held := 0
var last_jump := false
var facing := 1
var camera_x := 0.0
var coins := []
var collected := 0
var paused := false
var won := false
var ticks := 0
var attempts := 0
var ready_ok := false

func _ready():
	ready_ok = level.read_level("res://intro.lvl")
	if ready_ok: restart()

func restart():
	feet = level.start
	speed = Vector2.ZERO
	held = 0
	floor_contact = false
	last_jump = true
	won = false
	paused = false
	camera_x = 0
	coins.clear()
	for a in level.actors:
		if a.id in [10,33,88,251,252,253]:
			coins.append(a.pos + Vector2(12,12))
	collected = 0
	ticks = 0
	attempts += 1
	queue_redraw()

func _input(e):
	if not ready_ok or not e.is_pressed() or e.is_echo(): return
	var key = e.keycode if e is InputEventKey else -1
	var button = e.button_index if e is InputEventJoypadButton else -1
	if key == KEY_R or button == JOY_BUTTON_Y:
		restart()
	elif key in [KEY_ESCAPE,KEY_ENTER] or button == JOY_BUTTON_START:
		if won: restart()
		else: paused = not paused
	elif won and (key == KEY_SPACE or button == JOY_BUTTON_A):
		restart()
	queue_redraw()

func _physics_process(_delta):
	if not ready_ok or paused or won: return
	var axis := Input.get_axis("ui_left","ui_right")
	var jump := Input.is_key_pressed(KEY_SPACE)
	var run := Input.is_key_pressed(KEY_SHIFT)
	for pad in Input.get_connected_joypads():
		var stick := Input.get_joy_axis(pad,JOY_AXIS_LEFT_X)
		if absf(stick) > 0.32: axis = signf(stick)
		jump = jump or Input.is_joy_button_pressed(pad,JOY_BUTTON_A)
		run = run or Input.is_joy_button_pressed(pad,JOY_BUTTON_X)
	step(signf(axis),jump,run)
	queue_redraw()

# Adapted from modPlayer.UpdatePlayer. Coordinates track the bottom center.
func step(axis: float, jump: bool, run: bool):
	ticks += 1
	if axis != 0: facing = int(axis)
	var accel := 0.1 if absf(speed.x) < WALK else 0.05
	if axis == 0 or axis * speed.x < 0: accel = 0.18
	speed.x = move_toward(speed.x,axis * (RUN if run else WALK),accel)
	if jump and not last_jump and floor_contact:
		held = HOLD
		floor_contact = false
	last_jump = jump
	if not jump: held = 0
	if held > 0:
		speed.y = JUMP - absf(speed.x)*0.2
		held -= 1
	else:
		speed.y = minf(TERMINAL,speed.y+GRAVITY)
	var old := feet
	feet.x = clampf(feet.x+speed.x,12,level.bounds.x-12)
	var nearby := []
	for b in level.blocks:
		var r: Rect2 = b.rect
		if feet.x+12 <= r.position.x or feet.x-12 >= r.end.x: continue
		nearby.append(b)
		if b.id in [568,635,636,637,638]: continue
		if old.y-30 >= r.end.y or old.y <= r.position.y: continue
		if old.x+12 <= r.position.x:
			feet.x = r.position.x-12
			speed.x = 0
		elif old.x-12 >= r.end.x:
			feet.x = r.end.x+12
			speed.x = 0
	var snap := 7.0 if floor_contact else 0.0
	floor_contact = false
	feet.y += speed.y
	var landing := INF
	for b in nearby:
		var r: Rect2 = b.rect
		if feet.x+12 <= r.position.x or feet.x-12 >= r.end.x: continue
		var top := r.position.y
		var slope: bool = b.id in [635,636,637,638]
		if slope:
			var u := clampf((feet.x-r.position.x)/r.size.x,0,1)
			top += r.size.y * (u if b.id >= 637 else 1-u)
		if speed.y >= 0 and old.y <= top + (7 if slope else 0) and feet.y+snap >= top:
			landing = minf(landing,top)
		elif speed.y < 0 and b.id != 568 and old.y-30 >= r.end.y and feet.y-30 <= r.end.y:
			feet.y = r.end.y+30
			held = 0
			speed.y = 0
	if landing < INF:
		feet.y = landing
		speed.y = 0
		floor_contact = true
	for i in range(coins.size()-1,-1,-1):
		if (feet-Vector2(0,15)).distance_to(coins[i]) < 26:
			coins.remove_at(i)
			collected += 1
	camera_x = clampf(feet.x-350,0,maxf(0,level.bounds.x-W))
	if feet.y > level.bounds.y+60: restart()
	elif feet.x >= level.bounds.x-80: won = true

func box(x,y,w,h,color):
	draw_rect(Rect2(x,y,w,h),Color(color))

func label_at(x,y,s,size=18,color="ffffff"):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color(color))

func _draw():
	box(0,0,W,600,"86dcf2")
	if not ready_ok:
		label_at(50,100,"Missing or invalid intro.lvl")
		return
	for j in range(10):
		box(0,60*j,W,60,Color("65c7f3").lerp(Color("fff6c6"),j/9.0))
	draw_circle(Vector2(850,142),62,Color("fff6bc"))
	for i in range(7):
		var x := fposmod(i*220-camera_x*0.12,1450)-150
		var y := 125+(i*89)%156
		box(x,y,118,16,"fffdf1")
		box(x+21,y-14,65,16,"fffdf1")
	for layer in range(2):
		for i in range(11):
			var x := fposmod(i*151-camera_x*(0.22+layer*0.19),1650)-250
			var y := 322+(i*71)%116+layer*94
			var tint := "6fb7ba" if layer == 0 else "388f98"
			draw_circle(Vector2(x,y+90),90,Color(tint))
			box(x-90,y+90,180,250,tint)
			box(x-40,y+40,12,32,"9bd7c3")
			box(x-18,y+28,12,20,"9bd7c3")
	draw_set_transform(Vector2(-roundf(camera_x),0))
	for b in level.blocks:
		var r: Rect2 = b.rect
		if r.end.x < camera_x or r.position.x > camera_x+W: continue
		var p := r.position
		if b.id in [635,636,637,638]:
			var a := p + Vector2(0,r.size.y)
			var c := p + Vector2(r.size.x,0)
			var left := a if b.id <= 636 else p
			var right := c if b.id <= 636 else r.end
			draw_colored_polygon(PackedVector2Array([left,right,r.end if b.id <= 636 else a]),Color("9a5351"))
			draw_line(left,right,Color("85e260"),7)
		elif b.id == 568:
			draw_rect(r,Color("a25c66"))
			box(p.x,p.y,r.size.x,12,"ffad6d")
			box(p.x+8,p.y+12,8,r.size.y-12,"c67c6e")
		elif b.id < 160 or b.id in [188,193]:
			draw_rect(r,Color("873e42"))
			draw_rect(r.grow(-3),Color("ffb334"))
			label_at(p.x+11,p.y+23,"?",20)
		else:
			draw_rect(r,Color("995250"))
			box(p.x+6,p.y+16,8,6,"804453")
			box(p.x+20,p.y+24,6,4,"b86854")
			if b.id != 166:
				box(p.x,p.y,32,12,"399267")
				box(p.x,p.y,32,7,"85e260")
	for coin in coins:
		var q: Vector2 = coin + Vector2(0,sin(ticks*0.1+coin.x)*3)
		draw_circle(q,11,Color("ac5424"))
		draw_circle(q,9,Color("ffce38"))
		box(q.x-3,q.y-6,4,11,"fff9b0")
	box(level.bounds.x-80,246,5,300,"23344c")
	box(level.bounds.x-75,246,55,34,"ed4960")
	var x := roundf(feet.x)
	var y := roundf(feet.y)
	var stride := 3 if not floor_contact or (absf(speed.x)>0.1 and ticks%14<7) else 0
	box(x-10-stride,y-5,9,5,"182641")
	box(x+1+stride,y-5,9,5,"182641")
	box(x-10,y-17,20,13,"23344c")
	box(x-9,y-15,18,9,"ec5051")
	box(x-12,y-30,24,17,"182641")
	box(x-10,y-28,20,12,"f4f4e9")
	box(x-7+facing*3,y-25,14,8,"183447")
	box(x+facing*5-2,y-24,4,5,"62ffed")
	box(x-4,y-34,8,5,"ffbc36")
	draw_set_transform(Vector2.ZERO)
	box(28,24,330,62,"172941")
	label_at(46,51,"INTRO RUN    /    %02d COINS    /    %.1fs" % [collected,ticks/65.0],16)
	box(46,65,292,5,"456079")
	box(46,65,292*feet.x/level.bounds.x,5,"74eed2")
	if ticks < 320:
		box(530,24,506,44,"172941")
		label_at(548,52,"MOVE   ← →       JUMP   × / Space       RUN   □ / Shift       R   Retry",15)
	if paused or won:
		box(0,0,W,600,"112339aa")
		box(300,204,466,170,"172941")
		label_at(345,266,"FINISH!" if won else "PAUSED",36,"74eed2")
		label_at(345,305,"%.2f seconds    •    %d coins" % [ticks/65.0,collected])
		label_at(345,344,"× / Space to replay" if won else "Options / Esc to resume     △ / R to retry",16)
