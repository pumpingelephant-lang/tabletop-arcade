class_name Delivery
extends Node3D
## The session passes a route to begin(). To add a second delivery, create
## another route in session.gd and call begin() when the first is complete.

enum Phase {PICKUP, TRAVEL, WON, LOST}
var start: Vector3
var finish: Vector3
var remaining: float
var limit: float
var phase: Phase
var marker := Node3D.new()
var arrow: Node3D
var elapsed := 0.0
var destination_label := ""
var destination_hint := ""
var pickup_hint := ""


func begin(job: Dictionary) -> void:
	start = job.pickup
	finish = job.drop
	remaining = job.seconds
	limit = remaining
	destination_label = job.title
	pickup_hint = job.hint_a
	destination_hint = job.hint_b
	phase = Phase.PICKUP
	elapsed = 0.0
	if marker.get_parent() == null:
		add_child(marker)
	point_to(start,Color("ffcc39"))


func point_to(p: Vector3, color: Color) -> void:
	for item in marker.get_children():
		marker.remove_child(item)
		item.queue_free()
	marker.show()
	marker.position = p
	var ring := Shapes.new()
	# Keep the center clear so the courier can see the road.
	for i in range(24):
		var angle := TAU*i/24
		ring.plate(Vector3(0,.177,1.44).rotated(Vector3.UP,angle),.323,.229,color,angle)
	if phase == Phase.PICKUP:
		ring.box(Vector3(0,.445,0),Vector3(.77,.57,.64),Color("ce672c"))
		ring.box(Vector3(0,.456,0),Vector3(.81,.126,.657),Color("fff8cf"))
		ring.box(Vector3(0,.469,0),Vector3(.139,.559,.671),Color("ffe3a1"))
	ring.bake(marker,"BeaconCircle")
	arrow = Node3D.new()
	marker.add_child(arrow)
	var gem := Shapes.new()
	gem.tube(Vector3(0,-.43,0),Vector3(0,.13,0),0,.34,color,6)
	gem.tube(Vector3(0,.13,0),Vector3(0,.40,0),.34,0,Color("fff7cd"),6)
	gem.bake(arrow,"Postmark")


func ended() -> bool:
	return phase == Phase.WON or phase == Phase.LOST


func target() -> Vector3:
	return start if phase==Phase.PICKUP else finish


func tick(actor: Node3D, driving: bool, dt: float) -> void:
	elapsed += dt
	arrow.position.y = (1.68 if phase==Phase.PICKUP else 2.73)+.14*sin(elapsed*3.5)
	arrow.rotation.y = elapsed*2
	if phase == Phase.PICKUP:
		if not driving and actor.position.distance_to(start) < 1.69:
			phase = Phase.TRAVEL
			point_to(finish,Color("4dfbd0"))
	elif phase == Phase.TRAVEL:
		remaining = maxf(0.0,remaining-dt)
		if actor.position.distance_to(finish) < (3.7 if driving else 2.78):
			phase = Phase.WON
			marker.hide()
		elif remaining <= 0:
			phase = Phase.LOST
			marker.hide()
