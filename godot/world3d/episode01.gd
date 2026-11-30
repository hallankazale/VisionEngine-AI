extends Spatial

var elapsed = 0.0
var scene_elapsed = 0.0
var scene_duration = 8.0
var clips = ["01_aviso","02_viagem","03_senhora","04_retrovisor","05_radio","06_desespero","07_entidade"]
var fallback = [15.0,23.6,15.3,15.7,17.3,18.2,20.5]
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
var interior = preload("res://world3d/bus_interior.gd").new()
var rain_drops = []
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
	scene_elapsed = 0.0
	scene_duration = fallback[stage]
	play_voice(clips[stage])
	if narration.playing:
		scene_duration = max(0.1,narration.stream.get_length()) + 0.3
	wipers.clear()
	rain_drops.clear()
	if is_instance_valid(shot):
		remove_child(shot)
		shot.queue_free()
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
	radio_led = interior.build_cabin(shot, wipers)
	build_rain()
	if stage == 0:
		road.hide()
		build_depot_view()
		camera.look_at(Vector3(0.48,1.55,-2.0),Vector3.UP)
		caption.text = ""
	elif stage == 1:
		caption.text = ""
	elif stage == 2:
		cube(road,Vector3(4,1.4,-20),Vector3(0.12,2.8,0.12),Color(0.3,0.3,0.3))
		cube(road,Vector3(4,2.8,-20),Vector3(0.8,0.5,0.12),Color(0.15,0.3,0.6))
		woman = make_woman(road)
		woman.translation = Vector3(3,0,-20)
		woman.rotation_degrees.y = 0
		cube(road,Vector3(4.5,1.5,-21),Vector3(0.12,3,2.8),Color(0.19,0.22,0.24))
		cube(road,Vector3(3.7,3,-21),Vector3(2,0.15,3),Color(0.25,0.28,0.3))
		camera.look_at(Vector3(2.2,1.1,-12),Vector3.UP)
		caption.text = ""
	elif stage == 3 or stage == 6:
		build_passenger_area()
		camera.look_at(Vector3(0,1.6,8),Vector3.UP)
		if stage == 6:
			woman = make_woman(shot)
			woman.translation = Vector3(0,0,6)
		caption.text = ""
	elif stage == 4:
		camera.look_at(Vector3(0.48,1.55,-2),Vector3.UP)
		caption.text = ""
	else:
		caption.text = ""

func _process(delta):
	elapsed += delta
	scene_elapsed += delta
	caption.text = "CENA %d/7 | %.1f / %.1f s" % [stage+1, scene_elapsed, scene_duration]
	if scene_elapsed >= scene_duration:
		narration.stop()
		if stage == 6:
			caption.text = "CONTINUA..."
			set_process(false)
			return
		switch_shot(stage+1)
	for drop in rain_drops:
		drop.translation.y -= delta * 7.0
		if drop.translation.y < 0:
			drop.translation.y = 5.0
	for pivot in wipers:
		pivot.rotation.z = sin(elapsed*2.8)*0.65
	if (stage == 0 or stage == 4) and is_instance_valid(radio_led):
		radio_led.visible = narration.playing and sin(elapsed*12)>-0.6
	if stage == 1 or stage == 4 or stage == 5:
		road.translation.z = fmod(scene_elapsed*8,65)
		if stage == 5:
			camera.rotation.z = sin(scene_elapsed*8)*0.025
	elif stage == 2:
		road.translation.z = min(scene_elapsed*1.1,9)
		if is_instance_valid(woman):
			woman.rotation.z = sin(elapsed*1.3)*0.015

func play_voice(clip):
	narration.stop()
	for ext in [".ogg", ".wav", ".mp3"]:
		var path = "res://world3d/audio/" + clip + ext
		if ResourceLoader.exists(path):
			narration.stream = load(path).duplicate()
			if narration.stream is AudioStreamMP3 or narration.stream is AudioStreamOGGVorbis:
				narration.stream.loop = false
			elif narration.stream is AudioStreamSample:
				narration.stream.loop_mode = AudioStreamSample.LOOP_DISABLED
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


func build_depot_view():
	cube(shot,Vector3(0,-0.12,-10),Vector3(20,0.2,24),Color(0.17,0.19,0.20))
	cube(shot,Vector3(0,5,-7),Vector3(16,0.25,14),Color(0.22,0.25,0.28))
	cube(shot,Vector3(0,2.5,-14),Vector3(16,5,0.3),Color(0.24,0.26,0.28))
	for side in [-1,1]:
		for z in [-4,-10]:
			cube(shot,Vector3(side*5,2.5,z),Vector3(0.4,5,0.4),Color(0.3,0.32,0.33))
	var lamp = OmniLight.new()
	shot.add_child(lamp)
	lamp.translation = Vector3(0,4,-6)
	lamp.omni_range = 15
	lamp.light_energy = 1.2
	lamp.light_color = Color(1,0.8,0.5)

func build_rain():
	var rng = RandomNumberGenerator.new()
	rng.seed = 47
	for i in range(48):
		var drop = cube(shot,Vector3(rng.randf_range(-4,4),rng.randf_range(0,5),rng.randf_range(-12,-2.4)),Vector3(0.009,0.20,0.009),Color(0.32,0.43,0.55))
		drop.material_override.flags_unshaded = true
		rain_drops.append(drop)

func build_passenger_area():
	cube(shot,Vector3(0,0.05,5),Vector3(3,0.2,11),Color(0.19,0.21,0.23))
	cube(shot,Vector3(0,3.0,5),Vector3(3,0.15,11),Color(0.24,0.26,0.28))
	for side in [-1,1]:
		cube(shot,Vector3(side*1.5,0.7,5),Vector3(0.12,1.4,11),Color(0.18,0.22,0.25))
		for i in range(5):
			var z = 1.8+i*1.7
			cube(shot,Vector3(side*0.92,0.65,z),Vector3(0.9,0.18,0.65),Color(0.14,0.27,0.35))
			cube(shot,Vector3(side*0.92,1.1,z+0.32),Vector3(0.9,0.85,0.14),Color(0.14,0.27,0.35))
			cube(shot,Vector3(side*1.45,2.0,z),Vector3(0.12,1.2,0.10),Color(0.3,0.32,0.34))
	cube(shot,Vector3(0,1.5,10.5),Vector3(3,3,0.15),Color(0.16,0.19,0.23))
	var lamp = OmniLight.new()
	shot.add_child(lamp)
	lamp.translation = Vector3(0,2.7,5)
	lamp.omni_range = 12
	lamp.light_energy = 0.8
