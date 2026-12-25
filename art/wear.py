# Gloves, trousers and earrings, fitted on the finished hero. Reads and writes
# assets/characters, needs only bpy and pillow.  python wear.py [draft]
from kit import *
import os,sys
from PIL import Image
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','characters','')
W='/tmp/wear/';os.makedirs(W+'icon',exist_ok=True);DRAFT='draft' in sys.argv
reset();random.seed(4)
bpy.ops.import_scene.gltf(filepath=D+'hero.glb')
arm=next(o for o in bpy.data.objects if o.type=='ARMATURE')
arm.animation_data_clear()
for b in arm.pose.bones:b.matrix_basis=Matrix()
for o in list(bpy.data.objects):
    if o.type=='MESH' and o.name not in('Hero','ArmGem'):bpy.data.objects.remove(o)
def loose(o):
    mw=o.matrix_world.copy();o.parent=None;o.data.transform(mw);o.matrix_world=Matrix()
    for m in list(o.modifiers):o.modifiers.remove(m)
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=2e-5);bm.to_mesh(o.data);bm.free();return o
body=loose(bpy.data.objects['Hero']);stone=loose(bpy.data.objects['ArmGem'])
steel=mat('steel',(.17,.175,.185),(.66,.64,.6),.36,1.,grain=60,spots=(.1,.055,.03),wear=.9)
brass=mat('brass',(.36,.22,.085),(.85,.62,.3),.4,1.,grain=70,wear=.8)
leather=mat('leather',(.13,.075,.042),(.32,.2,.12),.7,0,grain=120,bump=.5,wear=.6)
strap=mat('strap',(.05,.028,.016),(.16,.1,.06),.74,0,grain=120,bump=.5,wear=.6)
wool=mat('wool',(.17,.14,.11),(.27,.23,.18),.95,0,grain=140,weave=70,bump=.8,wear=.3)
glow=bpy.data.materials.new('glow')
T=Matrix.Translation;R=lambda d,a:Matrix.Rotation(math.radians(d),4,a)
HAND=('hand','thumb','index','middle','ring','pinky')
def cut(p,at):
    # cross section of the left limb: centre and half sizes
    P=[v.co for v in body.data.vertices if v.co.x>.02 and p(v.co)]
    a=[min(c[i] for c in P) for i in range(3)];b=[max(c[i] for c in P) for i in range(3)]
    return [(a[i]+b[i])/2 for i in range(3)],[(b[i]-a[i])/2 for i in range(3)]
wrist=lambda x:cut(lambda c:abs(c.x-x)<.03 and c.z>1.25,x)
shin=lambda z:cut(lambda c:abs(c.z-z)<.03 and c.x<.23 and (z>.55 or c.x<.21),z)
def ringx(x,k,add):
    c,h=wrist(x);return (x,h[2]*k+add,h[1]*k+add,-c[2],c[1])
def sleeve(name,rows,mt,**kw):return loft(name,rows,mt,count=20,bevel=0,place=R(90,'Y'),**kw)
def tube(pts,rad,mt,n=8):
    pts=[Vector(p) for p in pts];bm=bmesh.new();rows=[]
    for i,p in enumerate(pts):
        d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized();u=d.cross(Vector((.13,.97,.2))).normalized();v=d.cross(u);r=max(rad[i],.0004)
        rows.append([bm.verts.new(p+u*r*math.cos(k/n*math.tau)+v*r*math.sin(k/n*math.tau)) for k in range(n)])
    for a,b in zip(rows,rows[1:]):
        for k in range(n):bm.faces.new((a[k],a[(k+1)%n],b[(k+1)%n],b[k]))
    bm.faces.new(rows[0]);bm.faces.new(rows[-1]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    me=bpy.data.meshes.new('tube');bm.to_mesh(me);bm.free();me.materials.append(mt)
    for p in me.polygons:p.use_smooth=True
    return link(me,'tube')
def hands(mt,off):
    return shell(body,'g',lambda c,d:c.x>.66 and all(b.startswith(HAND+('lowerarm',)) for b in d),off,0,mt)
def follow(o,one,two,at,axis,span=.03):
    # a cuff bends with both bones around the joint
    o.vertex_groups.clear();a=o.vertex_groups.new(name=one);b=o.vertex_groups.new(name=two)
    for v in o.data.vertices:
        t=max(0.,min(1.,(v.co[axis]-at)/span/2+.5));a.add([v.index],1-t,'REPLACE');b.add([v.index],t,'REPLACE')
    return o
import mathutils
tree=mathutils.bvhtree.BVHTree.FromPolygons([v.co for v in body.data.vertices],[p.vertices[:] for p in body.data.polygons])
def back(x,y,lift):
    h=tree.ray_cast(Vector((x,y,1.6)),Vector((0,0,-1)));return Vector((x,y,(h[0].z if h[0] else 1.39)+lift))
def front(x,z,lift):
    h=tree.ray_cast(Vector((x,-1,z)),Vector((0,1,0)));return Vector((x,(h[0].y if h[0] else -.05)-lift,z))
def both(parts,name):
    o=join(parts,name);return join([o,mirror(o)],name)
def cuff(mt,x0,flare,edge):
    c=sleeve('cuff',[ringx(x0,1.06,flare),ringx((x0+.725)/2,1.05,.008+flare*.4),ringx(.722,1.05,.007)],mt,thick=.004)
    e=sleeve('hem',[ringx(x0-.004,1.06,flare+.002),ringx(x0+.012,1.06,flare+.003)],edge,thick=.005)
    return [follow(c,'lowerarm_l','hand_l',.72,0),follow(e,'lowerarm_l','hand_l',.72,0)]
F={}
g=[hands(leather,.0028)]+cuff(leather,.60,.010,strap)
g+=[follow(sleeve('b',[ringx(.690,1.05,.0095),ringx(.708,1.05,.0095)],strap,thick=.004),'lowerarm_l','hand_l',.72,0)]
F['GloveSoft']=both(g,'GloveSoft')
def plates(spikes):
    g=[hands(strap,.0026)]+cuff(steel,.565,.020,brass)
    for i,x in enumerate((.735,.762,.789)):
        w=.034-.001*i;p=back(x,-.008,.0)
        o=loft('p',[(-.017,w,.014,0,0),(-.013,w+.002,.0165,0,0),(.012,w,.0145,0,0),(.017,w-.004,.011,0,0)],steel,count=14,arc=(-1.35,1.35),thick=.003,bevel=.001)
        o.data.transform(T((x,p.y,p.z-.006))@Matrix(((0,0,1,0),(1,0,0,0),(0,-1,0,0),(0,0,0,1))));g.append(rigid(o,hand_l=1.))
    for f,y in(('index',-.043),('middle',-.018),('ring',.006),('pinky',.026)):
        for j,s in(('01',.5),('02',.5)):
            b=arm.data.bones[f+'_'+j+'_l'];a=arm.matrix_world@b.head_local;c=arm.matrix_world@b.tail_local;d=(c-a).normalized();m=a.lerp(c,s);l=(c-a).length*.42
            q=d.to_track_quat('Z','Y').to_matrix().to_4x4()
            o=loft('f',[(-l,.0105,.0105,0,0),(-l*.6,.0125,.0125,0,0),(l*.6,.0118,.0118,0,0),(l,.0098,.0098,0,0)],steel,count=7,thick=.0015,bevel=0);o.data.transform(T(m)@q);g.append(rigid(o,**{f+'_'+j+'_l':1.}))
        if spikes:
            b=arm.data.bones[f+'_03_l'];a=arm.matrix_world@b.head_local;c=arm.matrix_world@b.tail_local;d=(c-a).normalized()
            g.append(rigid(tube([a,a+d*.02+Vector((0,0,.006)),a+d*.045+Vector((0,0,.001)),a+d*.062+Vector((0,0,-.012))],[.0098,.0098,.0055,.0005],steel),**{f+'_03_l':1.}))
    return g
F['GlovePlate']=both(plates(False),'GlovePlate')
F['GloveClaw']=both(plates(True),'GloveClaw')
def vein(s):
    P=[]
    for i in range(12):
        x=.585+.125*i/11;c,h=wrist(x);a=.55*math.sin(i*.9)+s
        r=1.05;P.append((x,c[1]+(h[1]*r+.024-.013*i/11)*math.sin(a),c[2]+(h[2]*r+.024-.013*i/11)*math.cos(a)))
    return follow(tube(P,[.0035]*12,glow,6),'lowerarm_l','hand_l',.72,0)
F['GloveClawGlow']=both([vein(.0),vein(1.3),vein(-1.3)],'GloveClawGlow')
# --- trousers
def leg(mt,off,smooth):
    ok=lambda c,d:.115<c.z<1.0 and all(b.startswith(('thigh','calf','pelvis','foot')) for b in d) and abs(c.x)<.24 and c.y>-.125
    o=shell(body,'l',ok,off,0,mt,smooth=smooth);return o
bag=lambda c:.006+.016*max(0.,min(1.,(c.z-.17)/.12))*max(0.,1-abs(c.z-.42)/.42)
def shaft(z0,z1,k,add,mt,arc=None,n=4,thick=.004,bone='calf_l',grow=0):
    r=[]
    for i in range(n):
        z=z0+(z1-z0)*i/(n-1);c,h=shin(z);r.append((z,h[0]*k+add+grow*math.sin(math.pi*i/(n-1)),h[1]*k+add+grow*math.sin(math.pi*i/(n-1)),c[0],c[1]))
    return rigid(loft('s',r,mt,count=16,arc=arc,thick=thick,bevel=0),**{bone:1.})
def two(parts):o=join(parts,'h');return join([o,mirror(o)],'h')
soft=[leg(wool,bag,3)]
P=[]
for s in(1,-1):
    P.append([])
    for i in range(34):
        t=i/33;z=.15+.25*t;c,h=shin(z);a=s*(t*math.tau*2.2);P[-1].append((c[0]+(h[0]*1.02+.013)*math.sin(a),c[1]-(h[1]*1.02+.013)*math.cos(a),z))
soft.append(two([rigid(tube(p,[.0055]*len(p),strap,6),calf_l=1.) for p in P]+[shaft(.395,.42,1.03,.013,strap,n=2)]))
F['LegWool']=join(soft,'LegWool')
hide=[leg(leather,lambda c:.006,2)]
hide.append(two([shaft(.14,.42,1.03,.009,strap,arc=(-1.3,1.3),grow=.006),shaft(.17,.19,1.03,.013,brass,n=2),shaft(.36,.38,1.03,.013,brass,n=2)]))
F['LegHide']=join(hide,'LegHide')
def knee(mt):
    c,h=shin(.515);o=loft('k',[(-.06,.03,.02,0,0),(-.045,.056,.045,0,0),(0,.066,.062,0,0),(.045,.058,.046,0,0),(.062,.03,.02,0,0)],mt,count=12,arc=(-1.35,1.35),thick=.004,bevel=0)
    o.data.transform(T((c[0],c[1]-h[1]*.35,.515)));return follow(o,'calf_l','thigh_l',.515,2,.09)
plate=[leg(strap,lambda c:.004,1)]
plate.append(two([shaft(.135,.45,1.04,.010,steel,arc=(-1.75,1.75),grow=.010,n=5),shaft(.13,.15,1.04,.014,brass,n=2),shaft(.44,.46,1.04,.015,brass,arc=(-1.75,1.75),n=2),knee(steel)]))
F['LegPlate']=join(plate,'LegPlate')
# --- earrings, one side each, hung at the origin
def hoop(r,w,mt=brass,n=20,y=0.):return tube([(0,r*math.sin(a),-r+r*math.cos(a)+y) for a in[math.tau*i/n for i in range(n+1)]],[w]*(n+1),mt,7)
def drop(z,r,l,mt=glow):return loft('d',[(z-l,.0003,.0003,0,0),(z-l*.72,r*.85,r*.85,0,0),(z-l*.5,r,r,0,0),(z-l*.15,r*.35,r*.35,0,0),(z,.0003,.0003,0,0)],mt,count=8,thick=0,bevel=0)
F['EarHoop']=join([hoop(.011,.0016)],'EarHoop')
F['EarDrop']=join([hoop(.0055,.0011),loft('cap',[(-.0185,.0042,.0042,0,0),(-.013,.0022,.0022,0,0),(-.0105,.0008,.0008,0,0)],brass,count=8,thick=.0006,bevel=0)],'EarDrop')
F['EarDropGlow']=join([drop(-.0135,.0062,.021)],'EarDropGlow')
F['EarFang']=join([hoop(.0065,.0013,steel),tube([(0,0,-.012),(0,-.001,-.022),(0,-.005,-.033),(0,-.012,-.042)],[.0042,.0044,.0028,.0003],steel)],'EarFang')
for s,n in((1,'GemL'),(-1,'GemR')):
    o=stone.copy();o.data=stone.data.copy();o.name=n;bpy.context.scene.collection.objects.link(o)
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x*s<0],context='VERTS');bm.to_mesh(o.data);bm.free();F[n]=o
bpy.data.objects.remove(stone)
lit=[n for n in F if n.endswith('Glow') or n.startswith('Gem')];solid=[n for n in F if n not in lit]
counts=[]
for i,n in enumerate(solid):
    mods(F[n],('TRIANGULATE',{}));k=8. if n.startswith('Ear') else 1.
    F[n].data.transform(T((i*3,0,0))@Matrix.Scale(k,4));counts.append(len(F[n].data.polygons))
for n in lit:mods(F[n],('TRIANGULATE',{}))
al=join([F[n] for n in solid],'Wear');print('INFO:x',dict(zip(solid,counts)))
bake(al,W+'wear',256 if DRAFT else 1024,3 if DRAFT else 10,margin=.003)
a=0
for i,(n,c) in enumerate(zip(solid,counts)):
    o=al.copy();o.data=al.data.copy();o.name=n;o.data.name=n;bpy.context.scene.collection.objects.link(o);F[n]=o
    bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table();bmesh.ops.delete(bm,geom=[f for f in bm.faces if not a<=f.index<a+c],context='FACES');bm.to_mesh(o.data);bm.free()
    o.data.transform(Matrix.Scale(1/(8. if n.startswith('Ear') else 1.),4)@T((-i*3,0,0)));a+=c
bpy.data.objects.remove(al)
for n,o in F.items():
    if not n.startswith('Ear'):skin(o,arm)
for o in bpy.data.objects:o.select_set(o==arm or o.name in F)
bpy.ops.export_scene.gltf(filepath=D+'wear.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_tangents=True,export_def_bones=False)
for k in('color','normal','orm'):
    im=Image.open(W+'wear_%s.png'%k).convert('RGB');im.save(D+'wear_%s.webp'%k,quality=90,method=6)
# --- pictures for the bag: file, pieces, dye, light
S=(1.,1.,1.)
ICONS=[('GloveSoft',S,None),('GlovePlate',S,None),('GloveSoft',(.45,.75,1.9),None),('GloveClaw',(.5,.42,.42),(1,.08,.0)),
 ('LegWool',S,None),('LegHide',S,None),('LegPlate',S,None),('LegPlate',(.62,.6,1.25),None),
 ('EarHoop',(1.,.62,.45),None),('EarDrop',S,(1,.3,.0)),('EarDrop',(.9,1.1,1.5),(.2,.5,1.)),('EarFang',(.5,.48,.55),None),('EarDrop',(.45,.35,.35),(1,.0,.01))]
s=bpy.context.scene;shot(W+'x.png',res=(16,16),samples=1);s.render.film_transparent=True;s.render.image_settings.color_mode='RGBA'
body.hide_render=True
base=F['LegPlate'].data.materials[0];t=base.node_tree;bs=t.nodes['Principled BSDF'];src=bs.inputs['Base Color'].links[0].from_socket
mx=t.nodes.new('ShaderNodeMix');mx.data_type='RGBA';mx.blend_type='MULTIPLY';mx.inputs[0].default_value=1;t.links.new(src,mx.inputs[6]);t.links.new(mx.outputs[2],bs.inputs['Base Color'])
fire=bpy.data.materials.new('fire');fire.use_nodes=True;fb=fire.node_tree.nodes['Principled BSDF'];fb.inputs['Emission Strength'].default_value=1.1
for n in lit:F[n].data.materials.clear();F[n].data.materials.append(fire)
sheet=Image.open(D+'finds_icons.webp').convert('RGBA').crop((0,0,640,384));big=Image.new('RGBA',(640,768));big.paste(sheet,(0,0))
for i,(n,dye,light) in enumerate(ICONS):
    for m,o in F.items():o.hide_render=m not in(n,n+'Glow')
    mx.inputs[7].default_value=(*dye,1)
    if light:fb.inputs['Emission Color'].default_value=(*light,1);fb.inputs['Base Color'].default_value=(*light,1)
    if n.startswith('Glove'):
        for m,o in F.items():
            if m in(n,n+'Glow'):
                bm=bmesh.new();c=o.data.copy();bm.from_mesh(c);bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.co.x<0],context='VERTS');bm.to_mesh(c);bm.free();o['full']=1;o.data=c
        cam,at,lens=(.62,-.62,2.02),(.738,-.01,1.375),84
    elif n.startswith('Leg'):cam,at,lens=(.95,-2.55,.85),(0,-.02,.53),92
    else:cam,at,lens=(.13,-.05,-.005),(0,-.003,-.02),88
    f=W+'icon/%02d.png'%i;shot(f,cam=cam,at=at,res=(192,192),samples=6 if DRAFT else 24,lens=lens)
    k=15+i;big.paste(Image.open(f).convert('RGBA').resize((128,128),Image.LANCZOS),(k%5*128,k//5*128))
big.save(D+'finds_icons.webp',quality=92,method=6)
