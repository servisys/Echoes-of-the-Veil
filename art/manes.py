# Hair modelled in locks: python manes.py <heads.json.npz of the man> <of the woman> <manes.json> <people> [folder of the pictures]
# A lock is a solid thing: it has a back that curves, a thickness, a root and
# a tip, and hides what is behind it. No clouds of thin strips. Each sculpted
# people has the hair of its own (STYLES), grown on its own skull. The same
# mesh carries rings and beads: the green of the vertex colour says iron.
import bpy,sys,json,base64,math,time,os
import numpy as np
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
from PIL import Image
MAN,WOMAN,OUT=sys.argv[1:4];WHO=[int(i) for i in sys.argv[4].split(',')];IMAGES=sys.argv[5] if len(sys.argv)>5 else None
unit=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-12)
def sm(a,b,x):x=np.clip((x-a)/(b-a),0,1);return x*x*(3-2*x)
class Skull:
    def __init__(s,file,i,sex):
        d=np.load(file);s.p=d['p%d_%d'%(i,sex)];s.q=d['q'];s.n=d['n%d_%d'%(i,sex)];s.tree=BVHTree.FromPolygons([V(c) for c in s.p],[tuple(int(x) for x in f) for f in s.q]);s.mid=np.array([0,-.035,1.655]);s.sex=sex
    def lay(s,q,gap):
        """A point pushed out until it lies that far from the skin."""
        h=s.tree.find_nearest(V(q));o=np.array(h[0]);n=np.array(h[1]);r=unit(o-s.mid)
        if n@r<0:n=-n
        n=unit(n+r*.35);d=(q-o)@n
        if d<gap:q=o+n*gap
        return q,n
    def on(s,way,gap=0.):
        """Where a line from the middle of the head comes out."""
        d=unit(np.array(way,float));h=s.tree.ray_cast(V(s.mid+d*.25),V(-d));o=np.array(h[0]);return o+d*gap,d
class Hair:
    def __init__(s,seed=1):s.p=[];s.n=[];s.uv=[];s.c=[];s.t=[];s.rng=np.random.default_rng(seed)
    def lock(s,P,N,w,thick,shade=1.,prof=None,across=5,tip=.10):
        """P the line, N where its back looks, w how wide, thick how high the back is."""
        P=np.array(P,float);N=np.array(N,float);m=len(P);D=unit(np.gradient(P,axis=0));S=unit(np.cross(D,N));U=unit(np.cross(S,D));U*=np.sign((U*N).sum(1,keepdims=True)+1e-9);b=len(s.p);col=s.rng.integers(4);t=np.linspace(0,1,m)
        k=(prof(t) if prof else (.72+.28*sm(0,.25,t))*(1-(1-tip)*sm(.45,1.,t)**1.3))
        for i in range(m):
            for e in np.linspace(-1,1,across):
                h=(1-abs(e)**2.2)-.35*abs(e)**3;s.p.append(P[i]+S[i]*e*w*k[i]*.5+U[i]*thick*k[i]**.7*h);s.n.append(unit(U[i]+S[i]*e*.95));s.uv.append(((col+.5+e*.48)/4,t[i]));s.c.append((shade,1.))
        for i in range(m-1):
            for j in range(across-1):
                q=b+i*across+j;s.t+=[(q,q+1,q+across),(q+1,q+across+1,q+across)]
    def ring(s,c,axis,r,h,n=14,squash=1.,face=None):
        """A band of iron round a tail or a braid."""
        z=unit(np.array(axis,float));x=unit(np.cross(z,face if face is not None else [0,1,.1]));y=np.cross(z,x);b=len(s.p)
        rows=[(-h,r*.93),(-h*.92,r*1.06),(-h*.25,r*1.12),(h*.25,r*1.12),(h*.92,r*1.06),(h,r*.93)]
        for o,q in rows:
            for a in range(n):
                g=a/n*2*np.pi;d=x*np.cos(g)+y*np.sin(g)*squash;s.p.append(np.array(c)+z*o+d*q);s.n.append(unit(d+z*(.8*np.sign(o) if abs(o)>h*.5 else 0)));s.uv.append((a/n*.25,(o/h+1)/2));s.c.append((.95,0.))
        for i in range(5):
            for a in range(n):
                p,q_=b+i*n+a,b+i*n+(a+1)%n;s.t+=[(p,q_,p+n),(q_,q_+n,p+n)]
    def braid(s,P,N,w,turns,thin=.55,shade=1.,flat=.62):
        """Three strands that pass over each other along a line."""
        P=np.array(P,float);N=np.array(N,float);m=len(P);D=unit(np.gradient(P,axis=0));S=unit(np.cross(D,N));U=unit(np.cross(S,D));U*=np.sign((U*N).sum(1,keepdims=True)+1e-9);t=np.linspace(0,1,m);k=w*(1-(1-thin)*t)
        for h in range(3):
            a=t*2*np.pi*turns+h*2*np.pi/3;x=np.sin(a)*.62;y=np.sin(2*a)*.36;C=P+S*(x*k)[:,None]+U*((y+.4)*k*flat)[:,None];d=unit(np.gradient(C,axis=0));u=unit(U+S*(x*.9)[:,None]);b=len(s.p);sd=unit(np.cross(d,u));col=s.rng.integers(4)
            for i in range(m):
                e_=max(.25,math.sin(min(1.,(1-t[i])*9)*math.pi/2))
                for g in range(4):
                    v=(g/3-.5)*math.pi*1.25;o=sd[i]*math.sin(v)*k[i]*.52*e_+u[i]*(math.cos(v)-.25)*k[i]*.46*e_;s.p.append(C[i]+o);s.n.append(unit(sd[i]*math.sin(v)+u[i]*math.cos(v)));s.uv.append(((col+.5+(g/3-.5)*.92)/4,(t[i]*turns*1.2)%.72 if False else .1+.6*abs((t[i]*turns*.9)%2-1)));s.c.append((shade*(.80+.24*math.cos(v)*(.5+.5*math.sin(2*a[i]))),1.))
            for i in range(m-1):
                for g in range(3):
                    q=b+i*4+g;s.t+=[(q,q+1,q+4),(q+1,q+5,q+4)]
    def close(s,skull,rays=40,far=.045):
        """Shade between the locks, and every face turned to its normal."""
        p=np.array(s.p);n=unit(np.array(s.n));t=np.array(s.t);f=np.cross(p[t[:,1]]-p[t[:,0]],p[t[:,2]]-p[t[:,0]]);b=(f*n[t].sum(1)).sum(1)>0;t[b]=t[b][:,[0,2,1]];tree=BVHTree.FromPolygons([V(c) for c in p],[tuple(int(x) for x in q) for q in t]);g=(np.arange(rays)+.5)/rays;ph=np.pi*(1+5**.5)*np.arange(rays);d=np.c_[np.sqrt(g)*np.cos(ph),np.sqrt(g)*np.sin(ph),np.sqrt(1-g)];sky=np.zeros(len(p))
        for i in range(len(p)):
            z=n[i];a=np.array([0,0,1.]) if abs(z[2])<.9 else np.array([1.,0,0]);x=unit(np.cross(a,z));w=d@np.array([x,np.cross(z,x),z]);o=V(p[i]+z*.0009);k=0.
            for r in w:
                h=tree.ray_cast(o,V(r),far)[3];k+=1. if h is None else (h/far)**.6
            sky[i]=k/rays
        c=np.array(s.c);s.sky=sky;shade=c[:,0]*(.30+.75*sky**1.1)
        up=lambda a:np.c_[a[:,0],a[:,2],-a[:,1]];pk=lambda x,y:base64.b64encode(np.ascontiguousarray(x,dtype=y).tobytes()).decode();st=lambda x,b:np.round(x*2**b)/2**b
        return dict(v=pk(st(up(p),16),'<f4'),n=pk(st(up(n),8),'<f4'),uv=pk(st(np.array(s.uv),12),'<f4'),i=pk(t,'<i4'),c=pk(np.clip(np.c_[shade,c[:,1],shade,np.ones(len(p))],0,2)*127,'u1'),shapes={})
def line(pts,m):
    """A smooth line through a few places."""
    pts=np.array(pts,float);n=len(pts);q=np.vstack([2*pts[0]-pts[1],pts,2*pts[-1]-pts[-2]]);out=[]
    for u in np.linspace(0,n-1-1e-9,m):
        i=int(u);f=u-i;a,b,c,d=q[i:i+4];out.append(.5*((2*b)+(c-a)*f+(2*a-5*b+4*c-d)*f*f+(3*b-a-3*c+d)*f**3))
    return np.array(out)
def over(sk,pts,m,gap,soft=2):
    """The same, lying on the head."""
    L=line(pts,m);g=gap if hasattr(gap,'__len__') else np.full(m,gap);N=[]
    for i in range(m):L[i],n=sk.lay(L[i],g[i]);N.append(n)
    for _ in range(soft):L[1:-1]=(L[:-2]+2*L[1:-1]+L[2:])/4
    return L,np.array(N)
def back(q):
    """Loose hair rests on neck and shoulders."""
    z=q[2];t=sm(1.55,1.42,z);rx=.088+.105*t;ry=.078+.050*t;x,y=q[0],q[1]+.012;e=(x/rx)**2+(y/ry)**2
    if z<1.55 and e<1:k=1/math.sqrt(max(e,1e-4));return np.array([x*k,y*k-.012,z])
    return q

# --------------------------------------------- the iron orcs: shaved at the sides
def iron(sk):
    h=Hair(4+sk.sex);r=h.rng
    if sk.sex==0:
        # a crest combed back into an iron ring, then a tail down the back
        # (every lock follows the skull, so that no light passes under it)
        lean=lambda x,a:np.array([x,math.sin(a),math.cos(a)]);END=.78;T,_=sk.on(lean(0,END),.014)
        for layer in(0,1,2):
            for x0 in np.linspace(-1,1,(9,8,6)[layer]):
                for a in((-1.02,-.48,.10) if layer==0 else ((-.92,-.25) if layer==1 else (-.80,))):
                    j=r.normal(size=3);a=a+.05*j[1];go=END-a;pts=[]
                    for u in(0.,.18,.42,.70,.90):
                        x=x0*(.34 if layer==0 else .25)*(1-u**1.6*.86)+.012*j[0]*(1-u);pts.append(sk.on(lean(x,a+go*u),.0008+(.0050+.0085*layer)*math.sin(min(1.,u*1.5+.08)*math.pi/2)*(1-.35*x0*x0))[0])
                    pts.append(T+np.array([x0*.007,-.002,.002*layer]));L=line(pts,10);N=unit(L-sk.mid+np.array([x0*.03,0,0]));h.lock(L,N,.0185+.0035*r.random(),.0046+.0016*r.random(),.80+.12*layer+.10*r.random(),prof=lambda t:(.62+.55*np.sin(np.pi*np.clip(t*.9+.05,0,1)))*(1-.45*t**3),across=4)
        ax=np.array([0,.75,.55]);h.ring(T+unit(ax)*.010,ax,.0165,.0085,face=[1,0,0])
        c=T+unit(ax)*.016
        for k in range(34):
            a=k*2.39996;rad=math.sqrt((k+.5)/34);x,y=math.cos(a)*rad,math.sin(a)*rad;long=.30+.07*r.random()-.05*rad;fan=.040+.014*r.random()
            pts=[c+np.array([x*.010,y*.004,y*.010]),c+np.array([x*.024,.030+y*.010,.014+y*.016]),c+np.array([x*fan,.058+y*.020,-.035+y*.010]),c+np.array([x*fan*1.18,.056+y*.022,-.13]),c+np.array([x*fan*1.05+.006*r.normal(),.046+y*.018,-.13-long*.32]),c+np.array([x*fan*.75+.010*r.normal(),.046+y*.012,-long-.02])]
            L=line(pts,12);w=r.random()*6.28;L[:,0]+=.0035*np.sin(np.linspace(0,7,12)+w);L=np.array([back(q) for q in L]);out=unit(np.array([x,y+.9,.25]));N=unit(np.array([out*(1-.0*t)+np.array([0,.35,0]) for t in np.linspace(0,1,12)]));h.lock(L,N,.0190+.007*r.random(),.0055,.78+.30*rad*r.random()+.08,tip=.06,across=4)
        # two war braids at the temples, closed with beads
        for s in(1,-1):
            a,_=sk.on([s*.066,-.062,.034]);m=sk.lay(np.array([s*.082,-.066,1.625]),.007)[0];pts=[a,m,np.array([s*.090,-.074,1.572]),np.array([s*.094,-.094,1.512]),np.array([s*.090,-.108,1.448]),np.array([s*.088,-.112,1.405])];L=line(pts,34);N=unit(np.c_[np.full(34,s*1.),np.full(34,-.55),np.full(34,.1)]);h.braid(L,N,.0098,7.5,.8)
            for t in(.55,.90):i=int(t*33);h.ring(L[i],L[i+1]-L[i-1],.0088-.0010*t,.0058,10)
            for k in range(5):
                q=L[-1];e=unit(np.array([math.cos(k*1.3)*.25,math.sin(k*1.3)*.25,-1.]));M=np.array([q-e*.004+e*.036*t+np.array([math.cos(k*1.3),math.sin(k*1.3),0])*.004*math.sin(t*3) for t in np.linspace(0,1,5)]);h.lock(M,np.tile(unit(np.array([s*.6+math.cos(k*1.3),-.6+math.sin(k*1.3),0])),(5,1)),.0070,.0016,.9,tip=.05,across=3)
        # the roots of the tail lie low on the nape
    else:
        # seven braids tight on the skull, gathered at the nape, long behind
        G=np.array([0,.062,1.612]);G,_=sk.lay(G,.012)
        for k,x in enumerate(np.linspace(-1,1,7)):
            e=abs(x);start,_=sk.on([x*.058,-.100+.050*e**2,.066-.026*e**1.6]);top,_=sk.on([x*.066,-.010+.006*e,.090-.052*e**1.8]);rear,_=sk.on([x*.050,.075,.030-.020*e]);L,N=over(sk,[start,top,rear,G+np.array([x*.016,0,.004-.008*e])],34,np.linspace(.0012,.0045,34),1);h.braid(L,N,.0118-.0016*e,8.5,.86,.95+.05*r.random())
        ax=np.array([0,.55,-.75]);h.ring(G+unit(ax)*.010,ax,.0215,.0080,16,.72,[1,0,0])
        for k in range(8):
            a=(k+.5)/8*2-1;d=(.012 if k%2 else -.002);c=G+unit(ax)*.014+np.array([a*.014,d*.6,0]);long=.215+.055*r.random();pts=[c,c+np.array([a*.012,.020+d,-.030]),c+np.array([a*.034,.034+d,-.085]),c+np.array([a*.048+.004*r.normal(),.034+d,-.085-long*.45]),c+np.array([a*.052+.007*r.normal(),.030+d,-.085-long])];L=np.array([back(q) for q in line(pts,22)]);N=unit(np.c_[np.full(22,a*.7),np.full(22,1.),np.full(22,.1)]);h.braid(L,N,.0100+.0012*r.random(),7.5,.72,.90+.15*r.random())
            i=int((.62+.2*r.random())*21);h.ring(L[i],L[i+1]-L[i-1],.0082,.0060,10)
            q=L[-1]
            for j in range(4):
                b_=j*1.57;M=np.array([q+np.array([math.cos(b_)*.004*math.sin(t*3),math.sin(b_)*.004*math.sin(t*3),.003-.036*t]) for t in np.linspace(0,1,5)]);h.lock(M,np.tile(unit(np.array([math.cos(b_),math.sin(b_)+.3,0])),(5,1)),.0075,.0016,.9,tip=.05,across=3)
    return h
STYLES={8:iron}
if __name__=='__main__':
    styles={}
    for i in WHO:
        for sex,f in((0,MAN),(1,WOMAN)):
            t0=time.time();h=STYLES[i](Skull(f,i,sex));styles['own%d%d'%(i,sex)]=h.close(None);print('INFO:x hair',i,sex,len(h.p),len(h.t),'%.1fs'%(time.time()-t0))
    json.dump(dict(some=True,heads={},styles=styles),open(OUT,'w'))
    if IMAGES:
        # Four bundles of single hairs, closed: light, dark, and a frayed end.
        W,H=512,512;rng=np.random.default_rng(3);tone=np.zeros((H,W));al=np.ones((H,W));y=np.arange(H)/H
        for c in range(4):
            x=np.arange(W//4);base=np.zeros((H,W//4))+.30
            for k in range(150):
                x0=rng.random()*(W//4);wd=.8+2.6*rng.random()**2;amp=2.5*rng.random();ph=rng.random()*6.28;path=x0+amp*np.sin(y*(2+3*rng.random())+ph)+(W/8-x0)*.10*y;hgt=.38+.62*rng.random();d=np.abs(x[None]-path[:,None])/wd;m=np.clip(1-d,0,1)**.7*hgt*(.86+.14*np.sin(y*9+ph))[:,None];base=np.maximum(base,m)
            e=np.abs(x/(W//4-1)-.5)*2;base*=(1-.42*sm(.55,1.,e))[None];tone[:,c*W//4:(c+1)*W//4]=base
            stop=1.02-.20*np.interp(x,np.arange(0,W//4+8,8),rng.random(W//4//8+1)[:len(np.arange(0,W//4+8,8))] if False else rng.random(len(np.arange(0,W//4+8,8))))-.10*e**2;al[:,c*W//4:(c+1)*W//4]=np.clip((stop[None]-y[:,None])*60,0,1)
        Image.fromarray(np.dstack([np.clip(tone,0,1)*255]*3+[al*255]).astype('u1')).save(IMAGES+'locks.webp',quality=88,method=6,exact=True)
