PEOPLES={}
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
PEOPLES.update({8:dict(own=[IRON_OWN+lr(('ears/#-ear-shape-pointed',.9))+[('eyes/eye-height2-decr',.75),('asym/asym-brown-1-l',.5),('asym/asym-mouth-1-r',.5),('expression/units/caucasian/nose-left-elevation',.25)],
  [(n,w*.5) for n,w in IRON_OWN]+lr(('ears/#-ear-shape-pointed',.9),('cheek/#-cheek-bones-incr',.7))+[('eyes/eye-corner2-up',.5),('mouth/mouth-lowerlip-volume-incr',.6),('mouth/mouth-upperlip-volume-incr',.4),('chin/chin-width-decr',.2),('asym/asym-brown-1-l',.3)]],
  shape=iron_shape,fangs=iron_fangs,skin=iron_skin,depth=1.7,give={'mouth':.7})})
# --------------------------------------------- the painter of every other people
def fleshy(base,cool,blood,lip,brow=None,brows=1.,age=.3,stubble=0.,warts=0.,leather=0.,freckles=0.,lash=1.,scars=(),mark=None,rough=.56,blush=1.,shaven=0.):
    """Skin of the living: what changes from people to people are the numbers.
    brow: colour of the eyebrows, none without. mark: paint(r) gives how much
    and which colour of a drawing on the face."""
    def go(r,p,n,ao,cu,sex):
        w_=sex==1;x=np.abs(r[...,0]);z=r[...,2];y=r[...,1];front=smooth(-.06,-.11,y);old=age*(.55 if w_ else 1.);wob=noise3(r,60.)*.0018;q=r+np.dstack([wob,wob*0,noise3(r+3.,55.)*.0016]);h=np.zeros(z.shape);dark=np.zeros(z.shape)
        furrows(h,q,dark,[([(.0165,-.158,1.5880),(.0255,-.150,1.5720),(.0310,-.140,1.5600)],.0011*old,.0020),([(.0060,-.150,1.6350),(.0050,-.152,1.6450),(.0065,-.150,1.6530)],.0008*old,.0015),
          ([(.0205,-.140,1.6170),(.0300,-.142,1.6125),(.0410,-.134,1.6140)],.0006*old+.0002,.0013),([(.0480,-.124,1.6235),(.0570,-.112,1.6200)],.0006*old,.0009),([(.0480,-.124,1.6260),(.0580,-.110,1.6270)],.0006*old,.0009),([(0.,-.153,1.5410),(.0110,-.151,1.5400),(.0180,-.146,1.5425)],.0007,.0018)]+[([(0,-.147+.004*k,zz-.0015),(.018,-.145+.004*k,zz+.001),(.036,-.134+.004*k,zz-.001)],.0006*old,.0014) for k,zz in enumerate((1.6640,1.6745,1.6850))])
        # the fold of the upper lid
        furrows(h,r,dark,[([(.0195,-.140,1.6270),(.0270,-.143,1.6325),(.0360,-.140,1.6330),(.0465,-.128,1.6275)],.0007,.0009)])
        lip_=np.exp(-((x/.0250)**4))*np.exp(-((z-1.5555-.0010*np.cos(x*110))/.0066)**4)*smooth(-.128,-.137,y);h-=.00018*lip_*np.abs(np.sin(r[...,0]*1500+noise3(r,300.)*2.2))**6
        fine=(.55 if w_ else .85)*(1-lip_);h+=grainy(p,0,fine)+.00018*noise3(r,150.)*fine
        if leather:thick=np.clip(.55*smooth(1.640,1.670,z)+.7*np.exp(-((z-1.525)/.022)**2)+.5*smooth(.045,.070,x)+.15,0,1);h+=.00042*leather*thick*(cells(r*np.array([1.,1.,1.7]),210.)-.45)
        wm=0*z
        if warts:wt=cells(r+.11,68.);wm=smooth(.17,.09,wt)*smooth(.1,.4,noise3(r+7,22.))*(1-lip_)*smooth(.018,.03,x)*warts;h+=.0010*wm
        c=np.zeros(z.shape+(3,))+np.array(base);mix=lambda a,b,t:a+(np.array(b)-a)*np.clip(t,0,1)[...,None]
        c*=(1+.05*noise3(r,38.)+.035*noise3(r+2,95.)+.035*noise3(r+5,240.))[...,None];c=mix(c,cool,.45*smooth(0,.6,noise3(r+9,26.))+.35*np.exp(-((x-.0325)/.017)**2-((z-1.6165)/.007)**2)*front+.25*smooth(1.60,1.54,z)*smooth(.02,.05,x)*(0 if w_ else 1))
        c=mix(c,blood,blush*(.45*np.exp(-(x/.016)**2-((z-1.588)/.012)**2)*front+.36*np.exp(-((x-.045)/.018)**2-((z-1.592)/.016)**2)*front+.45*smooth(.078,.100,x)*smooth(1.57,1.60,z)+.16*np.exp(-(x/.02)**2-((z-1.518)/.012)**2)*front+.20*np.exp(-((x-.0325)/.020)**2-((z-1.6330)/.005)**2)*front))
        if freckles:f=cells(r+.51,310.);c=mix(c,np.array(blood)*.62,freckles*smooth(.30,.16,f)*smooth(-.1,.3,noise3(r+4,60.))*np.exp(-((z-1.600)/.020)**2)*smooth(.066,.045,x)*front)
        c=mix(c,lip,(.88 if w_ else .62)*lip_);c=mix(c,np.array(lip)*.38,.85*np.exp(-((z-1.5567+.06*np.maximum(0,x-.012))/.0011)**2)*smooth(.030,.024,x)*smooth(-.128,-.137,y))
        # lashes: the edge of the lids, heavier above and outside
        e=np.sqrt(((x-.0325)/1.62)**2+((z-1.6245)/.92)**2);l=smooth(.0104,.0084,e)*front;c=mix(c,[.055,.040,.040],lash*l*(.85*smooth(1.6225,1.6265,z)+.35)*(1. if w_ else .72));soft=smooth(.0150,.0095,e)*front;c=mix(c,np.array(cool)*.62,(.42 if w_ else .30)*soft*(1-l))
        if brow is not None:
            d,t_=line(r+np.dstack([wob*.25,wob*0,wob*.35]),[(.0110,-.152,1.6395),(.0235,-.150,1.6455),(.0370,-.144,1.6485),(.0530,-.122,1.6420)] if w_ else [(.0100,-.152,1.6385),(.0235,-.150,1.6430),(.0390,-.142,1.6450),(.0545,-.120,1.6385)]);wide=(.0030 if w_ else .0036)*brows*(1.05-.62*t_**1.5)
            hair_=.5+.5*np.sin((r[...,0]*np.sign(r[...,0]+1e-9)*.75-z*(.95-.9*t_))*3300+noise3(r,420.)*2.6);b=smooth(1.35,.45,d/wide+.55*(1-hair_)-.15)*front;c=mix(c,brow,.90*b);h+=.00035*b*hair_
        if stubble and not w_:
            s_=smooth(1.585,1.555,z+.10*np.maximum(0,.045-x)*0)*smooth(-.02,-.05,y)+.8*np.exp(-((z-1.572)/.007)**2)*smooth(.026,.018,x)*front+smooth(.052,.066,x)*smooth(1.635,1.60,z)*smooth(-.03,-.05,y);s_=np.clip(s_,0,1)*(1-lip_);dots=smooth(.42,.18,cells(p+.2,1250.));c=mix(c,(np.array(brow) if brow is not None else np.array([.1,.08,.07])),stubble*s_*(.34+.55*dots));h+=.00010*s_*dots
        scar=np.zeros(z.shape)
        for pts,wd in (scars[sex] if scars else ()):
            d,t_=line(q,pts,False);f=np.sin(np.pi*np.clip(t_*.9+.05,0,1))**.4;w2=wd*(1.2-.5*t_);scar=np.maximum(scar,np.exp(-(d/(w2*1.4))**2)*f);h+=.0007*np.exp(-(d/(w2*1.6))**2)*f-.0010*np.exp(-(d/(w2*.55))**2)*f
        c=mix(c,np.array(base)*1.28+[.05,.0,.0],.62*scar);c=mix(c,np.array(cool)*.8,.5*wm)
        if mark:
            m_,mc=mark(r,sex);c=mix(c,mc,m_*(.86+.14*noise3(r,180.)))
        c*=(1-.36*np.clip(dark,0,1))[...,None];cav=np.clip(-cu*2.4,-1,1);c*=(1+np.where(cav>0,.16,.32)*cav)[...,None];s=np.clip(ao,0,1)**.9;c*=(.40+.64*s)[...,None];c+=(1-s)[...,None]*np.array([.030,-.004,-.006])
        if shaven:c*=(1-shaven*smooth(1.672,1.702,z+.30*(y+.1)*(y>-.1)))[...,None]
        ro=rough+.08*noise3(r,120.)-.16*lip_-.08*np.exp(-(x/.020)**2)*smooth(1.57,1.60,z)*front+.05*leather;return h,c,ro
    return go
def tusks(at,line_,thick,girl=.6,bands=(),**k):
    def go(P,r,sex):
        i=np.argmin(((r-at)**2).sum(1));j=np.argmin(((r-np.array(at)*[-1,1,1])**2).sum(1));a=(P[i]+P[j]*[-1,1,1])/2;b=1. if sex==0 else girl;return tusk(P,sex,a+[0,.0040,-.0040],np.array(line_)*[b,b**.6,b],thick*b**.7,bands=bands,**k)
    return go
def strokes(col,*lines):
    """War paint and tattoos: lines with a width that thins at both ends."""
    def go(r,sex):
        m=np.zeros(r.shape[:-1])
        for pts,wd,mirror in lines:
            d,t=line(r+(noise3(r,240.)*.0004)[...,None],pts,mirror);m=np.maximum(m,smooth(1.15,.8,d/(wd*(.25+.95*np.sin(np.pi*np.clip(t*.92+.04,0,1))**.7))))
        return m*.85,col
    return go
def halve(rows,k):return [(n,w*k) for n,w in rows]
# ------------------------------------------------------------- the half elves
HALFELF_OWN=[('head/head-oval',.5),('head/head-scale-vert-incr',.12),('chin/chin-width-decr',.25),('nose/nose-scale-horiz-decr',.35),('eyes/eye-corner2-up',.2)]+lr(('cheek/#-cheek-bones-incr',.7),('cheek/#-cheek-volume-decr',.35))
def halfelf_shape(c):
    m=c.sex==0
    if m:
        c.bump((.028,-.148,1.6440),(.022,.03,.0075),(0,-.0035,-.0010));c.bump((.052,-.075,1.5470),(.016,.030,.0170),(.0040,0,-.0020));c.bump((0,-.146,1.5190),(.017,.03,.0110),(0,-.0030,-.0015))
    c.bump((.053,-.115,1.6030),(.014,.026,.0090),(.0022,-.0030,.0010));c.bump((.049,-.115,1.5760),(.013,.03,.0130),(-.0025,.0020,0))
    c.bump((0,-.158,1.6050),(.0060,.02,.0130),(0,-.0020,0));c.bump((0,-.150,1.6280),(.008,.02,.0070),(0,-.0015,0));c.bump((0,-.168,1.5870),(.0085,.018,.0070),(0,.0008,.0012 if m else .0028))
    c.bump((0,-.156,1.5500),(.015,.02,.0050),(0,-.0014 if m else -.0030,.0));c.bump((0,-.156,1.5615),(.012,.02,.0040),(0,-.0004 if m else -.0020,.0006))
    ears(c,.004,.020,.030,1.5);neck(c,1.02 if m else .94,1.)
# -------------------------------------------------------------- the half orcs
HALFORC_OWN=[('head/head-square',.55),('chin/chin-width-incr',.55),('nose/nose-width3-incr',.5),('nose/nose-flaring-incr',.45),('mouth/mouth-scale-horiz-incr',.35),('eyebrows/eyebrows-angle-down',.35),('neck/neck-scale-horiz-incr',.4)]
def halforc_shape(c):
    m=1. if c.sex==0 else .45;z=c.r[:,2]
    c.bump((.026,-.148,1.6440),(.021,.035,.0085),(0,-.0082*m,-.0034*m));c.bump((0,-.150,1.6420),(.0095,.03,.0090),(0,-.0045*m,-.0020*m));c.bump((.056,-.115,1.6040),(.016,.030,.0110),(.0045,-.0050,.001));c.bump((.051,-.112,1.5745),(.014,.03,.0140),(-.0030,.0025,0))
    c.bump((0,-.168,1.5890),(.012,.018,.0100),(0,.0040*m,.0010));c.bump((.0110,-.152,1.5840),(.0070,.018,.0070),(.0030*m+.0008,0,0));c.bump((0,-.155,1.6085),(.0075,.02,.0060),(0,-.0022*m,0));c.push(c.at((0,-.155,1.6080),(.010,.02,.0080))*c.s,(.0012*m,0,0))
    low=smooth(1.600,1.545,z)*(np.arange(len(c.r))<N0);c.wide(low,1+.085*m);j=smooth(1.5580,1.5450,z)*smooth(-.050,-.100,c.r[:,1])*(np.arange(len(c.r))<N0);c.push(j,(0,-.0050*m-.001,-.0010))
    c.bump((.058,-.072,1.5480),(.018,.034,.0220),(.0085*m,-.002,-.0045*m));c.bump((0,-.146,1.5200),(.024,.03,.0130),(0,-.0055*m,-.0030*m));c.bump((0,-.156,1.5485),(.020,.02,.0050),(0,-.0030,.0010));c.bump((.0190,-.150,1.5510),(.0055,.02,.0050),(0,-.0030*m-.0012,0))
    ears(c,.006,.016,.012,1.3);neck(c,1.24 if c.sex==0 else 1.04,1.14 if c.sex==0 else 1.02)
# ---------------------------------------------------------------- the trolls
TROLL_OWN=[('head/head-rectangular',.5),('forehead/forehead-trans-backward',.8),('mouth/mouth-scale-horiz-incr',.8),('nose/nose-scale-vert-incr',.6),('nose/nose-width2-incr',.5),('eyes/eye-push1-in',.4)]+lr(('cheek/#-cheek-volume-decr',.7),('cheek/#-cheek-bones-incr',.7))
def troll_shape(c):
    m=1. if c.sex==0 else .62;z=c.r[:,2];f=(np.arange(len(c.r))<N0);front=smooth(-.03,-.10,c.r[:,1])
    # long and narrow: everything under the eyes is drawn down
    c.push(np.clip((1.606-z)/.09,0,1.05)*smooth(.03,-.06,c.r[:,1]),(0,-.004*m,-.0190*m));c.wide(smooth(1.700,1.655,z)*smooth(1.52,1.56,z)*f,.955)
    c.p[:,1]+=.018*m*smooth(1.655,1.725,z)*front
    # heavy brow, deep sockets
    c.bump((.024,-.148,1.6440),(.020,.035,.0080),(0,-.0110*m,-.0040*m));c.bump((.049,-.135,1.6465),(.014,.035,.0080),(.0045*m,-.0060*m,.0030*m));c.bump((0,-.150,1.6420),(.0090,.03,.0085),(0,-.0070*m,-.0015*m))
    # the nose: long, hooked, hanging over the lip
    c.bump((0,-.156,1.6140),(.0085,.022,.0160),(0,-.0090*m,0));c.bump((0,-.168,1.5920),(.0105,.026,.0140),(0,-.0230*m,-.0120*m));c.bump((0,-.172,1.5830),(.0085,.022,.0070),(0,-.0060*m,-.0110*m));c.bump((.0115,-.152,1.5850),(.0070,.018,.0080),(.0032*m,-.0040*m,.0008))
    c.bump((.055,-.115,1.6060),(.014,.030,.0100),(.0062,-.0072,.0025));c.bump((.050,-.112,1.5760),(.015,.03,.0170),(-.0070*m,.0060*m,0))
    # the lower jaw comes far forward
    j=smooth(1.5580,1.5430,z)*smooth(-.040,-.100,c.r[:,1])*f;c.push(j,(0,-.0125*m-.001,-.0010));c.bump((0,-.146,1.5190),(.022,.03,.0140),(0,-.0100*m,-.0100*m));c.bump((.052,-.080,1.5450),(.016,.036,.0200),(.0060*m,-.002,-.0030*m));c.bump((.0255,-.145,1.5530),(.0080,.02,.0065),(.0030*m,-.0055*m,0))
    c.bump((0,-.156,1.5485),(.020,.02,.0050),(0,-.0030*m,.0015*m))
    w=ears(c,.074,.030,.016,1.55,1.592,1.622);c.push(w*c.at((.085,-.03,1.600),(.02,.03,.0060)),(0,.004,-.004));neck(c,1.10 if c.sex==0 else .98,1.12 if c.sex==0 else 1.02)
TROLL_SCARS=[[([(.0300,-.146,1.6600),(.0360,-.146,1.6440),(.0385,-.137,1.6350)],.0012),([(-.0500,-.120,1.5920),(-.0440,-.126,1.5760)],.0012)],[([(-.0480,-.120,1.6000),(-.0400,-.132,1.5860)],.0010)]]
PEOPLES.update({
 9:dict(own=[HALFELF_OWN,halve(HALFELF_OWN,.7)+[('mouth/mouth-lowerlip-volume-incr',.35),('mouth/mouth-upperlip-volume-incr',.35),('eyes/eye-corner2-up',.35)]+[('eyes/eye-scale-incr',.3)]],shape=halfelf_shape,depth=1.1,rim=(.90,.98),fall=(.28,.75),
  skin=fleshy([.625,.485,.405],[.530,.430,.395],[.690,.390,.320],[.620,.300,.270],brow=[.165,.110,.075],brows=1.3,age=.18,stubble=.10,freckles=.35,rough=.55,mark=strokes([.13,.24,.22],([(.0560,-.100,1.6360),(.0600,-.095,1.6240),(.0575,-.100,1.6120),(.0520,-.110,1.6040)],.0011,False),([(.0620,-.092,1.6300),(.0660,-.085,1.6220),(.0630,-.090,1.6130)],.0008,False)))),
 10:dict(own=[HALFORC_OWN,halve(HALFORC_OWN,.45)+[('mouth/mouth-lowerlip-volume-incr',.5),('mouth/mouth-upperlip-volume-incr',.3)]+lr(('cheek/#-cheek-bones-incr',.5))],shape=halforc_shape,depth=1.4,rim=(.93,.95),fall=(.28,.75),fangs=tusks([.0190,-.1475,1.5515],[[0,0,0],[.0015,-.0045,.0050],[.0035,-.0070,.0115],[.0040,-.0062,.0180]],.0043,.72),
  skin=fleshy([.440,.400,.290],[.345,.350,.285],[.520,.330,.245],[.400,.235,.200],brow=[.085,.068,.055],brows=1.25,age=.55,stubble=.32,leather=.35,warts=.25,rough=.58,scars=[[([(.0430,-.142,1.6680),(.0400,-.143,1.6480),(.0420,-.132,1.6360)],.0011),([(.0410,-.134,1.6100),(.0460,-.128,1.5930)],.0011),([(-.0090,-.155,1.5680),(-.0120,-.155,1.5560),(-.0100,-.153,1.5420)],.0010)],[([(-.0480,-.122,1.6040),(-.0360,-.138,1.5880)],.0010)]])),
 11:dict(own=[TROLL_OWN,halve(TROLL_OWN,.6)+[('mouth/mouth-lowerlip-volume-incr',.5)]],shape=troll_shape,depth=1.6,rim=(.92,.95),fall=(.28,.75),fangs=tusks([.0230,-.1470,1.5520],[[0,0,0],[.0060,-.0110,.0010],[.0165,-.0230,.0100],[.0260,-.0290,.0290],[.0290,-.0270,.0520]],.0072,.60,bands=((.30,.37),)),
  skin=fleshy([.265,.365,.410],[.200,.330,.300],[.360,.320,.400],[.250,.225,.300],brow=None,age=1.,leather=.9,warts=.7,rough=.57,blush=.8,shaven=.10,lash=.9,scars=TROLL_SCARS,mark=strokes([.62,.60,.52],([(.0360,-.138,1.6120),(.0480,-.124,1.5990),(.0540,-.112,1.5830)],.0017,True),([(.0400,-.132,1.6050),(.0440,-.128,1.5900),(.0450,-.124,1.5740)],.0014,True),([(0,-.150,1.6560),(0,-.146,1.6720),(0,-.138,1.6900)],.0019,True),([(.0120,-.150,1.6580),(.0135,-.146,1.6720),(.0120,-.140,1.6840)],.0013,True))))})
