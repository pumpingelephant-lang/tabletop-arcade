extends Node3D
## The session owns transitions. Individual actors only move when explicitly ticked.

const ROUTE := {
	"title":"LAST FERRY",
	"pickup":Vector3(-6.68,.14,23.7),
	"drop":Vector3(48.8,.02,-37.75),
	"hint_a":"Collect the parcel",
	"hint_b":"Reach the ferry",
	"seconds":75.0
}
const SPAWN := Vector3(-5.74,.14,28.73)
const PARKING := Vector3(-3.835,.005,21.64)
var city := District.new()
var hero := Walker.new()
var car := TouringCar.new()
var locals := StreetLife.new()
var task := Delivery.new()
var rig := FollowRig.new()
var hud := CourierHUD.new()
var layer := CanvasLayer.new()
var sounds := PortSounds.new()


func _ready() -> void:
	Engine.max_fps = 60
	if OS.get_name()=="Android":
		# Keep the HUD sharp. Limit the cost of shading a very high DPI display.
		var height := maxi(1,get_window().size.y)
		get_viewport().scaling_3d_scale = clampf(720.0/height,.5,1)
	add_child(sounds)
	sounds.setup()
	add_child(city)
	city.build()
	add_child(locals)
	locals.populate()
	add_child(car)
	car.build(Color("ffac27"),true)
	add_child(hero)
	hero.build(Color("fb5e3c"),0,true)
	add_child(task)
	add_child(rig)
	add_child(layer)
	layer.add_child(hud)
	hud.setup(hero,car,rig,task)
	hud.exchange.connect(exchange)
	hud.pause_pressed.connect(toggle_pause)
	hud.restart_pressed.connect(restart)
	hud.sound_pressed.connect(toggle_sound)
	hud.show_credits.connect(credits)
	restart()
	rig.setup(hero)


func active() -> Node3D:
	return car if car.controlled else hero


func toggle_sound() -> void:
	sounds.muted = not sounds.muted
	hud.silent = sounds.muted
	sounds.hit(sounds.stamp)


func restart() -> void:
	sounds.motor.stop()
	hud.paused = false
	hud.credits = false
	hud.clear()
	locals.reset()
	hero.board(false)
	hero.position = SPAWN
	hero.rotation.y = 0
	car.controlled = false
	car.stop()
	car.position = PARKING
	car.rotation.y = 0
	car.parcel.hide()
	task.begin(ROUTE)
	rig.reset(hero)
	hud.message("Drag to look around. Move with the stick.",5.2)


func toggle_pause() -> void:
	if task.ended():
		return
	hud.paused = not hud.paused
	hud.clear()


func exchange() -> void:
	if hud.paused or task.ended():
		return
	if car.controlled:
		if absf(car.speed)>1.9:
			hud.message("Slow down to step out.")
			return
		# Test both doors and the rear hatch. No teleporting into walls or cars.
		for door in [Vector3(-1.65,0,.13),Vector3(1.65,0,.13),Vector3(0,0,2.59)]:
			var candidate := car.to_global(door)
			if clear_exit(candidate):
				hero.position = candidate
				hero.rotation.y = car.rotation.y
				hero.board(false)
				car.controlled = false
				sounds.hit(sounds.latch)
				car.stop()
				car.parcel.hide()
				hud.clear()
				hud.hint_age = 0.0
				return
		hud.message("Doors blocked. Roll forward a little.")
	elif hud.can_enter():
		hero.board(true)
		sounds.hit(sounds.latch)
		car.controlled = true
		car.parcel.visible = task.phase == Delivery.Phase.TRAVEL
		hud.clear()
		rig.drag_timeout = 0
		hud.message("Hold BRAKE at a stop to reverse.",3.8)
	else:
		hud.message("Walk closer to the yellow van.")


func clear_exit(at: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = hero.collision.shape
	q.transform = Transform3D(Basis.IDENTITY,at+Vector3.UP*.95)
	q.margin = .08
	q.collision_mask = 1|2|4|8
	return get_world_3d().direct_space_state.intersect_shape(q,1).is_empty()


func _physics_process(dt: float) -> void:
	if hud.paused or task.ended():
		sounds.motor.stop()
		return
	if car.controlled:
		car.drive(hud.stick().x,hud.throttle(),hud.brake(),dt)
	else:
		hero.walk(hud.stick(),rig.yaw,dt)
	sounds.tick(hero,car,dt)
	locals.tick(dt)
	var prior := task.phase
	task.tick(active(),car.controlled,dt)
	if prior != task.phase:
		sounds.hit(sounds.warning if task.phase == Delivery.Phase.LOST else sounds.stamp)
		if task.phase == Delivery.Phase.TRAVEL:
			hud.message("Parcel collected. Walk or take the yellow van.",4.0)
		else:
			hud.clear()
	rig.follow(active(),car.controlled,dt)
	city.trim_hidden_faces(rig.global_position)


func _notification(what: int) -> void:
	if not is_node_ready():
		return
	if what==NOTIFICATION_APPLICATION_PAUSED and not task.ended():
		hud.paused = true
		hud.clear()
	elif what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if hud.credits:
			hud.credits = false
		else:
			toggle_pause()


func credits() -> void:
	hud.scroll_y = 0.0
	hud.credits = true
	if not hud.lines.is_empty():
		return
	var full := "Tidepost  /  PackLens Fieldnotes  /  2026\nOriginal code and art, MIT licence\n"
	if FileAccess.file_exists("res://LICENSE.txt"):
		full += FileAccess.get_file_as_string("res://LICENSE.txt")
	full += "\nGodot Engine\n"+Engine.get_license_text()
	full += "\nThird-party notices provided by the engine\n"
	for component in Engine.get_copyright_info():
		full += "\n"+component.name+"\n"
		for part in component.parts:
			full += "\n".join(part.copyright)+"\n"+part.license+"\n"
	var notices := Engine.get_license_info()
	for title in notices:
		full += "\n"+title+"\n"+notices[title]+"\n"
	for line in full.split("\n"):
		while line.length() > 97:
			var cut := line.rfind(" ",96)
			if cut<20:
				cut = 96
			hud.lines.append(line.substr(0,cut))
			line = line.substr(cut).strip_edges()
		hud.lines.append(line)
