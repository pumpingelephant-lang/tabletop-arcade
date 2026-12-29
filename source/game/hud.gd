class_name CourierHUD
extends Control
## Touch IDs are independent. Turning, looking around and braking can overlap.
## The 960 x 540 canvas expands for other screen shapes.

signal exchange
signal pause_pressed
signal restart_pressed
signal show_credits
signal sound_pressed

var silent := false

const INK := Color("122c3c")
const MILK := Color("fff4d9")
const MINT := Color("7af0c1")
const CORAL := Color("fb6442")
const SUN := Color("ffd454")
const DIM := Color("c1d4d4")
const TRANS := Color("122c3ccc")
var hero: Walker
var van: TouringCar
var view: FollowRig
var job: Delivery
var held := {}
var knob := Vector2.ZERO
var paused := false
var hint := ""
var hint_age := 0.0
var credits := false
var scroll_y := 0.0
var lines := PackedStringArray()
var inset := Vector2.ZERO
var regular: Font
var bold: Font


func setup(p: Walker, vehicle: TouringCar, camera: FollowRig, task: Delivery) -> void:
	hero = p
	van = vehicle
	view = camera
	job = task
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	regular = ThemeDB.fallback_font
	var heavy := FontVariation.new()
	heavy.base_font = regular
	heavy.variation_embolden = .62
	bold = heavy
	refresh_safe_area()
	resized.connect(refresh_safe_area)


func refresh_safe_area() -> void:
	inset = Vector2.ZERO
	if OS.get_name() == "Android":
		var safe := DisplayServer.get_display_safe_area()
		var screen := DisplayServer.screen_get_size()
		var pad := Vector2(maxi(safe.position.x,screen.x-safe.end.x),maxi(safe.position.y,screen.y-safe.end.y))
		inset = (pad*size/Vector2(screen)).min(Vector2(56,40))


func driver() -> Node3D:
	return van if van.controlled else hero


func message(text: String, lifetime := 2.2) -> void:
	hint = text
	hint_age = lifetime


func clear() -> void:
	held.clear()
	knob = Vector2.ZERO


func stick() -> Vector2:
	var keyboard := Vector2(
		int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),
		int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)) - int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if Input.is_key_pressed(KEY_SHIFT):
		keyboard *= .47
	return (knob+keyboard).limit_length()


func throttle() -> bool:
	return "gas" in held.values() or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)


func brake() -> bool:
	return "brake" in held.values() or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)


func origin() -> Vector2:
	return Vector2(99+inset.x,size.y-99-inset.y)


func pause_anchor() -> Vector2:
	return Vector2(size.x-198-inset.x,43+inset.y)


func action_center() -> Vector2:
	return size-Vector2(91,203 if van.controlled else 95)-inset


func can_enter() -> bool:
	return hero.position.distance_to(van.position)<4.15


func set_stick(p: Vector2) -> void:
	var delta := (p-origin())/51
	if van.controlled:
		delta.y = 0
	knob = delta.limit_length()


func down(at: Vector2, index: int) -> void:
	if credits:
		if at.distance_to(Vector2(size.x-66,50)) < 36:
			credits = false
		else:
			held[index] = "scroll"
		return
	if paused or job.ended():
		var local := at-size*.5
		if paused and at.distance_to(Vector2(size.x-85-inset.x,size.y-38-inset.y))<59:
			sound_pressed.emit()
			return
		if absf(local.x) < 141:
			if absf(local.y-55)<25:
				if job.ended():
					restart_pressed.emit()
				else:
					pause_pressed.emit()
			elif paused and absf(local.y-115)<24:
				restart_pressed.emit()
			elif paused and absf(local.y-163)<18:
				show_credits.emit()
		return
	if at.distance_to(pause_anchor())<31:
		pause_pressed.emit()
		return
	if (van.controlled or can_enter()) and at.distance_to(action_center())<51:
		exchange.emit()
		return
	if at.distance_to(origin())<95 and not "move" in held.values():
		held[index] = "move"
		set_stick(at)
	elif van.controlled and at.distance_to(size-inset-Vector2(82,84))<55:
		held[index] = "gas"
	elif van.controlled and at.distance_to(size-inset-Vector2(193,84))<55:
		held[index] = "brake"
	else:
		held[index] = "look"


func _input(event: InputEvent) -> void:
	if not is_instance_valid(job):
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			down(event.position,event.index)
		else:
			if held.get(event.index) == "move":
				knob = Vector2.ZERO
			held.erase(event.index)
	elif event is InputEventScreenDrag:
		match held.get(event.index,""):
			"move":
				set_stick(event.position)
			"look":
				if not (paused or job.ended()):
					view.orbit(event.relative)
			"scroll":
				move_scroll(-event.relative.y)
	elif event is InputEventKey and event.pressed and not event.echo:
		if credits:
			match event.keycode:
				KEY_ESCAPE, KEY_P:
					credits = false
				KEY_DOWN, KEY_PAGEDOWN:
					move_scroll(168)
				KEY_UP, KEY_PAGEUP:
					move_scroll(-168)
			return
		match event.keycode:
			KEY_P, KEY_ESCAPE:
				pause_pressed.emit()
			KEY_E, KEY_SPACE:
				exchange.emit()
			KEY_R:
				restart_pressed.emit()
			KEY_C:
				if paused:
					show_credits.emit()
	if credits and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			move_scroll(42)
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			move_scroll(-42)


func move_scroll(delta: float) -> void:
	scroll_y = clampf(scroll_y+delta,0.0,maxf(0,lines.size()*20.0-size.y+156))


func _process(dt: float) -> void:
	if not paused:
		hint_age -= dt
	queue_redraw()


func box(at: Vector2, dims: Vector2, ink: Color, radius := 12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = ink
	style.set_corner_radius_all(radius)
	draw_style_box(style, Rect2(at,dims))


func word(at: Vector2, value: String, px := 16, ink := MILK, strong := false, center := false) -> void:
	var f := bold if strong else regular
	if center:
		at.x -= f.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5
	draw_string(f,at,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)


func pad(at: Vector2, radius: float, label: String, color: Color, pressed := false) -> void:
	draw_circle(at+Vector2(0,3),radius+2,Color("10253795"),true,-1,true)
	draw_circle(at,radius+1,MILK,true,-1,true)
	draw_circle(at,radius-2,MILK if pressed else color,true,-1,true)
	word(at+Vector2(0,5),label,15,INK if pressed or color in [MINT,SUN,MILK] else MILK,true,true)


func _draw() -> void:
	if not is_instance_valid(job):
		return
	if credits:
		draw_rect(Rect2(Vector2.ZERO,size),INK)
		var first := maxi(0,floori(scroll_y/20))
		for i in range(first,mini(lines.size(),first+ceili(size.y/20))):
			word(Vector2(40,103+i*20-scroll_y),lines[i],14)
		draw_rect(Rect2(Vector2.ZERO,Vector2(size.x,79)),INK)
		word(Vector2(40,50),"TIDEPOST   /   CREDITS & LICENCES   /   DRAG TO SCROLL",19,MINT,true)
		pad(Vector2(size.x-66,50),25,"X",TRANS)
		return
	draw_job()
	draw_chart()
	var p := pause_anchor()
	draw_circle(p,23,INK,true,-1,true)
	for side in [-1,1]:
		box(p+Vector2(-2.5+5*side,-8),Vector2(5,16),MILK,1)
	if paused or job.ended():
		draw_results()
		return
	var home := origin()
	if van.controlled:
		box(home-Vector2(79,35),Vector2(158,70),TRANS,35)
		word(home+Vector2(-54,6),"<",23,MILK,true,true)
		word(home+Vector2(54,6),">",23,MILK,true,true)
		pad(size-inset-Vector2(82,84),48,"GAS",MINT,throttle())
		pad(size-inset-Vector2(193,84),43,"BRAKE",TRANS,brake())
		pad(action_center(),34,"EXIT",TRANS)
	else:
		draw_circle(home,70,TRANS,true,-1,true)
		draw_arc(home,61,0,TAU,60,Color("bad6d683"),2,true)
		if can_enter():
			pad(action_center(),43,"DRIVE",SUN)
	draw_circle(home+knob*49,24,MILK,true,-1,true)
	draw_circle(home+knob*49,17,Color("d7d4c0"),false,1.3,true)
	var hud_mid := Vector2(size.x*.5,size.y-41-inset.y)
	var state := "%d km/h"%roundi(absf(van.speed)*3.6) if van.controlled else "ON FOOT"
	box(hud_mid-Vector2(55,17),Vector2(110,34),INK,17)
	word(hud_mid+Vector2(0,5),state,15,MILK,true,true)
	if hint_age > 0:
		var span := regular.get_string_size(hint,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+32
		var pt := Vector2(size.x*.5,size.y-93-inset.y)
		box(pt-Vector2(span*.5,18),Vector2(span,36),INK,15)
		word(pt+Vector2(0,5),hint,15,MILK,false,true)


func draw_job() -> void:
	var from := Vector2(20,20)+inset
	var delivery := job.phase != Delivery.Phase.PICKUP
	var tint := MINT if delivery else SUN
	var distance := roundi(driver().position.distance_to(job.target()))
	var title := job.destination_hint if delivery else job.pickup_hint
	box(from+Vector2(0,3),Vector2(289,85),Color("0f27364a"),17)
	box(from,Vector2(289,85),INK,17)
	box(from+Vector2(14,15),Vector2(49,53),tint,10)
	word(from+Vector2(38,51),"B" if delivery else "A",28,INK,true,true)
	word(from+Vector2(77,29),"%s  /  %d m"%[job.destination_label,distance],13,tint,true)
	word(from+Vector2(76,56),title,20,MILK,true)
	if delivery:
		var box_time := from+Vector2(298,0)
		var seconds := ceili(job.remaining)
		box(box_time,Vector2(110,57),INK,14)
		word(box_time+Vector2(55,35),"%02d:%02d"%[floori(seconds/60.0),seconds%60],24,MILK if seconds>15 else CORAL,true,true)
		box(box_time+Vector2(13,45),Vector2(84*job.remaining/job.limit,4),MINT if seconds>15 else CORAL,2)


func project(center: Vector2, pos: Vector3) -> Vector2:
	return center+Vector2(pos.x,pos.z)*1.08


func draw_chart() -> void:
	var c := Vector2(size.x-92-inset.x,94+inset.y)
	box(c-Vector2(76,76),Vector2(152,152),INK,18)
	box(c-Vector2(70,70),Vector2(140,140),Color("368886"),14)
	box(c-Vector2(61,61),Vector2(122,122),Color("ebe0c6"),6)
	for block in District.BLOCKS:
		box(project(c,block)-Vector2(20,20),Vector2(40,40),Color("7a8a8d"),5)
	if not van.controlled:
		var pos := project(c,van.position)
		box(pos-Vector2(6,5),Vector2(12,10),INK,2)
		box(pos-Vector2(4,3),Vector2(8,6),SUN,1)
	var target := project(c,job.target())
	var point := project(c,driver().position)
	if target.distance_to(point)<20:
		target += (target-point).normalized()*(20-target.distance_to(point))
	var label := "A" if job.phase==Delivery.Phase.PICKUP else "B"
	draw_circle(target,10,INK,true,-1,true)
	word(target+Vector2(0,5),label,14,SUN if label=="A" else MINT,true,true)
	var actor := driver()
	var player := project(c,actor.position)
	# Point along the camera on foot. This makes the top of the stick legible.
	var angle := -(actor.rotation.y if van.controlled else view.yaw)
	var wing := PackedVector2Array()
	for p in [Vector2(0,-10),Vector2(7,7),Vector2(0,4),Vector2(-7,7)]:
		wing.append(player+p.rotated(angle))
	draw_circle(player,10,INK,true,-1,true)
	draw_colored_polygon(wing,CORAL)
	word(c+Vector2(0,-60),"N",10,MILK,true,true)


func draw_results() -> void:
	var c := size*.5
	draw_rect(Rect2(Vector2.ZERO,size),Color("1020379c"))
	box(c-Vector2(227,192),Vector2(454,384),INK,24)
	word(c-Vector2(0,149),"T I D E P O S T    /    CALA ROSA",15,SUN,true,true)
	var won := job.phase==Delivery.Phase.WON
	var heading := "On the ferry!" if won else "Missed the boat"
	var sub := "Parcel delivered in %.1f seconds."%(job.limit-job.remaining) if won else "Follow the roads to the striped lighthouse."
	if paused:
		heading = "On a break"
		sub = "Drag to look. Push the stick all the way to run."
	word(c-Vector2(0,91),heading,37,MILK,true,true)
	word(c-Vector2(0,45),sub,17,DIM,false,true)
	if paused:
		word(c-Vector2(0,14),"Brake at a stop to reverse. Exit at low speed.",16,DIM,false,true)
	else:
		word(c-Vector2(0,12),"A  /  POSTE      —      B  /  FERRY",15,SUN,true,true)
	box(c+Vector2(-141,30),Vector2(282,50),MINT,15)
	word(c+Vector2(0,62),"RESUME" if paused else "RESTART ROUTE",18,INK,true,true)
	if paused:
		box(c+Vector2(-141,91),Vector2(282,48),Color("254958"),15)
		word(c+Vector2(0,122),"RESTART ROUTE",17,MILK,true,true)
		word(c+Vector2(0,168),"Credits & licences",14,DIM,false,true)
		var sound_pos := size-inset-Vector2(85,38)
		box(sound_pos-Vector2(59,21),Vector2(118,42),INK,14)
		word(sound_pos+Vector2(0,5),"Sound off" if silent else "Sound on",15,MINT,true,true)
		word(Vector2(14,size.y-13),"%d FPS   /   %d draw calls"%[Engine.get_frames_per_second(),RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)],14,MILK)
	else:
		word(c+Vector2(0,137),"Last Ferry    •    Express service 01",16,DIM,false,true)
