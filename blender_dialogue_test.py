import bpy, sys, math
sys.path.insert(0, __import__("os").path.dirname(__file__))
from blender_rig import create_rig, attach_layer, animate_bone
from pathlib import Path
from mathutils import Vector
args=sys.argv[sys.argv.index("--")+1:]
source,out,background,levels_path=map(Path,args)
import json
levels=json.loads(levels_path.read_text())
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.engine="BLENDER_EEVEE"
s.eevee.taa_render_samples=8
s.render.resolution_x=540
s.render.resolution_y=960
s.render.resolution_percentage=100
s.render.fps=24
s.frame_start=1
s.frame_end=len(levels)
image=bpy.data.images.load(str(source.resolve()))
w,h=image.size
if not w or not h: raise ValueError("Invalid image")
# The supplied Carlos sprite is 1024x1536. UV regions are normalized.
def patch(name,polygon,pivot,depth):
    px,py=pivot
    verts=[((x-px)*w/h*3,depth,(py-y)*3) for x,y in polygon]
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],[list(range(len(verts)))])
    mesh.update()
    uv=mesh.uv_layers.new()
    for loop in mesh.loops:
        x,y=polygon[loop.vertex_index]
        uv.data[loop.index].uv=(x,1-y)
    obj=bpy.data.objects.new(name,mesh)
    s.collection.objects.link(obj)
    obj.location=((px-.5)*w/h*3,0,(1-py)*3)
    obj.data.materials.append(mat)
    return obj
mat=bpy.data.materials.new("Carlos PNG")
mat.use_nodes=True
mat.blend_method="CLIP"
mat.alpha_threshold=.15
nodes=mat.node_tree.nodes
nodes.clear()
tex=nodes.new("ShaderNodeTexImage");tex.image=image
emit=nodes.new("ShaderNodeEmission")
transparent=nodes.new("ShaderNodeBsdfTransparent")
mix=nodes.new("ShaderNodeMixShader")
output=nodes.new("ShaderNodeOutputMaterial")
links=mat.node_tree.links
links.new(tex.outputs["Color"],emit.inputs[0])
links.new(tex.outputs["Alpha"],mix.inputs[0])
links.new(transparent.outputs[0],mix.inputs[1])
links.new(emit.outputs[0],mix.inputs[2])
links.new(mix.outputs[0],output.inputs[0])
# Separate the free forearm from the torso along the elbow seam.
body=patch("Body",[(0,0),(1,0),(1,.325),(.66,.325),(.66,.59),(1,.59),(1,1),(0,1)],(.5,1),0)
arm=patch("Free forearm",[(.66,.325),(1,.325),(1,.59),(.66,.59)],(.71,.335),-.015)
def joint(x,y):
    return ((x-.5)*w/h*3,0,(1-y)*3)
rig=create_rig("Carlos Skeleton",{
    "root":(joint(.5,.99),joint(.5,.65),None),
    "torso":(joint(.5,.65),joint(.5,.25),"root"),
    "upper_arm":(joint(.65,.19),joint(.71,.335),"torso"),
    "forearm":(joint(.71,.335),joint(.72,.48),"upper_arm"),
    "hand":(joint(.72,.48),joint(.70,.57),"forearm"),
    "head":(joint(.49,.16),joint(.47,.04),"torso")
})
attach_layer(rig,body,"root")
attach_layer(rig,arm,"forearm")
animate_bone(rig,"forearm",[(f,-12*levels[f-1]*math.sin(f*.13)**2) for f in range(1,len(levels)+1,6)])
# Background plane uses independent UVs and emission animation.
bg=bpy.data.images.load(str(background.resolve()))
bgmat=mat.copy();bgmat.name="Garage"
bgmat.node_tree.nodes.get("Image Texture").image=bg
plane=patch("Garage",[(0,0),(1,0),(1,1),(0,1)],(.5,.5),.4)
plane.data.materials[0]=bgmat
plane.scale.x=1.0;plane.scale.z=1.14
em=bgmat.node_tree.nodes.get("Emission")
for f in range(1,len(levels)+1,5):
    em.inputs[1].default_value=.88+.12*math.sin(f*.31)+.06*math.sin(f*1.7)
    em.inputs[1].keyframe_insert(data_path="default_value",frame=f)
# Mouth aperture overlay, independently animated; calibrated to original Carlos.
def oval(name,x,z,rx,rz,color,depth):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([(rx*math.cos(i*math.tau/32),0,rz*math.sin(i*math.tau/32)) for i in range(32)],[],[list(range(32))])
    mesh.update()
    obj=bpy.data.objects.new(name,mesh);s.collection.objects.link(obj)
    obj.location=(x,depth,z)
    material=bpy.data.materials.new(name);material.use_nodes=True
    n=material.node_tree.nodes;n.clear()
    e=n.new("ShaderNodeEmission");e.inputs[0].default_value=(*color,1)
    o=n.new("ShaderNodeOutputMaterial");material.node_tree.links.new(e.outputs[0],o.inputs[0])
    mesh.materials.append(material)
    return obj
mouth=oval("Mouth",(.454-.5)*w/h*3,(1-.112)*3,.043,.024,(.075,.025,.021),-.04)
teeth=oval("Teeth",mouth.location.x,mouth.location.z+.008,.033,.006,(.68,.55,.43),-.045)
for f,v in enumerate(levels,1):
    for obj in (mouth,teeth):
        obj.scale.z=max(.001,v)
        obj.keyframe_insert(data_path="scale",frame=f)
        obj.hide_render=v<.12
        obj.keyframe_insert(data_path="hide_render",frame=f)
bg.pack()
bpy.ops.object.camera_add(location=(0,-8,1.5))
cam=bpy.context.object
cam.rotation_euler=(Vector((0,0,1.5))-cam.location).to_track_quat("-Z","Y").to_euler()
cam.data.type="ORTHO";cam.data.ortho_scale=3.4;s.camera=cam
if s.world is None:
    s.world=bpy.data.worlds.new("VisionEngine World")
s.world.color=(.045,.045,.045)
out.mkdir(parents=True,exist_ok=True)
s.render.image_settings.file_format="PNG"
s.render.filepath=str(out.resolve()/"frame_")
image.pack()
bpy.ops.wm.save_as_mainfile(filepath=str(out.resolve()/"carlos.blend"))
bpy.ops.render.render(animation=True)
