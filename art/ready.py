# The animals that carry a rider, made from ready models of other authors
# (names and licences in assets/ASSETS.md). This script brings each to the size
# of the game, gives it our bones, evens out its legs, puts mane and tail on
# the horse and the saddle of the horse on everybody. Writes assets/characters
# and the pictures in assets/materials/mounts. Units are metres, y is up and
# the animal looks toward -z.
# python art/ready.py FOLDER_OF_MODELS horse stag cat wolf ...
import sys,os
import numpy as np,bpy,bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree
HERE=os.path.dirname(os.path.abspath(__file__))
MODELS=sys.argv[1]
CHAR=os.path.join(HERE,'..','assets','characters');PICT=os.path.join(HERE,'..','assets','materials','mounts')
rng=np.random.default_rng(5)
A=lambda *a:np.array(a,float)
def st(a,b,x):
    t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
UP={'hips':None,'spine':'hips','chest':'spine','neck':'chest','neck2':'neck','head':'neck2','tail':'hips','tail2':'tail','tail3':'tail2'}
for n in 'lr':UP.update({'fore_'+n:'chest','knee_'+n:'fore_'+n,'fetlock_'+n:'knee_'+n,'thigh_'+n:'hips','hock_'+n:'thigh_'+n,'heel_'+n:'hock_'+n})
NAMES=list(UP)
LEGS=('fore','knee','fetlock','thigh','hock','heel')
game=lambda V:np.c_[V[:,0],V[:,2],-V[:,1]]
back=lambda V:np.c_[V[:,0],-V[:,2],V[:,1]]

# ---------------------------------------------------------------- meshes
def points(o):
    v=np.empty(len(o.data.vertices)*3);o.data.vertices.foreach_get('co',v);return v.reshape(-1,3)
def put(o,V):
    o.data.vertices.foreach_set('co',V.ravel());o.data.update()
def only(o):
    bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
def bring(name,turn,tall):
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=os.path.join(MODELS,name+'.glb'))
    o=[o for o in bpy.data.objects if o not in old and o.type=='MESH'][0]
    o.parent=None;only(o);bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.customdata_custom_splitnormals_clear();bpy.ops.mesh.remove_doubles(threshold=max(o.dimensions)*1e-5)
    bpy.ops.object.mode_set(mode='OBJECT')
    V=game(points(o));a=np.radians(turn);V=V@A([np.cos(a),0,-np.sin(a)],[0,1,0],[np.sin(a),0,np.cos(a)])
    V=(V-A((V[:,0].max()+V[:,0].min())/2,V[:,1].min(),(V[:,2].max()+V[:,2].min())/2))*tall/np.ptp(V[:,1])
    put(o,back(V));o.data.polygons.foreach_set('use_smooth',[True]*len(o.data.polygons));return o
# Loose pieces: a number for each point.
def pieces(o):
    n=len(o.data.vertices);e=np.empty(len(o.data.edges)*2,int);o.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2)
    lab=np.arange(n)
    while True:
        m=np.minimum(lab[e[:,0]],lab[e[:,1]]);new=lab.copy();np.minimum.at(new,e[:,0],m);np.minimum.at(new,e[:,1],m);new=new[new]
        if (new==lab).all():return lab
        lab=new
def take(o,keep,name):
    c=o.copy();c.data=o.data.copy();c.name=name;c.data.name=name;bpy.context.scene.collection.objects.link(c)
    bm=bmesh.new();bm.from_mesh(c.data);bm.verts.ensure_lookup_table()
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if not keep[v.index]],context='VERTS');bm.to_mesh(c.data);bm.free();return c
def faces_uv(o):
    u=np.empty(len(o.data.loops)*2);o.data.uv_layers[0].data.foreach_get('uv',u);return u.reshape(-1,2)
def set_uv(o,u):o.data.uv_layers[0].data.foreach_set('uv',u.ravel());o.data.update()
def slot(o):
    m=np.empty(len(o.data.polygons),int);o.data.polygons.foreach_get('material_index',m);return m
def join(os_,name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in os_:o.select_set(True)
    bpy.context.view_layer.objects.active=os_[0];bpy.ops.object.join();o=bpy.context.view_layer.objects.active;o.name=name;o.data.name=name;return o
def lighter(o,tris):
    n=sum(len(p.vertices)-2 for p in o.data.polygons)
    if n>tris:
        only(o);m=o.modifiers.new('d','DECIMATE');m.ratio=tris/n;m.use_collapse_triangulate=True;bpy.ops.object.modifier_apply(modifier='d')
def tree(o):
    return BVHTree.FromPolygons([tuple(v) for v in game(points(o))],[tuple(p.vertices) for p in o.data.polygons])

# ----------------------------------------------------------------- bones
def armature(J):
    d=bpy.data.armatures.new('Rig');o=bpy.data.objects.new('Rig',d);bpy.context.scene.collection.objects.link(o);only(o)
    bpy.ops.object.mode_set(mode='EDIT')
    for n in NAMES:
        kid=[k for k in NAMES if UP[k]==n];p=J[n]
        # The end of a chain goes on for a while; elsewhere up to the next joint.
        if n in J.get('ends',{}):q=J['ends'][n]
        elif n=='hips':q=J['spine']
        elif n=='chest':q=J['neck']
        else:q=J[kid[0]] if kid else p+(p-J[UP[n]])*.6
        b=d.edit_bones.new(n);b.head=back(p[None])[0];b.tail=back(A(*q)[None])[0];b.roll=0
        if UP[n]:b.parent=d.edit_bones[UP[n]]
    bpy.ops.object.mode_set(mode='OBJECT');return o
# Weights by heat on a closed copy of the body; the rest takes them from there.
def heat(body,rig,voxel):
    c=body.copy();c.data=body.data.copy();bpy.context.scene.collection.objects.link(c);only(c)
    # Only the hide, with its holes closed: whiskers and claws take from it.
    lab=pieces(c);d=take(c,lab==np.bincount(lab).argmax(),'t');bpy.data.objects.remove(c);c=d;only(c)
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.fill_holes(sides=0);bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
    q=game(points(c));print('hide',len(q),q.min(0).round(2),q.max(0).round(2))
    m=c.modifiers.new('r','REMESH');m.mode='VOXEL';m.voxel_size=voxel;bpy.ops.object.modifier_apply(modifier='r');lighter(c,30000)
    # Crumbs inside, and faces without area, stop the heat.
    lab=pieces(c);print('crumbs',len(np.unique(lab))-1);d=take(c,lab==np.bincount(lab).argmax(),'t');bpy.data.objects.remove(c);c=d;only(c)
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.remove_doubles(threshold=.002);bpy.ops.mesh.dissolve_degenerate(threshold=.001);bpy.ops.mesh.quads_convert_to_tris();bpy.ops.object.mode_set(mode='OBJECT')
    bpy.ops.object.select_all(action='DESELECT');c.select_set(True);rig.select_set(True);bpy.context.view_layer.objects.active=rig
    bpy.ops.object.parent_set(type='ARMATURE_AUTO')
    W=np.zeros((len(c.data.vertices),len(NAMES)));at={g.index:NAMES.index(g.name) for g in c.vertex_groups if g.name in NAMES}
    for v in c.data.vertices:
        for g in v.groups:
            if g.group in at:W[v.index,at[g.group]]=g.weight
    lost=(W.sum(1)<1e-4).sum();print('heat',len(W),'without',lost)
    if lost:
        # Where the heat does not arrive (antlers): as the nearest that has it.
        from scipy.spatial import cKDTree
        P=points(c);k=W.sum(1)>1e-4;W[~k]=W[k][cKDTree(P[k]).query(P[~k])[1]]
    W=smooth(c,W,4);t=tree(c);F=[tuple(p.vertices) for p in c.data.polygons];V=game(points(c));bpy.data.objects.remove(c)
    return t,F,V,W
def smooth(o,W,n):
    e=np.empty(len(o.data.edges)*2,int);o.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2);k=np.bincount(e.ravel(),minlength=len(W))[:,None]+1e-9
    for _ in range(n):
        s=np.zeros_like(W);np.add.at(s,e[:,0],W[e[:,1]]);np.add.at(s,e[:,1],W[e[:,0]]);W=.5*W+.5*s/k
    return W/np.maximum(W.sum(1,keepdims=True),1e-9)
def near(P,H):
    t,F,V,W=H;R=np.zeros((len(P),len(NAMES)))
    for i,p in enumerate(P):
        q,_,f,_=t.find_nearest(Vector(p));f=F[f];d=[1/(np.linalg.norm(V[k]-np.array(q))+1e-4) for k in f];R[i]=sum(w*W[k] for w,k in zip(d,f))/sum(d)
    return R
# What lies on the back goes with it, never with a leg.
def trunk(P,J):
    W=np.zeros((len(P),len(NAMES)));z=P[:,2];a=st(J['spine'][2]+.05,J['hips'][2],z);b=st(J['spine'][2]-.05,J['chest'][2],z)
    W[:,0]=a;W[:,2]=b;W[:,1]=1-a-b;return W
def bind(o,W,rig):
    W=np.where(W<.01,0,W)
    # Four bones for a point, as the phone wants.
    cut=np.sort(W,1)[:,-4][:,None];W=np.where(W<cut,0,W);W/=np.maximum(W.sum(1,keepdims=True),1e-9)
    o.vertex_groups.clear()
    for k,n in enumerate(NAMES):
        g=o.vertex_groups.new(name=n)
        for i in np.nonzero(W[:,k])[0]:g.add([int(i)],float(W[i,k]),'REPLACE')
    o.parent=rig;m=o.modifiers.new('rig','ARMATURE');m.object=rig
# From the stance of the author to ours: both legs of a pair stand alike.
def stance(S,T):
    M={}
    for n in NAMES:
        up=UP[n];a=S[n];b=T[n];kid=[k for k in NAMES if UP[k]==n];R=np.eye(3)
        if n in S.get('turned',{}):R=S['turned'][n]
        elif n[:-2] in LEGS and kid:
            u=S[kid[0]]-a;v=T[kid[0]]-b;R=np.array(Vector(u).rotation_difference(Vector(v)).to_matrix())
            R=R*np.linalg.norm(v)/np.linalg.norm(u)
        M[n]=(R,b-R@a)
    return M
def moved(P,W,M):
    R=np.zeros_like(P)
    for k,n in enumerate(NAMES):
        if W[:,k].any():R+=W[:,k:k+1]*(P@M[n][0].T+M[n][1])
    return R

# ------------------------------------------------------------------ hair
def ribbon(V,F,C,path,w,way,tint):
    b=len(V);n=len(path)
    for i,p in enumerate(path):
        u=i/(n-1);d=np.cross(path[min(i+1,n-1)]-path[max(i-1,0)],way);d/=np.linalg.norm(d)+1e-9;k=w*(1-.75*u**2.2);lift=A(*way)*.006
        V+=[p-d*k,p+lift,p+d*k];C+=[tint*(.75+.5*u)]*3
        if i:F+=[(b+3*i-3,b+3*i-2,b+3*i+1,b+3*i),(b+3*i-2,b+3*i-1,b+3*i+2,b+3*i+1)]
def bare(name,V,F,C,rough):
    me=bpy.data.meshes.new(name);me.from_pydata([tuple(v) for v in back(np.array(V))],[],F);o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    c=me.color_attributes.new('Color','FLOAT_COLOR','POINT');c.data.foreach_set('color',np.c_[np.array(C),np.full(len(C),rough)].ravel())
    me.polygons.foreach_set('use_smooth',[True]*len(me.polygons));return o
H=lambda s:np.array([(int(s[i:i+2],16)/255)**2.2 for i in(0,2,4)])
def clear(t,p,s,gap):
    # Out of the neck, sideways.
    for _ in range(8):
        q,n,_,d=t.find_nearest(Vector(p))
        if q is None:break
        inside=(Vector(p)-q).dot(n)<0;d=-d if inside else d
        if d>=gap:break
        p=p+A(s,0,0)*(gap-d+.003)
    return p
def mane(t,crest,root,V,F,C,W,many=52):
    dark=['100a08','160e0a','0b0706'];cz=np.array(crest)
    def top(u):
        x=u*(len(cz)-1);i=min(int(x),len(cz)-2);p=cz[i]*(1-x+i)+cz[i+1]*(x-i);h=t.ray_cast(Vector((0,3.2,p[1])),Vector((0,-1,0)))[0];return A(0,h[1]-.012,p[1])
    for row in range(3):
        for i in range(many):
            u=np.clip((i+.5*(row%2)+rng.uniform(-.3,.3))/(many-1),0,1);p=top(u);s=1 if row<2 or rng.random()<.45 else -1
            L=rng.uniform(.26,.4)*(1-.3*u)*(1.05-.12*row);path=[p]
            for k in range(1,7):
                v=k/6;q=A(s*((.05+.015*row)*min(1,v*2.6)),p[1]+.05*np.sin(v*2.4)*(v<.6)-L*v**1.25,p[2]+.03*v+.018*np.sin(v*5+i));path.append(clear(t,q,s,.01+.007*row))
            b=len(V);ribbon(V,F,C,path,rng.uniform(.016,.028),(s*.95,.3,0),H(dark[rng.integers(3)]));W+=['near']*(len(V)-b)
    e=top(1.)
    for i in range(9):
        a=(i-4)*.011;path=[e+A(a*.5,.0,0)]
        for k in range(1,6):
            u=k/5;z=e[2]-.03-.17*u;h=t.ray_cast(Vector((a*(1+1.6*u),3.2,z)),Vector((0,-1,0)))[0];path.append(A(a*(1+1.6*u),(h[1] if h else path[-1][1]-.05)+.012,z))
        b=len(V);ribbon(V,F,C,path,.018,(0,.6,-.8),H('1c110d'));W+=['head']*(len(V)-b)
def brush(root,V,F,C,W,many=80):
    for i in range(many):
        a=rng.uniform(0,6.28);r=np.sqrt(rng.random());L=rng.uniform(.8,1.1)*(1-.14*r);path=[]
        for k in range(9):
            u=k/8;w=.02+.075*np.sin(np.pi*min(1,u*.85+.1));out=.13*np.sin(min(1,u*2.6)*np.pi/2)
            path.append(root+A(np.cos(a)*r*w,.03*np.sin(u*4)*(u<.4)-L*u**1.15,out+np.sin(a)*r*w-.05*u))
        b=len(V);ribbon(V,F,C,path,rng.uniform(.018,.03),(np.cos(a)*.8+.1,.1,np.sin(a)+.3),H(['1a100c','24160f','120b09'][rng.integers(3)]))
        for v in V[b:]:
            u=(root[1]-v[1]);W.append(u)

# -------------------------------------------------------------- the tack
def radius(t,z,a,axis):
    d=Vector((np.sin(a),np.cos(a),0));best=None;o=Vector((0,axis,z));r=0
    # The farthest wall, seen from outside.
    h=t.ray_cast(o+d*1.6,-d);return 1.6-h[3] if h[0] else None
# From the back of the horse to the back of another: same distance from the hide.
def refit(P,src,dst,az,bz,axis):
    R=P.copy()
    for i,p in enumerate(P):
        z2=bz+(p[2]-az)*1.;d=A(p[0],p[1]-axis[0]);r=np.linalg.norm(d);a=np.arctan2(d[0],d[1])
        r1=radius(src,p[2],a,axis[0]);r2=radius(dst,z2,a,axis[1])
        r1=r if r1 is None else r1;r2=r1 if r2 is None else r2
        q=max(r2+(r-r1),.02);R[i]=(np.sin(a)*q,axis[1]+np.cos(a)*q,z2)
    return R

def export(name,rig,parts):
    for o in list(bpy.data.objects):
        if o!=rig and o not in parts:bpy.data.objects.remove(o)
    m=bpy.data.materials.new('coat')
    for o in parts:
        o.name=o.data.name=o.name.split('.')[0];o.data.validate()
        o.data.materials.clear();o.data.materials.append(m)
        for u in [l.name for l in o.data.uv_layers][1:]:o.data.uv_layers.remove(o.data.uv_layers[u])
        if o.name=='Horse':
            # Where a point is at rest, for stripes and dapples.
            P=game(points(o));L=np.empty(len(o.data.loops),int);o.data.loops.foreach_get('vertex_index',L);u=o.data.uv_layers.new(name='Rest');u.data.foreach_set('uv',np.c_[P[L,2],P[L,1]+.55*np.abs(P[L,0])].ravel())
        print('  ',o.name,len(o.data.vertices),sum(len(p.vertices)-2 for p in o.data.polygons))
    bpy.ops.export_scene.gltf(filepath=os.path.join(CHAR,name+'.glb'),export_format='GLB',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_materials='PLACEHOLDER',export_animations=False)
def picture(im,name,size):
    from PIL import Image
    a=np.empty(len(im.pixels),np.float32);im.pixels.foreach_get(a);a=a.reshape(im.size[1],im.size[0],-1)[::-1,:,:3]
    Image.fromarray((np.clip(a,0,1)*255).astype('uint8')).resize((size,size),Image.LANCZOS).save(os.path.join(PICT,name+'.webp'),quality=88,method=6)
def image(o,kind):
    # The picture behind a socket of the material.
    r=[]
    for m in o.data.materials:
        b=[n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED'][0];q=[b.inputs[kind]];im=None
        while q and im is None:
            s=q.pop(0)
            for l in s.links:
                if l.from_node.type=='TEX_IMAGE':im=l.from_node.image;break
                q+=list(l.from_node.inputs)
        r.append(im)
    return r

def even(J,side):
    # One list for the right side; the left mirrors it.
    R={}
    for n in NAMES:
        k=n[:-2] if n[:-2] in LEGS and n not in J else n;p=A(*J[k])
        if k==n:R[n]=p;continue
        if n[:-2] in LEGS:p[0]=abs(p[0])*(1 if n[-1]=='r' else -1)
        R[n]=p
    return R

# ------------------------------------------------------------- the horse
# Joints of the model at the size it was measured: width, height, how far ahead.
HORSE=dict(file='cavallo-1',turn=180,tall=2.45,scale=.96,mid=.28,
 S=dict(hips=(0,1.5,-.78),spine=(0,1.55,-.38),chest=(0,1.52,.12),neck=(0,1.62,.42),neck2=(0,1.9,.72),head=(0,2.2,1.),tail=(0,1.7,-1.3),tail2=(0,1.4,-1.42),tail3=(0,1.,-1.44),
  fore=(.19,1.22,.26),knee=(.205,.66,.235),fetlock=(.21,.2,.25),thigh=(.19,1.3,-.86),hock=(.205,.74,-1.235),heel=(.21,.2,-1.2)),
 T=dict(hock=(.2,.735,-1.17),heel=(.2,.2,-1.06)),ends=dict(head=(0,1.85,1.35)),nose=(0,1.78,1.33))
def place(P,c):return A(1,1,1)*np.c_[P[:,0],P[:,1],-(P[:,2]+c['mid'])]*c['scale']+A(0,0,.02)
def measured(o,c):
    # Its front is at -z already, the joints were read with the front at +.
    V=game(points(o));V[:,2]*=-1;put(o,back(place(V,c)))
def joints(c):
    # The sides were read on the model before its half turn.
    J={}
    for k,v in c['S'].items():
        v=A(*v)
        if k[-2:] in('_l','_r'):k=k[:-1]+('r' if k[-1]=='l' else 'l');v[0]*=-1
        J[k]=place(v[None],c)[0]
    S=even(J,1);S['ends']={k:place(A(*v)[None],c)[0] for k,v in c.get('ends',{}).items()}
    more={k:place(A(*v)[None],c)[0] for k,v in c.get('T',{}).items()};J={k:v for k,v in J.items() if k[:-2] not in more};J.update(more);T=even(J,1);T['ends']=S['ends'];S['turned']=c.get('turned',{});return S,T
def horse_parts():
    o=bring('cavallo-1',HORSE['turn'],HORSE['tall']);measured(o,HORSE)
    lab=pieces(o);V=game(points(o));mi=slot(o);vm=np.zeros(len(V),int)
    for p in o.data.polygons:vm[list(p.vertices)]=p.material_index
    ids,cnt=np.unique(lab[vm==0],return_counts=True);ids=ids[np.argsort(-cnt)]
    body=take(o,lab==ids[0],'Horse');cloth=take(o,lab==ids[1],'Cloth')
    kind=np.full(len(V),-1)
    for i in np.unique(lab[vm!=0]):
        k=lab==i;lo,hi=V[k].min(0),V[k].max(0);m=vm[k][0];c=(lo+hi)/2
        if m==1:kind[k]=1 if (hi[2]-lo[2]>.7 and hi[1]-lo[1]>.2 and lo[2]<-1.) or (abs(c[0])>.27 and c[1]<1.36 and abs(c[2])<.3) or (abs(c[2])<.25 and lo[1]<1.05) else 0
        else:kind[k]=0 if m==2 else 2
        if m==1:print('   strap',lo.round(2),hi.round(2),kind[k][0])
    return o,body,cloth,take(o,kind==0,'Saddle'),take(o,kind==1,'Loose'),take(o,kind==2,'Armour')
# One picture for the whole tack: straps, saddle, plates, blanket.
QUAD={1:(0,.5),2:(.5,.5),3:(0,0),0:(.5,0)}
def atlas(o):
    for p in o:
        u=faces_uv(p);m=np.repeat(slot(p),[len(q.vertices) for q in p.data.polygons])
        u[m==0]=(u[m==0]-A(.76,.28))/A(.24,.72)
        u=np.clip(u,.004,.996)*.5+np.array([QUAD[k] for k in m]);set_uv(p,u)
def atlas_pictures(o):
    from PIL import Image
    for kind,name,size in(('Base Color','tack',1024),('Normal','tack_n',1024)):
        out=Image.new('RGB',(size,size));h=size//2
        for m,im in enumerate(image(o,kind)):
            a=np.empty(len(im.pixels),np.float32);im.pixels.foreach_get(a);a=a.reshape(im.size[1],im.size[0],-1)[::-1,:,:3];s=im.size[0]
            if m==0:a=a[:int(s*.72),int(s*.76):]
            x,y=QUAD[m];out.paste(Image.fromarray((np.clip(a,0,1)*255).astype('uint8')).resize((h,h),Image.LANCZOS),(int(x*size),int((.5-y)*size)))
        out.save(os.path.join(PICT,name+'.webp'),quality=88,method=6)

def faces_of(o,q):
    # The straps have the upper left quarter of the picture, but for the girth.
    u=o.data.uv_layers[0].data[q.loop_indices[0]].uv;v=o.data.vertices[q.vertices[0]].co
    return 0 if u[0]<.5 and u[1]>=.5 and not -.45<-v.y<.3 else 1
def horse():
    o,body,cloth,saddle,loose,armour=horse_parts();S,T=joints(HORSE)
    picture(image(o,'Base Color')[0],'horse',1024);picture(image(o,'Normal')[0],'horse_n',1024);atlas_pictures(o);atlas([cloth,saddle,loose,armour])
    rig=armature(S);Hm=heat(body,rig,.014);M=stance(S,T);t=tree(body)
    parts=[]
    V=[];F=[];C=[];W=[];r=S['tail'];crest=[(0,z) for z in np.linspace(*[place(A(0,0,u)[None],HORSE)[0][2] for u in(.12,1.06)],8)]
    n=NAMES.index
    for name,make in(('Mane',lambda:mane(t,crest,None,V,F,C,W)),('Hair',lambda:brush(r,V,F,C,W))):
        V=[];F=[];C=[];W=[];make();P=np.array(V);X=near(P,Hm);X[:,[n(k) for k in NAMES if k[:4] in('fore','knee','fetl')]]=0;X/=np.maximum(X.sum(1,keepdims=True),1e-6)
        for i,w in enumerate(W):
            if w=='head':X[i]=0;X[i,n('head')]=1
            elif w!='near':
                d=(S['tail'][1]-S['tail2'][1]);e=S['tail'][1]-S['tail3'][1];a=st(d*.5,d*1.3,w);b=st(e*.7,e*1.3,w);X[i]=0;X[i,n('tail')]=1-a;X[i,n('tail2')]=a*(1-b);X[i,n('tail3')]=a*b
        parts.append((bare(name,V,F,C,.6),X))
    for p,w in((body,near(game(points(body)),Hm)),(armour,near(game(points(armour)),Hm))):parts.append((p,w))
    paint(body,HORSE,S);parts.append((cloth,near(game(points(cloth)),Hm)))
    # Bridle and straps stay on when it pulls the cart; the saddle comes off.
    V=[];F=[]
    for s in(-1,1):cheek(t,(s,1.33,-.66),(s,1.24,.8),.012,.022,V,F,26)
    m=np.zeros(len(saddle.data.vertices),int)
    for q in saddle.data.polygons:m[list(q.vertices)]=faces_of(saddle,q)
    straps=take(saddle,m==0,'Straps');saddle=take(saddle,m==1,'Saddle');pull=leather(V,F,'Harness')
    for p in(saddle,loose,straps,pull):
        P=game(points(p));w=near(P,Hm);k=(P[:,2]>-.42)|(P[:,1]<1.25);w[k]=trunk(P[k],S);parts.append((p,w))
    bpy.data.objects.remove(rig);rig=armature(T)
    for p,w in parts:put(p,back(moved(game(points(p)),w,M)));bind(p,w,rig)
    tell(T,tree(body),(.095,1.73,-1.435));export('horse',rig,[p for p,_ in parts])
# What steed.gd needs to seat a rider, measured on the finished animal.
def tell(T,t,ring,sit=.03,width=0.):
    z=sit;top=lambda x,z:t.ray_cast(Vector((x,3.4,z)),Vector((0,-1,0)))[0][1]
    def out(y,z):
        h=t.ray_cast(Vector((2,y,z)),Vector((-1,0,0)));return h[0][0] if h[0] else 0
    h=top(0,z);low=t.ray_cast(Vector((0,-1,z-.05)),Vector((0,1,0)))[0][1];w=max(out(y,z-.05) for y in np.arange(low,h,.03))
    print('"seat":Vector3(0,%.2f,%.2f),"girth":Vector3(%.2f,%.2f,%.2f),"leather":Vector3(%.2f,%.2f,%.2f)'%(h+.2,z,(h+low)/2,w+.02,(h-low)/2,out(h-.12,z-.08)+.03,h-.08,z-.08))
    a=A(*ring);b=A(.085,h+.37,z-.42);r=[]
    for u in(.4,.68):
        q=a*(1-u)+b*u;q[1]-=.08*np.sin(np.pi*u);r.append('Vector3(%.2f,%.2f,%.2f)'%(max(q[0],out(q[1],q[2])+.03),q[1],q[2]))
    print('"hands":Vector3(%.3f,%.2f,%.2f),"bit":Vector3(%.3f,%.3f,%.3f),"rein":[%s]'%(*b,*a,','.join(r)))
    f=lambda k:'Vector2(%.3f,%.3f)'%(T[k][1],T[k][2])
    print('"hips":%s,"fore":[%s],"thigh":[%s]'%(f('hips'),','.join(f(k+'_r') for k in LEGS[:3]),','.join(f(k+'_r') for k in LEGS[3:])))

# ---------------------------------------------------------- the others
# A strap round the head or the trunk, laid on the hide.
def loop(t,c,ax,up,gap,w,V,F,n=30,far=.5):
    ax=A(*ax);ax/=np.linalg.norm(ax);u=A(*up);u-=ax*(u@ax);u/=np.linalg.norm(u);v=np.cross(ax,u);P=[];N=[]
    for i in range(n):
        a=2*np.pi*i/n;d=u*np.cos(a)+v*np.sin(a);h=t.ray_cast(Vector(A(*c)+d*far),Vector(-d))
        P.append(np.array(h[0])+d*gap if h[0] and (np.array(h[0])-A(*c))@d>0 else A(*c)+d*.05);N.append(d)
    band(np.array(P),np.array(N),ax,w,V,F,True)
def band(P,N,ax,w,V,F,round_):
    # Flat leather with four edges.
    n=len(P);b=len(V)
    for i in range(n):
        s=ax if round_ else np.cross(P[min(i+1,n-1)]-P[max(i-1,0)],N[i]);s=s/np.linalg.norm(s)
        V+=[P[i]-s*w,P[i]-s*w+N[i]*.006,P[i]+s*w+N[i]*.006,P[i]+s*w]
    for i in range(n if round_ else n-1):
        j=(i+1)%n
        for k in range(3):F.append((b+4*i+k,b+4*i+k+1,b+4*j+k+1,b+4*j+k))
def cheek(t,a,b,gap,w,V,F,n=8):
    P=[];N=[]
    for u in np.linspace(0,1,n):
        q=A(*a)*(1-u)+A(*b)*u;h=t.ray_cast(Vector((np.sign(q[0]),q[1],q[2])),Vector((-np.sign(q[0]),0,0)));x=h[0][0] if h[0] else q[0]
        P.append(A(x+np.sign(q[0])*gap,q[1],q[2]));N.append(A(np.sign(q[0]),0,0))
    band(np.array(P),np.array(N),None,w,V,F,False)
def leather(V,F,name='Bridle'):
    me=bpy.data.meshes.new(name);me.from_pydata([tuple(v) for v in back(np.array(V))],[],F);o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    only(o);bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.mesh.normals_make_consistent(inside=False);bpy.ops.object.mode_set(mode='OBJECT')
    # A plain stretch of leather in the picture of the tack.
    u=me.uv_layers.new(name='UVMap');P=game(points(o));L=np.empty(len(me.loops),int);me.loops.foreach_get('vertex_index',L);Q=P[L]
    u.data.foreach_set('uv',np.c_[.56+.3*(Q[:,2]%.4),.53+.1*(Q[:,1]%.4)].ravel());me.polygons.foreach_set('use_smooth',[True]*len(me.polygons));return o
# Every point goes with the bone it lies nearest to; for what has no hide.
def closest(P,S):
    D=np.full((len(P),len(NAMES)),9.)
    for k,n in enumerate(NAMES):
        kid=[c for c in NAMES if UP[c]==n];a=S[n];b=S['ends'][n] if n in S['ends'] else S['spine'] if n=='hips' else S['neck'] if n=='chest' else S[kid[0]] if kid else a+(a-S[UP[n]])*.6
        d=b-a;t=np.clip((P-a)@d/(d@d),0,1);D[:,k]=np.linalg.norm(P-a-t[:,None]*d,axis=1)
        if n[:-2] in LEGS:D[:,k]+=9*(P[:,0]*(1 if n[-1]=='r' else -1)<-.02)
        if n[:-2] in LEGS[:2]:D[:,k]+=9*(D[:,k]>.085)
        if n[:4]=='fore':D[:,k]+=9*((P[:,1]>a[1]+.03)|(np.abs(P[:,0])<.1))
    m=D.min(1,keepdims=True);W=np.exp(-(D-m)/.005);return W/W.sum(1,keepdims=True)
def hull(o,lo,hi,low=.95):
    V=game(points(o));bm=bmesh.new()
    for v in V[(V[:,2]>lo)&(V[:,2]<hi)&(V[:,1]>low)]:bm.verts.new(v)
    bmesh.ops.convex_hull(bm,input=bm.verts);t=BVHTree.FromBMesh(bm);bm.free();return t
def beast(name,c,bridle,extra=None,normal=True):
    o,hb,cloth,saddle,loose,_=horse_parts();atlas([cloth,saddle,loose]);src=tree(hb)
    if 'tack' in c:pass
    V=game(points(saddle));lab=pieces(saddle);keep=np.zeros(len(V),bool)
    for i in np.unique(lab):
        k=lab==i;keep[k]=V[k][:,2].min()>-.45 and V[k][:,2].max()<.45
    saddle=take(saddle,keep,'Saddle');V=game(points(loose));lab=pieces(loose);keep=np.zeros(len(V),bool)
    for i in np.unique(lab):k=lab==i;keep[k]=V[k][:,2].min()>-.4
    loose=take(loose,keep,'Loose')
    for p in(o,hb):bpy.data.objects.remove(p)
    m=bring(c['file'],c['turn'],c['tall'])
    if 'fix' in c:c['fix'](m)
    measured(m,c)
    if 'tris' in c:lighter(m,c['tris'])
    S,T=joints(c);tone=image(m,'Base Color') if m.data.materials[0].node_tree and normal is not None else None
    if tone:
        picture(tone[0],name,1024);n=image(m,'Normal')[0]
        if n:picture(n,name+'_n',1024)
    parts=[];main=m
    if c.get('split'):main,parts=c['split'](m)
    if not main.data.uv_layers:
        # No picture: coordinates for the grain only.
        u=main.data.uv_layers.new(name='UVMap');P=game(points(main));L=np.empty(len(main.data.loops),int);main.data.loops.foreach_get('vertex_index',L);u.data.foreach_set('uv',np.c_[P[L,2]*.4+P[L,0]*.3,P[L,1]*.16].ravel())
    main.name=main.data.name='Horse';paint(main,c,S)
    tied=untied(main,c) if 'brush' in c else None
    t=hull(main,*c['ribs']) if 'ribs' in c else combed(main,*c['fleece']) if 'fleece' in c else tree(main)
    for p in(cloth,saddle,loose):put(p,back(refit(game(points(p)),src,t,.03,.03,(1.3,c['axis']))))
    rig=armature(S)
    if 'ribs' in c:W=lambda P:closest(P,S)
    else:
        Hm=heat(main,rig,c.get('voxel',.014));W=lambda P:near(P,Hm)
    M=stance(S,T);own=W(game(points(main)))
    if tied is not None:own=hanging((own,game(points(main))[:,1]),tied,S)
    all=[(main,own)]+[(p,W(game(points(p))) if w is None else w(p)) for p,w in parts]
    rig2=rig;V=[];F=[];face=tree(main);bridle(face,V,F,main)
    if V:p=leather(V,F);all.append((p,rigid(p,'neck' if name=='cat' else 'head')))
    all+=[(p,trunk(game(points(p)),S) if p is not cloth or 'ribs' in c else W(game(points(p)))) for p in(cloth,saddle,loose)]
    if extra:all+=extra(S,face)
    if 'eye' in c:p=eyeballs(main,*c['eye']);all.append((p,rigid(p,'head')))
    bpy.data.objects.remove(rig);rig=armature(T)
    for p,w in all:put(p,back(moved(game(points(p)),w,M)));bind(p,w,rig)
    # The bridle belongs to the saddle.
    tack=[p for p,_ in all if p.name.split('.')[0] in('Saddle','Bridle')];rest=[p for p,_ in all if p not in tack]
    tack=[join(tack,'Saddle')]
    tell(T,tree(main) if 'ribs' not in c else hull(main,*c['ribs']),c['bit']);export(name,rig,rest+tack)
# A tail that lies against the legs must not walk with them: whoever is nearer,
# along the skin, to the tail than to the body belongs to the tail, and the
# skin that would join the two below a height is cut.
def untied(o,c):
    import heapq
    V=game(points(o));u=-(V[:,2]-.02)/c['scale']-c['mid'];y=V[:,1]/c['scale'];tail,body,cut=c['brush']
    n=len(V);e=np.empty(len(o.data.edges)*2,int);o.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2);L=np.linalg.norm(V[e[:,0]]-V[e[:,1]],axis=1);K=[[] for _ in range(n)]
    for (i,j),d in zip(e.tolist(),L.tolist()):K[i].append((j,d));K[j].append((i,d))
    D=np.full(n,9.);who=np.zeros(n);q=[]
    for w,m in((1,tail(u,y)),(0,body(u,y))):
        for i in np.nonzero(m)[0].tolist():D[i]=0;who[i]=w;q.append((0.,i))
    heapq.heapify(q)
    while q:
        d,i=heapq.heappop(q)
        if d>D[i]:continue
        for j,l in K[i]:
            if d+l<D[j]:D[j]=d+l;who[j]=who[i];heapq.heappush(q,(d+l,j))
    bm=bmesh.new();bm.from_mesh(o.data);bm.verts.ensure_lookup_table()
    F=[f for f in bm.faces if len({who[v.index] for v in f.verts})>1 and max(y[v.index] for v in f.verts)<cut];print('untied',int(who.sum()),len(F));bmesh.ops.delete(bm,geom=F,context='FACES_ONLY');bm.to_mesh(o.data);bm.free()
    m=smooth(o,np.c_[who,1-who],10)[:,0];return np.where(y<cut,who,m)
def hanging(W,m,S):
    m=m[:,None];y=W[1];W=W[0];n=NAMES.index;a,b,d=(S[k][1] for k in('tail','tail2','tail3'));q=1-st(b-.1,b+.1,y);r=1-st(d-.1,d+.1,y)
    B=np.zeros_like(W);B[:,n('tail')]=1-q;B[:,n('tail2')]=q*(1-r);B[:,n('tail3')]=q*r
    W=W.copy();legs=[n(k) for k in NAMES if k[:4]=='tail'];W[:,legs]*=m;W/=np.maximum(W.sum(1,keepdims=True),1e-6);return W*(1-m)+B*m
# Long hair is no ground for a blanket: a smoother and slightly larger body.
def combed(o,many,gap):
    c=o.copy();c.data=o.data.copy();bpy.context.scene.collection.objects.link(c);V=game(points(c));e=np.empty(len(c.data.edges)*2,int);c.data.edges.foreach_get('vertices',e);e=e.reshape(-1,2);k=np.bincount(e.ravel(),minlength=len(V))[:,None]+1e-9
    for _ in range(many):
        s=np.zeros_like(V);np.add.at(s,e[:,0],V[e[:,1]]);np.add.at(s,e[:,1],V[e[:,0]]);V=.5*V+.5*s/k
    put(c,back(V));N=np.empty(len(V)*3);c.data.vertices.foreach_get('normal',N);put(c,back(V+game(N.reshape(-1,3))*gap));t=tree(c);bpy.data.objects.remove(c);return t
def rigid(p,n):
    W=np.zeros((len(p.data.vertices),len(NAMES)));W[:,NAMES.index(n)]=1;return W
# Red where hooves and muzzle are, green where horns are.
def eyeballs(o,y,z,r):
    t=tree(o);V=[];F=[]
    for s in(-1,1):
        h=t.ray_cast(Vector((s,y,z)),Vector((-s,0,0)))[0];bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=2,radius=r);bm.verts.ensure_lookup_table();k=len(V)
        V+=[A(*v.co)+A(h[0]-s*r*.4,y,z) for v in bm.verts];F+=[tuple(k+v.index for v in f.verts) for f in bm.faces];bm.free()
    return bare('Eyes',V,F,np.tile(H('160c08'),(len(V),1)),.08)
def paint(o,c,S):
    P=game(points(o));C=np.zeros((len(P),4));C[:,3]=1;h=S['hock_r'][1]
    C[:,0]=1-st(h*c.get('sock',(.7,1.1))[0],h*c.get('sock',(.7,1.1))[1],P[:,1])
    if 'nose' in c:n=place(A(*c['nose'])[None],c)[0];C[:,0]=np.maximum(C[:,0],1-st(.05,.2,np.linalg.norm(P-n,axis=1)))
    if 'horn' in c:C[:,1]=c['horn'](P)
    # Blue: how much sky a point sees.
    N=np.empty(len(P)*3);o.data.vertices.foreach_get('normal',N);N=game(N.reshape(-1,3));t=tree(o);R=rng.normal(size=(20,3));R/=np.linalg.norm(R,axis=1)[:,None]
    for i in range(len(P)):
        q=Vector(P[i]+N[i]*.006);d=R*np.where(R@N[i]<0,-1,1)[:,None]+(0,.25,0);C[i,2]=np.mean([t.ray_cast(q,Vector(k),.6)[0] is None for k in d])
    C[:,2:3]=smooth(o,np.c_[C[:,2:3],1-C[:,2:3]],2)[:,:1]
    # The colours of the author, if any, would be exported in place of these.
    for n in [q.name for q in o.data.color_attributes]:o.data.color_attributes.remove(o.data.color_attributes[n])
    a=o.data.color_attributes.new('Color','FLOAT_COLOR','POINT');a.data.foreach_set('color',C.ravel());o.data.color_attributes.active_color=a;o.data.color_attributes.render_color_index=0

STAG=dict(file='cervo-2',turn=180,tall=2.75,scale=1.,mid=.36,axis=1.27,bit=(.075,1.6,-1.46),
 S=dict(hips=(0,1.38,-.78),spine=(0,1.4,-.4),chest=(0,1.36,.05),neck=(0,1.42,.36),neck2=(0,1.6,.62),head=(0,1.8,.8),tail=(0,1.5,-1.1),tail2=(0,1.4,-1.17),tail3=(0,1.32,-1.18),
  fore=(.17,1.06,.15),knee=(.172,.56,.205),fetlock=(.185,.15,.235),thigh=(.17,1.12,-.86),hock=(.19,.68,-1.08),heel=(.21,.15,-1.11)),
 T=dict(heel=(.2,.15,-1.03)),ends=dict(head=(0,1.62,1.15)),nose=(0,1.62,1.18),eye=(1.8,-1.25,.026),horn=lambda P:st(1.93,1.97,P[:,1])*(np.abs(P[:,0])>.03)*(P[:,2]<-1.13))
def stag():
    def bridle(t,V,F,m):
        loop(t,(0,1.66,-1.42),(0,-.25,-1),(0,1,0),.006,.013,V,F,30,.2);loop(t,(0,1.74,-1.2),(0,.55,-1),(0,1,0),.006,.013,V,F,30,.17)
        for s in(-1,1):cheek(t,(s*.1,1.66,-1.4),(s*.1,1.78,-1.18),.008,.011,V,F)
    beast('stag',STAG,bridle)
def split_cat(m):
    mi=slot(m);v=np.zeros(len(m.data.vertices),int)
    for p in m.data.polygons:v[list(p.vertices)]=p.material_index
    body=take(m,v==0,'Horse');eyes=take(m,v==2,'Eyes');jaw=take(m,(v==1)|(v==3),'Teeth')
    for o in(eyes,jaw):
        for n in [q.name for q in o.data.color_attributes]:o.data.color_attributes.remove(o.data.color_attributes[n])
    lab=pieces(eyes);P=game(points(eyes));C=np.zeros((len(P),4));C[:,3]=1
    for i in np.unique(lab):
        k=lab==i;c=(P[k].min(0)+P[k].max(0))/2;d=P[k]-c;r=np.abs(d).max();C[k,:3]=((d[:,2]>-.2*r)|(np.linalg.norm(d[:,:2],axis=1)>.3*r))[:,None]*1.
    a=eyes.data.color_attributes.new('Color','FLOAT_COLOR','POINT');a.data.foreach_set('color',C.ravel())
    vm=v[(v==1)|(v==3)];a=jaw.data.color_attributes.new('Color','FLOAT_COLOR','POINT');a.data.foreach_set('color',np.where((vm==1)[:,None],A(.35,.09,.08,.4),A(.7,.62,.45,.4)).ravel())
    return body,[(eyes,lambda p:rigid(p,'head')),(jaw,lambda p:rigid(p,'head'))]
CAT=dict(file='felino-1',turn=210,tall=1.6,fix=lambda m:put(m,points(m)-A(np.median(points(m)[:,0]),0,0)),scale=.93,mid=.02,axis=1.12,split=split_cat,sock=(0,.1),bit=(.16,.92,-1.22),
 S=dict(hips=(0,1.25,-.62),spine=(0,1.28,-.2),chest=(0,1.22,.3),neck=(0,1.24,.75),neck2=(0,1.23,.93),head=(0,1.2,1.1),tail=(0,1.1,-1.14),tail2=(0,.7,-1.24),tail3=(0,.49,-1.4),
  fore_r=(.2,1.08,.68),knee_r=(.22,.5,.68),fetlock_r=(.24,.14,.73),thigh_r=(.2,1.05,-.68),hock_r=(.23,.42,-.97),heel_r=(.25,.14,-.87),
  fore_l=(-.18,1.08,.62),knee_l=(-.2,.5,.52),fetlock_l=(-.22,.14,.57),thigh_l=(-.2,1.05,-.62),hock_l=(-.23,.42,-.87),heel_l=(-.25,.14,-.74)),
 T=dict(fore=(.19,1.08,.65),knee=(.21,.5,.6),fetlock=(.22,.14,.65),thigh=(.2,1.05,-.65),hock=(.23,.42,-.92),heel=(.24,.14,-.8)),ends=dict(head=(0,1.,1.45),tail3=(0,.68,-1.65)))
def cat():
    def bridle(t,V,F,m):
        loop(hull(m,-.86,-.7,.82),(0,1.13,-.78),(0,.05,-1),(0,1,0),.012,.026,V,F)
    beast('cat',CAT,bridle)
BONES=dict(file='scheletro-1',turn=180,tall=2.35,scale=.92,mid=.17,axis=1.35,ribs=(-.5,.6),tris=34000,sock=(0,.01),bit=(.06,1.86,-1.5),
 S=dict(hips=(0,1.6,-.8),spine=(0,1.66,-.35),chest=(0,1.64,.1),neck=(0,1.6,.52),neck2=(0,1.88,.72),head=(0,2.22,.95),tail=(0,1.74,-.95),tail2=(0,1.68,-1.22),tail3=(0,1.45,-1.4),
  fore_r=(.16,1.1,.33),knee_r=(.16,.6,.22),fetlock_r=(.155,.17,.16),thigh_r=(.17,1.5,-1.),hock_r=(.15,.64,-1.03),heel_r=(.15,.17,-.97),
  fore_l=(-.16,1.1,.4),knee_l=(-.16,.6,.365),fetlock_l=(-.155,.17,.32),thigh_l=(-.17,1.5,-1.),hock_l=(-.15,.64,-1.3),heel_l=(-.15,.17,-1.34)),
 T=dict(fore=(.16,1.1,.36),knee=(.16,.6,.29),fetlock=(.155,.17,.26),thigh=(.17,1.5,-1.),hock=(.15,.64,-1.16),heel=(.15,.17,-1.1)),ends=dict(head=(0,1.85,1.4),tail3=(0,1.15,-1.45)))
# The ram was generated for this game; it looks a little to one side.
def around(a):a=np.radians(a);return A([np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)])
RAM=dict(file='ariete-b',turn=180,tall=2.35,scale=.92,mid=.18,axis=1.1,bit=(.1,1.5,-1.13),tris=26000,sock=(0,.12),
 S=dict(hips=(0,1.32,-.75),spine=(0,1.35,-.35),chest=(0,1.28,.12),neck=(0,1.46,.42),neck2=(0,1.74,.58),head=(0,1.95,.66),tail=(0,1.46,-1.03),tail2=(0,1.36,-1.1),tail3=(0,1.28,-1.12),
  fore=(.19,1.,.33),knee=(.19,.5,.35),fetlock=(.195,.15,.32),thigh=(.18,1.1,-.72),
  hock_r=(.18,.62,-1.08),heel_r=(.19,.16,-1.03),hock_l=(-.18,.62,-.98),heel_l=(-.2,.16,-.82)),
 T=dict(hock=(.18,.62,-1.),heel=(.19,.16,-.88)),ends=dict(head=(0,1.75,1.08)),turned=dict(neck2=around(-6),head=around(-17)),
 horn=lambda P:np.maximum(st(.27,.3,np.abs(P[:,0]))*st(1.5,1.56,P[:,1]),st(1.96,2.02,P[:,1])))
def ram():
    def bridle(t,V,F,m):
        loop(t,(-.12,1.58,-1.07),(-.3,-.25,-1),(0,1,0),.008,.018,V,F,30,.25)
    beast('ram',RAM,bridle)
# So were the animals of the later peoples.
WOLF=dict(file='lupo',turn=180,tall=2.2,scale=.93,mid=.2,axis=1.12,sock=(0,.1),bit=(.07,1.47,-1.2),
 S=dict(hips=(0,1.42,-.68),spine=(0,1.45,-.3),chest=(0,1.35,.1),neck=(0,1.5,.4),neck2=(-.05,1.7,.62),head=(-.1,1.82,.85),tail=(-.02,1.36,-1.04),tail2=(-.05,1.,-1.14),tail3=(-.08,.72,-1.17),
  fore_l=(-.2,1.1,.26),knee_l=(-.205,.52,.305),fetlock_l=(-.2,.13,.35),thigh_l=(-.17,1.1,-.72),hock_l=(-.21,.46,-.95),heel_l=(-.23,.13,-.92),
  fore_r=(.18,1.1,.26),knee_r=(.17,.52,.285),fetlock_r=(.18,.13,.31),thigh_r=(.16,1.1,-.72),hock_r=(.13,.46,-1.),heel_r=(.17,.13,-.95)),
 T=dict(neck2=(0,1.7,.62),head=(0,1.82,.85),fore=(.19,1.1,.26),knee=(.19,.52,.295),fetlock=(.19,.13,.33),thigh=(.17,1.1,-.72),hock=(.18,.46,-.97),heel=(.2,.13,-.93)),
 ends=dict(head=(-.22,1.62,1.2),tail3=(-.1,.45,-1.2)),turned=dict(neck2=around(-8),head=around(-20)),
 fleece=(25,.03),brush=(lambda u,y:(u<-1.12)&(y<1.1)&(y>.55),lambda u,y:(u>-.9)|(y<.4)|(y>1.4),1.05))
def wolf():
    def bridle(t,V,F,m):
        loop(t,(-.2,1.5,-1.16),(-.3,-.25,-1),(0,1,0),.006,.014,V,F,30,.2)
    beast('wolf',WOLF,bridle)
PONY=dict(file='pony',turn=180,tall=1.95,scale=.95,mid=.1,axis=1.05,sock=(0,.1),bit=(.09,1.25,-1.12),
 S=dict(hips=(0,1.25,-.62),spine=(0,1.25,-.25),chest=(0,1.2,.15),neck=(0,1.25,.42),neck2=(0,1.5,.7),head=(0,1.68,.95),tail=(0,1.32,-1.),tail2=(0,.95,-1.08),tail3=(0,.6,-1.08),
  fore=(.16,.9,.4),knee=(.15,.5,.435),fetlock=(.16,.17,.41),thigh=(.17,1.,-.65),hock=(.14,.5,-.78),heel=(.15,.17,-.74)),
 ends=dict(head=(0,1.25,1.15),tail3=(0,.1,-1.08)),
 fleece=(0,.02),brush=(lambda u,y:(u<-.98)&(y<1.1)|(u<-.9)&(y<.45)&(y>.2),lambda u,y:u>-.78,1.))
def pony():
    def bridle(t,V,F,m):
        loop(t,(0,1.27,-1.08),(0,-.6,-.8),(0,.8,-.6),.006,.013,V,F,30,.25)
    beast('pony',PONY,bridle)
def blunt(m):
    # Two thorns beside the tail, left there by the generator.
    V=game(points(m));k=(np.abs(V[:,0])>.13)&(V[:,2]>1.);V[k,2]=1.;o=faces_uv(m);L=np.empty(len(m.data.loops),int);m.data.loops.foreach_get('vertex_index',L);f=k[L]
    good=np.nonzero(~k&(np.abs(V[:,0])>.13)&(V[:,2]>.93)&(np.abs(V[:,1]-1.22)<.1))[0][0];o[f]=o[np.nonzero(L==good)[0][0]];set_uv(m,o);put(m,back(V))
BOAR=dict(file='cinghiale',turn=180,tall=1.85,scale=1.,mid=.4,axis=1.,sock=(0,.12),bit=(.1,1.24,-1.32),fleece=(6,.025),eye=(1.46,-1.145,.03),fix=lambda m:blunt(m),
 S=dict(hips=(0,1.2,-.72),spine=(0,1.2,-.4),chest=(0,1.2,.05),neck=(0,1.3,.38),neck2=(0,1.35,.54),head=(0,1.38,.68),tail=(0,1.24,-1.),tail2=(0,1.23,-1.06),tail3=(0,1.22,-1.1),
  fore=(.2,.78,.25),knee=(.19,.42,.25),fetlock=(.2,.13,.27),thigh=(.19,.85,-.75),hock=(.18,.42,-.97),heel=(.2,.13,-.92)),
 ends=dict(head=(0,1.15,1.08)),horn=lambda P:st(.16,.18,np.abs(P[:,0]))*(P[:,2]<-1.25)*(P[:,1]>1.1))
def boar():
    def bridle(t,V,F,m):
        loop(t,(0,1.2,-1.24),(0,-.3,-1),(0,1,0),.006,.016,V,F,30,.17)
    beast('boar',BOAR,bridle)
BEAR=dict(file='orso',turn=180,tall=1.75,scale=1.,mid=.3,axis=1.05,sock=(0,.1),bit=(.12,1.3,-1.3),fleece=(4,.035),
 S=dict(hips=(0,1.25,-.75),spine=(0,1.25,-.35),chest=(0,1.2,.08),neck=(0,1.25,.4),neck2=(0,1.3,.58),head=(0,1.36,.76),tail=(0,1.2,-1.24),tail2=(0,1.15,-1.27),tail3=(0,1.1,-1.29),
  fore=(.27,.9,.18),knee=(.3,.46,.15),fetlock=(.3,.13,.13),thigh=(.27,.85,-.88),hock=(.31,.42,-1.05),heel=(.33,.13,-1.1)),
 ends=dict(head=(0,1.25,1.25)))
def bear():
    def bridle(t,V,F,m):
        loop(t,(0,1.28,-1.34),(0,-.15,-1),(0,1,0),.006,.016,V,F,30,.2)
    beast('bear',BEAR,bridle)
MOOSE=dict(file='alce',turn=180,tall=2.4,scale=.95,mid=.38,axis=1.2,sock=(0,.1),bit=(.1,1.45,-1.35),fleece=(4,.02),
 S=dict(hips=(0,1.4,-.72),spine=(0,1.4,-.35),chest=(0,1.38,.08),neck=(0,1.5,.42),neck2=(0,1.6,.62),head=(0,1.7,.8),tail=(0,1.5,-1.1),tail2=(0,1.48,-1.17),tail3=(0,1.42,-1.21),
  fore=(.18,1.,.29),knee=(.17,.56,.31),fetlock=(.17,.16,.28),thigh=(.17,1.05,-.78),hock=(.165,.62,-1.06),heel=(.22,.16,-1.02)),
 ends=dict(head=(0,1.45,1.2)),horn=lambda P:np.maximum(st(1.83,1.87,P[:,1])*(np.abs(P[:,0])>.13),(np.abs(P[:,0])>.33))*(P[:,2]<-.7)*(P[:,1]>1.65))
def moose():
    def bridle(t,V,F,m):
        loop(t,(0,1.42,-1.36),(0,-.4,-1),(0,1,0),.006,.014,V,F,30,.25);loop(t,(0,1.55,-1.17),(0,.35,-1),(0,1,0),.006,.014,V,F,30,.22)
        for s in(-1,1):cheek(t,(s*.1,1.45,-1.36),(s*.1,1.56,-1.17),.008,.011,V,F)
    beast('moose',MOOSE,bridle)
BISON=dict(file='bisonte',turn=180,tall=1.95,scale=.95,mid=.52,axis=1.1,sock=(0,.1),bit=(.12,1.05,-1.6),fleece=(2,.02),
 S=dict(hips=(0,1.25,-.85),spine=(0,1.25,-.45),chest=(0,1.25,.05),neck=(0,1.3,.5),neck2=(0,1.35,.68),head=(0,1.45,.85),tail=(0,1.42,-1.24),tail2=(0,1.32,-1.31),tail3=(0,1.22,-1.33),
  fore=(.2,.85,.33),knee=(.2,.45,.33),fetlock=(.2,.14,.32),thigh=(.2,.95,-.92),hock=(.2,.52,-1.16),heel=(.23,.14,-1.12)),
 T=dict(heel=(.22,.14,-1.07)),ends=dict(head=(0,1.05,1.2)),horn=lambda P:st(.31,.34,np.abs(P[:,0]))*(P[:,2]<-1.27)*(P[:,1]>1.15))
def bison():
    def bridle(t,V,F,m):
        loop(t,(0,1.08,-1.58),(0,-.5,-1),(0,1,-.4),.006,.016,V,F,30,.25)
    beast('bison',BISON,bridle)
RHINO=dict(file='rinoceronte',turn=180,tall=1.85,scale=.95,mid=.42,axis=1.1,sock=(0,.1),bit=(.16,1.,-1.42),fleece=(4,.05),
 S=dict(hips=(0,1.2,-.85),spine=(0,1.2,-.42),chest=(0,1.2,.05),neck=(0,1.25,.42),neck2=(0,1.25,.6),head=(0,1.28,.78),tail=(0,1.35,-1.36),tail2=(0,1.2,-1.4),tail3=(0,1.05,-1.4),
  fore=(.24,.8,.2),knee=(.24,.44,.16),fetlock=(.23,.14,.17),thigh=(.25,.9,-1.),hock=(.235,.42,-1.2),heel=(.24,.14,-1.14)),
 T=dict(heel=(.24,.14,-1.11)),ends=dict(head=(0,.95,1.25)),horn=lambda P:np.maximum((P[:,2]<-1.52)*st(1.02,1.08,P[:,1]),(P[:,2]<-1.35)*st(1.2,1.25,P[:,1])))
def rhino():
    def bridle(t,V,F,m):
        loop(t,(0,1.,-1.4),(0,-.35,-1),(0,1,0),.006,.018,V,F,30,.3)
    beast('rhino',RHINO,bridle)
GLOW=[A(.07,2.02,-1.2)]
def flames(F,n):
    # Three points for each step of a ribbon; a new ribbon starts where no
    # face joins it to the one before.
    row=np.zeros(n//3,int);link=np.zeros(n//3,bool)
    for f in F:link[max(f)//3]=True
    for i in range(1,len(row)):row[i]=row[i-1]+1 if link[i] else 0
    long=row.copy()
    for i in range(len(row)-2,-1,-1):long[i]=long[i+1] if link[i+1] else row[i]
    r=np.repeat(row/np.maximum(long,1),3);return np.c_[r,np.ones(n),np.ones(n)]
def bones():
    def bridle(t,V,F,m):pass
    def fire(S,t):
        V=[];F=[];C=[];one=A(1,1,1)
        for i in range(70):
            u=rng.random()*2;a,b=(S['neck'],S['neck2']) if u<1 else (S['neck2'],S['head']);p=a+(b-a)*(u%1)+A(rng.uniform(-.02,.02),.05,.05);L=rng.uniform(.2,.36);d=rng.uniform(-1,1)
            ribbon(V,F,C,[p+A(d*.1*v*v+.02*np.sin(v*6+i),L*.75*v,L*(.95*v+.3*v*v)) for v in np.linspace(0,1,6)],.026,(1,0,0),one)
        for i in range(44):
            p=S['tail2']+A(rng.uniform(-.03,.03),rng.uniform(-.03,.03),0);L=rng.uniform(.55,.9);d=rng.uniform(-1,1)
            ribbon(V,F,C,[p+A(d*.14*v+.025*np.sin(v*7+i),.06*np.sin(v*3)-L*.85*v**1.5,L*.4*np.sin(min(1,v*1.3)*1.5)) for v in np.linspace(0,1,8)],.03,(1,0,0),one)
        C=flames(F,len(V));out=[(bare('Flame',V,F,C,1.),closest(np.array(V),S))]
        GV=[];GF=[];who=[]
        for c,r,w in((GLOW[0],.03,'head'),(GLOW[0]*A(-1,1,1),.03,'head'),(A(0,1.25,-.2),.15,'chest')):
            bm=bmesh.new();bmesh.ops.create_icosphere(bm,subdivisions=3 if r>.1 else 2,radius=r);bm.verts.ensure_lookup_table();k=len(GV)
            GV+=[A(*v.co)*(1,1,1.7 if r>.1 else 1)+c for v in bm.verts];GF+=[tuple(k+v.index for v in f.verts) for f in bm.faces];who+=[w]*len(bm.verts);bm.free()
        g=bare('Glow',GV,GF,np.ones((len(GV),3)),1.);W=np.zeros((len(GV),len(NAMES)))
        for i,w in enumerate(who):W[i,NAMES.index(w)]=1
        return out+[(g,W)]
    beast('bones',BONES,bridle,fire,None)
if __name__=='__main__':
    os.makedirs(PICT,exist_ok=True)
    for n in sys.argv[2:]:
        bpy.ops.wm.read_factory_settings(use_empty=True);print(n);globals()[n]()
