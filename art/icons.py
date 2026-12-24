from kit import *
bpy.ops.wm.open_mainfile(filepath='/tmp/art/finds.blend')
names=[o.name for o in bpy.data.objects if o.type=='MESH'];print('INFO:x',names)
with bpy.data.libraries.load('/tmp/art/hero.blend') as(a,b):b.objects=['Hero']
core=b.objects[0];bpy.context.scene.collection.objects.link(core);core.parent=None
for m in list(core.modifiers):core.modifiers.remove(m)
dom=dominant(core);bm=bmesh.new();bm.from_mesh(core.data);bm.verts.ensure_lookup_table()
bmesh.ops.delete(bm,geom=[v for v in bm.verts if dom[v.index]=='Head' or v.co.z<.9 or abs(v.co.x)>.21 or v.co.z>1.52],context='VERTS');bm.to_mesh(core.data);bm.free()
s=bpy.context.scene;shot('/tmp/art/x.png',res=(16,16),samples=1);s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA'
def glow(c):
    m=bpy.data.materials.new('g');m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Emission Color'].default_value=(*c,1);b.inputs['Emission Strength'].default_value=5;b.inputs['Base Color'].default_value=(*c,1);return m
G=dict(Astral=(.35,.45,1),Hammer=(1,.6,.15),Thorn=(1,.03,.05),Hood=(.6,.8,.9),Horned=(1,.5,.15),Skull=(.2,.9,1),Crown=(1,.04,.04),Ember=(1,.25,.04))
W='Axe Mace Scimitar Astral Hammer Thorn'.split();HE='Hood Horned Skull Crown'.split();C=dict(Strap=(.9,.62,.42),Plain=(.62,.45,.32),Frost=(.8,1.1,1.6),Ribs=(.42,.4,.42),Ember=(.2,.17,.18))
def only(*k):
    for o in bpy.data.objects:
        if o.type=='MESH':o.hide_render=o.name not in k
tm=core.data.materials[0].node_tree;bs=tm.nodes['Principled BSDF'];src=bs.inputs['Base Color'].links[0].from_socket;mx=tm.nodes.new('ShaderNodeMix');mx.data_type='RGBA';mx.blend_type='MULTIPLY';mx.inputs[0].default_value=1;tm.links.new(src,mx.inputs[6]);tm.links.new(mx.outputs[2],bs.inputs['Base Color'])
import os;os.makedirs('/tmp/art/icon',exist_ok=True)
for i,n in enumerate(W+HE+list(C)):
    only(n,n+'Glow',*(['Hero'] if n in C else []))
    if n+'Glow' in bpy.data.objects:
        o=bpy.data.objects[n+'Glow'];o.data.materials.clear();o.data.materials.append(glow(G[n]))
    if n in W:
        a=.24 if n in('Axe','Hammer') else .4
        z=dict(Axe=.28,Mace=.29,Scimitar=.38,Astral=.55,Hammer=.28,Thorn=.42)[n];d=dict(Axe=2.1,Mace=2.0,Scimitar=2.2,Astral=2.3,Hammer=2.2,Thorn=2.4)[n]
        for k in(n,n+'Glow'):
            if k in bpy.data.objects:
                o=bpy.data.objects[k];o.matrix_world=Matrix.Rotation(math.radians(38),4,'Y')@Matrix.Rotation(math.radians(70),4,'Z')@Matrix.Translation((0,0,-z))
        cam,at=(0,-d,0),(0,0,0)
    elif n in HE:cam,at=(.55,-1.25,1.78),((0,-.03,1.66) if n!='Horned' else (0,-.03,1.73))
    else:mx.inputs[7].default_value=(*C[n],1);cam,at=((.75,-1.55,1.4) if n!='Frost' else (.9,-1.5,1.55)),(0,0,1.23)
    shot('/tmp/art/icon/%02d.png'%i,cam=cam,at=at,res=(192,192),samples=24,lens=78 if n in W else (80 if n!='Horned' else 62))
