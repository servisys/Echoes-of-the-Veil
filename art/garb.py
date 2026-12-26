# The clothes of the classes: legs, feet, arms, chests, skirts, shoulders, hats
# and things to carry, all on the hero's bones, painted in neutral tones. Every
# part has a zone, kept in its vertex colour; calling.gd chooses the pieces of a
# class and dyes each zone. Needs nude.py first.
#   python garb.py look <class ...>   quick pictures      python garb.py [draft]   bakes and writes garb.glb
from kit import *
import os,numpy as np
from mathutils.kdtree import KDTree
from mathutils.bvhtree import BVHTree
HERE=os.path.dirname(os.path.abspath(__file__));W='/tmp/garb/';ARGS=sys.argv[1:]
random.seed(7);reset()
arm,sample=load('clothed-casual.glb',['garment','hair','brows','eyes'])
A,B,TR,M,L,S,F,N,G,D=range(10)
N_=np.load(W+'nude.npz');V_=N_['v'];names=[str(n) for n in N_['names']]
NUDE=[V_[:,i] for i in range(3)]
def nude():
    me=bpy.data.meshes.new('nude');me.from_pydata(V_.tolist(),[],N_['f'].tolist());uv=me.uv_layers.new(name='flesh')
    uv.data.foreach_set('uv',N_['uv'].reshape(-1).astype(np.float32));o=link(me,'nude');return o
base=nude();tree=KDTree(len(V_));[tree.insert(c,i) for i,c in enumerate(V_)];tree.balance()
skinmesh=BVHTree.FromPolygons([Vector(c) for c in V_],[tuple(f) for f in N_['f'].tolist()]);WT=N_['w']
T=Matrix.Translation;R=lambda d,a:Matrix.Rotation(math.radians(d),4,a);Sc=lambda x,y,z:Matrix.Diagonal((x,y,z,1))
# --- materials, all pale: the dye is chosen in the game
flesh=mat('flesh',(.8,.8,.8),(.8,.8,.8),.55,0,grain=170,wear=0,bump=.12,dirt=(.42,.30,.28))
im=bpy.data.images.load(os.environ['MAKEHUMAN']+'/public/data/skins/young_caucasian_male/textures/young_lightskinned_male_diffuse.png')
w_,h_=im.size;im.scale(1024,1024);p=np.array(im.pixels[:]).reshape(-1,4);k=p[:,:3].max(1)>.05;p[:,:3]=np.clip(p[:,:3]/np.median(p[k,:3],0)*.85,0,1);im.pixels=p.ravel().tolist();im.pack()
t=flesh.node_tree;b=t.nodes['Principled BSDF'];ao=t.nodes.new('ShaderNodeAmbientOcclusion');ao.inputs['Distance'].default_value=.04;src=ao.outputs[0];q=t.nodes.new('ShaderNodeTexImage');q.image=im;u=t.nodes.new('ShaderNodeUVMap');u.uv_map='flesh';t.links.new(u.outputs[0],q.inputs[0])
x=t.nodes.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=1;t.links.new(src,x.inputs[6]);t.links.new(q.outputs[0],x.inputs[7]);t.links.new(x.outputs[2],b.inputs['Base Color'])
SOIL=(.17,.15,.13)
cloth=mat('cloth',(.62,.62,.62),(.85,.85,.85),.92,0,grain=190,weave=0,bump=.6,wear=.35,dirt=SOIL)
silk=mat('silk',(.66,.66,.66),(.9,.9,.9),.55,0,grain=90,weave=140,bump=.2,wear=.4,dirt=SOIL)
rough=mat('rough',(.52,.52,.52),(.8,.8,.8),1.,0,grain=60,weave=48,bump=1.,wear=.5,dirt=SOIL)
hide=mat('hide',(.50,.50,.50),(.92,.88,.82),.68,0,grain=110,bump=.6,wear=.7,dirt=(.12,.10,.09))
steel=mat('steel',(.50,.50,.51),(1.,1.,1.),.36,1.,grain=45,spots=(.36,.31,.27),wear=.95,dirt=(.08,.07,.06))
gold=mat('gold',(.62,.62,.62),(1.,1.,1.),.34,.95,grain=70,wear=.9,dirt=(.16,.12,.09))
mail=mat('mail',(.45,.45,.46),(1.,1.,1.),.42,.9,grain=60,weave=0,bump=.3,wear=.6,dirt=(.04,.04,.04))
fur=mat('fur',(.42,.42,.42),(.9,.88,.84),1.,0,grain=240,bump=1.,wear=.4,dirt=(.10,.09,.08))
bone=mat('bone',(.66,.60,.48),(.95,.90,.78),.6,0,grain=70,spots=(.42,.33,.22),bump=.6,wear=.8,dirt=(.12,.08,.05))
leaf=mat('leaf',(.10,.22,.04),(.42,.46,.12),.7,0,grain=60,spots=(.32,.34,.06),bump=.5,wear=.6,dirt=(.03,.05,.015))
wood=mat('wood',(.40,.24,.12),(.75,.52,.3),.6,0,grain=30,bump=.5,wear=.7,dirt=(.08,.05,.03))
linen=mat('linen',(.27,.235,.17),(.55,.50,.38),1.,0,grain=60,weave=48,bump=1.,wear=.5,dirt=(.10,.08,.06))
paper=mat('paper',(.78,.70,.52),(.95,.9,.75),.85,0,grain=60,bump=.3,wear=.4,dirt=(.3,.22,.12))
lamp=mat('lamp',(.9,.9,.9),(1,1,1),.3,0,wear=0,dirt=(.7,.7,.7))
# rings of the mail
t=mail.node_tree;b=t.nodes['Principled BSDF'];co=t.nodes.new('ShaderNodeTexCoord');vo=t.nodes.new('ShaderNodeTexVoronoi');vo.feature='DISTANCE_TO_EDGE';vo.inputs['Scale'].default_value=95;vo.inputs['Randomness'].default_value=.12;t.links.new(co.outputs['Object'],vo.inputs[0])
bp=t.nodes.new('ShaderNodeBump');bp.inputs['Strength'].default_value=1.;bp.inputs['Distance'].default_value=.006;ra=t.nodes.new('ShaderNodeValToRGB');ra.color_ramp.elements[1].position=.28;t.links.new(vo.outputs[0],ra.inputs[0]);t.links.new(ra.outputs[0],bp.inputs['Height']);t.links.new(bp.outputs[0],b.inputs['Normal'])
src=b.inputs['Base Color'].links[0].from_socket;x=t.nodes.new('ShaderNodeMix');x.data_type='RGBA';x.blend_type='MULTIPLY';x.inputs[0].default_value=.85;t.links.new(src,x.inputs[6]);t.links.new(ra.outputs[0],x.inputs[7]);t.links.new(x.outputs[2],b.inputs['Base Color'])
# --- tools
def z(o,zone):o['zone']=zone;return o
def near(o,side=None):
    """Weights of the body below."""
    o.vertex_groups.clear();gs=[o.vertex_groups.new(name=n) for n in names]
    for v in o.data.vertices:
        w=np.zeros(len(names));
        for _,i,d in tree.find_n(v.co,5):w+=WT[i]/(d+.006)**2
        w[w<w.max()*.04]=0;w/=w.sum()
        for g in np.argsort(w)[-4:]:
            if w[g]>.01:gs[g].add([v.index],float(w[g]),'REPLACE')
    return o
def region(planes,test=None,fine=0,smooth=0):
    bm=bmesh.new();bm.from_mesh(base.data)
    if test:bmesh.ops.delete(bm,geom=[f for f in bm.faces if not test(f.calc_center_median())],context='FACES')
    for c,n in planes:bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=c,plane_no=n,clear_inner=True)
    if fine:bmesh.ops.subdivide_edges(bm,edges=bm.edges[:],cuts=fine,use_grid_fill=True,smooth=.6)
    return bm
def cover(planes,off,mt,zone,test=None,rim=.006,smooth=0,crease=None,both=False,fine=0):
    """A garment lying on the body: the skin between the planes, pushed out."""
    bm=region(planes,test,fine);bm.normal_update()
    for v in bm.verts:v.co+=v.normal*(off(v.co) if callable(off) else off)
    edge={v for e in bm.edges if e.is_boundary for v in e.verts}
    for _ in range(smooth):bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if v not in edge],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
    if crease:
        bm.normal_update()
        for v in bm.verts:v.co+=v.normal*crease(v.co)
    me=bpy.data.meshes.new('c');bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,'c')
    if rim:mods(o,('SOLIDIFY',dict(thickness=rim,offset=-1,use_rim_only=True)))
    for p in o.data.polygons:p.use_smooth=True
    near(o);z(o,zone);return pair(o) if both else o
def pair(o):
    zone=o['zone'];o=join([o,mirror(o)],o.name);o['zone']=zone;return o
P=lambda *a:[(Vector(c),Vector(n)) for c,n in a]
up=lambda q:((0,0,q),(0,0,1));dn=lambda q:((0,0,q),(0,0,-1));out=lambda q:((q,0,0),(1,0,0));inn=lambda q:((q,0,0),(-1,0,0));wide=lambda q:[((q,0,0),(-1,0,0)),((-q,0,0),(1,0,0))]
def belt(q,add=0.,inside=False):
    """Half sizes and middle of the trunk at a height."""
    k=(abs(V_[:,2]-q)<.014)&(abs(V_[:,0])<.24);c=V_[k];a,b=c.min(0),c.max(0);return (b[0]+add,(b[1]-a[1])/2+add,0.,(a[1]+b[1])/2)
def hoop(rows,mt,zone,thick=.005,arc=None,count=32,bevel=.0015,bones=None):
    o=loft('h',[(q,*belt(q+0.,a)) for q,a in rows],mt,count=count,arc=arc,thick=thick,bevel=bevel);z(o,zone)
    return rigid(o,**bones) if bones else near(o)
def limb(x0,x1,rows,mt,zone,axis='arm',thick=.004,arc=None,count=16,sag=None,bones=None):
    """Tube round the left arm (along x) or leg (along z). rows: place 0..1 and what to add."""
    r=[]
    for t_,a in rows:
        q=x0+(x1-x0)*t_
        if axis=='arm':
            c=V_[(abs(V_[:,0]-q)<.02)&(V_[:,2]>1.24)];m,n=c.min(0),c.max(0);s=sag(t_) if sag else 0
            r.append((q,(n[2]-m[2])/2+a+s*.5,(n[1]-m[1])/2+a,-(m[2]+n[2])/2+s*.5,(m[1]+n[1])/2))
        else:
            c=V_[(abs(V_[:,2]-q)<.02)&(V_[:,0]>.0)&(V_[:,0]<.24)];m,n=c.min(0),c.max(0);r.append((q,(n[0]-m[0])/2+a,(n[1]-m[1])/2+a,(m[0]+n[0])/2,(m[1]+n[1])/2))
    o=loft('l',r,mt,count=count,arc=arc,thick=thick,bevel=0,place=R(90,'Y') if axis=='arm' else None)
    if bones:rigid(o,**bones)
    elif axis=='arm':
        o.vertex_groups.clear();u,lo=o.vertex_groups.new(name='upperarm_l'),o.vertex_groups.new(name='lowerarm_l')
        for v in o.data.vertices:
            k=max(0,min(1,(v.co.x-.438)/.10+.5));u.add([v.index],1-k,'REPLACE');lo.add([v.index],k,'REPLACE')
    else:
        o.vertex_groups.clear();u,lo=o.vertex_groups.new(name='thigh_l'),o.vertex_groups.new(name='calf_l')
        for v in o.data.vertices:
            k=max(0,min(1,(.506-v.co.z)/.10+.5));u.add([v.index],1-k,'REPLACE');lo.add([v.index],k,'REPLACE')
    return z(o,zone)
def tube(pts,rad,mt,zone,n=7,flat=1.):
    pts=[Vector(p) for p in pts];rad=rad if hasattr(rad,'__len__') else [rad]*len(pts);bm=bmesh.new();rows=[];u=None
    for i,p in enumerate(pts):
        d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized();u=(u-d*u.dot(d)).normalized() if u and (u-d*u.dot(d)).length>.1 else d.cross(Vector((.13,.97,.2))).normalized();v=d.cross(u);r=max(rad[i],.0004)
        rows.append([bm.verts.new(p+u*r*math.cos(k/n*math.tau)+v*r*flat*math.sin(k/n*math.tau)) for k in range(n)])
    for a,b in zip(rows,rows[1:]):
        for k in range(n):bm.faces.new((a[k],a[(k+1)%n],b[(k+1)%n],b[k]))
    bm.faces.new(rows[0]);bm.faces.new(rows[-1]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('tube');bm.to_mesh(me);bm.free();me.materials.append(mt)
    for p in me.polygons:p.use_smooth=True
    return z(link(me,'tube'),zone)
def box(size,at,mt,zone,turn=None,bevel=.004):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1);bm.transform(T(at)@(turn or Matrix())@Sc(*size));me=bpy.data.meshes.new('box');bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,'box')
    if bevel:mods(o,('BEVEL',dict(width=bevel,segments=2)))
    for p in o.data.polygons:p.use_smooth=True
    return z(o,zone)
def ball(at,r,mt,zone,n=10):
    r=r if hasattr(r,'__len__') else (r,r,r);bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=n,v_segments=max(5,n*2//3),radius=1);bm.transform(T(at)@Sc(*r));me=bpy.data.meshes.new('b');bm.to_mesh(me);bm.free();me.materials.append(mt)
    for p in me.polygons:p.use_smooth=True
    return z(link(me,'b'),zone)
def touch(x,q,lift=.0,back=False):
    h=skinmesh.ray_cast(Vector((x,1 if back else -1,q)),Vector((0,-1 if back else 1,0)))[0];return Vector((x,(h.y if h else 0.)+(lift if back else -lift),q))
def round_(x,q,lift):
    """Point of the trunk seen from the axis, at an angle x and a height."""
    c=belt(q);o=Vector((0,c[3],q));d=Vector((math.sin(x),-math.cos(x),0));h=skinmesh.ray_cast(o+d*.6,-d)[0];return (h if h else o+d*.15)+d*lift
def sheet(rows,place,mt,zone,weight,thick=.005,smooth=True):
    """Cloth as a grid of points place(i,j)."""
    n,m=rows;bm=bmesh.new();g=[[bm.verts.new(place(i/n,j/m)) for i in range(n+1)] for j in range(m+1)]
    for a,b in zip(g,g[1:]):
        for i in range(n):bm.faces.new((a[i],b[i],b[i+1],a[i+1]))
    me=bpy.data.meshes.new('s');bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,'s')
    if thick:mods(o,('SOLIDIFY',dict(thickness=thick,offset=0)))
    for p in o.data.polygons:p.use_smooth=smooth
    if weight:weight(o)
    return z(o,zone)
def hang(top,low,pull=1.):
    """Cloth below the belt follows both legs, the one it is nearer to more."""
    def put(o):
        o.vertex_groups.clear();g={n:o.vertex_groups.new(name=n) for n in('pelvis','thigh_l','thigh_r','calf_l','calf_r')}
        for v in o.data.vertices:
            t=max(0,min(1,(top-v.co.z)/.42));s=max(0,min(1,v.co.x/.16+.5));s=s*s*(3-2*s);w=min(.9,t*1.5)*pull;k=max(0,min(1,(.56-v.co.z)/.42))*.55*pull
            for n,x in(('pelvis',1-w),('thigh_l',(w-k*w)*s),('thigh_r',(w-k*w)*(1-s)),('calf_l',k*w*s),('calf_r',k*w*(1-s))):
                if x>.005:g[n].add([v.index],x,'REPLACE')
    return put
def skirt(a0,a1,z0,z1,r0,r1,mt,zone,folds=9,depth=.012,ragged=0.,seed=0,n=None,m=9,lift=0.,squash=.86,flare=1.,hem=None,scallop=0):
    n=n or max(4,int(abs(a1-a0)*9));y0=.004
    def rr(t):return r0+(r1-r0)*t**flare
    def at(u,t):
        a=a0+(a1-a0)*u;f=math.sin(a*folds+seed)*depth*t+math.sin(a*folds*2.3+seed*3)*depth*.35*t
        r=rr(t)+f+lift;q=z0+(z1-z0)*t
        if t>.7:
            e=(t-.7)/.3
            if ragged:q+=e*ragged*(abs(noise.noise(Vector((u*abs(a1-a0)*4.7,seed,3))))*1.9-.2)
            if scallop:q+=e*.035*abs(math.sin((a-a0)*scallop))
        return (r*math.sin(a),-r*(squash+(1-squash)*t*.6)*math.cos(a)+y0,q)
    o=[sheet((n,m),at,mt,zone,hang(z0,z1),.005)]
    if hem:
        w=hem[1];mt2=hem[2] if len(hem)>2 else gold;k=w/abs(z1-z0)
        def low(u,t):
            q=Vector(at(u,1-k*(1-t)));d=Vector((q.x,q.y-y0,0)).normalized();return q+d*.0045
        o.append(sheet((n,1),low,mt2,hem[0],hang(z0,z1),.004))
    return o
def fuzz(points,mt,zone,long,wide_,weight):
    """Tufts of fur: points as (place, direction)."""
    bm=bmesh.new()
    for c,d in points:
        side=d.cross(Vector((random.uniform(-.4,.4),random.uniform(-.4,.4),1))).normalized();l=long*random.uniform(.7,1.25);w=wide_*random.uniform(.7,1.3);n=side.cross(d).normalized()*l*.18
        q=[c-side*w,c+side*w,c+d*l*.55+side*w*.8+n,c+d*l*.55-side*w*.8+n];tip=c+d*l;vs=[bm.verts.new(p) for p in q]+[bm.verts.new(tip)];bm.faces.new(vs[:4]);bm.faces.new((vs[3],vs[2],vs[4]))
    me=bpy.data.meshes.new('fuzz');bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,'fuzz')
    for p in me.polygons:p.use_smooth=True
    weight(o);return z(o,zone)
def leaves(points,mt,zone,long,wide_,weight,n=1):
    """Leaves or scales: flat pointed blades bent along their rib."""
    bm=bmesh.new()
    for c,d,up_ in points:
        side=d.cross(up_).normalized();nn=side.cross(d).normalized();l=long*random.uniform(.85,1.15);w=wide_*random.uniform(.85,1.15);mid=[];a=[];b=[]
        for t,k in((0,.35),(.35,1.),(.7,.72),(1.,.02)):
            q=c+d*l*t+nn*l*(.10*math.sin(t*2.6));mid.append(bm.verts.new(q+nn*w*.22*k));a.append(bm.verts.new(q-side*w*k));b.append(bm.verts.new(q+side*w*k))
        for i in range(3):bm.faces.new((a[i],mid[i],mid[i+1],a[i+1]));bm.faces.new((mid[i],b[i],b[i+1],mid[i+1]))
    me=bpy.data.meshes.new('leaf');bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,'leaf')
    for p in me.polygons:p.use_smooth=True
    weight(o);return z(o,zone)
def rig(**w):return lambda o:rigid(o,**w)
def stick(o,**w):zone=o['zone'];rigid(o,**w);o['zone']=zone;return o
def turned(o,m):o.data.transform(m);return o
def button(at,r,mt=gold,zone=TR,d=(0,-1,0),deep=.6):
    q=Vector(d).to_track_quat('Z','Y').to_matrix().to_4x4();o=loft('bt',[(-.004,r*.9,r*.9,0,0),(r*deep*.4,r,r,0,0),(r*deep,r*.55,r*.55,0,0),(r*deep*1.05,.0005,.0005,0,0)],mt,count=10,thick=0,bevel=0);o.data.transform(T(at)@q);return near(z(o,zone))
def strapping(path,w,mt,zone,lift=.012,thick=.005):
    """A belt lying on the trunk through (angle, height) points."""
    pts=[]
    for (a0,q0),(a1,q1) in zip(path,path[1:]):
        for i in range(7):
            t=i/7;pts.append((a0+(a1-a0)*t,q0+(q1-q0)*t))
    pts.append(path[-1]);C=[round_(a,q,lift) for a,q in pts]
    def at(u,v):
        i=min(len(C)-1,round(u*(len(C)-1)));d=(C[min(i+1,len(C)-1)]-C[max(i-1,0)]).normalized();n=Vector((C[i].x,C[i].y,0)).normalized();s=d.cross(n).normalized();return C[i]+s*w*(v-.5)
    return near(sheet((len(C)-1,1),at,mt,zone,None,thick))
K={}
def piece(name,*parts):
    def flat(p):return [q for x in p for q in flat(x)] if isinstance(p,(list,tuple)) else [p]
    K[name]=flat(parts)
exec(open(os.path.join(HERE,'garb_parts.py')).read())
exec(open(os.path.join(HERE,'garb_out.py')).read())
