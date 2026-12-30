# The bare body of a people that shows its skin: python body.py <makehuman-data-v1 package> <targets.npz> <garb.glb> <body.npz>
# MakeHuman's base (CC0) with a strong build, laid on the pose and the bones of
# the hero. garb.glb gives the bones, the weights and the pose, as it holds the
# bare pieces of the same body. Fine: every point of the base. rags.py makes
# the pieces the game wears out of it.
import bpy,sys,json,numpy as np
from scipy.spatial import cKDTree
from scipy.spatial.transform import Rotation as Ro
from scipy.sparse import coo_matrix
from scipy.sparse.csgraph import dijkstra
PACK,TARGETS,GARB,OUT=sys.argv[1:5]
bpy.ops.wm.read_factory_settings(use_empty=True);bpy.ops.import_scene.gltf(filepath=GARB)
arm=[x for x in bpy.data.objects if x.type=='ARMATURE'][0];BONES=[b.name for b in arm.data.bones];JOINT={b.name:np.array(arm.matrix_world@b.head_local) for b in arm.data.bones}
S=[];SW=[]
for x in bpy.data.objects:
    if x.type!='MESH' or x.name.split('.')[0] not in('TopBare','ArmBare','HandBare','LegBare','FootBare'):continue
    c=x.data.color_attributes[0];z=np.zeros(len(x.data.vertices));g=[y.name for y in x.vertex_groups]
    for l in x.data.loops:z[l.vertex_index]=round(c.data[l.index if c.domain=='CORNER' else l.vertex_index].color[0]*16)
    for v in x.data.vertices:
        if z[v.index]!=5:continue
        S.append(np.array(x.matrix_world@v.co));w=np.zeros(len(BONES))
        for k in v.groups:w[BONES.index(g[k.group])]=k.weight
        SW.append(w)
S=np.array(S);SW=np.array(SW);tree=cKDTree(S)
B=json.load(open(PACK+'/public/data/models/human_full_size.json'));Q=np.array(B['vertices']).reshape(-1,3);Z=np.load(TARGETS)
def add(n,w):
    i=Z['targets/%s.index'%n];Q[i]+=Z['targets/%s.vector'%n]/1000.*w
add('macrodetails/caucasian-male-young',1.);add('macrodetails/universal-male-young-maxmuscle-averageweight',.95)
Q=np.c_[Q[:,0],-Q[:,2],Q[:,1]]*.0998
# The cubes of the base that mark where its joints are.
MARK={}
_f=np.array(B['faces']).reshape(-1,10)
for m in B['materials']:
    if m['DbgName'].startswith('joint-'):MARK[m['DbgName'][6:]]=np.unique(_f[_f[:,5]==m['DbgIndex']][:,1:5])
F=np.array(B['faces']).reshape(-1,10);F=F[F[:,5]==0][:,1:5];used=np.unique(F)
unit=lambda v:v/np.linalg.norm(v)
def soft(x):x=np.clip(x,0,1);return x*x*(3-2*x)
# height: feet on the ground, shoulders at the height of the bones
Q[:,2]-=Q[used][:,2].min();k=np.argsort(-Q[used][:,0])[:1];n=used[(abs(Q[used][:,0])<.03)&(Q[used][:,2]>1.2)&(Q[used][:,2]<1.5)&(Q[used][:,1]>0)];tr=S[(abs(S[:,0])<.03)&(S[:,2]>1.2)&(S[:,2]<1.5)&(S[:,1]>0)]
Q[:,1]+=np.median(tr[:,1])-np.median(Q[n][:,1])
E=np.vstack([F[:,[0,1]],F[:,[1,2]],F[:,[2,3]],F[:,[3,0]],F[:,[0,2]],F[:,[1,3]]]);many=len(Q)
def walk(q,start):return dijkstra(coo_matrix((np.linalg.norm(q[E[:,0]]-q[E[:,1]],axis=1),(E[:,0],E[:,1])),shape=(many,many)).tocsr(),directed=False,indices=start)
def frame(ax,side):y=unit(np.cross(ax,side));return np.array([ax,np.cross(y,ax),y]).T
twin=cKDTree(Q[used]).query(Q[used]*[-1,1,1])[1];fwd=np.array([0,-1.,0])
piv=np.array([.172,-.010,1.388]);tipi=used[np.argmax((Q[used][:,0]>.2)*(Q[used][:,2]>.55)*np.linalg.norm(Q[used]-piv,axis=1))];tip=Q[tipi];goal=S[np.argmax(S[:,0])]
long=np.linalg.norm(goal-piv)/np.linalg.norm(tip-piv);far=walk(Q,tipi);reach=np.linalg.norm(tip-piv);best=None
# marks travel with the skin around them
allm=np.unique(np.concatenate(list(MARK.values())));at=cKDTree(Q[used]).query(Q[allm],k=8)[1];far[allm]=far[used][at].mean(1)
r0=frame(unit(goal-piv),fwd)@frame(unit(tip-piv),fwd).T
FINGERS=dict(zip((1,2,3,4,5),('thumb','index','middle','ring','pinky')));ends=lambda k,j:'%s_0%d%s_l'%(FINGERS[k],j,'_leaf' if j==4 else '')
A_=np.array([Q[MARK['l-finger-%d-%d'%(k,j)]].mean(0) for k in FINGERS for j in(1,2,3,4)]+[Q[MARK['l-hand']].mean(0)]);B_=np.array([JOINT[ends(k,j)] for k in FINGERS for j in(1,2,3,4)]+[JOINT['hand_l']])
a_=(A_-piv)*long;ca,cb=a_.mean(0),B_.mean(0);u,_s,v=np.linalg.svd((a_-ca).T@(B_-cb));R=v.T@np.diag([1,1,np.sign(np.linalg.det(v.T@u.T))])@u.T;T=cb-R@ca-piv
print('INFO:x hand joints mm',(1000*np.linalg.norm(a_@R.T+piv+T-B_,axis=1)).round(0).tolist())
w=soft((reach+.075-far)/.15);w[~np.isfinite(far)]=0;g=np.clip((reach-far)/.55,0,1);g[~np.isfinite(g)]=0
base=Ro.from_matrix(r0).as_rotvec();twist=Ro.from_matrix(R@r0.T).as_rotvec()
N=piv+Ro.from_rotvec(twist*g[:,None]).apply(Ro.from_rotvec(base*w[:,None]).apply(Q-piv))*(1+(long-1)*g[:,None])+T*g[:,None]
hip=np.array([.108,.011,.924]);u_=Q[used];toe=used[np.argmin(u_[:,1]+(u_[:,2]>.06)*9+(u_[:,0]<0)*9)];f=used[(u_[:,2]<.10)&(u_[:,2]>.06)&(u_[:,0]>0)];ank=Q[f].mean(0);an=np.array([.108,.049,.078]);far=walk(Q,toe)
h=far[used[np.argmin(np.linalg.norm(u_-[.17,0,.93],axis=1))]];w=soft((h+.02-far)/.16);w[~np.isfinite(far)]=0;ll=np.linalg.norm(an-hip)/np.linalg.norm(ank-hip);r=Ro.from_matrix(frame(unit(an-hip),fwd)@frame(unit(ank-hip),fwd).T).as_rotvec()
M=hip+Ro.from_rotvec(r*w[:,None]).apply(N-hip)*(1+(ll-1)*w[:,None]);N=np.where((w>0)[:,None],M,N)
xs=np.arange(.27,.72,.03);mid=lambda P,x:(P[abs(P[:,0]-x)<.025][:,1:].max(0)+P[abs(P[:,0]-x)<.025][:,1:].min(0))/2
NU=N[used];NU=NU[NU[:,2]>1.2];C=S[S[:,2]>1.2];sh=np.array([mid(C,x)-mid(NU,x) for x in xs])
q=N[:,2]>1.2
for k in(0,1):N[:,1+k]+=np.where(q,np.interp(N[:,0],np.r_[.16,xs],np.r_[0,sh[:,k]],left=0),0)
u=N[used];left=Q[used][:,0]>=0;P=np.where(left[:,None],u,u[twin]*[-1,1,1])
# The hand once more by itself, then everything drawn softly onto the pieces.
ft=np.full(many,-1);ft[used]=np.arange(len(used));G=ft[F]
from scipy.sparse import csr_matrix,diags
ee=np.vstack([G[:,[0,1]],G[:,[1,2]],G[:,[2,3]],G[:,[3,0]]]);A=csr_matrix((np.ones(len(ee)*2),(np.r_[ee[:,0],ee[:,1]],np.r_[ee[:,1],ee[:,0]])),shape=(len(P),len(P)));A=diags(1/np.maximum(np.asarray(A.sum(1)).ravel(),1))@A
def bend(x,a,b,k=.0004):
    # a smooth map that brings the points a to b
    U=lambda r:r;K=U(np.linalg.norm(a[:,None]-a[None],axis=2))+np.eye(len(a))*k*0-0;L=np.c_[np.ones(len(a)),a];M_=np.block([[K,L],[L.T,np.zeros((4,4))]]);c=np.linalg.solve(M_,np.vstack([b-a,np.zeros((4,3))]));return x+U(np.linalg.norm(x[:,None]-a[None],axis=2))@c[:len(a)]+np.c_[np.ones(len(x)),x]@c[len(a):]
A2=np.array([N[MARK['l-finger-%d-%d'%(k,j)]].mean(0) for k in FINGERS for j in(1,2,3,4)]+[N[MARK['l-hand']].mean(0)]);m=P[:,0]>.60;D=np.zeros_like(P);t=soft((P[m][:,0]-.62)/.10)[:,None];D[m]=(bend(P[m],A2,B_)-P[m])*t;mm=P[:,0]<-.60;tw=cKDTree(P).query(P[mm]*[-1,1,1])[1];D[mm]=D[tw]*[-1,1,1];P=P+D;low=P[:,2]<1.52
for step,(turns,much) in enumerate(((60,.8),(40,.8),(25,.8),(14,.8),(8,.7))):
    d,i=tree.query(P);D=(S[i]-P)*(low&(d<.05))[:,None]*np.where(abs(P[:,0])>.74,.5,1.)[:,None]
    for _ in range(turns):D=A@D
    P=P+D*much
dd,nn=tree.query(P,k=6);w=1/(dd+.004)**2;w/=w.sum(1,keepdims=True);W=(SW[nn]*w[...,None]).sum(1);W/=np.maximum(W.sum(1,keepdims=True),1e-9)
new=np.full(many,-1);new[used]=np.arange(len(used));F=new[F]
bodyish=P[:,2]<1.50;print('INFO:x fit mm',(1000*np.percentile(dd[bodyish,0],[50,80,95])).round(1),len(P),len(F),P.min(0),P.max(0))
np.savez(OUT,p=P,f=F,w=W,bones=np.array(BONES),joints=np.array([JOINT[b] for b in BONES]))
