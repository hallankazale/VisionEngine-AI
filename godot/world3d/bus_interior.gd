extends Reference

func cube(parent, pos, dimensions, color):
	var node = MeshInstance.new()
	var mesh = CubeMesh.new()
	mesh.size = dimensions
	node.mesh = mesh
	var mat = SpatialMaterial.new()
	mat.albedo_color = color
	node.material_override = mat
	parent.add_child(node)
	node.translation = pos
	return node

func build_cabin(shot, wipers, story_time = "02:47"):
	var dark = Color(0.12,0.14,0.17)
	var trim = Color(0.25,0.28,0.30)
	var glow = Color(0.25,0.8,0.52)
	var model_path = "res://world3d/generated/bus_cabin.glb"
	var generated = ResourceLoader.exists(model_path)
	if generated:
		var model = load(model_path).instance()
		shot.add_child(model)
	else:
		cube(shot,Vector3(0,1.12,-1.65),Vector3(3.2,0.5,0.85),dark)
		cube(shot,Vector3(0,3.1,-1.9),Vector3(3.3,0.25,0.45),trim)
	for side in [-1,1]:
		if not generated:
			cube(shot,Vector3(side*1.5,2.15,-2),Vector3(0.16,1.9,0.18),trim)
		cube(shot,Vector3(side*1.45,1.65,-1.9),Vector3(0.25,0.38,0.08),Color(0.25,0.35,0.42))
	var wheel = Spatial.new()
	shot.add_child(wheel)
	wheel.translation = Vector3(-0.27,1.53,-1.13)
	wheel.rotation_degrees.x = -20
	for i in range(24):
		var angle = i*PI*2/24
		var segment = cube(wheel,Vector3(cos(angle)*0.29,sin(angle)*0.29,0),Vector3(0.095,0.055,0.055),Color(0.045,0.05,0.06))
		segment.rotation.z = angle+PI/2
	cube(wheel,Vector3(0,0,0),Vector3(0.5,0.06,0.07),dark)
	cube(wheel,Vector3(0,-0.12,0),Vector3(0.06,0.25,0.07),dark)
	if not generated:
		cube(shot,Vector3(-0.28,1.43,-1.65),Vector3(0.65,0.2,0.1),trim)
	for i in range(0 if generated else 7):
		var lamp = cube(shot,Vector3(-0.54+i*0.085,1.46,-1.58),Vector3(0.045,0.045,0.015),glow)
		lamp.material_override.flags_unshaded = true
	var device = cube(shot,Vector3(0.48,1.54,-1.55),Vector3(0.43,0.24,0.22),dark)
	var display = cube(device,Vector3(0,0.045,0.12),Vector3(0.30,0.065,0.02),glow)
	display.material_override.flags_unshaded = true
	var radio_led = cube(device,Vector3(0.16,-0.06,0.12),Vector3(0.035,0.035,0.02),Color(1,0.3,0.08))
	radio_led.material_override.flags_unshaded = true
	for i in range(4):
		cube(device,Vector3(-0.13+i*0.075,-0.055,0.12),Vector3(0.045,0.045,0.025),trim)
	for side in [-1,1]:
		var pivot = Spatial.new()
		shot.add_child(pivot)
		pivot.translation = Vector3(side*0.58,1.47,-2.05)
		cube(pivot,Vector3(0,0.38,0),Vector3(0.035,0.76,0.035),dark)
		wipers.append(pivot)

	# Clock faces the driver. The time is configurable for each story.
	var clock = MeshInstance.new()
	var face = QuadMesh.new()
	face.size = Vector2(0.27,0.10)
	clock.mesh = face
	var clock_mat = SpatialMaterial.new()
	clock_mat.flags_unshaded = true
	clock_mat.albedo_texture = clock_texture(story_time)
	clock.material_override = clock_mat
	shot.add_child(clock)
	clock.translation = Vector3(0.03,1.62,-1.49)
	return radio_led

func clock_texture(value):
	var image = Image.new()
	image.create(128,48,false,Image.FORMAT_RGB8)
	image.fill(Color(0.025,0.045,0.035))
	var digits = {"0":[0,1,2,3,4,5],"1":[1,2],"2":[0,1,6,4,3],"3":[0,1,6,2,3],"4":[5,6,1,2],"5":[0,5,6,2,3],"6":[0,5,6,4,2,3],"7":[0,1,2],"8":[0,1,2,3,4,5,6],"9":[0,1,2,3,5,6]}
	var segments = [Rect2(3,2,12,3),Rect2(15,5,3,14),Rect2(15,23,3,14),Rect2(3,37,12,3),Rect2(0,23,3,14),Rect2(0,5,3,14),Rect2(3,19,12,3)]
	var x = 8
	for i in range(value.length()):
		var ch = value.substr(i,1)
		if ch == ":":
			image.fill_rect(Rect2(x,15,3,3),Color(0.3,1,0.55))
			image.fill_rect(Rect2(x,29,3,3),Color(0.3,1,0.55))
			x += 10
		elif digits.has(ch):
			for s in digits[ch]:
				var rect = segments[s]
				rect.position += Vector2(x,3)
				image.fill_rect(rect,Color(0.3,1,0.55))
			x += 24
	var tex = ImageTexture.new()
	tex.create_from_image(image,0)
	return tex
