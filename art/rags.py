# What a people wears before it finds anything, cut on its own bare body:
# python rags.py <body.npz of body.py> <output folder> [skin|iron ...]
# skin: the body itself (TopSkin, ArmSkin, HandSkin, LegSkin, FootSkin), with
# the muscles engraved in its picture. The others: the poor clothes of a people
# (OUTFITS). Same form as garb.py: rest pose, bones of the hero, zone in red.
import bpy,bmesh,sys,os,math,time
import numpy as np
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
from scipy.spatial import cKDTree
from scipy.sparse import csr_matrix,diags
from scipy.ndimage import distance_transform_edt,gaussian_filter
from PIL import Image
BODY,OUT=sys.argv[1:3];WHAT=sys.argv[3:] or ['skin','iron'];SIDE=int(os.environ.get('SIDE','1024'))
HERE=os.path.dirname(os.path.abspath(__file__));SKIN,OWN=5,7
_h=open(os.path.join(HERE,'heads.py')).read();exec(_h[_h.index('def smooth('):_h.index('# Places are always')]);exec(_h[_h.index('RNG=np.random'):_h.index('# ------------------------------------------------------------------ meshes')]);exec(_h[_h.index('def shadow('):_h.index('def corners(')])
_a=_h.index('def spread(');exec(_h[_a:_h.index('def engrave(')])
d=np.load(BODY);BP,BF,BW,BONES,JOINTS=d['p'],d['f'],d['w'],[str(b) for b in d['bones']],d['joints'];J=dict(zip(BONES,JOINTS))
TREE=cKDTree(BP)
def vertex_normals(p,f):
    n=np.zeros_like(p);t=np.vstack([f[:,[0,1,2]],f[:,[0,2,3]]]) if f.shape[1]==4 else f;g=np.cross(p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]])
    for k in range(3):np.add.at(n,t[:,k],g)
    return unit(n)
def rings(p,f):
    e=np.vstack([f[:,[k,(k+1)%f.shape[1]]] for k in range(f.shape[1])]);A=csr_matrix((np.ones(len(e)*2),(np.r_[e[:,0],e[:,1]],np.r_[e[:,1],e[:,0]])),shape=(len(p),len(p)));return diags(1/np.maximum(np.asarray(A.sum(1)).ravel(),1))@A
BA=rings(BP,BF)
def ironed(p,A,n):
    for _ in range(n):p=.5*p+.5*(A@p)
    return p
BN=vertex_normals(BP,BF)
class Piece:
    """Part of a set. mesh in world places; stuff: what each face is made of."""
    def __init__(s,name,bm,stuff,zone=OWN,weights=None,shade=True):s.name=name;s.bm=bm;s.stuff=stuff;s.zone=zone;s.weights=weights
def patch(keep,p=None):
    """Faces of the body whose middle passes, as a mesh of their own."""
    p=BP if p is None else p;c=BP[BF].mean(1);f=BF[keep(c)];ids=np.unique(f);at={int(i):k for k,i in enumerate(ids)};bm=bmesh.new();v=[bm.verts.new(p[i]) for i in ids]
    for q in f:bm.faces.new([v[at[int(i)]] for i in q])
    bm.normal_update();return bm
def cut(bm,at,way):
    """Everything on the side the way points to goes; the border is straight."""
    bmesh.ops.bisect_plane(bm,geom=bm.verts[:]+bm.edges[:]+bm.faces[:],plane_co=at,plane_no=way,clear_outer=True);return bm
def thinner(bm,faces):
    bmesh.ops.triangulate(bm,faces=bm.faces[:]);now=len(bm.faces)
    if now>faces:
        me=bpy.data.meshes.new('t');bm.to_mesh(me);o=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.objects.active=o;m=o.modifiers.new('d','DECIMATE');m.ratio=faces/now;m.use_symmetry=False;dg=bpy.context.evaluated_depsgraph_get();bm.clear();bm.from_mesh(o.evaluated_get(dg).to_mesh());bpy.data.objects.remove(o)
    return bm
def thick(bm,t,inner=False):
    """A border folded inwards, so that an edge has a depth. The inside is left out."""
    bm.normal_update();rim=[e for e in bm.edges if len(e.link_faces)==1];vs={v for e in rim for v in e.verts};new={v:bm.verts.new(v.co-v.normal*t) for v in vs}
    for e in rim:
        a,b=e.verts;l=e.link_loops[0]
        if l.vert is a:a,b=b,a
        # l runs with the face; the fold runs against it
        x=l.vert;y=l.link_loop_next.vert;bm.faces.new((y,x,new[x],new[y]))
    return bm
def box(at,size,turn=None,bevel=.2):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1.)
    for v in bm.verts:v.co=V(v.co.x*size[0],v.co.y*size[1],v.co.z*size[2]) if False else V((v.co.x*size[0],v.co.y*size[1],v.co.z*size[2]))
    bmesh.ops.bevel(bm,geom=bm.edges[:],offset=min(size)*bevel,segments=1,affect='EDGES')
    for v in bm.verts:v.co=V(np.array(turn)@np.array(v.co) if turn is not None else v.co)+V(at)
    return bm
def nail(at,way,r,h=.45,n=8):
    bm=bmesh.new();z=unit(np.array(way,float));x=unit(np.cross(z,[.3,.1,1.]));y=np.cross(z,x);prev=None
    for q,o in((1.,0.),(.92,h*.45),(.55,h*.9)):
        row=[bm.verts.new(np.array(at)+(x*math.cos(a/n*6.2832)+y*math.sin(a/n*6.2832))*r*q+z*r*o) for a in range(n)]
        if prev:
            for i in range(n):bm.faces.new((prev[i],prev[(i+1)%n],row[(i+1)%n],row[i]))
        prev=row
    c=bm.verts.new(np.array(at)+z*r*h)
    for i in range(n):bm.faces.new((prev[i],prev[(i+1)%n],c))
    return bm
def hoop(at,way,r,w,n=20,m=7):
    bm=bmesh.new();z=unit(np.array(way,float));x=unit(np.cross(z,[.1,.2,1.]));y=np.cross(z,x);g=[]
    for i in range(n):
        a=i/n*2*np.pi;d=x*math.cos(a)+y*math.sin(a);g.append([bm.verts.new(np.array(at)+d*(r+w*math.cos(b/m*6.2832))+z*w*math.sin(b/m*6.2832)) for b in range(m)])
    for i in range(n):
        for b in range(m):bm.faces.new((g[i][b],g[(i+1)%n][b],g[(i+1)%n][(b+1)%m],g[i][(b+1)%m]))
    return bm
def outward(bm):bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);return bm
def join(parts):
    """[(bmesh, stuff)] into one mesh with the stuff of each face."""
    bm=bmesh.new();l=bm.faces.layers.int.new('stuff')
    for b,s in parts:
        m={v:bm.verts.new(v.co) for v in b.verts}
        for f in b.faces:
            q=bm.faces.new([m[v] for v in f.verts]);q[l]=s
    return bm
# ------------------------------------------------------------------- stuffs
SKIN_,CLOTH,WOOL,LEATHER,IRON,WRAP,ROPE,HIDE,DARK=range(9)
def painted(kind,P,N,AO,CU,col):
    """Colour, relief, roughness and metal of a stuff, read from the place."""
    n=lambda s,o=0.:noise3(P+o,s);one=np.ones(P.shape[:-1]);c=np.array(col);h=0*one;metal=0*one;r=.9*one;edge=np.clip(-CU*3.,-1,1)
    if kind in(CLOTH,WOOL,WRAP):
        f=n(26.)*.6+n(60.,2.)*.35;h=.0016*f+.0004*n(260.,4.);t=1+.13*n(18.,1.)+.10*n(70.,5.)+.06*n(330.,6.);C=c*t[...,None];dirt=smooth(.05,.55,n(14.,8.)+.25*n(60.,9.));C=C*(1-.40*dirt[...,None]*np.array([.85,1.,1.1]));r=.93*one
        if kind==WRAP:
            # turns of a bandage, each over the one before
            x=np.where(abs(P[...,0])>.35,abs(P[...,0])*1.0+.10*(P[...,2]-1.384),P[...,2]*1.0+.10*P[...,1]);v=(x*34+.10*n(20.))%1.;h=h+.0020*v;C=C*(.52+.48*smooth(.0,.22,v))[...,None]*(1.05-.12*smooth(.8,1.,v))[...,None]
    elif kind in(LEATHER,HIDE,DARK):
        g=cells(P,330.);h=.00045*(g-.45)+.0006*n(45.);t=1+.16*n(22.,1.)+.10*n(110.,3.);C=c*t[...,None];C=C+np.clip(edge,0,1)[...,None]*.16+np.clip(-edge,0,1)[...,None]*-.10;scr=smooth(.72,.80,np.abs(n(90.,7.)));C=C*(1+.35*scr[...,None]);r=.66+.12*n(80.)-.08*np.clip(edge,0,1)
    elif kind==IRON:
        g=cells(P,75.);h=.0011*(g-.5)+.00025*n(420.);t=1+.12*n(40.,1.)+.10*(g-.5);C=c*t[...,None];rust=smooth(.18,.62,n(30.,3.)+.4*n(120.,4.)-.5*edge);C=C*(1-rust[...,None])+np.array([.30,.155,.085])*rust[...,None]*(1+.3*n(200.,2.))[...,None];C=C+np.clip(edge,0,1)[...,None]*.24;metal=(.92-.75*rust);r=.40+.34*rust+.10*n(60.,6.)
    elif kind==ROPE:
        v=np.sin((P[...,2]*1.+P[...,0]*.6+P[...,1]*.4)*900);h=.0005*v;C=c*(1+.22*v)[...,None];r=.9*one
    s=np.clip(AO,0,1);C=C*(.30+.78*s)[...,None];return C,h,np.clip(r,.2,.95),metal
SETS={}
def bake(name,pieces,paints,skin=False):
    """Unwraps the pieces on one picture, engraves and paints it, writes the file."""
    t0=time.time();bpy.ops.object.select_all(action='DESELECT');obs=[]
    for s in pieces:
        me=bpy.data.meshes.new(s.name);bm=s.bm
        for f in bm.faces:f.smooth=True
        bmesh.ops.triangulate(bm,faces=bm.faces[:]);bm.normal_update();bm.to_mesh(me);o=bpy.data.objects.new(s.name,me);bpy.context.scene.collection.objects.link(o);o.select_set(True);obs.append(o)
    bpy.context.view_layer.objects.active=obs[0];bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT');bpy.ops.uv.smart_project(angle_limit=math.radians(55),island_margin=.004,area_weight=.3,correct_aspect=False,scale_to_bounds=False);bpy.ops.object.mode_set(mode='OBJECT')
    allp=[];alln=[];tri=[];uv=[];stuff=[];src=[];off=0;tt=[];cu=[]
    for s,o in zip(pieces,obs):
        me=o.data;p=np.array([v.co for v in me.vertices]);f=np.array([list(q.vertices) for q in me.polygons]);n=vertex_normals(p,f);A=rings(p,f);m=A@p-p;L=np.sqrt(np.maximum(1e-10,np.asarray((A@(p**2)).sum(1)-((A@p)**2).sum(1))));cu.append(np.clip((m*n).sum(1)/np.maximum(L,1e-4),-.6,.6))
        lay=me.attributes.get('stuff');k=np.array([a.value for a in lay.data]) if lay else np.full(len(f),s.stuff);allp.append(p);alln.append(n);tt.append(f+off);off+=len(p);uv.append(np.array([[me.uv_layers.active.data[l].uv[:] for l in q.loop_indices] for q in me.polygons]));stuff.append(k)
    p=np.vstack(allp);n=np.vstack(alln);t=np.vstack(tt);uv=np.vstack(uv);stuff=np.concatenate(stuff);cu=np.concatenate(cu)
    sky=shadow(p,n,t,[BVHTree.FromPolygons([V(c) for c in BP],[tuple(int(i) for i in q) for q in BF])] if not skin else [],40,.10)
    flat=t.ravel();place=uv.reshape(-1,2)*[1,-1]+[0,1];ft=np.arange(len(flat)).reshape(-1,3);maps,hit=spread(place,ft,np.c_[p[flat],n[flat],sky[flat],cu[flat],np.repeat(stuff,3)],SIDE);P=maps[...,:3].astype(float);N=unit(maps[...,3:6].astype(float));AO=gaussian_filter(maps[...,6],1.2).astype(float);CU=gaussian_filter(maps[...,7],2.).astype(float);K=np.round(maps[...,8]).astype(int)
    H=np.zeros((SIDE,SIDE));C=np.zeros((SIDE,SIDE,3));R=np.ones((SIDE,SIDE));M=np.zeros((SIDE,SIDE))
    if skin:C,H,R=muscles(P,N,AO,CU,hit)
    else:
        for kind,(stuff_,col) in enumerate(paints):
            m=K==kind
            if m.any():
                q=np.argwhere(m);y0,x0=q.min(0);y1,x1=q.max(0)+1;w=(slice(y0,y1),slice(x0,x1));c,h,r,me_=painted(stuff_,P[w],N[w],AO[w],CU[w],col);mm=m[w];C[w][mm]=c[mm];H[w][mm]=h[mm];R[w][mm]=r[mm];M[w][mm]=me_[mm]
    # The slope is worked out in space and told along the tangents the engine will
    # use: islands are projected flat and turned, so rows and columns are neither
    # square on the body nor alike on the two sides of a seam.
    e1,e2=p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]];w_=place.reshape(-1,3,2)*SIDE;u1,u2=w_[:,1]-w_[:,0],w_[:,2]-w_[:,0];D=u1[:,0]*u2[:,1]-u2[:,0]*u1[:,1];D=np.where(abs(D)<1e-9,1e-9,D)[:,None];Pu=(e1*u2[:,1:]-e2*u1[:,1:])/D;Pv=(e2*u1[:,:1]-e1*u2[:,:1])/D;g3=np.cross(Pu,Pv);l2=np.maximum((g3**2).sum(1,keepdims=True),1e-18);Gu,Gv=np.cross(Pv,g3)/l2,np.cross(g3,Pu)/l2
    key=np.unique(np.c_[flat,np.round(place*SIDE*4)],axis=0,return_inverse=True)[1].ravel();T=np.zeros((key.max()+1,3));np.add.at(T,key,np.repeat(unit(Pu),3,axis=0));T=T[key];nn=n[flat];T=unit(T-nn*(T*nn).sum(1,keepdims=True))
    m2,_=spread(place,ft,np.c_[T,np.repeat(Gu,3,axis=0),np.repeat(Gv,3,axis=0)],SIDE);m2=m2.astype(float);T_=unit(m2[...,:3]);B_=np.cross(N,T_);B_*=-np.sign((B_*m2[...,6:9]).sum(2,keepdims=True)+1e-12)
    inside=hit;fill=distance_transform_edt(~hit,return_distances=False,return_indices=True);H=H[fill[0],fill[1]];G=m2[...,3:6]*np.gradient(H,axis=1)[...,None]+m2[...,6:9]*np.gradient(H,axis=0)[...,None];l=np.linalg.norm(G,axis=2,keepdims=True);G*=np.minimum(1,1./np.maximum(l,1e-9))*inside[...,None];near=distance_transform_edt(~inside,return_distances=False,return_indices=True);q_=unit(N-G);nm=np.dstack([(q_*T_).sum(2),(q_*B_).sum(2),(q_*N).sum(2)])[near[0],near[1]];nm=unit(np.maximum(nm,[-1,-1,.2]))
    save=lambda a,k,q:Image.fromarray((np.clip(a,0,1)*255).astype('u1')).save(OUT+'/%s_%s.webp'%(name,k),quality=q,method=6)
    save(C,'color',88);save(nm*.5+.5,'normal',84);save(np.dstack([np.ones_like(R),R,M]),'orm',80)
    arm=bpy.data.objects.new('skeleton',ARM.data);bpy.context.scene.collection.objects.link(arm)
    off=0
    for s,o,pp in zip(pieces,obs,allp):
        w=s.weights(pp) if s.weights else drape(pp);c=o.data.color_attributes.new('Color','FLOAT_COLOR','POINT');c.data.foreach_set('color',np.tile([s.zone/16,0,0,1],(len(pp),1)).astype('f').ravel());o.data.materials.clear()
        for i,r in enumerate(w):
            for k in np.argsort(-r)[:4]:
                if r[k]>.01:(o.vertex_groups.get(BONES[k]) or o.vertex_groups.new(name=BONES[k])).add([i],float(r[k]/r.sum()),'REPLACE')
        o.parent=arm;o.modifiers.new('a','ARMATURE').object=arm;print('INFO:x',s.name,len(pp),len(o.data.polygons))
    bpy.ops.object.select_all(action='DESELECT')
    for o in obs+[arm]:o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=OUT+'/%s.glb'%name,use_selection=True,export_animations=False,export_materials='NONE',export_vertex_color='ACTIVE',export_all_vertex_colors=True)
    for o in obs+[arm]:bpy.data.objects.remove(o)
    print('INFO:x',name,'%.1fs'%(time.time()-t0))
def drape(p,k=5):
    d,i=TREE.query(p,k=k);w=1/(d+.004)**2;w/=w.sum(1,keepdims=True);return (BW[i]*w[...,None]).sum(1)
def fixed(**b):
    return lambda p:np.tile([b.get(n,0.) for n in BONES],(len(p),1))
def hanging(top,low):
    """Cloth that hangs from the belt: the hips above, the legs more and more."""
    def go(p):
        w=np.zeros((len(p),len(BONES)));s=np.clip((top-p[:,2])/(top-low),0,1)*.62;a=smooth(-.09,.09,p[:,0]);w[:,BONES.index('pelvis')]=1-s;w[:,BONES.index('thigh_l')]=s*a;w[:,BONES.index('thigh_r')]=s*(1-a);return w
    return go
def necked(p):
    w=drape(p);a=smooth(1.445,1.50,p[:,2])*smooth(.085,.055,abs(p[:,0]))[:];h=smooth(1.515,1.59,p[:,2]-.25*p[:,1]*0)*.85;m=np.zeros_like(w);m[:,BONES.index('neck_01')]=1-h;m[:,BONES.index('Head')]=h;return w*(1-a[:,None])+m*a[:,None]
# --------------------------------------------------------------- the bare body
def muscles(P,N,AO,CU,hit):
    """The fine body read below the light one: muscles, veins, knuckles, skin."""
    fine=ironed(BP,BA,1);soft_=ironed(BP,BA,26);swell=((fine-soft_)*BN).sum(1);sh=ironed(swell[:,None],BA,1)[:,0]
    q=P[hit];d,i=TREE.query(q,k=12);w=np.exp(-(d/np.maximum(.006,d[:,3:4]*.8))**2);w/=w.sum(1,keepdims=True);h=np.zeros(P.shape[:2]);h[hit]=(sh[i]*w).sum(1);near=distance_transform_edt(~hit,return_distances=False,return_indices=True);h=gaussian_filter(h[near[0],near[1]],2.2);form=np.clip(h/.006,-1,1)
    x=np.abs(P[...,0]);z=P[...,2]
    g=cells(P,430.);H=1.3*h+.00016*(g-.45)+.00035*noise3(P,70.)-.00016*smooth(.3,.1,cells(P+.3,900.))
    # veins on the forearm and over the back of the hand
    v=np.abs(noise3(P*np.array([.35,1.,1.]),62.));vein=np.exp(-(v/.055)**2)*smooth(.46,.56,x)*smooth(.86,.78,x)*(z>1.2);H=H+.0007*vein
    t=.655*(1+.42*form)*(1+.07*noise3(P,16.)+.05*noise3(P+3,55.)+.04*noise3(P+5,190.))*(.42+.62*np.clip(AO,0,1));C=t[...,None]*np.array([1.,1.,1.])
    red=.55*smooth(.80,.88,x)+.30*np.exp(-((x-.44)/.03)**2)+.20*smooth(.35,.75,noise3(P+7,22.));C=C*(1+red[...,None]*np.array([.12,-.07,-.09]))
    nip=np.exp(-(((x-.103)/.0105)**2+((z-1.262)/.0095)**2)**2)*(N[...,1]<-.2)*(z>1.2);C=C*(1-nip[...,None]*np.array([.28,.42,.40]))
    # old scars on the ribs and the arm
    for pts in([(-.13,-.10,1.24),(-.07,-.14,1.17),(-.03,-.14,1.13)],[(.10,-.12,1.10),(.15,-.05,1.05)],[(.31,-.05,1.41),(.36,-.045,1.385),(.39,-.04,1.36)]):
        e,_t=line(P,pts,False);s=np.exp(-(e/.0032)**2);C=C*(1+.38*s[...,None]*np.array([1.,.86,.84]));H=H+.0009*np.exp(-(e/.0042)**2)-.0007*np.exp(-(e/.0014)**2)
    return C,H,np.clip(.58-.06*form+.06*noise3(P,90.)-.05*smooth(.8,.9,x),.35,.72)
def skin():
    # The head goes; the neck stays as high as the jaw can hide it.
    bm=patch(lambda c:(c[:,2]<1.60)|(c[:,1]>.02)&(c[:,2]<1.62)&(abs(c[:,0])<.07));cut(bm,(0,0,1.572),(0,-.45,1.))
    # A powerful neck, wide enough to fill the head from below.
    for v in bm.verts:
        if v.co.z>1.44 and abs(v.co.x)<.12:k=float(smooth(1.45,1.545,v.co.z));v.co.x*=1+.24*k;v.co.y=.012+(v.co.y-.012)*(1+.26*k)
    me=bpy.data.meshes.new('b');bm.to_mesh(me);o=bpy.data.objects.new('b',me);bpy.context.scene.collection.objects.link(o);p=np.array([v.co for v in me.vertices]);g=o.vertex_groups.new(name='w')
    for i,c in enumerate(p):g.add([i],float(.30 if abs(c[0])>.70 else (.55 if c[2]<.10 else (.85 if c[2]<.9 else .25))),'REPLACE')
    m=o.modifiers.new('d','DECIMATE');m.ratio=.34;m.vertex_group='w';m.vertex_group_factor=.6;m.use_symmetry=True;m.symmetry_axis='X';dg=bpy.context.evaluated_depsgraph_get();bm=bmesh.new();bm.from_mesh(o.evaluated_get(dg).to_mesh());bpy.data.objects.remove(o);bmesh.ops.triangulate(bm,faces=bm.faces[:])
    p=np.array([v.co for v in bm.verts]);f=np.array([[v.index for v in q.verts] for q in bm.faces]);c=p[f].mean(1);x=abs(c[:,0]);part=np.where((c[:,2]>1.440)&(x<.10),5,np.where(x>.688,2,np.where((x>.165)&(c[:,2]>1.17),1,np.where(c[:,2]>1.022,0,np.where(c[:,2]>.105,3,4)))));N=vertex_normals(p,f);out=[]
    for k,name in enumerate(('TopSkin','ArmSkin','HandSkin','LegSkin','FootSkin','ThroatSkin')):
        q=f[part==k];ids=np.unique(q);at={int(i):j for j,i in enumerate(ids)};b=bmesh.new();v=[b.verts.new(p[i]) for i in ids]
        for t in q:b.faces.new([v[at[int(i)]] for i in t])
        out.append(Piece(name,b,0,SKIN,weights=necked if name=='ThroatSkin' else None))
    return out,None
# ------------------------------------------------------------------ the clothes
def cloth_on(keep,off,smoothing,folds=0.,seed=0.,scale=(16,16,16)):
    """Cloth that lies on the body: its muscles ironed out, its own folds."""
    p=ironed(BP,BA,smoothing);n=vertex_normals(p,BF);o=off(BP) if callable(off) else np.full(len(BP),off);p=p+n*(np.maximum(o,((BP-p)*n).sum(1)+.0035))[:,None]
    if folds:p=p+n*(folds*noise3(BP*np.array(scale)/16.+seed,16.))[:,None]
    return patch(keep,p)
def panel(front,width,top,low,torn,seed,columns=9,rows=9,flare=.03):
    """A cloth that hangs before or behind the legs."""
    rng=np.random.default_rng(seed);bm=bmesh.new();g=[];s=-1 if front else 1;hem=rng.random(columns)*torn
    for j in range(rows):
        t=j/(rows-1);row=[]
        for i in range(columns):
            u=i/(columns-1)*2-1;x=u*(width/2)*(1+flare*t*4);z=top-(top-low)*t+hem[i]*t**3;q=np.array([x,s*.30,z]);h=TREE.query(np.array([x,s*.13,max(z,.60)]),k=1)[1];y=BP[h][1];deep=max(abs(y),.105 if front else .115)+.020+.028*t;fold=.011*math.sin(u*7+seed)*t+.004*math.sin(u*17+seed*3)*t;row.append(bm.verts.new((x,s*(deep-.020*u*u*(1-t*.4)+fold),z)))
        g.append(row)
    for j in range(rows-1):
        for i in range(columns-1):bm.faces.new((g[j][i],g[j][i+1],g[j+1][i+1],g[j+1][i]) if not front else (g[j][i],g[j+1][i],g[j+1][i+1],g[j][i+1]))
    bm.normal_update();return bm
def trousers(torn,faces=1500):
    bm=cloth_on(lambda c:(c[:,2]<1.01)&(c[:,2]>torn-.06),lambda p:np.interp(p[:,2],[.1,.25,.45,.7,.9,1.],[.010,.016,.015,.018,.013,.009]),18,.013,3.,(15,15,22));cut(bm,(0,0,1.0),(0,0,1));cut(bm,(0,0,torn),(0,.10,-1.))
    for v in bm.verts:
        if v.is_boundary and v.co.z<torn+.05:v.co.z+=.030*float(noise3(np.array([v.co])*[1,1,0],70.)[0])
    return thick(thinner(bm,faces),.007)
def shins(low,high,faces=420):
    bm=cloth_on(lambda c:(c[:,2]<high+.05)&(c[:,2]>low-.05),.009,6);cut(bm,(0,0,high),(0,.15,1));cut(bm,(0,0,low),(0,0,-1))
    for v in bm.verts:
        w=(v.co.z*34)%1.;v.co+=v.normal*.0035*w
    return thick(thinner(bm,faces),.006)
def shoes(high,faces=900):
    # The toes disappear in the hide: the foot is swollen and closed into one
    # solid, whose skin is then drawn smooth.
    p=ironed(BP,BA,2);n=vertex_normals(p,BF);p=p+n*np.interp(BP[:,2],[0,.05,.12,.2],[.019,.018,.015,.012])[:,None];bm=patch(lambda c:c[:,2]<high+.10,p);bmesh.ops.holes_fill(bm,edges=[e for e in bm.edges if e.is_boundary],sides=0);bmesh.ops.triangulate(bm,faces=bm.faces[:])
    me=bpy.data.meshes.new('s');bm.to_mesh(me);o=bpy.data.objects.new('s',me);bpy.context.scene.collection.objects.link(o);m=o.modifiers.new('r','REMESH');m.mode='VOXEL';m.voxel_size=.0055;m=o.modifiers.new('s','SMOOTH');m.factor=.5;m.iterations=22;dg=bpy.context.evaluated_depsgraph_get();bm=bmesh.new();bm.from_mesh(o.evaluated_get(dg).to_mesh());bpy.data.objects.remove(o)
    bm.normal_update()
    for v in bm.verts:v.co+=v.normal*.003;v.co.z=max(v.co.z,-.012)
    cut(bm,(0,0,high),(0,-.25,1));bm=thinner(bm,faces);bm=thick(bm,.007);return bm
def band(keep,at,way,half,off,smoothing,faces,deep=.008):
    """A strap: what lies between two planes."""
    bm=cloth_on(keep,off,smoothing);w=unit(np.array(way,float));cut(bm,V(np.array(at)+w*half),V(w));cut(bm,V(np.array(at)-w*half),V(-w));return thick(thinner(bm,faces),deep)
def iron():
    torso=lambda c:(abs(c[:,0])<.27)&(c[:,2]>.90)&(c[:,2]<1.52)
    paints=[(WOOL,(.150,.130,.122)),(LEATHER,(.175,.105,.068)),(IRON,(.42,.41,.40)),(WRAP,(.30,.26,.205)),(CLOTH,(.215,.075,.055)),(HIDE,(.155,.105,.075)),(CLOTH,(.27,.225,.175))]
    # legs: torn wool, bound shins
    legs=join([(trousers(.27),0),(shins(.125,.345),3)])
    # the belt: broad leather, an iron plate, two torn cloths the colour of rust
    belt=band(lambda c:(c[:,2]>.90)&(c[:,2]<1.10)&(abs(c[:,0])<.25),(0,0,.992),(0,.06,1.),.038,.027,30,420);up_=[(belt,1)]
    y=min(v.co.y for v in belt.verts if abs(v.co.x)<.03);plate=box((0,y-.006,.990),(.092,.014,.082),bevel=.35);up_+=[(outward(plate),2),(outward(hoop((0,y-.016,.990),(0,-1,0),.022,.0050)),2)]
    up_+=[(outward(nail((sx*.034,y-.013,.990+sz*.028),(0,-1,0),.0065)),2) for sx in(1,-1) for sz in(1,-1)]
    for a in(.62,1.05,1.5,2.0,2.55):
        for s in(1,-1):
            q=np.array([s*math.sin(a),-math.cos(a)*.75,0]);c=[v for v in belt.verts if abs(v.co.z-.992)<.03];b=max(c,key=lambda v:(np.array(v.co)*[1,1,0])@q/ (1e-6+np.linalg.norm(np.array(v.co)[:2]))-0*v.co.z);up_.append((outward(nail(np.array([b.co.x,b.co.y,.992])+q*.0005,q,.0085)),2))
    belt_=join(up_);drop=join([(panel(True,.205,.975,.560,.085,2),4),(panel(False,.235,.975,.540,.095,5),4)])
    # one strap across the chest with its ring, a second belt low on it
    way=unit(np.array([.70,.0,.71]));at=np.array([.02,-.03,1.245]);strap=band(lambda c:torso(c),at,way,.026,.0075,14,460);cut(strap,(0,0,.985),(0,0,-1.));parts=[(strap,1)]
    tree=BVHTree.FromBMesh(strap)
    def front(x,z,s=-1):
        h=tree.ray_cast(V((x,s*.5,z)),V((0,-s,0)));return (np.array(h[0]),np.array(h[1])) if h[0] else (None,None)
    along=unit(np.array([-way[2],0,way[0]]))
    for s in(-1,1):
        for t in np.linspace(-.20,.20,7):
            c=at+along*t;p,n=front(c[0],c[2],s)
            if p is None:continue
            n=n*np.sign(n@np.array([0,s,0]));
            if s==-1 and abs(t)<.02:parts+=[(outward(hoop(p+n*.006,n,.027,.0058)),2)]
            else:parts.append((outward(nail(p+n*.0005,n,.0065)),2))
    harness=join(parts)
    wrap=join([(shell_arm(.500,.672),3)]);knots=join([(band(lambda c:(abs(c[:,0])<.2)&(c[:,2]>1.12)&(c[:,2]<1.44)&(abs(c[:,0])<.19),(0,0,1.268),(0,-.05,1.),.062,lambda p:np.where(p[:,1]<0,.012,.009),16,620),6)])
    return [Piece('LegIron',legs,0),Piece('WaIron',belt_,0,weights=lambda p:belted(p)),Piece('LowIron',drop,0,weights=hanging(.985,.55)),Piece('TopIron',harness,0),Piece('CuffIron',wrap,0),Piece('BindIron',knots,0),Piece('BootIron',join([(shoes(.135),5)]),0)],paints
def belted(p):
    w=np.zeros((len(p),len(BONES)));s=smooth(.99,1.06,p[:,2])*.5;w[:,BONES.index('pelvis')]=1-s;w[:,BONES.index('spine_01')]=s;return w
def shell_arm(a,b,faces=520):
    bm=cloth_on(lambda c:(abs(c[:,0])>a-.05)&(abs(c[:,0])<b+.05)&(c[:,2]>1.2),.006,5);
    # both arms at once: the planes cut only their own side
    for s in(1,-1):
        for x,w in((a,-1),(b,1)):
            g=[v for v in bm.verts if v.co.x*s>0];gs=set(g);geom=g+[e for e in bm.edges if e.verts[0] in gs]+[f for f in bm.faces if f.verts[0] in gs];bmesh.ops.bisect_plane(bm,geom=geom,plane_co=(s*x,0,0),plane_no=(s*w,0,.12*s*w),clear_outer=True)
    for v in bm.verts:v.co+=v.normal*.0030*((abs(v.co.x)*34+.1*0)%1.)
    return thick(thinner(bm,faces),.005)
OUTFITS={'skin':skin,'iron':iron}
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=os.path.join(HERE,'..','assets','characters','garb.glb'));ARM=[x for x in bpy.data.objects if x.type=='ARMATURE'][0]
for x in list(bpy.data.objects):
    if x is not ARM:bpy.data.objects.remove(x)
for what in WHAT:
    pieces,paints=OUTFITS[what]();bake({'skin':'body'}.get(what,'rag_'+what),pieces,paints,what=='skin')
