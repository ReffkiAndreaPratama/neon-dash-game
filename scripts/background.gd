class_name NeonBackground
extends Node2D
## Latar synthwave dengan parallax pixel-art dari paket "Warped City" (ansimuz, CC0),
## ditambah langit gradasi, matahari bergaris, dan grid lantai neon.

const W := 480.0
const H := 800.0
const HORIZON := 640.0

const SKY_TOP := Color("060312")
const SKY_BOTTOM := Color("3a0a4f")
const GRID_COLOR := Color("ff2bd6")
const HORIZON_COLOR := Color("22e8ff")
const SUN_TOP := Color("ffd166")
const SUN_MID := Color("ff5e87")
const SUN_BOTTOM := Color("b22bff")

const SKYLINE_A := preload("res://assets/warped-city/bg/skyline-a.png")
const SKYLINE_B := preload("res://assets/warped-city/bg/skyline-b.png")
const BUILDINGS := preload("res://assets/warped-city/bg/buildings-bg.png")
const NEAR_BUILDINGS := preload("res://assets/warped-city/bg/near-buildings-bg.png")

var speed := 0.0
var scroll := 0.0
var time := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func _process(delta: float) -> void:
	time += delta
	scroll += speed * delta
	queue_redraw()


func _draw() -> void:
	_draw_sky()
	_draw_stars()
	_draw_sun()
	# parallax: jauh -> dekat
	_draw_layer(SKYLINE_A, HORIZON - 218.0, 0.06)
	_draw_layer(SKYLINE_B, HORIZON - 200.0, 0.12)
	_draw_layer(BUILDINGS, HORIZON - 118.0, 0.3)
	_draw_layer(NEAR_BUILDINGS, HORIZON - 196.0, 0.6)
	_draw_floor()
	_draw_horizon()


func _draw_layer(tex: Texture2D, y: float, factor: float) -> void:
	var w := float(tex.get_width())
	var off := fposmod(scroll * factor, w)
	var x := -off
	while x < W:
		draw_texture(tex, Vector2(round(x), round(y)))
		x += w


func _draw_sky() -> void:
	var bands := 32
	for i in bands:
		var t := float(i) / float(bands)
		var c := SKY_TOP.lerp(SKY_BOTTOM, pow(t, 1.8))
		draw_rect(Rect2(0.0, HORIZON * t, W, HORIZON / float(bands) + 1.0), c)


func _draw_stars() -> void:
	for i in 48:
		var x := fposmod(float(i) * 137.51, W)
		var y := fposmod(float(i) * 83.17, HORIZON * 0.55)
		var tw := 0.3 + 0.7 * absf(sin(time * 1.1 + float(i) * 1.7))
		var r := 0.7 + float(i % 3) * 0.5
		draw_circle(Vector2(x, y), r, Color(0.8, 0.88, 1.0, tw * 0.65))


func _draw_sun() -> void:
	var center := Vector2(W * 0.5, HORIZON - 40.0)
	var radius := 118.0
	var step := 4.0
	var y := -radius
	while y < 0.0:
		var half := sqrt(maxf(radius * radius - y * y, 0.0))
		var t := (y + radius) / radius
		var c := SUN_TOP.lerp(SUN_MID, t * 1.2)
		c.a = 0.92
		draw_line(center + Vector2(-half, y), center + Vector2(half, y), c, step + 0.5)
		y += step
	y = 0.0
	while y < radius:
		var half := sqrt(maxf(radius * radius - y * y, 0.0))
		var t := y / radius
		var gap := t * 14.0
		var phase := fposmod(y + time * 8.0, 16.0)
		if phase > gap:
			var c := SUN_MID.lerp(SUN_BOTTOM, t)
			c.a = (1.0 - t) * 0.85
			draw_line(center + Vector2(-half, y), center + Vector2(half, y), c, step + 0.5)
		y += step


func _draw_floor() -> void:
	draw_rect(Rect2(0.0, HORIZON, W, H - HORIZON), Color("080414"))
	var floor_h := H - HORIZON
	for i in range(-7, 8):
		var bx := W * 0.5 + float(i) * 76.0
		draw_line(Vector2(W * 0.5, HORIZON), Vector2(bx, H), Color(GRID_COLOR, 0.30), 1.6)
	var count := 14
	for i in count:
		var z := fposmod(float(i) / float(count) + scroll * 0.0012, 1.0)
		var y := HORIZON + z * z * floor_h
		draw_line(Vector2(0.0, y), Vector2(W, y), Color(GRID_COLOR, 0.55 * z), 1.0 + z * 2.0)


func _draw_horizon() -> void:
	for i in range(4, 0, -1):
		draw_line(Vector2(0.0, HORIZON), Vector2(W, HORIZON), Color(HORIZON_COLOR, 0.07 / float(i)), 2.0 + float(i) * 4.0)
	draw_line(Vector2(0.0, HORIZON), Vector2(W, HORIZON), HORIZON_COLOR, 2.5)
