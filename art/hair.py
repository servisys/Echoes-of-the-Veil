# Hair and beards, lock by lock. Read by visage.py, which gives the two bare
# skulls (SKULLS: points and faces, man and woman with the same numbering) and
# takes back `styles`. Every lock is a thin ribbon that starts on the skin,
# follows the comb of its style, falls and stays outside the head; its picture
# holds many single hairs. Man and woman get the same locks on their own skull.
import math
from mathutils.bvhtree import BVHTree
from mathutils import Vector as V
def sm(a,b,x):x=np.clip((x-a)/(b-a),0,1);return x*x*(3-2*x)
unit=lambda v:v/np.maximum(np.linalg.norm(v,axis=-1,keepdims=True),1e-9)
SK=[]
for pts,fc in SKULLS:
    tri=np.vstack([fc[:,[0,1,2]],fc[:,[0,2,3]]]);SK.append((pts,tri,BVHTree.FromPolygons([V(p) for p in pts],[tuple(int(i) for i in t) for t in tri])))
MID=np.array([0,-.030,1.665])
def around(p):return np.arctan2(np.abs(p[...,0]),-(p[...,1]-MID[1]))      # 0 the face, pi the nape
EDGE=([0,.45,.80,1.10,1.32,1.50,1.75,2.1,2.6,3.15],[1.711,1.709,1.698,1.686,1.636,1.656,1.666,1.612,1.572,1.562])
def scalp(p):return p[...,2]-np.interp(around(p),*EDGE)+.0035*np.sin(p[...,0]*260)
def jaw(p):
    # above zero where a beard grows
    x=np.abs(p[...,0]);side=np.minimum(1.655-p[...,2],np.where(p[...,1]>-.055,-1,1));cheek=np.interp(x,[0,.018,.030,.045,.060,.080],[1.583,1.583,1.578,1.566,1.590,1.660])-p[...,2]
    mouth=np.maximum(np.abs(p[...,2]-1.5625)/.0085,x/.030);return np.where(mouth<1,-1,np.minimum(np.minimum(cheek,side),p[...,2]-1.500+.03*(p[...,1]<-.08)))
def roots(n,rule,seed,heavy=lambda p:1.):
    """Places on the skull of the man, as a face and two weights, spread evenly."""
    pts,tri,_=SK[0];a,b,c=pts[tri[:,0]],pts[tri[:,1]],pts[tri[:,2]];area=np.linalg.norm(np.cross(b-a,c-a),axis=1);m=(a+b+c)/3;area=area*(rule(m)>-.01)*(np.linalg.norm(m-MID,axis=1)>.0)*np.array([heavy(q) for q in m])
    rng=np.random.default_rng(seed);k=rng.choice(len(tri),n*14,p=area/area.sum());u=rng.random((n*14,2));f=u.sum(1)>1;u[f]=1-u[f];p=a[k]+(b[k]-a[k])*u[:,:1]+(c[k]-a[k])*u[:,1:];ok=rule(p)>0;k,u,p=k[ok],u[ok],p[ok]
    # the farthest of a few throws, so that no hole is left
    keep=[0];pool=np.arange(1,len(p));d=np.linalg.norm(p-p[0],axis=1)
    for _ in range(min(n,len(p))-1):
        i=int(np.argmax(d*(.8+.4*rng.random(len(d)))));keep.append(i);d=np.minimum(d,np.linalg.norm(p-p[i],axis=1))
    return k[keep],u[keep]
def place(sex,k,u):
    pts,tri,bvh=SK[sex];a,b,c=pts[tri[k,0]],pts[tri[k,1]],pts[tri[k,2]];p=a+(b-a)*u[:,:1]+(c-a)*u[:,1:];n=unit(np.cross(b-a,c-a))
    n*=np.sign(((p-MID)*n).sum(1,keepdims=True));return p,unit(n*.6+unit(p-MID)*.4)
def lift(bvh,q,gap):
    h=bvh.find_nearest(V(q))
    if h[0] is None:return q,unit(q-MID)
    o=np.array(h[0]);n=np.array(h[1]);r=unit(o-MID)
    if n@r<0:n=-n
    d=(q-o)@n
    if q[2]>1.50 and d<gap:q=o+n*gap
    return q,unit(n*.5+r*.5)
def body(q,wide=.0):
    # long hair lies on the neck, the back and the shoulders
    if q[2]<1.545:
        x,y,z=q;t=sm(1.545,1.44,z);rx=.092+.060*t;ry=.098+.045*t;e=(x/rx)**2+((y+.018)/ry)**2
        if e<1:s=1/math.sqrt(max(e,1e-4));q=np.array([x*s,(y+.018)*s-.018,z])
    return q
class Mesh_:
    def __init__(s):s.p=[];s.n=[];s.uv=[];s.c=[];s.t=[]
    def ribbon(s,P,N,w,col,shade,taper=.35):
        """P: the line, N: which way it faces, w: its width."""
        m=len(P);D=unit(np.gradient(P,axis=0));S=unit(np.cross(D,N));b=len(s.p);n=unit(np.cross(S,D));n*=np.sign((n*N).sum(1,keepdims=True)+1e-9)
        for i in range(m):
            t=i/(m-1);k=w*(1-(1-taper)*t**2)*(.75+.25*min(1,t*5))
            for e in(-1,1):
                s.p.append(P[i]+S[i]*e*k*.5);s.n.append(unit(n[i]*.55+N[i]*.45+S[i]*e*.35));s.uv.append(((col+.5+.47*e)/4,t));s.c.append((shade,shade,shade,1.))
        for i in range(m-1):
            q=b+i*2;s.t+=[(q,q+1,q+2),(q+1,q+3,q+2)]
    def cap(s,sex,rule,gap,soft):
        # Under the locks the skin takes the colour of the hair.
        pts,tri,bvh=SK[sex];ref=SK[0][0];keep=tri[(rule(ref[tri]).max(1)>-soft)];ids=np.unique(keep);at={int(i):len(s.p)+j for j,i in enumerate(ids)};r=rule(ref[ids])
        nor=np.zeros_like(pts)
        for a,b in((0,1),(1,2),(2,0)):pass
        f=np.cross(pts[tri[:,1]]-pts[tri[:,0]],pts[tri[:,2]]-pts[tri[:,0]])
        for j in range(3):np.add.at(nor,tri[:,j],f)
        nor=unit(nor);nor*=np.sign((nor*(pts-MID)).sum(1,keepdims=True))
        for i,k in zip(ids,r):
            q=pts[i];a=math.atan2(q[0],q[1]-MID[1]);s.p.append(q+nor[i]*gap);s.n.append(nor[i]);s.uv.append(((3.05+.9*abs((a*2.2)%2-1))/4,(q[2]*7)%1*0+.08+.55*(1.80-q[2])/.26));s.c.append((.62,.62,.62,float(np.clip(.5+k/(2*soft),0,1))))
        for t in keep:
            a,b,c=(at[int(i)] for i in t);u,v,w=(np.array(s.p[i]) for i in(a,b,c));s.t.append((a,b,c) if np.cross(v-u,w-u)@np.array(s.n[a])<0 else (a,c,b))
    def out(s):
        turn_=lambda a:np.c_[a[:,0],a[:,2],-a[:,1]];p,n=np.array(s.p),unit(np.array(s.n));return dict(v=pack(step(turn_(p),16),'<f4'),n=pack(step(turn_(n),8),'<f4'),uv=pack(step(np.array(s.uv),14),'<f4'),i=pack(np.array(s.t),'<i4'),c=pack(np.clip(np.array(s.c),0,2)*127,'u1')),turn_(p)
def grow(sex,k,u,seed,steps,long,comb,stiff,fall,layer,w,wave=0.,curl=0.,rise=.35,face=0.):
    """Locks of one style. long, layer: per lock. comb: the way the hair is led at a place."""
    m=[];P0,N0=place(sex,k,u);rng=np.random.default_rng(seed);bvh=SK[sex][2]
    for i in range(len(k)):
        r=rng.random(6);L=long(P0[i])*(.82+.36*r[0]);gap=.0045+layer*r[1];p=P0[i]+N0[i]*.001;d=unit(N0[i]*rise+comb(p,r));P=[p];N=[N0[i]];ph=r[2]*6.28
        for j in range(1,steps):
            f=comb(p,r);d=unit(d*stiff+f*(1-stiff)+np.array([0,0,-fall*(j/steps)]));q=p+d*L/(steps-1)
            if wave:s_=unit(np.cross(d,N[-1]));q=q+s_*wave*math.sin(ph+j*1.5)*L/steps
            if face and q[1]<-.045 and q[2]<face:
                # Nothing hangs before the eyes: the locks part to the temples.
                side=1 if P0[i][0]>PART else -1;x=(.050+.028*sm(face,face-.04,q[2]))+.010*r[1];q[0]=side*max(side*q[0],x*sm(face+.007,face-.015,q[2]));q[1]+=.35*L/steps
            q,n=lift(bvh,q,gap*min(1,j/2));q=body(q)
            if q[2]<1.53:n=unit(np.array([q[0],(q[1]+.02),.0]))
            p=q;P.append(p);N.append(n)
        P=np.array(P);short=False
        if face:
            # A lock that would cross the face ends at the brow.
            bad=np.flatnonzero((P[:,2]<face-.004)&(np.abs(P[:,0])<.046)&(P[:,1]<-.070))
            if face<1.69 and not len(bad):bad=np.flatnonzero((P[:,0]*P0[i][0]<0)&(P[:,2]<1.74)&(P[:,1]<-.040))
            if len(bad):
                t=np.linspace(0,max(1,bad[0]),steps);P=np.stack([np.interp(t,np.arange(steps),P[:,q]) for q in range(3)],1);N=list(unit(np.stack([np.interp(t,np.arange(steps),np.array(N)[:,q]) for q in range(3)],1)))
                # A stump is worse than nothing: it stays under the skin.
                if bad[0]<steps*.4:P=P[:1]-np.array(N[:1])*.012+(P-P[:1])*.02;short=True
        for _ in range(0 if short else 3):
            # No corners: hair bends, it does not fold.
            P[1:-1]=.25*P[:-2]+.5*P[1:-1]+.25*P[2:]
            for j in range(1,steps):P[j]=body(lift(bvh,P[j],gap*min(1,j/2))[0])
        if curl:
            D=unit(np.gradient(P,axis=0));A=np.array(N);S=unit(np.cross(D,A));t=np.arange(steps)[:,None];a=ph+t*1.75;g=curl*np.minimum(1,t/2.);P=P+S*np.cos(a)*g+A*(np.sin(a)*.8+.6)*g
        m.append((P,np.array(N),w*(.75+.5*r[3]),int(r[4]*3),.72+.5*r[5]))
    return m
crownp=np.array([.012,.022,1.79])
def down(p,back_=0.,out_=0.):
    n=unit(p-MID);d=np.array([0,back_,-1.])+np.array([n[0],n[1],0])*out_;return unit(d-n*(d@n)*.8)
def whorl(p,front=.6):
    d=p-crownp;d=d+np.array([0,.014,0])*(np.hypot(d[0],d[1])<.012);d=np.array([d[0],d[1],-.01]);n=unit(p-MID);g=unit(d+np.array([0,-front*.05,0]));g=g+np.array([0,0,-1.])*sm(1.77,1.66,p[2]);return unit(g-n*(g@n)*.9)
def swept(p,side=.0,up_=0.):
    n=unit(p-MID);g=np.array([side+n[0]*.25,1.,up_]);g=g+np.array([0,0,-.9])*sm(1.75,1.62,p[2]);return unit(g-n*(g@n)*.9)
def to(p,q,out_=.0):
    n=unit(p-MID);g=unit(q-p);return unit(g-n*(g@n)*(.75)+n*out_)
topz=lambda p:sm(1.70,1.735,p[2])
jig=lambda r,k:np.array([r[2]-.5,r[3]-.5,r[4]-.5])*k
TIE=np.array([0,.098,1.715]);NAPE=np.array([0,.082,1.575]);PART=.020
def bobbed(p,r,front):
    side=1 if p[0]>PART-.0 else -1;top_=sm(1.735,1.785,p[2]);n=unit(p-MID)
    if front and p[1]<-.075 and p[2]>1.70 and abs(p[0])<.055:g=np.array([n[0]*.4+.10,-.55,-.75])
    else:g=np.array([side*(.95*top_+.25),.22,-1.*(1-top_)-.15])
    return unit(g-n*(g@n)*.9)+jig(r,.10)
def tail_(start,end_,n,seed,w,spread,sag,steps=9):
    rng=np.random.default_rng(seed);m=[]
    for i in range(n):
        r=rng.normal(size=(2,3))*spread;a=rng.random()*6.28;P=[];N=[]
        for j in range(steps):
            t=j/(steps-1);c=start*(1-t)+end_*t+np.array([0,sag*math.sin(min(1,t*1.6)*math.pi*.75),0]);k=math.sin(min(1,t*1.25+.06)*math.pi)**.6 if t<.75 else 1-.35*t;off=np.array([math.sin(a),math.cos(a)*.75,0])*spread*(.35+1.1*k)*(.55+.45*((i%5)/4));P.append(c+off+r[0]*.25*t);N.append(unit(np.array([math.sin(a),math.cos(a),.12])))
        m.append((np.array(P),np.array(N),w*(.8+.4*rng.random()),int(rng.integers(3)),.75+.45*rng.random()))
    return m
def band(at,r,h):
    # a cord round the tail: narrow ribbons in a ring
    m=[]
    for q in(-h,0,h):
        a=np.linspace(0,2*math.pi,11);P=np.c_[at[0]+r*np.sin(a),at[1]+r*.8*np.cos(a),np.full(11,at[2]+q)];m.append((P,unit(np.c_[np.sin(a),np.cos(a),np.zeros(11)]),h*1.3,0,.25))
    return m
def braid(start,end_,w,steps=26,turns=4.2):
    m=[]
    for h in range(3):
        for s in range(5):
            P=[];N=[]
            for j in range(steps):
                t=j/(steps-1);a=t*math.tau*turns+h*math.tau/3;c=start*(1-t)+end_*t+np.array([0,.030*math.sin(t*math.pi*.9),0]);k=(1-.45*t);q=c+np.array([.020*math.cos(a),.010*math.sin(2*a),0])*k;b=(s-2)*.62
                o=np.array([math.sin(b),math.cos(b),0]);P.append(q+o*.0115*k);N.append(o)
            m.append((np.array(P),np.array(N),w,s%3,.80+.10*(s%3)))
    return m
def styled(sex):
    out={};R=lambda n,s,rule=scalp,heavy=lambda p:1.:roots(n,rule,s,heavy)
    def make(i,locks,capgap=.0022,soft=.010,rule=scalp):
        g=Mesh_();g.cap(sex,rule,capgap,soft)
        for l in locks:g.ribbon(*l)
        out[str(i)]=g
    fr=lambda p:sm(-.04,-.12,p[1])
    # 1 short, brushed forward
    k=R(560,1);make(1,grow(sex,*k,1,5,lambda p:.028+.022*topz(p),lambda p,r:whorl(p,1.6)+jig(r,.7),.35,.05,.010,.0135,rise=.45))
    # 2 thick and ruffled
    k=R(600,2);make(2,grow(sex,*k,2,6,lambda p:.050+.030*topz(p),lambda p,r:whorl(p,.8)+jig(r,1.1),.55,.22,.022,.0155,wave=.35,rise=.75))
    # 3 short sides, a tuft raised over the brow
    k=R(560,3);make(3,grow(sex,*k,3,7,lambda p:.024+.070*topz(p)*(.45+.55*fr(p)),lambda p,r:(swept(p,.35,.95*fr(p)) if topz(p)>.3 else whorl(p))+jig(r,.45),.72,.10,.020,.0145,rise=.55+.0))
    # 4 shaved sides, the top combed back
    k=R(400,4,lambda p:np.minimum(scalp(p),p[...,2]-1.722+.02*sm(.0,.08,p[...,1])));make(4,grow(sex,*k,4,8,lambda p:.105,lambda p,r:swept(p,.10,.30*fr(p))+jig(r,.25),.60,.10,.020,.0155,rise=.55),soft=.012)
    # 5 and 6 bobs, parted or with a fringe
    for i,front in((5,0),(6,1)):
        k=R(500,5+i);make(i,grow(sex,*k,5,10,lambda p,front=front:(.050 if front and p[1]<-.075 and p[2]>1.70 and abs(p[0])<.055 else max(.05,(p[2]-1.545)*1.12+.055*sm(1.70,1.78,p[2]))),lambda p,r,front=front:bobbed(p,r,front),.50,.25,.017,.0175,wave=.10,rise=.30,face=1.672 if front else 1.705))
    # 7 long and loose
    k=R(470,7);make(7,grow(sex,*k,7,13,lambda p:(p[2]-1.545)+.17+.05*sm(1.70,1.78,p[2]),lambda p,r:bobbed(p,r,0)+(np.array([0,.65,0]) if p[2]<1.68 and p[1]<.03 else 0),.58,.35,.018,.0195,wave=.16,rise=.28,face=1.705))
    # 8 a tail, 9 a braid
    k=R(520,8);make(8,grow(sex,*k,8,9,lambda p:np.linalg.norm(TIE-p)*1.02,lambda p,r:to(p,TIE,.02),.30,0.,.010,.0165,rise=.15)+band(TIE+np.array([0,.004,0]),.017,.0045)+tail_(TIE,np.array([.012,.150,1.395]),60,8,.0175,.022,.050))
    k=R(520,9);make(9,grow(sex,*k,9,10,lambda p:np.linalg.norm(NAPE-p)*1.06,lambda p,r:to(p,NAPE,.02),.32,0.,.010,.0165,rise=.15)+braid(NAPE+np.array([0,.004,.012]),np.array([.0,.140,1.270]),.0125)+band(np.array([0,.142,1.290]),.013,.004)+tail_(np.array([0,.141,1.285]),np.array([.004,.146,1.235]),14,9,.012,.008,.0,5))
    # 10 curls
    k=R(820,10);make(10,grow(sex,*k,10,12,lambda p:.070+.026*topz(p),lambda p,r:unit(unit(p-MID)*.45+np.array([0,.10,-.75]))+jig(r,.5),.55,.22,.024,.0105,curl=.0070,rise=.95))
    # beards, short and long
    k=R(330,21,jaw);make('beard1',grow(sex,*k,21,5,lambda p:.022+.010*sm(-.10,-.14,p[1]),lambda p,r:unit(np.array([unit(p-MID)[0]*.25,-.30,-1.]))+jig(r,.45),.45,.10,.007,.0095,rise=.55),soft=.006,rule=jaw)
    def chin(p,r):return unit(np.array([-p[0]*4.5,-.30 if p[2]>1.50 else -.05,-1.]))+jig(r,.32)
    k=R(430,22,jaw);make('beard2',grow(sex,*k,22,10,lambda p:.050+.115*sm(.075,.0,abs(p[0])),chin,.55,.25,.012,.0125,wave=.22,rise=.50),soft=.006,rule=jaw)
    return out
styles={};pair_=[styled(0),styled(1)]
for n in pair_[0]:
    e,first=pair_[0][n].out();_,other=pair_[1][n].out();assert len(first)==len(other)
    styles[n]=dict(e,shapes={'woman':[pack(np.arange(len(first)),'<i4'),pack(np.round((other-first)*1e5).clip(-32767,32767),'<i2')]});print('INFO:x hair',n,len(first),len(pair_[0][n].t))
# The picture: three locks of single hairs, thinner toward the tip, and one
# thicker patch for what lies underneath. Grey is the light, alpha the hair.
from PIL import Image
S=512;rng=np.random.default_rng(12);col=np.zeros((S,S),np.float32)+.45;al=np.zeros((S,S),np.float32);yy=np.arange(S)/S
for c in range(4):
    x0=c*S//4;w=S//4
    for i in range(95 if c<3 else 190):
        u=rng.random();e=abs(u-.5)*2;stop=(1.02-.50*rng.random()**1.5-.28*e) if c<3 else 1.1;tone=.35+.62*rng.random();ph=rng.random()*6.28;amp=(1.5+4*rng.random())*(1 if c<3 else .7);wide=1.0+1.5*rng.random()
        xx=x0+4+(w-8)*u+amp*np.sin(yy*(3+3*rng.random())+ph)-(u-.5)*w*.30*yy**2*(c<3)
        for y in range(S):
            t=yy[y]
            if t>stop:break
            k=wide*(1-.75*(t/stop)**3);a=int(max(x0+1,np.floor(xx[y]-k)));b=int(min(x0+w-2,np.ceil(xx[y]+k)))
            for x in range(a,b+1):
                m=max(0,1-abs(x-xx[y])/k)
                if m>0:
                    al[y,x]=max(al[y,x],min(1,m*1.7))
                    if m>.2:col[y,x]=col[y,x]*(1-m)+tone*m*(.72+.28*(1-abs(x-xx[y])/k))
g=np.clip(col*255,0,255)
if True:
    # Colour bleeds where there is no hair, so that the edges stay clean.
    from PIL import ImageFilter
    blur=np.asarray(Image.fromarray((np.where(al>.2,g,0)).astype('u1')).filter(ImageFilter.GaussianBlur(6)),np.float32)/np.maximum(.02,np.asarray(Image.fromarray(((al>.2)*255).astype('u1')).filter(ImageFilter.GaussianBlur(6)),np.float32)/255);g=np.where(al>.2,g,np.clip(blur,0,255))
Image.fromarray(np.dstack([g]*3+[al*255]).astype('u1')).save(D+'strands.webp',quality=90,method=6,exact=True)
