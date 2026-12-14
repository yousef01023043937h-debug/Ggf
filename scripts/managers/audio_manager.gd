extends Node
## Autoload "Sound": fully synthesized audio, zero external assets.
##
## Every effect and the background music loop are generated at startup as
## 16-bit PCM AudioStreamWav data, so the project ships with no binary
## audio files and always respects the user's settings (music / sfx /
## vibration stored by Save).

const SAMPLE_RATE := 22050

var _streams: Dictionary = {}
var _music_player: AudioStreamPlayer
var _pool: Array = []


func _ready() -> void:
	_streams["tap"] = _render_tap()
	_streams["pop"] = _render_pop()
	_streams["blocked"] = _render_blocked()
	_streams["coin"] = _render_coin()
	_streams["whoosh"] = _render_whoosh()
	_streams["win"] = _render_win()
	_streams["lose"] = _render_lose()
	_streams["star"] = _render_star()
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_pool.append(p)
	_music_player = AudioStreamPlayer.new()
	_music_player.volume_db = -14.0
	_music_player.stream = _render_music_loop()
	add_child(_music_player)
	_refresh_music()


func refresh() -> void:
	_refresh_music()


func _refresh_music() -> void:
	if bool(Save.settings().get("music", true)):
		if not _music_player.playing:
			_music_player.play()
	else:
		_music_player.stop()


func sfx_enabled() -> bool:
	return bool(Save.settings().get("sfx", true))


func vibration_enabled() -> bool:
	return bool(Save.settings().get("vibration", true))


## Play a named effect: tap, pop, blocked, coin, whoosh, win, lose, star.
func play(name: String) -> void:
	if not sfx_enabled() or not _streams.has(name):
		return
	for p in _pool:
		if not p.playing:
			p.stream = _streams[name]
			p.play()
			return
	_pool[0].stream = _streams[name]
	_pool[0].play()


func vibrate(ms: int = 20) -> void:
	if vibration_enabled():
		Input.vibrate_handheld(ms)


# ---------- Synthesis helpers ----------

func _wav(samples: PackedFloat32Array) -> AudioStreamWav:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		var v := int(clampf(samples[i], -1.0, 1.0) * 32767.0)
		bytes.encode_s16(i * 2, v)
	var wav := AudioStreamWav.new()
	wav.format = AudioStreamWav.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	return wav


## Sum of partials with exponential decay.
func _note(samples: PackedFloat32Array, start: float, dur: float, freq: float, vol: float, partials: Array = [1.0]) -> void:
	var n: int = samples.size()
	var s0 := int(start * SAMPLE_RATE)
	var s1: int = mini(n, int((start + dur) * SAMPLE_RATE))
	for i in range(s0, s1):
		var t := float(i - s0) / SAMPLE_RATE
		var env := exp(-3.2 * t / dur) * vol
		var v := 0.0
		for k in partials.size():
			v += sin(TAU * freq * partials[k] * t) / float(k + 1)
		samples[i] += v * env * 0.5


func _render_tap() -> AudioStreamWav:
	var s := PackedFloat32Array()
	s.resize(int(0.06 * SAMPLE_RATE))
	_note(s, 0.0, 0.06, 880.0, 0.5)
	return _wav(s)


func _render_pop() -> AudioStreamWav:
	var s := PackedFloat32Array()
	s.resize(int(0.16 * SAMPLE_RATE))
	_note(s, 0.0, 0.16, 523.25, 0.6)
	_note(s, 0.02, 0.14, 1046.5, 0.4)
	return _wav(s)


func _render_blocked() -> AudioStreamWav:
	var s := PackedFloat32Array()
	s.resize(int(0.12 * SAMPLE_RATE))
	_note(s, 0.0, 0.12, 160.0, 0.6, [1.0, 2.7])
	return _wav(s)


func _render_coin() -> AudioStreamWav:
	var s := PackedFloat32Array()
	s.resize(int(0.22 * SAMPLE_RATE))
	_note(s, 0.0, 0.1, 1318.5, 0.5)
	_note(s, 0.08, 0.14, 1760.0, 0.5)
	return _wav(s)


func _render_whoosh() -> AudioStreamWav:
	var n := int(0.3 * SAMPLE_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase := 0.0
	for i in n:
		var t := float(i) / n
		var freq := 200.0 + 900.0 * t
		phase += TAU * freq / SAMPLE_RATE
		var env := sin(PI * t) * 0.4
		s[i] += sin(phase) * env
	return _wav(s)


func _render_win() -> AudioStreamWav:
	var s := PackedFloat32Array()
	s.resize(int(0.9 * SAMPLE_RATE))
	var melody := [523.25, 659.25, 783.99, 1046.5]
	for i in melody.size():
		_note(s, 0.12 * i, 0.35, melody[i], 0.5)
	return _wav(s)


func _render_star() -> AudioStreamWav:
	var s := PackedFloat32Array()
	s.resize(int(0.35 * SAMPLE_RATE))
	_note(s, 0.0, 0.35, 1568.0, 0.45)
	_note(s, 0.05, 0.3, 2093.0, 0.3)
	return _wav(s)


func _render_lose() -> AudioStreamWav:
	var s := PackedFloat32Array()
	s.resize(int(0.8 * SAMPLE_RATE))
	var seq := [392.0, 311.13, 261.63]
	for i in seq.size():
		_note(s, 0.18 * i, 0.4, seq[i], 0.5)
	return _wav(s)


## Calm ambient loop: slow pad chords with a sparse pluck melody.
func _render_music_loop() -> AudioStreamWav:
	var bars := [[261.63, 329.63, 392.0], [220.0, 277.18, 329.63], [174.61, 220.0, 261.63], [196.0, 246.94, 293.66]]
	var bar_dur := 4.0
	var n := int(bars.size() * bar_dur * SAMPLE_RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	for b in bars.size():
		var chord: Array = bars[b]
		for f in chord:
			# Soft pad: fade in/out so the loop point is seamless.
			var s0 := int(b * bar_dur * SAMPLE_RATE)
			var s1: int = mini(n, int((b + 1) * bar_dur * SAMPLE_RATE))
			for i in range(s0, s1):
				var t := float(i - s0) / float(s1 - s0)
				var env := sin(PI * t) * 0.05
				s[i] += sin(TAU * f * float(i - s0) / SAMPLE_RATE) * env
		# Sparse pluck on top.
		var step := [0, 2, 1, 2][b]
		_note(s, b * bar_dur + 1.0 + step * 0.8, 1.2, chord[2] * 2.0, 0.08)
	return _wav(s)
