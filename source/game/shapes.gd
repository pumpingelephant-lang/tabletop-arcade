class_name Shapes
extends RefCounted
## A little flat-colour mesh builder. Hundreds of pieces can share one surface.
## The fixed shade on each face replaces realtime lights on small mobile GPUs.

var vertices := PackedVector3Array()
var paints := PackedColorArray()
var triangles := PackedInt32Array()
var base := Transform3D.IDENTITY
var pale := Color("fff3d1")


func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ink: Color) -> void:
	var i := vertices.size()
	vertices.append_array(PackedVector3Array([base * a, base * b, base * c, base * d]))
	paints.append_array(PackedColorArray([ink, ink, ink, ink]))
	triangles.append_array(PackedInt32Array([i, i+1, i+2, i+2, i+3, i]))


func tri(a: Vector3, b: Vector3, c: Vector3, ink: Color) -> void:
	var i := vertices.size()
	vertices.append_array(PackedVector3Array([base * a, base * b, base * c]))
	paints.append_array(PackedColorArray([ink, ink, ink]))
	triangles.append_array(PackedInt32Array([i, i+1, i+2]))


func shade(tint: Color, amount: float) -> Color:
	return tint.lerp(Color("2f354d"), amount)


func box(mid: Vector3, size: Vector3, color: Color, angle := 0.0) -> void:
	var x := Vector3.RIGHT.rotated(Vector3.UP, angle) * size.x * .5
	var y := Vector3.UP * size.y * .5
	var z := Vector3.BACK.rotated(Vector3.UP, angle) * size.z * .5
	var a := mid-x-y-z
	var b := mid+x-y-z
	var c := mid+x-y+z
	var d := mid-x-y+z
	var h := y*2
	face(a+h,b+h,c+h,d+h,color)
	face(c,d,d+h,c+h,shade(color,.06))
	face(a,b,b+h,a+h,shade(color,.19))
	face(d,a,a+h,d+h,shade(color,.13))
	face(b,c,c+h,b+h,shade(color,.24))
	face(a,d,c,b,shade(color,.32))


func plate(mid: Vector3, w: float, depth: float, color: Color, angle := 0.0) -> void:
	var x := Vector3.RIGHT.rotated(Vector3.UP, angle) * w * .5
	var z := Vector3.BACK.rotated(Vector3.UP, angle) * depth * .5
	face(mid-x-z,mid+x-z,mid+x+z,mid-x+z,color)


## A façade detail seen from the street only needs one face instead of a box.
func panel(mid: Vector3, size: Vector3, color: Color) -> void:
	var u := Vector3.RIGHT*size.x*.5
	var v := Vector3.UP*size.y*.5
	var p := mid+Vector3.BACK*size.z*.5
	face(p-u-v,p+u-v,p+u+v,p-u+v,color)


func disk(mid: Vector3, rx: float, rz: float, color: Color, sides := 14) -> void:
	for k in range(sides):
		var a := TAU*k/sides
		var b := TAU*(k+1)/sides
		tri(mid,mid+Vector3(rx*cos(a),0,rz*sin(a)),mid+Vector3(rx*cos(b),0,rz*sin(b)),color)


func tube(p: Vector3, q: Vector3, r1: float, r2: float, color: Color, sides := 8) -> void:
	var axis := (q-p).normalized()
	var first := Vector3.RIGHT if absf(axis.y) > .96 else axis.cross(Vector3.UP).normalized()
	first = (first-axis*first.dot(axis)).normalized()
	var second := first.cross(axis)
	for i in range(sides):
		var a := TAU*i/sides
		var b := TAU*(i+1)/sides
		var x := first*cos(a)+second*sin(a)
		var z := first*cos(b)+second*sin(b)
		var shade_factor := .135 + .115 * cos(a+.3)
		face(p+x*r1,p+z*r1,q+z*r2,q+x*r2,shade(color,shade_factor))
		if r2 > 0:
			tri(q,q+x*r2,q+z*r2,color)
		tri(p,p+x*r1,p+z*r1,shade(color,.27))


func post(mid: Vector3, radius: float, height: float, color: Color, sides := 8) -> void:
	var up := Vector3.UP*height*.5
	tube(mid-up,mid+up,radius,radius,color,sides)


func bake(parent: Node3D, label := "Mesh") -> MeshInstance3D:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_COLOR] = paints
	data[Mesh.ARRAY_INDEX] = triangles
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0,mat)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.name = label
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node


static func collider(body: CollisionObject3D, pos: Vector3, size: Vector3) -> CollisionShape3D:
	var hit := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	hit.shape = shape
	hit.position = pos
	body.add_child(hit)
	return hit
