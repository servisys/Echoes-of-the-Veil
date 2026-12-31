# The map: aerial pictures of the game painted over as an old relief map, and
# the picture of the whole world, in which they lie to scale among
# hills and a dry sea that are invented here.
# usage: atlas.py <folder with the pictures of tests/capture_atlas.gd>
import sys,numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter,median_filter,map_coordinates,distance_transform_edt,zoom
SRC=sys.argv[1];OUT='assets/atlas/'
D=9;HALF=90                                   # dots a metre, metres each side
rng=np.random.default_rng(1225)

def noise(h,w,cell,octaves=5,ridged=False,gain=.5):
    out=np.zeros((h,w),np.float32);amp=1.;tot=0.
    for o in range(octaves):
        c=max(2.,cell/2**o);g=rng.random((int(h/c)+4,int(w/c)+4)).astype(np.float32)
        y=np.arange(h)/c+1;x=np.arange(w)/c+1
        n=map_coordinates(g,np.meshgrid(y,x,indexing='ij'),order=3,mode='nearest')
        if ridged:n=1-np.abs(2*n-1)
        out+=amp*n;tot+=amp;amp*=gain
    return out/tot

def shade(height,strength):
    gy,gx=np.gradient(height*strength);k=1/np.sqrt(gx*gx+gy*gy+1)
    return np.clip((gx*.55+gy*.6+.58)*k,0,1.2)

def mix(a,b,t):return a+(b-a)*t[...,None]

def smooth(a,b,x):
    t=np.clip((x-a)/(b-a),0,1);return t*t*(3-2*t)

def rgb(h):return np.array([int(h[i:i+2],16) for i in (0,2,4)],np.float32)/255

# Flatten the photograph into patches, draw its outlines in ink, warm it.
def painted(img,ink=.8,warm=.42,dark=.8):
    soft=np.stack([median_filter(img[...,i],5) for i in range(3)],-1)
    lum=soft@np.array([.3,.59,.11],np.float32)
    line=np.clip((gaussian_filter(lum,2.6)-gaussian_filter(lum,.9))*5.5,0,1)
    grey=np.stack([lum]*3,-1)*np.array([1.08,.98,.82],np.float32)
    out=soft*(1-warm)+grey*warm
    out=(out*dark)*(1-ink*line[...,None])
    paper=noise(*lum.shape,7,3)-.5
    return np.clip(out*(1+.22*paper[...,None]),0,1)

def load(name,HALF=HALF,D=D,dots=12):
    im=Image.open(f'{SRC}/{name}.png').convert('RGBA')
    w,h=im.size;m=int(HALF*2*dots);im=im.crop(((w-m)//2,0,(w+m)//2,h))
    im=im.resize((round(HALF*2*D),round(h*D/dots)),Image.LANCZOS)
    a=np.asarray(im,np.float32)/255;return a[...,:3],a[...,3]

def save(name,img,q=82):
    Image.fromarray((np.clip(img,0,1)*255).astype('uint8')).save(OUT+name+'.webp',quality=q,method=6);print(name,img.shape)

def crags(h,w,cell,tint,strength):
    r=noise(h,w,cell,6,True,.52);s=shade(gaussian_filter(r,1.2)*cell,strength)
    return tint*(.22+.95*s)[...,None]*(.6+.7*r)[...,None]

def mainland():
    HALF,D=340,4.7
    parts=[load(f'terra{i}',HALF,D,6) for i in range(4)]
    img=np.concatenate([p[0] for p in parts]);alpha=np.concatenate([p[1] for p in parts])
    h,w=alpha.shape;z=-285+np.arange(h)/D;x=-HALF+(np.arange(w)+.5)/D
    X,Z=np.meshgrid(x,z)
    # The game stops behind the first rocks. The map goes on.
    wob=6*(noise(h,w,120,3)-.5)
    # Wide where the open lands lie, a corridor elsewhere.
    side=np.where((Z>-39)&(Z<115)|(Z>-146)&(Z<-54)|(Z>130)&(Z<186),330.,34.)
    # On both sides of Senzavolto, where citta_vita.gd is.
    side=np.where((Z>-246)&(Z<-160),97.,side)
    side=gaussian_filter(side,(5,1))
    rim=smooth(side-4,side+4,np.abs(X)+wob)
    rim=np.maximum(rim,smooth(-252,-262,Z+wob)*1.)
    rim=np.maximum(rim,1-alpha)
    valley,ash,salt=rgb('7d7a78'),rgb('4f4247'),rgb('b08c7e')
    tint=mix(np.broadcast_to(ash,(h,w,3)),valley,smooth(-62,-34,Z+wob));tint=mix(tint,salt,smooth(112,134,Z+wob))
    rock=crags(h,w,190,tint,1.9)
    img=np.clip(img*1.04,0,1)
    # Bare ash around the citadel: its grain is too coarse from above.
    bare=(Z<-196)&((np.abs(X)>20.5)|(Z<-250)|((Z>-207)&(np.abs(X)>3.5)&((np.abs(X)<6)|(np.abs(X)>13))))
    bare=gaussian_filter(bare.astype(np.float32),4)*np.where(Z>-247,1-smooth(22,28,np.abs(X)),1)
    calm=np.stack([gaussian_filter(img[...,i],8) for i in range(3)],-1)
    img=mix(img,calm+.3*(img-calm),bare)
    # The ash lands: less grain, and the folds that seen from above are lost.
    dunes=gaussian_filter(((Z>-150)&(Z<-50)&(np.abs(X)>18)).astype(np.float32),8)
    calm=np.stack([gaussian_filter(img[...,i],2.5) for i in range(3)],-1)
    fold=np.random.default_rng(5).random((36,30)).astype(np.float32)
    fold=gaussian_filter(zoom(fold,(h/36,w/30),order=3)[:h,:w],6)
    lit=.45+.95*shade(fold*60,1.5)
    img=mix(img,(calm+.35*(img-calm))*lit[...,None],dunes)
    out=mix(img,rock,gaussian_filter(rim,5))
    out=painted(out)
    for i in range(4):
        n=h//4;save(f'terra{i}',out[i*n:(i+1)*n])

def peak():
    # Monte Corvo: 280 by 170 metres, its cliffs drawn stronger than they look from above.
    im=Image.open(f'{SRC}/monte.png').convert('RGBA').resize((1316,799),Image.LANCZOS)
    a=np.asarray(im,np.float32)/255;img,alpha=a[...,:3],a[...,3];h,w=alpha.shape
    Y,X=np.mgrid[0:h,0:w].astype(np.float32)
    wob=26*(noise(h,w,120,3)-.5)
    edge=np.minimum(np.minimum(X+wob,h-Y+wob),Y+wob)
    rim=np.maximum(1-smooth(12,44,edge),1-alpha)
    rock=crags(h,w,150,np.ones((h,w,3),np.float32)*rgb('6c6a72'),1.8)
    out=mix(np.clip(img*1.06,0,1),rock,gaussian_filter(rim,4))
    save('monte',painted(out,.9,.36,.86))

def dawn():
    # The eastern shore: 440 by 360 metres, golden and a little pale.
    im=Image.open(f'{SRC}/alba.png').convert('RGBA').resize((1760,1440),Image.LANCZOS)
    a=np.asarray(im,np.float32)/255;out=a[...,:3]
    h,w=out.shape[:2]
    lum=(out@np.array([.3,.59,.11],np.float32))[...,None]
    # Autumn grass, not a field of yellow paint.
    gold=(out[...,0]-out[...,2]>.3)[...,None]
    out=np.where(gold,(lum**1.5)*rgb('b98a48')*1.25,out)
    Y,X=np.mgrid[0:h,0:w].astype(np.float32);x=X/4-220;z=Y/4-180
    # The same lines as in alba_terra.gd: shore, brook and pond.
    land=x+187-7*np.sin(z/29+.4)-4*np.sin(z/11)+9*np.exp(-((z-14)/17)**2)
    brook=np.abs(z-56-10*np.sin(x/38))-1.6
    brook=np.where(x>68,90,brook)
    wet=np.minimum(land,np.minimum(brook,np.hypot(x-76,z-50)-13))
    pier=(np.abs(z-14)<1.6)&(x>-203)&(x<-176)
    deep=(1-smooth(0,3,wet))*~pier
    out=mix(out,rgb('3b5a63')*(.8+.35*noise(h,w,200)[...,None]),deep)
    rim=smooth(8,26,np.maximum(np.maximum(x-206,0)*1.4,np.maximum(np.abs(z)-164,0)*1.6)+9*(noise(h,w,90,3)-.5))*(1-smooth(2,-6,land))
    if name in('largo','arcipelago'):
        # The water of the game is black from above.
        out=mix(out,rgb('1d4046')*(.8+.35*noise(h,w,200)[...,None]),smooth(.13,.05,gaussian_filter(out.max(-1),3.))*(gaussian_filter((out.max(-1)<.1).astype(np.float32),14.)>.45))
    out=mix(out,crags(h,w,150,np.ones((h,w,3),np.float32)*rgb('6e5f5c'),1.4),rim)
    save('alba',painted(out,.8,.3,.95),76)

def far(name,ground,warm,dark):
    # The newer lands, 440 by 360 metres: the picture, hills at the rim.
    im=Image.open(f'{SRC}/{name}.png').convert('RGBA').resize((1760,1440),Image.LANCZOS)
    out=np.asarray(im,np.float32)[...,:3]/255
    h,w=out.shape[:2]
    Y,X=np.mgrid[0:h,0:w].astype(np.float32);x=X/4-220;z=Y/4-180
    west=-np.inf if name=='nevi' else 0
    rim=smooth(8,26,np.maximum(np.maximum((x if west==0 else np.abs(x))-206,0)*1.4,np.maximum(np.abs(z)-164,0)*1.6)+9*(noise(h,w,90,3)-.5))
    if name=='palude':
        # The river on the west side, and its bank.
        out=mix(np.clip(out*np.array([.62,.86,.84],np.float32),0,1),rgb('1d4046')*(.8+.35*noise(h,w,200)[...,None]),smooth(-158,-166,x+4*np.sin(z*.05))*~((np.abs(z-112)<1.6)&(x>-168)))
        rim=rim*smooth(-166,-150,x)
    if name in('largo','arcipelago'):
        # The water of the game is black from above.
        out=mix(out,rgb('1d4046')*(.8+.35*noise(h,w,200)[...,None]),smooth(.13,.05,gaussian_filter(out.max(-1),3.))*(gaussian_filter((out.max(-1)<.1).astype(np.float32),14.)>.45))
    out=mix(out,crags(h,w,150,np.ones((h,w,3),np.float32)*rgb(ground),1.4),rim)
    save(name,painted(out,.8,warm,dark),76)

def alone(name,ground,dark,fade,warm=.42):
    img,alpha=load(name);h,w=alpha.shape
    if name=='isola':
        # Only the land comes from the picture: the water of the game is black from above.
        lum=gaussian_filter(img.max(-1),2.);alpha=alpha*smooth(.05,.12,lum)
        Y,X=np.mgrid[0:h,0:w];alpha=alpha*smooth(86,81,np.abs(X-w/2)/D)*smooth(57,53,np.abs(Y-h/2)/D)
    if name in ('riva','secca'):
        # The cracks of the salt are finer than the map can say. Wood keeps its detail.
        calm=np.stack([gaussian_filter(median_filter(img[...,i],13),5) for i in range(3)],-1)
        wood=smooth(.05,.12,gaussian_filter(img[...,0]-img[...,2],2.))
        img=mix((calm+.1*(img-calm))*np.array([1.06,1.,.92],np.float32),img,wood)
    base=np.ones((h,w,3),np.float32)*rgb(ground)*(.65+.7*noise(h,w,60,5))[...,None]
    Y,X=np.mgrid[0:h,0:w];r=np.hypot((X-w/2)/(w/2),(Y-h/2)/(h/2))
    out=mix(base,img,np.minimum(alpha,1-smooth(*fade,r)))
    save(name,painted(out,.8,warm,dark))

def clouds():
    # The terraces round the tower of the king, over a floor of clouds.
    img,alpha=load('cielo');h,w=alpha.shape
    puff=noise(h,w,150,5);s=shade(gaussian_filter(puff,3)*150,1.1)
    base=mix(np.ones((h,w,3),np.float32)*rgb('6f7f96'),np.broadcast_to(rgb('dfe0e2'),(h,w,3)),smooth(.38,.66,puff))*(.55+.5*s)[...,None]
    base=base*(1-.45*gaussian_filter(np.roll(alpha,(14,10),(0,1)),9))[...,None]
    save('cielo',painted(mix(base,np.clip(img*1.05,0,1),alpha),.8,.3,.86))

# ---------------------------------------------------------------- the world

W,H=2560,1180
# Where each land lies: the point of the picture that is the middle of the land,
# that middle in metres, dots a metre. BOARD in atlas.gd holds the same.
BOARD={'terra':((1290,656.25),(0,0),1.25),'monte':((1290,656.25),(0,0),1.25),'nevi':((640,370),(0,-3300),1.),'alba':((2270,560),(0,-2700),1.),'palude':((1960,975),(0,-3900),1.),'largo':((232,640),(0,-5700),1.),'arcipelago':((1960,196),(0,-6300),1.),
    'isola':((1890,600),(0,-1250),1.25),'riva':((1130,1036),(0,-1700),1.25),'secca':((740,1010),(0,-2000),1.25),'stiva':((390,900),(0,-2300),1.25),'cielo':((1290,172),(0,-500),1.25)}
GROUND={'terra':(-340,-285,680,475),'monte':(-610,-48,280,170),'nevi':(-220,-3480,440,360),'alba':(-220,-2880,440,360),'palude':(-220,-4080,440,360),'largo':(-220,-5880,440,360),'arcipelago':(-220,-6480,440,360),
    'isola':(-90,-1309.375,180,118.75),'riva':(-90,-1759.375,180,118.75),'secca':(-90,-2059.375,180,118.75),'stiva':(-90,-2359.375,180,118.75),'cielo':(-90,-559.375,180,118.75)}
LAKE=(1905,610)

def spline(points,n=1600):
    p=np.array(points,float);k=np.concatenate([[0],np.cumsum(np.hypot(*np.diff(p,axis=0).T))]);k/=k[-1];t=np.linspace(0,1,n)
    i=np.clip(np.searchsorted(k,t,'right')-1,0,len(k)-2);u=((t-k[i])/(k[i+1]-k[i]))[:,None]
    a,b,c,d=p[np.maximum(i-1,0)],p[i],p[i+1],p[np.minimum(i+2,len(p)-1)]
    return .5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3)

def away(points):
    q=spline(points);m=np.ones((H,W),bool)
    m[np.clip(q[:,1].round().astype(int),0,H-1),np.clip(q[:,0].round().astype(int),0,W-1)]=False
    return distance_transform_edt(m)

def world():
    Y,X=np.mgrid[0:H,0:W].astype(np.float32)
    wx=X+110*(noise(H,W,200,5)-.5);wy=Y+110*(noise(H,W,200,5)-.5)
    # The dried sea fills the west and the south.
    coast=np.interp(Y,[0,200,420,600,760,900,1000,1180],[250,330,400,470,640,900,1330,1560]).astype(np.float32)
    sea=smooth(16,-16,wx-gaussian_filter(coast,(22,0)))
    lake=np.hypot((wx-LAKE[0])/188,(wy-LAKE[1])/200)
    pool=smooth(1.03,.97,lake)
    ridge=noise(H,W,170,7,True,.55)
    # How far a point lies from the lands one can walk: there the hills rise.
    walk=np.ones((H,W),bool)
    for n,(at,mid,k) in BOARD.items():
        if n in('isola','riva','secca','stiva','cielo'):continue
        x,z,w,h=GROUND[n];x0=int(at[0]+(x-mid[0])*k);y0=int(at[1]+(z-mid[1])*k);walk[y0:y0+int(h*k),x0:x0+int(w*k)]=False
    far=distance_transform_edt(walk).astype(np.float32)
    lift=(.35+.65*smooth(0,130,far))*(1-sea)*smooth(1.0,1.45,lake)
    height=(ridge*(.12+.95*lift)+.35*lift)*(1-sea)*(1-pool)
    bed=.05*np.sin(wy/9.+3*noise(H,W,90,3)*6)+.25*noise(H,W,120,5)
    height+=(bed*.35-.12)*sea
    s=np.minimum(shade(gaussian_filter(height,1.6),50.),.95)
    ash,valley,salt,snow=rgb('4c4144'),rgb('5c5d47'),rgb('9c7a6a'),rgb('b9c4d2')
    ground=mix(np.broadcast_to(ash,(H,W,3)),valley,smooth(560,640,wy));ground=mix(ground,salt,smooth(780,840,wy))
    east=smooth(1700,1950,wx);ground=mix(ground,mix(np.broadcast_to(rgb('8a6b42'),(H,W,3)),np.broadcast_to(rgb('3c4a3a'),(H,W,3)),smooth(740,820,wy)),east*smooth(180,420,wy))
    cold=smooth(1.35,.85,np.hypot((wx-640)/300,(wy-340)/250));ground=mix(ground,snow,cold)
    rock=mix(ground*.6+.4*rgb('6f6a6c'),np.broadcast_to(rgb('d9d6d2'),(H,W,3)),smooth(1.05,1.25,height+.1*noise(H,W,30,3)))
    col=mix(ground,rock,smooth(.3,.62,height))
    cracks=noise(H,W,34,4,True);pan=np.ones((H,W,3),np.float32)*rgb('a39b8f')*(.72+.4*noise(H,W,60,4))[...,None]*(1-.4*smooth(.80,.93,cracks))[...,None]
    col=mix(col,pan,sea)*(.25+1.1*s)[...,None]
    water=np.ones((H,W,3),np.float32)*rgb('244f58')*(.75+.4*noise(H,W,40,3)+.35*np.exp(-(np.abs(lake-1)/.05)**2))[...,None]
    col=mix(col,water,pool)
    for m in (sea,pool):
        d=np.abs(m-.5);col=col*(1-.65*smooth(.42,.1,d))[...,None]
    # Hulls stranded on the pan.
    n=0
    while n<30:
        px,py=rng.integers(60,1300),rng.integers(60,H-50)
        if sea[max(0,py-20):py+20,px-20:px+20].min()<.95 or min(np.hypot(px-BOARD[k][0][0],py-BOARD[k][0][1]) for k in('riva','secca','stiva'))<120:continue
        n+=1;a=rng.uniform(0,np.pi);L=rng.uniform(8,15);yy,xx=np.mgrid[py-20:py+20,px-20:px+20];u=(xx-px)*np.cos(a)+(yy-py)*np.sin(a);v=-(xx-px)*np.sin(a)+(yy-py)*np.cos(a)
        e=np.hypot(u/L,v/(L*.3));P=col[py-20:py+20,px-20:px+20];P*=(1-.4*np.clip(1.5-np.hypot((u-2)/L,(v-3)/(L*.34)),0,1))[...,None]
        col[py-20:py+20,px-20:px+20]=mix(P,rgb('4a382d')*np.where(np.abs(v)<.8,1.5,1.)[...,None],np.clip((1-e)*5,0,1))
    col*=(1+.16*(noise(H,W,6,3)-.5))[...,None]
    grey=(col@np.array([.3,.59,.11],np.float32))[...,None]*np.array([1.1,.98,.8],np.float32)
    col=col*.75+grey*.25
    # The lands themselves, from the pictures of their own pages.
    for n,(at,mid,k) in BOARD.items():
        x,z,w,h=GROUND[n];names=[f'terra{i}' for i in range(4)] if n=='terra' else [n]
        im=np.concatenate([np.asarray(Image.open(f'{OUT}{q}.webp').convert('RGB')) for q in names])
        w,h=round(w*k),round(h*k);x0=round(at[0]+(x-mid[0])*k);y0=round(at[1]+(z-mid[1])*k)
        im=np.asarray(Image.fromarray(im).resize((w,h),Image.LANCZOS),np.float32)/255
        yy,xx=np.mgrid[0:h,0:w].astype(np.float32);wob=26*(noise(h,w,46,4)-.5)
        # No land ends in a straight line: the corners are round, the rim frays.
        a=np.abs(xx-w/2)/(w/2);b=np.abs(yy-h/2)/(h/2);round_=7. if n in('terra','monte') else 4.
        edge=(1-(a**round_+b**round_)**(1/round_))*min(w,h)/2
        fray=1. if n in('terra','monte') else 1.7
        t=smooth(1,16*fray,edge+fray*wob*1.3)*smooth(0,5,np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy)))
        if n=='terra':
            # Beside the citadel only its own rocks.
            gz=yy/k-285;t=t*np.maximum(smooth(-156,-142,gz+wob*.4),smooth(62,40,np.abs(xx/k-340)+wob*.5))
        if n in('isola','stiva'):
            lum=im.max(-1);r=np.hypot((xx-w/2)/(w*.3),(yy-h/2)/(h*.47))
            keep=(im[...,0]>im[...,2]*1.02)&(lum>.2) if n=='isola' else (lum>.33)
            # The island fills its picture: only its own shape counts.
            t=smooth(0,4,np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy))) if n=='isola' else t*smooth(1.05,.95,r)
            t=t*smooth(.25,.6,gaussian_filter(keep.astype(np.float32),2. if n=='isola' else 1.))
        if n=='cielo':t=smooth(1.12,.72,np.hypot((xx-w/2)/(w/2),(yy-h/2)/(h/2))+.35*(noise(h,w,40,4)-.5))*smooth(0,14,np.minimum(np.minimum(xx,w-1-xx),np.minimum(yy,h-1-yy)))
        if n in('riva','secca'):t=t*smooth(1.,.55,np.hypot((xx-w/2)/(w/2),(yy-h/2)/(h/2)))
        P=col[y0:y0+h,x0:x0+w]
        shadow=gaussian_filter(t,5);P*=(1-.35*shadow*(1-t))[...,None]
        col[y0:y0+h,x0:x0+w]=mix(P,im*1.06,t)
    # The river goes on to the lake, and leaves it for the bog.
    for pts,wide in (([(1690,703),(1712,706),(1738,700),(1762,694)],7.),([(1862,786),(1840,812),(1806,838),(1780,866)],9.)):
        d=away(pts);col=col*(1-.5*smooth(wide+4,wide,d))[...,None];col=mix(col,np.broadcast_to(rgb('1f444c'),(H,W,3)),smooth(wide,wide-2,d))
    # The track over the pan, from the salt arch to the ship.
    for pts in ([(1290,878),(1286,930),(1240,985),(1135,1012),(1128,1060),(1040,1092),(900,1080),(770,1050),(742,1000),(690,955),(560,962),(470,950),(396,930)],):
        d=away(pts);seen=smooth(0,.6,sea+smooth(890,930,Y))
        col=col*(1-.45*seen*smooth(6.,3.,d))[...,None];col=mix(col,np.broadcast_to(rgb('cdb083'),(H,W,3)),.75*seen*smooth(3.1,1.7,d))
    rim=np.minimum(np.minimum(X,W-X)/90,np.minimum(Y,H-Y)/70)
    col=mix(np.broadcast_to(rgb('0c0a0c'),(H,W,3)),col,smooth(-.1,1.,rim+.35*(noise(H,W,90,4)-.5)))
    save('mondo',col,82)

if __name__=='__main__':
    import os;os.makedirs(OUT,exist_ok=True)
    which=sys.argv[2:] or ['mondo','terra','isola','riva','secca','stiva','monte','alba','nevi','palude','largo','arcipelago','cielo']
    if 'terra' in which:mainland()
    if 'monte' in which:peak()
    if 'alba' in which:dawn()
    if 'nevi' in which:far('nevi','7a8494',.22,.92)
    if 'palude' in which:far('palude','3f5048',.3,1.05)
    if 'largo' in which:far('largo','8d8678',.42,.92)
    if 'arcipelago' in which:far('arcipelago','1d4046',.34,1.)
    if 'isola' in which:alone('isola','173b44',1.15,(1.1,1.5))
    if 'riva' in which:alone('riva','8d867b',.8,(.62,.95))
    if 'secca' in which:alone('secca','8d867b',.8,(.62,.95))
    if 'cielo' in which:clouds()
    if 'stiva' in which:alone('stiva','0b2a2a',.95,(2,3))
    # Last, since it is put together from the others.
    if 'mondo' in which:world()
