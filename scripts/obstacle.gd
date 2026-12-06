class_name NeonObstacle
extends Node2D
## Rintangan berbasis sprite "Warped City" (ansimuz, CC0):
## turret kecil, mobil, truk panjang, dan turret ganda.

enum Kind { TURRET, CAR, TRUCK, DOUBLE_TURRET }

const TURRET_FRAMES: Array[Texture2D] = [
	preload("res://assets/warped-city/enemies/turret-1.png"),
	preload("res://assets/warped-city/enemies/turret-2.png"),
	preload("res://assets/warped-city/enemies/turret-3.png"),
	preload("res://assets/warped-city/enemies/turret-4.png"),
	preload("res://assets/warped-city/enemies/turret-5.png"),
	preload("res://assets/warped-city/enemies/turret-6.png"),
]
const CAR_TEX := preload("res://assets/warped-city/vehicles/v-red.png")
const TRUCK_TEX := preload("res://assets/warped-city/vehicles/v-police.png")

var kind: Kind = Kind.TURRET
var anim_t := 0.0
var sprites: Array[Sprite2D] = []


func setup(k: Kind) -> void:
	kind = k
	match kind:
		Kind.TURRET:
			_add_sprite(TURRET_FRAMES[0], Vector2(-25.0, -46.0), 2.0)
		Kind.DOUBLE_TURRET:
			_add_sprite(TURRET_FRAMES[0], Vector2(-55.0, -46.0), 2.0)
			_add_sprite(TURRET_FRAMES[3], Vector2(5.0, -46.0), 2.0)
		Kind.CAR:
			_add_sprite(CAR_TEX, Vector2(-48.0, -61.0), 1.0)
		Kind.TRUCK:
			_add_sprite(TRUCK_TEX, Vector2(-81.5, -60.0), 1.0)


func _add_sprite(tex: Texture2D, offset: Vector2, s: float) -> void:
	var sp := Sprite2D.new()
	sp.texture = tex
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.centered = false
	sp.position = offset
	sp.scale = Vector2(s, s)
	add_child(sp)
	sprites.append(sp)


func _process(delta: float) -> void:
	if sprites.is_empty():
		return
	anim_t += delta
	var f := int(anim_t * 8.0) % TURRET_FRAMES.size()
	match kind:
		Kind.TURRET:
			sprites[0].texture = TURRET_FRAMES[f]
		Kind.DOUBLE_TURRET:
			sprites[0].texture = TURRET_FRAMES[f]
			sprites[1].texture = TURRET_FRAMES[(f + 3) % TURRET_FRAMES.size()]


func get_hitbox() -> Rect2:
	match kind:
		Kind.TURRET:
			return Rect2(position.x - 20.0, position.y - 44.0, 40.0, 44.0)
		Kind.DOUBLE_TURRET:
			return Rect2(position.x - 50.0, position.y - 44.0, 100.0, 44.0)
		Kind.CAR:
			return Rect2(position.x - 42.0, position.y - 54.0, 84.0, 54.0)
		Kind.TRUCK:
			return Rect2(position.x - 76.0, position.y - 56.0, 152.0, 56.0)
	return Rect2()
