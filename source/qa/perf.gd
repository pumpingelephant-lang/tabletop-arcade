extends "res://qa/smoke.gd"
var began := 0
var frames_done := 0
var time0 := 0
var timings := []
var calls := []
var triangles := []
var mode := ""
var rows := []

func _process(_unused):
	if mode=="":
		return false
	var now:=Time.get_ticks_usec()
	if time0>0:
		timings.append((now-time0)/1000.0)
		calls.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		triangles.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	else:
		began=now
	time0=now
	frames_done+=1
	return false

func sample(label:String):
	mode=label
	time0=0
	frames_done=0
	timings.clear()
	calls.clear()
	triangles.clear()

func report():
	var length:float=(time0-began)/1.0e6
	var fps:float=(frames_done-1)/length
	timings.sort()
	var data={"mode":mode,"seconds":length,"fps":fps,"frames":frames_done-1,"median_ms":timings[floori(timings.size()*.5)],"p95_ms":timings[floori(timings.size()*.95)],"peak_draw_calls":calls.max(),"peak_primitives":triangles.max(),"viewport":str(root.size)}
	print("BENCH  ",data)
	rows.append(data)
	mode=""

func run():
	await frames(185)
	sample("On foot")
	await orbit(Vector2(-65,12),68)
	await orbit(Vector2(65,-12),96)
	await walk_to(Vector3(-6.68,0,23.36),131)
	await frames(130)
	report()
	press(scene.hud.action_center())
	await frames(51)
	sample("Driving")
	await drive_route()
	report()
	print("Reached B: ",scene.task.phase==Delivery.Phase.WON)
	var path := "user://timings.json"
	var file:=FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(rows,"  "))
	file.close()
	await frames(40)
	quit()
func orbit(amount: Vector2, ticks: int) -> void:
	var middle: Vector2 = scene.hud.size*.5
	touch(5,middle,true)
	for j in range(ticks):
		drag(5,middle,amount/ticks)
		await physics_frame
	release(5)

