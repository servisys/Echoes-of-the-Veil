# Collects what the other scripts made with BIG=2 into the finer files of the
# installed game: characters/ and materials/ under /tmp/rich/rich.
# python rich.py <foe or person> ...
import glob,os,shutil,sys
import numpy as np
from PIL import Image
Image.MAX_IMAGE_PIXELS=None
OUT='/tmp/rich/rich/';C=OUT+'characters/';os.makedirs(C,exist_ok=True);os.makedirs(OUT+'materials',exist_ok=True)
def webp(src,dst,size,q):
    if os.path.exists(dst) and os.path.getmtime(dst)>os.path.getmtime(src):return
    im=Image.open(src).convert('RGB')
    if im.width!=size:im=im.resize((size,size),Image.LANCZOS)
    im.save(dst,quality=q,method=4)
for f in glob.glob('/tmp/rich/classi/*')+glob.glob('/tmp/rich/altri/*'):shutil.copy2(f,C)
for f in glob.glob('/tmp/rich/materials/*'):shutil.copy2(f,OUT+'materials/')
for g in('garb','gear'):
    if os.path.exists('/tmp/garb/garb.glb'):
        for k in('color','orm'):webp(f'/tmp/garb/{g}_{k}.png',C+f'{g}_{k}.webp',4096 if k=='color' else 2048,86)
if os.path.exists('/tmp/garb/garb.glb'):shutil.copy2('/tmp/garb/garb.glb',C)
for f in glob.glob('/tmp/rich/linen/*'):shutil.copy2(f,C)
if os.path.exists('/tmp/wear/wear_color.png'):
    for k in('color','normal','orm'):webp(f'/tmp/wear/wear_{k}.png',C+f'wear_{k}.webp',2048,88)
    shutil.copy2('/tmp/wk/assets/characters/wear.glb',C)
for n in sys.argv[1:]:
    for k in('color','normal','orm'):webp(f'/tmp/art/out/{n}_{k}.png',C+f'{n}_{k}.webp',min(4096 if k=='color' else 2048,Image.open(f'/tmp/art/out/{n}_{k}.png').width),88)
    for g in(n+'.glb',n+'_props.glb'):
        if os.path.exists('/tmp/art/glb/'+g):shutil.copy2('/tmp/art/glb/'+g,C)

# The finer relief also catches the grid of the sheets the cloth was cut from,
# which reads as streaks. Cloth is smoothed: its thread comes from weave.webp.
from scipy.ndimage import gaussian_filter as G
for g in('garb','gear'):
    n=np.asarray(Image.open(f'/tmp/garb/{g}_normal.png').convert('RGB').resize((2048,2048),Image.LANCZOS)).astype('f4')/127.5-1
    o=np.asarray(Image.open(f'/tmp/garb/{g}_orm.png').convert('RGB').resize((2048,2048),Image.BOX)).astype('f4')/255
    w=G(np.clip((o[...,1]-.70)/.08,0,1)*np.clip(1-o[...,2]*4,0,1),1.5)[...,None]
    s=np.dstack([G(n[...,k],5) for k in range(3)]);m=n*(1-w)+s*w;m/=np.linalg.norm(m,axis=2,keepdims=True)+1e-6
    Image.fromarray(((m*.5+.5)*255).round().clip(0,255).astype('u1')).save(f'/tmp/rich/rich/characters/{g}_normal.webp',quality=88,method=4)
