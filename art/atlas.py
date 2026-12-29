# The map: aerial pictures of the game painted over as an old relief map, and
# the picture of the whole world, which is invented here from nothing.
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
    out=mix(out,crags(h,w,150,np.ones((h,w,3),np.float32)*rgb(ground),1.4),rim)
    save(name,painted(out,.8,warm,dark),76)

def alone(name,ground,dark,fade,warm=.42):
    img,alpha=load(name);h,w=alpha.shape
    if name=='isola':
        # Only the land comes from the picture: the water of the game is black from above.
        lum=gaussian_filter(img.max(-1),2.);alpha=alpha*smooth(.05,.12,lum)
        Y,X=np.mgrid[0:h,0:w];alpha=alpha*smooth(38,34,np.hypot((X-w/2)/D*1.2,(Y-h/2)/D))
    if name in ('riva','secca'):
        # The cracks of the salt are finer than the map can say. Wood keeps its detail.
        calm=np.stack([gaussian_filter(median_filter(img[...,i],13),5) for i in range(3)],-1)
        wood=smooth(.05,.12,gaussian_filter(img[...,0]-img[...,2],2.))
        img=mix((calm+.1*(img-calm))*np.array([1.06,1.,.92],np.float32),img,wood)
    base=np.ones((h,w,3),np.float32)*rgb(ground)*(.65+.7*noise(h,w,60,5))[...,None]
    Y,X=np.mgrid[0:h,0:w];r=np.hypot((X-w/2)/(w/2),(Y-h/2)/(h/2))
    out=mix(base,img,np.minimum(alpha,1-smooth(*fade,r)))
    save(name,painted(out,.8,warm,dark))

# ---------------------------------------------------------------- the world

W,H=2048,944
# Where the road of the mainland runs on the picture: atlas.gd has the same.
ROAD=[(-285,1130,30),(-235,1118,100),(-203,1096,168),(-155,1030,252),(-97,968,322),(-47,1040,394),(-35,1050,412),(10,1010,482),(31,1004,520),(71,1040,590),(111,992,668),(139,950,726),(175,900,796)]
SEA=[(820,846),(700,838),(590,780),(470,700),(400,560),(372,440)]
LAKE=(1640,560)

# A smooth line through the points; atlas.gd bends its marker the same way.
def curve(p,k,t):
    i=np.clip(np.searchsorted(k,t,'right')-1,0,len(k)-2);u=(t-k[i])/(k[i+1]-k[i]);u=u[:,None]
    a,b,c,d=p[np.maximum(i-1,0)],p[i],p[i+1],p[np.minimum(i+2,len(p)-1)]
    q=.5*(2*b+(c-a)*u+(2*a-5*b+4*c-d)*u*u+(3*b-a-3*c+d)*u**3)
    return q[:,0],q[:,1]

def world():
    Y,X=np.mgrid[0:H,0:W].astype(np.float32)
    wx=X+90*(noise(H,W,170,4)-.5);wy=Y+90*(noise(H,W,170,4)-.5)
    zs=[p[0] for p in ROAD];ys=[p[2] for p in ROAD]
    road=gaussian_filter(np.interp(Y,ys,[p[1] for p in ROAD]),(26,0)).astype(np.float32)
    near=np.abs(wx-road)
    # The dried sea fills the west and the south, the lake lies east.
    coast=700-150*np.sin(Y/210.)+smooth(660,900,Y)*330
    sea=smooth(14,-14,wx-coast)
    lake=np.hypot((wx-LAKE[0])/250,(wy-LAKE[1])/165)
    pool=smooth(1.03,.97,lake)
    isle=smooth(1.06,.94,np.hypot((wx-LAKE[0])/46,(wy-LAKE[1])/58))
    pool=pool*(1-isle)
    ridge=noise(H,W,150,7,True,.55)
    # The valley opens around Mira and Valbruma.
    open_=smooth(392,432,wy)*smooth(712,668,wy)
    lift=smooth(34+130*open_,150+120*open_,near)*(1-sea)*smooth(1.0,1.5,lake)
    spur=np.exp(-((X-1165)/62)**2-((Y-560)/34)**2)            # Alise's ridge
    lift=np.maximum(lift*(1-.75*spur),.35*spur)
    height=ridge*(.12+.95*lift)+.35*lift
    # Monte Corvo, alone above the western woods.
    cone=np.clip(1-np.hypot((wx-745)/92,(wy-478)/74),0,1)
    height=np.maximum(height,cone**.8*(1.25+.7*ridge));sea=sea*(1-smooth(0,.12,cone))
    # The Nevi Mute behind it, the bog where the river leaves the lake.
    cold=np.clip(1-np.hypot((wx-806)/150,(wy-196)/112),0,1);bog=smooth(1.,.75,np.hypot((wx-1500)/135,(wy-806)/82))
    height=np.maximum(height,smooth(0,.35,cold)*(.25+.75*ridge));sea=sea*(1-smooth(0,.12,cold))
    height=height*(1-.92*bog)
    # Dunes and old shoals on the sea bed.
    bed=.05*np.sin(wy/9.+3*noise(H,W,90,3)*6)+.25*noise(H,W,120,5)
    height=height*(1-sea)+(bed*.35-.12)*sea
    flat=pool
    height=height*(1-flat)
    s=np.minimum(shade(gaussian_filter(height,1.6),46.),.95)
    ash,valley,salt=rgb('57484a'),rgb('6d7050'),rgb('a98474')
    ground=mix(np.broadcast_to(ash,(H,W,3)),valley,smooth(330,420,wy));ground=mix(ground,salt,smooth(690,760,wy))
    rock=mix(ground*.6+.4*rgb('6f6a6c'),np.broadcast_to(rgb('d9d6d2'),(H,W,3)),smooth(1.02,1.2,height+.1*noise(H,W,30,3)))
    col=mix(ground,rock,smooth(.3,.62,height))
    col=mix(col,np.broadcast_to(rgb('cfd8e4'),(H,W,3)),smooth(.04,.3,cold)*(.55+.45*smooth(.35,.6,noise(H,W,40,4))))
    pools=smooth(.50,.56,noise(H,W,26,3));col=mix(col,mix(np.broadcast_to(rgb('3f5a40'),(H,W,3)),np.broadcast_to(rgb('16363c'),(H,W,3)),pools),bog)
    cracks=noise(H,W,34,4,True);pan=np.ones((H,W,3),np.float32)*rgb('a39b8f')*(.72+.4*noise(H,W,60,4))[...,None]*(1-.4*smooth(.80,.93,cracks))[...,None]
    col=mix(col,pan,sea)
    col=col*(.25+1.1*s)[...,None]
    edge=np.exp(-(np.abs(lake-1)/.05)**2)
    lakecol=np.ones((H,W,3),np.float32)*rgb('1f4c56')*(.75+.4*noise(H,W,40,3)+.35*edge)[...,None]
    col=mix(col,lakecol,pool)
    # The river, from the western peaks to the lake.
    ry=520+16*np.sin(X/47.)+9*np.sin(X/19.+1)+smooth(1100,1420,X)*24
    rv=smooth(6.5,4.,np.abs(Y-ry))*smooth(coast.mean()+30,coast.mean()+70,X)*smooth(1402,1392,X)
    col=mix(col,np.broadcast_to(rgb('2b626c'),(H,W,3)),rv)
    # And the one that leaves it, down to the bog.
    dx=1540+7*np.sin(Y/11.)-(Y-712)*.35;down=smooth(6.5,4.,np.abs(X-dx))*smooth(704,712,Y)*smooth(790,774,Y)
    col=mix(col,np.broadcast_to(rgb('2b626c'),(H,W,3)),down)
    # The lake of glass, and lights in the bog.
    col=mix(col,np.broadcast_to(rgb('6fa6c2'),(H,W,3)),smooth(1.1,.9,np.hypot((wx-811)/16,(wy-204)/10)))
    for _ in range(70):
        a=rng.uniform(0,2*np.pi);q=rng.uniform(0,.8)**.5;px=int(1500+125*q*np.cos(a));py=int(806+74*q*np.sin(a))
        g=np.exp(-((X-px)**2+(Y-py)**2)/rng.uniform(4,12))[...,None];col=col+g*rgb(('5fe8c0','b08cff','ffd27a')[_%3])*.8
    # Ink along the coasts.
    for m in (sea,pool):
        d=np.abs(m-.5);col=col*(1-.65*smooth(.42,.1,d))[...,None]
    # Forests: small round crowns with their shadow.
    forest=noise(H,W,120,3)
    n=0
    for _ in range(9000):
        px,py=rng.integers(10,W-10),rng.integers(400,680)
        if sea[py,px]>.1 or pool[py,px]>.02 or lake[py,px]<1.1 or height[py,px]>.6 or forest[py,px]<.47 or abs(px-road[py,px])<16 or rv[py,px]>0:continue
        r=rng.uniform(2.6,4.6);y0,x0=py-7,px-7;yy,xx=np.mgrid[y0:y0+15,x0:x0+15]
        q=np.hypot(xx-px-1.6,yy-py-1.8);col[y0:y0+15,x0:x0+15]*=(1-.55*np.clip(r+.5-q,0,1))[...,None]
        q=np.hypot(xx-px,yy-py);k=np.clip(r-q,0,1);lit=.6+.55*np.clip(((px-xx)+(py-yy))/(2*r)+.4,0,1)
        col[y0:y0+15,x0:x0+15]=mix(col[y0:y0+15,x0:x0+15],rgb('46603a')*lit[...,None]*rng.uniform(.75,1.05),k);n+=1
    # Hulls stranded on the pan.
    for _ in range(26):
        px,py=rng.integers(60,W//2-120),rng.integers(60,H-50)
        if sea[max(0,py-20):py+20,max(0,px-20):px+20].min()<.95 or min(np.hypot(px-a,py-b) for a,b in SEA)<44:continue
        a=rng.uniform(0,np.pi);L=rng.uniform(8,15);yy,xx=np.mgrid[py-20:py+20,px-20:px+20];u=(xx-px)*np.cos(a)+(yy-py)*np.sin(a);v=-(xx-px)*np.sin(a)+(yy-py)*np.cos(a)
        e=np.hypot(u/L,v/(L*.3));P=col[py-20:py+20,px-20:px+20];P*=(1-.4*np.clip(1.5-np.hypot((u-2)/L,(v-3)/(L*.34)),0,1))[...,None]
        col[py-20:py+20,px-20:px+20]=mix(P,rgb('4a382d')*np.where(np.abs(v)<.8,1.5,1.)[...,None],np.clip((1-e)*5,0,1))
    # Roads: a worn line, dark at the edges.
    def trace(points,wide):
        t=np.linspace(0,1,2400);p=np.array(points,float);k=np.concatenate([[0],np.cumsum(np.hypot(*np.diff(p,axis=0).T))]);k/=k[-1]
        cx,cy=curve(p,k,t);m=np.ones((H,W),bool)
        m[np.clip(cy.round().astype(int),0,H-1),np.clip(cx.round().astype(int),0,W-1)]=False
        return distance_transform_edt(m)
    for pts in ([p[1:] for p in ROAD[1:]],[ROAD[-1][1:]]+SEA,[(1018,556),(1070,566),(1120,556),(1172,560)]):
        d=trace(pts,3)
        col=col*(1-.5*smooth(6.,3.,d))[...,None]
        col=mix(col,np.broadcast_to(rgb('d0ae7c'),(H,W,3)),.85*smooth(3.1,1.7,d))
    col*=(1+.16*(noise(H,W,6,3)-.5))[...,None]
    grey=(col@np.array([.3,.59,.11],np.float32))[...,None]*np.array([1.1,.98,.8],np.float32)
    col=col*.72+grey*.28
    rim=np.minimum(np.minimum(X,W-X)/170,np.minimum(Y,H-Y)/100)
    col=mix(np.broadcast_to(rgb('0c0a0c'),(H,W,3)),col,smooth(-.1,1.,rim+.35*(noise(H,W,90,4)-.5)))
    save('mondo',col,86)

if __name__=='__main__':
    import os;os.makedirs(OUT,exist_ok=True)
    which=sys.argv[2:] or ['mondo','terra','isola','riva','secca','stiva','monte','alba','nevi','palude']
    if 'mondo' in which:world()
    if 'terra' in which:mainland()
    if 'monte' in which:peak()
    if 'alba' in which:dawn()
    if 'nevi' in which:far('nevi','7a8494',.22,.92)
    if 'palude' in which:far('palude','3f5048',.3,1.05)
    if 'isola' in which:alone('isola','173b44',1.15,(.8,1.15))
    if 'riva' in which:alone('riva','8d867b',.8,(.62,.95))
    if 'secca' in which:alone('secca','8d867b',.8,(.62,.95))
    if 'stiva' in which:alone('stiva','0b2a2a',.95,(2,3))
