# Menu symbols: flat glyphs from Material Design Icons turned into worn relief.
# usage: emblems.py <icons.json of @iconify-json/mdi> <work directory>
import json,sys,subprocess,numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt,gaussian_filter
icons=json.load(open(sys.argv[1]))['icons'];work=sys.argv[2]
NAMES='''sword sword-cross axe-battle fencing knife axe hammer shield shield-sun crosshairs flash run-fast
wizard-hat domino-mask tree cross-celtic skull skull-crossbones bone coffin heart heart-plus heart-pulse water
bat paw cat eye leaf human-male pickaxe ghost creation star-four-points pentagram star-crescent
bell bell-ring music-note waves circle-double timer-sand sync radar flare feather mushroom candelabra
book-open-variant script-text compass-rose map-marker-path grave-stone drama-masks castle crown lighthouse-on water-well bridge church
stairs-down white-balance-sunny candle hand-coin torch handshake sack treasure-chest link-variant cog circle-multiple diamond-stone
star anvil mortar-pestle bottle-tonic-plus image-size-select-actual speedometer account-group gesture-tap gesture-swipe-horizontal gesture-pinch lock lock-open-variant
check-bold close-thick door-open undo-variant help-circle flower scale-balance forest ring necklace snowflake key'''.split()
C=128;W=12;R=(len(NAMES)+W-1)//W;S=4
body=''.join(f'<g transform="translate({i%W*C+16},{i//W*C+16}) scale(4)" fill="#fff" color="#fff">{icons[n]["body"]}</g>' for i,n in enumerate(NAMES))
open(work+'/sheet.html','w').write(f'<body style="margin:0;background:#000"><svg width="{W*C}" height="{R*C}">{body}</svg>')
open(work+'/sheet.cjs','w').write(f"const {{chromium}}=require('playwright');(async()=>{{const b=await chromium.launch();const p=await b.newPage({{viewport:{{width:{W*C},height:{R*C}}},deviceScaleFactor:2}});await p.goto('file://{work}/sheet.html');await p.screenshot({{path:'{work}/sheet.png'}});await b.close()}})()")
subprocess.run(['node',work+'/sheet.cjs'],check=True,cwd='/tmp')
m=np.asarray(Image.open(work+'/sheet.png').convert('L'))/255.
rng=np.random.default_rng(3)
def relief(mask,edge,grain=.05):
    d=distance_transform_edt(mask>.5);h=np.sqrt(np.clip(1-(1-np.clip(d/edge,0,1))**2,0,1))*edge*.75
    h=gaussian_filter(h,1.6)+grain*8*gaussian_filter(rng.standard_normal(mask.shape),3)*3
    gy,gx=np.gradient(h);n=np.stack([-gx,-gy,np.ones_like(h)],-1);n/=np.linalg.norm(n,axis=-1,keepdims=True)
    l=np.array([-.45,-.68,.58]);diff=np.clip(n@(l/np.linalg.norm(l)),0,1);v=np.array([0,0,1]);half=(l/np.linalg.norm(l)+v);half/=np.linalg.norm(half)
    return np.clip(.24+.72*diff+.55*np.clip(n@half,0,1)**38,0,1.25)
light=relief(m,9.)
rgb=np.stack([light]*3,-1)
# Dark outline and drop shadow, so a symbol reads on any ground.
sh=np.clip(gaussian_filter(np.roll(m,(5,2),(0,1)),4)*1.25,0,1)*.8
a=m+sh*(1-m);col=rgb*(m/np.maximum(a,1e-4))[...,None]
def half(x):return (x[::2,::2]+x[1::2,::2]+x[::2,1::2]+x[1::2,1::2])/4
sheet=np.concatenate([half(col*a[...,None])/np.maximum(half(a),1e-4)[...,None],half(a)[...,None]],-1)
# Three discs of 256: the medallion, its enamel to tint, the glow of a choice.
def disc(k):
    N=512;y,x=np.mgrid[0:N,0:N]-255.5;r=np.hypot(x,y)
    out=np.zeros((N,N,4))
    if k==0:
        ring=((r<232)&(r>196)).astype(float);v=relief(gaussian_filter(ring,1),17,.12);out[...,:3]=v[...,None]*np.array([.80,.62,.38]);
        gap=(r<=198);out[gap]=(.03,.025,.035,0);out[...,3]=np.clip(234-r,0,1)
        for i in range(8):
            t=i*np.pi/4;q=np.hypot(x-214*np.cos(t),y-214*np.sin(t));s=np.clip(13-q,0,1);out[...,:3]=out[...,:3]*(1-s[...,None])+s[...,None]*np.clip(1.25-(q+.35*(x-214*np.cos(t))+.5*(y-214*np.sin(t)))/16,0.15,1.3)[...,None]*np.array([.95,.78,.5])
        soft=np.exp(-np.clip(r-232,0,None)/9)*.6;out[...,3]=np.maximum(out[...,3],soft*(r>=232));out[r>=233,:3]=0;out[gap,3]=1
    elif k==1:
        q=np.hypot(x,y-60)/215;out[...,:3]=np.clip(1.05-.95*q,.06,1)[...,None];out[...,:3]*=(1+.10*gaussian_filter(rng.standard_normal((N,N)),4)*8)[...,None];rim=np.clip((r-176)/22,0,1);out[...,:3]*=(1-.75*rim)[...,None];out[...,3]=np.clip(198-r,0,1)
    else:
        g=np.exp(-((r-226)/15.)**2);out[...,:3]=1;out[...,3]=g*.95+.25*np.exp(-((r-226)/34.)**2)
    out=np.clip(out,0,1);A=out[...,3];P=out[...,:3]*A[...,None]
    return np.concatenate([half(P)/np.maximum(half(A),1e-4)[...,None],half(A)[...,None]],-1)
low=np.zeros((256,W*C,4))
for k in range(3):low[:,k*256:k*256+256]=disc(k)
full=np.concatenate([sheet,low]);im=Image.fromarray((np.clip(full,0,1)*255).astype('uint8'),'RGBA')
im.save('assets/icons/emblems_icons.webp',lossless=False,quality=92,alpha_quality=95,exact=True);print(im.size,R)
body='extends RefCounted\n\n# Written by art/emblems.py: where each symbol stands on the sheet.\nconst CELL := 128\nconst COLUMNS := %d\nconst ROWS := %d\nconst NAMES := [%s]\n'%(W,R,','.join('"%s"'%n for n in NAMES))
open('emblem_names.gd','w').write(body)
bg=Image.new('RGBA',im.size,(34,28,38,255));bg.alpha_composite(im);bg.convert('RGB').save(work+'/view.jpg')
