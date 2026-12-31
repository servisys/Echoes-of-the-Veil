# The clouds of every sky, worked out once: rays through a bank of cloud with a
# low sun behind it. One picture for all the lands and hours, because it holds
# no colour: red is the light of the sun that comes through, green how much the
# cloud covers, blue the light it takes from the rest of the sky.
# heavens.gdshader dyes it. Across: the way round, the sun in the middle.
# Up: how high one looks, the horizon at the bottom, more room for what is low.
# python clouds.py [width]     needs numpy, numba, pillow
import os,sys
import numpy as np
from numba import njit,prange
from PIL import Image
W=int(sys.argv[1]) if len(sys.argv)>1 else 4096
H=W//4
rng=np.random.default_rng(7)

def perlin(n,f):
    """Gradient noise that repeats, n points a side, f cells a side."""
    g=rng.normal(size=(f,f,f,3));g/=np.linalg.norm(g,axis=3,keepdims=True)
    t=np.arange(n)*f/n;i=t.astype(int);r=(t-i).astype('f4');s=r*r*r*(r*(r*6-15)+10);out=0
    for a in(0,1):
        for b in(0,1):
            for c in(0,1):
                v=g[np.ix_((i+a)%f,(i+b)%f,(i+c)%f)]
                d=v[...,0]*(r-a)[:,None,None]+v[...,1]*(r-b)[None,:,None]+v[...,2]*(r-c)[None,None,:]
                w=(s if a else 1-s)[:,None,None]*(s if b else 1-s)[None,:,None]*(s if c else 1-s)[None,None,:]
                out=out+d*w
    return out.astype('f4')
def worley(n,f):
    """1 at the heart of a cell, 0 at its border: the puffs."""
    from scipy.spatial import cKDTree
    c=(np.stack(np.meshgrid(*[np.arange(f)]*3,indexing='ij'),-1)+rng.random((f,f,f,3)))/f
    t=np.arange(n)/n;q=np.stack(np.meshgrid(t,t,t,indexing='ij'),-1).reshape(-1,3)
    d=cKDTree(c.reshape(-1,3),boxsize=1.).query(q,workers=-1)[0].reshape(n,n,n)
    return np.clip(1-d*f/1.1,0,1).astype('f4')
def level(x):
    lo,hi=np.percentile(x,[1,99]);return np.clip((x-lo)/(hi-lo),0,1).astype('f4')
N=128
smooth=level(perlin(N,3)+.5*perlin(N,6)+.25*perlin(N,12)+.12*perlin(N,24))
puff=.6*worley(N,5)+.27*worley(N,10)+.13*worley(N,20)
shape=level(smooth*.62+puff*.75)
fine=level(.55*worley(N,8)+.3*worley(N,16)+.15*worley(N,32))
wide=level(perlin(N,2)+.6*perlin(N,4)+.3*perlin(N,8))[:,:,0]

@njit(fastmath=True)
def tri(v,x,y,z):
    n=v.shape[0];x=(x%1.)*n;y=(y%1.)*n;z=(z%1.)*n
    i=int(x);j=int(y);k=int(z);x-=i;y-=j;z-=k;i%=n;j%=n;k%=n;a=(i+1)%n;b=(j+1)%n;c=(k+1)%n
    return ((v[i,j,k]*(1-x)+v[a,j,k]*x)*(1-y)+(v[i,b,k]*(1-x)+v[a,b,k]*x)*y)*(1-z)+((v[i,j,c]*(1-x)+v[a,j,c]*x)*(1-y)+(v[i,b,c]*(1-x)+v[a,b,c]*x)*y)*z
@njit(fastmath=True)
def bi(v,x,y):
    n=v.shape[0];x=(x%1.)*n;y=(y%1.)*n;i=int(x);j=int(y);x-=i;y-=j;i%=n;j%=n;a=(i+1)%n;b=(j+1)%n
    return (v[i,j]*(1-x)+v[a,j]*x)*(1-y)+(v[i,b]*(1-x)+v[a,b]*x)*y
LOW,TOP=1.1,4.3
@njit(fastmath=True)
def dense(x,y,z,close,shape,fine,wide):
    """Water in a point, kilometres. Flat below, heaped above."""
    h=(z-LOW)/(TOP-LOW)
    if h<=0. or h>=1.:return 0.
    cover=bi(wide,x/61.,y/61.)
    tall=.22+.78*cover
    form=min(1.,h/.09)*max(0.,1.-max(0.,(h/tall-.35)/.65))
    if form<=0.:return 0.
    d=tri(shape,x/9.5,y/9.5,z/9.5)*form**.6-(.70-.36*cover)
    if d<=0.:return 0.
    if close:d-=.23*(1.-min(1.,d*3.))*(1.-tri(fine,x/2.1,y/2.1,z/2.1))
    return max(0.,d)*2.6
@njit(parallel=True,fastmath=True)
def march(W,H,shape,fine,wide,sun):
    out=np.zeros((H,W,3),np.float32);EARTH=6371.
    for r in prange(H):
        up=((r+.5)/H)**1.45*np.pi/2;se=np.sin(up);ce=np.cos(up)
        for c in range(W):
            az=((c+.5)/W-.5)*2*np.pi;dx=ce*np.sin(az);dy=ce*np.cos(az);dz=se
            # Where the ray meets the two shells around the round earth.
            b=EARTH*dz;t0=-b+np.sqrt(b*b+2*EARTH*LOW+LOW*LOW);t1=-b+np.sqrt(b*b+2*EARTH*TOP+TOP*TOP)
            t1=min(t1,t0+32.);steps=int(56+60*(1-se));dt=(t1-t0)/steps
            cos_=dx*sun[0]+dy*sun[1]+dz*sun[2]
            T=1.;S=0.;A=0.;t=t0+dt*np.random.random()
            for k in range(steps):
                x=dx*t;y=dy*t;z=np.sqrt((EARTH+dz*t)**2+(ce*t)**2)-EARTH
                d=dense(x,y,z,True,shape,fine,wide)
                if d>0.:
                    # What the sun has left when it gets here.
                    o=0.;l=.13;s=0.
                    for q in range(6):
                        s+=l;o+=dense(x+sun[0]*s,y+sun[1]*s,z+(sun[2]+.12)*s,q<2,shape,fine,wide)*l;l*=1.75
                    e=0.;a=1.;g=.78;w=1.
                    for q in range(3):
                        ph=.72*(1-g*g)/(1+g*g-2*g*cos_)**1.5*.25+.28*(1-.09)/(1.09+.6*cos_)**1.5*.25
                        e+=w*np.exp(-o*7.*a)*ph;a*=.32;g*=.5;w*=.62
                    h=(z-LOW)/(TOP-LOW);take=1.-np.exp(-d*7.*dt)
                    S+=T*take*e;A+=T*take*(.30+.70*h)*(.45+.55*np.exp(-d*2.));T*=1.-take
                    if T<.01:break
                t+=dt
            # High thin ice above everything, combed by the wind.
            t2=-b+np.sqrt(b*b+2*EARTH*8.5);x=dx*t2;y=dy*t2
            v=bi(wide,x/90.+.3,y/34.)*.6+tri(shape,x/52.,y/9.,.4)*.4;ice=max(0.,v-.47)*.75*min(1.,se*9.)
            S+=T*ice*(.10+.5*max(0.,cos_)**6);A+=T*ice*.5;T*=1.-ice*.55
            # What is far drowns in the air.
            f=np.exp(-(t0/42.)**1.6)
            out[r,c,0]=S*f;out[r,c,1]=(1.-T)*f;out[r,c,2]=A*f
    return out
el=np.radians(9.);sun=np.array([0.,np.cos(el),np.sin(el)])
v=march(W*3//2,H*3//2,shape,fine,wide,sun)
# Counted finer and brought back, so that the small puffs do not flicker.
v=np.dstack([np.asarray(Image.fromarray(v[...,k]).resize((W,H),Image.LANCZOS)) for k in range(3)])
print('light',np.percentile(v[...,0],[50,90,99,99.9]).round(3),'cover',v[...,1].mean().round(3),'sky',v[...,2].max().round(3))
# The light is kept as a root, so that the dark parts have enough steps.
v[...,0]=np.sqrt(np.clip(v[...,0]/1.2,0,1))
im=Image.fromarray((np.clip(v[::-1],0,1)*255+.5).astype('u1'))
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','materials','')
if W<2048:im.save('/tmp/clouds.png')
else:im.save(D+'clouds.webp',quality=94,method=6)
