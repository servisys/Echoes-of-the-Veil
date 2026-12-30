# The black-maned bay of the valley: one skinned body, its mane and tail, a
# saddle with bags and the collar for the cart. Blended round shapes like
# beast.py, then bones and weights. Writes horse.glb. Units are metres.
import sys,os
import numpy as np,bpy,bmesh
from mathutils import Vector
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from skimage.measure import marching_cubes
OUT=os.environ['RICH']+'characters/horse.glb' if 'RICH' in os.environ else os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','characters','horse.glb')
rng=np.random.default_rng(7)
def smin(a,b,k):
    h=np.clip(.5+.5*(b-a)/k,0,1);return b*(1-h)+a*h-k*h*(1-h)
def smax(a,b,k):return -smin(-a,-b,k)
def cone(p,a,b,r,s,sq=(1,1,1)):
    q=np.array(sq);p=p/q;a=np.array(a)/q;b=np.array(b)/q;d=b-a;t=np.clip(((p-a)@d)/(d@d),0,1)
    return (np.linalg.norm(p-a-t[...,None]*d,axis=-1)-(r+(s-r)*t))*min(sq)
def ball(p,c,r):
    r=np.array(r)*np.ones(3);k=np.linalg.norm((p-np.array(c))/r,axis=-1);return (k-1)*r.min()
def chain(p,pts,k,sq=(1,1,1)):
    d=None
    for a,b in zip(pts,pts[1:]):
        e=cone(p,a[:3],b[:3],a[3],b[3],sq);d=e if d is None else smin(d,e,k)
    return d
H=lambda s:np.array([(int(s[i:i+2],16)/255)**2.2 for i in(0,2,4)])
def st(a,b,x):
    t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def mix(a,b,t):return a*(1-t[:,None])+b*t[:,None]

# Joints of the skeleton. y is up and the horse looks toward -z.
J={'hips':((0,1.36,.52),None),'spine':((0,1.4,.12),'hips'),'chest':((0,1.42,-.34),'spine'),
 'neck':((0,1.46,-.62),'chest'),'neck2':((0,1.78,-.9),'neck'),'head':((0,2.1,-1.14),'neck2'),
 'tail':((0,1.5,.96),'hips'),'tail2':((0,1.2,1.13),'tail'),'tail3':((0,.85,1.16),'tail2')}
for s,n in((-1,'l'),(1,'r')):
    J['fore_'+n]=((s*.19,1.12,-.5),'chest');J['knee_'+n]=((s*.185,.66,-.5),'fore_'+n);J['fetlock_'+n]=((s*.185,.2,-.485),'knee_'+n)
    J['thigh_'+n]=((s*.19,1.2,.52),'hips');J['hock_'+n]=((s*.18,.68,.79),'thigh_'+n);J['heel_'+n]=((s*.18,.2,.73),'hock_'+n)
NAMES=list(J)

def fore(p,s):
    x=s*.185
    d=chain(p,[(s*.2,1.34,-.56,.17),(x,1.08,-.47,.135),(x,.86,-.49,.09),(x,.68,-.505,.066)],.07)
    d=smin(d,ball(p,(x,.65,-.515),(.066,.085,.068)),.03)
    d=smin(d,chain(p,[(x,.6,-.5,.05),(x,.42,-.485,.043),(x,.25,-.48,.045)],.02),.03)
    d=smin(d,cone(p,(x,.58,-.465),(x,.26,-.455),.026,.028),.02)
    d=smin(d,ball(p,(x,.205,-.482),(.055,.056,.062)),.025)
    return smin(d,cone(p,(x,.19,-.49),(x,.09,-.535),.046,.05),.025)
def hind(p,s):
    x=s*.18
    d=chain(p,[(s*.17,1.32,.6,.235),(s*.2,1.06,.5,.18),(x,.86,.65,.105),(x,.71,.775,.07)],.09)
    d=smin(d,cone(p,(x,.9,.76),(x,.74,.85),.035,.036),.05)
    d=smin(d,ball(p,(x,.68,.8),(.058,.09,.078)),.03)
    d=smin(d,chain(p,[(x,.62,.785,.052),(x,.42,.755,.046),(x,.25,.735,.047)],.02),.03)
    d=smin(d,cone(p,(x,.6,.82),(x,.26,.765),.028,.028),.02)
    d=smin(d,ball(p,(x,.205,.732),(.056,.056,.062)),.025)
    return smin(d,cone(p,(x,.19,.72),(x,.09,.675),.047,.051),.025)
def trunk(p):
    d=chain(p,[(0,1.27,.45,.35),(0,1.2,.1,.372),(0,1.22,-.35,.355)],.2,(.86,1,1))
    d=smin(d,ball(p,(0,1.4,.62),(.29,.27,.38)),.12)
    for s in(-1,1):d=smin(d,ball(p,(s*.13,1.38,.66),(.19,.25,.31)),.08)
    d=smin(d,ball(p,(0,1.55,-.4),(.1,.13,.3)),.13)
    d=smin(d,ball(p,(0,1.2,-.68),(.23,.29,.2)),.12)
    for s in(-1,1):d=smin(d,ball(p,(s*.1,1.13,-.8),(.115,.15,.09)),.06)
    d=smin(d,chain(p,[(0,1.36,-.55,.29),(0,1.62,-.8,.205),(0,1.86,-.99,.155),(0,2.08,-1.13,.128)],.1,(.68,1,1)),.12)
    return d
def skull(p):
    d=chain(p,[(0,2.16,-1.17,.118),(0,2.05,-1.32,.118),(0,1.9,-1.48,.086),(0,1.76,-1.62,.07)],.07,(.82,1,1))
    for s in(-1,1):
        d=smin(d,ball(p,(s*.045,2.0,-1.21),(.055,.125,.115)),.05)
        d=smin(d,ball(p,(s*.078,2.125,-1.31),(.034,.042,.052)),.028)
    d=smin(d,ball(p,(0,1.735,-1.635),(.066,.066,.062)),.04)
    d=smin(d,ball(p,(0,1.70,-1.585),(.045,.04,.05)),.03)
    for s in(-1,1):
        d=smin(d,ball(p,(s*.043,1.765,-1.665),(.03,.036,.032)),.015)
        d=smax(d,-ball(p,(s*.055,1.765,-1.694),(.015,.026,.018)),.012)
        d=smax(d,-ball(p,(s*.088,2.13,-1.325),(.02,.021,.025)),.012)
    d=smax(d,-cone(p,(-.09,1.712,-1.665),(.09,1.712,-1.665),.007,.007),.008)
    for s in(-1,1):
        a=np.array((s*.062,2.22,-1.12));b=np.array((s*.09,2.42,-1.16))
        e=cone(p,a,b,.045,.008,(1,1,.62));e=smax(e,-cone(p,a+(s*.006,.03,-.03),b+(0,-.04,-.024),.03,.005,(1,1,.6)),.008);d=smin(d,e,.03)
    return d
def whole(p):
    d=smin(trunk(p),skull(p),.08)
    for s in(-1,1):
        d=smin(d,fore(p,s),.07);d=smin(d,hind(p,s),.075)
        # The flank sinks in front of the haunch and behind the elbow.
        d=smax(d,-ball(p,(s*.42,1.05,.2),(.13,.22,.13)),.1)
    return d
def hoof(p,s,back):
    x=s*(.18 if back else .185);z=.665 if back else -.545
    d=cone(p,(x,.1,z+.028),(x,.0,z-.012),.05,.074);return smax(d,-(p[...,1]),.008)

def bone_segments():
    ends={}
    kids={n:[c for c in J if J[c][1]==n] for n in J}
    far={'head':(0,1.7,-1.66),'tail3':(0,.45,1.12)}
    for n in J:
        a=J[n][0]
        if n in far:b=far[n]
        elif n.startswith('fetlock'):b=(a[0],0,-.56)
        elif n.startswith('heel'):b=(a[0],0,.64)
        elif n=='hips':b=(0,1.4,.12)
        elif n=='chest':b=(0,1.46,-.62)
        else:b=J[kids[n][0]][0]
        ends[n]=(np.array(a),np.array(b))
    return ends
SEG=bone_segments()
def ramp(a,b,x):return st(a,b,x)
def weights(P,only=None):
    # Chains along the trunk by z, legs by height; blended where they meet.
    n=len(P);W={k:np.zeros(n) for k in NAMES};x,y,z=P.T
    if only:
        W[only]+=1;return W
    # Position along the neck, 0 at its root and 1 at the poll.
    a=np.array(J['neck'][0]);b=np.array(J['head'][0]);t=((P-a)@(b-a))/((b-a)@(b-a))
    up=ramp(-.12,.22,t)*(z<-.45)
    n2=ramp(.36,.66,t);hd=ramp(.9,1.06,t)
    hd=np.maximum(hd,st(-1.16,-1.24,z)*(y>1.6))
    W['head']=up*hd;W['neck2']=up*n2*(1-hd);W['neck']=up*(1-n2)*(1-hd)
    rest=1-up;fr=st(.0,-.26,z);bk=st(.18,.44,z)
    W['chest']=rest*fr;W['hips']=rest*bk;W['spine']=rest*(1-fr-bk).clip(0)
    for s,m in((-1,'l'),(1,'r')):
        side=st(.02,.1,x*s)
        f=side*st(1.26,1.02,y)*(z<-.12)*np.clip((-(.36-.18*st(.92,1.15,y))-z)/.12,0,1)*np.where(y<.95,1,st(-.78,-.66,z))
        f=np.where(y<.92,(x*s>0)*np.where(y>.58,st(-.33,-.4,z)*st(.03,.09,x*s),z<0),f)
        k=st(.72,.6,y);c=st(.25,.16,y)
        g=side*st(1.42,1.08,y)*np.where(y>.78,np.clip((z-(.44-.24*st(.92,1.2,y)))/.16,0,1),1);g=np.where(y<.88,(x*s>0)*np.where(y>.64,st(.42,.5,z),z>0),g)
        h=st(.8,.64,y);e=st(.25,.16,y)
        for key in('hips','spine','chest','neck'):W[key]=W[key]*(1-f)*(1-g)
        W['fore_'+m]=f*(1-k);W['knee_'+m]=f*k*(1-c);W['fetlock_'+m]=f*k*c
        W['thigh_'+m]=g*(1-h);W['hock_'+m]=g*h*(1-e);W['heel_'+m]=g*h*e
    return W

def emit(name,V,F,rgb,W,smooth=True,rough=None):
    me=bpy.data.meshes.new(name);me.from_pydata([(x,-z,y) for x,y,z in V],[],[tuple(int(i) for i in f) for f in F]);me.update()
    o=bpy.data.objects.new(name,me);bpy.context.scene.collection.objects.link(o)
    c=me.color_attributes.new('Color','FLOAT_COLOR','POINT');a=np.ones((len(V),4));a[:,:3]=rgb
    if rough is not None:a[:,3]=rough
    c.data.foreach_set('color',a.ravel())
    for p in me.polygons:p.use_smooth=smooth
    total=sum(W.values());total=np.where(total<1e-6,1,total)
    for k in NAMES:
        w=W[k]/total;g=o.vertex_groups.new(name=k)
        for i in np.nonzero(w>.004)[0]:g.add([int(i)],float(w[i]),'REPLACE')
    m=bpy.data.materials.get('coat') or bpy.data.materials.new('coat');me.materials.append(m)
    o.parent=rig;mod=o.modifiers.new('rig','ARMATURE');mod.object=rig
    print(name,len(V),len(F));return o

MORE=float(os.environ.get('MORE','1'))
def mesh_of(f,lo,hi,h,tris):
    if MORE>1:h*=.65;tris=int(tris*MORE)
    ax=[np.arange(l,u+h,h) for l,u in zip(lo,hi)];p=np.stack(np.meshgrid(*ax,indexing='ij'),-1).astype(np.float32)
    v,t,_,_=marching_cubes(f(p),0,spacing=(h,)*3);v=v+np.array(lo)
    me=bpy.data.meshes.new('t');me.from_pydata([tuple(q) for q in v],[],[tuple(int(i) for i in q) for q in t])
    bm=bmesh.new();bm.from_mesh(me);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);bm.to_mesh(me);bm.free()
    o=bpy.data.objects.new('t',me);bpy.context.scene.collection.objects.link(o)
    for q in bpy.context.selected_objects:q.select_set(False)
    bpy.context.view_layer.objects.active=o;o.select_set(True)
    s=o.modifiers.new('s','SMOOTH');s.iterations=2;s.factor=.4;bpy.ops.object.modifier_apply(modifier='s')
    m=o.modifiers.new('d','DECIMATE');m.ratio=min(1,tris/len(t));bpy.ops.object.modifier_apply(modifier='d')
    me=o.data;me.calc_loop_triangles()
    V=np.array([q.co[:] for q in me.vertices]);N=np.array([q.normal[:] for q in me.vertices]);F=[tuple(q.vertices) for q in me.polygons]
    bpy.data.objects.remove(o);return V,N,F

def occlusion(V,N,f):
    # How much the shape closes over itself a little way out along the normal.
    o=np.zeros(len(V))
    for r in(.05,.12,.25):o+=np.clip((r-f(V+N*r))/r,0,1)/3
    return 1-.75*o
def coat(P,N,shade):
    x,y,z=P.T;w=.5+.5*np.sin(x*23+z*17+2*np.sin(y*11))*np.sin(y*19+z*13);f=.5+.5*np.sin(x*140+z*90)*np.sin(y*120+z*70)
    c=np.tile(H('74502f'),(len(P),1));c=mix(c,H('94704a'),st(.3,.95,w)*.45);c=mix(c,H('553a26'),st(.2,.95,N[:,1])*.45)
    c=mix(c,H('a08462'),st(.2,.95,-N[:,1])*.45*(y>.9))
    leg=(y<1.0)*1.;c=mix(c,H('17100e'),st(.86,.56,y)*leg)
    # One white sock and a blaze.
    sock=st(.36,.31,y+.02*w)*(x>0)*(z>0);c=mix(c,H('b9ab98'),sock)
    m=st(1.92,1.76,y)*(z<-1.35);c=mix(c,H('2a1c18'),m*.9)
    blaze=st(.034,.018,np.abs(x+.006*np.sin(y*30)))*st(1.8,1.9,y)*st(2.2,2.1,y)*(z<-1.24)*st(-.2,.0,N[:,1]-N[:,2]*.6);c=mix(c,H('cfc4b2'),blaze)
    ear=(y>2.27);c=mix(c,H('2a1711'),ear*st(2.28,2.4,y)*.8)
    nos=st(.03,.016,np.linalg.norm(np.stack([(np.abs(x)-.055),(y-1.765)*.7,z+1.694],-1),axis=1));c=mix(c,H('0c0706'),nos)
    c=c*(.86+.2*f)[:,None];return c*(shade**1.15)[:,None]

def ribbon(V,F,C,path,width,normal,color,thick=.006,taper=True):
    # A lock of hair or a strap: a flat tube along a path.
    path=np.array(path);n=len(path);base=len(V)
    for i in range(n):
        d=path[min(i+1,n-1)]-path[max(i-1,0)];d=d/np.linalg.norm(d);nn=np.array(normal[i] if np.ndim(normal)>1 else normal,float)
        nn=nn-d*(nn@d);nn/=max(1e-6,np.linalg.norm(nn));side=np.cross(d,nn)
        t=i/(n-1);w=width*((1-.92*t**2.2)*(.62+.38*st(0,.25,np.array(t))) if taper else 1);h=thick*(1-.6*t if taper else 1)
        for a,b in((-1,0),(0,1),(1,0),(0,-1)):
            V.append(path[i]+side*a*w+nn*b*h);C.append(color*(1. if taper is False else (.75+.5*t)) *(1.12 if b==1 else .85))
    for i in range(n-1):
        for k in range(4):
            a=base+i*4+k;b=base+i*4+(k+1)%4;F.append((a,b,b+4,a+4))
def hair():
    V=[];F=[];C=[];tags=[]
    crest=lambda t:np.array([0,1.63+.66*t-.05*np.sin(t*3.14),-.5-.6*t-.02*np.sin(t*3.14)])
    for row in range(3):
        for i in range(34):
            t=np.clip((i+.5*(row%2)+rng.uniform(-.3,.3))/33,0,1);p=crest(t)
            s=1 if row<2 or rng.random()<.5 else -1
            q=np.array([[0,p[1],p[2]]]);
            L=rng.uniform(.27,.4)*(1-.25*t)*(1.05-.12*row);out=.07+.022*row
            path=[p+(s*.0,.012+.01*row,0)]
            for k in range(1,7):
                u=k/6;y=p[1]+.045*np.sin(u*2.4)*(u<.6)-L*u**1.25;zz=p[2]+.035*u+.02*np.sin(u*5+i)
                x=s*(out*min(1,u*2.6)+.012*np.sin(u*6+i*1.7))
                pt=np.array([x,y,zz]);
                for _ in range(6):
                    dd=whole(pt[None])[0]
                    if dd<.012:pt[0]+=s*(.012-dd+.002)
                path.append(pt)
            ribbon(V,F,C,path,rng.uniform(.022,.034),(s,.3,0),H(['1a100c','24160f','120b09'][rng.integers(3)]))
    # The forelock falls between the eyes.
    for i in range(9):
        a=(i-4)*.011;path=[np.array([a*.6,2.27,-1.14])]
        for k in range(1,6):
            u=k/5;pt=np.array([a*(1+1.6*u),2.285-.26*u-.03*u*u,-1.2-.17*u])
            for _ in range(6):
                dd=whole(pt[None])[0]
                if dd<.012:pt[2]-=.014-dd
            path.append(pt)
        ribbon(V,F,C,path,.017,(0,.4,-1),H('1c110d'))
    n=len(V)
    for i in range(64):
        a=rng.uniform(0,6.28);r=np.sqrt(rng.random());L=rng.uniform(.8,1.08)*(1-.16*r);path=[]
        for k in range(9):
            u=k/8;w=.02+.085*np.sin(min(1,u*1.5)*1.57)*(1-.35*u)
            path.append(np.array([np.cos(a)*r*w*.8+.01*np.sin(u*7+i),1.53+.04*np.sin(u*3.1)-L*u**1.35,.93+.23*np.sin(min(1,u*1.7)*1.5)-.05*u+np.sin(a)*r*w]))
        ribbon(V,F,C,path,rng.uniform(.019,.03),(np.cos(a),0,np.sin(a)),H(['1a100c','271811','120b09'][rng.integers(3)]),.008)
    V=np.array(V);C=np.array(C);W=weights(V)
    tail=np.arange(len(V))>=n
    for k in NAMES:W[k]=np.where(tail,0,W[k])
    y=V[:,1];a=st(1.36,1.12,y);b=st(1.0,.76,y);W['tail']=np.where(tail,1-a,0);W['tail2']=np.where(tail,a*(1-b),0);W['tail3']=np.where(tail,a*b,0)
    emit('Hair',V,F,C,W,rough=np.full(len(V),.55))

def push(pt,way,gap):
    # March a point outward from inside the body until it lies on the coat.
    pt=np.array(pt,float);way=np.array(way,float);way/=np.linalg.norm(way);t=0
    for _ in range(90):
        d=whole((pt+way*t)[None])[0]
        if d>gap:break
        t+=max(.004,(gap-d)*.7)
    return pt+way*t
class Kit:
    def __init__(s):s.V=[];s.F=[];s.C=[];s.R=[]
    def grid(s,fn,nu,nv,color,close=False,rough=.8,thick=0.,around=None):
        b=len(s.V);first=len(s.F)
        for i in range(nu):
            for j in range(nv):
                p,c=fn(i/(nu-1),j/((nv) if close else (nv-1)));s.V.append(p);s.C.append(color*c);s.R.append(rough)
        for i in range(nu-1):
            for j in range(nv if close else nv-1):
                k=(j+1)%nv;s.F.append((b+i*nv+j,b+i*nv+k,b+(i+1)*nv+k,b+(i+1)*nv+j))
        # Leather and cloth show their outer side, away from the trunk.
        out=0
        for f in s.F[first:]:
            q=np.array([s.V[i] for i in f]);c=q.mean(0);w=c-around if around is not None else c*(1,1,0)-(0,1.2,0);out+=np.sign(np.cross(q[2]-q[0],q[3]-q[1])@w)
        if out<0:s.F[first:]=[f[::-1] for f in s.F[first:]]
    def strap(s,path,width,normals,color,thick=.006,rough=.6):
        n=len(s.V);ribbon(s.V,s.F,s.C,path,width,np.array(normals),color,thick,False);s.R+=[rough]*(len(s.V)-n)
    def solid(s,f,lo,hi,h,tris,paint,rough=.7):
        V,N,F=mesh_of(f,lo,hi,h,tris);b=len(s.V);c=paint(V,N);s.V+=list(V);s.C+=list(c);s.R+=[rough]*len(V);s.F+=[tuple(b+i for i in q) for q in F]
    def done(s,name,W=None):
        V=np.array(s.V);emit(name,V,s.F,np.array(s.C),weights(V) if W is None else W(V),rough=np.array(s.R))
LEATHER=H('4b3323');DARK=H('2a1810');IRON=H('8d8578');GOLD=H('b08a4c')
def ring(z0,cy,gap,a0,a1,n,lean=0.):
    # Points round the trunk in a plane across it, angle 0 on top.
    P=[];N=[]
    for i in range(n):
        a=a0+(a1-a0)*i/(n-1);w=np.array([np.sin(a),np.cos(a),0]);p=push((0,cy,z0),w,gap);p[2]+=lean*(p[1]-cy);P.append(p);N.append(w)
    return P,N
def trunk_only(V):
    # Leather follows the trunk, never the legs moving under it.
    W=weights(V);z=V[:,2];up=W['neck']+W['neck2']+W['head'];up=np.where(V[:,1]<1.2,0,up);fr=st(.0,-.26,z);bk=st(.18,.44,z)
    for k in NAMES:
        if k not in('neck','neck2','head'):W[k]=0*z
        else:W[k]=np.where(V[:,1]<1.2,0,W[k])
    W['chest']=(1-up)*fr;W['hips']=(1-up)*bk;W['spine']=(1-up)*(1-fr-bk).clip(0);return W
def bridle(k):
    # Bands that lie on the head, each in a plane across it.
    def loop(c,axis,up,gap,w,col,n=26,a0=0,a1=2*np.pi):
        axis=np.array(axis,float);axis/=np.linalg.norm(axis);u=np.array(up,float);u-=axis*(u@axis);u/=np.linalg.norm(u);v=np.cross(axis,u)
        P=[];N=[]
        for i in range(n):
            a=a0+(a1-a0)*i/(n-1);d=u*np.cos(a)+v*np.sin(a);P.append(push(c,d,gap));N.append(d)
        k.strap(P,w,N,col)
    down=(0,-.72,-.69)
    loop((0,1.87,-1.46),down,(0,1,-1),.004,.016,DARK)
    loop((0,2.12,-1.21),(0,-.35,-1.),(0,1,0),.004,.013,DARK)
    for s in(-1,1):
        a=push((0,2.16,-1.2),(s,.15,0),.004);b=push((0,1.98,-1.36),(s,-.1,0),.004);c=push((0,1.86,-1.47),(s,0,0),.004);d=push((0,1.72,-1.60),(s,0,0),.004)
        k.strap([a,b,c,d],.012,[(s,0,0)]*4,DARK)
        q=np.array(d);k.solid(lambda p,q=q:np.abs(np.linalg.norm((p-q)[...,1:],axis=-1)-.03)+np.abs(p[...,0]-q[0])-.009,q-.05,q+.05,.006,180,lambda V,N:np.tile(IRON,(len(V),1)),.35)
        yield s,d
def tack():
    # Loose: reins and stirrups while nobody rides. With a rider steed.gd draws
    # them where hands and feet are.
    k=Kit();loose=Kit();blanket=Kit()
    for s,d in list(bridle(k)):
        # Reins, resting low on the neck before the saddle.
        a=np.array(d);P=[a]
        for i in range(1,11):
            t=i/10;q=a*(1-t)+np.array((s*.03,1.84,-.42))*t;q[1]-=.14*np.sin(np.pi*t);q[0]=s*max(abs(q[0]),.06)
            dd=whole(q[None])[0]
            for _ in range(20):
                if whole(q[None])[0]>.014:break
                q[0]+=s*.01
            P.append(q)
        loose.strap(P,.009,[(s,.2,0)]*11,DARK,.004)
    # Blanket under the saddle.
    def cloth(u,v):
        z=-.42+.8*u;a=-1.72+3.44*v;w=np.array([np.sin(a),np.cos(a),0]);p=push((0,1.25,z),w,.014+.004*np.sin(z*40)*abs(np.sin(a)))
        edge=min(u,1-u,v,1-v);tone=np.array((1.5,1.15,.6)) if .02<edge<.055 else np.ones(3);return p,tone*(.85+.25*np.sin(z*90)*.3+.12*np.cos(a))
    blanket.grid(cloth,26,30,H('4a1d20'),rough=.95)
    def hem(u,v):
        p,c=cloth(u,v);q=np.array(p);d=np.array([p[0],p[1]-1.25,0]);d/=np.linalg.norm(d);return p-d*.012,c*.5
    # Saddle: a deep seat between pommel and cantle, with flaps.
    y0=push((0,1.3,-.05),(0,1,0),0)[1]
    def seat(p):
        x,y,z=p[...,0],p[...,1],p[...,2]
        line=y0+.075+.55*(z+.02)**2+.0*x
        d=np.maximum(np.abs(y-line+.75*x*x)-.042,np.sqrt((x/.2)**2+((z+.02)/.3)**2)*.2-.2)
        d=smin(d,chain(p,[(-.15,y0+.02,-.27,.03),(-.07,y0+.15,-.29,.035),(0,y0+.2,-.3,.04),(.07,y0+.15,-.29,.035),(.15,y0+.02,-.27,.03)],.04),.05)
        d=smin(d,chain(p,[(-.19,y0+.03,.24,.032),(-.12,y0+.15,.28,.036),(0,y0+.19,.3,.038),(.12,y0+.15,.28,.036),(.19,y0+.03,.24,.032)],.05),.06)
        d=smin(d,ball(p,(0,y0+.24,-.32),(.032,.045,.032)),.02)
        return d
    def leather(V,N):
        w=.5+.5*np.sin(V[:,0]*60)*np.sin(V[:,2]*50);c=np.tile(LEATHER,(len(V),1));c=mix(c,H('745038'),st(.5,1,N[:,1])*.6+.12*w);return mix(c,DARK,st(.1,-.7,N[:,1])*.8)
    k.solid(seat,(-.27,y0-.13,-.4),(.27,y0+.34,.42),.014,2600,leather,.45)
    for s in(-1,1):
        def flap(u,v,s=s):
            a=s*(.42+1.02*u);z=-.03+(v-.5)*(.4-.12*np.sin(u*2.6))-.08*u;w=np.array([np.sin(a),np.cos(a),0]);e=min(v,1-v,1-u);return push((0,1.25,z),w,.03+.006*(e>.06)),1.25 if e<.05 else .95+.1*np.sin(v*9+u*5)
        k.grid(flap,12,10,LEATHER,rough=.5)
        # Stirrup leather and iron.
        top=push((0,1.25,-.1),(s,.12,0),.045);foot=np.array((s*.455,.93,-.13))
        loose.strap([top,top*.5+foot*.5+(s*.02,0,0),foot+(0,.12,0)],.018,[(s,0,0)]*3,DARK)
        loose.strap([foot+(0,.13,0),foot+(0,.08,-.055),foot+(0,0,-.062),foot+(0,-.012,0),foot+(0,0,.062),foot+(0,.08,.055),foot+(0,.13,0)],.02,[(0,1,0),(0,.4,-1),(0,-.4,-1),(0,-1,0),(0,-.4,1),(0,.4,1),(0,1,0)],IRON,.008,.35)
        # Saddle bag behind the leg, with its lid and buckle.
        c=np.array((s*.375,1.27,.47))
        def bag(p,c=c,s=s):
            q=np.abs(p-c)-np.array((.05,.125,.135));return np.linalg.norm(np.maximum(q,0),axis=-1)+np.minimum(q.max(-1),0)-.035
        def hide(V,N,c=c):
            t=np.tile(H('5a3821'),(len(V),1));lid=(V[:,1]>c[1]+.02)*1.;t=mix(t,H('3f2415'),lid*.75);return t*(.8+.3*(.5+.5*np.sin(V[:,1]*44)*np.sin(V[:,2]*51)))[:,None]
        k.solid(bag,c-(.11,.19,.2),c+(.11,.19,.2),.016,620,hide,.6)
        for dz in(-.07,.07):k.strap([c+(s*.088,.12,dz),c+(s*.094,0,dz),c+(s*.088,-.09,dz)],.013,[(s,0,0)]*3,DARK)
    # Bed roll behind the cantle.
    yb=push((0,1.3,.46),(0,1,0),0)[1]+.1
    k.solid(lambda p:smax(np.linalg.norm((p-(0,yb,.47))[...,1:],axis=-1)-.095-.006*np.sin(np.arctan2(p[...,1]-yb,p[...,2]-.47)*9),np.abs(p[...,0])-.29,.02),(-.33,yb-.13,.33),(.33,yb+.13,.61),.015,900,lambda V,N:mix(np.tile(H('6d6250'),(len(V),1)),H('3a332a'),.5+.5*np.sin(np.arctan2(V[:,1]-yb,V[:,2]-.47)*3+np.linalg.norm(V[:,1:]-(yb,.47),axis=1)*120)*(np.abs(V[:,0])>.26)),.95)
    for x in(-.17,.17):
        k.strap([np.array((x,yb+.1*np.cos(a),.47+.1*np.sin(a))) for a in np.linspace(0,2*np.pi,13)],.013,[(0,np.cos(a),np.sin(a)) for a in np.linspace(0,2*np.pi,13)],DARK)
    P,N=ring(-.2,1.2,.022,1.35,2*np.pi-1.35,24);k.strap(P,.036,N,DARK)
    chestband(k,.02,DARK);k.done('Saddle',trunk_only);blanket.done('Cloth',trunk_only);loose.done('Loose')
def chestband(k,w,col):
    P=[];N=[]
    for i in range(25):
        a=-1.62+3.24*i/24;d=np.array([np.sin(a),0,-np.cos(a)]);p=push((0,1.26,-.42),d,.008);P.append(p);N.append(d)
    k.strap(P,w,N,col)
def harness():
    k=Kit()
    list(bridle(k))
    # Padded collar round the root of the neck, with wooden hames.
    P=[];N=[];ax=np.array((0,.42,-.9));ax/=np.linalg.norm(ax);u=np.array((0,.9,.42));u/=np.linalg.norm(u)
    for i in range(33):
        a=2*np.pi*i/32;d=u*np.cos(a)+np.array((1.,0,0))*np.sin(a);P.append(push((0,1.42,-.66),d,.03));N.append(d)
    def pad(p):
        d=None
        for a,b in zip(P,P[1:]):
            e=cone(p,a,b,.05,.05);d=e if d is None else smin(d,e,.03)
        return d
    Q=np.array(P);k.solid(pad,Q.min(0)-.08,Q.max(0)+.08,.018,1500,lambda V,N:np.tile(H('3a2417'),(len(V),1))*(.8+.35*(.5+.5*np.sin(V[:,1]*70)))[:,None],.7)
    hame=[p+n*.055 for p,n in zip(P,N)]
    k.strap(hame[2:15],.02,N[2:15],H('7a5a3a'),.016);k.strap(hame[18:31],.02,N[18:31],H('7a5a3a'),.016)
    P,N=ring(-.12,1.2,.012,0,2*np.pi,34);k.strap(P,.04,N,DARK)
    # Traces run along the flanks to the shafts.
    for s in(-1,1):
        T=[push((0,1.2,z),(s,-.05,0),.016) for z in np.linspace(-.52,.62,12)];k.strap(T,.022,[(s,0,0)]*12,DARK)
        E=[push((0,1.35,z),(s*.55,1,0),.012) for z in np.linspace(-.1,.8,9)];k.strap(E,.016,[(s*.55,1,0)]*9,DARK)
        k.strap([push((0,1.2,.55),np.array((np.sin(a),np.cos(a),0)),.012) for a in np.linspace(0,s*1.62,10)],.016,[(np.sin(a),np.cos(a),0) for a in np.linspace(0,s*1.62,10)],DARK)
    k.done('Harness',trunk_only)

def armature():
    d=bpy.data.armatures.new('Rig');o=bpy.data.objects.new('Rig',d);bpy.context.scene.collection.objects.link(o);bpy.context.view_layer.objects.active=o;o.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    for n in NAMES:
        x,y,z=J[n][0];b=d.edit_bones.new(n);b.head=(x,-z,y);b.tail=(x,-z,y+.1);b.roll=0
        if J[n][1]:b.parent=d.edit_bones[J[n][1]]
    bpy.ops.object.mode_set(mode='OBJECT');return o
if __name__=='__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True);rig=armature()
    V,N,F=mesh_of(whole,(-.46,.05,-1.8),(.46,2.5,1.12),.0165,11500)
    emit('Horse',V,F,coat(V,N,occlusion(V,N,whole)),weights(V),rough=np.full(len(V),.62))
    HV=[];HF=[];HC=[];HW=[]
    for s,m in((-1,'l'),(1,'r')):
        for back in(0,1):
            v,n,f=mesh_of(lambda p:hoof(p,s,back),(s*.18-.12,-.02,(.55 if back else -.66)),(s*.18+.12,.16,(.8 if back else -.4)),.009,260)
            b=sum(map(len,HV));HF+=[tuple(b+i for i in q) for q in f];HV.append(v);HC.append(mix(np.tile(H('2b241f'),(len(v),1)),H('54483c'),st(.02,.1,v[:,1])*.8));HW+=[('heel_' if back else 'fetlock_')+m]*len(v)
    v=np.concatenate(HV);HW=np.array(HW);emit('Hooves',v,HF,np.concatenate(HC),{k:(HW==k)*1. for k in NAMES},rough=np.full(len(v),.4))
    EV=[];EF=[];EC=[]
    for s in(-1,1):
        v,n,f=mesh_of(lambda p:ball(p,(s*.079,2.13,-1.318),(.024,.024,.024)),(s*.079-.04,2.08,-1.37),(s*.079+.04,2.18,-1.27),.006,160);b=sum(map(len,EV));EF+=[tuple(b+i for i in q) for q in f];EV.append(v);EC.append(np.tile(H('160c08'),(len(v),1)))
    v=np.concatenate(EV);emit('Eyes',v,EF,np.concatenate(EC),weights(v,'head'),rough=np.full(len(v),.08))
    hair();tack();harness()
    bpy.ops.export_scene.gltf(filepath=OUT,export_format='GLB',export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_materials='PLACEHOLDER',export_animations=False)
    if 'blend' in sys.argv:bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/horse.blend')
