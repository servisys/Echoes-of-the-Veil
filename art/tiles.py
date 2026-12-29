# Tileable building and ground materials, generated from periodic noise and
# then painted over.
import math
import numpy as np
from PIL import Image
import os
Q=int(os.environ.get('BIG','1'));S=1024*Q;rng=np.random.default_rng(5);Y,X=np.mgrid[0:S,0:S]/S
def blur(a,s):
    s=s*Q
    f=np.fft.rfft2(a);ky=np.fft.fftfreq(S)[:,None];kx=np.fft.rfftfreq(S)[None];return np.fft.irfft2(f*np.exp(-2*(np.pi*s)**2*(kx**2+ky**2)),s=a.shape)
def noise(fx,fy=None,oct=5,g=.55,seed=0):
    r=np.random.default_rng(seed);fy=fy or fx;o=np.zeros((S,S));a=1
    for k in range(oct):
        nx,ny=min(S//2,fx*2**k),min(S//2,fy*2**k);t=r.random((ny,nx));x=X*nx;y=Y*ny;xi=x.astype(int);yi=y.astype(int);u=x-xi;v=y-yi;u=u*u*(3-2*u);v=v*v*(3-2*v)
        c=lambda i,j:t[(yi+j)%ny,(xi+i)%nx];o+=a*((c(0,0)*(1-u)+c(1,0)*u)*(1-v)+(c(0,1)*(1-u)+c(1,1)*u)*v);a*=g
    o-=o.min();return o/o.max()
def ss(a,b,x):t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)
def lerp(a,b,t):t=t[...,None] if np.ndim(t)==2 else t;return np.asarray(a)*(1-t)+np.asarray(b)*t
def voronoi(nx,ny,j=.8,seed=1):
    r=np.random.default_rng(seed);px=r.random((ny,nx))*j+(1-j)/2;py=r.random((ny,nx))*j+(1-j)/2;w=noise(6,seed=seed+9)*.05
    x=(X+w-.025)*nx;y=(Y+np.roll(w,S//3)-.025)*ny;xi=np.floor(x).astype(int);yi=np.floor(y).astype(int);f1=np.full((S,S),9.);f2=f1.copy();idd=np.zeros((S,S),int)
    for a in range(-2,3):
        for b in range(-2,3):
            cx=(xi+a);cy=(yi+b);d=np.hypot(cx+px[cy%ny,cx%nx]-x,cy+py[cy%ny,cx%nx]-y);i=(cy%ny)*nx+cx%nx;m=d<f1;f2=np.where(m,f1,np.minimum(f2,d));idd=np.where(m,i,idd);f1=np.where(m,d,f1)
    return f1,f2,idd
def pick(i,seed):return np.random.default_rng(seed).random(i.max()+1)[i]
out=[]
def strokes(layers,r,q=7.):
    # Every point takes the calmest of the eight patches around it: grain melts
    # into dabs of one colour with a firm edge, as a loaded brush leaves them.
    means=[blur(a,r*.55) for a in layers];spread=sum(np.maximum(blur(a*a,r*.55)-m*m,0) for a,m in zip(layers,means));spread/=spread.mean()+1e-12
    total=0;done=[0 for _ in layers]
    for k in range(8):
        dy,dx=round(Q*r*math.sin(k*math.pi/4)),round(Q*r*math.cos(k*math.pi/4));w=1/(1e-3+np.roll(spread,(dy,dx),(0,1)))**(q/2);total=total+w
        for i,m in enumerate(means):done[i]=done[i]+w*np.roll(m,(dy,dx),(0,1))
    return [d/total for d in done]
def paint(c,h,edge,grain):
    # Hand-painted look: dabs of colour, light from above left on every worn
    # border, cold shade in the hollows, and a stroke that follows the material.
    before=c.mean();light=c.mean(2);line=np.clip((blur(light,4)-light)/(blur(light,4)+.02)*2.2-.35,0,1)
    c=np.dstack(strokes([c[...,i] for i in range(3)],7));wide=h-blur(h,9);near=h-blur(h,3)
    gx=np.roll(h,-3*Q,1)-np.roll(h,3*Q,1);gy=np.roll(h,-3*Q,0)-np.roll(h,3*Q,0);lit=np.clip((gx*.55+gy*.85)*edge*1.6,-1,1)
    stroke=noise(*grain,oct=3,g=.6,seed=61);band=ss(.42,.47,stroke)*.5+ss(.60,.64,stroke)*.5
    c=c*(.76+.46*band)[...,None]
    c=lerp(c,c*[.50,.52,.72],np.clip(-wide*edge*1.5,0,.75));c=lerp(c,c*[.62,.64,.80],np.clip(-lit,0,1)*.6)
    c=lerp(c,c*[2.1,1.9,1.6]+[.045,.040,.034],np.clip(lit,0,1)*.85);c=lerp(c,c*1.7+.03,ss(.02,.11,near*edge)*.35)
    # Cracks are drawn again on top with a fine dark brush.
    c=lerp(c,c*[.30,.27,.30],line)
    grey=c.mean(2,keepdims=True);c=np.clip(grey+(c-grey)*1.6,0,1);return c*before/c.mean()
def add(col,h,depth,rough,edge=1.,grain=(40,9)):
    ao=np.clip(1-(blur(h,14)-h)*2.6,.25,1.12);ao*=np.clip(1-(blur(h,4)-h)*2.2,.4,1.1);c=np.clip(col*ao[...,None],0,1)
    c=np.clip(paint(c,h,edge,grain),0,1);h=.35*h+.65*strokes([h],4)[0]
    gx=(np.roll(h,-1,1)-np.roll(h,1,1))*S/2*depth;gy=(np.roll(h,-1,0)-np.roll(h,1,0))*S/2*depth;n=np.dstack([-gx,-gy,np.ones_like(h)]);n/=np.linalg.norm(n,axis=2,keepdims=True)
    out.append((c,n,np.clip(rough,0,1)))
fine=noise(90,oct=3,seed=3);mid=noise(18,seed=4);big=noise(4,seed=5)
# 0 cobbles sunk in mud
f1,f2,i=voronoi(9,11,.72,2);e=f2-f1;dome=ss(.03,.42,e);lift=pick(i,1);h=dome*(.62+.38*lift)+.10*mid*dome+.03*fine
st=lerp([.21,.20,.20],[.40,.37,.33],pick(i,2));st=st*(.72+.35*mid+.22*fine)[...,None];mud=lerp([.060,.047,.036],[.135,.105,.075],noise(30,seed=7));m=ss(.10,.30,e);c=lerp(mud,st,m);mo=ss(.55,.75,noise(7,seed=8))*(1-dome*.7);c=lerp(c,[.085,.105,.045],mo*.7);add(c,h,.045,.9-.38*m*(.4+.6*lift)+.1*mid)
# 1 coursed rubble wall
rows=8;y=Y*rows+(noise(5,seed=11)-.5)*.16;ri=np.floor(y).astype(int);fy=y-ri;ri%=rows;r=np.random.default_rng(12);edges=[np.sort((np.arange(5)+r.random(5)*.55+r.random())/5%1) for _ in range(rows)];d=np.full((S,S),9.);bid=np.zeros((S,S),int);xx=(X+(noise(5,seed=13)-.5)*.02)%1
for k in range(rows):
    ee=edges[k];q=ri==k;dd=np.min([np.minimum(np.abs(xx-v),1-np.abs(xx-v)) for v in ee],axis=0)*rows;d=np.where(q,dd,d);bid=np.where(q,k*6+np.searchsorted(ee,xx)%5,bid)
e=np.minimum(d,np.minimum(fy,1-fy)*1.0);chip=noise(26,seed=14)*.09;face=ss(.03,.16,e-chip+.03);h=face*(.7+.3*pick(bid,3))+.16*mid*face+.05*fine;c=lerp([.20,.195,.20],[.36,.33,.295],pick(bid,4))*(.66+.42*mid+.25*fine)[...,None];c=lerp(np.array([.10,.09,.08])*(.7+.6*fine)[...,None],c,ss(.03,.11,e-chip+.03));c=lerp(c,[.10,.115,.06],ss(.55,.8,big)*.5);add(c,h,.032,.86-.12*mid)
# 2 weathered timber, grain along V
g=noise(70,3,5,.62,21);g2=noise(150,5,3,.6,22);warp=noise(5,2,3,seed=23);ring=.5+.5*np.sin((X*26+warp*5.5)*2*np.pi);cr=ss(.70,.80,noise(44,2,4,.6,24));h=.5*g+.2*g2+.22*ring-.75*cr;c=lerp([.095,.066,.047],[.30,.215,.15],np.clip(g*.75+ring*.25,0,1))*(.75+.4*g2)[...,None];c=lerp(c,[.025,.018,.014],cr*.9);c=lerp(c,[.27,.26,.245],ss(.55,.85,noise(9,3,seed=25))*.32);add(c,h,.018,.88-.1*g,.7,(90,3))
# 3 lime plaster falling off brick
bx=X*7;by=Y*18;bi=np.floor(by).astype(int);bx=bx+.5*(bi%2);bj=np.floor(bx).astype(int)%7;bd=np.minimum(np.minimum(bx%1,1-bx%1)*2.5,np.minimum(by%1,1-by%1));br=ss(.08,.2,bd-noise(40,seed=31)*.06);bb=(bi%18)*7+bj;brick=lerp([.17,.075,.05],[.30,.15,.10],pick(bb,6))*(.7+.5*mid)[...,None];brick=lerp([.17,.155,.135],brick,br)
hole=ss(.66,.70,noise(4,oct=6,g=.6,seed=32));pl=lerp([.40,.345,.275],[.60,.54,.45],noise(5,oct=6,seed=33))*(.82+.2*fine+.1*mid)[...,None];stain=ss(.45,.9,noise(26,2,4,seed=34));pl=lerp(pl,np.array([.22,.185,.145]),stain*.5);cf1,cf2,_=voronoi(6,6,.9,35);crack=(1-ss(.0,.022,cf2-cf1))*ss(.45,.6,noise(5,seed=36));pl=pl*(1-.6*crack)[...,None];c=lerp(pl,brick,hole);h=(1-hole)*(.8+.12*mid+.05*fine-.25*crack)+hole*(.25*br+.1*mid);add(c,h,.03,.93-.04*mid)
# 4 split slates in overlapping courses
rows=9;y=Y*rows;ri=np.floor(y).astype(int)%rows;fy=y%1;cols=8;x=X*cols+.5*(ri%2);ci=np.floor(x).astype(int)%cols;fx=x%1;t=ri*cols+ci;low=pick(t,7)*.16+noise(30,seed=41)*.07;side=ss(.0,.05,np.minimum(fx,1-fx)-.012);cut=ss(low,low+.03,fy);h=(.25+.6*fy*0+.7*(1-fy))*side*cut+.10*noise(60,20,4,seed=42)+.12*pick(t,8);c=lerp([.075,.082,.10],[.20,.205,.225],pick(t,9))*(.7+.45*mid+.2*fine)[...,None];c=lerp(c,[.13,.12,.06],ss(.68,.85,noise(14,seed=43))*.55);c=c*(.30+.70*side*(.45+.55*cut))[...,None];add(c,h,.03,.72-.12*mid)
# 5 forest floor: earth, pebbles, dead leaves
p1,p2,pi_=voronoi(26,26,.95,51);peb=(pick(pi_,10)>.8)*ss(.42,.18,p1);n=noise(12,oct=7,g=.62,seed=52);c=lerp([.045,.038,.028],[.155,.125,.082],n)*(.7+.5*fine)[...,None];c=lerp(c,[.075,.085,.036],ss(.5,.72,noise(6,oct=6,seed=53))*.75);h=.45*n+.12*fine+.35*peb;c=lerp(c,lerp([.18,.17,.155],[.30,.275,.24],pick(pi_,11)),peb)
for q in range(620):
    cx,cy,a,l=rng.random()*S,rng.random()*S,rng.random()*np.pi,rng.uniform(9,21)*Q;R=int(l)+2;yy,xx_=np.mgrid[-R:R+1,-R:R+1];u=(xx_*np.cos(a)+yy*np.sin(a))/l;v=(-xx_*np.sin(a)+yy*np.cos(a))/(l*.42);mk=(np.abs(v)<(1-u*u)*.95)&(np.abs(u)<1);iy=(int(cy)+yy)%S;ix=(int(cx)+xx_)%S;k=[(.13,.07,.03),(.10,.055,.028),(.08,.055,.035),(.15,.095,.04)][q%4];sh=(.65+.5*(1-np.abs(v))+.25*u)*rng.uniform(.5,1);c[iy[mk],ix[mk]]=np.array(k)*sh[mk][:,None];h[iy[mk],ix[mk]]=.62+.12*(1-np.abs(v[mk]))+.1*u[mk]
add(c,h,.02,.95-.1*n,.7,(26,26))
D=os.environ.get('RICH','/home/claude/Echoes-of-the-Veil/assets/')+'materials/';os.makedirs(D,exist_ok=True)
col=np.concatenate([np.dstack([np.clip(c,0,1)**(1/2.2)]) for c,_,_ in out]);Image.fromarray((col*255).astype(np.uint8)).save(D+'surfaces_color.webp',quality=86,method=5)
nr=np.concatenate([np.array(Image.fromarray((np.dstack([n[...,0]*.5+.5,n[...,1]*.5+.5,r])*255).astype(np.uint8)).resize((512*Q,512*Q),Image.LANCZOS)) for _,n,r in out]);Image.fromarray(nr).save(D+'surfaces_relief.webp',quality=92,method=5)
Image.fromarray((np.concatenate([np.concatenate([(np.clip(o[0],0,1)**(1/2.2)*255).astype(np.uint8)[::2,::2] for o in out[a:a+3]],1) for a in(0,3)])).astype(np.uint8)).save('/tmp/art/tiles.jpg')
