class_name NeonCoin
extends Node2D
## Kristal energi yang bisa diambil untuk menambah skor.
## Sprite proyektil neon dari paket "Warped City" (ansimuz, CC0), diberi warna emas.

const FRAMES: Array[Texture2D] = [
	preload("res://assets/warped-city/fx/shot-1.png"),
	preload("res://assets/warped-city/fx/shot-2.png"),
	preload("res://assets/warped-city/fx/shot-3.png"),
]

var t := 0.0
var sprite: Sprite2D


func _ready() -> void:
	sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture = FRAMES[0]
	sprite.scale = Vector2(2.0, 2.0)
	sprite.modulate = Color("ffd166")
	add_child(sprite)


func _process(delta: float) -> void:
	t += delta
	sprite.texture = FRAMES[int(t * 10.0) % FRAMES.size()]
	sprite.position.y = sin(t * 5.0) * 4.0
	var pulse := 0.85 + 0.15 * sin(t * 6.0)
	sprite.modulate = Color(1.0 * pulse, 0.82 * pulse, 0.4 * pulse)
	queue_redraw()


func get_pickup_rect() -> Rect2:
	return Rect2(position.x - 15.0, position.y - 17.0, 30.0, 34.0)


func _draw() -> void:
	# halo lembut di belakang kristal
	var r := 14.0 + sin(t * 6.0) * 2.0
	for i in range(3, 0, -1):
		draw_circle(Vector2.ZERO, r * float(i) * 0.6, Color(1.0, 0.82, 0.4, 0.04))
