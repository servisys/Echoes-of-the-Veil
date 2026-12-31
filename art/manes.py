# Hair modelled in locks: python manes.py <folder of h<people><sex>.json.npz> - <manes.json> <people> [folder of the pictures]
# A lock is a solid thing: it has a back that curves, a thickness, a root and
# a tip, and hides what is behind it. No clouds of thin strips. Each sculpted
# people has the hair of its own (STYLES), grown on its own skull. The same
# mesh carries rings and beads: the green of the vertex colour says iron.
import bpy,sys,json,base64,math,time,os
import numpy as np
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
from PIL import Image
FOLDER,_same,OUT=sys.argv[1:4];WHO=[int(i) for i in sys.argv[4].split(',')];IMAGES=sys.argv[5] if len(sys.argv)>5 else None
unit=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-12)
def sm(a,b,x):x=np.clip((x-a)/(b-a),0,1);return x*x*(3-2*x)
class Skull:
    def __init__(s,file,i,sex):
        d=np.load(file);s.p=d['p%d_%d'%(i,sex)] if i>=0 else d['b%d'%sex];s.q=d['q'];s.n=d['n%d_%d'%(max(i,0),sex)];s.tree=BVHTree.FromPolygons([V(c) for c in s.p],[tuple(int(x) for x in f) for f in s.q]);s.mid=np.array([0,-.035,1.655]);s.sex=sex;s.i=i
        # Ears do not lift the hair: they count as flat as the temple.
        r=np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)),'head_layout.npz'))['p'];e=(abs(r[:,0])>.0735)&(r[:,1]>-.075)&(r[:,1]<.03)&(r[:,2]>1.55)&(r[:,2]<1.67);q=s.p.copy();q[e,0]=np.sign(r[e,0])*np.minimum(abs(q[e,0]),np.quantile(abs(s.p[~e][:,0][(r[~e][:,2]>1.60)&(r[~e][:,2]<1.67)]),.97));q[e,1]=np.clip(q[e,1],-.075,.03);s.bare=BVHTree.FromPolygons([V(c) for c in q],[tuple(int(x) for x in f) for f in s.q])
    def lay(s,q,gap):
        """A point pushed out until it lies that far from the skin."""
        h=s.tree.find_nearest(V(q));o=np.array(h[0]);n=np.array(h[1]);r=unit(o-s.mid)
        if n@r<0:n=-n
        n=unit(n+r*.35);d=(q-o)@n
        if d<gap:q=o+n*gap
        return q,n
    def on(s,way,gap=0.,ears=True):
        """Where a line from the middle of the head comes out."""
        d=unit(np.array(way,float));h=(s.tree if ears else s.bare).ray_cast(V(s.mid+d*.30),V(-d));o=np.array(h[0]);return o+d*gap,d
class Hair:
    def __init__(s,seed=1):s.p=[];s.n=[];s.uv=[];s.c=[];s.t=[];s.rng=np.random.default_rng(seed)
    def lock(s,P,N,w,thick,shade=1.,prof=None,across=5,tip=.10,bare=0.):
        """P the line, N where its back looks, w how wide, thick how high the back is,
        bare how much of it lies on the skin and grows thin there."""
        P=np.array(P,float);N=np.array(N,float);m=len(P);D=unit(np.gradient(P,axis=0));S=unit(np.cross(D,N));U=unit(np.cross(S,D));U*=np.sign((U*N).sum(1,keepdims=True)+1e-9);b=len(s.p);col=s.rng.integers(4);t=np.linspace(0,1,m)
        soft=s.near(P[0]);k=(prof(t) if prof else (.72+.28*sm(0,.25,t))*(1-(1-tip)*sm(.45,1.,t)**1.3))*(.50+.50*sm(0,.30,t) if soft else 1.)
        for i in range(m):
            for e in np.linspace(-1,1,across):
                h=(1-abs(e)**2.2)-.35*abs(e)**3;s.p.append(P[i]+S[i]*e*w*k[i]*.5+U[i]*thick*k[i]**.7*h);s.n.append(unit(U[i]+S[i]*e*.95));s.uv.append(((col+.5+e*.48)/4,t[i]*.95));s.c.append((shade*(float(.74+.26*sm(0,.3,t[i])) if soft else 1.),1.,float(sm(-.35*bare,bare,t[i])) if bare else 1.))
        for i in range(m-1):
            for j in range(across-1):
                q=b+i*across+j;s.t+=[(q,q+1,q+across),(q+1,q+across+1,q+across)]
    def near(s,p):
        """Whether a lock is born where the hair begins: there it is thin and dark."""
        if not getattr(s,'edge',None):return False
        d=unit(p-s.mid);return math.asin(np.clip(d[2],-1,1))-s.edge(math.atan2(d[0],-d[1]))<.13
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
        c=np.array([(*q,1.)[:3] for q in s.c]);s.sky=sky;shade=c[:,0]*(.30+.75*sky**1.1)
        up=lambda a:np.c_[a[:,0],a[:,2],-a[:,1]];pk=lambda x,y:base64.b64encode(np.ascontiguousarray(x,dtype=y).tobytes()).decode();st=lambda x,b:np.round(x*2**b)/2**b
        return dict(v=pk(st(up(p),16),'<f4'),n=pk(st(up(n),8),'<f4'),uv=pk(st(np.array(s.uv),12),'<f4'),i=pk(t,'<i4'),c=pk(np.clip(np.c_[shade,c[:,1],shade,c[:,2]],0,2)*127,'u1'),shapes={})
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
                    pts.append(T+np.array([x0*.007,-.002,.002*layer]));L=line(pts,10);N=unit(L-sk.mid+np.array([x0*.03,0,0]));h.lock(L,N,.0185+.0035*r.random(),.0046+.0016*r.random(),.80+.12*layer+.10*r.random(),bare=.13*(a<-.7),prof=lambda t:(.62+.55*np.sin(np.pi*np.clip(t*.9+.05,0,1)))*(1-.45*t**3),across=4)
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
# ------------------------------------------------- hair that covers the head
def way(az,el):return np.array([math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el)])
class Line:
    """Where the hair begins: how high, going round from the forehead (0) to
    the nape (pi). High above the ear, low behind it."""
    def __init__(s,front=.60,temple=.50,ear=.24,behind=-.10,nape=-.58,over=0):
        # over: hair that falls over the ears; the rest begins before and behind them.
        if ear<.5:temple,ear,behind,nape=(temple,ear-.17,behind-.17,nape) if over else (temple-.13,ear-.42,behind-.40,nape-.10)
        s.k=[0,.45,.85,1.13,1.45,1.95,2.5,math.pi],[front,front+.03,temple,(ear+.05 if ear<.1 and not over else temple*.5+ear*.5),ear,behind,nape*.8,nape]
    def __call__(s,az):return float(np.interp(abs(az),*s.k))
def slerp(a,b,u):
    w=math.acos(max(-1,min(1,float(a@b))));return a if w<1e-4 else (a*math.sin((1-u)*w)+b*math.sin(u*w))/math.sin(w)
def cap(h,sk,edge,shade=.62,n=44,m=10,gap=.0022,top=1.5707,full=0.):
    """Short hair on the skull itself, so that no skin shows between the locks."""
    # The first two rows lie on the skin and hold single hairs, fewer and fewer
    # (the third number of the colour, see mane.gdshader).
    b=len(h.p);h.edge=edge;h.mid=sk.mid;rows=[(-.150,.0007,0.),(-.055,.0011,.50)]+[(0. if j==0 else .045+(top-.045)*((j-1)/(m-2)),gap,1.) for j in range(m)]
    for j,(o,g,there) in enumerate(rows):
        for i in range(n+1):
            az=-math.pi+2*math.pi*i/n;e=edge(az)+(.022*math.sin(i*2.7)+.014*math.sin(i*1.3+1))*(j<3);el=e+o if j<3 else e+o*(top-e)/top;d=way(az,el);P,_=sk.on(d,g+(full*sm(.7,1.45,el) if j>1 else 0.),False);h.p.append(P);h.n.append(d);h.uv.append((abs((i/n*6)%2-1),.70*(1-max(0,j-2)/(m-1))+.02));h.c.append((shade*(.85 if j<3 else 1.),1.,there))
    for j in range(len(rows)-1):
        for i in range(n):q=b+j*(n+1)+i;h.t+=[(q,q+1,q+n+1),(q+1,q+n+2,q+n+1)]
def flow(h,sk,edge,rows,around,end,fall,vol=.010,w=.020,thick=.0045,steps=10,shade=.85,wild=.0,tip=.12,part=0.,back_=True,only=None,lift=.0,curl=0.,start=0.):
    """Locks rooted over the whole head. end(az,j): the place on the head they
    are combed to; fall(az): how far they hang below it."""
    r=h.rng
    for j in range(rows):
        f=start+(1-start)*(j/rows)**.85;n=max(3,int(round(around*math.cos(min(1.45,.25+f*1.15)))))
        for i in range(n):
            az=-math.pi+2*math.pi*(i+.5*(j%2)+.5+.35*(r.random()-.5))/n
            if only and not only(az,f):continue
            e=edge(az);el=e+(1.42-e)*f+.03*r.normal()*(j>0);d0=way(az,el);side=1. if (math.sin(az)*math.cos(el)-part)>=0 else -1.;az1,el1=end(abs(az),f);d1=way(side*az1,el1+.05*r.normal());L=[];up=max(3,int(round(steps*(.62 if fall else 1.))))
            deep=.0010+vol*(.25+.75*f)*(.85+.3*r.random());crown=.013*max(0.,1-abs(f-.55)*1.1);long=fall(abs(az),f)*(.86+.28*r.random()) if fall else 0
            for k in range(up):
                u=k/(up-1);d=slerp(d0,d1,u);g=.0008-(.0045 if f>.05 else .0012)*max(0.,1-u*5)+crown*max(0.,d[2])**2*min(1.,u*3+f)+deep*math.sin(min(1.,u*1.7+.05)*math.pi/2)+lift*math.sin(u*math.pi)**.7*(.6+.6*f);L.append(sk.on(d,g,False)[0])
            if long:
                a=L[-1];v=unit(L[-1]-L[-2]);out=np.array([side*math.sin(az1),-math.cos(az1),0]);ph=r.random()*6.28
                for k in range(1,steps-up+1):
                    u=k/(steps-up);p_=a+v*.030*(1-(1-u)**2)+np.array([0,0,-long*u])+out*(.010*u)+curl*np.array([math.cos(ph+u*9),math.sin(ph+u*9),0])*u;L.append(back(p_) if back_ else p_)
            L=np.array(L)
            if wild:L[1:]+=r.normal(size=(len(L)-1,3))*wild*np.linspace(.2,1,len(L)-1)[:,None]
            L=line(L,steps);N=unit(L-np.array([0,.0,1.0])*L*0-np.array([0,-.015,1.]) * np.array([1,1,0])-np.c_[np.zeros((steps,2)),np.minimum(L[:,2],sk.mid[2])]);ww=w*(.82+.4*r.random());h.lock(L,N,ww,thick*(.8+.5*r.random()),shade*(.86+.20*r.random())*(.88+.14*f),tip=tip,across=4,prof=lambda t,q=tip:(.42+.58*sm(0,.16,t))*(1-(1-q)*sm(.55,1.,t)**1.5))
def tie(h,c,axis,r,long,n=16,drop=None,w=.017,spread=.030,shade=.9):
    """A tail that leaves a ring: c the ring, axis where the hair points."""
    g=h.rng;ax=unit(np.array(axis,float));h.ring(c+ax*.006,ax,r,.0075,face=[1,0,0])
    for k in range(n):
        a=k*2.39996;q=math.sqrt((k+.5)/n);x,y=math.cos(a)*q,math.sin(a)*q;l=long*(.82+.3*g.random());b=c+ax*.010;pts=[b+np.array([x*r*.6,y*r*.4,y*r*.4]),b+ax*.035+np.array([x*spread*.7,y*.012,0]),b+ax*.052+np.array([x*spread,y*.016,-l*.28]),b+ax*.050+np.array([x*spread*1.1+.004*g.normal(),y*.018,-l*.64]),b+ax*.044+np.array([x*spread*.7+.007*g.normal(),y*.014,-l])];L=np.array([back(z) for z in line(pts,11)]);h.lock(L,unit(np.tile(np.array([x,y+.9,.2]),(11,1))),w*(.9+.4*g.random()),.0050,shade*(.80+.25*g.random()),tip=.07,across=4)
def plait(h,sk,pts,w,turns,m=30,rings=(),on_=False,shade=.92,tuft=True):
    L=np.array([back(q) for q in line(pts,m)]);N=unit(L-np.c_[np.zeros(m),np.full(m,-.02),L[:,2]]);h.braid(L,N,w,turns,.68,shade)
    for t in rings:i=int(t*(m-1));h.ring(L[i],L[min(m-1,i+1)]-L[i-1],w*.86,.0058,10)
    if tuft:
        q=L[-1]
        for k in range(4):
            b=k*1.57;M=np.array([q+np.array([math.cos(b)*.35*w*math.sin(t*3),math.sin(b)*.35*w*math.sin(t*3),.003-.034*t]) for t in np.linspace(0,1,5)]);h.lock(M,np.tile(unit(np.array([math.cos(b),math.sin(b)+.3,0])),(5,1)),w*.72,.0016,shade,tip=.05,across=3)
def halfelf(sk):
    """Long and combed back, two thin plaits from the temples; the ears free."""
    h=Hair(19+sk.sex);girl=sk.sex==1;edge=Line(.46 if girl else .50,.45 if girl else .56,.32,-.02,-.55);cap(h,sk,edge)
    flow(h,sk,edge,6,34,(lambda a,f:(max(a,math.pi-.62*min(a,1.45)),-.42)),lambda a,f:(.235 if girl else .135)*(1-.12*f),vol=.013 if girl else .010,w=.0215,steps=11,part=0.,lift=.004 if girl else .002)
    for s in(1,-1):
        a=sk.on(way(s*1.00,.60),.005,False)[0];b=sk.on(way(s*1.55,.46),.012,False)[0];c=sk.on(way(s*2.25,.28),.017,False)[0];e=sk.on(way(s*2.95,.10),.021,False)[0];plait(h,sk,[a,b,c,e],.0066,7,24,tuft=False)
    k=sk.on(way(math.pi,.04),.013,False)[0];h.ring(k,[0,.12,-1],.0120,.0075,face=[1,0,0]);plait(h,sk,[k,k+[0,.003,-.05],k+[0,.000,-.13 if girl else -.09]],.0085,6,20,(.9,))
    return h
def halforc(sk):
    """The man: shaved sides, the rest pulled back into a knot of iron. The
    woman: heavy ropes of hair with rings."""
    h=Hair(29+sk.sex)
    if sk.sex==0:
        edge=Line(.72,.80,.92,.80,.62);cap(h,sk,edge,.55);T,_=sk.on(way(math.pi,.62),.016,False);flow(h,sk,edge,4,30,lambda a,f:(math.pi-.10,.64),None,vol=.010,w=.0195,steps=9,shade=.88);tie(h,T,[0,.8,.45],.0165,.150,15)
        return h
    edge=Line(.50,.50,.34,.0,-.5);cap(h,sk,edge,.5);r=h.rng
    for j,(f,n) in enumerate(((.0,19),(.25,16),(.52,12),(.78,7))):
        for i in range(n):
            az=-math.pi+2*math.pi*(i+.5+.25*(r.random()-.5))/n;e=edge(az);el=e+(1.42-e)*f;s=1. if math.sin(az)>=0 else -1.;a=abs(az);d0=way(az,el);d1=way(s*max(a,math.pi-.62*min(a,1.45)),-.32);L=[sk.on(slerp(d0,d1,u),.003-.0025*max(0.,1-u*5)+.016*max(0.,slerp(d0,d1,u)[2])**2+.010*(f+.3)*math.sin(min(1,u*1.6)*math.pi/2),False)[0] for u in np.linspace(0,1,6)];l=(.12+.10*r.random())*(1.15-.3*f);q=L[-1];L+=[q+np.array([s*.006,.012,-l*.4]),q+np.array([s*.010+.004*r.normal(),.014,-l])];L=np.array([back(z) for z in line(L,13)]);N=unit(L-np.array([0,-.02,0])-np.c_[np.zeros((13,2)),np.minimum(L[:,2],1.655)])
            h.lock(L,N,.0195,.0100,.74+.22*r.random(),tip=.45,across=4,prof=lambda t,p=r.random()*6:(.35+.65*sm(0,.14,t))*(.95-.25*t)*(1+.07*np.sin(t*34+p)))
            if r.random()<.28:k=int(8+3*r.random());h.ring(L[k],L[k+1]-L[k-1],.0098,.0060,10)
    return h
def troll(sk):
    """A crest of stiff spikes from the brow to the nape, like a fan of flames;
    hers is lower and ends in plaits."""
    h=Hair(37+sk.sex);r=h.rng;girl=sk.sex==1;lean=lambda x,a:np.array([x,math.sin(a),math.cos(a)])
    for row,(n,w0) in enumerate(((15,.0),(14,.30),(14,-.30),(12,.13),(12,-.13))):
        for i in range(n):
            u=(i+.5*(row%2)+.3*r.random())/n;a=-.98+u*2.75;q=lean(w0*(.9 if row<3 else 1.),a);P,d=sk.on(q,-.002,False);big=(.100 if not girl else .070)*(.55+.65*math.sin(min(1,u*1.25+.12)*math.pi)**.8)*(.86+.3*r.random());t_=unit(np.array([0,math.cos(a),-math.sin(a)]));side=np.array([math.copysign(1,w0) if w0 else r.normal()*.4,0,0]);G=unit(d*1.05+t_*(.42+.35*u)+side*(.34 if row in(1,2) else .13))
            L=line([P,P+d*big*.30+G*big*.12,P+d*big*.42+G*big*.42,P+G*big+t_*big*.22],8);N=unit(side+np.array([0,-.35,.25])+d*.1);N=np.tile(N,(8,1));h.lock(L,N,.030 if row<3 else .024,.0085,.78+.28*r.random(),tip=.02,across=5,prof=lambda t:(.62+.45*np.sin(np.pi*np.clip(t*1.1+.06,0,1)))*(1-t**2.2)+.02)
    if girl:
        for s in(1,-1):
            for k,(a,el,l) in enumerate(((1.05,.62,.17),(1.95,.22,.21),(2.55,-.02,.24))):
                p=sk.on(way(s*a,el),.004,False)[0];q=sk.on(way(s*(a+.25),el-.35),.012,False)[0];plait(h,sk,[p,q,q+np.array([s*.010,.006,-l*.5]),q+np.array([s*.014,.004-.02*(k==0),-l])],.0096,7,24,(.55,.88))
    else:
        for s in(1,-1):
            p=sk.on(way(s*1.05,.45),.003,False)[0];q=p+np.array([s*.010,-.010,-.045]);plait(h,sk,[p,q,q+np.array([s*.006,-.008,-.060]),q+np.array([s*.004,-.012,-.115])],.0088,6,22,(.5,.86))
    return h
# ------------------------------------------------- building blocks for the rest
def roots(h,edge,rows,around,top=1.46,only=None):
    """Places over the whole scalp, from the border to the crown."""
    r=h.rng
    for j in range(rows):
        f=j/rows;n=max(3,int(round(around*math.cos(min(1.45,.20+f*1.2)))))
        for i in range(n):
            az=-math.pi+2*math.pi*(i+.5*(j%2)+.5+.5*(r.random()-.5))/n;e=edge(az);el=e+(top-e)*f+.03*r.normal()*(j>0)
            if only and not only(az,el,f):continue
            yield f,az,el,way(az,el)
def crop(h,sk,edge,comb,rows=8,around=26,long=.042,w=.017,thick=.0040,vol=.004,lift=.010,shade=.86,wild=.10,tip=.05,only=None,steps=6,sink=.0014,across=4):
    """Short hair: every lock lies over the roots of the one below it.
    comb(d,f): the way it is combed at a place."""
    r=h.rng
    for f,az,el,d0 in roots(h,edge,rows,around,only=only):
        c=np.array(comb(d0,f),float)+r.normal(size=3)*wild;c-=d0*(c@d0);l=long(d0,f) if callable(long) else long;l*=.80+.4*r.random();up=lift(d0,f) if callable(lift) else lift;c=unit(c);L=[]
        for k in range(steps):
            u=k/(steps-1);d=unit(d0+c*u*l/.105);L.append(sk.on(d,vol*(.35+.65*f)+up*u**1.6*(.7+.6*r.random()*0+.3)-sink*(1-u)**4*(2 if f>.03 else 1),False)[0])
        L=line(L,steps);h.lock(L,np.tile(d0,(steps,1)),w*(.8+.4*r.random()),thick*(.8+.5*r.random()),shade*(.82+.28*r.random())*(.86+.16*f),tip=tip,across=across,prof=lambda t,q=tip:(.45+.55*sm(0,.2,t))*(1-(1-q)*sm(.45,1.,t)**1.3))
def drop(h,sk,edge,long,rows=5,around=28,part=.0,w=.021,thick=.0048,vol=.008,wave=.0,shade=.86,steps=12,only=None,back_az=.55,tip=.10,front=.0,low=-.42,strand=1.):
    """Long hair that falls from a parting: over the ears and down behind.
    part: where the parting is, in radians from the middle. front: how far the
    hair near the face keeps in front of the shoulders."""
    r=h.rng
    for f,az,el,d0 in roots(h,edge,rows,around,1.40,only):
        x=math.sin(az)*math.cos(el);side=1. if x>=part*math.cos(el) else -1.;a=abs(az) if (az>=0)==(side>0) else .02;az1=min(math.pi,max(a,.95+.18*f)+(back_az)*(1-math.exp(-max(0,math.pi-a)))*(.4 if a>1.8 else 1.));d1=way(side*az1,low);up=max(5,int(steps*.55));L=[];g0=.0012+vol*(.3+.7*f)*(.8+.4*r.random());ph=r.random()*6.28;l=long(a,f)*(.86+.26*r.random())
        mid=unit(slerp(d0,d1,.45)+np.array([side*.22*(1-f*.3),0,.16]))
        for k in range(up):
            u=k/(up-1);d=unit((1-u)**2*d0+2*u*(1-u)*mid+u*u*d1);L.append(sk.on(d,g0*math.sin(min(1,u*2.2+.02)*math.pi/2)-.0040*max(0,1-u*6)*(f>.03)+.0010+.006*max(0.,1-abs(f-.5)*1.4)*max(0.,d[2])**2,True)[0])
        a0=L[-1];v=unit(L[-1]-L[-2]);out=np.array([side*math.sin(az1),-math.cos(az1),0.])
        for k in range(1,steps-up+1):
            u=k/(steps-up);q=a0+v*.020*(1-(1-u)**2)+np.array([0,0,-l*u])+out*.010*u+np.array([-side*.010*u*(az1<2.),-front*u*(az1<1.9),0]);L.append(back(q))
        L=line(L,steps);S=unit(np.cross(np.gradient(L,axis=0),out));t=np.linspace(0,1,steps)
        if wave:L=L+S*(wave*np.sin(t*13+ph)*sm(.25,.6,t))[:,None]+out*(wave*.6*np.cos(t*13+ph)*sm(.25,.6,t))[:,None]
        N=unit(L-np.array([0,-.015,0])-np.c_[np.zeros((steps,2)),np.minimum(L[:,2],sk.mid[2])]);h.lock(L,N,w*(.82+.4*r.random()),thick*(.8+.5*r.random()),shade*(.84+.22*r.random())*(.86+.16*f),tip=tip,across=4,prof=lambda t,q=tip:(.42+.58*sm(0,.14,t))*(1-(1-q)*sm(.6,1.,t)**1.5))
def curls(h,sk,edge,rows=8,around=22,size=.0105,turns=1.6,long=.030,w=.0105,shade=.84,only=None,hang=0.,steps=9):
    """Ringlets that stand away from the head."""
    r=h.rng
    for f,az,el,d0 in roots(h,edge,rows,around,only=only):
        P,_=sk.on(d0,-.001,False);D=unit(d0*(1.-.35*hang)+np.array([0,-.10*(el>.3)*(abs(az)<1.),-.55-.5*hang*(f<.6)])+r.normal(size=3)*.25);a=unit(np.cross(D,r.normal(size=3)));b=np.cross(D,a);ph=r.random()*6.28;l=(long+hang*.05*(f<.55)*(abs(az)>1.))*(.8+.5*r.random());n=steps+int(4*hang*(f<.55));t=np.linspace(0,1,n);s_=size*(.8+.5*r.random());k=turns*(1+.8*hang*(f<.55))
        L=P+d0*(s_*.7)*np.minimum(1,t*3)[:,None]+D*(l*t)[:,None]+(a*np.cos(ph+t[:,None]*k*6.28)+b*np.sin(ph+t[:,None]*k*6.28))*(s_*np.minimum(1.,t*2.5+.15)*(1-.45*t))[:,None];C=P+D*(l*t)[:,None];h.lock(L,unit(L-C+d0*.004),w*(.85+.35*r.random()),.0034,shade*(.78+.34*r.random())*(.86+.16*f),tip=.18,across=3)
def gather(h,sk,edge,T,rows=5,around=32,w=.020,vol=.007,shade=.86,only=None):
    """All the hair combed towards one point of the head."""
    r=h.rng;d1=unit(T-sk.mid)
    for f,az,el,d0 in roots(h,edge,rows,around,1.40,only):
        if d0@d1>.985:continue
        L=[]
        for u in np.linspace(0,1,9):L.append(sk.on(slerp(d0,d1,u),.0010+vol*(.4+.6*f)*math.sin(min(1,u*1.8+.03)*math.pi/2)-.0040*max(0,1-u*6)*(f>.03)-.0030*max(0,u*5-4),False)[0])
        L=line(L,9);N=unit(L-sk.mid);h.lock(L,N,w*(.82+.4*r.random()),.0044*(.8+.5*r.random()),shade*(.84+.22*r.random()),tip=.35,across=4,prof=lambda t:(.42+.58*sm(0,.14,t))*(1-.6*sm(.7,1.,t)))
def strand(h,pts,w,shade=.9,thick=.004,N=None,tip=.06,m=10):
    L=np.array([back(q) for q in line(pts,m)]);h.lock(L,N if N is not None else unit(L-np.array([0,-.01,0])-np.c_[np.zeros((m,2)),L[:,2]]),w,thick,shade,tip=tip,across=4)
def human(sk):
    """The man: a cut that has grown out, pushed to one side. The woman: loose
    waves from a parting on the left."""
    h=Hair(43+sk.sex)
    if sk.sex==0:
        edge=Line(.52,.60,.36,.02,-.42);cap(h,sk,edge,.55)
        crop(h,sk,edge,lambda d,f:np.array([.55*(d[1]<.02)*(d[2]>.35)+d[0]*.9,-.25+1.1*(d[1]>-.35)*(d[2]<.9),-.85*(d[2]<.75)]),9,30,lambda d,f:.036+.026*(d[2]>.45),lift=lambda d,f:.004+.012*(d[2]>.55)*(d[1]<.2),vol=.007,w=.0165)
        return h
    edge=Line(.55,.50,.30,-.02,-.5,over=1);cap(h,sk,edge,.55,full=.013);drop(h,sk,edge,lambda a,f:.165-.03*f,6,34,part=.24,wave=.0065,vol=.010,front=.020)
    return h
def elf(sk):
    """Hair like water, to the shoulder blades. His is kept by a thin silver
    band of plaits, hers is caught high and falls from there."""
    h=Hair(53+sk.sex);girl=sk.sex==1;edge=Line(.60,.50,.32,-.02,-.55);cap(h,sk,edge)
    if girl:
        T,_=sk.on(way(math.pi,.78),.012,False);gather(h,sk,edge,T,5,36,vol=.007);tie(h,T,[0,.75,.65],.0155,.34,18,spread=.034,w=.019)
        for s in(1,-1):
            p=sk.on(way(s*.62,.60),.003,False)[0];q=sk.on(way(s*1.05,.10),.010,False)[0]
            for k in range(3):strand(h,[p+[s*.004*k,0,0],q+[s*.003*k,-.004*k,.02],q+np.array([s*.004,-.006-.004*k,-.075]),q+np.array([-s*.004,.004*k,-.150-.025*k])],.0085,.84+.05*k,.003)
    else:
        flow(h,sk,edge,6,36,lambda a,f:(max(a,math.pi-.60*min(a,1.45)),-.42),lambda a,f:.270*(1-.10*f),vol=.010,w=.0205,steps=12,lift=.002)
        for s in(1,-1):
            a=sk.on(way(s*.80,.66),.006,False)[0];b=sk.on(way(s*1.45,.58),.013,False)[0];c=sk.on(way(s*2.25,.46),.018,False)[0];e=sk.on(way(s*3.05,.36),.022,False)[0];plait(h,sk,[a,b,c,e],.0085,8,26,tuft=False)
            p=sk.on(way(s*.95,.40),.004,False)[0];plait(h,sk,[p,p+np.array([s*.006,-.006,-.05]),p+np.array([s*.008,-.004,-.12]),p+np.array([s*.004,.004,-.20])],.0070,11,26,(.90,))
        k=sk.on(way(math.pi,.36),.024,False)[0];h.ring(k,[0,.2,-1],.0120,.0070,face=[1,0,0]);plait(h,sk,[k,k+[0,.006,-.06],k+[0,.004,-.20]],.0090,9,24,(.9,))
    return h
def dwarf(sk):
    """The man: thick hair pushed back, two short plaits behind the ears. The
    woman: a crown of plait and two heavy ones on the chest."""
    h=Hair(61+sk.sex);edge=Line(.44,.48,.34,.0,-.5);cap(h,sk,edge,.55)
    if sk.sex==0:
        flow(h,sk,edge,6,28,lambda a,f:(max(a,math.pi-.62*min(a,1.45)),-.36),lambda a,f:.085,vol=.013,w=.0250,thick=.0060,steps=10,lift=.004,wild=.0012)
        for s in(1,-1):
            p=sk.on(way(s*1.30,.22),.006,False)[0]+np.array([s*.004,-.012,0]);plait(h,sk,[p,p+np.array([s*.010,-.006,-.05]),p+np.array([s*.012,-.014,-.13])],.0125,6,22,(.86,))
        return h
    drop(h,sk,edge,lambda a,f:.075,6,30,part=0.,vol=.010,w=.024,low=-.42,back_az=.95,steps=11,tip=.12)
    L=[sk.on(way(a,.62+.10*math.cos(a)),.016,False)[0] for a in np.linspace(-2.2,2.2,13)];plait(h,sk,L,.0140,17,48,tuft=False)
    for s in(1,-1):
        p=sk.on(way(s*1.75,-.06),.010,False)[0];plait(h,sk,[p,p+np.array([s*.014,-.020,-.055]),p+np.array([s*.012,-.060,-.13]),p+np.array([s*.004,-.070,-.24])],.0190,8,32,(.10,.88))
    return h
def dead(sk):
    """Thin, lank, never combed since the burial."""
    h=Hair(71+sk.sex);girl=sk.sex==1;edge=Line(.66 if not girl else .58,.62,.40,.05,-.45);cap(h,sk,edge,.42)
    drop(h,sk,edge,lambda a,f:(.115 if not girl else .185)*(1+.35*math.sin(a*7)),4 if not girl else 5,26 if not girl else 30,part=0. if not girl else -.16,vol=.004,w=.0165,tip=.03,thick=.0030,front=.012,shade=.80,back_az=.35)
    for s in(1,-1):
        p=sk.on(way(s*.30,.74),.004,False)[0];q=sk.on(way(s*.80,.28),.008,False)[0];strand(h,[p,sk.on(way(s*.55,.52),.009,False)[0],q,q+np.array([s*.004,-.004,-.06]),q+np.array([-s*.002,.0,-.115])],.0100,.78,.0026,tip=.03)
    return h
def orc(sk):
    """Shaved at the sides. His mane stands and ends in a war plait; hers is
    pulled into a high tail."""
    h=Hair(83+sk.sex);r=h.rng
    if sk.sex==0:
        edge=Line(.70,.86,1.02,.95,-.10);cap(h,sk,edge,.45)
        for row,x in enumerate((0,.17,-.17,.33,-.33)):
            n=13
            for i in range(n):
                u=(i+.5*(row%2)+.25*r.random())/n;a=-.80+u*2.55;P,d=sk.on(np.array([x,math.sin(a),math.cos(a)]),-.002,False);big=(.058+.020*r.random())*(1-.4*abs(x)/.33)*(.75+.5*math.sin(u*math.pi));t_=np.array([0,math.cos(a),-math.sin(a)]);L=line([P,P+d*big*.45+t_*big*.15,P+d*big*.62+t_*big*.70,P+d*big*.45+t_*big*1.35],8);h.lock(L,np.tile(unit(d+t_*.2+np.array([math.copysign(.6,x) if x else 0,0,0])),(8,1)),.024,.0068,.74+.26*r.random(),tip=.04,across=4)
        k=sk.on(way(math.pi,.05),.020,False)[0];h.ring(k,[0,.3,-1],.0165,.0095,face=[1,0,0]);plait(h,sk,[k,k+[0,.012,-.05],k+[0,.016,-.15],k+[0,.006,-.24]],.0165,8,30,(.45,.90))
        return h
    edge=Line(.60,.62,.62,.45,.30);cap(h,sk,edge,.5);T,_=sk.on(way(math.pi,.95),.014,False);gather(h,sk,edge,T,4,30,vol=.007,w=.022);tie(h,T,[0,.55,.85],.0185,.27,18,spread=.040,w=.022)
    for s in(1,-1):
        p=sk.on(way(s*.75,.66),.004,False)[0];plait(h,sk,[p,p+np.array([s*.012,-.006,-.04]),p+np.array([s*.016,.000,-.10]),p+np.array([s*.010,-.004,-.165])],.0100,7,24,(.5,.88))
    return h
def goblin(sk):
    """He has three tufts that nothing keeps down; she ties hers in two."""
    h=Hair(97+sk.sex);r=h.rng
    if sk.sex==0:
        e=Line(.66,.80,.72,.66,.52);cap(h,sk,e,.62)
        for c,(az,el,n,big) in enumerate(((0,1.30,20,.105),(1.35,.98,11,.062),(-1.35,.98,11,.062),(math.pi,.75,12,.060))):
            d=way(az,el);P,_=sk.on(d,0,False)
            for i in range(n):
                a=i*2.399;q=math.sqrt((i+.5)/n);o=unit(np.cross(d,[0,1,.1]));o2=np.cross(d,o);b=o*math.cos(a)*q+o2*math.sin(a)*q;R=sk.on(unit(P+b*.030-sk.mid),-.002,False)[0];G=unit(d+b*.95+np.array([0,.25,.15]));l=big*(.70+.5*r.random());L=line([R,R+d*l*.4+b*l*.1,R+G*l*.75,R+G*l+np.array([0,.10*l,-.18*l])],7);h.lock(L,np.tile(unit(b+d*.2),(7,1)),.0165,.0050,.72+.30*r.random(),tip=.03,across=4)
        return h
    edge=Line(.56,.54,.40,.10,-.35);cap(h,sk,edge,.52)
    for s in(1,-1):
        T,_=sk.on(way(s*1.75,.72),.012,False);gather(h,sk,edge,T,5,34,vol=.006,only=lambda az,el,f,s=s:az*s>=0);tie(h,T,[s*.95,.15,.45],.0140,.165,15,spread=.032,w=.018)
    return h
def hill(sk):
    """Curls, as many as will stay on: longer and caught by a ribbon for her."""
    h=Hair(101+sk.sex);girl=sk.sex==1;edge=Line(.48,.46,.26,.05,-.42);cap(h,sk,edge,.5)
    crop(h,sk,edge,lambda d,f:np.array([d[0],.3,-.8]),4,20,.030,vol=.002,lift=.002,shade=.62,w=.02)
    curls(h,sk,edge,9 if not girl else 8,24,hang=.55 if girl else .0,size=.0100,long=.026)
    return h
# ------------------------------------------------------------------- the beards
def chin_way(az,el):return np.array([math.sin(az)*math.cos(el),-math.cos(az)*math.cos(el),math.sin(el)])
def beard(sk,kind):
    """Grown from the cheek to the chin, with the lips free. short, long or
    plaited."""
    h=Hair(7+sk.i+len(kind));r=h.rng;mid=np.array([0,-.055,1.585]);tree=sk.tree;L0=[]
    def at(x,z,gap=0.):
        s=np.array([x*1.0,-.5,z]);t=tree.ray_cast(V((x,-.5,z)),V((0,1,0)));return np.array(t[0])+np.array(t[1])*np.sign(-t[1][1])*gap if t[0] else None
    def side(a,z,gap=0.):
        d=unit(np.array([math.sin(a),-math.cos(a),0.]));o=np.array([0,-.055,z]);t=tree.ray_cast(V(o+d*.25),V(-d));q=np.array(t[0]);return q+d*gap,d
    big={'short':.018,'long':.115,'plait':.100}[kind];rows=((1.580,1.06,1.34,3),(1.568,.80,1.32,4),(1.556,.56,1.30,6),(1.543,.36,1.26,8),(1.535,.0,1.20,11),(1.524,.0,1.05,10),(1.513,.0,.85,8))
    for j,(z,a0,a1,n) in enumerate(rows):
        for s in(1,-1):
            for i in range(n):
                a=(a0+(a1-a0)*(i+.5+.4*(r.random()-.5))/n)
                if a0==0 and i==0 and s<0 and j%2:continue
                q,d=side(s*a,z+.004*r.normal(),-.0015);front=math.cos(a);l=(big*(.35+.75*front**1.5)+.012)*(.85+.3*r.random());o=.006+.004*r.random();pts=[q,q+d*o+np.array([0,0,-.010]),q+d*(o+.10*l)+np.array([-s*math.sin(a)*l*.15,0,-l*.5]),q+d*(.03*l)+np.array([-s*math.sin(a)*l*.42+.006*r.normal(),-.010*front,-l])];L=line(pts,8);h.lock(L,np.tile(d,(8,1)),.0125 if kind!='short' else .0095,.0042,.58+.46*r.random(),tip=.03,across=4,prof=lambda t:(.45+.55*sm(0,.2,t))*(1-.97*sm(.35,1.,t)**1.2))
    # the moustache
    for s in(1,-1):
        for i in range(5):
            x=.004+.0045*i;q=at(s*x,1.5715-.0005*i,-.001)
            if q is None:continue
            l=(.026 if kind=='short' else .058)*(1.1-.10*i);L=line([q,q+np.array([s*.007,-.006,-.001]),q+np.array([s*(.020-.002*i),-.004,-.012-.1*l]),q+np.array([s*(.024-.001*i),.004,-l*.9])],7);h.lock(L,np.tile(unit(np.array([s*.25,-1,.1])),(7,1)),.0100,.0042,.80+.24*r.random(),tip=.05,across=4)
    if kind=='plait':
        q,_=side(0,1.512,.004)
        for x,l,w in((0,.150,.0165),(.030,.105,.0125),(-.030,.105,.0125)):
            p=q+np.array([x*.8,.004*abs(x)/.03,-.045]);h.ring(p+[0,0,-.004],[x*2,0,-1],w*1.05,.0075,face=[1,0,0]);plait(h,sk,[p,p+np.array([x*.25,-.004,-l*.5]),p+np.array([x*.35,.004,-l])],w,5,22,(.86,))
    return h
# ------------------------------------------------- the styles open to everybody
# Grown on the head nobody has, of a man and of a woman: visage.gd leads the
# locks over the skull of each people.
def back_comb(a,f):return (max(a,math.pi-.62*min(a,1.45)),-.40)
def cut_short(sk):
    h=Hair(201+sk.sex);e=Line(.55,.58,.32,.02,-.50);cap(h,sk,e,.84);crop(h,sk,e,lambda d,f:np.array([d[0]*.8+.2*(d[2]>.4),.35*(d[1]>0)-.55*(d[1]<0)*(d[2]>.4),-.8*(d[2]<.8)]),11,34,.026,vol=.0032,lift=.0022,w=.0125,thick=.0028,wild=.16,steps=4,across=3);return h
def thick_cut(sk):
    h=Hair(211+sk.sex);e=Line(.52,.54,.30,-.04,-.50);cap(h,sk,e,.55);crop(h,sk,e,lambda d,f:np.array([d[0]*.9+.35*(d[2]>.4),.6*(d[1]>0)-.45*(d[1]<0)*(d[2]>.35),-.8*(d[2]<.8)]),8,26,lambda d,f:.050+.012*(d[2]>.4),vol=.013,lift=lambda d,f:.008+.010*(d[2]>.4),w=.0205,thick=.0055,wild=.22);return h
def quiff(sk):
    h=Hair(221+sk.sex);r=h.rng;e=Line(.60,.66,.40,.05,-.42);cap(h,sk,e,.52);crop(h,sk,e,lambda d,f:np.array([d[0]*.6,.9,-.6*(d[2]<.6)]),7,28,.030,vol=.003,lift=.003,w=.0155,only=lambda az,el,f:not(abs(az)<.95 and el>.55) and el<1.25)
    for row in range(6):
        for i in range(12):
            x=((i+.5*(row%2)+.7*r.random())/12-.5)*.112;a=-.90+row*.21+.10*r.normal();d=unit(np.array([x/.1,math.sin(a),math.cos(a)]));P=sk.on(d,-.002,False)[0];l=(.062-.004*row)*(.62+.62*r.random());s_=.35+.25*r.normal();G=unit(np.array([x*5+s_,.62+.12*row+.2*r.normal(),.62]));L=line([P,P+d*l*.42+G*l*.12,P+d*l*.55+G*l*.62,P+d*l*.30+G*l*1.25],7);h.lock(L,np.tile(unit(d+np.array([0,-.4,.3])),(7,1)),.0185*(.8+.4*r.random()),.0058,.74+.30*r.random(),tip=.04,across=4)
    return h
def shaved(sk):
    h=Hair(231+sk.sex);low=Line(.62,.68,.44,.06,-.40);cap(h,sk,low,.40,gap=.0019);e=Line(.62,.78,.92,.88,.60);flow(h,sk,e,5,34,lambda a,f:(math.pi-.35*(a<2.9),.18),lambda a,f:.030,vol=.013,w=.0205,thick=.0055,steps=10,lift=.004,wild=.001);return h
def bob(sk,fringe=False):
    h=Hair(241+sk.sex+fringe*4);e=Line(.55,.52,.30,-.02,-.48,over=1);cap(h,sk,e,.55,full=.013);drop(h,sk,e,lambda a,f:.040+.004*math.cos(a),6,34,part=.16 if not fringe else 0.,vol=.013,low=-.30,back_az=.25,front=-.010,steps=10,tip=.35,w=.0225)
    if fringe:
        r=h.rng
        for row in range(3):
            for i in range(13):az=(i+.5*(row%2)+.3*r.random()-6.4)/6.5*.78;d0=way(az,.92+.10*row);d1=way(az*1.06,.27+.05*r.random());L=np.array([sk.on(slerp(d0,d1,u),.0015+(.007+.004*row)*math.sin(min(1,u*1.7)*math.pi/2),False)[0] for u in np.linspace(0,1,8)]);h.lock(L,unit(L-sk.mid),.0185,.0045,.78+.24*r.random(),tip=.25,across=4)
    return h
def fringed(sk):return bob(sk,True)
def loose(sk):
    h=Hair(251+sk.sex);e=Line(.56,.50,.30,-.02,-.52,over=1);cap(h,sk,e,.55,full=.013);drop(h,sk,e,lambda a,f:.200-.03*f,6,34,part=.20,wave=.0045,vol=.009,front=.018,steps=12);return h
def tailed(sk):
    h=Hair(261+sk.sex);e=Line(.56,.52,.34,.0,-.52);cap(h,sk,e,.55);T,_=sk.on(way(math.pi,.34),.012,False);gather(h,sk,e,T,6,34);tie(h,T,[0,1.,.10],.0150,.215,17,spread=.030,w=.0195);return h
def plaited(sk):
    h=Hair(271+sk.sex);e=Line(.56,.52,.34,.0,-.52);cap(h,sk,e,.55);T,_=sk.on(way(math.pi,-.12),.012,False);gather(h,sk,e,T,6,34);h.ring(T+np.array([0,.006,-.006]),[0,.4,-1],.0165,.0070,face=[1,0,0]);plait(h,sk,[T+[0,.004,0],T+[0,.022,-.05],T+[0,.022,-.14],T+[0,.012,-.26]],.0195,9,34,(.90,));return h
def curly(sk):
    h=Hair(281+sk.sex);e=Line(.52,.48,.26,.02,-.46);cap(h,sk,e,.5);crop(h,sk,e,lambda d,f:np.array([d[0],.3,-.8]),4,20,.030,vol=.002,lift=.002,shade=.60,w=.02);curls(h,sk,e,8,22,hang=.45 if sk.sex else .0,size=.0110,long=.030);return h
def beast_tail(sk):
    """A tail in locks, carried in a curve; the bars are in the shade."""
    h=Hair(301);r=h.rng;C=line([np.array(q,float) for q in((0,0,.02),(0,.075,-.035),(0,.155,-.150),(0,.190,-.290),(0,.250,-.415),(0,.345,-.470),(0,.430,-.440))],60);D=unit(np.gradient(C,axis=0));rad=lambda u:.026+.026*math.sin(min(1,u*1.25)*math.pi)**.7*(1-.25*u)
    for j in range(26):
        u=j/26;k=int(u*50);c=C[k];d=D[k];x=np.array([1.,0,0]);y=np.cross(d,x);n=12 if j<24 else 9;dark=.42 if (j%5 in(3,4)) or j>=22 else 1.
        for i in range(n):
            a=2*math.pi*(i+.5*(j%2)+.3*r.random())/n;o=x*math.cos(a)+y*math.sin(a);R=rad(u);l=.075*(.85+.35*r.random());P=[]
            for t in np.linspace(0,1,5):
                kk=min(59,k+int(t*l/.012));P.append(C[kk]+(o)*(R*(.72 if j else .4)+.013*t**.8+.004*r.random()*t)+(D[59]*max(0,(k+t*l/.012-59)*.012)))
            h.lock(P,np.tile(o,(5,1)),.026,.0060,dark*(.80+.30*r.random()),tip=.05,across=3)
    return h
def beast_ears(sk):
    """Cups of skin with fur on their back, long hairs inside and a dark tuft
    at the tip. Half of green says bare skin."""
    h=Hair(321+sk.sex);r=h.rng;tall,wide=(.080,.0300) if sk.sex==0 else (.086,.0270)
    for s in(1,-1):
        B=sk.on([s*.050,.012,.052],-.010)[0];F=unit(np.array([s*.42,-.90,.05]));U=unit(np.array([s*.30,.10,.95]));U=unit(U-F*(U@F));S=np.cross(U,F)*-1;S*=np.sign(S[0]*s);w=lambda t:wide*max(0.,1-max(0.,t)**1.9)**.72+.0012
        at=lambda a,t,o=0.:B+U*(tall*t*(1-.10*a*a*(1-t)))+S*(w(t)*a+.004*t)-F*((.024*(1-a*a)+.002)*max(0.,1-t)**.6+o)
        for o,bare in((0.,0.),(.0030,1.)):
            b=len(h.p)
            for i in range(9):
                for j in range(9):
                    a=j/4-1;t=i/8;q=at(a,t,o);n=unit(F*(1 if not bare else -1)+S*(-a if not bare else a)*.6);h.p.append(q);h.n.append(n);h.uv.append((.05+.15*abs(a),.1+.6*t));h.c.append(((.55+.45*abs(a)) if not bare else .8,1. if bare else .5,1.))
            for i in range(8):
                for j in range(8):q=b+i*9+j;h.t+=[(q,q+1,q+9),(q+1,q+10,q+9)]
        for k,t0 in enumerate((-.08,.08,.24,.40,.55,.70)):
            for a in np.linspace(-1.02,1.02,(10,10,9,8,7,5)[k]):
                a+=.10*r.normal();g=t0+.05*r.normal();o=.26+.24*r.random();L=[at(a*(1-.10*u),min(1.04,g+o*u),.0034+.0045*math.sin(min(1,u*1.3)*math.pi*.5)) for u in np.linspace(0,1,5)];h.lock(L,np.tile(unit(-F+S*a*.8),(5,1)),.0098*(.8+.5*r.random()),.0024,(1.05-.80*sm(.45,.72,t0))*(.80+.3*r.random()),tip=.06,across=3)
        for side in(-1,1):
            for t0 in np.linspace(.02,.66,7):
                q=at(side*.98,t0);e=at(side*(.20+.2*r.random()),t0+.26+.06*r.random(),-.006);L=line([q,(q+e)/2+F*.006,e],5);h.lock(L,np.tile(F,(5,1)),.0095,.0022,1.55*(.8+.3*r.random()),tip=.04,across=3)
        for k in range(5):
            q=at(0,.95);e=U*(.020+.010*r.random())+S*.006*r.normal()+F*.004*r.normal();h.lock([q,q+e*.5,q+e],np.tile(unit(F+S*(k-2)*.5),(3,1)),.0070,.0016,.22,tip=.03,across=3)
    return h
def feline(sk):
    """Him: a crest from the brow to the shoulders, laid back between the ears.
    Her: the same hair longer, two plaits with rings before the ears."""
    h=Hair(331+sk.sex);r=h.rng;girl=sk.sex==1;lean=lambda x,a:np.array([x,math.sin(a),math.cos(a)]);rows=15
    for j in range(rows):
        a0=-.86+2.75*j/rows;n=9 if j%2 else 8;half=(.20+.16*sm(-.9,.2,a0)-.06*sm(1.2,1.9,a0))*(1. if not girl else 1.12)
        for x in np.linspace(-1,1,n):
            x+=.10*r.normal();b0=a0+.10*r.normal();go=(.52+.34*r.random())*(1.15 if girl else 1.);lift=(.007+.013*sm(-.75,.25,a0)+.007*r.random())*(1-.45*x*x)*(1. if not girl else .75);P=[]
            for u in(0.,.25,.55,.8,1.):P.append(sk.on(lean(x*half*(1+.35*u)+.03*math.sin(3*u+j),b0+go*u),-.002+lift*math.sin(min(1.,u*1.25+.03)*math.pi/2),False)[0])
            if a0>.95:
                l=(.09 if not girl else .15)*(.8+.4*r.random())*sm(.85,1.4,a0);q=P[-1];P+=[back(q+np.array([x*.010,.012,-l*.5])),back(q+np.array([x*.014,.014,-l]))]
            L=line(P,9);N=unit(L-sk.mid);h.lock(L,N,.0160*(.75+.6*r.random()),.0042,(.70+.40*r.random())*(.90+.12*j/rows),tip=.04,across=3)
    if girl:
        for s in(1,-1):
            a=sk.on(way(s*.62,.80),.002,False)[0];b=sk.on(way(s*.98,.52),.007,False)[0];c=sk.on(way(s*1.22,.12),.010,False)[0];plait(h,sk,[a,b,c,c+np.array([s*.006,-.004,-.055]),c+np.array([s*.004,-.012,-.120])],.0088,8,28,(.52,.88))
    return h
def beast_ruff(sk):
    """The mane round the neck: longer behind and on the chest."""
    h=Hair(311+sk.sex);r=h.rng
    # it begins on the cheeks, behind the jaw, and hides where the face ends
    for j,az in enumerate((1.22,1.42,1.66,1.95)):
        for el in np.linspace(.02 if j<2 else .12,-.78,7 if j<2 else 8):
            for s in(1,-1):
                e=el+.05*r.normal();p=sk.on(way(s*az,e),-.0015,False)[0];o=unit(np.array([s*.62,.62,-.55-.35*(-el)]));l=(.046+.012*j)*(.8+.4*r.random())*(1. if sk.sex==0 else .82);d=way(s*az,e);L=line([p,p+o*l*.4+d*.006,p+o*l*.8+d*.008+[0,0,-.004],p+o*l+d*.004+[0,0,-.014]],6);h.lock(L,np.tile(unit(d+[0,0,.25]),(6,1)),.0190,.0050,(.62 if r.random()<.2 else 1.)*(.80+.3*r.random()),tip=.04,across=3)
    for j in range(6):
        n=26-j
        for i in range(n):
            a=2*math.pi*(i+.5*(j%2)+.4*r.random())/n;o=np.array([math.sin(a),-math.cos(a),0.]);front=max(0,math.cos(a));back_=max(0,-math.cos(a));z=1.475+.021*j;R=np.array([.086,.082])*(1.10-.035*j);p=np.array([o[0]*R[0],-.022+o[1]*R[1],z]);l=(.085+.045*front+.055*back_)*(.8+.4*r.random())*(1-.05*j)*(1. if sk.sex==0 else .8);out=.55+.10*j;L=line([p,p+o*l*.30*out+[0,0,-.12*l],p+o*l*.62*out+[0,0,-.50*l],p+o*l*.72*out+[0,0,-1.0*l]],6);h.lock(L,np.tile(unit(o+[0,0,.35]),(6,1)),.026,.0065,(.62 if (i*7+j*3)%5==0 else 1.)*(.72+.30*r.random()),tip=.04,across=3)
    return h
COMMON=(cut_short,thick_cut,quiff,shaved,bob,fringed,loose,tailed,plaited,curly)
BEARDS={0:('short','long'),2:('plait','short','long'),4:('short','long'),5:('short','long','plait'),8:('short','long'),9:('short',),10:('short','long','plait'),11:('long',)}
STYLES={0:human,1:elf,2:dwarf,3:feline,4:dead,5:orc,6:goblin,7:hill,8:iron,9:halfelf,10:halforc,11:troll}
if __name__=='__main__':
    styles={}
    for i in [i for i in WHO if i<0]:
        styles['tail3']=beast_tail(None).close(None)
        for sex in(0,1):
            cat=Skull(FOLDER+'/h3%d.json.npz'%sex,3,sex);styles['ruff3%d'%sex]=beast_ruff(cat).close(None);styles['ears3%d'%sex]=beast_ears(cat).close(None)
        for k,make in enumerate(COMMON):
            for sex in(0,1):h=make(Skull(FOLDER+'/h0%d.json.npz'%sex,-1,sex));styles['s%d%d'%(k+1,sex)]=h.close(None);print('INFO:x style',k+1,sex,len(h.p),len(h.t))
    for i in [i for i in WHO if i>=0]:
        for sex in(0,1):
            t0=time.time();f=FOLDER+'/h%d%d.json.npz'%(i,sex);sk=Skull(f,i,sex);h=STYLES[i](sk);styles['own%d%d'%(i,sex)]=h.close(None);print('INFO:x hair',i,sex,len(h.p),len(h.t),'%.1fs'%(time.time()-t0))
            if sex==0:
                for kind in BEARDS.get(i,()):
                    h=beard(sk,kind);styles['%s%d'%(kind,i)]=h.close(None);print('INFO:x',kind,i,len(h.t))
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
