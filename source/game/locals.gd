class_name StreetLife
extends Node3D
## Round each corner with a quarter circle. Keeping distance in metres means
## people and cars have the same speed on a bend as they have on a straight.

class Route:
	var center: Vector3
	var half: float
	var radius: float
	var straight: float
	var section: float
	var total: float

	func _init(origin: Vector3, distance: float, roundness: float) -> void:
		center = origin
		half = distance
		radius = roundness
		straight = (half-radius)*2
		section = straight+PI*.5*radius
		total = 4*section

	func at(distance: float) -> Vector3:
		var s := fposmod(distance,total)
		var quadrant := floori(s/section)
		var t := s-quadrant*section
		var cursor := Vector3(-half,0,half-radius-t)
		if t > straight:
			var angle := (t-straight)/radius
			cursor.x = -half+radius-cos(angle)*radius
			cursor.z = -half+radius-sin(angle)*radius
		return center+cursor.rotated(Vector3.UP,-PI*.5*quadrant)


class Resident:
	var body: CharacterBody3D
	var route: Route
	var offset: float
	var rate: float
	var car: bool
	var stuck := 0.0
	var initial: float
	var initial_rate: float

	func _init(who: CharacterBody3D, path: Route, where: float, pace: float, motor: bool) -> void:
		body = who
		route = path
		initial = where
		initial_rate = pace
		car = motor
		reset()

	func reset() -> void:
		offset = initial
		rate = initial_rate
		stuck = 0
		body.position = route.at(offset)
		body.position.y = .006 if car else .14
		var ahead := route.at(offset+signf(rate)*.2) - route.at(offset)
		body.rotation.y = atan2(-ahead.x,-ahead.z)

	func tick(dt: float) -> void:
		var target := route.at(offset+rate*dt)
		target.y = body.position.y
		var delta := target-body.position
		var ahead := delta.normalized()
		var previous := body.rotation.y
		body.rotation.y = atan2(-ahead.x,-ahead.z)
		var clearance := .84 if car else .23
		var moving := not body.test_move(body.global_transform,delta+ahead*clearance,null,.005,true)
		if moving:
			offset = fposmod(offset+rate*dt,route.total)
			body.position = target
			stuck = 0.0
		else:
			body.rotation.y = previous
			stuck += dt
			# A parcel van can park on the pavement. Locals turn around.
			if not car and stuck > 1.65:
				rate = -rate
				stuck = 0.0
		if car:
			(body as TouringCar).brake_lamps.visible = not moving
		else:
			(body as Walker).animate(absf(rate) if moving else 0.0,dt)


var residents: Array[Resident] = []


func populate() -> void:
	var coats := ["f85b45","1f8384","59689f","ffc154","2da585","d26c83"]
	for i in range(4):
		var sidewalk := Route.new(District.BLOCKS[i],16.32,.8)
		for j in range(3):
			var person := Walker.new()
			var pattern := i*3+j
			person.build(Color(coats[pattern%6]),pattern)
			add_child(person)
			residents.append(Resident.new(person,sidewalk,(.096+.03*i+.333*j)*sidewalk.total,1.46, false))
	var ring := Route.new(Vector3.ZERO,45.72,4.85)
	var inward := Route.new(Vector3.ZERO,50.28,5.85)
	for i in range(5):
		var car := TouringCar.new()
		car.build(Color(coats[i]),false)
		add_child(car)
		var route := ring if i<3 else inward
		var fraction: float = [.11,.47,.83,.252,.698][i]
		residents.append(Resident.new(car,route,route.total*fraction,6.1 if i<3 else -7.7,true))


func tick(dt: float) -> void:
	for person in residents:
		person.tick(dt)


func reset() -> void:
	for person in residents:
		person.reset()
