class_name NeonSfx
extends Node
## SFX prosedural: semua suara dibuat saat runtime, tanpa file audio.

const RATE := 22050
const MUSIC_BPM := 100.0

var _streams: Dictionary = {}
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _music_stream: AudioStreamWAV


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)

	_music = AudioStreamPlayer.new()
	_music.process_mode = Node.PROCESS_MODE_PAUSABLE
	_music.volume_db = -10.0
	add_child(_music)

	_streams["jump"] = _to_wav(_slide(420.0, 760.0, 0.12, "square", 0.30))
	_streams["double"] = _to_wav(_slide(620.0, 1080.0, 0.14, "square", 0.28))
	_streams["coin"] = _to_wav(_concat(_tone(988.0, 0.06, "sine", 0.32), _tone(1318.5, 0.11, "sine", 0.32)))
	_streams["hit"] = _to_wav(_hit())
	_streams["start"] = _to_wav(_arp([523.25, 659.25, 783.99], 0.07))
	_streams["best"] = _to_wav(_arp([523.25, 659.25, 783.99, 1046.5], 0.08))
	_streams["over"] = _to_wav(_arp([392.0, 311.13, 233.08], 0.12))
	_streams["speed"] = _to_wav(_arp([659.25, 880.0], 0.055))
	_streams["shield"] = _to_wav(_arp([523.25, 783.99, 1046.5], 0.055))
	_streams["shield_break"] = _to_wav(_concat(_tone(320.0, 0.07, "square", 0.22), _tone(180.0, 0.12, "square", 0.22)))


func play(sound: String) -> void:
	if not _streams.has(sound) or _players.is_empty():
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = _streams[sound]
	p.play()


func play_music() -> void:
	if _music == null or _music.playing:
		return
	if _music_stream == null:
		_music_stream = _make_music_loop()
	_music.stream = _music_stream
	_music.play()


# ------------------------------------------------------------- generators

func _tone(freq: float, dur: float, wave: String, vol: float, decay := 6.0) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / float(n)
		phase += TAU * freq / float(RATE)
		var s := sin(phase) if wave == "sine" else (1.0 if sin(phase) >= 0.0 else -1.0)
		out[i] = s * exp(-decay * t) * (1.0 - t) * vol
	return out


func _slide(f0: float, f1: float, dur: float, wave: String, vol: float) -> PackedFloat32Array:
	var n := int(dur * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / float(n)
		var f := lerpf(f0, f1, t)
		phase += TAU * f / float(RATE)
		var s := sin(phase) if wave == "sine" else (1.0 if sin(phase) >= 0.0 else -1.0)
		out[i] = s * exp(-4.0 * t) * (1.0 - t) * vol
	return out


func _arp(freqs: Array, note_dur: float) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	for f in freqs:
		out.append_array(_tone(float(f), note_dur, "square", 0.16, 5.0))
	return out


func _hit() -> PackedFloat32Array:
	var n := int(0.4 * RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in n:
		var t := float(i) / float(n)
		var f := lerpf(220.0, 50.0, t)
		phase += TAU * f / float(RATE)
		var saw := 2.0 * fposmod(phase / TAU, 1.0) - 1.0
		var noise := rng.randf_range(-1.0, 1.0) * exp(-12.0 * t) * 0.5
		out[i] = (saw * exp(-3.5 * t) + noise) * 0.35
	return out


func _concat(a: PackedFloat32Array, b: PackedFloat32Array) -> PackedFloat32Array:
	var out := a.duplicate()
	out.append_array(b)
	return out


# ------------------------------------------------------------- music loop

func _make_music_loop() -> AudioStreamWAV:
	var beat := 60.0 / MUSIC_BPM
	var bars := 4
	var total := int(beat * 4.0 * bars * float(RATE))
	var buf := PackedFloat32Array()
	buf.resize(total)
	var roots := [55.0, 43.65, 65.41, 49.0] # A1 F1 C2 G1
	var triads := [
		[220.0, 261.63, 329.63], # Am
		[174.61, 220.0, 261.63], # F
		[261.63, 329.63, 392.0], # C
		[196.0, 246.94, 293.66], # G
	]
	for bar in bars:
		var bar_t := float(bar) * 4.0 * beat
		var root: float = roots[bar]
		var triad: Array = triads[bar]
		# bass oktaf
		for i in 8:
			var f := root * (2.0 if i == 2 or i == 6 else 1.0)
			_mix_note(buf, bar_t + float(i) * 0.5 * beat, 0.55 * beat, f, "saw", 0.13, 4.5)
		# pad akor
		for n in triad:
			_mix_pad(buf, bar_t, 4.0 * beat, float(n), 0.04)
		# arpeggio
		for i in 8:
			var f: float = float(triad[i % triad.size()]) * 2.0
			_mix_note(buf, bar_t + (float(i) + 0.5) * 0.5 * beat, 0.4 * beat, f, "square", 0.028, 6.0)
	# normalisasi lembut supaya tidak clipping
	var peak := 0.0
	for s in buf:
		peak = maxf(peak, absf(s))
	if peak > 0.9:
		var k := 0.9 / peak
		for i in buf.size():
			buf[i] *= k
	var w := _to_wav(buf)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = total
	return w


func _mix_note(buf: PackedFloat32Array, t0: float, dur: float, freq: float, wave: String, vol: float, decay: float) -> void:
	var start := int(t0 * float(RATE))
	var n := int(dur * float(RATE))
	var phase := 0.0
	for i in n:
		var idx := start + i
		if idx < 0 or idx >= buf.size():
			continue
		var t := float(i) / float(n)
		phase += TAU * freq / float(RATE)
		var s := sin(phase) if wave == "sine" else (1.0 if sin(phase) >= 0.0 else -1.0)
		buf[idx] += s * exp(-decay * t) * (1.0 - t) * vol


func _mix_pad(buf: PackedFloat32Array, t0: float, dur: float, freq: float, vol: float) -> void:
	var start := int(t0 * float(RATE))
	var n := int(dur * float(RATE))
	var attack := int(0.25 * float(RATE))
	var phase := 0.0
	for i in n:
		var idx := start + i
		if idx < 0 or idx >= buf.size():
			continue
		var env := 1.0
		if i < attack:
			env = float(i) / float(attack)
		var tail := n - i
		if tail < attack:
			env *= float(tail) / float(attack)
		phase += TAU * freq / float(RATE)
		buf[idx] += (sin(phase) + 0.35 * sin(phase * 2.0)) * env * vol


func _to_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		bytes.encode_s16(i * 2, int(clampf(samples[i], -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = RATE
	w.stereo = false
	w.data = bytes
	return w
