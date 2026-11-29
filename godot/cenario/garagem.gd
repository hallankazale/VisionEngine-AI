extends Node2D
var elapsed = 0.0
var world = Node2D.new()
var background = Sprite.new()
var actor
var weather = Node2D.new()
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
	var zoom = 1.0 + 0.055*t
	world.scale = Vector2(zoom,zoom)
	world.position = Vector2(180,320)*(1.0-zoom)
	var light = 0.96 + 0.025*sin(elapsed*3.0) + 0.015*sin(elapsed*13.0)
	background.modulate = Color(light,light,light,1)
	weather.update()
func draw_weather():
	for i in range(7):
		var x = fposmod(i*93.0 + elapsed*12.0,560.0)-100.0
		var y = 430.0 + i*23.0 + sin(elapsed*0.6+i)*12.0
		for j in range(8):
			weather.draw_set_transform(Vector2(x,y),0,Vector2(3.8,0.42))
			weather.draw_circle(Vector2.ZERO,48.0-j*5.0,Color(0.35,0.57,0.76,0.008))
	weather.draw_set_transform(Vector2.ZERO,0,Vector2.ONE)
	for i in range(85):
		var speed = 330.0 + (i%5)*65.0
		var x = fposmod(i*83.7+elapsed*48.0,390.0)-15.0
		var y = fposmod(i*137.3+elapsed*speed,680.0)-20.0
		weather.draw_line(Vector2(x,y),Vector2(x-3,y-12-(i%4)*3),Color(0.65,0.8,1.0,0.12+(i%3)*0.05),1.0)
