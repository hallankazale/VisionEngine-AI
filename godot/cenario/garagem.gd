extends Node2D
var elapsed = 0.0
var world = Node2D.new()
var background = Sprite.new()
var actor
var weather = Node2D.new()
var rain = 1.0
var wind = 1.0
var fog = 1.0
var lights = true
var camera_motion = true
var drops = []
var splashes = []
var rng = RandomNumberGenerator.new()
func _ready():
	rng.randomize()
	for i in range(150):
		drops.append(new_drop(true))
	add_child(world)
	world.add_child(background)
	background.texture = preload("res://cenario/garagem.jpg")
	background.position = Vector2(180,320)
	var s = 680.0 / background.texture.get_height()
	background.scale = Vector2(s,s)
	actor = preload("res://carlos_rig/teste_carlos.tscn").instance()
	world.add_child(actor)
	actor.position = Vector2(26,145)
	add_child(weather)
	weather.connect("draw",self,"draw_weather")
func _process(delta):
	elapsed += delta
	var t = min(elapsed,15.0)/15.0
	var zoom = 1.0 + 0.055*t if camera_motion else 1.0
	world.scale = Vector2(zoom,zoom)
	world.position = Vector2(180,320)*(1.0-zoom)

	background.modulate = Color(1,1,1,1)
	advance_rain(delta)
	weather.update()
func draw_weather():
	for i in range(7):
		var x = fposmod(i*93.0 + elapsed*12.0*wind,560.0)-100.0
		var y = 430.0 + i*23.0 + sin(elapsed*0.6+i)*12.0
		for j in range(8):
			weather.draw_set_transform(Vector2(x,y),0,Vector2(3.8,0.42))
			weather.draw_circle(Vector2.ZERO,48.0-j*5.0,Color(0.35,0.57,0.76,0.008*fog))
	weather.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for i in range(min(drops.size(),int(150*rain))):
		var d = drops[i]
		var tail = d.vel.normalized() * (7.0 + d.depth*15.0)
		var tint = Color(0.63,0.78,0.91,0.07+d.depth*0.13)
		weather.draw_line(d.pos-tail,d.pos,tint,1.0,true)
	for s in splashes:
		var phase = s.age/0.35
		weather.draw_set_transform(s.pos,0,Vector2(1,0.25))
		weather.draw_arc(Vector2.ZERO,1.0+phase*7.0,0,TAU,16,Color(0.65,0.8,0.95,0.22*(1.0-phase)),1.0,true)
	weather.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if lights:
		for i in range(2):
			var p = Vector2(68,88) if i == 0 else Vector2(264,194)
			var strength = 0.018 + 0.018*pow(max(0.0,sin(elapsed*(5.0+i*3.0)+i)),8)
			for j in range(7):
				weather.draw_circle(p,12.0+j*6.0,Color(0.3,0.65,1,strength) if i == 0 else Color(1,0.55,0.15,strength))

func new_drop(initial):
	var depth = rng.randf_range(0.25,1.0)
	var floor_y = rng.randf_range(500.0,670.0)
	return {"pos":Vector2(rng.randf_range(-100,390),rng.randf_range(-80,floor_y) if initial else rng.randf_range(-100,-10)), "vel":Vector2(30,220+depth*390), "depth":depth, "floor_y":floor_y}

func advance_rain(delta):
	var dt = min(delta,0.05)
	var gust = wind*(35.0+25.0*sin(elapsed*0.7)+12.0*sin(elapsed*1.4))
	for i in range(drops.size()):
		var d = drops[i]
		d.vel.x = lerp(d.vel.x,gust*d.depth,min(dt*2.0,1.0))
		d.pos += d.vel*dt
		if d.pos.y >= d.floor_y or d.pos.x > 420:
			if d.pos.x >= 0 and d.pos.x <= 360 and i < int(150*rain) and i%3 == 0:
				splashes.append({"pos":d.pos,"age":0.0})
			drops[i] = new_drop(false)
	for i in range(splashes.size()-1,-1,-1):
		splashes[i].age += dt
		if splashes[i].age >= 0.35:
			splashes.remove(i)
