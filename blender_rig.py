"""Reusable planar skeleton for separately prepared character layers."""
import bpy
import math
from mathutils import Vector

def create_rig(name, joints):
    """joints maps bone names to (head, tail, parent name), in world coordinates."""
    if bpy.context.object and bpy.context.object.mode != 'OBJECT':
        bpy.ops.object.mode_set(mode='OBJECT')
    bpy.ops.object.select_all(action='DESELECT')
    data=bpy.data.armatures.new(name)
    rig=bpy.data.objects.new(name,data)
    bpy.context.scene.collection.objects.link(rig)
    bpy.context.view_layer.objects.active=rig
    rig.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    try:
        for key,(head,tail,parent) in joints.items():
            if (Vector(tail)-Vector(head)).length < .0001:
                raise ValueError("Zero length bone: "+key)
            bone=data.edit_bones.new(key)
            bone.head=head;bone.tail=tail
        for key,(_,_,parent) in joints.items():
            if parent:
                data.edit_bones[key].parent=data.edit_bones[parent]
    finally:
        bpy.ops.object.mode_set(mode='OBJECT')
    rig.show_in_front=True
    return rig

def attach_layer(rig, obj, bone_name):
    """Rigid bone weights preserve the original texture without global warping."""
    if bone_name not in rig.data.bones:
        raise ValueError("Unknown bone: "+bone_name)
    group=obj.vertex_groups.new(name=bone_name)
    group.add(list(range(len(obj.data.vertices))),1.0,'REPLACE')
    modifier=obj.modifiers.new("VisionEngine skeleton",'ARMATURE')
    modifier.object=rig
    return modifier

def animate_bone(rig,name,keys):
    bone=rig.pose.bones[name]
    bone.rotation_mode='XYZ'
    for frame,degrees in keys:
        # Convert world plane normal into the rest bone's local axes.
        axis=bone.bone.matrix_local.to_3x3().inverted() @ Vector((0,1,0))
        from mathutils import Quaternion
        bone.rotation_euler=Quaternion(axis,math.radians(degrees)).to_euler('XYZ')
        bone.keyframe_insert(data_path='rotation_euler',frame=frame)
