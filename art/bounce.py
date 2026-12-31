"""Light that bounces in the archive, worked out once: paths of light through
the hall as art/bounce.gd wrote it down, kept as a small grid that the stones
read (masonry.gdshader). For the devices that cannot follow rays by themselves.
usage: bounce.py PIECES.json OUT.webp [paths]"""
import json,sys
import numpy as np
from numba import njit,prange
from PIL import Image

data=json.load(open(sys.argv[1]));paths=int(sys.argv[3]) if len(sys.argv)>3 else 400
CELL=.2                                  # side of a voxel of the hall
LOW=np.array([-22.,-.4,-21.]);HIGH=np.array([22.,17.,21.])
SIZE=np.ceil((HIGH-LOW)/CELL).astype(int)
GRID=(44,17,42)                          # one reading each metre
lin=lambda c:np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
solid=np.zeros(SIZE,np.uint8);paint=np.zeros((*SIZE,3),np.float32);glow=np.zeros((*SIZE,3),np.float32)
def fill(c,axes,tint,emits):
    half=np.abs(axes).sum(0)/2
    a=np.maximum(np.floor((c-half-LOW)/CELL).astype(int),0);b=np.minimum(np.ceil((c+half-LOW)/CELL).astype(int)+1,SIZE)
    if (b<=a).any(): return
    g=np.stack(np.meshgrid(*[np.arange(a[i],b[i]) for i in range(3)],indexing='ij'),-1)
    p=LOW+(g+.5)*CELL-c;inside=np.ones(g.shape[:3],bool)
    for v in axes:
        n=np.linalg.norm(v)
        inside&=np.abs(p@(v/n))<=max(n/2,CELL*.5)
    g=g[inside];i=tuple(g.T)
    solid[i]=1
    if emits: glow[i]=tint
    else: paint[i]=tint
for q in data['pieces']:
    q=np.array(q);c=lin(q[12:15])
    fill(q[:3],q[3:12].reshape(3,3),c*7. if q[15] else c*.62,q[15])
# The long red rug.
fill(np.array([0,.02,0.]),np.array([[3.5,0,0],[0,.05,0],[0,0,31.]]),np.array([.24,.02,.02]),0)
lamps=np.array(data['lamps']);lamps[:,3:6]=lin(lamps[:,3:6])*lamps[:,6:7]

@njit(cache=True)
def walk(solid,p,d,most):
    size=solid.shape;at=[0,0,0];step=[0,0,0];t=[0.,0.,0.];dt=[0.,0.,0.]
    for i in range(3):
        at[i]=int(np.floor(p[i]));step[i]=1 if d[i]>0 else -1
        dt[i]=abs(1/d[i]) if abs(d[i])>1e-9 else 1e9
        t[i]=((at[i]+1-p[i]) if d[i]>0 else (p[i]-at[i]))*dt[i]
    axis=0
    while True:
        axis=0 if t[0]<t[1] and t[0]<t[2] else (1 if t[1]<t[2] else 2)
        far=t[axis]
        if far>most: return -1,0,0,0,far
        at[axis]+=step[axis];t[axis]+=dt[axis]
        if at[axis]<0 or at[axis]>=size[axis]: return -2,0,0,0,far
        if solid[at[0],at[1],at[2]]: return axis,at[0],at[1],at[2],far

@njit(cache=True)
def given(solid,lamps,p,n,cell):
    out=np.zeros(3)
    for l in range(lamps.shape[0]):
        d=(lamps[l,:3]-p);far=np.sqrt((d*d).sum());r=far/lamps[l,7]
        if r>=1: continue
        d=d/far;c=(d*n).sum()
        if c<=0: continue
        if walk(solid,p/cell,d,max(0.,(far-.7)/cell))[0]!=-1: continue
        a=(1-r**4)**2*max(far,.05)**-lamps[l,8]*c
        for i in range(3): out[i]+=lamps[l,3+i]*a
    return out

@njit(cache=True)
def around(n0,n1,n2):
    u=np.random.random()*2-1;a=np.random.random()*2*np.pi;s=np.sqrt(1-u*u)
    d=np.empty(3);d[0]=n0*1.0001+s*np.cos(a);d[1]=n1*1.0001+u;d[2]=n2*1.0001+s*np.sin(a)
    return d/np.sqrt((d*d).sum())

# What comes to one point from six sides.
@njit(cache=True)
def point(solid,paint,glow,lamps,here,cell,paths,out):
    w=np.zeros(6)
    for k in range(paths):
        d=around(0.,0.,0.);first=d.copy()
        p=here.copy();left=np.ones(3);sum_=np.zeros(3)
        for b in range(5):
            axis,i,j,q,far=walk(solid,p/cell,d,1e6)
            if axis<0: break
            n=np.zeros(3);n[axis]=-1. if d[axis]>0 else 1.
            for c in range(3): sum_[c]+=left[c]*glow[i,j,q,c];left[c]*=paint[i,j,q,c]
            if left.max()<.004: break
            p=p+d*far*cell+n*1e-3
            sum_+=left*given(solid,lamps,p,n,cell)
            d=around(n[0],n[1],n[2])
        for f in range(6):
            c=first[f//2]*(1 if f%2==0 else -1)
            if c>0:
                w[f]+=c
                for i in range(3): out[f,i]+=min(sum_[i],8.)*c
    for f in range(6): out[f]/=max(w[f],1e-9)

@njit(parallel=True,cache=True)
def trace(solid,paint,glow,lamps,gx,gy,gz,cell,paths):
    out=np.zeros((gx,gy,gz,6,3));open_=np.ones((gx,gy,gz),np.uint8)
    for x in prange(gx):
        for y in range(gy):
            for z in range(gz):
                here=np.empty(3);here[0]=x+.5;here[1]=y+.9;here[2]=z+.5
                i=int(here[0]/cell);j=int(here[1]/cell);k=int(here[2]/cell)
                if i>=solid.shape[0] or j>=solid.shape[1] or k>=solid.shape[2] or solid[i,j,k]: open_[x,y,z]=0
                else: point(solid,paint,glow,lamps,here,cell,paths,out[x,y,z])
    return out,open_
from time import time
t=time();lamps[:,:3]-=LOW
out,free=trace(solid,paint,glow,lamps,*GRID,CELL,paths)
print('traced in %.0f s, free %.0f%%'%(time()-t,free.mean()*100),'mean',out[free>0].mean((0,1)))
# Points inside the walls take the light of their neighbours.
for _ in range(4):
    sum_=np.zeros_like(out);n=np.zeros(free.shape)
    for ax in range(3):
        for s in (-1,1):
            f=np.roll(free,s,ax);sum_+=np.roll(out,s,ax)*f[...,None,None];n+=f
    new=(free==0)&(n>0);out[new]=sum_[new]/n[new][:,None,None];free=free|new
enc=np.where(out<=.0031308,out*12.92,1.055*np.maximum(out,1e-9)**(1/2.4)-.055)
enc=np.clip(enc,0,1)
# One picture: a row for each direction, a tile of width by height for each metre of depth.
sheet=np.zeros((GRID[1]*6,GRID[0]*GRID[2],3))
for f in range(6):
    for z in range(GRID[2]): sheet[f*GRID[1]:(f+1)*GRID[1],z*GRID[0]:(z+1)*GRID[0]]=enc[:,:,z,f].transpose(1,0,2)
Image.fromarray((sheet*255+.5).astype(np.uint8)).save(sys.argv[2],lossless=True,quality=100)
print(sheet.shape,'brightest %.2f'%enc.max())
