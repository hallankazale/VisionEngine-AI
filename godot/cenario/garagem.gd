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
func _ready():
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
	var light = 0.96 + 0.025*sin(elapsed*3.0) + 0.015*sin(elapsed*13.0)
	background.modulate = Color(1,1,1,1)
	weather.update()
func draw_weather():
	var gust = wind * (65.0 + 40.0 * sin(elapsed * 0.8))
	for i in range(7):
		var x = fposmod(i*93.0 + elapsed*12.0*wind,560.0)-100.0
		var y = 430.0 + i*23.0 + sin(elapsed*0.6+i)*12.0
		for j in range(8):
			weather.draw_set_transform(Vector2(x,y),0,Vector2(3.8,0.42))
			weather.draw_circle(Vector2.ZERO,48.0-j*5.0,Color(0.35,0.57,0.76,0.008*fog))
	weather.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for i in range(int(150*rain)):
		var depth = 0.35 + float(i%7)/10.0
		var speed = 260.0 + depth*450.0
		var x = fposmod(i*83.7+elapsed*gust,400.0)-20.0
		var y = fposmod(i*137.3+elapsed*speed,680.0)-20.0
		var length = 8.0 + depth*19.0
		weather.draw_line(Vector2(x,y),Vector2(x-gust/speed*length,y-length),Color(0.65,0.8,1.0,0.08+depth*0.19),depth)
	for i in range(int(24*rain)):
		var phase = fposmod(elapsed*1.8+i*0.37,1.0)
		var p = Vector2(fposmod(i*97.3,350.0),490.0+fposmod(i*39.7,145.0))
		weather.draw_set_transform(p,0,Vector2(1,0.28))
		weather.draw_arc(Vector2.ZERO,2.0+phase*9.0,0,TAU,12,Color(0.6,0.8,1,0.22*(1-phase)),1.0)
	weather.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	if lights:
		for i in range(2):
			var p = Vector2(68,88) if i == 0 else Vector2(264,194)
			var strength = 0.018 + 0.018*pow(max(0.0,sin(elapsed*(5.0+i*3.0)+i)),8)
			for j in range(7):
				weather.draw_circle(p,12.0+j*6.0,Color(0.3,0.65,1,strength) if i == 0 else Color(1,0.55,0.15,strength))
