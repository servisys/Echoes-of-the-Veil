# Severed parts of the enemies, stumps and entrails. python gore.py  (writes gore.glb)
import bpy,bmesh,math,os,random
from mathutils import Vector as V, noise
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','characters','')
bpy.ops.wm.read_factory_settings(use_empty=True)
random.seed(4);OUT=[]
skinm=bpy.data.materials.new('Hide');flesh=bpy.data.materials.new('Flesh')
MODELS=('husk','grave','rune','pine','bell','name','dusk','herald')
def below(arm,root):
    s=set()
    def go(b):
        s.add(b.name)
        for c in b.children:go(c)
    go(arm.data.bones[root]);return s
def lump(bm,at,axis,r,mat,seed=0):
    """An uneven disc of flesh with a bone in the middle."""
    z=axis.normalized();x=z.cross(V((.1,.9,.3))).normalized();y=z.cross(x);prev=None;n=14
    rings=((1.,-.10,0),(.96,.10,0),(.70,.22,0),(.42,.16,0),(.30,.14,1),(.27,.52,1),(.12,.55,1))
    for k,(rr,h,b) in enumerate(rings):
        row=[]
        for i in range(n):
            a=i/n*math.tau;w=1+(.16*noise.noise(V((math.cos(a)*1.7+seed,math.sin(a)*1.7,k*.6))) if not b else 0);hh=h+(.16*noise.noise(V((math.cos(a)*2.3,math.sin(a)*2.3+seed,k))) if not b else .10*math.sin(a*3+seed)*(k==5))
            row.append(bm.verts.new(at+(x*math.cos(a)+y*math.sin(a))*r*rr*w+z*r*hh))
        if prev:
            for i in range(n):
                f=bm.faces.new((prev[i],prev[(i+1)%n],row[(i+1)%n],row[i]));f.material_index=mat;f.smooth=not b
        prev=row
    f=bm.faces.new(prev);f.material_index=mat
def paint(me,at,axis,r,hide=True):
    """Vertex colour: raw meat, dark at the rim, pale bone."""
    c=me.color_attributes.new('Color','BYTE_COLOR','CORNER');z=axis.normalized()
    for p in me.polygons:
        for li in p.loop_indices:
            co=me.vertices[me.loops[li].vertex_index].co-at;h=co.dot(z);d=(co-z*h).length/r
            if hide and p.material_index==0:t=(1,1,1)
            elif d<.36 and h>r*.02:t=(.62,.50,.36) if h>r*.3 else (.34,.05,.03)
            else:
                g=.5+.5*noise.noise(co*70);t=(.26+.22*g,.012+.03*g,.012+.02*g) if d<.9 else (.13,.006,.008)
            c.data[li].color=(*t,1)
def finish(name,bm,at,axis,r,mats):
    me=bpy.data.meshes.new(name);bm.to_mesh(me)
    for m in mats:me.materials.append(m)
    paint(me,at,axis,r,len(mats)>1);o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    o.data.transform(__import__('mathutils').Matrix.Translation(-at));OUT.append(o);return o
def tube(bm,pts,r,n=8,seed=0):
    prev=None
    for i,p in enumerate(pts):
        d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized();x=d.cross(V((.2,.3,.9))).normalized();y=d.cross(x);rr=r*(1+.20*math.sin(i*1.9+seed))*(.3 if i in(0,len(pts)-1) else 1)
        row=[bm.verts.new(p+(x*math.cos(a/n*math.tau)+y*math.sin(a/n*math.tau))*rr) for a in range(n)]
        if prev:
            for a in range(n):f=bm.faces.new((prev[a],prev[(a+1)%n],row[(a+1)%n],row[a]));f.smooth=True
        prev=row
for model in MODELS:
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=D+model+'.glb');new=[o for o in bpy.data.objects if o not in old]
    arm=[o for o in new if o.type=='ARMATURE'][0];body=[o for o in new if o.type=='MESH' and o.name.split('.')[0] in('Body','Pine')][0]
    names=[g.name for g in body.vertex_groups]
    for part,root in(('Head','Head'),('Arm','upperarm_r'),('Leg','calf_r')):
        inside=below(arm,root);keep=[sum(g.weight for g in v.groups if names[g.group] in inside)>.5 for v in body.data.vertices]
        bm=bmesh.new();bm.from_mesh(body.data);bm.verts.ensure_lookup_table()
        bmesh.ops.delete(bm,geom=[v for v in bm.verts if not keep[v.index]],context='VERTS')
        bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5)
        b=arm.data.bones[root];at=arm.matrix_world@b.head_local;axis=-(arm.matrix_world.to_3x3()@(b.tail_local-b.head_local)).normalized()
        if part=='Head':at=at+V((0,0,-.01));axis=V((0,.12,-1))
        near=[v.co for v in bm.verts if abs((v.co-at).dot(axis))<.05];r=sorted(((c-at)-axis*(c-at).dot(axis)).length for c in near)[len(near)//2] if near else .06
        r=min(max(r*.92,.045),.085)
        me=bpy.data.meshes.new('t');bm.to_mesh(me);t=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(t)
        n=len(me.vertices);goal=620 if part=='Head' else 420
        if n>goal:
            bpy.context.view_layer.objects.active=t;m=t.modifiers.new('d','DECIMATE');m.ratio=goal/n;bpy.ops.object.modifier_apply(modifier='d')
        bm=bmesh.new();bm.from_mesh(t.data);bpy.data.objects.remove(t)
        for f in bm.faces:f.material_index=0;f.smooth=True
        lump(bm,at,axis,r,1,len(OUT))
        if part=='Head':
            # torn skin and a piece of windpipe under the jaw
            for k in range(7):
                a=k/7*math.tau;p=at+V((math.cos(a)*r*.9,math.sin(a)*r*.9,.0));q=[bm.verts.new(p+V((math.cos(a+w)*.012,math.sin(a+w)*.012,0))) for w in(-1.2,1.2)]+[bm.verts.new(p+V((math.cos(a)*.01,math.sin(a)*.01,-random.uniform(.03,.07))))]
                f=bm.faces.new(q);f.material_index=1
        o=finish(model+'_'+part,bm,at,axis,r,(skinm,flesh));print('INFO:x',o.name,n,len(o.data.vertices),round(r,3),[round(x,3) for x in at])
    # the upper half of the body, arms hanging, open at the waist
    for side,sg in(('r',-1),('l',1)):
        for bone,way in(('upperarm_'+side,V((sg*.42,-.10,-1))),('lowerarm_'+side,V((sg*.10,-.55,-1)))):
            pb=arm.pose.bones[bone];bpy.context.view_layer.update();m=pb.matrix.copy()
            now=(pb.tail-pb.head).normalized();goal=(arm.matrix_world.to_3x3().inverted()@way).normalized();turn=now.rotation_difference(goal).to_matrix().to_4x4()
            T=__import__('mathutils').Matrix.Translation(pb.head);pb.matrix=T@turn@T.inverted()@m
    bpy.context.view_layer.update()
    ev=body.evaluated_get(bpy.context.evaluated_depsgraph_get());me=bpy.data.meshes.new_from_object(ev)
    inside=below(arm,'spine_01');keep=[sum(g.weight for g in v.groups if names[g.group] in inside)>.5 for v in body.data.vertices]
    bm=bmesh.new();bm.from_mesh(me);bm.transform(body.matrix_world);bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if not keep[v.index]],context='VERTS');bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-5)
    b=arm.data.bones['spine_01'];at=arm.matrix_world@b.head_local
    me=bpy.data.meshes.new('t');bm.to_mesh(me);t=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(t);n=len(me.vertices)
    if n>2200:
        bpy.context.view_layer.objects.active=t;m=t.modifiers.new('d','DECIMATE');m.ratio=2200/n;bpy.ops.object.modifier_apply(modifier='d')
    bm=bmesh.new();bm.from_mesh(t.data);bpy.data.objects.remove(t)
    for f in bm.faces:f.material_index=0;f.smooth=True
    low=[v.co for v in bm.verts if v.co.z<at.z+.05];r=.14
    lump(bm,at+V((0,0,.02)),V((0,.05,-1)),r,1,len(OUT));tail=[]
    for k in range(5):
        a=k/5*math.tau;tail.append([at+V((math.cos(a)*r*.5+.02*math.sin(i*.9+k),math.sin(a)*r*.4+.02*math.cos(i*1.1+k*2),-.02-(.13+.05*k)*i/9)) for i in range(10)])
    seen=len(bm.faces)
    for k,p in enumerate(tail):tube(bm,p,.017,7,k)
    bm.faces.ensure_lookup_table()
    for f in bm.faces[seen:]:f.material_index=1
    o=finish(model+'_Half',bm,at,V((0,.05,-1)),r,(skinm,flesh));print('INFO:x',o.name,n,len(o.data.vertices),[round(x,3) for x in at])
    for o in new:bpy.data.objects.remove(o)
bm=bmesh.new();lump(bm,V(),V((0,0,1)),1.,0,3);finish('Stump',bm,V(),V((0,0,1)),1.,(flesh,))
def gut(name,pts,r):
    bm=bmesh.new()
    for k,p in enumerate(pts):tube(bm,p,r,8,k)
    me=bpy.data.meshes.new(name);bm.to_mesh(me);me.materials.append(flesh);c=me.color_attributes.new('Color','BYTE_COLOR','CORNER')
    for p in me.polygons:
        for li in p.loop_indices:
            g=.5+.5*noise.noise(me.vertices[me.loops[li].vertex_index].co*38);c.data[li].color=(.30+.26*g,.045+.09*g,.045+.07*g,1)
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o);OUT.append(o)
# loops hanging out of a belly wound, origin at the wound, front is -Y
def loop(x,w,l,s):return [V((x+w*math.sin(t*math.pi*2.3+s)*(.5+t*.5),-.03-.075*math.sin(min(1.,t*2.2)*math.pi/2)-.02*math.sin(t*9+s),.03-l*math.sin(t*math.pi)-.02*t)) for t in[i/22 for i in range(23)]]
gut('Entrails',[loop(-.05,.045,.30,0),loop(.045,.05,.22,2.),loop(.0,.06,.38,4.1)],.021)
# the same heap once it lies on the ground
heap=[]
for k in range(3):heap.append([V((.17*math.sin(t*11+k*2.1)*(.35+.65*t)+.05*k,.15*math.cos(t*9.3+k*1.3)*(.35+.65*t),.024+.030*(1+math.sin(t*17+k))*(1-t*.6))) for t in[i/34 for i in range(35)]])
gut('Heap',heap,.022)
# torn pieces with a splinter of bone, for bodies that burst
for k in range(3):
    bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=2,radius=1.)
    for v in bm.verts:
        c=v.co.copy();v.co=V((c.x*.075,c.y*.048,c.z*.036))*(1+.55*noise.noise(c*1.7+V((k*5,0,0))))
    seen=len(bm.verts);tube(bm,[V((-.02+.022*i,.01*math.sin(i+k),.006*i)) for i in range(6)],.010,5,k);bone=set(range(seen,len(bm.verts)))
    me=bpy.data.meshes.new('Gib%d'%k);bm.to_mesh(me);me.materials.append(flesh);c=me.color_attributes.new('Color','BYTE_COLOR','CORNER')
    for p in me.polygons:
        p.use_smooth=True
        for li in p.loop_indices:
            i=me.loops[li].vertex_index;g=.5+.5*noise.noise(me.vertices[i].co*60);c.data[li].color=(.62,.50,.36,1) if i in bone else (.24+.24*g,.012+.04*g,.012+.03*g,1)
    o=bpy.data.objects.new('Gib%d'%k,me);bpy.context.scene.collection.objects.link(o);OUT.append(o)
bpy.ops.object.select_all(action='DESELECT')
for o in OUT:o.select_set(True)
bpy.ops.export_scene.gltf(filepath=D+'gore.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_yup=True,export_tangents=False,export_vertex_color='ACTIVE')
