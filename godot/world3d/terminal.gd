extends Spatial

export(bool) var use_external_assets = true

var rng = RandomNumberGenerator.new()
var rain = []
var lamps = []
var trees = []
var camera: Camera
var elapsed = 0.0

func material(color, emission = false):
	var m = SpatialMaterial.new()
	m.albedo_color = color
	m.roughness = 0.85
	if emission:
		m.emission_enabled = true
		m.emission = color
	return m

func block(parent, pos, size, mat):
	var node = MeshInstance.new()
	var mesh = CubeMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.material_override = mat
	parent.add_child(node)
	node.translation = pos
	return node

func cylinder(parent, pos, radius, height, mat):
	var node = MeshInstance.new()
	var mesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 12
	node.mesh = mesh
	node.material_override = mat
	parent.add_child(node)
	node.translation = pos
	return node

func _ready():
	rng.seed = 47
	var concrete = material(Color(0.24,0.27,0.29))
	var asphalt = material(Color(0.10,0.13,0.16))
	asphalt.roughness = 0.35
	asphalt.albedo_texture = surface_texture(Color(0.17,0.19,0.21),0.24)
	asphalt.uv1_scale = Vector3(16,16,16)
	concrete.albedo_texture = surface_texture(Color(0.48,0.47,0.43),0.19)
	concrete.uv1_scale = Vector3(5,5,5)
	concrete.roughness = 0.65
	var steel = material(Color(0.18,0.21,0.24))
	var rust = material(Color(0.33,0.20,0.12))
	var yellow = material(Color(0.65,0.43,0.12))
	var glass = material(Color(0.055,0.12,0.16))
	var rubber = material(Color(0.035,0.04,0.045))
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035,0.055,0.09)
	env.ambient_light_color = Color(0.38,0.48,0.65)
	env.ambient_light_energy = 0.55
	env.fog_enabled = true
	env.fog_color = Color(0.10,0.15,0.22)
	env.fog_depth_begin = 12
	env.fog_depth_end = 42
	var world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)
	block(self,Vector3(0,-0.18,0),Vector3(48,0.3,55),asphalt)
	block(self,Vector3(0,0.04,-4),Vector3(16,0.16,15),concrete)
	for x in [-7,7]:
		for z in [-10,-4,2]:
			block(self,Vector3(x,2.6,z),Vector3(0.48,5.2,0.48),concrete)
			block(self,Vector3(x,0.55,z),Vector3(0.53,0.9,0.53),yellow)
	for z in [-10,-7,-4,-1,2]:
		block(self,Vector3(0,5.0,z),Vector3(15,0.24,0.35),steel)
		for x in [-5,-2.5,0,2.5,5]:
			var brace = block(self,Vector3(x,5.22,z),Vector3(2.7,0.12,0.15),rust)
			brace.rotation_degrees.z = 12 if int(x*2)%2 == 0 else -12
	for i in range(24):
		block(self,Vector3(-7.5+i*0.65,5.65,-4),Vector3(0.62,0.13,14),steel)
		block(self,Vector3(-7.5+i*0.65,5.75,-4),Vector3(0.07,0.12,14),rust)
	block(self,Vector3(0,2.2,-11),Vector3(15,4.4,0.35),concrete)
	for i in range(12):
		block(self,Vector3(-6.8+i*1.23,3.3,-10.79),Vector3(1.05,0.65,0.05),glass)
	for i in range(12):
		block(self,Vector3(-5.7,0.14,4-i*1.2),Vector3(0.11,0.02,0.65),yellow)
	for z in [-8,-2]:
		if not place_asset("hanging-ceiling-light", Vector3(0,4.0,z), Vector3(1,1,1)):
			block(self,Vector3(0,4.85,z),Vector3(1.5,0.15,0.35),material(Color(1,0.72,0.35),true))
		var light = OmniLight.new()
		light.light_color = Color(1,0.72,0.38)
		light.light_energy = 0.95
		light.omni_range = 10
		add_child(light)
		light.translation = Vector3(0,4.5,z)
		lamps.append(light)
	# Architectural details and weathered surface variation.
	var trim = material(Color(0.42,0.45,0.46))
	var dark = material(Color(0.08,0.10,0.12))
	for x in [-7,7]:
		for z in [-10,-4,2]:
			block(self,Vector3(x,0.18,z),Vector3(0.82,0.36,0.82),steel)
			block(self,Vector3(x,4.75,z),Vector3(0.72,0.18,0.72),steel)
			for j in range(8):
				block(self,Vector3(x+0.25,0.95+j*0.47,z+0.13),Vector3(0.015,0.15,0.09),rust)
	for i in range(8):
		var x = -6.3+i*1.8
		block(self,Vector3(x,1.65,-10.76),Vector3(1.48,1.65,0.10),steel)
		block(self,Vector3(x,1.65,-10.68),Vector3(1.30,1.47,0.08),glass)
		block(self,Vector3(x,1.65,-10.60),Vector3(0.06,1.47,0.05),trim)
	for x in [-5,-2]:
		block(self,Vector3(x,0.48,-9.6),Vector3(2.3,0.12,0.55),steel)
		block(self,Vector3(x,0.85,-9.85),Vector3(2.3,0.58,0.10),steel)
		for dx in [-0.9,0.9]:
			block(self,Vector3(x+dx,0.23,-9.6),Vector3(0.10,0.46,0.45),dark)
	for i in range(36):
		var x = rng.randf_range(-7,7)
		var z = rng.randf_range(-10,3)
		var patch = material(Color(0.17+rng.randf()*0.05,0.20,0.23))
		patch.roughness = 0.25
		block(self,Vector3(x,0.125,z),Vector3(rng.randf_range(0.2,1.5),0.005,rng.randf_range(0.15,0.7)),patch)
	# Industrial wall details, safety barriers and loading bay markings.
	for x in [-6.4, 6.4]:
		for z in [-8, -2]:
			for dx in [-0.65, 0.65]:
				cylinder(self, Vector3(x+dx,0.55,z),0.09,1.1,yellow)
			block(self,Vector3(x,0.85,z),Vector3(1.45,0.12,0.12),yellow)
	for z in range(-9,4):
		block(self,Vector3(4.1,0.132,z),Vector3(0.08,0.008,0.65),yellow)
	for x in [-5.5,5.5]:
		block(self,Vector3(x,2.4,-10.45),Vector3(0.08,3.9,0.08),rust)
		block(self,Vector3(x,4.25,-10.45),Vector3(1.2,0.08,0.08),rust)
	var moon = DirectionalLight.new()
	moon.light_color = Color(0.48,0.65,1)
	moon.light_energy = 0.4
	add_child(moon)
	moon.rotation_degrees = Vector3(-48,-35,0)
	# Bus assembled from reusable geometry, with separate glazing and wheels.
	var bus = Spatial.new()
	add_child(bus)
	bus.translation = Vector3(2,0,-3)
	var paint = material(Color(0.22,0.35,0.36))
	block(bus,Vector3(0,1.05,0),Vector3(2.6,1.35,8.5),paint)
	block(bus,Vector3(0,2.65,0),Vector3(2.6,0.35,8.5),paint)
	block(bus,Vector3(0,1.95,0),Vector3(2.42,0.95,8.25),glass)
	for z in range(-4,5):
		for x in [-1.28,1.28]:
			block(bus,Vector3(x,1.98,z),Vector3(0.12,1.1,0.10),paint)
	for x in [-1.35,1.35]:
		for z in [-2.7,2.7]:
			var wheel = cylinder(bus,Vector3(x,0.52,z),0.52,0.34,rubber)
			wheel.rotation_degrees.z = 90
			var hub = cylinder(bus,Vector3(x*1.13,0.52,z),0.23,0.06,steel)
			hub.rotation_degrees.z = 90
	# Bus trim, bumpers, mirrors, doors and destination display.
	for x in [-1.31,1.31]:
		block(bus,Vector3(x,1.38,0),Vector3(0.04,0.16,8.3),yellow)
		block(bus,Vector3(x,0.65,0),Vector3(0.06,0.12,8.3),steel)
		block(bus,Vector3(x*1.18,2.1,3.75),Vector3(0.22,0.42,0.15),steel)
		block(bus,Vector3(x,1.75,3.0),Vector3(0.08,1.8,0.08),rubber)
	block(bus,Vector3(0,2.46,4.29),Vector3(1.65,0.20,0.08),rubber)
	block(bus,Vector3(0,1.95,4.15),Vector3(0.08,0.95,0.10),steel)
	for i in range(5):
		block(bus,Vector3(0,0.83+i*0.06,4.28),Vector3(1.15,0.025,0.04),rubber)
	for x in [-0.85,0.85]:
		block(bus,Vector3(x,0.95,4.28),Vector3(0.55,0.25,0.08),material(Color(0.9,0.85,0.65),true))
	block(bus,Vector3(0,0.65,4.32),Vector3(2.55,0.2,0.15),steel)
	var detailed_path = "res://assets3d/local/city-bus.glb"
	if use_external_assets and ResourceLoader.exists(detailed_path):
		var packed = load(detailed_path)
		if packed is PackedScene:
			var detailed = packed.instance()
			add_child(detailed)
			detailed.translation = bus.translation
			detailed.scale = Vector3(0.72,0.72,0.72)
			bus.hide()
	for i in range(16):
		var tree = Spatial.new()
		add_child(tree)
		tree.translation = Vector3(rng.randf_range(-20,20),0,rng.randf_range(-24,-14))
		cylinder(tree,Vector3(0,1.6,0),0.17,3.2,rust)
		for j in range(3):
			var crown = MeshInstance.new()
			var cone = CylinderMesh.new()
			cone.top_radius = 0.05
			cone.bottom_radius = 1.5-j*0.35
			cone.height = 2.1
			cone.radial_segments = 9
			crown.mesh = cone
			crown.material_override = material(Color(0.07,0.15,0.13))
			tree.add_child(crown)
			crown.translation.y = 2.8+j*0.9
		trees.append(tree)
	var rain_mat = material(Color(0.46,0.62,0.76))
	rain_mat.flags_unshaded = true
	for i in range(150):
		var drop = block(self,Vector3(rng.randf_range(-12,12),rng.randf_range(0,12),rng.randf_range(-12,12)),Vector3(0.008,0.32,0.008),rain_mat)
		rain.append(drop)
	camera = Camera.new()
	add_child(camera)
	camera.current = true
	camera.fov = 65
	update_camera()

func _process(delta):
	elapsed += delta
	var wind = 0.8+0.45*sin(elapsed*0.7)
	for drop in rain:
		drop.translation += Vector3(wind,-11,0)*delta
		drop.rotation_degrees.z = 6
		if drop.translation.y < 0:
			drop.translation = Vector3(rng.randf_range(-12,12),12,rng.randf_range(-12,12))
	for i in range(trees.size()):
		trees[i].rotation.z = sin(elapsed*1.2+i)*0.025
	for i in range(lamps.size()):
		lamps[i].light_energy = 0.95 if sin(elapsed*7+i*3)>-0.94 else 0.35
	update_camera()

# Continuous, smooth establishing shot followed by a lateral reveal.
func update_camera():
	var phase = fmod(elapsed, 24.0) / 24.0
	var angle = 0.28 + 0.38 * (1.0 - cos(phase * (PI * 2.0))) * 0.5
	var target = Vector3(2, 1.9, -3)
	var radius = lerp(15.0, 13.5, (1.0 - cos(phase * PI * 2.0)) * 0.5)
	camera.translation = target + Vector3(-sin(angle)*radius, 0.65, cos(angle)*radius)
	camera.look_at(target, Vector3.UP)

# Small repeatable procedural material, generated once rather than per frame.
func surface_texture(base, variation):
	var noise = OpenSimplexNoise.new()
	noise.seed = 47
	noise.period = 12.0
	noise.octaves = 4
	var image = Image.new()
	image.create(256,256,false,Image.FORMAT_RGB8)
	image.lock()
	for y in range(256):
		for x in range(256):
			var v = noise.get_noise_2d(x,y)*variation + rng.randf_range(-0.055,0.055)
			image.set_pixel(x,y,Color(clamp(base.r+v,0,1),clamp(base.g+v,0,1),clamp(base.b+v,0,1)))
	image.unlock()
	var texture = ImageTexture.new()
	texture.create_from_image(image,Texture.FLAG_REPEAT | Texture.FLAG_FILTER | Texture.FLAG_MIPMAPS)
	return texture

# Optional local assets: preserve the working procedural scene if unavailable.
func place_asset(asset_name, position, asset_scale):
	if not use_external_assets:
		return false
	var path = "res://assets3d/local/" + asset_name + ".glb"
	if not ResourceLoader.exists(path):
		return false
	var scene = load(path)
	if not scene is PackedScene:
		return false
	var instance = scene.instance()
	if not instance is Spatial:
		instance.free()
		return false
	add_child(instance)
	instance.translation = position
	instance.scale = asset_scale
	return true
