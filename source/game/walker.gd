class_name Walker
extends CharacterBody3D
## Both the courier and the locals use the same pose rig. Yaw zero faces -Z.

const NAVY := Color("193246")
const SKIN := [Color("d98654"),Color("8a4b35"),Color("f0aa79"),Color("b96245")]
var torso := Node3D.new()
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []
var step := 0.0
var player := false
var collision: CollisionShape3D


func build(jacket: Color, style: int, driver := false) -> void:
	player = driver
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	collision_layer = 2 if player else 8
	collision_mask = 1|2|4|8
	collision = CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = .305
	capsule.height = 1.78
	collision.shape = capsule
	collision.position.y = .95
	add_child(collision)
	var shadow := Shapes.new()
	shadow.disk(Vector3(0,.018,0),.395,.29,Color("383947"))
	shadow.bake(self,"FootShadow")
	var skin: Color = SKIN[style%4]
	add_child(torso)
	var body := Shapes.new()
	body.box(Vector3(0,.84,0),Vector3(.48,.3,.32),NAVY)
	body.box(Vector3(0,1.13,0),Vector3(.52,.56,.33),jacket)
	body.box(Vector3(0,1.36,0),Vector3(.55,.095,.36),Color("ffdd82"))
	body.box(Vector3(0,1.58,-.025),Vector3(.379,.419,.35),skin)
	body.box(Vector3(0,1.64,.133),Vector3(.401,.31,.126),NAVY)
	body.box(Vector3(0,1.764,-.02),Vector3(.419,.13,.384),NAVY)
	for i in [-1,1]:
		body.box(Vector3(.093*i,1.594,-.2),Vector3(.039,.052,.028),NAVY)
		body.box(Vector3(.198*i,1.542,-.005),Vector3(.06,.125,.085),skin)
	if player or style%3 == 0:
		body.box(Vector3(0,1.807,-.01),Vector3(.47,.16,.46),NAVY if player else jacket)
		body.box(Vector3(0,1.764,-.273),Vector3(.445,.05,.218),jacket)
		body.box(Vector3(0,1.819,.22),Vector3(.179,.056,.013),Color("ffd579"))
	if player:
		# The cream envelope is an in-world courier insignia.
		body.box(Vector3(0,1.143,.205),Vector3(.46,.458,.195),NAVY)
		body.box(Vector3(0,1.157,.315),Vector3(.34,.222,.065),Color("ffe4ab"))
		body.tri(Vector3(-.169,1.267,.35),Vector3(.169,1.267,.35),Vector3(0,1.12,.35),Color("e78b4c"))
		for i in [-1,1]:
			body.box(Vector3(i*.192,1.27,0),Vector3(.055,.29,.375),NAVY)
	body.bake(torso,"Jacket")
	for side in [-1,1]:
		var arm := Node3D.new()
		arm.position = Vector3(side*.338,1.31,0)
		torso.add_child(arm)
		var sleeve := Shapes.new()
		sleeve.box(Vector3(0,-.146,0),Vector3(.152,.422,.216),jacket)
		sleeve.box(Vector3(0,-.346,0),Vector3(.156,.095,.225),Color("ffdb87"))
		sleeve.box(Vector3(0,-.467,-.04),Vector3(.153,.197,.192),skin)
		sleeve.bake(arm)
		arms.append(arm)
		var leg := Node3D.new()
		leg.position = Vector3(side*.126,.782,0)
		torso.add_child(leg)
		var pants := Shapes.new()
		pants.box(Vector3(0,-.29,0),Vector3(.197,.61,.231),NAVY)
		pants.box(Vector3(0,-.638,-.055),Vector3(.212,.163,.323),Color("faedcc"))
		pants.box(Vector3(0,-.721,-.055),Vector3(.219,.055,.339),NAVY)
		pants.bake(leg)
		legs.append(leg)


func walk(stick: Vector2, yaw: float, dt: float) -> void:
	var speed := 6.7 if stick.length() > .77 else 3.3
	var direction := Vector3(stick.x,0,stick.y).rotated(Vector3.UP,yaw)
	if direction.length() > .1:
		rotation.y = lerp_angle(rotation.y,atan2(-direction.x,-direction.z),1-exp(-14*dt))
	var desired := direction.normalized()*speed if direction.length() > .1 else Vector3.ZERO
	velocity = velocity.move_toward(desired,dt*36)
	move_and_slide()
	animate(get_real_velocity().length(),dt)


func animate(speed: float, dt: float) -> void:
	var strength := clampf(speed*.185,0,1)
	step += dt*(5.6+speed*.99)
	torso.position.y = absf(sin(step))*.067*strength
	torso.rotation.x = -.069*strength
	for i in range(2):
		var swing := sin(step)*strength*(1 if i == 0 else -1)
		legs[i].rotation.x = swing*.759
		arms[i].rotation.x = swing*-.627 - .081
	# The pavement is cosmetic. Keep all character collisions on a level plane.
	var x := absf(position.x)
	var z := absf(position.z)
	var up := (x>5.46 and x<42.54 and z>5.46 and z<42.54) or maxf(x,z)>53.52
	position.y = move_toward(position.y,.14 if up else .004,dt*1.9)


func board(inside: bool) -> void:
	visible = not inside
	collision.set_deferred("disabled",inside)
	velocity = Vector3.ZERO
