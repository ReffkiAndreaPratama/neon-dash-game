extends Node2D
## Neon Dash - endless runner arcade bertema synthwave.
## Tap / spasi untuk lompat, tap lagi di udara untuk double jump.

const GROUND_Y := 640.0
const BASE_SPEED := 330.0
const MAX_SPEED := 900.0
const SPEED_GAIN := 7.0
const SAVE_PATH := "user://neon_dash.cfg"

const BackgroundScript := preload("res://scripts/background.gd")
const PlayerScript := preload("res://scripts/player.gd")
const ObstacleScript := preload("res://scripts/obstacle.gd")
const CoinScript := preload("res://scripts/coin.gd")
const PowerupScript := preload("res://scripts/powerup.gd")
const HudScript := preload("res://scripts/hud.gd")
const SfxScript := preload("res://scripts/sfx.gd")

const DRONE_FRAMES: Array[Texture2D] = [
	preload("res://assets/warped-city/enemies/drone-1.png"),
	preload("res://assets/warped-city/enemies/drone-2.png"),
	preload("res://assets/warped-city/enemies/drone-3.png"),
	preload("res://assets/warped-city/enemies/drone-4.png"),
]
const EXPLOSION_FRAMES: Array[Texture2D] = [
	preload("res://assets/warped-city/enemies/enemy-explosion-1.png"),
	preload("res://assets/warped-city/enemies/enemy-explosion-2.png"),
	preload("res://assets/warped-city/enemies/enemy-explosion-3.png"),
	preload("res://assets/warped-city/enemies/enemy-explosion-4.png"),
	preload("res://assets/warped-city/enemies/enemy-explosion-5.png"),
	preload("res://assets/warped-city/enemies/enemy-explosion-6.png"),
]

enum State { TITLE, PLAYING, DEAD, PAUSED }

var state: State = State.TITLE
var score := 0.0
var coins := 0
var best := 0
var speed := BASE_SPEED
var elapsed := 0.0
var spawn_timer := 1.2
var retry_lock := 0.0
var shake := 0.0
var demo := false
var demo_dumb := false
var demo_timer := 0.0
var drone_timer := 2.0
var rng := RandomNumberGenerator.new()
var particle_tex: Texture2D

var background
var decor: Node2D
var world: Node2D
var player
var hud
var sfx
var obstacles: Array = []
var coin_nodes: Array = []
var powerups: Array = []
var coin_combo := 0
var coin_combo_timer := 0.0
var next_milestone := 250
var muted := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	rng.randomize()
	var args := OS.get_cmdline_user_args()
	if "--demo" in args:
		demo = true
		rng.seed = 12345
	elif "--demo-die" in args:
		demo = true
		demo_dumb = true
		rng.seed = 12345

	particle_tex = _make_particle_texture()

	background = BackgroundScript.new()
	add_child(background)
	background.speed = 40.0

	decor = Node2D.new()
	decor.name = "Decor"
	add_child(decor)

	world = Node2D.new()
	world.name = "World"
	add_child(world)

	player = PlayerScript.new()
	player.ground_y = GROUND_Y
	world.add_child(player)
	player.jumped.connect(_on_player_jump)
	player.double_jumped.connect(_on_player_double_jump)
	player.landed.connect(_on_player_land)

	hud = HudScript.new()
	add_child(hud)
	hud.pause_pressed.connect(_pause)
	hud.mute_pressed.connect(_toggle_mute)

	sfx = SfxScript.new()
	add_child(sfx)

	best = _load_best()
	hud.show_title(best)


func _process(delta: float) -> void:
	if demo:
		_demo_tick(delta)
	match state:
		State.TITLE:
			background.speed = 40.0
			_tick_decor(delta)
		State.PLAYING:
			_tick_play(delta)
			_tick_decor(delta)
		State.DEAD:
			retry_lock = maxf(retry_lock - delta, 0.0)
			background.speed = maxf(background.speed - delta * 200.0, 0.0)
	_update_shake(delta)


func _tick_decor(delta: float) -> void:
	drone_timer -= delta
	if drone_timer <= 0.0:
		drone_timer = rng.randf_range(2.5, 5.0)
		_spawn_drone()


func _spawn_drone() -> void:
	var drone := AnimatedSprite2D.new()
	var sf := SpriteFrames.new()
	for tex in DRONE_FRAMES:
		sf.add_frame("default", tex)
	sf.set_animation_speed("default", 12.0)
	drone.sprite_frames = sf
	drone.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	drone.position = Vector2(540.0, rng.randf_range(260.0, 430.0))
	drone.play("default")
	decor.add_child(drone)
	var tw := create_tween()
	tw.tween_property(drone, "position:x", -100.0, rng.randf_range(9.0, 14.0))
	tw.tween_callback(drone.queue_free)


func _tick_play(delta: float) -> void:
	elapsed += delta
	speed = minf(BASE_SPEED + elapsed * SPEED_GAIN, MAX_SPEED)
	background.speed = speed
	score += delta * speed * 0.1
	hud.set_score(int(score))

	spawn_timer -= delta
	if spawn_timer <= 0.0:
		_spawn_pattern()

	for o in obstacles:
		o.position.x -= speed * delta
	for c in coin_nodes:
		c.position.x -= speed * delta
	for p in powerups:
		p.position.x -= speed * delta

	coin_combo_timer -= delta
	if coin_combo_timer <= 0.0 and coin_combo > 0:
		coin_combo = 0
		hud.set_coins(coins, 1)

	if int(score) >= next_milestone:
		next_milestone += 250
		hud.show_banner("SPEED UP!", Color("22e8ff"))
		sfx.play("speed")

	var ph: Rect2 = player.get_hitbox()
	for o in obstacles.duplicate():
		if ph.intersects(o.get_hitbox()):
			if player.absorb_hit():
				_break_obstacle(o)
			else:
				_die()
				return

	for c in coin_nodes.duplicate():
		if ph.intersects(c.get_pickup_rect()):
			_collect_coin(c)

	for p in powerups.duplicate():
		if ph.intersects(p.get_pickup_rect()):
			_collect_powerup(p)

	for o in obstacles.duplicate():
		if o.position.x < -100.0:
			obstacles.erase(o)
			o.queue_free()
	for c in coin_nodes.duplicate():
		if c.position.x < -40.0:
			coin_nodes.erase(c)
			c.queue_free()
	for p in powerups.duplicate():
		if p.position.x < -60.0:
			powerups.erase(p)
			p.queue_free()


# ------------------------------------------------------------------ spawn

func _spawn_pattern() -> void:
	var x := 560.0
	var roll := rng.randf()
	if roll < 0.40:
		_spawn_obstacle(ObstacleScript.Kind.TURRET, x)
	elif roll < 0.62:
		_spawn_obstacle(ObstacleScript.Kind.CAR, x)
	elif roll < 0.78:
		_spawn_obstacle(ObstacleScript.Kind.DOUBLE_TURRET, x)
	elif roll < 0.90:
		_spawn_obstacle(ObstacleScript.Kind.TRUCK, x)
	else:
		_spawn_obstacle(ObstacleScript.Kind.TURRET, x)
		_spawn_obstacle(ObstacleScript.Kind.TURRET, x + 70.0)

	if rng.randf() < 0.7:
		_spawn_coin_arc(x)

	if rng.randf() < 0.08:
		_spawn_powerup(x + 180.0)

	# jarak aman: harus lebih jauh dari jarak lompat pemain
	var min_gap := speed * 0.75 + 150.0
	spawn_timer = min_gap / speed + rng.randf_range(0.0, 0.4)


func _spawn_obstacle(kind: int, x: float) -> void:
	var o = ObstacleScript.new()
	o.position = Vector2(x, GROUND_Y)
	world.add_child(o)
	o.setup(kind)
	obstacles.append(o)


func _spawn_coin_arc(x: float) -> void:
	var n := rng.randi_range(3, 5)
	var base_y := GROUND_Y - rng.randf_range(70.0, 105.0)
	for i in n:
		var t := float(i) / float(maxi(n - 1, 1))
		var c = CoinScript.new()
		c.position = Vector2(x + float(i) * 38.0, base_y - sin(t * PI) * 40.0)
		world.add_child(c)
		coin_nodes.append(c)


func _spawn_powerup(x: float) -> void:
	var p = PowerupScript.new()
	p.position = Vector2(x, GROUND_Y - rng.randf_range(90.0, 150.0))
	world.add_child(p)
	powerups.append(p)


# ------------------------------------------------------------------ events

func _collect_coin(c) -> void:
	coin_nodes.erase(c)
	coins += 1
	coin_combo += 1
	coin_combo_timer = 2.0
	var mult := mini(coin_combo, 5)
	score += 10.0 * mult
	hud.set_coins(coins, mult)
	sfx.play("coin")
	_burst(c.position, Color("ffd166"), 10, 190)
	_float_text(c.position, "+%d" % (10 * mult), Color("ffd166") if mult == 1 else Color("22e8ff"))
	c.queue_free()


func _collect_powerup(p) -> void:
	powerups.erase(p)
	player.activate_shield()
	sfx.play("shield")
	_burst(p.position, Color(0.3, 0.95, 1.0), 20, 260)
	_float_text(p.position, "SHIELD", Color("22e8ff"))
	p.queue_free()


func _break_obstacle(o) -> void:
	obstacles.erase(o)
	_spawn_explosion(o.position + Vector2(0.0, -20.0))
	_burst(o.position + Vector2(0.0, -20.0), Color(0.3, 0.95, 1.0), 18, 300)
	sfx.play("shield_break")
	shake = maxf(shake, 6.0)
	o.queue_free()


func _die() -> void:
	if state != State.PLAYING:
		return
	state = State.DEAD
	retry_lock = 1.1
	player.die()
	sfx.play("hit")
	shake = 15.0
	hud.flash(Color(1.0, 0.3, 0.6, 0.55))
	_burst(player.position + Vector2(0.0, -20.0), Color(1.0, 0.35, 0.55), 30, 380)
	_burst(player.position + Vector2(0.0, -20.0), Color(0.4, 0.95, 1.0), 16, 240)
	_spawn_explosion(player.position + Vector2(0.0, -30.0))
	var final_score := int(score)
	var new_best := final_score > best
	if new_best:
		best = final_score
		_save_best()
	await get_tree().create_timer(0.55).timeout
	if state != State.DEAD:
		return
	hud.show_game_over(final_score, best, new_best)
	sfx.play("best" if new_best else "over")


func _on_player_jump() -> void:
	if state != State.PLAYING:
		return
	sfx.play("jump")
	_burst(player.position, Color(0.25, 0.85, 1.0), 6, 120)
	shake = maxf(shake, 1.5)


func _on_player_double_jump() -> void:
	if state != State.PLAYING:
		return
	sfx.play("double")
	_burst(player.position + Vector2(0.0, -20.0), Color(0.5, 0.95, 1.0), 12, 200)
	shake = maxf(shake, 2.5)


func _on_player_land(impact: float) -> void:
	if state != State.PLAYING:
		return
	if impact > 0.2:
		_burst(player.position, Color(0.7, 0.75, 0.9), int(4 + impact * 8.0), 80.0 + impact * 120.0)
		shake = maxf(shake, impact * 4.0)


# ------------------------------------------------------------------ flow

func start_game() -> void:
	get_tree().paused = false
	for o in obstacles:
		o.queue_free()
	obstacles.clear()
	for c in coin_nodes:
		c.queue_free()
	coin_nodes.clear()
	for p in powerups:
		p.queue_free()
	powerups.clear()
	score = 0.0
	coins = 0
	coin_combo = 0
	coin_combo_timer = 0.0
	next_milestone = 250
	speed = BASE_SPEED
	elapsed = 0.0
	spawn_timer = 0.9
	retry_lock = 0.0
	shake = 0.0
	position = Vector2.ZERO
	background.speed = BASE_SPEED
	state = State.PLAYING
	player.reset()
	hud.show_play()
	hud.set_score(0)
	hud.set_coins(0, 1)
	sfx.play_music()
	sfx.play("start")


func _toggle_mute() -> void:
	muted = not muted
	AudioServer.set_bus_mute(0, muted)
	hud.set_mute_icon(muted)


func _pause() -> void:
	if state != State.PLAYING:
		return
	state = State.PAUSED
	get_tree().paused = true
	hud.show_pause()


func _resume() -> void:
	if state != State.PAUSED:
		return
	get_tree().paused = false
	state = State.PLAYING
	hud.hide_pause()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not demo:
		if state == State.PLAYING:
			_pause()


# ------------------------------------------------------------------ input

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var key := event as InputEventKey
		if key.echo:
			return
		if key.pressed and (key.keycode == KEY_SPACE or key.keycode == KEY_ENTER or key.keycode == KEY_UP or key.keycode == KEY_W):
			_handle_press()
			get_viewport().set_input_as_handled()
		elif not key.pressed and (key.keycode == KEY_SPACE or key.keycode == KEY_UP or key.keycode == KEY_W):
			_handle_release()
		elif key.pressed and (key.keycode == KEY_P or key.keycode == KEY_ESCAPE):
			if state == State.PLAYING:
				_pause()
			elif state == State.PAUSED:
				_resume()
		elif key.pressed and key.keycode == KEY_M:
			_toggle_mute()
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_handle_press()
			else:
				_handle_release()
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			_handle_press()
		else:
			_handle_release()


func _handle_press() -> void:
	match state:
		State.TITLE:
			start_game()
		State.PLAYING:
			player.jump()
		State.DEAD:
			if retry_lock <= 0.0:
				start_game()
		State.PAUSED:
			_resume()


func _handle_release() -> void:
	if state == State.PLAYING:
		player.release_jump()


# ------------------------------------------------------------------ juice

func _make_particle_texture() -> Texture2D:
	var img := Image.create(6, 6, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 1.0, 1.0, 1.0))
	return ImageTexture.create_from_image(img)


func _burst(pos: Vector2, color: Color, amount: int, vel: float) -> void:
	var p := CPUParticles2D.new()
	p.texture = particle_tex
	p.one_shot = true
	p.amount = amount
	p.lifetime = 0.5
	p.explosiveness = 1.0
	p.direction = Vector2(0.0, -1.0)
	p.spread = 180.0
	p.initial_velocity_min = vel * 0.4
	p.initial_velocity_max = vel
	p.gravity = Vector2(0.0, 420.0)
	p.scale_amount_min = 1.0
	p.scale_amount_max = 2.5
	p.color = color
	p.position = pos
	world.add_child(p)
	p.emitting = true
	var life: float = p.lifetime
	get_tree().create_timer(life + 0.3).timeout.connect(p.queue_free)


func _spawn_explosion(pos: Vector2) -> void:
	var boom := AnimatedSprite2D.new()
	var sf := SpriteFrames.new()
	for tex in EXPLOSION_FRAMES:
		sf.add_frame("default", tex)
	sf.set_animation_speed("default", 16.0)
	boom.sprite_frames = sf
	boom.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	boom.position = pos
	boom.play("default")
	world.add_child(boom)
	boom.animation_finished.connect(boom.queue_free)


func _float_text(pos: Vector2, text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	var ls := LabelSettings.new()
	ls.font_size = 20
	ls.font_color = color
	ls.outline_size = 4
	ls.outline_color = Color(0.02, 0.01, 0.06)
	l.label_settings = ls
	l.position = pos - Vector2(18.0, 26.0)
	world.add_child(l)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 44.0, 0.6)
	tw.tween_property(l, "modulate:a", 0.0, 0.6)
	tw.chain().tween_callback(l.queue_free)


func _update_shake(delta: float) -> void:
	if shake > 0.05:
		shake = lerpf(shake, 0.0, clampf(delta * 9.0, 0.0, 1.0))
		position = Vector2(rng.randf_range(-shake, shake), rng.randf_range(-shake, shake))
	else:
		shake = 0.0
		position = Vector2.ZERO


# ------------------------------------------------------------------ save

func _load_best() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		return int(cfg.get_value("score", "best", 0))
	return 0


func _save_best() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("score", "best", best)
	cfg.save(SAVE_PATH)


# ------------------------------------------------------------------ demo bot

func _demo_tick(delta: float) -> void:
	match state:
		State.TITLE:
			demo_timer += delta
			if demo_timer > 1.2:
				start_game()
		State.PLAYING:
			if demo_dumb:
				return
			var target = _nearest_obstacle()
			if target == null:
				return
			var hb: Rect2 = target.get_hitbox()
			var dx: float = hb.position.x - (player.position.x + 12.0)
			var time_to_impact := dx / maxf(speed, 1.0)
			if player.on_floor:
				if time_to_impact < 0.20:
					player.jump()
			elif player.jumps_left > 0:
				var need_double: bool = hb.size.y > 80.0 or player.vy > 150.0
				if time_to_impact < 0.10 and need_double:
					player.jump()
		State.DEAD:
			if retry_lock <= 0.0:
				start_game()


func _nearest_obstacle():
	var best_d := 1e9
	var result = null
	for o in obstacles:
		var hb: Rect2 = o.get_hitbox()
		var d: float = hb.position.x - player.position.x
		if d > -hb.size.x - 24.0 and d < best_d:
			best_d = d
			result = o
	return result









