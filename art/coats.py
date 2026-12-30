# The figures of the coats, one per channel: stripes, rosettes, dapples. They
# repeat on every side. Writes assets/materials/coats.webp. Needs numpy, Pillow.
import os
import numpy as np
from PIL import Image
N=512;rng=np.random.default_rng(5);y,x=np.mgrid[0:N,0:N]/N
st=lambda a,b,v:np.clip((v-a)/(b-a),0,1)**2*(3-2*np.clip((v-a)/(b-a),0,1))
def noise(f,seed):
    r=np.random.default_rng(seed);g=r.random((f,f));u=x*f;v=y*f;i=np.floor(u).astype(int);j=np.floor(v).astype(int);a=u-i;b=v-j;a=a*a*(3-2*a);b=b*b*(3-2*b)
    q=lambda j,i:g[j%f,i%f];return (q(j,i)*(1-a)+q(j,i+1)*a)*(1-b)+(q(j+1,i)*(1-a)+q(j+1,i+1)*a)*b
def cells(n,seed,squash=1.,loose=.62):
    # Distance to the nearest of a jittered grid of points, and its number.
    r=np.random.default_rng(seed);px=(np.tile(np.arange(n),(n,1))+.5*(np.arange(n)[:,None]%2)+.5*loose*(r.random((n,n))-.5)*2)/n;py=(np.tile(np.arange(n)[:,None],(1,n))+.5+.5*loose*(r.random((n,n))-.5)*2)/n
    best=np.full((N,N),9.);who=np.zeros((N,N),int)
    for j in range(n):
        for i in range(n):
            dx=(x-px[j,i]+.5)%1-.5;dy=(y-py[j,i]+.5)%1-.5;d=np.hypot(dx*n,dy*n*squash);m=d<best;best=np.where(m,d,best);who=np.where(m,j*n+i,who)
    return best,who
warp=(noise(4,1)-.5)*.9+(noise(9,2)-.5)*.4
s=np.sin(2*np.pi*(x*9+warp*1.5));gate=noise(6,3)+.35*np.sin(2*np.pi*(y*2+x*4.5));stripes=st(.25,.55,s-.55*st(.72,.98,gate)+.22*(noise(20,4)-.5))
d,w=cells(7,6);d=d+.16*(noise(24,7)-.5);a=noise(30,8);ring=st(.2,.26,d)*st(.43,.37,d)*st(.27,.42,a);small,_=cells(17,9);gap=st(.58,.68,d)*st(.2,.14,small);ros=np.clip(np.maximum(ring,gap*.9)+.3*st(.24,.18,d),0,1)
d,_=cells(9,12);d=d+.2*(noise(18,13)-.5);dap=1-st(.24,.5,d)
o=np.stack([stripes,ros,dap],-1);im=Image.fromarray((o*255).astype('uint8'));im.save(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','materials','coats.webp'),quality=82)
