import bpy, math, sys
from pathlib import Path
from mathutils import Vector
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.engine='BLENDER_EEVEE'
s.eevee.taa_render_samples=8
s.render.resolution_x=360
s.render.resolution_y=640
s.render.resolution_percentage=100
s.render.fps=24
s.frame_start=1
s.frame_end=48
def cube(name,loc,scale,color):
    bpy.ops.mesh.primitive_cube_add(size=1,location=loc)
    o=bpy.context.object;o.name=name;o.scale=scale
    m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);o.data.materials.append(m)
    return o
cube('Floor',(0,0,-.15),(12,12,.3),(.12,.15,.19))
body=cube('Torso',(0,0,1.45),(.65,.35,.85),(.2,.28,.4))
cube('Legs',(0,0,.5),(.5,.3,1),(.12,.15,.2))
cube('Head',(0,0,2.1),(.42,.38,.45),(.7,.4,.25))
bpy.ops.object.empty_add(location=(.4,0,1.75))
pivot=bpy.context.object
arm=cube('Arm',(.4,0,1.35),(.22,.25,.8),(.2,.28,.4))
arm.parent=pivot;arm.location=(0,0,-.4)
for f,a in [(1,0),(12,-65),(24,-25),(36,-75),(48,0)]:
    pivot.rotation_euler.y=math.radians(a);pivot.keyframe_insert(data_path='rotation_euler',frame=f)
for loc,color,power in [((-3,-3,4),(.2,.5,1),350),((3,1,4),(1,.4,.1),500)]:
    bpy.ops.object.light_add(type='POINT',location=loc)
    light=bpy.context.object.data;light.color=color;light.shadow_soft_size=.5
    for f,v in [(1,1),(12,.25),(16,1),(30,.55),(48,1)]:
        light.energy=power*v;light.keyframe_insert(data_path='energy',frame=f)
bpy.ops.object.camera_add(location=(4,-7,3))
cam=bpy.context.object;cam.rotation_euler=(Vector((0,0,1.2))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=3.8;s.camera=cam
out=Path(sys.argv[sys.argv.index('--')+1]).resolve()
out.mkdir(parents=True,exist_ok=True)
s.render.image_settings.file_format='PNG'
s.render.filepath=str(out/'frame_')
bpy.ops.wm.save_as_mainfile(filepath=str(out/'teste.blend'))
bpy.ops.render.render(animation=True)
print('VISIONENGINE_RENDER_OK')
