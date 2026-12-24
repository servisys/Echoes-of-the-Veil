from kit import *
import sys
name,meshes,clips=sys.argv[1],sys.argv[2].split(','),sys.argv[3].split(',')
bpy.ops.wm.open_mainfile(filepath='/tmp/art/%s.blend'%name)
arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
out='/tmp/art/glb/';import os;os.makedirs(out,exist_ok=True)
for a in list(bpy.data.actions):
    if a.name not in clips:bpy.data.actions.remove(a)
if clips!=['-']:
    ad=arm.animation_data_create();ad.action=None
    for t in list(ad.nla_tracks):ad.nla_tracks.remove(t)
    for a in bpy.data.actions:
        t=ad.nla_tracks.new();t.name=a.name;t.strips.new(a.name,0,a)
bpy.ops.object.select_all(action='DESELECT')
arm.name='Rig'
for o in bpy.data.objects:
    if o.name in meshes:o.select_set(True)
arm.select_set(True)
bpy.ops.export_scene.gltf(filepath=out+name+'.glb',use_selection=True,export_image_format='NONE',export_animation_mode='NLA_TRACKS' if clips!=['-'] else 'ACTIONS',export_animations=clips!=['-'],export_yup=True,export_tangents=True,export_force_sampling=True,export_optimize_animation_size=True,export_def_bones=False,export_morph=False)
if bpy.data.objects.get('Sword'):
    bpy.ops.object.select_all(action='DESELECT');s=bpy.data.objects['Sword'];s.matrix_world=Matrix();s.select_set(True)
    bpy.ops.export_scene.gltf(filepath=out+name+'_weapon.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_tangents=True)
if name=='hero':
    import itertools
    for a in('Walk','Jog','Sprint'):
        act=bpy.data.actions[a];arm.animation_data.action=act
        if act.slots:arm.animation_data.action_slot=act.slots[0]
        for t in arm.animation_data.nla_tracks:t.mute=True
        pr=None;v=[]
        for f in range(0,round(act.frame_range[1])+1):
            bpy.context.scene.frame_set(f);p=[arm.matrix_world@arm.pose.bones['ball_'+s].head for s in 'lr']
            if pr:
                k=0 if p[0].z<p[1].z else 1;v.append((p[k].y-pr[k].y)*30)
            pr=p
        v.sort();print('INFO:x',a,'speed at 30fps',round(v[len(v)//2],2),act.frame_range[:])
