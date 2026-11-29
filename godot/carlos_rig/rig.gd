extends Node2D
var head: Node2D
var arm: Node2D
var player: AudioStreamPlayer
var mouth: Polygon2D
var envelope = []
func part(file_name, pivot):
	var joint = Node2D.new()
	add_child(joint)
	joint.position = pivot * 0.6666667
	var sprite = Sprite.new()
	sprite.texture = load("res://carlos_rig/" + file_name + ".png")
	sprite.centered = false
	sprite.position = -joint.position
	joint.add_child(sprite)
	return joint
func _ready():
	position = Vector2(26, 65)
	scale = Vector2(0.45, 0.45)
	part("body", Vector2.ZERO)
	head = part("head", Vector2(495, 244))
	arm = part("radio_arm", Vector2(333, 390))
	mouth = Polygon2D.new()
	mouth.position = (Vector2(465, 170) - Vector2(495, 244)) * 0.6666667
	mouth.color = Color(0.22, 0.09, 0.065)
	head.add_child(mouth)
	var file = File.new()
	if file.open("res://carlos_rig/voice.json", File.READ) == OK:
		envelope = parse_json(file.get_as_text())
		file.close()
	player = AudioStreamPlayer.new()
	add_child(player)
	player.stream = preload("res://carlos_rig/01_aviso.ogg")
	player.play()
func _process(delta):
	var t = player.get_playback_position()
	var level = 0.0
	if player.playing and envelope.size() > 0:
		var idx = int(clamp(t * 50.0, 0, envelope.size() - 1))
		level = float(envelope[idx])
	head.rotation = lerp(head.rotation, sin(t * 2.0) * 0.035 * level, min(delta * 12.0, 1.0))
	arm.rotation = lerp(arm.rotation, sin(t * 1.7) * 0.035 * level, min(delta * 10.0, 1.0))
	mouth.visible = level > 0.12
	var h = 0.7 + level * 3.0
	mouth.polygon = PoolVector2Array([Vector2(-12, 0), Vector2(-5, -h), Vector2(4, -h), Vector2(12, 0), Vector2(4, h), Vector2(-5, h)])
	if Input.is_action_just_pressed("ui_accept") and not player.playing:
		player.play()
