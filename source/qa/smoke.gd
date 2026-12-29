extends SceneTree
## Test the shipped touch handler and complete both routes at the physics rate.
## Run after importing with godot --headless --editor --quit.

var scene
var errors := 0


func check(condition: bool, label: String) -> void:
	if not condition:
		errors += 1
	print("PASS " if condition else "FAIL ",label)


func _initialize() -> void:
	scene = load("res://port.tscn").instantiate()
	root.add_child.call_deferred(scene)
	run.call_deferred()


func frames(count: int) -> void:
	for i in range(count):
		await physics_frame


func touch(id: int, pos: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = pos
	event.pressed = pressed
	scene.hud._input(event)


func release(id: int) -> void:
	touch(id,Vector2.ZERO,false)


func drag(id: int, pos: Vector2, relative: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = id
	event.position = pos
	event.relative = relative
	scene.hud._input(event)


func press(pos: Vector2) -> void:
	touch(3,pos,true)
	release(3)


func walk_to(target: Vector3, max_frames: int) -> bool:
	var home: Vector2 = scene.hud.origin()
	touch(0,home,true)
	for i in range(max_frames):
		var offset: Vector3 = target - scene.hero.position
		offset.y = 0
		if offset.length() < .59 or scene.task.ended():
			release(0)
			await frames(12)
			return true
		var local := offset.rotated(Vector3.UP,-scene.rig.yaw).normalized()
		drag(0,home+Vector2(local.x,local.z)*52,Vector2.ZERO)
		await physics_frame
	release(0)
	return false


func drive_route() -> void:
	var home: Vector2 = scene.hud.origin()
	var gas: Vector2 = scene.hud.size-Vector2(82,84)
	var slow: Vector2 = scene.hud.size-Vector2(193,84)
	var path := [Vector3(-3,0,7),Vector3(-1,0,2.5),Vector3(4,0,1.6),Vector3(37,0,1.4),Vector3(44,0,.6),Vector3(49,0,-4),Vector3(49,0,-14),scene.task.finish]
	var next := 0
	touch(0,home,true)
	for n in range(2200):
		var car: TouringCar = scene.car
		var dest: Vector3 = path[next]
		var offset := dest-car.position
		if offset.length()<4.0 and next<path.size()-1:
			next+=1
			continue
		var delta := angle_difference(car.rotation.y,atan2(-offset.x,-offset.z))
		var steer := clampf(-delta*1.59,-1,1)
		drag(0,home+Vector2(51*steer,0),Vector2.ZERO)
		var goal := 9.7 if next in [3,7] else 6.7
		if car.speed < goal-.14 and not scene.hud.throttle():
			release(2)
			touch(1,gas,true)
		elif car.speed > goal+.3:
			release(1)
			if car.speed > goal+1.2:
				touch(2,slow,true)
		elif car.speed < goal+.21:
			release(2)
		await physics_frame
		if scene.task.ended():
			break
		if n%220 == 0:
			print("Driving ",n," ",car.position," ",next," ",car.speed)
		if n>0 and n%300==0 and car.speed<.3:
			break
	release(0)
	release(1)
	release(2)


func run() -> void:
	await frames(6)
	var screen: Vector2 = scene.hud.size
	var before: float = scene.rig.yaw
	touch(0,screen*.5,true)
	drag(0,screen*.5+Vector2(69,0),Vector2(69,0))
	release(0)
	check(absf(scene.rig.yaw-before)>.36,"free orbit by touch")
	var here: Vector3 = scene.hero.position
	await frames(75)
	check(here.distance_to(scene.hero.position)<.1,"idle position stable")
	scene.exchange()
	check(not scene.car.controlled,"too far to enter")
	check(await walk_to(Vector3(-6.68,0,23.37),160),"reach pickup")
	check(scene.task.phase==Delivery.Phase.TRAVEL,"parcel picked up")
	press(scene.hud.pause_anchor())
	var seconds: float = scene.task.remaining
	await frames(47)
	check(scene.hud.paused and scene.task.remaining==seconds,"pause freezes mission")
	press(screen*.5+Vector2(0,163))
	check(scene.hud.credits and scene.hud.lines.size()>50,"offline credits")
	press(Vector2(screen.x-66,50))
	press(screen*.5+Vector2(0,55))
	check(not scene.hud.paused,"resume")
	press(scene.hud.action_center())
	await frames(5)
	check(scene.car.controlled and not scene.hero.visible and scene.car.parcel.visible,"enter with parcel")
	press(scene.hud.action_center())
	await frames(4)
	check(not scene.car.controlled and scene.hero.visible,"safe dismount")
	press(scene.hud.action_center())
	await frames(3)
	touch(1,screen-Vector2(193,84),true)
	await frames(49)
	check(scene.car.speed < -3.0,"reverse")
	release(1)
	press(scene.hud.action_center())
	check(scene.car.controlled,"no high speed exit")
	scene.task.remaining = .02
	await frames(4)
	check(scene.task.phase==Delivery.Phase.LOST,"clock expires")
	press(screen*.5+Vector2(0,55))
	await frames(2)
	check(scene.task.phase==Delivery.Phase.PICKUP and not scene.car.controlled,"restart after loss")
	await walk_to(Vector3(-6.69,0,23.4),160)
	press(scene.hud.action_center())
	await frames(3)
	await drive_route()
	check(scene.task.phase==Delivery.Phase.WON,"finish by car with simulated multitouch")
	print("Final position ",scene.car.position," remaining ",scene.task.remaining)
	scene.restart()
	await frames(4)
	await walk_to(Vector3(-6.72,0,23.4),160)
	for p in [Vector3(-6.5,0,2.8),Vector3(49,0,2.8),scene.task.finish]:
		if not await walk_to(p,860):
			print("Walk interrupted at ",scene.hero.position)
			break
	check(scene.task.phase==Delivery.Phase.WON,"finish entirely on foot")
	scene.restart()
	await frames(6)
	# Walk into an arcade. The wall should stop the capsule.
	await walk_to(Vector3(-18,0,29),120)
	check(scene.hero.position.x > -9.17 and scene.hero.position.x < -8.1,"building collision")
	print(errors," failures")
	quit(1 if errors else 0)
