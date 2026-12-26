# A square of woven cloth that repeats, for garb.gdshader: relief in red and
# green, shade in blue.  python weave.py
import os,numpy as np
from PIL import Image,ImageFilter
n=256;k=16;y,x=np.mgrid[0:n,0:n].astype(np.float32);u=x*k/n;v=y*k/n;over=(np.floor(u)+np.floor(v))%2
thread=lambda p,q:np.sin((p%1)*np.pi)**.6*np.sin((q%1)*np.pi*.9+.15)**.35
rng=np.random.default_rng(4);h=np.where(over>0,thread(v,u),thread(u,v))
h=h+(np.asarray(Image.fromarray((rng.random((n,n))*255).astype('u1')).filter(ImageFilter.GaussianBlur(1)),np.float32)/255-.5)*.5
slub=np.repeat(rng.random((k,1)),n//k,0)*.5+np.repeat(rng.random((1,k)),n//k,1)*.5
dx=np.roll(h,-1,1)-np.roll(h,1,1);dy=np.roll(h,-1,0)-np.roll(h,1,0);N=np.dstack([-dx*.9,dy*.9,np.ones_like(h)]);N/=np.linalg.norm(N,axis=2,keepdims=True)
o=np.dstack([N[...,0]*.5+.5,N[...,1]*.5+.5,np.clip(.30+.55*h*(.75+.5*slub),0,1)])
Image.fromarray((o*255).astype('u1')).save(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','materials','weave.webp'),quality=90,method=6)
