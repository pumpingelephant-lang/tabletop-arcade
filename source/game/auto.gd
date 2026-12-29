class_name TouringCar
extends CharacterBody3D
## Lightweight rear-axle steering. The tires grip while moving and turn the
## other way in reverse. Body collision is handled by Godot, without a rigid stack.

const NAVY := Color("1b3245")
const WHITE := Color("fff1d1")
const GLASS := Color("31647a")
var speed := 0.0
var wheel := 0.0
var shell := Node3D.new()
var steering: Array[Node3D] = []
var brake_lamps: MeshInstance3D
var controlled := false
var parcel: MeshInstance3D


func build(paint: Color, postal: bool) -> void:
	collision_layer = 2 if postal else 4
	collision_mask = 1|2|4|8
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	Shapes.collider(self,Vector3(0,.79,0),Vector3(1.84,1.52,3.84))
	var imprint := Shapes.new()
	imprint.disk(Vector3(0,.037,0),1.19,2.18,Color("303945"),18)
	imprint.bake(self,"Shadow")
	add_child(shell)
	var b := Shapes.new()
	b.box(Vector3(0,.418,0),Vector3(1.66,.32,3.58),NAVY)
	b.box(Vector3(0,.748,0),Vector3(1.81,.641,3.78),paint)
	b.box(Vector3(0,.658,0),Vector3(1.85,.122,3.805),WHITE)
	b.box(Vector3(0,1.048,-1.408),Vector3(1.666,.12,.931),paint)
	var rear := 1.59 if postal else 1.07
	var cabin := rear+.879
	b.box(Vector3(0,1.363,(rear-.87)*.5),Vector3(1.586,.633,cabin),GLASS)
	b.box(Vector3(0,1.717,(rear-.86)*.5),Vector3(1.713,.128,cabin+.09),WHITE)
	b.box(Vector3(0,1.412,-.888),Vector3(1.31,.396,.043),Color("4b91a2"))
	b.box(Vector3(0,1.243,rear+.028),Vector3(1.41,.21,.06),Color("254461"))
	for side in [-1,1]:
		for offset in [-.829,.294,rear-.05]:
			b.box(Vector3(side*.78,1.378,offset),Vector3(.102,.66,.118),paint)
		b.box(Vector3(.892*side,1.164,-.64),Vector3(.264,.128,.181),NAVY)
		b.box(Vector3(side*.717,.836,1.896),Vector3(.273,.263,.086),Color("a72725"))
		b.box(Vector3(side*.648,.826,-1.895),Vector3(.35,.23,.078),Color("ffefad"))
		b.box(Vector3(side*.917,.91,.039),Vector3(.041,.056,.289),NAVY)
		b.box(Vector3(0,.484,1.901*side),Vector3(1.87,.181,.195),NAVY)
		b.box(Vector3(0,.505,2.005*side),Vector3(.55,.132,.022),WHITE)
		for offset in [-1.183,1.176]:
			var tire := Shapes.new()
			tire.tube(Vector3(-.122,0,0),Vector3(.122,0,0),.373,.373,Color("192534"),12)
			tire.tube(Vector3.ZERO,Vector3(.136*side,0,0),.19,.19,WHITE,10)
			var pivot := Node3D.new()
			pivot.position = Vector3(side*.85,.375,offset)
			add_child(pivot)
			tire.bake(pivot,"Tire")
			if offset < 0:
				steering.append(pivot)
	b.box(Vector3(0,.79,-1.902),Vector3(.706,.242,.05),NAVY)
	if postal:
		for side in [-1,1]:
			b.box(Vector3(.63*side,1.826,.36),Vector3(.069,.15,2.217),NAVY)
			b.box(Vector3(0,1.918,.37+side*.69),Vector3(1.43,.087,.084),NAVY)
		b.box(Vector3(0,.957,1.903),Vector3(.78,.153,.043),WHITE)
		var cargo := Shapes.new()
		cargo.box(Vector3(0,2.17,.31),Vector3(1.025,.49,.923),Color("db7439"))
		cargo.box(Vector3(0,2.187,.31),Vector3(1.038,.105,.934),WHITE)
		cargo.box(Vector3(0,2.181,.31),Vector3(.132,.519,.946),WHITE)
		parcel = cargo.bake(shell,"Mailbag")
		parcel.hide()
	var lights := Shapes.new()
	for side in [-1,1]:
		lights.box(Vector3(side*.717,.856,1.946),Vector3(.246,.136,.043),Color("ff693d"))
	brake_lamps=lights.bake(shell,"Brakes")
	brake_lamps.hide()
	b.bake(shell,"Body")


func drive(steer: float, gas: bool, reverse: bool, dt: float) -> void:
	# Hold the brake at a stop to reverse. Release both pedals for rolling drag.
	var before := speed
	if gas and not reverse:
		speed = move_toward(speed,18,dt*(17 if speed<0 else 6.85))
	elif reverse:
		speed = move_toward(speed,-6,dt*(15 if speed>0 else 4.7))
	else:
		speed = move_toward(speed,0,dt*(2+absf(speed)*.118))
	brake_lamps.visible = reverse or (before<-.1 and gas)
	wheel = move_toward(wheel,steer,dt*4.9)
	var angle := wheel*lerpf(.55,.238,absf(speed)/18.0)
	var change := -(speed/2.39)*tan(angle)*dt
	# Never turn a corner of the chassis into a wall.
	var old_angle := rotation.y
	rotation.y += change
	if test_move(global_transform,Vector3.ZERO,null,.004,true):
		rotation.y = old_angle
	for pivot in steering:
		pivot.rotation.y = -angle
	velocity = -basis.z*speed
	move_and_slide()
	for j in get_slide_collision_count():
		var hit := get_slide_collision(j)
		if absf(hit.get_normal().dot(basis.z)) > .42:
			speed *= .17
	shell.rotation.z = lerp(shell.rotation.z,wheel*speed*.003,1-exp(-6*dt))
	shell.rotation.x = lerp(shell.rotation.x,clampf((before-speed)*.19,-.06,.06),1-exp(-7*dt))
	var x := absf(position.x)
	var z := absf(position.z)
	var on_walk := (x>5.46 and x<42.54 and z>5.46 and z<42.54) or maxf(x,z)>53.52
	position.y = move_toward(position.y,.13 if on_walk else .004,dt*1.4)


func stop() -> void:
	speed = 0
	wheel = 0
	velocity = Vector3.ZERO
	brake_lamps.hide()
	shell.rotation = Vector3.ZERO
