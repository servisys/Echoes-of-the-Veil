# What the sculptor and the painter do for each people. Read by heads.py.
# Places are those of the neutral head: eyes at (.0325,-.135,1.6245), mouth at
# z 1.556, tip of the nose (0,-.170,1.588), chin 1.512, ears beyond x .0705.
def both(side,*names):
    return [(n%s,w) for n,w in names for s in side]
def lr(*names):
    """The same target on the left and on the right."""
    return [(n.replace('#',s),w) for n,w in names for s in('l','r')]
def ears(c,out,back,up_,tip=1.3,low_=1.590,high=1.634):
    w=smooth(.0745,.0850,c.x)*smooth(low_,high,c.r[:,2])*(c.r[:,1]>-.066)*(c.r[:,1]<.02);c.push(w**tip,(out,back,up_));return w
def neck(c,wide,deep):
    w=smooth(1.548,1.505,c.r[:,2])*(np.arange(len(c.r))>=N0);c.p[:,0]*=1+(wide-1)*w;y=-.022;c.p[:,1]=y+(c.p[:,1]-y)*(1+(deep-1)*w)

def tusk(P,sex,root,line,thick,n=12,rings=15,bands=()):
    """A tusk grown from a place of the lip: a horn with rings of growth, dark
    at the gum, and the iron that binds it. Returns points, faces, colours."""
    p=[];q=[];c=[];iron=[]
    for s in(1,-1):
        g=root*[s,1,1];pts=np.array(line)*[s,1,1]+g;t=np.linspace(0,1,rings);k=np.linspace(0,1,len(pts));L=np.array([np.interp(t,k,pts[:,j]) for j in range(3)]).T
        for _ in range(3):L[1:-1]=(L[:-2]+2*L[1:-1]+L[2:])/4
        D=unit(np.gradient(L,axis=0));X=unit(np.cross(D,[0,1.,.2]));Z=np.cross(X,D)
        def tube(rad,at,colour,store):
            b=len(store[0])
            for j,(o,r) in enumerate(zip(at,rad)):
                i=min(rings-1,int(round(o*(rings-1))));w=np.array([np.interp(o,t,L[:,k_]) for k_ in range(3)])
                for a in range(n):
                    h=a/n*2*np.pi;store[0].append(w+(X[i]*np.cos(h)*1.0+Z[i]*np.sin(h)*.86)*r);store[2].append(colour(o,h))
            for j in range(len(at)-1):
                for a in range(n):store[1].append((b+j*n+a,b+j*n+(a+1)%n,b+(j+1)*n+(a+1)%n,b+(j+1)*n+a))
        prof=thick*(1-t**2.1)**.62*(1+.10*np.exp(-(t/.10)**2))+.0002
        def horn(o,h):
            v=np.array([.70,.62,.46])*(1-.62*np.exp(-(o/.13)**2))*(1+.10*np.sin(o*46+np.cos(h)))+np.array([.12,.13,.14])*smooth(.45,1.,o);return np.clip(v,0,1)
        tube(prof,t,horn,(p,q,c))
        for lo,hi in bands:
            r=np.interp((lo+hi)/2,t,prof)
            tube([np.interp(lo,t,prof),np.interp(lo,t,prof)+.0011,np.interp(hi,t,prof)+.0011,np.interp(hi,t,prof)*.98],[lo,lo+.004,hi-.004,hi],lambda o,h:np.array([.30,.285,.275])*(1+.18*np.sin(h*3+o*90)),(p,q,c))
            iron.append((len(q),))
    return np.array(p),np.array(q),np.array(c)
# ------------------------------------------------------------ the iron orc
def iron_fangs(P,r,sex):
    k=np.argmin(((r-[.0195,-.1475,1.5515])**2).sum(1));a=(P[k]+P[np.argmin(((r-[-.0195,-.1475,1.5515])**2).sum(1))]*[-1,1,1])/2;b=1. if sex==0 else .62
    return tusk(P,sex,a+[0,.0045,-.0045],np.array([[0,0,0],[.0025,-.0055,.0075],[.0065,-.0105,.0185],[.0085,-.0105,.0300],[.0070,-.0070,.0410]])*[b,b**.4,b],.0068*b**.6,bands=((.40,.52),) if sex==0 else ((.44,.56),))
def iron_shape(c):
    m=1. if c.sex==0 else .55;z=c.r[:,2];front=smooth(-.03,-.10,c.r[:,1])
    # a low skull that runs back, narrow above
    c.p[:,1]+=.021*m*smooth(1.652,1.722,z)*front;c.p[:,2]-=.011*m*smooth(1.665,1.735,z);c.wide(smooth(1.665,1.73,z),1-.05*m)
    # the brow: a shelf that comes down towards the nose
    c.bump((.026,-.148,1.6440),(.021,.035,.0085),(0,-.0145*m,-.0058*m));c.bump((.050,-.135,1.6475),(.016,.035,.0090),(.003*m,-.0085*m,.0015*m))
    c.bump((0,-.150,1.6420),(.0095,.03,.0090),(0,-.0075*m,-.0045*m));c.bump((.070,-.095,1.655),(.012,.03,.016),(-.0050*m,0,0))
    # cheekbones like stones, and the hollow under them
    c.bump((.056,-.115,1.6045),(.017,.030,.0115),(.0075,-.0085,.0015));c.bump((.051,-.112,1.5745),(.014,.03,.0140),(-.0060,.0050,0))
    # a broad flat nose, broken once
    c.bump((0,-.168,1.5890),(.013,.018,.0110),(0,.0100*m+.003,.0040));c.bump((.0125,-.152,1.5840),(.0075,.018,.0075),(.0060*m+.002,-.0015,.0015))
    c.bump((.0065,-.155,1.6110),(.0075,.02,.0120),(.0035*m,.0015,0));c.bump((0,-.155,1.6085),(.0080,.02,.0060),(0,-.0045*m,0));c.push(c.at((0,-.155,1.6100),(.012,.02,.0100))*c.s,(.0022*m,0,0))
    # the muzzle comes forward, the lower jaw more than the upper
    c.bump((0,-.150,1.5560),(.040,.05,.0230),(0,-.0070*m-.002,0))
    j=smooth(1.5580,1.5450,z)*smooth(-.050,-.100,c.r[:,1])*(np.arange(len(c.r))<N0);c.push(j,(0,-.0095*m-.002,-.0020))
    low=smooth(1.600,1.545,z)*(np.arange(len(c.r))<N0);c.wide(low,1+.17*m)
    # the corners of the jaw, square, with the muscle that closes it
    c.bump((.058,-.072,1.5480),(.020,.036,.0240),(.0150*m+.002,-.004,-.0070*m));c.bump((.062,-.070,1.5800),(.014,.030,.0180),(.0065*m,0,0))
    c.bump((0,-.146,1.5210),(.026,.03,.0150),(0,-.0090*m,-.0065*m));c.bump((.021,-.142,1.5190),(.013,.03,.0120),(.0060*m,-.002*m,-.002*m))
    # lips: thin above, full and thrust out below, corners drawn down
    c.bump((0,-.156,1.5485),(.022,.02,.0050),(0,-.0055*m-.001,.0022*m));c.bump((.0255,-.140,1.5555),(.0085,.02,.0060),(.0015,0,-.0050*m));c.bump((0,-.157,1.5640),(.020,.02,.0045),(0,.0015*m,-.0010*m))
    # flesh pushed up around the root of the tusks
    c.bump((.0205,-.150,1.5500),(.0065,.02,.0060),(.0005,-.0060*m-.0025,-.0005))
    w=ears(c,.020,.026,.021,1.25);c.push(w*c.at((.085,-.03,1.612),(.02,.03,.0040)),(-.006,.004,0))
    neck(c,1.42 if c.sex==0 else 1.12,1.26 if c.sex==0 else 1.10)
def furrows(h,p,dark,lines,mirror=True):
    """Folds: a valley with a lip on each side. lines: (points, depth, width)."""
    for pts,deep,wide in lines:
        d,t=line(p,pts,mirror);fade=np.sin(np.pi*np.clip(t*.86+.07,0,1))**.6;v=np.exp(-(d/wide)**2)*fade;h-=deep*v;h+=deep*.42*np.exp(-((d-wide*2.1)/(wide*1.1))**2)*fade;dark+=v*min(1.,deep/.0011)
def grainy(p,sx,rough=1.):
    """Skin seen close: pores and the small cells between them."""
    c=cells(p,820.);c2=cells(p+.37,430.);return rough*(-.00011*np.exp(-(c/.30)**2)*1.7+.00006*c-.00013*np.exp(-(c2/.26)**2))
def iron_skin(r,p,n,ao,cu,sex):
    m=1. if sex==0 else .62;x=np.abs(r[...,0]);z=r[...,2];y=r[...,1];front=smooth(-.06,-.11,y);wob=noise3(r,60.)*.0022;q=r+np.dstack([wob,wob*0,noise3(r+3.,55.)*.0020])
    h=np.zeros(z.shape);dark=np.zeros(z.shape)
    Lines=[([(.0165,-.158,1.5880),(.0265,-.150,1.5720),(.0340,-.138,1.5540),(.0360,-.128,1.5390)],.0016*m,.0021),
     ([(.0060,-.150,1.6350),(.0048,-.152,1.6480),(.0075,-.150,1.6600)],.0013*m,.0016),([(.0205,-.140,1.6170),(.0300,-.142,1.6120),(.0420,-.134,1.6140)],.0010*m,.0014),
     ([(.0230,-.140,1.6090),(.0350,-.137,1.6035),(.0460,-.128,1.6060)],.0007*m,.0014),([(.0480,-.124,1.6230),(.0580,-.112,1.6190)],.0008*m,.0010),([(.0480,-.124,1.6260),(.0590,-.110,1.6270)],.0008*m,.0010),([(.0470,-.124,1.6200),(.0560,-.114,1.6110)],.0007*m,.0010),
     ([(.0270,-.142,1.5540),(.0310,-.138,1.5440),(.0300,-.138,1.5330)],.0013*m,.0016),([(0.,-.153,1.5410),(.0120,-.151,1.5400),(.0200,-.146,1.5420)],.0013*m,.0018),
     ([(0,-.150,1.6280),(.0070,-.147,1.6270)],.0011*m,.0011),([(0,-.150,1.6235),(.0080,-.146,1.6225)],.0010*m,.0010)]
    for k,(zz,dp) in enumerate(((1.6640,.0011),(1.6735,.0010),(1.6835,.0008),(1.6930,.0005))):Lines.append(([(0,-.147+.004*k,zz-.0015),(.018,-.145+.004*k,zz+.001),(.040,-.134+.004*k,zz-.001)],dp*m,.0015))
    furrows(h,q,dark,Lines)
    # scars: a raised pale seam with a groove in it
    scar=np.zeros(z.shape)
    for pts,w in(([(.0440,-.140,1.6720),(.0360,-.150,1.6520),(.0375,-.140,1.6350)],.0013),([(.0390,-.137,1.6130),(.0440,-.132,1.5960),(.0420,-.134,1.5800)],.0013),([(-.0560,-.115,1.5760),(-.0400,-.135,1.5680),(-.0330,-.140,1.5700)],.0012),([(-.0150,-.155,1.5480),(-.0170,-.153,1.5360),(-.0130,-.152,1.5260)],.0010)):
        d,t=line(q,pts,False);f=np.sin(np.pi*np.clip(t*.9+.05,0,1))**.4;w=w*(1.2-.5*t);s=np.exp(-(d/w)**2)*f;scar=np.maximum(scar,np.exp(-(d/(w*1.5))**2)*f);h+=.0009*np.exp(-(d/(w*1.6))**2)*f-.0011*np.exp(-(d/(w*.55))**2)*f
    # lips crack downwards, the brow and the jaw are leather, the rest pores
    lip=np.exp(-(((x)/.0275)**4))*np.exp(-((z-1.5555-.0010*np.cos(x*110))/.0072)**4)*smooth(-.128,-.137,y)
    h-=.00035*lip*np.abs(np.sin(r[...,0]*1500+noise3(r,300.)*2.2))**6
    thick=np.clip(.55*smooth(1.640,1.670,z)+.8*np.exp(-((z-1.525)/.022)**2)+.4*smooth(.045,.070,x),0,1);h+=grainy(p,0,1.15+.8*thick);leather=cells(r*np.array([1.,1.,1.7]),210.);h+=.00042*thick*m*(leather-.45)
    h+=.00045*noise3(r,150.)+.00018*noise3(r,420.)
    warts=cells(r+.11,68.);wm=smooth(.17,.09,warts)*smooth(.1,.4,noise3(r+7,22.))*(1-lip)*smooth(.018,.03,x);h+=.0011*wm*m
    # the colour: slate, warm where blood is near, blue in the hollows
    c=np.zeros(z.shape+(3,))+np.array([.365,.360,.352]);mix=lambda a,b,t:a+(np.array(b)-a)*np.clip(t,0,1)[...,None]
    c*=(1+.085*noise3(r,38.)+.06*noise3(r+2,95.)+.05*noise3(r+5,240.))[...,None];c=mix(c,[.285,.315,.365],.55*smooth(0,.6,noise3(r+9,26.)))
    c=mix(c,[.52,.335,.290],.55*np.exp(-(x/.020)**2-((z-1.588)/.014)**2)*front+.26*np.exp(-((x-.050)/.018)**2-((z-1.594)/.016)**2)*front+.50*smooth(.078,.100,x)*smooth(1.57,1.60,z)+.18*np.exp(-((x-.02)/.03)**2-((z-1.518)/.012)**2)*front)
    c=mix(c,[.30,.175,.170],.85*lip);c=mix(c,[.13,.07,.075],.85*np.exp(-((z-1.5567+.10*np.maximum(0,x-.012))/.0016)**2)*smooth(.034,.028,x)*smooth(-.128,-.137,y))
    # soot round the eyes, drawn down to the cheek with the fingers
    e=np.sqrt(((x-.0325)/1.55)**2+((z-1.6250)/1.)**2);soot=smooth(.0165,.0075,e+noise3(r,130.)*.0022)*front
    for q0 in(.0265,.0340,.0415):soot=np.maximum(soot,.80*smooth(.0024,.0010,np.abs(x-q0-.02*(1.605-z))+noise3(r,210.)*.0010)*smooth(1.578+.006*np.sin(q0*900),1.590,z)*smooth(1.620,1.612,z)*front)
    c=mix(c,[.060,.052,.056],.90*soot)
    c=mix(c,[.60,.500,.455],.70*scar);c=mix(c,[.27,.20,.18],.5*wm)
    c*=(1-.42*np.clip(dark,0,1))[...,None];cav=np.clip(-cu*2.6,-1,1);c*=(1+np.where(cav>0,.24,.44)*cav)[...,None];s=np.clip(ao,0,1)**.9;c*=(.36+.68*s)[...,None]*np.array([1-.05*0,1,1.])+(1-s)[...,None]*np.array([-.02,-.01,.03])
    # the skull shaved to a shadow under the hair
    c*=(1-.12*smooth(1.690,1.712,z+.3*(y+.1)*(y>-.1)))[...,None]
    rough=.60+.10*noise3(r,120.)-.13*lip-.09*np.exp(-(x/.022)**2)*smooth(1.57,1.60,z)*front+.10*soot+.08*thick-.05*scar;return h,c,rough
IRON_OWN=[('head/head-rectangular',.5),('chin/chin-width-incr',.6),('chin/chin-jaw-drop-incr',.3),('nose/nose-flaring-incr',.6),('nose/nose-width3-incr',.5),('mouth/mouth-scale-horiz-incr',.6),('mouth/mouth-angles-down',.5),('eyebrows/eyebrows-angle-down',.7),('forehead/forehead-trans-backward',.5),('neck/neck-scale-horiz-incr',.5)]
PEOPLES={8:dict(own=[IRON_OWN+lr(('ears/#-ear-shape-pointed',.9))+[('eyes/eye-height2-decr',.75),('asym/asym-brown-1-l',.5),('asym/asym-mouth-1-r',.5),('expression/units/caucasian/nose-left-elevation',.25)],
  [(n,w*.5) for n,w in IRON_OWN]+lr(('ears/#-ear-shape-pointed',.9),('cheek/#-cheek-bones-incr',.7))+[('eyes/eye-corner2-up',.5),('mouth/mouth-lowerlip-volume-incr',.6),('mouth/mouth-upperlip-volume-incr',.4),('chin/chin-width-decr',.2),('asym/asym-brown-1-l',.3)]],
  shape=iron_shape,fangs=iron_fangs,skin=iron_skin,depth=1.7,give={'mouth':.7})}
