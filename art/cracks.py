# Broken ground under a coming blow: wide cracks, fine cracks and soot.
import numpy as np
from PIL import Image
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter,map_coordinates
N=512;rng=np.random.default_rng(7)
def cloud(s):
    a=gaussian_filter(rng.standard_normal((N,N)),s,mode='wrap');return (a-a.min())/(a.max()-a.min())
y,x=np.mgrid[0:N,0:N].astype(float)
def cells(n,bend):
    g=(np.stack(np.meshgrid(np.arange(n),np.arange(n)),-1).reshape(-1,2)+.5+rng.uniform(-.42,.42,(n*n,2)))*N/n
    pts=np.concatenate([g+(i*N,j*N) for i in(-1,0,1) for j in(-1,0,1)])
    q=np.stack([x+(cloud(9)-.5)*bend+(cloud(3)-.5)*bend*.35,y+(cloud(9)-.5)*bend+(cloud(3)-.5)*bend*.35],-1).reshape(-1,2)
    d,i=cKDTree(pts).query(q,k=2);a,b=pts[i[:,0]],pts[i[:,1]]
    # Distance from the border between the two nearest cells.
    return (((b-a)/np.linalg.norm(b-a,axis=1)[:,None]*((a+b)/2-q)).sum(1)).reshape(N,N)
wide=cells(6,60);thin=cells(15,26);w=cloud(22)
r=np.clip(1-wide/(2.5+5*w),0,1)**1.3+.32*np.exp(-np.clip(wide,0,None)/11)
g=np.clip(1-thin/(1.4+3*cloud(16)),0,1)
b=.6*cloud(20)+.3*cloud(7)+.1*cloud(2);b=(b-b.min())/(b.max()-b.min())
im=(np.stack([np.clip(r,0,1),g,b],-1)*255).astype('uint8');Image.fromarray(im).save('assets/materials/cracks.png')
