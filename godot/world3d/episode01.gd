extends Spatial

var elapsed = 0.0
var art = preload("res://world3d/stylized_materials.gd").new()
var passengers = []
var door: Spatial
var door_second: Spatial
var entity: Spatial
var road_parts = []
var travel = 0.0
var steering: Spatial
var woman_limbs = []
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
	mat.roughness = 0.82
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
	passengers.clear()
	woman_limbs.clear()
	road_parts.clear()
	travel = 0.0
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
	env.environment.ambient_light_energy = 0.48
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
	for side in [-1,1]:
		cube(road,Vector3(side*4.6,-0.14,-60),Vector3(1.2,0.2,150),Color(0.23,0.22,0.19))
		cube(road,Vector3(side*3.65,0.015,-60),Vector3(0.10,0.02,150),Color(0.65,0.66,0.61))
	for i in range(30):
		var segment = Spatial.new()
		road.add_child(segment)
		segment.translation.z = -i*5
		road_parts.append(segment)
		cube(segment,Vector3(0,0.02,0),Vector3(0.12,0.02,2.5),Color(0.75,0.72,0.5))
		for side in [-1,1]:
			cube(segment,Vector3(side*6,2,0),Vector3(0.5,4,0.5),Color(0.13,0.10,0.08))
			cube(segment,Vector3(side*6,4,0),Vector3(3,3,3),Color(0.05,0.12,0.09))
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
		woman = make_woman(shot)
		woman.hide()
	elif stage == 2:
		build_passenger_area()
		build_entry()
		woman = make_woman(shot)
		woman.translation = Vector3(2.1,-0.45,0.6)
		camera.look_at(Vector3(2.1,1.2,0.6),Vector3.UP)
	elif stage >= 3:
		build_passenger_area()
		build_entry()
		woman = make_woman(shot)
		woman.translation = Vector3(0.9,-0.35,1.8)
		build_ghosts()
		if stage == 3:
			for ghost in passengers:
				ghost.hide()
		if stage >= 5:
			entity = make_ghost(shot)
			entity.scale = Vector3(1.3,1.35,1.3)
			entity.translation = Vector3(0,0.15,5)
			entity.visible = stage == 6

	art.apply_to_tree(shot)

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
	direct_action(delta)

func direct_action(delta):
	var t = scene_elapsed
	var target = Vector3(0,1.2,-12)
	var speed = 0.0
	if stage == 0:
		target = Vector3(0.48,1.55,-2)
		if t >= 3.38 and t < 6.06:
			target = Vector3(0.03,1.62,-1.49)
	elif stage == 1:
		speed = 8.0
		if t >= 12.08:
			woman.show()
			var approach = clamp((t-12.08)/8.38,0.0,1.0)
			woman.translation = Vector3(2.9,0,lerp(-28.0,0.6,approach))
			woman.rotation.y = -0.8
			woman.rotation.z = sin(t*1.7)*0.018
			target = woman.translation + Vector3(0,1.3,0)
		if t >= 19.98:
			speed *= 1.0-clamp((t-19.98)/0.86,0.0,1.0)
	elif stage == 2:
		var walk = clamp((t-3.2)/8.0,0.0,1.0)
		var route = [Vector3(2.45,-0.55,0.55),Vector3(2.05,-0.30,0.55),Vector3(1.74,-0.08,0.55),Vector3(1.43,0.15,0.55),Vector3(0.65,0.15,0.55),Vector3(0,0.15,1.8)]
		var progress = walk*5.0
		var index = min(int(progress),4)
		woman.translation = route[index].linear_interpolate(route[index+1],progress-index)
		woman.translation.y += sin(t*12)*0.035 if walk > 0 and walk < 1 else 0.0
		for i in range(woman_limbs.size()):
			woman_limbs[i].rotation.x = sin(t*9+i*PI)*0.28 if walk > 0 and walk < 1 else 0.0
		woman.rotation.y = lerp(-1.57,3.14,walk)
		woman.rotation.z = sin(t*13)*0.055 if t >= 7.1 and t < 7.76 else 0.0
		var opening = 1.0-clamp((t-12.56)/1.2,0.0,1.0)
		door.translation.z = -0.60*opening
		door_second.translation.z = 0.55+0.60*opening
		target = Vector3(1.65,0.85,0.55).linear_interpolate(woman.translation + Vector3(0,0.85,0),walk)
		camera.translation = Vector3(-1.05,2.15,-0.85)
		camera.fov = 92
		if t >= 13.3:
			speed = 4.0
			target = Vector3(0,1.2,-12)
	elif stage == 3:
		speed = 8.0
		if t >= 6.68:
			for ghost in passengers:
				ghost.show()
			target = Vector3(0,1.6,7)
		if t >= 14.2:
			target = Vector3(-0.92,1.2,1.8)
	elif stage == 4:
		speed = 8.0
		target = Vector3(0.48,1.55,-2) if t < 3.72 else Vector3(0,1.2,-12)
	elif stage == 5:
		speed = 12.0 + min(t,10.0)
		if t >= 5.34 and t < 7.42:
			target = Vector3(-0.45,1.3,-1.0)
		if t >= 9.9:
			for ghost in passengers:
				ghost.translation.y = lerp(-0.55,0.15,clamp((t-9.9)/0.65,0.0,1.0))
			target = Vector3(0,1.6,7)
		if t >= 12.86:
			entity.show()
			entity.translation.z = lerp(5.0,0.9,clamp((t-12.86)/3.0,0.0,1.0))
			target = entity.translation + Vector3(0,1.8,0)
	elif stage == 6:
		speed = 12.0
		for ghost in passengers:
			ghost.translation.y = 0.15
		entity.translation.z = 1.3
		target = entity.translation + Vector3(0,1.8,0)
		if t >= 18.54:
			caption.text = "LINHA 47 - A ULTIMA VIAGEM"
	travel += speed*delta
	for i in range(road_parts.size()):
		road_parts[i].translation.z = fposmod(travel-i*5+145,150)-145
	camera.look_at(target,Vector3.UP)
	if stage == 5:
		camera.rotation.z += sin(t*9)*0.035

func build_entry():
	var metal = Color(0.29,0.32,0.34)
	var rubber = Color(0.08,0.09,0.10)
	for i in range(3):
		var x = 2.05-i*0.31
		var y = -0.43+i*0.22
		cube(shot,Vector3(x,y,0.55),Vector3(0.34,0.20,1.12),metal)
		cube(shot,Vector3(x,y+0.11,0.55),Vector3(0.32,0.025,1.08),rubber)
		cube(shot,Vector3(x+0.15,y+0.13,0.55),Vector3(0.035,0.025,1.08),Color(0.85,0.66,0.12))
		for j in range(6):
			cube(shot,Vector3(x,y+0.13,0.12+j*0.17),Vector3(0.26,0.012,0.018),metal)
	for z in [-0.05,1.15]:
		cube(shot,Vector3(1.5,1.3,z),Vector3(0.13,2.6,0.12),metal)
		cube(shot,Vector3(1.32,0.95,z),Vector3(0.045,1.5,0.045),Color(0.85,0.65,0.15))
	cube(shot,Vector3(1.5,2.6,0.55),Vector3(0.18,0.16,1.3),metal)
	door = make_door_leaf(0.0)
	door_second = make_door_leaf(0.55)
	var entry_light = OmniLight.new()
	shot.add_child(entry_light)
	entry_light.translation = Vector3(1.4,2.4,0.55)
	entry_light.omni_range = 3.5
	entry_light.light_color = Color(0.85,0.78,0.60)
	entry_light.light_energy = 1.25
	var rim = OmniLight.new()
	shot.add_child(rim)
	rim.translation = Vector3(2.8,2.0,0.8)
	rim.omni_range = 4.0
	rim.light_color = Color(0.40,0.58,0.78)
	rim.light_energy = 0.75

func make_door_leaf(z):
	var leaf = Spatial.new()
	shot.add_child(leaf)
	leaf.translation = Vector3(1.55,0.1,z)
	var metal = Color(0.29,0.32,0.34)
	cube(leaf,Vector3(0,0.42,0.275),Vector3(0.07,0.84,0.54),Color(0.22,0.28,0.32))
	for edge in [0.02,0.53]:
		cube(leaf,Vector3(0,1.55,edge),Vector3(0.07,2.15,0.045),metal)
	for y in [0.9,2.55]:
		cube(leaf,Vector3(0,y,0.275),Vector3(0.07,0.06,0.55),metal)
	var glass = cube(leaf,Vector3(0,1.72,0.275),Vector3(0.02,1.55,0.46),Color(0.28,0.42,0.48,0.12))
	glass.material_override.flags_transparent = true
	glass.material_override.params_cull_mode = SpatialMaterial.CULL_DISABLED
	return leaf

func make_ghost(parent):
	var ghost = Spatial.new()
	parent.add_child(ghost)
	var cloth = Color(0.12,0.13,0.16)
	rounded(ghost,Vector3(0,1.05,0),0.22,0.35,cloth)
	rounded(ghost,Vector3(0,1.65,0),0.16,0.14,Color(0.53,0.55,0.56))
	for side in [-1,1]:
		rounded(ghost,Vector3(side*0.12,0.4,0),0.09,0.55,cloth)
		rounded(ghost,Vector3(side*0.29,1.0,0),0.07,0.35,cloth)
	return ghost

func build_ghosts():
	for side in [-1,1]:
		for i in range(5):
			if side == 1 and i == 0:
				continue
			var ghost = make_ghost(shot)
			ghost.translation = Vector3(side*0.92,-0.55,1.8+i*1.7)
			passengers.append(ghost)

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
	mesh.radial_segments = 16
	mesh.rings = 6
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
	var coat = Color(0.32,0.23,0.18)
	var skin = Color(0.76,0.61,0.49)
	var skirt = MeshInstance.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = 0.18
	mesh.bottom_radius = 0.34
	mesh.height = 0.8
	mesh.radial_segments = 20
	skirt.mesh = mesh
	var mat = SpatialMaterial.new()
	mat.albedo_color = coat
	skirt.material_override = mat
	person.add_child(skirt)
	skirt.translation.y = 0.63
	var torso = rounded(person,Vector3(0,1.12,0),0.22,0.32,coat)
	torso.scale = Vector3(1,1,0.65)
	var collar = rounded(person,Vector3(0,1.36,0),0.13,0.08,Color(0.13,0.12,0.12))
	collar.scale.z = 0.8
	rounded(person,Vector3(0,1.43,0),0.065,0.09,skin)
	var head = rounded(person,Vector3(0,1.57,0),0.115,0.09,skin)
	head.scale = Vector3(0.88,1.12,0.90)
	var hair = rounded(person,Vector3(0,1.66,-0.045),0.125,0.055,Color(0.48,0.49,0.50))
	hair.scale = Vector3(0.95,0.85,1.0)
	for side in [-1,1]:
		var arm = rounded(person,Vector3(side*0.23,1.09,0),0.055,0.35,coat)
		arm.rotation_degrees.z = side*5
		rounded(person,Vector3(side*0.28,0.87,0),0.045,0.04,skin)
		var leg = Spatial.new()
		person.add_child(leg)
		leg.translation = Vector3(side*0.12,0.48,0)
		rounded(leg,Vector3(0,-0.19,0),0.075,0.25,Color(0.19,0.17,0.18))
		cube(leg,Vector3(0,-0.39,0.05),Vector3(0.16,0.16,0.26),Color(0.06,0.05,0.05))
		woman_limbs.append(leg)
		woman_limbs.append(arm)
	for side in [-1,1]:
		rounded(person,Vector3(side*0.052,1.59,0.116),0.018,0.012,Color(0.12,0.10,0.09))
		rounded(person,Vector3(side*0.12,1.55,0),0.035,0.055,skin)
	rounded(person,Vector3(0,1.55,0.135),0.027,0.035,skin)
	cube(person,Vector3(0,1.49,0.12),Vector3(0.065,0.012,0.025),Color(0.28,0.13,0.12))
	rounded(person,Vector3(0,1.72,-0.12),0.075,0.065,Color(0.58,0.59,0.60))
	for side in [-1,1]:
		var lapel = cube(person,Vector3(side*0.065,1.27,0.145),Vector3(0.065,0.19,0.025),Color(0.17,0.13,0.12))
		lapel.rotation_degrees.z = side*18
	for side in [-1,1]:
		var brow = cube(person,Vector3(side*0.05,1.625,0.105),Vector3(0.045,0.012,0.02),Color(0.32,0.29,0.27))
		brow.rotation_degrees.z = side*12
		cube(person,Vector3(side*0.10,0.94,0.145),Vector3(0.09,0.025,0.025),Color(0.17,0.13,0.12))
	for y in [1.02,1.14,1.26]:
		rounded(person,Vector3(0,y,0.20),0.023,0.012,Color(0.11,0.09,0.10))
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
	cube(shot,Vector3(0,0.05,5.9),Vector3(3,0.2,9.2),Color(0.19,0.21,0.23))
	cube(shot,Vector3(-0.45,0.05,0.4),Vector3(2.1,0.2,1.8),Color(0.19,0.21,0.23))
	cube(shot,Vector3(0,3.0,5),Vector3(3,0.15,11),Color(0.24,0.26,0.28))
	for side in [-1,1]:
		cube(shot,Vector3(side*1.37,2.65,5.9),Vector3(0.25,0.22,9.2),Color(0.32,0.34,0.36))
		cube(shot,Vector3(side*0.65,2.72,5.9),Vector3(0.045,0.045,9.2),Color(0.62,0.49,0.20))
	for z in [2.5,5.5,8.5]:
		var fixture = cube(shot,Vector3(0,2.89,z),Vector3(0.32,0.06,0.85),Color(0.65,0.70,0.68))
		fixture.material_override.emission_enabled = true
		fixture.material_override.emission = Color(0.35,0.42,0.40)
	for side in [-1,1]:
		if side == 1:
			cube(shot,Vector3(1.5,0.7,5.9),Vector3(0.12,1.4,9.2),Color(0.18,0.22,0.25))
		else:
			cube(shot,Vector3(-1.5,0.7,5),Vector3(0.12,1.4,11),Color(0.18,0.22,0.25))
		for i in range(5):
			var z = 1.8+i*1.7
			cube(shot,Vector3(side*1.49,2.15,z),Vector3(0.09,1.12,0.07),Color(0.34,0.37,0.39))
			cube(shot,Vector3(side*1.48,1.43,z),Vector3(0.13,0.08,1.65),Color(0.42,0.45,0.46))
			var cushion = rounded(shot,Vector3(side*0.92,0.76,z),0.16,0.38,Color(0.18,0.32,0.39))
			cushion.rotation_degrees.z = 90
			cushion.scale = Vector3(1.7,1.15,1.7)
			cube(shot,Vector3(side*0.92,0.65,z),Vector3(0.9,0.18,0.65),Color(0.14,0.27,0.35))
			cube(shot,Vector3(side*0.92,1.1,z+0.32),Vector3(0.9,0.85,0.14),Color(0.14,0.27,0.35))
			cube(shot,Vector3(side*0.92,1.51,z+0.32),Vector3(0.76,0.12,0.18),Color(0.09,0.17,0.22))
			for offset in [-0.30,0.30]:
				cube(shot,Vector3(side*0.92+offset,0.35,z),Vector3(0.065,0.55,0.065),Color(0.34,0.36,0.38))
			cube(shot,Vector3(side*0.48,0.94,z),Vector3(0.07,0.07,0.55),Color(0.28,0.30,0.32))
			cube(shot,Vector3(side*1.45,2.0,z),Vector3(0.12,1.2,0.10),Color(0.3,0.32,0.34))
	cube(shot,Vector3(0,1.5,10.5),Vector3(3,3,0.15),Color(0.16,0.19,0.23))
	var lamp = OmniLight.new()
	shot.add_child(lamp)
	lamp.translation = Vector3(0,2.7,5)
	lamp.omni_range = 12
	lamp.light_energy = 0.8
