# Wood for floors, hulls and stalls: grain along the picture, a few knots, thin
# splits. Only light and dark, the game gives the colour. Repeats on all sides.
# python boards.py assets/materials/boards.webp     needs numpy, scipy, pillow
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
W,H=256,512
rng=np.random.default_rng(11)
def soft(y,x):
    a=gaussian_filter(rng.normal(size=(H,W)),(y,x),mode="wrap");return a/a.std()
v,u=np.mgrid[0:H,0:W].astype(float)
# The rings, pushed aside by the knots.
bend=5.*soft(70,18);knot=np.zeros((H,W))
for _ in range(4):
    x,y,s=rng.uniform(0,W),rng.uniform(0,H),rng.uniform(4,8)
    dx=(u-x+W/2)%W-W/2;dy=((v-y+H/2)%H-H/2)/2.6
    d=np.hypot(dx,dy);knot=np.maximum(knot,np.exp(-(d/s)**2))
    bend+=np.sign(dx)*s*1.5*np.exp(-(d/(s*2.4))**2)
rows=gaussian_filter(rng.normal(size=(1,W)),(0,1.3),mode="wrap")[0];rows/=rows.std()
wide=gaussian_filter(rng.normal(size=(1,W)),(0,7),mode="wrap")[0];wide/=wide.std()
at=(u-bend)%W
ring=np.interp(at.ravel(),np.arange(W+1),np.append(rows,rows[0])).reshape(H,W)
broad=np.interp(at.ravel(),np.arange(W+1),np.append(wide,wide[0])).reshape(H,W)
split=np.clip(soft(34,.7)-2.1,0,1)
p=.70+.075*ring+.07*broad+.05*soft(26,.8)+.03*soft(60,40)-.34*knot-.45*split
Image.fromarray(np.uint8(np.clip(p,.08,1)*255)).convert("RGB").save(sys.argv[1],quality=86,method=6)
