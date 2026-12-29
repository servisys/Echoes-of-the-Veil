import sys;sys.path.insert(0,'/tmp/art')
from look import *
import bmesh, math, random
from mathutils import Vector, Matrix, noise
SRC='/tmp/src/tonioloewald_dramatis3d/samples/out/'
def link(me,name):
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);return o
def active(o):
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
def load(file,drop,wear=()):
    bpy.ops.import_scene.gltf(filepath=SRC+file)
    arm=[o for o in bpy.data.objects if o.type=='ARMATURE'][0]
    for o in list(bpy.data.objects):
        if o.type=='MESH' and (o.name.startswith(('Ico','teeth','tongue','eyelash')) or any(o.name.startswith(d) for d in drop)): bpy.data.objects.remove(o)
    b=bpy.data.objects['body'];active(b)
    for o in list(bpy.data.objects):
        if any(o.name.startswith(w) for w in wear): o.select_set(True)
    if len(bpy.context.selected_objects)>1:
        for o in bpy.context.selected_objects:o.shape_key_clear() if o.data.shape_keys else None
        bpy.ops.object.join()
    if b.data.shape_keys: b.shape_key_clear()
    mw=b.matrix_world.copy();b.parent=None;b.data.transform(mw);b.matrix_world=Matrix()
    bm=bmesh.new();bm.from_mesh(b.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5);bm.to_mesh(b.data);bm.free()
    for m in list(b.modifiers): b.modifiers.remove(m)
    return arm,b
def mods(o,*spec):
    active(o)
    for t,kw in spec:
        m=o.modifiers.new(t,t)
        for k,v in kw.items(): setattr(m,k,v)
        bpy.ops.object.modifier_apply(modifier=m.name)
    return o
def dominant(body):
    names=[g.name for g in body.vertex_groups]
    return [names[max(v.groups,key=lambda g:g.weight).group] if v.groups else '' for v in body.data.vertices]
def shell(body,name,test,off,thick,mat,smooth=0,subd=0,keep=True,bevel=.0025):
    """Duplicate the body faces that pass test(center, dominant bones), push them out and give them thickness."""
    dom=dominant(body);o=body.copy();o.data=body.data.copy();o.name=name;bpy.context.scene.collection.objects.link(o)
    bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table()
    kill=[f for f in bm.faces if not test(f.calc_center_median(),{dom[v.index] for v in f.verts})]
    bmesh.ops.delete(bm,geom=kill,context='FACES')
    bm.normal_update()
    for v in bm.verts: v.co+=v.normal*(off(v.co) if callable(off) else off)
    for _ in range(smooth): bmesh.ops.smooth_vert(bm,verts=bm.verts,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    bm.to_mesh(o.data);bm.free();o.data.materials.clear();o.data.materials.append(mat)
    if subd: mods(o,('SUBSURF',dict(levels=subd)))
    if thick: mods(o,('SOLIDIFY',dict(thickness=thick,offset=1)))
    if bevel and thick: mods(o,('BEVEL',dict(width=bevel,segments=1,limit_method='ANGLE',angle_limit=math.radians(50))))
    for p in o.data.polygons:p.use_smooth=True
    return o
def rigid(o,**w):
    o.vertex_groups.clear()
    for b,x in w.items(): o.vertex_groups.new(name=b).add(range(len(o.data.vertices)),x,'REPLACE')
    return o
def loft(name,rings,mat,count=28,closed=True,arc=None,thick=.006,place=None,bevel=.002):
    """rings: (z, rx, ry, cx, cy). arc=(from,to) in radians for open plates, 0 = front (-Y)."""
    bm=bmesh.new();rows=[]
    a0,a1=arc or (0,math.tau);n=count if arc is None else count+1
    for z,rx,ry,cx,cy in rings:
        rows.append([bm.verts.new((cx+rx*math.sin(a0+(a1-a0)*i/count),cy-ry*math.cos(a0+(a1-a0)*i/count),z)) for i in range(n)])
    for a,b in zip(rows,rows[1:]):
        for i in range(count):
            j=(i+1)%n;bm.faces.new((a[i],a[j],b[j],b[i]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free();me.materials.append(mat);o=link(me,name)
    if thick: mods(o,('SOLIDIFY',dict(thickness=thick,offset=1)))
    if place: o.data.transform(place)
    if bevel: mods(o,('BEVEL',dict(width=bevel,segments=1,limit_method='ANGLE',angle_limit=math.radians(45))))
    for p in o.data.polygons:p.use_smooth=True
    return o
def mirror(o,sides=('_l','_r')):
    c=o.copy();c.data=o.data.copy();c.name=o.name+'R';bpy.context.scene.collection.objects.link(c)
    c.data.transform(Matrix.Scale(-1,4,(1,0,0)));c.data.flip_normals()
    for g in c.vertex_groups:g.name='#'+g.name
    for g in c.vertex_groups:
        n=g.name[1:];g.name=n[:-2]+{'_l':'_r','_r':'_l'}[n[-2:]] if n[-2:] in('_l','_r') else n
    return c
# ---- materials: layered procedural nodes, baked later
def mat(name,base,edge,rough,metal,grain=60,dirt=(.02,.015,.012),wear=.55,bump=.25,weave=0,spots=None):
    m=bpy.data.materials.new(name);m.use_nodes=True;t=m.node_tree;N=t.nodes;L=t.links;b=N['Principled BSDF']
    geo=N.new('ShaderNodeNewGeometry');co=N.new('ShaderNodeTexCoord')
    def noi(s,d=8,r=.6):
        n=N.new('ShaderNodeTexNoise');n.inputs['Scale'].default_value=s;n.inputs['Detail'].default_value=d;n.inputs['Roughness'].default_value=r;L.new(co.outputs['Object'],n.inputs['Vector']);return n.outputs['Fac']
    def ramp(f,a,c,ca=(0,0,0,1),cc=(1,1,1,1)):
        n=N.new('ShaderNodeValToRGB');n.color_ramp.elements[0].position=a;n.color_ramp.elements[1].position=c;n.color_ramp.elements[0].color=ca;n.color_ramp.elements[1].color=cc;L.new(f,n.inputs[0]);return n.outputs[0]
    def mix(f,a,c,mode='MIX'):
        n=N.new('ShaderNodeMix');n.data_type='RGBA';n.blend_type=mode
        for s,v in [(0,f),(6,a),(7,c)]:
            if hasattr(v,'links') : L.new(v,n.inputs[s])
            else: n.inputs[s].default_value=v if s==0 else (*v,1)
        return n.outputs[2]
    def mul(a,c,op='MULTIPLY'):
        n=N.new('ShaderNodeMath');n.operation=op;n.use_clamp=True
        for s,v in enumerate((a,c)):
            if hasattr(v,'links'): L.new(v,n.inputs[s])
            else:n.inputs[s].default_value=v
        return n.outputs[0]
    ao=N.new('ShaderNodeAmbientOcclusion');ao.inputs['Distance'].default_value=.05;ao.samples=8
    big=noi(5);fine=noi(grain)
    # edges: angle between the true normal and a bevelled normal
    bv=N.new('ShaderNodeBevel');bv.samples=6;bv.inputs['Radius'].default_value=.007
    dot=N.new('ShaderNodeVectorMath');dot.operation='DOT_PRODUCT';L.new(bv.outputs[0],dot.inputs[0]);L.new(geo.outputs['Normal'],dot.inputs[1])
    edgef=mul(ramp(dot.outputs['Value'],.80,.985,(1,1,1,1),(0,0,0,1)),ramp(fine,.3,.6))
    edgef=mul(edgef,wear)
    col=mix(ramp(big,.35,.7),tuple(c*.62 for c in base),base)
    col=mix(mul(ramp(fine,.42,.7),.5),col,tuple(min(1,c*1.45) for c in base))
    if spots: col=mix(mul(ramp(noi(13,10,.7),.56,.7),.8),col,spots)
    col=mix(edgef,col,edge)
    cav=ramp(ao.outputs['AO'],.25,.95,(1,1,1,1),(0,0,0,1))
    col=mix(mul(cav,.85),col,dirt)
    L.new(col,b.inputs['Base Color'])
    r=mul(mul(ramp(fine,.2,.8,(.75,)*3+(1,),(1,)*3+(1,)),rough),mul(cav,.35),'ADD');L.new(r,b.inputs['Roughness'])
    met=mul(metal,mul(1.,mul(cav,.8),'SUBTRACT')) if metal else 0
    if metal: L.new(met,b.inputs['Metallic'])
    h=fine
    if weave:
        w1=N.new('ShaderNodeTexWave');w1.inputs['Scale'].default_value=weave;w1.bands_direction='Z';w1.inputs['Distortion'].default_value=1.2
        w2=N.new('ShaderNodeTexWave');w2.inputs['Scale'].default_value=weave;w2.bands_direction='X';w2.inputs['Distortion'].default_value=1.2
        for w in (w1,w2):L.new(co.outputs['Object'],w.inputs['Vector'])
        h=mul(mul(w1.outputs['Fac'],w2.outputs['Fac']),mul(fine,.6),'ADD')
    bp=N.new('ShaderNodeBump');bp.inputs['Strength'].default_value=bump;bp.inputs['Distance'].default_value=.004
    L.new(h,bp.inputs['Height']);L.new(bp.outputs[0],b.inputs['Normal'])
    m['metal']=metal;return m
def join(objs,name):
    active(objs[0])
    for o in objs:o.select_set(True)
    bpy.ops.object.join();o=bpy.context.view_layer.objects.active;o.name=name;o.data.name=name;return o
import os
BIG=int(os.environ.get("BIG","1"));MORE=float(os.environ.get("MORE","1"))
def bake(o,path,size=1024,samples=12,margin=.004,uv=True):
    size=size*BIG
    active(o)
    if uv:
        while o.data.uv_layers:o.data.uv_layers.remove(o.data.uv_layers[0])
        o.data.uv_layers.new(name='UVMap');bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=math.radians(62),island_margin=margin,area_weight=.3);bpy.ops.object.mode_set(mode='OBJECT')
    s=bpy.context.scene;s.render.engine='CYCLES';s.cycles.samples=samples;s.render.bake.margin=6*BIG
    mats=[m for m in o.data.materials];out={}
    def run(kind,typ,cs,**kw):
        im=bpy.data.images.new(name=o.name+kind,width=size,height=size);im.colorspace_settings.name=cs
        for m in mats:
            n=m.node_tree.nodes.get('BK') or m.node_tree.nodes.new('ShaderNodeTexImage');n.name='BK';n.image=im;m.node_tree.nodes.active=n
        bpy.ops.object.bake(type=typ,**kw);im.filepath_raw=path+kind+'.png';im.file_format='PNG';im.save();out[kind]=im
    # colour and metal travel through emission so metals do not bake black
    links=[]
    def emit(sock):
        for m in mats:
            t=m.node_tree;b=t.nodes['Principled BSDF'];e=t.nodes.get('EM') or t.nodes.new('ShaderNodeEmission');e.name='EM'
            for l in list(e.inputs[0].links):t.links.remove(l)
            i=b.inputs[sock]
            if i.links:t.links.new(i.links[0].from_socket,e.inputs[0])
            else:
                v=i.default_value;e.inputs[0].default_value=tuple(v) if hasattr(v,'__len__') else (v,v,v,1)
            t.links.new(e.outputs[0],next(n for n in t.nodes if n.type=='OUTPUT_MATERIAL').inputs[0])
    emit('Base Color');run('_color','EMIT','sRGB');emit('Metallic');run('_metal','EMIT','Non-Color');emit('Roughness');run('_rough','EMIT','Non-Color')
    for m in mats:
        t=m.node_tree;t.links.new(t.nodes['Principled BSDF'].outputs[0],next(n for n in t.nodes if n.type=='OUTPUT_MATERIAL').inputs[0])
    run('_normal','NORMAL','Non-Color')
    f=bpy.data.materials.new(o.name);f.use_nodes=True;t=f.node_tree;b=t.nodes['Principled BSDF']
    def tex(k):n=t.nodes.new('ShaderNodeTexImage');n.image=out[k];return n
    t.links.new(tex('_color').outputs[0],b.inputs['Base Color'])
    import numpy as np
    a=np.zeros((size*size,4),np.float32);g=np.empty(size*size*4,np.float32)
    out['_rough'].pixels.foreach_get(g);a[:,1]=g[::4];out['_metal'].pixels.foreach_get(g);a[:,2]=g[::4];a[:,0]=1;a[:,3]=1
    orm=bpy.data.images.new(o.name+'_orm',size,size);orm.colorspace_settings.name='Non-Color';orm.pixels.foreach_set(a.ravel());orm.filepath_raw=path+'_orm.png';orm.file_format='PNG';orm.save();out['_orm']=orm
    sp=t.nodes.new('ShaderNodeSeparateColor');t.links.new(tex('_orm').outputs[0],sp.inputs[0]);t.links.new(sp.outputs[1],b.inputs['Roughness']);t.links.new(sp.outputs[2],b.inputs['Metallic'])
    nm=t.nodes.new('ShaderNodeNormalMap');t.links.new(tex('_normal').outputs[0],nm.inputs[1]);t.links.new(nm.outputs[0],b.inputs['Normal'])
    o.data.materials.clear();o.data.materials.append(f)
    for p in o.data.polygons:p.material_index=0
def skin(o,arm):
    o.parent=arm;o.matrix_parent_inverse=arm.matrix_world.inverted()
    m=o.modifiers.new('Armature','ARMATURE');m.object=arm
