extends "res://qa/smoke.gd"
## Demonstration for recording only. Uses the same movement path as QA.
var stills := false
var running := false
var tick := 0
var peaks := 0

func _physics_process(_dt):
	if running:
		tick += 1
		if stills and tick in [68,332,501,635,791,901,1050,1190,1320,1530,2210,2940,3630]:
			save_view.call_deferred(tick)
		if tick%300==0:
			print("frame: ",tick," pos ",scene.active().position," status ",scene.task.phase," fps ",Engine.get_frames_per_second())
			peaks=maxi(peaks,RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
	return false

func save_view(frame: int):
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("user://frame"+str(frame)+".png")

func orbit(amount: Vector2, ticks: int) -> void:
	var middle: Vector2 = scene.hud.size*.5
	touch(5,middle,true)
	for j in range(ticks):
		drag(5,middle,amount/ticks)
		await physics_frame
	release(5)

func run():
	await frames(8)
	running=true
	stills="--stills" in OS.get_cmdline_user_args()
	await frames(110)
	await orbit(Vector2(156,17),103)
	await frames(38)
	await orbit(Vector2(-162,-14),110)
	await walk_to(Vector3(-6.68,0,23.36),140)
	check(scene.task.phase==Delivery.Phase.TRAVEL,"first pickup")
	await frames(103)
	press(scene.hud.action_center())
	await frames(90)
	await drive_route()
	check(scene.task.phase==Delivery.Phase.WON,"first crossing")
	await frames(182)
	press(scene.hud.size*.5+Vector2(0,55))
	await frames(67)
	await walk_to(Vector3(-6.68,0,23.36),130)
	await frames(62)
	press(scene.hud.action_center())
	await frames(39)
	touch(2,scene.hud.size-Vector2(193,84),true)
	await frames(73)
	release(2)
	await frames(167)
	press(scene.hud.action_center())
	check(not scene.car.controlled, "stepped out")
	await frames(93)
	press(scene.hud.pause_anchor())
	await frames(152)
	press(scene.hud.size*.5+Vector2(0,55))
	await frames(31)
	await orbit(Vector2(-117,3),64)
	await orbit(Vector2(117,-3),63)
	await walk_to(Vector3(-4.85,0,19.6),195)
	await walk_to(Vector3(-4.35,0,2.2),215)
	await orbit(Vector2(283,18),106)
	await walk_to(Vector3(48.93,0,2.85),780)
	await orbit(Vector2(-286,-4),93)
	await walk_to(scene.task.finish,795)
	check(scene.task.phase==Delivery.Phase.WON,"walking ending")
	await frames(214)
	print("Length ",tick/60.0,"s  Peak draw snapshot ",peaks,"  Failures ",errors)
	quit(errors)
