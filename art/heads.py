# Heads of the second generation: python heads.py <makehuman-data-v1 package> <targets.npz> <heads.json> <peoples> 
# The base head keeps its points, so noses, mouths and eyes of the creation go
# on working, but every people is sculpted for itself (peoples.py), has a neck,
# eyeballs that sit behind their lids and a skin painted and engraved from the
# shape: folds, pores, scars and shadows are worked out on the surface itself.
# head_layout.npz holds the layout of the picture, see head_layout.py.
import sys,os,json,base64,time,math
import numpy as np
from scipy.ndimage import distance_transform_edt,gaussian_filter
from scipy.spatial import cKDTree
HERE=os.path.dirname(os.path.abspath(__file__));PACK_,TARGETS_,OUT_=sys.argv[1:4];WHO=[int(i) for i in sys.argv[4].split(',')]
IMAGES=sys.argv[5] if len(sys.argv)>5 else os.path.join(HERE,'..','assets','characters','')
SIDE=int(os.environ.get('SIDE','1024'))
sys.argv=['visage.py',PACK_,TARGETS_,OUT_]
exec(compile(open(os.path.join(HERE,'visage.py')).read().split('SKULL=[];SKULLS=[]')[0],os.path.join(HERE,'visage.py'),'exec'),globals())
import mathutils
from mathutils.bvhtree import BVHTree
from PIL import Image
Y=np.load(os.path.join(HERE,'head_layout.npz'));Q=Y['q'];UVS=Y['uv'];RINGS=Y['rings'];Q=Q.copy();UVS=UVS.copy()
# Two faces of the neck were wound the wrong way.
for c in(14,31):
    for k in np.flatnonzero(np.isin(Q,RINGS[1:3,c:c+2]).all(1)):Q[k]=Q[k][[0,3,2,1]];UVS[k]=UVS[k][[0,3,2,1]]
N0=len(Y['p'])-240
THROATS=np.load(os.path.join(HERE,'throats.npz'));JOINTS_=[str(j) for j in THROATS['joints']]
import re
# The colour of the body, see SCULPTED in visage.gd.
FLESH_=dict(zip((0,1,2,3,4,5,6,7,8,9,10,11),[np.array([float(x) for x in m.split(',')]) for m in re.findall(r'Vector3\(([^)]*)\)',open(os.path.join(HERE,'..','visage.gd')).read().split('const SCULPTED')[1].split('}')[0])]))
# Whose neck is slender, man and woman, as RAGS in garb.gd.
LEAN_={0:(1,1),1:(1,1),2:(0,1),3:(0,1),4:(1,1),5:(0,1),6:(1,1),7:(1,1),8:(0,0),9:(1,1),10:(0,1),11:(0,1)}
FIT=[fit(s) for s in(0,1)];IDS=head(FIT[0][0])[1];assert len(IDS)==N0
def smooth(a,b,x):x=np.clip((x-a)/(b-a),0,1);return x*x*(3-2*x)
unit=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-12)
# Places are always read on the neutral head of the man, whoever is sculpted.
R0=np.array(Y['p'])
class Clay:
    """Points being shaped. at() is a soft round mask on both sides of the face."""
    def __init__(s,p,r,sex):s.p=p.copy();s.r=r;s.x=np.abs(r[:,0]);s.s=np.where(r[:,0]>=0,1.,-1.);s.sex=sex
    def at(s,c,r,one=0):
        x=s.r[:,0]*one if one else s.x
        return np.exp(-((x-c[0])/r[0])**2-((s.r[:,1]-c[1])/r[1])**2-((s.r[:,2]-c[2])/r[2])**2)
    def push(s,m,d):s.p+=np.c_[s.s*d[0]*m,d[1]*m,d[2]*m]
    def bump(s,c,r,d,one=0):s.push(s.at(c,r,one),d)
    def wide(s,m,k):s.p[:,0]+=s.p[:,0]*(k-1)*m
for f_ in('peoples.py','feline.py'):exec(open(os.path.join(HERE,f_)).read())
# ------------------------------------------------------------------- noise
RNG=np.random.default_rng(5);PERM=RNG.permutation(4096);GRAD=unit(RNG.normal(size=(4096,3)))
def noise3(p,scale):
    q=p*scale;i=np.floor(q).astype(np.int64);f=q-i;w=f*f*f*(f*(f*6-15)+10);out=0.
    for a in(0,1):
        for b in(0,1):
            for c in(0,1):
                h=PERM[(PERM[(PERM[(i[...,0]+a)&4095]+i[...,1]+b)&4095]+i[...,2]+c)&4095];g=GRAD[h];d=(f-np.array([a,b,c]));out=out+(g*d).sum(-1)*np.where(a,w[...,0],1-w[...,0])*np.where(b,w[...,1],1-w[...,1])*np.where(c,w[...,2],1-w[...,2])
    return out*1.6
def cells(p,scale):
    q=p*scale;i=np.floor(q).astype(np.int64);best=np.full(q.shape[:-1],9.)
    for a in(-1,0,1):
        for b in(-1,0,1):
            for c in(-1,0,1):
                h=PERM[(PERM[(PERM[(i[...,0]+a)&4095]+i[...,1]+b)&4095]+i[...,2]+c)&4095];o=i+np.array([a,b,c])+.5+GRAD[h]*.42;best=np.minimum(best,((q-o)**2).sum(-1))
    return np.sqrt(best)
def line(p,pts,mirror=True):
    """Distance from a drawn line, and how far along it (0..1)."""
    q=p.copy()
    if mirror:q[...,0]=np.abs(q[...,0])
    pts=np.array(pts,float);best=np.full(q.shape[:-1],9.);along=np.zeros(q.shape[:-1]);n=len(pts)-1
    for k in range(n):
        a,b=pts[k],pts[k+1];d=b-a;t=np.clip(((q-a)@d)/(d@d),0,1);e=np.linalg.norm(q-a-t[...,None]*d,axis=-1);m=e<best;best[m]=e[m];along[m]=((k+t)/n)[m]
    return best,along
# ------------------------------------------------------------------ meshes
def normals(p,q):
    f=np.cross(p[q[:,2]]-p[q[:,0]],p[q[:,3]]-p[q[:,1]]);n=np.zeros_like(p)
    for k in range(4):np.add.at(n,q[:,k],f)
    return unit(n)
FLIP=1.
def shadow(p,n,q,extra=(),rays=72,far=.09):
    """How much of the sky a point sees."""
    tri=[tuple(int(i) for i in f) for f in q];v=[V(c) for c in p];tree=BVHTree.FromPolygons(v,tri);trees=[tree]+list(extra)
    g=(np.arange(rays)+.5)/rays;ph=np.pi*(1+5**.5)*np.arange(rays);d=np.c_[np.sqrt(g)*np.cos(ph),np.sqrt(g)*np.sin(ph),np.sqrt(1-g)];out=np.zeros(len(p))
    for i in range(len(p)):
        z=n[i];a=np.array([0,0,1.]) if abs(z[2])<.9 else np.array([1.,0,0]);x=unit(np.cross(a,z));y=np.cross(z,x);o=V(p[i]+z*.0012);w=d@np.array([x,y,z]);k=0
        for r in w:
            hit=min((t.ray_cast(o,V(r),far)[3] or 9.) for t in trees)
            k+=min(1.,hit/far)**.5
        out[i]=k/rays
    return out
def corners(q,uv):
    """Points split where the picture is cut."""
    at={};src=[];place=[];new=np.zeros_like(q)
    for i,(f,u) in enumerate(zip(q,uv)):
        for k in range(4):
            key=(int(f[k]),round(float(u[k][0]),5),round(float(u[k][1]),5))
            if key not in at:at[key]=len(src);src.append(key[0]);place.append((u[k][0],1-u[k][1]))
            new[i,k]=at[key]
    return np.array(src),np.array(place),new
SRC,PLACE,QS=corners(Q,UVS)
TRI=np.vstack([QS[:,[0,2,1]],QS[:,[0,3,2]]])
def spread(uv,tri,values,side):
    """Values of the points laid over the picture."""
    w=values.shape[1];out=np.zeros((side,side,w),np.float32);hit=np.zeros((side,side),bool);xy=uv*side-.5
    for t in tri:
        a,b,c=xy[t];x0,y0=np.floor(np.minimum(np.minimum(a,b),c)).astype(int);x1,y1=np.ceil(np.maximum(np.maximum(a,b),c)).astype(int);x0=max(0,x0);y0=max(0,y0);x1=min(side-1,x1);y1=min(side-1,y1)
        if x1<x0 or y1<y0:continue
        gx,gy=np.meshgrid(np.arange(x0,x1+1),np.arange(y0,y1+1));den=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
        if abs(den)<1e-9:continue
        l0=((b[1]-c[1])*(gx-c[0])+(c[0]-b[0])*(gy-c[1]))/den;l1=((c[1]-a[1])*(gx-c[0])+(a[0]-c[0])*(gy-c[1]))/den;l2=1-l0-l1;m=(l0>=-.02)&(l1>=-.02)&(l2>=-.02)
        if not m.any():continue
        v=l0[m][:,None]*values[t[0]]+l1[m][:,None]*values[t[1]]+l2[m][:,None]*values[t[2]];out[gy[m],gx[m]]=v;hit[gy[m],gx[m]]=True
    near=distance_transform_edt(~hit,return_distances=False,return_indices=True);return out[near[0],near[1]],hit
def engrave(h,P,name,strength,rough):
    """Relief in metres on the surface becomes a picture of slopes in red and
    green. Blue, that follows from them, holds how rough the skin is."""
    du=np.linalg.norm(np.gradient(P,axis=1),axis=2);dv=np.linalg.norm(np.gradient(P,axis=0),axis=2);du=gaussian_filter(du,2)+1e-6;dv=gaussian_filter(dv,2)+1e-6
    x=np.gradient(h,axis=1)/du*strength;y=np.gradient(h,axis=0)/dv*strength;n=np.dstack([-x,y,np.ones_like(h)]);n/=np.linalg.norm(n,axis=2,keepdims=True);n[...,2]=gaussian_filter(np.clip(rough,0,1),1.6)*2-1
    Image.fromarray(((n*.5+.5)*255).clip(0,255).astype('u1')).save(IMAGES+name+'.webp',quality=80,method=6)
heads={};SHAPES=[];PLAIN={}
def eyeballs(base,sex,i):
    """Two balls behind the lids: rings around the pupil, a swelling cornea."""
    pts=[];uv=[];tri=[];nor=[];out=[]
    for side in(1,-1):
        b=base[14598:14742];b=b[b[:,0]*side>0];c=(b.min(0)+b.max(0))/2;r=(b.max(0)-b.min(0)).max()/2;look=unit(np.array([side*.03,-1.,-.02]));x=unit(np.cross([0,0,1.],look));z=np.cross(look,x);first=len(pts);out.append((c,r))
        for a in range(9):
            t=a/8*1.45
            for k in range(20):
                w=k/20*2*np.pi;d=look*np.cos(t)+(x*np.cos(w)+z*np.sin(w))*np.sin(t);rr=r*(1+.055*np.exp(-(t/.42)**4));pts.append(c+d*rr);nor.append(unit(d+look*0));e=t/1.45*.49;uv.append((.5-np.cos(w)*e,.5-np.sin(w)*e))
        for a in range(8):
            for k in range(20):
                q=[first+a*20+k,first+a*20+(k+1)%20,first+(a+1)*20+(k+1)%20,first+(a+1)*20+k]
                for t in((q[0],q[1],q[2]),(q[0],q[2],q[3])):
                    n=np.cross(pts[t[1]]-pts[t[0]],pts[t[2]]-pts[t[0]])
                    if np.linalg.norm(n)<1e-12:continue
                    tri.append(t if n@nor[t[2]]<0 else (t[0],t[2],t[1]))
    return np.array(pts),np.array(nor),np.array(uv),np.array(tri),out
def widen(P,r,moved,wide,slant):
    """Larger eyes, higher outside: the lids turn and grow round the ball."""
    if wide==1 and not slant:return P
    for s,d in zip((1,-1),moved):
        e=np.array([s*.0325,-.135,1.6245]);c=e+d;w=np.exp(-(((r-e)/[.0200,.045,.0165])**2).sum(1)**1.5)[:,None];v=P-c;a=-s*slant;t=np.c_[v[:,0]*math.cos(a)+v[:,2]*math.sin(a),v[:,1],-v[:,0]*math.sin(a)+v[:,2]*math.cos(a)];P=P*(1-w)+(c+t*[wide,1.,wide])*w
    return P
for i in WHO:
    people=PEOPLES[i]
    for sex in [int(c) for c in os.environ.get('SEXES','01')]:
        t0=time.time();b,L=FIT[sex];K_=K;tgt=lambda spec:turn(target(*spec))*K_@L
        own=tgt(people['own'][sex]);full=b+own;neutral=np.vstack([b[IDS],np.zeros((240,3))]);r=R0
        # The neck follows the rim it hangs from.
        rim=RINGS[0];lift_=b[IDS][rim]-r[rim]
        for ring in RINGS[1:]:neutral[ring]=r[ring]+lift_*1.
        PLAIN['b%d'%sex]=neutral.copy();body_=neutral.copy();body_[:N0]+=own[IDS]
        hang=own[IDS][rim]
        for k,ring in enumerate(RINGS[1:]):body_[ring]+=hang*max(0,.7-.3*k)
        clay=Clay(body_,r,sex);people['shape'](clay);P=clay.p;eyes_=people.get('eyes',lambda c:c)
        # Lids and balls move together: whatever pushes the middle of the eye pushes the ball.
        near=[np.exp(-((r-[s*.0325,-.135,1.6245])**2).sum(1)/.010**2) for s in(1,-1)];moved_=[((P-body_)*m[:,None]).sum(0)/m.sum() for m in near];soft_=P-body_
        for m,d in zip(near,moved_):w=np.clip(m*1.6,0,1)[:,None];P=P*(1-w)+(body_+d)*w
        wide_,slant_=people.get('eye',lambda s:(1.,0.))(sex);P=widen(P,r,moved_,wide_,slant_)
        # The neck is one with the head: from the edge of the jaw it follows the
        # body (throats.npz) and goes in under the shoulders. Its bones pass from
        # those of the head to those of the body, so that it bends.
        for _ in range(3):P[rim]=.5*P[rim]+.25*(P[np.roll(rim,1)]+P[np.roll(rim,-1)])
        lean=int(LEAN_[i][sex]);TP,TF,TW=THROATS['p%d'%lean].astype(float),THROATS['f%d'%lean],THROATS['w%d'%lean];tree_=BVHTree.FromPolygons([V(c) for c in TP],[tuple(int(x) for x in f) for f in TF]);near_=cKDTree(TP)
        sway=np.zeros((len(P),len(JOINTS_)));sway[:,JOINTS_.index('Head')]=1.;down_=np.zeros(len(P));axis_=np.array([0,-.018,0]);a_=np.arctan2(P[rim][:,0],-(P[rim][:,1]-axis_[1]));a_=np.unwrap(a_);turn_=np.linspace(0,1,49)[:48]*np.sign(a_[-1]-a_[0])*2*np.pi;e_=a_-turn_
        for _ in range(12):e_=.5*e_+.25*(np.roll(e_,1)+np.roll(e_,-1))
        a_=turn_+e_;base=[]
        for q,a in zip(P[rim],a_):
            z=(1.452 if lean else 1.462)+.016*(1-math.cos(a))/2+(.012 if lean else .022)*abs(math.sin(a))**2;d=np.array([math.sin(a),-math.cos(a),0]);h_=tree_.ray_cast(V(axis_+[0,0,z]+d*.4),V(-d),.4);base.append(np.array(h_[0]) if h_[0] else axis_+[0,0,z]+d*.09)
        base=np.array(base)
        for k,ring in enumerate(RINGS[1:],1):
            t=[0,.13,.34,.62,.96,1.][k];thick_=people.get('neck',(1.,1.))[sex]
            for m_,(g,q,a,e) in enumerate(zip(ring,P[rim],a_,base)):
                d=np.array([math.sin(a),-math.cos(a),0]);s_=t*t*(3-2*t);c_=np.array([0,0,1.])*(q[2]+(e[2]-q[2])*t)+np.array([1,1,0])*(q+(e-q)*(.35*t+.65*s_));h_=tree_.ray_cast(V(axis_+[0,0,c_[2]]+d*.4),V(-d),.4)
                if h_[0]:
                    r1=np.linalg.norm((np.array(h_[0])-axis_)[:2])+(.0030 if k<4 else .0045);r0=np.linalg.norm((c_-axis_)[:2]);m0=[0,.35,.75,1.,1.,1.][k];r2=r0+(r1*(thick_+(1-thick_)*smooth(.5,1.,t))-r0)*m0;c_[:2]=axis_[:2]+d[:2]*r2
                if k==5:c_-=d*.012;c_[2]-=.008
                P[g]=c_;w_=TW[near_.query(c_)[1]];hd=[1,.93,.70,.34,.03,0][k];w_=w_*(1-hd)
                w_[JOINTS_.index('Head')]+=hd;sway[g]=w_;down_[g]=t
        for turn__ in range(8):
            for k in (1,2,3):
                ring=RINGS[k]
                P[ring]=.5*P[ring]+.25*(P[np.roll(ring,1)]+P[np.roll(ring,-1)])
                if turn__%2:P[ring]=.7*P[ring]+.15*(P[RINGS[k-1]]+P[RINGS[k+1]])
        ball=full.copy()
        for s,d in zip((1,-1),moved_):
            idx=np.arange(14598,14742);idx=idx[ball[idx,0]*s>0];ball[idx]+=d;mid_=(ball[idx].min(0)+ball[idx].max(0))/2;ball[idx]=mid_+(ball[idx]-mid_)*(1+(wide_-1)*.45)+[0,(wide_-1)*.008,0]
        n=normals(P,Q);middle=np.array([0,-.04,1.63]);n*=np.sign(np.median(((P-middle)*n)[:N0].sum(1)))
        ep,en,euv,etri,balls=eyeballs(ball,sex,i)
        # No lid goes into the ball.
        for c,rad in balls:
            d=P-c;l=np.linalg.norm(d,axis=1);m=(l<rad*1.035)&(np.arange(len(P))<N0);P[m]=c+d[m]/l[m][:,None]*rad*1.035
        etree=BVHTree.FromPolygons([V(c) for c in ep],[tuple(int(x) for x in t) for t in etri])
        sky=shadow(P,n,Q,[etree]);lap=np.zeros(len(P));cnt=np.zeros(len(P));avg=np.zeros_like(P)
        for k in range(4):np.add.at(avg,Q[:,k],P[Q[:,(k+1)%4]]+P[Q[:,(k+3)%4]]);np.add.at(cnt,Q[:,k],2)
        curve=((avg/cnt[:,None]-P)*n).sum(1);side_=np.sqrt(np.maximum(1e-9,np.bincount(Q.ravel(),np.repeat(np.linalg.norm(np.cross(P[Q[:,2]]-P[Q[:,0]],P[Q[:,3]]-P[Q[:,1]]),axis=1)/2,4),len(P))/4));curve=np.clip(curve/side_,-.4,.4)
        maps,hit=spread(PLACE,TRI,np.c_[r[SRC],P[SRC],sky[SRC],curve[SRC],n[SRC],down_[SRC]],SIDE)
        RR,PP,AO,CU,NN=maps[...,:3].astype(float),maps[...,3:6].astype(float),maps[...,6].astype(float),maps[...,7].astype(float),maps[...,8:11].astype(float);DOWN=maps[...,11].astype(float)
        CU=gaussian_filter(CU,2.5);AO=gaussian_filter(AO,1.5)
        h,col,rough=people['skin'](RR,PP,NN,AO,CU,sex)
        face=np.exp(-((RR-[0,-.15,1.60])**2).sum(-1)/.05**2);tone_=FLESH_[i]*1.06;g_=smooth(.15,.95,DOWN)[...,None]*.85;col=col*(1-g_)+tone_*1.02*(.55+.45*np.clip(AO,0,1))[...,None]*(1+.10*noise3(PP,120.)+.05*noise3(PP+3,260.))[...,None]*g_
        engrave(h,PP,'face_%d%d_normal'%(i,sex),people.get('depth',1.),rough)
        Image.fromarray((np.clip(col,0,1)*255).astype('u1')).save(IMAGES+'face_%d%d_color.webp'%(i,sex),quality=88,method=6)
        face=np.exp(-((RR-[0,-.15,1.60])**2).sum(-1)/.05**2);print('INFO:x mean',i,sex,(np.dstack([col*face[...,None]]).reshape(-1,3).sum(0)/face.sum()).round(3))
        shapes={}
        for kind,rows in KINDS:
            for j,(_,spec) in enumerate(rows):
                d=np.zeros_like(P);d[:N0]=tgt(spec)[IDS]*people.get('give',{}).get(kind,1.)
                if kind=='mouth' and 'mouthmask' in people:d*=people['mouthmask'](r)[:,None]
                d[rim]=0;d=d[SRC];d[np.linalg.norm(d,axis=1)<2e-4]=0;d*=min(1.,.026/max(1e-6,np.linalg.norm(d,axis=1).max()));m=np.flatnonzero(np.linalg.norm(d,axis=1)>1.5e-4)
                if len(m):shapes['%s%d'%(kind,j+1)]=[pack(m,'<i4'),pack(np.round(up(d[m])*1e5),'<i2')]
        def row(p,n,uv,tri,c):return dict(v=pack(step(up(p),16),'<f4'),n=pack(step(up(n),8),'<f4'),uv=pack(step(uv,14),'<f4'),i=pack(tri,'<i4'),c=pack(np.clip(c,0,2)*127,'u1'))
        tri=TRI.copy();f=np.cross(P[SRC][tri[:,1]]-P[SRC][tri[:,0]],P[SRC][tri[:,2]]-P[SRC][tri[:,0]]);
        # Clockwise faces the eye in Godot.
        if np.median((f*n[SRC][tri[:,0]]).sum(1))>0:tri=tri[:,[0,2,1]]
        low=(SRC[tri]>=N0).any(1);t1=tri[~low];heads['Skin%d%d'%(sex,i)]=dict(row(P[SRC][:],n[SRC],PLACE,t1,np.ones((len(SRC),4))),shapes=shapes,twin=pack(step(up(neutral[SRC]),14),'<f4'))
        t2=tri[low];ids=np.unique(t2);at=np.zeros(len(SRC),int);at[ids]=np.arange(len(ids));w_=sway[SRC][ids];o_=np.argsort(-w_,1)[:,:4];w_=np.take_along_axis(w_,o_,1);w_/=w_.sum(1,keepdims=True)
        heads['Neck%d%d'%(sex,i)]=dict(row(P[SRC][ids],n[SRC][ids],PLACE[ids],at[t2],np.ones((len(ids),4))),shapes={},b=pack(o_,'<i4'),w=pack(w_,'<f4'),joints=JOINTS_)
        head_=BVHTree.FromPolygons([V(c) for c in P],[tuple(int(x) for x in t) for t in Q]);es=np.zeros(len(ep));g=(np.arange(48)+.5)/48;ph=np.pi*(1+5**.5)*np.arange(48);dirs=np.c_[np.sqrt(g)*np.cos(ph),-np.sqrt(1-g*.9),np.sqrt(g)*np.sin(ph)]
        for k,(c,nn) in enumerate(zip(ep,en)):
            es[k]=np.mean([1. if (x@nn)>0 and head_.ray_cast(V(c+nn*.0006),V(x),.05)[0] is None else 0. for x in dirs])
        es=np.clip(es/max(.3,np.percentile(es,92)),0,1);heads['Eyes%d%d'%(sex,i)]=dict(row(ep,en,euv,etri,np.c_[es,es,es,np.ones(len(es))]),shapes={})
        if 'fangs' in people:
            fp,fq,fc=people['fangs'](P,r,sex);fn=normals(fp,fq);n_=12;axis=np.repeat(fp.reshape(-1,n_,3).mean(1),n_,axis=0);fn*=np.sign(((fp-axis)*fn).sum(1,keepdims=True)+1e-12);ft=np.vstack([fq[:,[0,1,2]],fq[:,[0,2,3]]]);g_=np.cross(fp[ft[:,1]]-fp[ft[:,0]],fp[ft[:,2]]-fp[ft[:,0]]);b_=(g_*fn[ft[:,0]]).sum(1)>0;ft[b_]=ft[b_][:,[0,2,1]]
            heads['Fangs%d%d'%(sex,i)]=dict(row(fp,fn,np.zeros((len(fp),2)),ft,np.c_[fc,np.ones(len(fc))]),shapes={})
        SHAPES.append((i,sex,P,n,balls));print('INFO:x',i,sex,len(SRC),len(tri),'eyes',len(etri),'%.1fs'%(time.time()-t0))
np.savez(OUT_+'.npz',q=Q,**{'p%d_%d'%(i,s):p for i,s,p,_,_ in SHAPES},**{'n%d_%d'%(i,s):n for i,s,_,n,_ in SHAPES},**PLAIN)
json.dump(dict(some=True,heads=heads,styles={}),open(OUT_,'w'))
