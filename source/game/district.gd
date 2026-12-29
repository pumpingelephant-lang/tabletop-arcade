class_name District
extends Node3D
## Streets are 48 m apart. One shell per block and one detail mesh per façade.
## The edge of the walkable world is a breakwater. Boats beyond it are scenery.

const ROAD := Color("506070")
const PAINT := Color("eee2be")
const WATER := Color("2bb1b1")
const DARK := Color("23394b")
const ROOF := Color("bd573e")
const GLASS := Color("255570")
const CURB := Color("efcb9e")
const GREEN := Color("1c8476")
const WHITE := Color("ffedca")
const BLOCKS := [Vector3(-24,0,24), Vector3(24,0,24), Vector3(-24,0,-24), Vector3(24,0,-24)]
const PANELS := ["f1aa73","eee0b8","e87752","64b8ac","f3cc77","e4a5a0","91bccc","ffdbaf"]
const SHOP_NAMES := ["POSTE", "PANINO", "DEL MAR", "LEMON", "BAGNO", "MOTO", "VISTA", "GINGER"]
const AWNINGS := ["e84835","168575","3361a1","e89b2a","ba5951","137867","ef6942","317ba5"]
var walls := StaticBody3D.new()
var overhang := StaticBody3D.new()
var rng := RandomNumberGenerator.new()
var shop_meshes: Array[MeshInstance3D] = []
var outward: Array[Plane] = []


func trim_hidden_faces(camera: Vector3) -> void:
	# Keep silhouettes. Only drop windows and fittings behind their own wall.
	for i in shop_meshes.size():
		shop_meshes[i].visible = outward[i].distance_to(camera)>-.35


func build() -> void:
	rng.seed = 981
	walls.name = "CityColliders"
	add_child(walls)
	# Camera-only safety volume. People and vehicles can pass below the cloth.
	overhang.name = "AwningBounds"
	overhang.collision_layer = 16
	overhang.collision_mask = 0
	add_child(overhang)
	sky()
	shore()
	avenues()
	for i in range(BLOCKS.size()):
		block(BLOCKS[i],i)


func sky() -> void:
	var weather := WorldEnvironment.new()
	var env := Environment.new()
	var dome := Sky.new()
	var mat := ProceduralSkyMaterial.new()
	mat.sky_top_color = Color("2995c3")
	mat.sky_horizon_color = Color("a5e5eb")
	mat.sky_curve = .32
	mat.ground_horizon_color = Color("a5e5eb")
	mat.ground_bottom_color = WATER
	mat.sun_angle_max = 0
	dome.sky_material = mat
	env.background_mode = Environment.BG_SKY
	env.sky = dome
	env.ambient_light_source = Environment.AMBIENT_SOURCE_DISABLED
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	weather.environment = env
	add_child(weather)


func shore() -> void:
	var b := Shapes.new()
	b.plate(Vector3(0,-.93,0),560,560,WATER)
	for k in range(460):
		var x := rng.randf_range(-124,124)
		var z := rng.randf_range(-124,124)
		if maxf(absf(x),absf(z)) > 57:
			b.plate(Vector3(x,-.91,z),rng.randf_range(.4,3.4),.14,Color("70d9cb"))
	for k in range(24):
		var a := k*TAU/24
		var p := Vector3(cos(a),0,sin(a))*rng.randf_range(132,177)
		var h := rng.randf_range(14,37)
		b.tube(p-Vector3.UP*4,p+Vector3.UP*h,41,5,Color("7abec4").lerp(Color("95cfd1"),rng.randf()),7)
		if k%2 == 0:
			p.y = 38 + rng.randf_range(-8,10)
			b.box(p,Vector3(24,3,12),Color("edf8ef"))
			b.box(p+Vector3(4,3,0),Vector3(11,3,9),Color("fffcee"))
	for pos in [Vector3(66,0,17),Vector3(22,0,-68),Vector3(-72,0,9),Vector3(-22,0,73),Vector3(-15,0,-89)]:
		boat(b,pos)
	b.base = Transform3D.IDENTITY
	b.box(Vector3(0,-.75,0),Vector3(114,1.45,114),Color("af8866"))
	# A striped beacon identifies the northeast corner from several streets.
	b.base = Transform3D(Basis.IDENTITY,Vector3(54,0,-54))
	b.post(Vector3.UP*.38,3.3,.9,Color("e1b57f"),12)
	for i in range(5):
		b.tube(Vector3.UP*(.8+3*i),Vector3.UP*(3.8+3*i),2.8-.25*i,2.55-.25*i,
				Color("e75234") if i%2 else WHITE,12)
	b.post(Vector3.UP*15.95,2.3,.32,DARK,12)
	b.post(Vector3.UP*17.05,1.14,2.1,Color("ffcb56"),10)
	b.tube(Vector3.UP*18,Vector3.UP*19.8,1.9,.17,ROOF,10)
	b.post(Vector3.UP*20.2,.075,1.7,DARK)
	Shapes.collider(walls,Vector3(54,8,-54),Vector3(6.65,16,6.65))
	b.bake(self,"SeaAndBeacon")


func boat(b: Shapes, pos: Vector3) -> void:
	b.base = Transform3D(Basis(Vector3.UP,rng.randf_range(-2,2)),pos)
	b.box(Vector3(0,-.48,0),Vector3(6,.86,2.2),WHITE)
	b.box(Vector3(0,-.2,0),Vector3(6.12,.22,2.29),DARK)
	b.post(Vector3.UP*3.6,.07,7.3,DARK)
	b.tri(Vector3(.1,.45,0),Vector3(.1,7,0),Vector3(2.8,.45,0),WHITE)
	b.tri(Vector3(-.15,.5,0),Vector3(-.15,5.4,0),Vector3(-2.2,.5,0),Color("ff9562"))


func avenues() -> void:
	var b := Shapes.new()
	b.plate(Vector3.ZERO,113.94,113.94,ROAD)
	for yaw in [0.0,PI/2]:
		b.base = Transform3D(Basis(Vector3.UP,yaw),Vector3.ZERO)
		for x in [-48,0,48]:
			for z in [-24,24]:
				for j in range(-4,5):
					b.plate(Vector3(x,.014,z+3*j),.145,1.28,Color("ffce68"))
				for side in [-1,1]:
					b.plate(Vector3(x+side*4.9,.012,z),.09,36.5,PAINT)
					b.plate(Vector3(x,.013,z+15*side),8.5,.14,WHITE)
					for k in range(10):
						b.plate(Vector3(x-4.14+.92*k,.012,z+16.6*side),.51,2.18,PAINT)
		for side in [-1,1]:
			var edge := Vector3(55.22*side,.035,0)
			b.box(edge,Vector3(3.47,.124,106.99),CURB)
			b.box(Vector3(56.57*side,.32,0),Vector3(.58,.69,113.7),Color("f5daaa"))
			Shapes.collider(walls,b.base * Vector3(56.8*side,2,0),
				abs(b.base.basis*Vector3(1.15,8,115)))
			for i in range(-10,11):
				b.post(Vector3(56.55*side,.77,i*5),.12,.5,DARK)
			for i in [-38,-18,15,36]:
				var p := Vector3(55.12*side,.11,i)
				if side > 0 and yaw == 0 and i < -30:
					continue
				palm(b,p,rng.randf_range(4.4,6.1))
	for x in [-55.23,55.23]:
		for z in [-55.23,55.23]:
			b.base = Transform3D.IDENTITY
			b.box(Vector3(x,.034,z),Vector3(3.48,.121,3.48),CURB)
	# Finger pier just beyond the delivery zone.
	b.base = Transform3D.IDENTITY
	for k in range(22):
		b.box(Vector3(57.26+k*.58,-.03,-37.5),Vector3(.56,.28,5.5),Color("ae6748") if k%2 else Color("cc8558"))
	for j in range(5):
		for side in [-1,1]:
			b.post(Vector3(57.3+j*3,.12,-37.5+side*2.67),.22,2.6,DARK)
	boat(b,Vector3(67,0,-31.9))
	b.base = Transform3D.IDENTITY
	signboard("FERRY",Vector3(55.2,3.1,-38.2),-PI/2,.014)
	b.box(Vector3(55.35,3.1,-38.2),Vector3(.16,1.28,4),GREEN)
	for z in [-40,-36.4]:
		b.post(Vector3(55.35,1.55,z),.09,3,DARK)
		Shapes.collider(walls,Vector3(55.35,1.55,z),Vector3(.23,3,.23))
	b.bake(self,"Boardwalk")


func block(center: Vector3, index: int) -> void:
	var b := Shapes.new()
	# A slightly raised pavement, with bodies kept on a flat movement plane.
	b.box(center+Vector3.UP*.043,Vector3(37,.152,37),Color("f3d5a7"))
	b.plate(center+Vector3.UP*.124,36.2,36.2,Color("e2bd91"))
	b.plate(center+Vector3.UP*.129,33.8,33.8,Color("d7af86"))
	Shapes.collider(overhang,center+Vector3.UP*2.97,Vector3(32.63,1.26,32.63))
	Shapes.collider(walls,center+Vector3.UP*6,Vector3(29.7,12,29.7))
	b.box(center+Vector3.UP*3.36,Vector3(29.5,6.72,29.5),Color("dfaa7d"))
	for i in range(4):
		var detail := Shapes.new()
		var yaw := i*PI/2
		b.base = Transform3D(Basis(Vector3.UP,yaw),center)
		detail.base = b.base
		# Sidewalk score lines and a thin strip of shadow under the eaves.
		for j in range(-8,9):
			b.plate(Vector3(j*2,.135,16.6),.025,3.76,Color("b49277"))
		b.plate(Vector3(0,.137,15.2),30.2,1.15,Color("b28e74"))
		if (i+index)%2 == 0:
			b.plate(Vector3(0,.14,16.1),29.6,.98,Color("bb9e7f"))
		for side in [-1,1]:
			var id := (index*3+i*2+(1 if side>0 else 0)) % 8
			if index == 0 and i == 1 and side == 1:
				id = 0
			var height := 2 + ((index+i+(1 if side<0 else 0))%3)
			facade(b,detail,side*7.4,id,height,yaw)
		shop_meshes.append(detail.bake(self,"Windows%d_%d"%[index,i]))
		outward.append(Plane(b.base.basis.z,center+b.base.basis.z*14.7))
		lamp(b,Vector3(13.45,.13,17.82))
		if index==0 and i==1:
			var letterbox := Vector3(7.0,.13,15.38)
			b.post(letterbox+Vector3.UP*.61,.311,1.19,Color("e7543b"),10)
			b.post(letterbox+Vector3.UP*1.17,.35,.153,Color("91352b"),10)
			b.box(letterbox+Vector3(.05,.946,.28),Vector3(.304,.076,.066),DARK)
			Shapes.collider(walls,b.base*(letterbox+Vector3.UP*.58),Vector3(.64,1.24,.64))
		if not (index == 0 and i == 1):
			palm(b,Vector3(-4.1,.13,17.83),rng.randf_range(4.45,5.1))
		planter(b,Vector3(-12,.15,17.48))
		if i%2 == 0:
			bench(b,Vector3(5.6,.14,17.5))
	b.base = Transform3D.IDENTITY
	b.bake(self,"Arcade%d"%index)


func facade(shell: Shapes, b: Shapes, x: float, id: int, floors: int, yaw: float) -> void:
	var wall := Color(PANELS[id])
	var accent := Color(AWNINGS[id])
	var roof := 3.32+floors*2.78
	var w := 14.76
	shell.box(Vector3(x,roof/2,12.68),Vector3(w,roof,4.15),wall)
	shell.box(Vector3(x,roof,12.71),Vector3(w,.38,4.55),WHITE)
	shell.box(Vector3(x,roof+.31,12.7),Vector3(w-.15,.34,4.39),ROOF)
	shell.box(Vector3(x,3.39,14.8),Vector3(w,.25,.35),WHITE)
	shell.box(Vector3(x,3.1,14.79),Vector3(w,.2,.23),b.shade(wall,.22))
	if id%3 == 1:
		shell.box(Vector3(x+2.6,roof+.92,12.3),Vector3(1.83,1.34,1.71),Color("c5764c"))
		shell.box(Vector3(x+2.6,roof+1.62,12.3),Vector3(2.02,.16,1.9),WHITE)
	# Solid coloured awnings and recessed shop doors.
	for col in range(-2,3):
		var u := x+col*2.88
		b.box(Vector3(u,1.89,14.82),Vector3(2.49,2.61,.13),WHITE)
		b.panel(Vector3(u,1.84,14.895),Vector3(2.24,2.28,.08),GLASS)
		b.panel(Vector3(u,1,14.946),Vector3(2.15,.46,.04),Color("478294"))
		b.panel(Vector3(u,2.4,14.956),Vector3(2.29,.083,.04),WHITE)
		b.panel(Vector3(u-.28,1.84,14.957),Vector3(.082,2.22,.036),WHITE)
		for f in range(floors):
			var v := f*2.78+4.79
			b.panel(Vector3(u,v,14.82),Vector3(1.57,1.91,.12),WHITE)
			b.panel(Vector3(u,v,14.91),Vector3(1.27,1.66,.09),GLASS)
			b.panel(Vector3(u,v-.3,14.96),Vector3(1.18,.78,.024),Color("6398a6"))
			b.box(Vector3(u,v-.93,14.86),Vector3(1.78,.15,.41),WHITE)
			b.panel(Vector3(u,v+.11,14.989),Vector3(1.35,.081,.05),WHITE)
			if f == 0 or (id+f)%3 == 0:
				b.box(Vector3(u,v-1.1,15.11),Vector3(2.07,.15,.84),WHITE)
				b.panel(Vector3(u,v-.5,15.47),Vector3(2.07,.15,.084),DARK)
				for k in range(-2,3):
					b.panel(Vector3(u+k*.48,v-.78,15.45),Vector3(.05,.55,.05),DARK)
				if (col+id)%3 == 1:
					b.box(Vector3(u,v-.8,15.23),Vector3(1.42,.36,.39),ROOF)
					b.box(Vector3(u,v-.57,15.23),Vector3(1.48,.22,.4),GREEN)
	for k in range(22):
		var u := x-7.27+k*.66
		var color := accent if k%2 == 0 else WHITE
		b.face(Vector3(u,3.3,14.9),Vector3(u+.66,3.3,14.9),Vector3(u+.66,2.78,16.03),Vector3(u,2.78,16.03),color)
		b.face(Vector3(u,2.78,16.03),Vector3(u+.66,2.78,16.03),Vector3(u+.66,2.54,16.03),Vector3(u,2.54,16.03),b.shade(color,.075))
	if (x > 0 and int(round(yaw/(PI/2))) % 2 == 1) or (x < 0 and is_zero_approx(yaw)):
		b.box(Vector3(x,3,16.04),Vector3(4.6,1,.12),DARK)
		signboard(SHOP_NAMES[id],b.base*Vector3(x,3,16.13),yaw,.012)


func signboard(word: String, center: Vector3, yaw: float, scale_px: float) -> void:
	var label := Label3D.new()
	label.text = word
	label.font_size = 55
	label.pixel_size = scale_px
	label.modulate = Color("fff3c2")
	label.outline_size = 0
	label.double_sided = false
	label.position = center
	label.rotation.y = yaw
	label.visibility_range_end = 48.0
	add_child(label)


func palm(b: Shapes, p: Vector3, height: float) -> void:
	var top := p + Vector3(.5,height,-.3)
	var shadow := Color("b08e72")
	b.disk(p+Vector3(0,.02,0),.69,.57,Color("a78868"))
	b.plate(p+Vector3(.64,.033,-.72),.18,2.07,shadow,-.727)
	for a in range(5):
		b.plate(p+Vector3(1.37,.035,-1.46),1.75,.19,shadow,a*.71)
	b.tube(p,top,.25,.135,Color("a05d3d"),7)
	for i in range(9):
		var dir := Vector3.FORWARD.rotated(Vector3.UP,i*TAU/9)
		var left := dir.cross(Vector3.UP)*.51
		var arch := top+dir*1.12+Vector3.UP*rng.randf_range(.37,.96)
		var tip := top+dir*rng.randf_range(1.88,2.56)-Vector3.UP*.41
		var hue := [Color("1a8571"),Color("2fa473"),Color("71b860")][i%3] as Color
		b.tri(top,arch-left,arch,hue)
		b.tri(top,arch,arch+left,b.shade(hue,.2))
		b.tri(arch-left,arch,tip,hue)
		b.tri(arch,arch+left,tip,b.shade(hue,.22))
	Shapes.collider(walls,b.base*(p+Vector3(.12,1.62,-.12)),Vector3(.46,3.34,.45))


func lamp(b: Shapes, p: Vector3) -> void:
	b.plate(p+Vector3(.73,.024,-.62),.128,1.96,Color("a58c79"),-.86)
	b.plate(p+Vector3(1.45,.026,-1.18),.33,.54,Color("a58c79"),-.77)
	b.post(p+Vector3.UP*1.96,.069,4,DARK)
	b.post(p+Vector3.UP*.38,.16,.76,DARK)
	b.box(p+Vector3(0,3.91,.41),Vector3(.13,.14,.95),DARK)
	b.box(p+Vector3(0,3.79,.87),Vector3(.49,.24,.62),Color("fff1a6"))
	b.box(p+Vector3(0,3.96,.87),Vector3(.59,.115,.72),DARK)
	Shapes.collider(walls,b.base*(p+Vector3.UP*1.97),Vector3(.26,4,.26))


func planter(b: Shapes, p: Vector3) -> void:
	b.box(p+Vector3.UP*.31,Vector3(1.8,.62,.7),ROOF)
	b.box(p+Vector3.UP*.66,Vector3(1.96,.13,.77),WHITE)
	b.box(p+Vector3.UP*.84,Vector3(1.8,.36,.75),GREEN)
	Shapes.collider(walls,b.base*(p+Vector3.UP*.51),abs(b.base.basis*Vector3(1.95,1,.78)))


func bench(b: Shapes, p: Vector3) -> void:
	for x in [-.8,.8]:
		b.box(p+Vector3(x,.27,0),Vector3(.14,.54,.58),DARK)
	b.box(p+Vector3.UP*.56,Vector3(2.24,.12,.62),ROOF)
	b.box(p+Vector3(0,.87,-.3),Vector3(2.24,.44,.1),ROOF)
	Shapes.collider(walls,b.base*(p+Vector3.UP*.54),abs(b.base.basis*Vector3(2.24,1.1,.62)))
