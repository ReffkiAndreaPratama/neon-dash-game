class_name NeonHud
extends CanvasLayer
## Semua UI: skor, judul, game over, pause, tombol pause/mute, dan efek layar.

signal pause_pressed
signal mute_pressed

var score_label: Label
var coin_label: Label
var title_root: Control
var play_root: Control
var over_root: Control
var pause_root: Control
var title_best: Label
var over_score: Label
var over_best: Label
var over_new_best: Label
var start_label: Label
var retry_label: Label
var flash_rect: ColorRect
var pulse_tween: Tween
var pause_button: Button
var mute_button: Button
var banner: Label
var banner_tween: Tween


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	_show_only(title_root)


func _build() -> void:
	var root := Control.new()
	root.name = "Root"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	# ---------- HUD saat bermain ----------
	play_root = _make_screen(root, "Play")
	var top := VBoxContainer.new()
	top.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	top.grow_horizontal = Control.GROW_DIRECTION_BOTH
	top.alignment = BoxContainer.ALIGNMENT_BEGIN
	top.add_theme_constant_override("separation", -8)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_root.add_child(top)

	score_label = _make_label("0", 46, Color("eaffff"), 10)
	top.add_child(score_label)
	coin_label = _make_label("◆ 0", 20, Color("ffd166"), 6)
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	coin_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	coin_label.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	coin_label.offset_left = -180.0
	coin_label.offset_right = -22.0
	coin_label.offset_top = 24.0
	coin_label.offset_bottom = 56.0
	play_root.add_child(coin_label)

	var top_left := HBoxContainer.new()
	top_left.position = Vector2(14.0, 16.0)
	top_left.add_theme_constant_override("separation", 8)
	top_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	play_root.add_child(top_left)
	pause_button = _make_icon_button("II")
	pause_button.pressed.connect(func() -> void: pause_pressed.emit())
	top_left.add_child(pause_button)
	mute_button = _make_icon_button("♪")
	mute_button.pressed.connect(func() -> void: mute_pressed.emit())
	top_left.add_child(mute_button)

	banner = _make_label("", 34, Color("ffd166"), 9)
	banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	banner.offset_top = 190.0
	banner.offset_bottom = 250.0
	banner.modulate.a = 0.0
	play_root.add_child(banner)

	# ---------- Layar judul ----------
	title_root = _make_screen(root, "Title")
	var title_box := _make_center_box(title_root)
	var title_neon := _make_label("NEON", 78, Color("22e8ff"), 12)
	title_box.add_child(title_neon)
	var title_dash := _make_label("DASH", 78, Color("ff2bd6"), 12)
	title_box.add_child(title_dash)
	title_box.add_child(_spacer(6))
	title_box.add_child(_make_label("tap to jump  ·  double jump", 19, Color("c9b8ff"), 5))
	title_box.add_child(_spacer(52))
	start_label = _make_label("TAP TO START", 28, Color("ffffff"), 8)
	title_box.add_child(start_label)
	title_best = _make_label("BEST 0", 19, Color("ffd166"), 6)
	title_box.add_child(title_best)

	# ---------- Layar game over ----------
	over_root = _make_screen(root, "Over")
	var over_box := _make_center_box(over_root)
	over_box.add_child(_make_label("GAME OVER", 46, Color("ff2e6e"), 10))
	over_score = _make_label("0", 76, Color("ffffff"), 12)
	over_box.add_child(over_score)
	over_new_best = _make_label("★ NEW BEST ★", 24, Color("ffd166"), 7)
	over_box.add_child(over_new_best)
	over_best = _make_label("BEST 0", 20, Color("c9b8ff"), 5)
	over_box.add_child(over_best)
	over_box.add_child(_spacer(30))
	retry_label = _make_label("TAP TO RETRY", 26, Color("ffffff"), 8)
	over_box.add_child(retry_label)

	# ---------- Layar pause ----------
	pause_root = _make_screen(root, "Pause")
	var pause_box := _make_center_box(pause_root)
	pause_box.add_child(_make_label("PAUSED", 44, Color("22e8ff"), 10))
	pause_box.add_child(_make_label("tap to resume", 20, Color("c9b8ff"), 5))

	# ---------- Kilatan layar ----------
	flash_rect = ColorRect.new()
	flash_rect.name = "Flash"
	flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash_rect.color = Color(1.0, 1.0, 1.0, 0.0)
	flash_rect.modulate.a = 0.0
	root.add_child(flash_rect)


# ------------------------------------------------------------------ helpers

func _make_screen(root: Control, screen_name: String) -> Control:
	var screen := Control.new()
	screen.name = screen_name
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(screen)
	return screen


func _make_center_box(screen: Control) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 8)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(box)
	return box


func _make_label(text: String, size: int, color: Color, outline := 8) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ls := LabelSettings.new()
	ls.font_size = size
	ls.font_color = color
	ls.outline_size = outline
	ls.outline_color = Color(0.03, 0.01, 0.08)
	ls.shadow_size = outline
	ls.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	ls.shadow_offset = Vector2(0.0, 4.0)
	l.label_settings = ls
	return l


func _spacer(h: float) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(0.0, h)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c


func _make_icon_button(glyph: String) -> Button:
	var b := Button.new()
	b.text = glyph
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(44.0, 44.0)
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color("c9b8ff"))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color("22e8ff"))
	return b


func _show_only(node: Control) -> void:
	for n in [title_root, play_root, over_root, pause_root]:
		n.visible = n == node


func _pulse(l: Label) -> void:
	_kill_pulse()
	pulse_tween = create_tween().set_loops()
	pulse_tween.tween_property(l, "modulate:a", 0.25, 0.55).set_trans(Tween.TRANS_SINE)
	pulse_tween.tween_property(l, "modulate:a", 1.0, 0.55).set_trans(Tween.TRANS_SINE)


func _kill_pulse() -> void:
	if pulse_tween != null and pulse_tween.is_valid():
		pulse_tween.kill()
	if start_label != null:
		start_label.modulate.a = 1.0
	if retry_label != null:
		retry_label.modulate.a = 1.0


# ------------------------------------------------------------------ public

func show_title(best: int) -> void:
	_show_only(title_root)
	title_best.text = "BEST %d" % best
	_pulse(start_label)


func show_play() -> void:
	_kill_pulse()
	_show_only(play_root)


func show_game_over(final_score: int, best: int, new_best: bool) -> void:
	_kill_pulse()
	_show_only(over_root)
	over_score.text = str(final_score)
	over_best.text = "BEST %d" % best
	over_new_best.visible = new_best
	_pulse(retry_label)


func show_pause() -> void:
	_show_only(pause_root)


func hide_pause() -> void:
	pause_root.visible = false
	play_root.visible = true


func set_score(v: int) -> void:
	score_label.text = str(v)


func set_coins(v: int, multiplier := 1) -> void:
	if multiplier > 1:
		coin_label.text = "◆ %d  x%d" % [v, multiplier]
	else:
		coin_label.text = "◆ %d" % v


func set_mute_icon(muted: bool) -> void:
	if mute_button == null:
		return
	mute_button.text = "♪" if not muted else "×"
	mute_button.modulate = Color(1.0, 1.0, 1.0, 0.45) if muted else Color.WHITE


func show_banner(text: String, color: Color) -> void:
	banner.text = text
	banner.label_settings.font_color = color
	banner.modulate.a = 1.0
	banner.scale = Vector2.ONE
	if banner_tween != null and banner_tween.is_valid():
		banner_tween.kill()
	banner_tween = create_tween()
	banner_tween.tween_interval(0.6)
	banner_tween.tween_property(banner, "modulate:a", 0.0, 0.45).set_ease(Tween.EASE_IN)


func flash(c: Color) -> void:
	flash_rect.color = c
	flash_rect.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_property(flash_rect, "modulate:a", 0.0, 0.5).set_ease(Tween.EASE_OUT)
