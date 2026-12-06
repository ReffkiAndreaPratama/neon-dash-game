class_name NeonPowerup
extends Node2D
## Pickup langka: inti data yang memberi shield satu kali.
## Digambar sebagai orb neon yang berdenyut.

var t := 0.0


func _process(delta: float) -> void:
	t += delta
	queue_redraw()


func get_pickup_rect() -> Rect2:
	return Rect2(position.x - 18.0, position.y - 20.0, 36.0, 40.0)


func _draw() -> void:
	# inti energi berdenyut
	var pulse := 0.75 + 0.25 * sin(t * 5.0)
	var r := 12.0 + sin(t * 5.0) * 2.0
	for i in range(4, 0, -1):
		draw_circle(Vector2.ZERO, r * float(i) * 0.55, Color(0.25, 0.9, 1.0, 0.05))
	draw_circle(Vector2.ZERO, r, Color(0.25, 0.9, 1.0, 0.85 * pulse))
	draw_circle(Vector2.ZERO, r * 0.5, Color(0.85, 1.0, 1.0))
	# tanda plus di tengah
	draw_line(Vector2(-5, 0), Vector2(5, 0), Color(0.02, 0.15, 0.2), 2.5)
	draw_line(Vector2(0, -5), Vector2(0, 5), Color(0.02, 0.15, 0.2), 2.5)
	# orbit kecil
	var a := t * 3.0
	draw_circle(Vector2(cos(a), sin(a)) * (r + 6.0), 2.0, Color(0.6, 1.0, 1.0, 0.8))
	draw_circle(Vector2(cos(a + PI), sin(a + PI)) * (r + 6.0), 2.0, Color(0.6, 1.0, 1.0, 0.8))
