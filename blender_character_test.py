import bpy, sys, math
from pathlib import Path
from mathutils import Vector
args=sys.argv[sys.argv.index("--")+1:]
source,out=map(Path,args)
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.engine="BLENDER_EEVEE"
s.eevee.taa_render_samples=8
s.render.resolution_x=360
s.render.resolution_y=640
s.render.resolution_percentage=100
s.render.fps=24
s.frame_start=1
s.frame_end=72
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
for f,a in [(1,0),(18,-12),(36,-4),(54,-16),(72,0)]:
    arm.rotation_euler.y=math.radians(a)
    arm.keyframe_insert(data_path="rotation_euler",frame=f)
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
