"""Blender background script: blender -b -t 2 --python tools/build_bus_cabin.py"""
import bpy
import math
from pathlib import Path
from mathutils import Vector

bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
root = Path(__file__).resolve().parents[1]
out = root / "godot/world3d/generated"
out.mkdir(parents=True, exist_ok=True)

def material(name, rgb, roughness=.7):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*rgb, 1)
    m.use_nodes = True
    bs = m.node_tree.nodes.get("Principled BSDF")
    bs.inputs["Base Color"].default_value = (*rgb, 1)
    bs.inputs["Roughness"].default_value = roughness
    return m

rubber = material("Rubber", (.025,.03,.035))
plastic = material("Dashboard", (.095,.11,.125))
trim = material("Trim", (.23,.25,.27))
fabric = material("Fabric", (.12,.23,.28))
yellow = material("Safety yellow", (.72,.47,.055))
white = material("Instrument markings", (.68,.72,.69))
red = material("Needle", (.75,.12,.06))

# Author in Godot coordinates; Blender glTF export converts Z-up to Y-up.
def loc(p):
    return (p[0], -p[2], p[1])

def box(name,p,size,mat,bevel=.025):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc(p))
    o=bpy.context.object
    o.name=name
    o.dimensions=(size[0],size[2],size[1])
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    o.data.materials.append(mat)
    if bevel:
        mod=o.modifiers.new("Rounded edges","BEVEL")
        mod.width=bevel
        mod.segments=2
        mod=o.modifiers.new("Normals","WEIGHTED_NORMAL")
    return o

def tube(name,a,b,r,mat):
    v=Vector(loc(b))-Vector(loc(a))
    bpy.ops.mesh.primitive_cylinder_add(vertices=16,radius=r,depth=v.length,location=(Vector(loc(a))+Vector(loc(b))*.5))
    o=bpy.context.object
    o.name=name
    o.rotation_euler=v.to_track_quat('Z','Y').to_euler()
    o.data.materials.append(mat)
    for poly in o.data.polygons: poly.use_smooth=True
    return o

box("Dashboard lower", (0,1.05,-1.72),(3.0,.43,.65),plastic,.09)
box("Dashboard upper", (0,1.30,-1.79),(3.0,.17,.52),trim,.07)
box("Instrument hood",(-.35,1.46,-1.64),(.85,.23,.24),rubber,.05)
for x in [-.57,-.16]:
    tube("Gauge bezel",(x,1.46,-1.51),(x,1.46,-1.48),.105,trim)
    tube("Gauge face",(x,1.46,-1.48),(x,1.46,-1.47),.091,rubber)
    for i in range(11):
        angle=math.radians(225-i*27)
        a=(x+.074*math.cos(angle),1.46+.074*math.sin(angle),-1.46)
        b=(x+.086*math.cos(angle),1.46+.086*math.sin(angle),-1.46)
        tube("Gauge tick",a,b,.004,white)
    tube("Needle",(x,1.46,-1.45),(x-.055,1.50,-1.45),.005,red)
for x in [-1.15,.95]:
    box("Vent",(x,1.38,-1.50),(.32,.13,.06),rubber,.015)
    for j in range(5):
        box("Vent slat",(x,1.335+j*.021,-1.46),(.28,.008,.012),trim,.002)
for i in range(5):
    box("Switch",(.78+i*.105,1.19,-1.37),(.075,.065,.035),rubber,.008)
for side in [-1,1]:
    box("Windshield pillar",(side*1.49,2.15,-2),(.15,1.9,.18),trim,.035)
box("Header",(0,3.05,-1.95),(3.1,.22,.28),trim,.04)
box("Driver seat cushion",(-.68,.65,.48),(.58,.17,.55),fabric,.07)
box("Driver seat back",(-.68,1.12,.73),(.58,.78,.16),fabric,.07)
box("Driver headrest",(-.68,1.57,.73),(.32,.20,.16),fabric,.05)
box("Seat base",(-.68,.35,.48),(.35,.45,.35),rubber,.03)
for x in [-.75,-.47]:
    box("Pedal",(x,.27,-1.32),(.15,.07,.24),rubber,.02)
# Steering wheel is kept in Godot for animation.
bpy.ops.wm.save_as_mainfile(filepath=str(out/"bus_cabin.blend"))
bpy.ops.export_scene.gltf(filepath=str(out/"bus_cabin.glb"),export_format='GLB',export_apply=True)
print("Generated:",out/"bus_cabin.glb")
