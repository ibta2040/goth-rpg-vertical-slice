extends Node
## Sound synthesis helpers for the Sound autoload.
## Builds every sound at runtime as 16-bit mono AudioStreamWAV.

const SAMPLE_RATE: int = 22050

func _make_wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		var v: int = int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, v)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	else:
		wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	return wav

func _blank(duration: float) -> PackedFloat32Array:
	var buf := PackedFloat32Array()
	buf.resize(int(round(duration * SAMPLE_RATE)))
	buf.fill(0.0)
	return buf

func _add_tone(buf: PackedFloat32Array, start: float, dur: float, freq: float, amp: float, decay: float = 0.0, sweep_from: float = 0.0, sweep_to: float = 0.0) -> void:
	var sr: float = float(SAMPLE_RATE)
	var i0: int = int(start * sr)
	var n: int = max(1, int(dur * sr))
	var phase: float = 0.0
	for i in n:
		var idx: int = i0 + i
		if idx < 0 or idx >= buf.size():
			break
		var t: float = float(i) / sr
		var f: float = freq
		if sweep_from > 0.0 and sweep_to > 0.0:
			var k: float = float(i) / float(n)
			f = lerpf(sweep_from, sweep_to, k)
		phase += TAU * f / sr
		var env: float = 1.0
		if decay > 0.0:
			env = exp(-t * decay)
		env *= minf(1.0, t / 0.004)
		buf[idx] += sin(phase) * amp * env

func _add_noise(buf: PackedFloat32Array, rng: RandomNumberGenerator, start: float, dur: float, amp: float, decay: float = 0.0, lowpass: float = 0.0) -> void:
	var sr: float = float(SAMPLE_RATE)
	var i0: int = int(start * sr)
	var n: int = max(1, int(dur * sr))
	var y: float = 0.0
	for i in n:
		var idx: int = i0 + i
		if idx < 0 or idx >= buf.size():
			break
		var t: float = float(i) / sr
		var white: float = rng.randf_range(-1.0, 1.0)
		if lowpass > 0.0:
			y = lerpf(y, white, lowpass)
			white = y
		var env: float = 1.0
		if decay > 0.0:
			env = exp(-t * decay)
		env *= minf(1.0, t / 0.004)
		buf[idx] += white * amp * env

func _gen_city_ambient() -> PackedFloat32Array:
	# 2 s loop: low city hum and soft filtered noise.
	var buf := _blank(2.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1101
	_add_tone(buf, 0.0, 2.0, 55.0, 0.10, 0.0)
	_add_tone(buf, 0.0, 2.0, 110.0, 0.05, 0.0)
	_add_tone(buf, 0.0, 2.0, 165.0, 0.025, 0.0)
	_add_noise(buf, rng, 0.0, 2.0, 0.10, 0.0, 0.03)
	return buf

func _gen_night_wind() -> PackedFloat32Array:
	# 2 s loop: low wind with a darker drone.
	var buf := _blank(2.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 2202
	_add_tone(buf, 0.0, 2.0, 73.0, 0.08, 0.0)
	_add_tone(buf, 0.0, 2.0, 146.0, 0.035, 0.0)
	_add_noise(buf, rng, 0.0, 2.0, 0.20, 0.0, 0.06)
	_add_noise(buf, rng, 0.0, 2.0, 0.08, 0.0, 0.02)
	return buf

func _gen_footstep() -> PackedFloat32Array:
	# 0.06 s: short thump and a noise tap.
	var buf := _blank(0.06)
	var rng := RandomNumberGenerator.new()
	rng.seed = 3303
	_add_noise(buf, rng, 0.0, 0.06, 0.55, 70.0, 0.35)
	_add_tone(buf, 0.0, 0.055, 95.0, 0.40, 55.0)
	return buf

func _gen_sword_hit() -> PackedFloat32Array:
	# 0.30 s: metal clang with a noise strike.
	var buf := _blank(0.30)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4404
	_add_tone(buf, 0.0, 0.28, 420.0, 0.40, 14.0)
	_add_tone(buf, 0.0, 0.22, 880.0, 0.28, 18.0)
	_add_tone(buf, 0.0, 0.16, 1320.0, 0.18, 24.0)
	_add_noise(buf, rng, 0.0, 0.12, 0.50, 32.0, 0.5)
	return buf

func _gen_sword_block() -> PackedFloat32Array:
	# 0.35 s: bright ring of two blades meeting.
	var buf := _blank(0.35)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5505
	_add_tone(buf, 0.0, 0.35, 950.0, 0.32, 9.0)
	_add_tone(buf, 0.0, 0.30, 1420.0, 0.26, 11.0)
	_add_tone(buf, 0.0, 0.22, 2100.0, 0.14, 16.0)
	_add_noise(buf, rng, 0.0, 0.08, 0.35, 45.0, 0.6)
	return buf

func _gen_ui_click() -> PackedFloat32Array:
	# 0.10 s: short two-tone click.
	var buf := _blank(0.10)
	_add_tone(buf, 0.0, 0.095, 880.0, 0.35, 45.0)
	_add_tone(buf, 0.0, 0.07, 1320.0, 0.20, 55.0)
	return buf

func _gen_quest_accepted() -> PackedFloat32Array:
	# 0.60 s: rising three-note chime.
	var buf := _blank(0.60)
	_add_tone(buf, 0.0, 0.26, 440.0, 0.30, 7.0)
	_add_tone(buf, 0.12, 0.26, 554.37, 0.30, 7.0)
	_add_tone(buf, 0.24, 0.34, 659.25, 0.30, 6.0)
	return buf

func _gen_quest_completed() -> PackedFloat32Array:
	# 0.90 s: four-note fanfare.
	var buf := _blank(0.90)
	_add_tone(buf, 0.0, 0.30, 523.25, 0.28, 6.0)
	_add_tone(buf, 0.12, 0.30, 659.25, 0.28, 6.0)
	_add_tone(buf, 0.24, 0.30, 783.99, 0.28, 6.0)
	_add_tone(buf, 0.36, 0.50, 1046.5, 0.30, 5.0)
	return buf

func _gen_coin_pickup() -> PackedFloat32Array:
	# 0.30 s: two bright coin tones.
	var buf := _blank(0.30)
	_add_tone(buf, 0.0, 0.14, 1568.0, 0.30, 18.0)
	_add_tone(buf, 0.09, 0.20, 2093.0, 0.30, 14.0)
	return buf

func _gen_door_open() -> PackedFloat32Array:
	# 0.70 s: low creak sweep and hinge noise.
	var buf := _blank(0.70)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6606
	_add_tone(buf, 0.0, 0.65, 0.0, 0.26, 3.0, 160.0, 85.0)
	_add_tone(buf, 0.05, 0.55, 0.0, 0.14, 4.0, 240.0, 120.0)
	_add_noise(buf, rng, 0.0, 0.60, 0.22, 4.0, 0.08)
	return buf
