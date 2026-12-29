class_name FollowRig
extends Camera3D
## Drag controls orbit. On foot the heading stays put. Steering brings the
## chase camera back behind the car after a brief look-around.

var yaw := .015
var tilt := .291
var drag_timeout := 0.0
var focus := Vector3.ZERO
var arm := 5.5


func setup(target: Node3D) -> void:
	current = true
	fov = 61
	near = .072
	far = 335.0
	reset(target)


func reset(target: Node3D) -> void:
	focus = target.global_position+Vector3.UP*1.12
	yaw = .015
	tilt = .276
	drag_timeout = 0
	arm = 5.35
	follow(target,false,.016)


func orbit(change: Vector2) -> void:
	yaw -= change.x*.006
	tilt = clampf(tilt+change.y*.0045,.065,1.05)
	drag_timeout = 1.8


func follow(actor: Node3D, driving: bool, dt: float) -> void:
	drag_timeout -= dt
	var height := 1.03 if driving else 1.10
	var speed := absf((actor as TouringCar).speed) if driving else 0.0
	var goal := actor.global_position+Vector3.UP*height
	if driving and drag_timeout<0.0:
		yaw = lerp_angle(yaw,actor.rotation.y,1-exp(-dt*(4.4+speed*.37)))
		tilt = lerpf(tilt,.376,1-exp(-dt*3.9))
	if driving:
		goal -= actor.basis.z*1.27
	focus = focus.lerp(goal,1-exp(-dt*14))
	var length := 7.65+speed*.079 if driving else 5.36
	var boom := Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,yaw)
	var dest := focus+boom*length
	# Only static scenery blocks this ray. Excluding traffic prevents camera jumps.
	var query := PhysicsRayQueryParameters3D.create(focus,dest,1|16)
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit:
		length = maxf(.48,focus.distance_to(hit.position)-.25)
	arm = minf(length,lerpf(arm,length,1-exp(-dt*5.3)))
	global_position = focus + boom*arm
	look_at(focus,Vector3.UP)
	fov = lerpf(fov,63+speed*.29 if driving else 61.0,1-exp(-dt*6))
