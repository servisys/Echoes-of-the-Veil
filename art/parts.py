# Separate face and hands from the clothes, so a villager's coat can be dyed. Then export.
import sys
from kit import *
n,body=sys.argv[1:3];bpy.ops.wm.open_mainfile(filepath='/tmp/art/%s.blend'%n);o=bpy.data.objects[body];dom=dominant(o)
sk=lambda b:b in('Head','neck_01') or b.startswith(('hand','index','middle','ring','pinky','thumb'))
f=o.copy();f.data=o.data.copy();f.name='Face';bpy.context.scene.collection.objects.link(f)
for x,want in((o,False),(f,True)):
    bm=bmesh.new();bm.from_mesh(x.data);bm.verts.ensure_lookup_table();bmesh.ops.delete(bm,geom=[q for q in bm.faces if all(sk(dom[v.index]) for v in q.verts)!=want],context='FACES');bm.to_mesh(x.data);bm.free()
for a in list(bpy.data.actions):
    if a.name not in('Wait','Greet','Talk'):bpy.data.actions.remove(a)
arm=[q for q in bpy.data.objects if q.type=='ARMATURE'][0];ad=arm.animation_data_create();ad.action=None
for t in list(ad.nla_tracks):ad.nla_tracks.remove(t)
for a in bpy.data.actions:t=ad.nla_tracks.new();t.name=a.name;t.strips.new(a.name,0,a)
bpy.ops.object.select_all(action='DESELECT');arm.name='Rig';arm.select_set(True)
for q in bpy.data.objects:
    if q.type=='MESH':q.select_set(True)
bpy.ops.export_scene.gltf(filepath='/tmp/art/glb/%s.glb'%n,use_selection=True,export_image_format='NONE',export_animation_mode='NLA_TRACKS',export_yup=True,export_tangents=True,export_force_sampling=True,export_optimize_animation_size=True,export_def_bones=False,export_morph=False)
print('INFO:x',n,[(q.name,len(q.data.polygons)) for q in bpy.data.objects if q.type=='MESH'])
