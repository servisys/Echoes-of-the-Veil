# The bare body under the clothes: MakeHuman's base (CC0) with a trained build,
# brought to the pose and the bones of the hero. python nude.py <makehuman-data-v1> <targets.npz>
# Writes /tmp/garb/nude.npz, which garb.py reads.
import sys,json,numpy as np
A=sys.argv[1:3];sys.argv=sys.argv[:1]
from kit import *
from scipy.spatial import cKDTree
B=json.load(open(A[0]+'/public/data/models/human_full_size.json'));Q=np.array(B['vertices']).reshape(-1,3);Z=np.load(A[1])
def add(n,w):
    i=Z['targets/%s.index'%n];Q[i]+=Z['targets/%s.vector'%n]/1000.*w
add('macrodetails/caucasian-male-young',1.)
add('macrodetails/universal-male-young-maxmuscle-averageweight',.85)
Q=np.c_[Q[:,0],-Q[:,2],Q[:,1]]*.0998
F=np.array(B['faces']).reshape(-1,10);F=F[F[:,5]==0];UV=np.array(B['uvs'][0]).reshape(-1,2)
reset();arm,body=load('clothed-casual.glb',['garment_sh','hair','brows','eyes'])
S=np.array([v.co for v in body.data.vertices]);used=np.unique(F[:,1:5]);tree=cKDTree(S)
def rot(a,b):
    ca,cb=a.mean(0),b.mean(0);u,_,v=np.linalg.svd((a-ca).T@(b-cb));return v.T@np.diag([1,1,np.sign(np.linalg.det(v.T@u.T))])@u.T
from scipy.spatial.transform import Rotation as Ro
top=S[:,2].max()-Q[used][:,2].max();Q[:,2]+=top
n=used[abs(Q[used][:,2]-1.62)<.1];n=n[abs(Q[n][:,0])<.12];Q[:,1]+=S[S[:,2]>1.55][:,1].min()-Q[n][:,1].min();print('INFO:x lift',top)
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
E=np.vstack([F[:,[1,2]],F[:,[2,3]],F[:,[3,4]],F[:,[4,1]],F[:,[1,3]],F[:,[2,4]]]);half=len(Q)
def walk(q,start):return dijkstra(coo_matrix((np.linalg.norm(q[E[:,0]]-q[E[:,1]],axis=1),(E[:,0],E[:,1])),shape=(half,half)).tocsr(),directed=False,indices=start)
def soft(x):x=np.clip(x,0,1);return x*x*(3-2*x)
unit=lambda v:v/np.linalg.norm(v)
def frame(ax,side):y=unit(np.cross(ax,side));return np.array([ax,np.cross(y,ax),y]).T
# Only one side is worked out, the other is its mirror image.
twin=cKDTree(Q[used]).query(Q[used]*[-1,1,1])[1]
piv=np.array([.172,-.010,1.388]);tipi=used[np.argmax((Q[used][:,0]>.2)*(Q[used][:,2]>.55)*np.linalg.norm(Q[used]-piv,axis=1))];tip=Q[tipi];goal=S[np.argmax(S[:,0])]
long=np.linalg.norm(goal-piv)/np.linalg.norm(tip-piv);far=walk(Q,tipi);reach=np.linalg.norm(tip-piv);best=None
fwd=np.array([0,-1.,0]);r0=frame(unit(goal-piv),fwd)@frame(unit(tip-piv),fwd).T;hand=used[far[used]<.17]
for roll in range(-60,61,15):
    R=Ro.from_rotvec(np.radians(roll)*unit(goal-piv)).as_matrix()@r0;T=np.zeros(3);a_=(Q[hand]-piv)*long
    for _ in range(40):
        p=a_@R.T+piv+T;d,i=tree.query(p);k=d<np.percentile(d,85);R=rot(p[k],S[i[k]])@R;T=S[i[k]].mean(0)-(a_[k]@R.T).mean(0)-piv
    e=np.percentile(d,80);print('INFO:x roll',roll,e,T)
    if best is None or e<best[0]:best=(e,R,T)
_,R,T=best;w=soft((reach+.075-far)/.15);w[~np.isfinite(far)]=0;g=np.clip((reach-far)/.55,0,1)
base=Ro.from_matrix(r0).as_rotvec();twist=Ro.from_matrix(R@r0.T).as_rotvec()
N=piv+Ro.from_rotvec(twist*g[:,None]).apply(Ro.from_rotvec(base*w[:,None]).apply(Q-piv))*(1+(long-1)*g[:,None])+T*g[:,None]
# legs under the hips
hip=np.array([.108,.011,.924]);toe=used[np.argmin(Q[used][:,1]+(Q[used][:,2]>Q[used][:,2].min()+.06)*9+(Q[used][:,0]<0)*9)]
f=used[(Q[used][:,2]<Q[used][:,2].min()+.10)&(Q[used][:,2]>Q[used][:,2].min()+.06)&(Q[used][:,0]>0)];ank=Q[f].mean(0);an=np.array([.108,.049,.078])
print('INFO:x ankle',ank,Q[used][:,2].min());far=walk(Q,toe);h=far[used[np.argmin(np.linalg.norm(Q[used]-[.17,0,.93],axis=1))]]
w=soft((h+.02-far)/.16);w[~np.isfinite(far)]=0;ll=np.linalg.norm(an-hip)/np.linalg.norm(ank-hip);r=Ro.from_matrix(frame(unit(an-hip),fwd)@frame(unit(ank-hip),fwd).T).as_rotvec()
g=np.clip((hip[2]-Q[:,2])/.8,0,1)
M=hip+Ro.from_rotvec(r*w[:,None]).apply(N-hip)*(1+(ll-1)*w[:,None]);N=np.where((w>0)[:,None],M,N)
# the elbow and the wrist come to the height of the bones
reset();arm,body=load('clothed-casual.glb',['garment_sh','hair','brows','eyes'],wear=['garment_male']);C=np.array([v.co for v in body.data.vertices])
xs=np.arange(.27,.72,.03);sh=[]
mid=lambda P,x:(P[abs(P[:,0]-x)<.025][:,1:].max(0)+P[abs(P[:,0]-x)<.025][:,1:].min(0))/2
NU=N[used];NU=NU[NU[:,2]>1.2];C=C[C[:,2]>1.2]
for x in xs:sh.append(mid(C,x)-mid(NU,x))
sh=np.array(sh);print('INFO:x sag',sh.round(3).tolist())
q=N[:,2]>1.2
for k in(0,1):N[:,1+k]+=np.where(q,np.interp(N[:,0],np.r_[.16,xs],np.r_[0,sh[:,k]],left=0),0)
u=N[used];left=Q[used][:,0]>=0;Q[used]=np.where(left[:,None],u,u[twin]*[-1,1,1])
# weights from the sample's clothes, which hang on the same bones
reset();arm,body=load('clothed-casual.glb',['garment_sh','hair','brows','eyes'],wear=['garment_male'])
names=[g.name for g in body.vertex_groups];W=np.zeros((len(body.data.vertices),len(names)))
for v in body.data.vertices:
    for g in v.groups:W[v.index,g.group]=g.weight
P=np.array([v.co for v in body.data.vertices]);dd,nn=cKDTree(P).query(Q[used],k=6);w=1/(dd+.004)**2;w/=w.sum(1,keepdims=True)
WW=(W[nn]*w[...,None]).sum(1);WW/=WW.sum(1,keepdims=True)
new=np.full(len(Q),-1);new[used]=np.arange(len(used))
np.savez('/tmp/garb/nude.npz',v=Q[used],f=new[F[:,1:5]],w=WW,names=np.array(names),uv=UV[F[:,6:]])
me=bpy.data.meshes.new('n');me.from_pydata(Q[used].tolist(),[],new[F[:,1:5]].tolist());o=link(me,'n')
me.materials.append(mat('skin',(.5,.35,.27),(.5,.35,.27),.5,0,wear=0))
for p in me.polygons:p.use_smooth=True
body.location.x=0;body.hide_render=True
shot('/tmp/garb/b.png',cam=(1.5,-3.8,1.3),at=(0,0,.95),res=(800,700),samples=6,lens=50)

shot('/tmp/garb/b2.png',cam=(0,-3.4,1.9),at=(0,0,1.),res=(800,700),samples=6,lens=50)
body.hide_render=False;body.data.materials.append(mat('c',(.1,.2,.6),(.1,.2,.6),.8,0));[setattr(p,'material_index',len(body.data.materials)-1) for p in body.data.polygons]
shot('/tmp/garb/b3.png',cam=(0,-3.8,1.3),at=(0,0,.95),res=(800,700),samples=6,lens=50)