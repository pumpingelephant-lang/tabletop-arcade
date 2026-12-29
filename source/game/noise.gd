class_name PortSounds
extends Node
## The car, paper rustle and rubber soles are all made in memory, once at startup.
## There are no recordings, music tracks or sample libraries.

const HZ := 22050
var motor := AudioStreamPlayer.new()
var step := AudioStreamPlayer.new()
var stamp := AudioStreamPlayer.new()
var latch := AudioStreamPlayer.new()
var warning := AudioStreamPlayer.new()
var rand := RandomNumberGenerator.new()
var step_gap := 0.0
var muted := false
var headless := DisplayServer.get_name() == "headless"


func setup() -> void:
	rand.seed = 57
	make(motor,1.0,"motor",true)
	make(step,.14,"rubber")
	make(stamp,.284,"paper")
	make(latch,.198,"door")
	make(warning,.32,"buzz")


func make(channel: AudioStreamPlayer, duration: float, kind: String, repeat := false) -> void:
	add_child(channel)
	var wav := AudioStreamWAV.new()
	wav.mix_rate = HZ
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	var count := roundi(HZ*duration)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var grain := 0.0
	for i in range(count):
		var t := i/float(HZ)
		var x := TAU*t
		grain = lerpf(grain,rand.randf_range(-1,1),.29)
		var sample := 0.0
		match kind:
			"motor":
				sample = (.43*sin(57*x)+.21*sin(114*x)+.082*sin(171*x))*(.69+.29*cos(19*x))
				sample += grain*.21*sin(x*.5)
			"rubber":
				sample = (sin(128*x)*.47+grain*.8)*exp(-t*33)
			"door":
				sample = (sin(93*x+.67*sin(41*x))*.42+grain)*exp(-t*24)
				sample += .23*sin(x*523)*exp(-absf(t-.066)*115)
			"paper":
				sample = grain*exp(-absf(t-.075)*33)
				sample += .52*sin(193*x)*exp(-absf(t-.164)*75)
			"buzz":
				sample = .35*sin(x*115)*sin(PI*t/duration)
		if not repeat:
			sample *= minf(minf(t,duration-t)*350,1)
		bytes.encode_s16(i*2,roundi(32760.0*clampf(sample,-1,1)))
	wav.data = bytes
	if repeat:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = count
	channel.stream = wav
	channel.volume_db = -11 if channel==step else -8


func hit(clip: AudioStreamPlayer) -> void:
	if not muted and not headless:
		clip.play()


func tick(hero: Walker, van: TouringCar, dt: float) -> void:
	if headless:
		return
	if muted:
		motor.stop()
		return
	if van.controlled:
		if not motor.playing:
			motor.play()
		var n := minf(1,absf(van.speed)/18)
		motor.pitch_scale = 1+n*1.63
		motor.volume_db = -20+n*6
	else:
		if motor.playing:
			motor.stop()
		step_gap -= dt
		var speed := hero.get_real_velocity().length()
		if speed>.55 and step_gap <= 0:
			step.pitch_scale = rand.randf_range(.93,1.07)
			step.play()
			step_gap = .21 if speed>4.1 else .336
