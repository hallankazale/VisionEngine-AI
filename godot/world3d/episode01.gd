extends Spatial

var elapsed = 0.0
var stage = -1
var shot: Spatial
var camera: Camera
var road: Spatial
var bus: Spatial
var radio: AudioStreamPlayer
var caption: Label
var terminal = preload("res://world3d/terminal.tscn")
var woman: Spatial
var narration: AudioStreamPlayer
var wipers = []
var radio_led: MeshInstance

func _ready():
	var ui = CanvasLayer.new()
	add_child(ui)
	caption = Label.new()
	ui.add_child(caption)
	caption.rect_position = Vector2(16, 540)
	caption.rect_size = Vector2(328, 80)
	caption.autowrap = true
	caption.align = Label.ALIGN_CENTER
	radio = AudioStreamPlayer.new()
	add_child(radio)
	narration = AudioStreamPlayer.new()
	add_child(narration)
	switch_shot(0)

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

func switch_shot(next):
	stage = next
	wipers.clear()
	if is_instance_valid(shot):
		remove_child(shot)
		shot.queue_free()
	if stage == 0:
		shot = terminal.instance()
		shot.use_external_assets = false
		add_child(shot)
		play_voice("01_gancho")
		caption.text = "Naquela madrugada, recebi uma mensagem que jamais deveria ter ouvido."
		return
	shot = Spatial.new()
	add_child(shot)
	var env = WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.025,0.035,0.06)
	env.environment.ambient_light_color = Color(0.45,0.55,0.7)
	env.environment.ambient_light_energy = 0.65
	shot.add_child(env)
	camera = Camera.new()
	shot.add_child(camera)
	camera.current = true
	camera.fov = 78
	camera.translation = Vector3(0,2.3,0)
	camera.look_at(Vector3(0,0.0,-12),Vector3.UP)
	road = Spatial.new()
	shot.add_child(road)
	cube(road,Vector3(0,-0.1,-60),Vector3(8,0.2,150),Color(0.12,0.13,0.15))
	for i in range(30):
		cube(road,Vector3(0,0.02,-i*5),Vector3(0.12,0.02,2.5),Color(0.75,0.72,0.5))
		for side in [-1,1]:
			cube(road,Vector3(side*6,2,-i*5),Vector3(0.5,4,0.5),Color(0.13,0.10,0.08))
			cube(road,Vector3(side*6,4,-i*5),Vector3(3,3,3),Color(0.05,0.12,0.09))
	var light = SpotLight.new()
	shot.add_child(light)
	light.translation = Vector3(0,1.5,0)
	light.rotation_degrees.x = -8
	light.spot_range = 45
	light.spot_angle = 38
	light.light_energy = 2
	build_cabin()
	if stage == 1:
		camera.look_at(Vector3(0.48,1.55,-2.0),Vector3.UP)
		caption.text = "AVISO PELO RADIO"
		var audio_path = "res://carlos_rig/01_aviso.ogg"
		if ResourceLoader.exists(audio_path):
			radio.stream = load(audio_path)
			radio.play()
	elif stage == 2:
		caption.text = "A estrada estava completamente deserta."
		play_voice("02_estrada")
	else:
		cube(road,Vector3(4,1.4,-20),Vector3(0.12,2.8,0.12),Color(0.3,0.3,0.3))
		cube(road,Vector3(4,2.8,-20),Vector3(0.8,0.5,0.12),Color(0.15,0.3,0.6))
		woman = make_woman(road)
		woman.translation = Vector3(3,0,-20)
		woman.rotation_degrees.y = 0
		cube(road,Vector3(4.5,1.5,-21),Vector3(0.12,3,2.8),Color(0.19,0.22,0.24))
		cube(road,Vector3(3.7,3,-21),Vector3(2,0.15,3),Color(0.25,0.28,0.3))
		camera.look_at(Vector3(2.2,1.1,-12),Vector3.UP)
		play_voice("03_ponto")
		caption.text = "Aquele ponto havia sido desativado ha vinte anos."

func _process(delta):
	elapsed += delta
	var next = 0 if elapsed < 8 else (1 if elapsed < 23 else (2 if elapsed < 40 else 3))
	if next != stage:
		switch_shot(next)
	for pivot in wipers:
		pivot.rotation.z = sin(elapsed*2.8)*0.65
	if stage == 1 and is_instance_valid(radio_led):
		radio_led.visible = radio.playing and sin(elapsed*12)>-0.6
	if stage == 2:
		road.translation.z = fmod((elapsed-23)*8,65)
	elif stage == 3:
		road.translation.z = min((elapsed-40)*1.1,9)
		if is_instance_valid(woman):
			woman.rotation.z = sin(elapsed*1.3)*0.015
	if elapsed >= 60:
		caption.text = "CONTINUA..."
		set_process(false)

func play_voice(clip):
	narration.stop()
	for ext in [".ogg", ".wav", ".mp3"]:
		var path = "res://world3d/audio/" + clip + ext
		if ResourceLoader.exists(path):
			narration.stream = load(path)
			narration.play()
			return

func rounded(parent, pos, radius, height, color):
	var node = MeshInstance.new()
	var mesh = CapsuleMesh.new()
	mesh.radius = radius
	mesh.mid_height = height
	mesh.radial_segments = 8
	mesh.rings = 3
	node.mesh = mesh
	var mat = SpatialMaterial.new()
	mat.albedo_color = color
	node.material_override = mat
	parent.add_child(node)
	node.translation = pos
	return node

func make_woman(parent):
	var person = Spatial.new()
	parent.add_child(person)
	var coat = Color(0.23,0.19,0.23)
	var skin = Color(0.67,0.55,0.46)
	var skirt = MeshInstance.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = 0.18
	mesh.bottom_radius = 0.34
	mesh.height = 0.8
	mesh.radial_segments = 10
	skirt.mesh = mesh
	var mat = SpatialMaterial.new()
	mat.albedo_color = coat
	skirt.material_override = mat
	person.add_child(skirt)
	skirt.translation.y = 0.63
	rounded(person,Vector3(0,1.16,0),0.21,0.22,coat)
	rounded(person,Vector3(0,1.57,0),0.13,0.10,skin)
	rounded(person,Vector3(0,1.66,-0.045),0.14,0.08,Color(0.64,0.65,0.66))
	for side in [-1,1]:
		var arm = rounded(person,Vector3(side*0.25,1.12,0),0.065,0.30,coat)
		arm.rotation_degrees.z = side*9
		rounded(person,Vector3(side*0.28,0.87,0),0.045,0.04,skin)
		cube(person,Vector3(side*0.12,0.09,0.05),Vector3(0.16,0.18,0.25),Color(0.06,0.05,0.05))
	return person

func build_cabin():
	var dark = Color(0.12,0.14,0.17)
	var trim = Color(0.25,0.28,0.30)
	var glow = Color(0.25,0.8,0.52)
	cube(shot,Vector3(0,1.12,-1.65),Vector3(3.2,0.5,0.85),dark)
	cube(shot,Vector3(0,3.1,-1.9),Vector3(3.3,0.25,0.45),trim)
	for side in [-1,1]:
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
	cube(shot,Vector3(-0.28,1.43,-1.65),Vector3(0.65,0.2,0.1),trim)
	for i in range(7):
		var lamp = cube(shot,Vector3(-0.54+i*0.085,1.46,-1.58),Vector3(0.045,0.045,0.015),glow)
		lamp.material_override.flags_unshaded = true
	var device = cube(shot,Vector3(0.48,1.54,-1.55),Vector3(0.43,0.24,0.22),dark)
	var display = cube(device,Vector3(0,0.045,0.12),Vector3(0.30,0.065,0.02),glow)
	display.material_override.flags_unshaded = true
	radio_led = cube(device,Vector3(0.16,-0.06,0.12),Vector3(0.035,0.035,0.02),Color(1,0.3,0.08))
	radio_led.material_override.flags_unshaded = true
	for i in range(4):
		cube(device,Vector3(-0.13+i*0.075,-0.055,0.12),Vector3(0.045,0.045,0.025),trim)
	for side in [-1,1]:
		var pivot = Spatial.new()
		shot.add_child(pivot)
		pivot.translation = Vector3(side*0.58,1.47,-2.05)
		cube(pivot,Vector3(0,0.38,0),Vector3(0.035,0.76,0.035),dark)
		wipers.append(pivot)
