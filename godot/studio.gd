extends Node2D
var elapsed = 0.0
var actor = Sprite.new()
var backdrop = Sprite.new()
var dialog = FileDialog.new()
var target = ""
func _ready():
    add_child(backdrop)
    add_child(actor)
    add_child(dialog)
    dialog.access = FileDialog.ACCESS_FILESYSTEM
    dialog.mode = FileDialog.MODE_OPEN_FILE
    dialog.add_filter("*.png ; PNG")
    dialog.add_filter("*.jpg ; JPEG")
    dialog.connect("file_selected",self,"load_image")
    var panel = VBoxContainer.new()
    add_child(panel)
    panel.rect_position = Vector2(8,8)
    for label in ["Importar cenário","Importar personagem"]:
        var button = Button.new()
        button.text = label
        panel.add_child(button)
        button.connect("pressed",self,"choose",[label])
func choose(label):
    target = label
    dialog.popup_centered_ratio(0.9)
func load_image(path):
    var img = Image.new()
    if img.load(path) != OK:
        print("Falha ao carregar: ",path)
        return
    var tex = ImageTexture.new()
    tex.create_from_image(img)
    if target == "Importar cenário":
        backdrop.texture = tex
        backdrop.position = Vector2(180,320)
        var factor = max(360.0/img.get_width(),640.0/img.get_height())
        backdrop.scale = Vector2(factor,factor)
    else:
        actor.texture = tex
        var factor = min(300.0/img.get_width(),440.0/img.get_height())
        actor.scale = Vector2(factor,factor)
        actor.position = Vector2(180,570-img.get_height()*factor/2)
func _process(delta):
    elapsed += delta
    var light = 0.92 + 0.06*sin(elapsed*3.0)
    backdrop.modulate = Color(light,light,light,1)
    update()
func _draw():
    for i in range(45):
        var x = fposmod(i*83.0+elapsed*55.0,380.0)-10
        var y = fposmod(i*137.0+elapsed*340.0,660.0)-10
        draw_line(Vector2(x,y),Vector2(x-4,y+13),Color(0.6,0.8,1,0.23),1)
