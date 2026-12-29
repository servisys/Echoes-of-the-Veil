# Previews and export, read by garb.py.
import json
for o in new:bpy.data.objects.remove(o)
bpy.data.objects.remove(sample);bpy.data.objects.remove(base)
LIMIT=dict(LegSlim=1500,LegHide=1500,LegBare=1700,LegBaggy=2400,LegPlate=3600,BootTall=2200,BootFur=2300,BootPlate=2200,BootSoft=1500,FootBare=1600,HandBare=1700,HandGlove=1700,ArmSleeve=2400,ArmCoat=1900,ArmBell=2300,ArmPuff=2600,ArmBare=3000,ArmWrap=3000,ArmMail=2600,ArmPlate=3000,
 TopPlate=4200,TopRobe=3200,TopJerkin=3600,TopGi=2800,TopDoublet=3800,TopCoat=3600,TopMail=3400,TopStrap=3000,TopBare=2200,Bind=700,TopFur=3400,TopLeaf=3200,TopBone=4200,TopVest=3400,Breast=1500)
TOTAL={}
for n,parts in K.items():
    for p in parts:
        for v in p.data.uv_layers[:]:
            pass
        c=p.data.color_attributes.new('Color','FLOAT_COLOR','POINT');a=np.ones((len(p.data.vertices),4),np.float32);a[:,0]=p['zone']/16;a[:,1]=0;a[:,2]=0;c.data.foreach_set('color',a.ravel())
        if not p.data.uv_layers.get('flesh'):
            for v in p.data.uv_layers[:]:p.data.uv_layers.remove(v)
            p.data.uv_layers.new(name='flesh')
        for m in p.data.uv_layers[:]:
            if m.name!='flesh':p.data.uv_layers.remove(m)
    o=join(parts,n);n0=sum(len(p.vertices)-2 for p in o.data.polygons);lim=int(LIMIT.get(n,3000)*MORE)
    mods(o,('TRIANGULATE',{}))
    if n0>lim:mods(o,('DECIMATE',dict(ratio=lim/n0)))
    K[n]=o;TOTAL[n]=(n0,len(o.data.polygons))
print('INFO:x',TOTAL)
if ARGS and ARGS[0]=='look':
    PAL={A:(.25,.03,.02),B:(.09,.05,.12),TR:(.75,.45,.14),M:(.6,.6,.62),L:(.10,.05,.03),S:(.75,.5,.38),F:(.22,.14,.09),N:(1,1,1),G:(.3,.9,1.),D:(.05,.045,.05)}
    mats={}
    for o in K.values():
        za=np.empty(len(o.data.vertices)*4,np.float32);o.data.color_attributes['Color'].data.foreach_get('color',za);zz=np.round(za[::4]*16).astype(int)
        base_=[m.name.split('.')[0] for m in o.data.materials];o.data.materials.append(o.data.materials[0]);keep=list(o.data.materials)
        slots={}
        for p in o.data.polygons:
            k=(p.material_index,int(zz[p.vertices[0]]))
            if k not in slots:
                key=(keep[k[0]].name,k[1])
                if key not in mats:
                    m=keep[k[0]].copy();t=m.node_tree;b=t.nodes['Principled BSDF'];s_=b.inputs['Base Color'].links[0].from_socket;x=t.nodes.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=1;t.links.new(s_,x.inputs[6]);x.inputs[7].default_value=(*[c*1.5 for c in PAL[k[1]]],1);t.links.new(x.outputs[2],b.inputs['Base Color'])
                    if k[1]==G:b.inputs['Emission Color'].default_value=(*PAL[G],1);b.inputs['Emission Strength'].default_value=2
                    mats[key]=m
                o.data.materials.append(mats[key]);slots[k]=len(o.data.materials)-1
            p.material_index=slots[k]
    sets={'x':ARGS[1:]} if '+' not in ' '.join(ARGS[1:]) else {i:a.split('+') for i,a in enumerate(ARGS[1:])}
    for k,s in sets.items():
        for n,o in K.items():o.hide_render=n not in s
        shot('/tmp/garb/look_%s_f.png'%k,cam=(1.2,-3.6,1.5),at=(0,0,.98),res=(560,620),samples=5,lens=66);shot('/tmp/garb/look_%s_b.png'%k,cam=(-1.2,3.6,1.7),at=(0,0,.98),res=(560,620),samples=5,lens=66)
    sys.exit()

# --- bake: clothes on one picture, everything carried or worn on top on another
DRAFT='draft' in ARGS;SIZE=512 if DRAFT else 2048
GROUP={'garb':[n for n in K if n[:2] in('Le','Bo','Fo','Ha','Ar','To','Lo','Bi','Br')],'gear':[n for n in K if n[:2] in('Sh','Wa','Ne','Hd','Bk','Wp')]};assert sum(map(len,GROUP.values()))==len(K)
OUT=[]
for g,ns in GROUP.items():
    counts=[];held={}
    for i,n in enumerate(ns):
        o=K[n];held[n]=1;o.data.transform(T((i*3,0,0)));counts.append(len(o.data.polygons))
        c=o.data.attributes.new('id','INT','FACE');c.data.foreach_set('value',np.full(counts[-1],i,np.int32))
    al=join([K[n] for n in ns],g)
    al.data.uv_layers.new(name='UVMap');al.data.uv_layers['UVMap'].active=True;al.data.uv_layers['UVMap'].active_render=True;active(al)
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(66),island_margin=.0012,area_weight=.4);bpy.ops.object.mode_set(mode='OBJECT')
    for o in bpy.data.objects:o.hide_render=o!=al
    bpy.context.scene.cycles.device='CPU';bake(al,W+g,SIZE,3 if DRAFT else 8,uv=False);al.data.uv_layers.remove(al.data.uv_layers['flesh'])
    for i,n in enumerate(ns):
        o=al.copy();o.data=al.data.copy();o.name=n;o.data.name=n;bpy.context.scene.collection.objects.link(o)
        bm=bmesh.new();bm.from_mesh(o.data);k=bm.faces.layers.int['id'];bmesh.ops.delete(bm,geom=[f for f in bm.faces if f[k]!=i],context='FACES');bm.to_mesh(o.data);bm.free()
        o.data.transform(T((-i*3,0,0)));o.data.attributes.remove(o.data.attributes['id']);o.data.color_attributes.active_color=o.data.color_attributes['Color'];o.data.color_attributes.render_color_index=0
        if not n.startswith('Wp'):skin(o,arm)
        else:o.vertex_groups.clear()
        OUT.append(o)
    bpy.data.objects.remove(al);print('INFO:x baked',g,flush=True)
bpy.ops.object.select_all(action='DESELECT')
for o in OUT+[arm]:o.hide_render=False;o.select_set(True)
arm.animation_data_clear()
bpy.ops.export_scene.gltf(filepath=W+'garb.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_tangents=False,export_def_bones=False,export_vertex_color='ACTIVE',export_all_vertex_colors=False)
