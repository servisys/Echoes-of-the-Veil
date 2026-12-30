# Draws the worn runner of the archive: woven border, medallions, bare threads.
import numpy as np
from PIL import Image,ImageFilter
rng=np.random.default_rng(1207)
import os
Q=int(os.environ.get('BIG','1'))**2
W,H=256,1024
BW,BH=W*Q,H*Q
y,x=np.mgrid[0:BH,0:BW].astype(np.float32)/Q
u=np.abs(x-W/2+.5)/(W/2); v=np.mod(y,256)/256
def noise(cw,ch):
    a=Image.fromarray((rng.random((ch,cw))*255).astype(np.uint8)).resize((BW,BH),Image.BICUBIC)
    return np.asarray(a,np.float32)/255
wine=np.array([104,20,26.]);deep=np.array([52,10,20.]);gold=np.array([176,126,58.]);ink=np.array([24,18,30.])
c=np.ones((BH,BW,3),np.float32)*wine
def put(m,k): c[m]=k
d=u*1.0+np.abs(v-.5)*2.1
put(d<.86,deep);put((d<.86)&(d>.80),gold);put((d<.62)&(d>.57),gold);put(d<.34,wine*1.15);put((d<.2),gold);put(d<.12,ink)
leaf=np.sin(x*.16)*np.sin(y*.147)>.62
put(leaf&(d>.92)&(u<.74),gold*.72)
put(u>.78,ink);put((u>.78)&(u<.80),gold);put((u>.95)&(u<.97),gold)
zig=np.abs(np.mod(y,48)/24-1)*.1+.82
put(np.abs(u-zig)<.018,gold);put(((np.mod(y,48)-24)**2+((u-.92)*128)**2)<14,wine*1.4)
thread=.82+.16*np.sin(x*np.pi/1.5)*np.cos(y*np.pi/1.5)+.1*np.kron(rng.random((H,W)),np.ones((Q,Q)))
wear=noise(8,30)*.6+noise(40,160)*.4
c*=thread[...,None]*(.62+.55*noise(5,18))[...,None]
bare=np.clip((wear-.60)*6,0,1)[...,None]*np.clip(1.2-u*.8,0,1)[...,None]
c=c*(1-bare*.7)+np.array([74,60,50.])*thread[...,None]*bare*.7
Image.fromarray(np.clip(c,0,255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(.5)).save(os.environ.get('RICH','assets/')+'materials/rug.webp',quality=86)
