class_name NeonPlayer
extends Node2D
## Karakter pemain (sprite "Warped City" oleh ansimuz, CC0): lari otomatis,
## lompat (tap) dan double jump.

signal jumped
signal double_jumped
signal landed(impact: float)
signal died

const GRAVITY := 2600.0
const JUMP_VELOCITY := -980.0
const DOUBLE_JUMP_VELOCITY := -830.0
const MAX_FALL := 1900.0
const RUN_FPS := 14.0
const TRAIL_LIFE := 0.26

const RUN_FRAMES: Array[Texture2D] = [
	preload("res://assets/warped-city/player/run-1.png"),
	preload("res://assets/warped-city/player/run-2.png"),
	preload("res://assets/warped-city/player/run-3.png"),
	preload("res://assets/warped-city/player/run-4.png"),
	preload("res://assets/warped-city/player/run-5.png"),
	preload("res://assets/warped-city/player/run-6.png"),
	preload("res://assets/warped-city/player/run-7.png"),
	preload("res://assets/warped-city/player/run-8.png"),
]
const JUMP_FRAMES: Array[Texture2D] = [
	preload("res://assets/warped-city/player/jump-1.png"),
	preload("res://assets/warped-city/player/jump-2.png"),
	preload("res://assets/warped-city/player/jump-3.png"),
	preload("res://assets/warped-city/player/jump-4.png"),
]
const IDLE_FRAMES: Array[Texture2D] = [
	preload("res://assets/warped-city/player/idle-1.png"),
	preload("res://assets/warped-city/player/idle-2.png"),
	preload("res://assets/warped-city/player/idle-3.png"),
	preload("res://assets/warped-city/player/idle-4.png"),
]
const HURT_TEX := preload("res://assets/warped-city/player/hurt.png")

var ground_y := 640.0
var vy := 0.0
var on_floor := true
var jumps_left := 2
var alive := true
var shield := false
var invuln := 0.0
var squash := Vector2.ONE
var trail: Array[Dictionary] = []
var trail_timer := 0.0
var anim_time := 0.0
var spin := 0.0
var sprite: Sprite2D
var visual: Node2D


func _ready() -> void:
	visual = Node2D.new()
	add_child(visual)
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	sprite.texture = IDLE_FRAMES[0]
	sprite.position = Vector2(-35.5, -67.0)
	visual.add_child(sprite)
	position = Vector2(110.0, ground_y)


func reset() -> void:
	position = Vector2(110.0, ground_y)
	rotation = 0.0
	visible = true
	vy = 0.0
	on_floor = true
	jumps_left = 2
	alive = true
	shield = false
	invuln = 0.0
	squash = Vector2.ONE
	trail.clear()
	trail_timer = 0.0
	anim_time = 0.0
	spin = 0.0
	sprite.texture = IDLE_FRAMES[0]
	sprite.modulate = Color.WHITE


func _physics_process(delta: float) -> void:
	if not alive:
		spin += delta * 9.0
		rotation = spin
		vy = minf(vy + GRAVITY * delta, MAX_FALL)
		position.y += vy * delta
		return

	anim_time += delta
	vy = minf(vy + GRAVITY * delta, MAX_FALL)
	position.y += vy * delta
	if position.y >= ground_y:
		if not on_floor:
			var impact := clampf(vy / MAX_FALL, 0.0, 1.0)
			landed.emit(impact)
			squash = Vector2(1.0 + 0.35 * impact, 1.0 - 0.35 * impact)
		position.y = ground_y
		vy = 0.0
		on_floor = true
		jumps_left = 2
	else:
		on_floor = false

	squash = squash.lerp(Vector2.ONE, clampf(delta * 12.0, 0.0, 1.0))
	visual.scale = squash

	if invuln > 0.0:
		invuln = maxf(invuln - delta, 0.0)
		visual.modulate.a = 0.35 if int(invuln * 18.0) % 2 == 0 else 1.0
	else:
		visual.modulate.a = 1.0

	trail_timer -= delta
	if trail_timer <= 0.0:
		trail_timer = 0.04
		trail.append({"pos": position + Vector2(0.0, -34.0), "life": TRAIL_LIFE})
	for t in trail:
		t.life -= delta
	while not trail.is_empty() and trail[0].life <= 0.0:
		trail.pop_front()

	_update_animation()
	queue_redraw()


func _update_animation() -> void:
	if on_floor:
		var frame := int(anim_time * RUN_FPS) % RUN_FRAMES.size()
		sprite.texture = RUN_FRAMES[frame]
	else:
		# naik: frame awal, turun: frame akhir
		var f := 0
		if vy > 250.0:
			f = 3
		elif vy > -150.0:
			f = 2
		elif vy > -600.0:
			f = 1
		sprite.texture = JUMP_FRAMES[f]


func jump() -> void:
	if not alive:
		return
	if on_floor:
		vy = JUMP_VELOCITY
		on_floor = false
		jumps_left = 1
		squash = Vector2(0.8, 1.2)
		jumped.emit()
	elif jumps_left > 0:
		vy = DOUBLE_JUMP_VELOCITY
		jumps_left -= 1
		squash = Vector2(0.86, 1.16)
		double_jumped.emit()


func release_jump() -> void:
	if vy < -350.0:
		vy *= 0.5


func activate_shield() -> void:
	shield = true
	invuln = maxf(invuln, 0.35)


func absorb_hit() -> bool:
	if invuln > 0.0:
		return true
	if shield:
		shield = false
		invuln = 1.0
		return true
	return false


func get_hitbox() -> Rect2:
	return Rect2(position.x - 12.0, position.y - 56.0, 24.0, 54.0)


func die() -> void:
	if not alive:
		return
	alive = false
	vy = -720.0
	jumps_left = 0
	sprite.texture = HURT_TEX
	sprite.modulate = Color(1.0, 0.6, 0.7)
	died.emit()


func _draw() -> void:
	if alive:
		var height := clampf((ground_y - position.y) / 220.0, 0.0, 1.0)
		draw_set_transform(Vector2(0.0, ground_y - position.y + 4.0), 0.0, Vector2(1.0, 0.22))
		draw_circle(Vector2.ZERO, 26.0 * (1.0 - height * 0.45), Color(0.02, 0.0, 0.08, 0.55))
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# jejak cahaya
	for t in trail:
		var a: float = clampf(float(t.life) / TRAIL_LIFE, 0.0, 1.0)
		var s := 22.0 * a
		draw_rect(Rect2(Vector2(t.pos) - Vector2(s, s) * 0.5, Vector2(s, s)), Color(0.15, 0.9, 1.0, a * 0.10))
	# gelembung shield
	if alive and shield:
		var r := 46.0 + sin(anim_time * 6.0) * 3.0
		draw_set_transform(Vector2(0.0, -34.0), 0.0, Vector2(1.0, 1.15))
		draw_circle(Vector2.ZERO, r, Color(0.25, 0.9, 1.0, 0.06))
		draw_arc(Vector2.ZERO, r, 0.0, TAU, 48, Color(0.25, 0.9, 1.0, 0.55), 2.0)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
