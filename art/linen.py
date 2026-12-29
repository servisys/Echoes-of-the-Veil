# What a hero wears before finding anything: a linen shirt, wool trousers and
# plain shoes. They are cut on the body itself, so they follow every figure.
# Writes linen.glb and its three pictures, in the same form as garb.py.
# usage: python linen.py <garb.glb> <output folder>
import bpy,bmesh,sys
import numpy as np
from mathutils import noise,Vector
from PIL import Image,ImageFilter
from scipy.spatial import cKDTree
GARB,OUT=sys.argv[-2:]
import os
Q=int(os.environ.get('BIG','1'));SIZE=512*Q
LEATHER,SKIN,OWN=4,5,7
I=np.interp
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=GARB)
arm=[x for x in bpy.data.objects if x.type=='ARMATURE'][0]
keep={}
for x in list(bpy.data.objects):
    n=x.name.split('.')[0]
    if x is arm:continue
    if n in('TopBare','ArmBare','LegSlim','BootSoft'):keep[n]=x
    else:bpy.data.objects.remove(x)
B=[b.name for b in arm.data.bones]
def read(o):
    g=[y.name for y in o.vertex_groups];n=len(o.data.vertices)
    p=np.array([o.matrix_world@v.co for v in o.data.vertices]);w=np.zeros((n,len(B)))
    for i,v in enumerate(o.data.vertices):
        for k in v.groups:w[i,B.index(g[k.group])]=k.weight
    z=np.zeros(n)
    c=o.data.color_attributes[0]
    if c.domain=='POINT':z=np.array([round(d.color[0]*16) for d in c.data])
    else:
        for l in o.data.loops:z[l.vertex_index]=round(c.data[l.index].color[0]*16)
    return p,w,[tuple(f.vertices) for f in o.data.polygons],z
def weld(p,w,f):
    # The seams of the pictures are doubled points: one surface again.
    key={};at=[]
    for v in p:at.append(key.setdefault(tuple(np.round(v,4)),len(key)))
    q=np.zeros((len(key),3));u=np.zeros((len(key),w.shape[1]))
    for i,k in enumerate(at):q[k]=p[i];u[k]=w[i]
    g=[tuple(at[i] for i in t) for t in f];return q,u,[t for t in g if len(set(t))==len(t)]
def normals(p,f):
    n=np.zeros_like(p)
    for t in f:
        c=np.cross(p[t[1]]-p[t[0]],p[t[2]]-p[t[0]])
        for i in t:n[i]+=c
    return n/np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-9)
def used(p,w,f):
    k=sorted({i for t in f for i in t});m={a:b for b,a in enumerate(k)}
    return p[k],w[k],[tuple(m[i] for i in t) for t in f]
def fold(p,s,seed):return np.array([noise.noise(Vector((v[0]*s[0]+seed,v[1]*s[1],v[2]*s[2]))) for v in p])
def finer(p,w,f):
    # Each side is cut in two, or folds would have nothing to bend.
    p=list(p);w=list(w);mid={};g=[]
    def m(a,b):
        k=(min(a,b),max(a,b))
        if k not in mid:mid[k]=len(p);p.append((p[a]+p[b])/2);w.append((w[a]+w[b])/2)
        return mid[k]
    for t in f:
        for i in range(1,len(t)-1):
            a,b,c=t[0],t[i],t[i+1];x,y,z=m(a,b),m(b,c),m(c,a);g+=[(a,x,z),(x,b,y),(z,y,c),(x,y,z)]
    return np.array(p),np.array(w),g
def edges(f):
    n={}
    for t in f:
        for a,b in zip(t,t[1:]+t[:1]):n[(a,b)]=1
    return [(a,b) for a,b in n if (b,a) not in n]
# Pulls the border chosen by `which` along, in as many steps as given.
def draw(p,w,f,which,steps):
    p=list(p);w=list(w);f=list(f)
    rim=[(a,b) for a,b in edges(f) if which(p[a]) and which(p[b])]
    last={i:i for e in rim for i in e}
    for step in steps:
        new={}
        for i,j in last.items():new[i]=len(p);p.append(step(p[j]));w.append(w[j])
        for a,b in rim:f+=[(last[b],last[a],new[a]),(last[b],new[a],new[b])]
        last=new
    return np.array(p),np.array(w),f
def put(name,p,w,f,zone,uv,flat=None):
    me=bpy.data.meshes.new(name);me.from_pydata(p.tolist(),[],f)
    n=np.array([l.vertex_index for l in me.loops]);me.uv_layers.new(name='UVMap').data.foreach_set('uv',uv[n].astype('f').ravel())
    c=me.color_attributes.new('Color','FLOAT_COLOR','POINT')
    c.data.foreach_set('color',np.array([[z/16,0,0,1] for z in zone],'f').ravel())
    for q in me.polygons:q.use_smooth=True
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    for i,r in enumerate(w):
        for k in np.argsort(-r)[:4]:
            if r[k]>.01:(o.vertex_groups.get(B[k]) or o.vertex_groups.new(name=B[k])).add([i],float(r[k]/r.sum()),'REPLACE')
    o.parent=arm;o.modifiers.new('a','ARMATURE').object=arm
    print(name,len(f));return o
# Around the body and along it. The left half of the picture is linen, the right wool.
def wrap(a,b,x0,x1):return np.c_[x0+(x1-x0)*(.5+.5*np.sin(a)),np.clip(b,.01,.99)]

# The shirt: open at the neck, blousing at the waist, loose over the hips.
p,w,f=weld(*read(keep['TopBare'])[:3])
neck=lambda c:c[2]>1.452-np.clip(-c[1],0,.2)*.55+abs(c[0])*.18
skin=[t for t in f if p[list(t)].mean(0)[2]>1.33 and p[list(t)].mean(0)[1]<.2 and neck(p[list(t)].mean(0)+np.array([0,0,.06]))]
sp,sw,sf=used(p,w,skin)
cloth=[t for t in f if not neck(p[list(t)].mean(0))]
q,u,g=finer(*used(p,w,cloth));n=normals(q,g)
loose=I(q[:,2],[.93,.98,1.02,1.06,1.12,1.2,1.35,1.45],[.036,.018,.012,.018,.028,.022,.016,.010])
q=q+n*(loose+.010*fold(q,(16,16,5),1)*I(q[:,2],[1.2,1.45],[1,.3]))[:,None]
# The neckline is a clean curve, a little raised like a hem.
for i in {i for e in edges(g) for i in e}:
    if abs(q[i,0])<.13 and q[i,2]>1.33:q[i,2]=1.458-np.clip(-q[i,1],0,.2)*.55+abs(q[i,0])*.18
low=q[:,2].min()
def hem(k):
    def go(v):
        a=np.arctan2(v[1]+.01,v[0]);r=1.065
        return np.array([v[0]*r,(v[1]+.012)*r-.012+.004*np.sin(a*9),v[2]-.032+.004*np.sin(a*5+k)])
    return go
q,u,g=draw(q,u,g,lambda v:v[2]<low+.05,[hem(0),hem(1),hem(2)])
pel,l,r=[B.index(x) for x in('pelvis','thigh_l','thigh_r')]
for i in np.where(q[:,2]<low)[0]:
    s=np.clip((low-q[i,2])/.09,0,1)*.55;side=np.clip(.5+q[i,0]/.16,0,1);u[i]*=0;u[i,pel]=1-s;u[i,l]=s*side;u[i,r]=s*(1-side)
P=np.r_[q,sp-normals(p,f)[sorted({i for t in skin for i in t})]*.001];W=np.r_[u,sw];F=g+[tuple(i+len(q) for i in t) for t in sf]
uv=wrap(np.arctan2(P[:,0],-P[:,1]),(P[:,2]-.8)/.75,.02,.47)
uv[len(q):]=(.25,.985)
put('TopLinen',P,W,F,[OWN]*len(q)+[SKIN]*len(sp),uv)
# The sleeves, gathered at the wrist.
p,w,f=weld(*read(keep['ArmBare'])[:3])
q,u,g=used(p,w,f)
# Rings and bracers of the bare arm are drawn in: only its line is wanted.
x=abs(q[:,0]);c=np.c_[np.sign(q[:,0])*x,I(x,[.13,.21,.36,.44,.55,.7],[-.015,-.018,-.018,-.021,-.024,-.024]),I(x,[.13,.21,.36,.44,.55,.7],[1.335,1.362,1.375,1.380,1.384,1.384])]
d=q-c;d[:,0]=0;rr=np.linalg.norm(d,axis=1)
ring=[]
XS=np.r_[np.linspace(.118,.66,28),.672,.684,.694];K=20
for s in(1,-1):
    base=len(ring);near=cKDTree(q[np.sign(q[:,0])==s]);own=u[np.sign(q[:,0])==s]
    ring.append((s,base))
V=[];WW=[];G=[];Z=[]
for s in(1,-1):
    T=cKDTree(q[np.sign(q[:,0])==s]);own=u[np.sign(q[:,0])==s];first=len(V)
    for i,X in enumerate(XS):
        cy=I(X,[.13,.21,.36,.44,.55,.7],[-.015,-.018,-.018,-.021,-.024,-.024]);cz=I(X,[.13,.21,.36,.44,.55,.7],[1.335,1.360,1.375,1.380,1.384,1.384])
        ry=I(X,[.118,.15,.21,.30,.42,.50,.60,.655,.672,.694],[.098,.104,.092,.076,.062,.066,.066,.060,.043,.046]);rz=I(X,[.118,.15,.21,.30,.42,.50,.60,.655,.672,.694],[.110,.126,.102,.077,.062,.066,.068,.060,.042,.045])
        for j in range(K):
            a=j/K*2*np.pi;k=1+.07*noise.noise(Vector((X*22,np.cos(a)*1.6+s*3,np.sin(a)*1.6)))+.03*np.sin(a*6)*I(X,[.60,.655,.69],[0,1,.6])
            v=np.array([s*X,cy+np.cos(a)*ry*k,cz+np.sin(a)*rz*k-.006*I(X,[.3,.6,.67],[0,1,0])]);V.append(v)
            dd,nn=T.query(v,k=6);h=1/(dd+.01)**2;WW.append((own[nn]*(h/h.sum())[:,None]).sum(0))
    for i in range(len(XS)-1):
        for j in range(K):
            a,b,cc,e=[first+i*K+j,first+i*K+(j+1)%K,first+(i+1)*K+(j+1)%K,first+(i+1)*K+j]
            G.append((a,b,cc,e) if s>0 else (e,cc,b,a))
V=np.array(V);G=[tuple(reversed(t)) for t in G]
a=np.arctan2(V[:,1]+.02,V[:,2]-1.375);put('ArmLinen',V,np.array(WW),G,[OWN]*len(V),wrap(a,(abs(V[:,0])-.1)/.65,.02,.47))
# Trousers.
p,w,f=weld(*read(keep['LegSlim'])[:3])
q,u,g=used(p,w,f);n=normals(q,g)
k=I(q[:,2],[.09,.16,.30,.50,.75,.95],[.006,.010,.017,.019,.012,.006])
q=q+n*(k+.008*fold(q,(13,13,17),4)*I(q[:,2],[.1,.3,.7,.95],[.6,1,1,.2]))[:,None]
a=np.arctan2(q[:,0]-np.sign(q[:,0])*.1,-q[:,1]);put('LegLinen',q,u,g,[LEATHER]*len(q),wrap(a,q[:,2],.53,.98))
# Shoes: those of the wardrobe, without their gold.
o=keep.pop('BootSoft');o.name=o.data.name='BootPoor'
for c in o.data.color_attributes:
    for d in c.data:
        if round(d.color[0]*16)!=SKIN:d.color=(LEATHER/16,0,0,1)
o.data.materials.clear()
for x in keep.values():bpy.data.objects.remove(x)

rng=np.random.default_rng(3)
def cloud(sx,sy):
    im=Image.fromarray((rng.random((SIZE//sy+2,SIZE//sx+2))*255).astype('uint8')).resize((SIZE,SIZE),Image.BICUBIC);return np.asarray(im).astype('f')/255-.5
height=cloud(14,90)*1.2+cloud(46,30)*.6+cloud(7,30)*.6
height=np.asarray(Image.fromarray(((height+1.5)*80).clip(0,255).astype('uint8')).filter(ImageFilter.GaussianBlur(2))).astype('f')/80
gy,gx=np.gradient(height);nm=np.dstack([-gx*5,gy*5,np.ones_like(gx)]);nm/=np.linalg.norm(nm,axis=2,keepdims=True)
shade=1+.22*(height-height.mean())+.10*cloud(4,4)
half=np.arange(SIZE)<SIZE//2
tone=np.where(half[None,:,None],np.array([.37,.315,.235]),np.array([.50,.46,.43]))
dirt=I(np.linspace(1,0,SIZE),[0,.16,.4],[.72,.9,1])[:,None]
col=tone*(shade*np.where(half[None],dirt,I(np.linspace(1,0,SIZE),[0,.3,.6],[.65,.9,1])[:,None]))[...,None]
col[:12*Q]=.667
Image.fromarray((np.clip(col,0,1)*255).astype('uint8')).save(OUT+'/linen_color.webp',quality=90,method=6)
nm[:12*Q]=(0,0,1);Image.fromarray(((nm*.5+.5)*255).astype('uint8')).save(OUT+'/linen_normal.webp',quality=90,method=6)
orm=np.zeros((SIZE,SIZE,3),'uint8');orm[...,0]=255;orm[...,1]=232;orm[:12*Q,:,1]=150
Image.fromarray(orm).save(OUT+'/linen_orm.webp',quality=90,method=6)
for x in bpy.data.objects:x.select_set(True)
bpy.ops.export_scene.gltf(filepath=OUT+'/linen.glb',use_selection=True,export_animations=False,export_materials='NONE',export_vertex_color='ACTIVE',export_all_vertex_colors=True)
