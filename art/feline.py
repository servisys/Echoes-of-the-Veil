# The beast folk: the points of the same head, laid over the head of a cat.
# The cat is a sum of soft bodies (skull, cheeks, bridge, muzzle, pads, chin);
# the points go near by a few places that answer each other, then slide on its
# surface. So the picture, the lids and the slit of the mouth stay those that
# heads.py knows. Read after peoples.py.
def cat_bodies(m):
    """Each: middle, half sizes, tilt towards the front, how softly it joins. m: 1 for him, 0 for her."""
    g=lambda a,b:a*m+b*(1-m)
    return [((0,-.030,1.652),(.0800,.0930,g(.0610,.0600)),0,0),
     ((.0380,-.072,1.602),(g(.0470,.0425),.0500,.0420),0,.020),((.0385,-.057,1.569),(g(.0370,.0310),.0460,.0360),0,.020),
     ((.0290,-.108,g(1.6470,1.6475)),(.0290,g(.0215,.0175),g(.0125,.0105)),.10,.010),
     # these two run from a place to another, with a thickness at each end
     ((0,-.106,1.6420),(0,-.1700,1.5915),g(.0235,.0205),g(.0145,.0125),.010),((.0440,-.092,1.6040),(.0190,-.146,1.5800),.0230,g(.0190,.0170),.014),
     ((0,-.140,1.5720),(g(.0370,.0315),.0440,.0260),0,.016),
     ((.0150,-.1720,1.5700),(g(.0190,.0165),g(.0190,.0175),g(.0150,.0135)),0,.005),
     ((0,-.120,1.5450),(g(.0370,.0320),.0600,.0190),0,.012),((0,-.1575,g(1.5475,1.5490)),(g(.0185,.0150),.0195,g(.0135,.0115)),0,.004),
     ((0,-.1815,1.5890),(g(.0130,.0112),.0085,.0068),-.30,.0030),((.0062,-.1815,1.5862),(.0064,.0066,.0045),0,.002)]
def cat_far(p,m):
    """How far from the skin of the cat, less than nothing inside."""
    q=p.copy();q[:,0]=np.abs(q[:,0]);out=None
    for body in cat_bodies(m):
        if len(body)==5:
            a,b,ra,rb,k=body;a=np.array(a);v=np.array(b)-a;t=np.clip(((q-a)@v)/(v@v),0,1);d=np.linalg.norm(q-a-t[:,None]*v,axis=1)-(ra+(rb-ra)*t);w=np.maximum(k-np.abs(out-d),0)/k;out=np.minimum(out,d)-w*w*k/4;continue
        c,h,t,k=body
        v=q-c;y=v[:,1]*math.cos(t)+v[:,2]*math.sin(t);z=-v[:,1]*math.sin(t)+v[:,2]*math.cos(t);v=np.c_[v[:,0],y,z];h=np.array(h);a=np.linalg.norm(v/h,axis=1);b=np.linalg.norm(v/h/h,axis=1);d=np.where(b>1e-6,a*(a-1)/np.maximum(b,1e-6),-h.min())
        if out is None:out=d
        else:w=np.maximum(k-np.abs(out-d),0)/k;out=np.minimum(out,d)-w*w*k/4
    # a furrow down the middle, from the leather to the lip
    return out+.0035*np.exp(-(q[:,0]/.0022)**2)*smooth(1.557,1.562,q[:,2])*smooth(1.5835,1.5800,q[:,2])*(q[:,1]<-.15)
def cat_slope(p,m,e=4e-4):
    return unit(np.c_[tuple(cat_far(p+np.eye(3)[k]*e,m)-cat_far(p-np.eye(3)[k]*e,m) for k in range(3))])
def lay_cat(p,m,turns=6):
    for _ in range(turns):p=p-cat_slope(p,m)*np.clip(cat_far(p,m),-.01,.01)[:,None]*.9
    return p
# Places of the neutral head and where they go.
CAT_PLACES=np.array([[(.0325,-.135,1.6245),(.0365,-.122,1.6240)],[(.0180,-.140,1.6215),(.0200,-.132,1.6185)],[(.0475,-.127,1.6260),(.0520,-.108,1.6300)],[(0,-.150,1.6400),(0,-.140,1.6380)],[(.0300,-.146,1.6450),(.0310,-.132,1.6460)],[(0,-.155,1.6120),(0,-.168,1.6060)],
 [(0,-.170,1.5880),(0,-.193,1.5880)],[(.0150,-.150,1.5850),(.0125,-.188,1.5850)],[(0,-.155,1.5780),(0,-.187,1.5810)],[(0,-.157,1.5650),(0,-.190,1.5690)],[(0,-.155,1.5555),(0,-.180,1.5600)],[(.0130,-.153,1.5555),(.0150,-.182,1.5555)],[(.0255,-.140,1.5550),(.0290,-.160,1.5580)],[(0,-.146,1.5170),(0,-.170,1.5380)],[(0,-.151,1.5400),(0,-.180,1.5480)],[(.0220,-.140,1.5700),(.0270,-.180,1.5720)],
 [(.0500,-.115,1.6000),(.0600,-.105,1.6000)],[(.0550,-.080,1.5450),(.0660,-.070,1.5500)],[(.0700,-.060,1.6300),(.0800,-.055,1.6200)],[(.0720,-.02,1.62),(.0820,-.02,1.61)],[(0,-.140,1.6900),(0,-.112,1.6880)],[(0,-.09,1.7300),(0,-.07,1.7100)],[(0,0,1.7450),(0,0,1.7150)],[(0,.075,1.6900),(0,.063,1.6750)],[(.060,0,1.70),(.062,0,1.692)],[(0,.080,1.62),(0,.062,1.62)],[(0,-.09,1.500),(0,-.09,1.512)],[(0,.05,1.53),(0,.05,1.53)],[(.055,0,1.53),(.055,0,1.53)]],float)
def bend_cat(p):
    a,b=CAT_PLACES[:,0],CAT_PLACES[:,1];s=a[:,0]>0;A=np.vstack([a,a[s]*[-1,1,1]]);B=np.vstack([b,b[s]*[-1,1,1]]);k=lambda u,v:np.linalg.norm(u[:,None]-v[None],axis=2);n=len(A);M=np.zeros((n+4,n+4));M[:n,:n]=k(A,A);M[:n,n]=1;M[:n,n+1:]=A;M[n:,:n]=M[:n,n:].T;W=np.linalg.solve(M,np.vstack([B-A,np.zeros((4,3))]));return p+k(p,A)@W[:n]+W[n]+p@W[n+1:]
def around(q):
    e=np.vstack([q[:,[k,(k+1)%4]] for k in range(4)]);return np.unique(np.vstack([e,e[:,::-1]]),axis=0)
def edges_():
    """Points on the border of a hole."""
    e=np.sort(np.vstack([Q[:,[k,(k+1)%4]] for k in range(4)]),1);u,n=np.unique(e,axis=0,return_counts=True);return np.unique(u[n==1])
def feline_shape(c):
    r=c.r;x=c.x;y=r[:,1];z=r[:,2];f=np.arange(len(r))<N0;m=1. if c.sex==0 else 0.;P0=c.p.copy()
    P=bend_cat(r);P[~f]=P0[~f]
    rim=edges_();rim=rim[f[rim]];mouth=rim[(x[rim]<.045)&(z[rim]>1.53)&(z[rim]<1.58)&(y[rim]<-.09)]
    eye=np.exp(-(((np.c_[x,y,z]-[.0325,-.135,1.6245])/[.0175,.03,.0115])**2).sum(1)**2);base=RINGS[0]
    free=f.copy();free[mouth]=False;free[base]=False;E=around(Q);n_=np.bincount(E[:,0],minlength=len(P))[:,None]
    swing=lambda a:1.5580-.0045*np.sin(np.clip(np.abs(a)/.0170,0,1)*np.pi)**.8+.16*np.maximum(0,np.abs(a)-.0175)
    P[mouth,2]=swing(P[mouth,0]);P[mouth]=lay_cat(P[mouth],m,8);P[mouth,2]=swing(P[mouth,0]);P[mouth]-=cat_slope(P[mouth],m)*.0035
    for s in(1,-1):
        hole=rim[(r[rim,0]*s>.055)&(z[rim]>1.55)&(y[rim]>-.09)]
        if len(hole):P[hole]=P[hole].mean(0);free[hole]=False
    keep=np.where(free,1.,0.)[:,None]*(1-.92*eye)[:,None]
    for t in range(60):
        a=np.zeros_like(P);np.add.at(a,E[:,0],P[E[:,1]]);P=P+(a/n_-P)*keep*(.55 if t<45 else .25)
        if t%3==2:P=np.where(free[:,None],lay_cat(P,m,2),P)
    # the lids keep their own form, carried to where the eye is
    here=np.array([.0325,-.135,1.6245])
    for s in(1,-1):
        o=here*[s,1,1];at=lay_cat(np.array([[s*.0365,-.125,1.6225]]),m,8)[0]+[0,.0055,0];n=((r[:,0]*s)>0)*eye;P=P*(1-n[:,None])+(P0-o+at)*n[:,None]
    c.p=P*f[:,None]+P0*(~f)[:,None]
    c.bump((.0300,-.145,1.6460),(.0200,.04,.0070),(0,-.0030-.0030*m,-.0010*m))
    neck(c,1.30 if m else 1.10,1.16 if m else 1.04)
def combed(p,way,long,seed,coarse=1):
    """Noise drawn out along the hair, in the picture: way is where it lies,
    long how far, in metres. Returns values about nought."""
    H,W=p.shape[:2];rng=np.random.default_rng(seed);w=rng.normal(size=(H//coarse+1,W//coarse+1));w=np.kron(w,np.ones((coarse,coarse)))[:H,:W];w=gaussian_filter(w,.45*coarse)
    pu=np.gradient(p,axis=1);pv=np.gradient(p,axis=0);lu=np.maximum((pu**2).sum(-1),1e-9);lv=np.maximum((pv**2).sum(-1),1e-9);du=(pu*way).sum(-1)/lu;dv=(pv*way).sum(-1)/lv;k=12;st=long/k
    yy,xx=np.mgrid[0:H,0:W].astype(float);out=w.copy();n=1.
    X,Y=xx.copy(),yy.copy()
    for t in range(k):
        i=np.clip(Y,0,H-1).astype(int);j=np.clip(X,0,W-1).astype(int);X=X+np.clip(du[i,j]*st,-3.5,3.5);Y=Y+np.clip(dv[i,j]*st,-3.5,3.5);a=1-t/k*.8;out+=a*w[np.clip(Y,0,H-1).astype(int),np.clip(X,0,W-1).astype(int)];n+=a*a
    out/=np.sqrt(n);return out/out.std()
def feline_skin(r,p,n,ao,cu,sex):
    m=sex==0;x=np.abs(p[...,0]);y=p[...,1];z=p[...,2];nose=np.array([0,-.186,1.592]);e_=np.array([.0365,-.125,1.6225])
    # from the nose the hair runs back over the bridge, out over the cheeks, down under the chin
    way=p-nose;way[...,2]-=.55*np.maximum(0,x-.030)+.6*np.maximum(0,1.572-z);way-=n*(way*n).sum(-1,keepdims=True);way=unit(way);far=np.linalg.norm(p-nose,axis=-1)
    long=.0045+.0060*smooth(.02,.09,far);f1=combed(p,way,.0075,1);f2=combed(p,way,.0110,2,2);f3=combed(p,way,.0150,3,5);fur=.45*f1+.40*f2+.45*f3
    leather=smooth(.0158,.0140,x+.62*np.maximum(0,1.5895-z)+.0002*f1)*smooth(1.5805,1.5830,z)*smooth(1.5975,1.5955,z-.0016*np.cos(x*260))*(y<-.166)
    edge=np.sqrt((((r[...,0]*np.sign(r[...,0]+1e-9)-.0325)/1.62)**2)+((r[...,2]-1.6245)/.92)**2);lid=smooth(*((.0110,.0086) if m else (.0098,.0076)),edge+.0006*f1)*smooth(-.06,-.11,r[...,1])
    lipd=np.abs(r[...,2]-1.5557)+.35*np.maximum(0,np.abs(r[...,0])-.0265);lip=smooth(.0030,.0012,lipd)*smooth(-.110,-.125,r[...,1])
    bare=np.clip(leather+lid+lip*.8,0,1)
    base=np.array([.455,.262,.128]) if m else np.array([.505,.315,.165]);pale=np.array([.80,.70,.545]);dark=np.array([.058,.040,.032]);mix=lambda a,b,t:a+(np.array(b)-a)*np.clip(t,0,1)[...,None]
    c=np.zeros(z.shape+(3,))+base;j=.0011*f3+.0007*f2;c=mix(c,base*[.70,.62,.55],.75*smooth(1.655,1.690,z+j)+.35*smooth(.02,.0,x)*smooth(1.60,1.64,z))
    blob=lambda at,s,k=1.:np.exp(-(((np.dstack([x,y,z])-at)/s)**2).sum(-1))*k
    white=np.clip(smooth(1.5860,1.5790,z+j*1.6+.10*np.maximum(0,.012-x)*0)*smooth(.041,.031,x+j)*(y<-.120)+smooth(1.560,1.550,z+j)*(y<-.03)*smooth(.060,.045,x)+blob([.0320,-.130,1.6440],[.0135,.05,.0062],1.35)+blob([.0360,-.130,1.6095],[.0165,.05,.0050],1.15)+blob([.0640,-.08,1.590],[.016,.05,.012],.55),0,1);c=mix(c,pale,white*.95)
    # tabby: the letter on the brow, tears, two lines to the cheeks, bars on the skull
    ink=np.zeros(z.shape);q=np.dstack([x+j,y,z+j*.8])
    def bar(pts,w,k=1.):
        nonlocal ink
        d,t=line(q,pts,False);ink=np.maximum(ink,k*smooth(1.25,.55,d/(w*(.35+.80*np.sin(np.pi*np.clip(t*.86+.09,0,1))**.8))))
    lay=lambda *a:[tuple(v) for v in lay_cat(np.array(a,float),float(m),8)]
    bar(lay((.0195,-.140,1.6165),(.0215,-.152,1.6000),(.0260,-.150,1.5880),(.0310,-.142,1.5800)),.0036)
    bar(lay((.0530,-.105,1.6290),(.0660,-.085,1.6270),(.0800,-.055,1.6180),(.0840,-.030,1.6060)),.0048);bar(lay((.0500,-.108,1.6060),(.0640,-.090,1.5980),(.0760,-.065,1.5840)),.0042,.92);bar(lay((.0480,-.110,1.5880),(.0600,-.092,1.5780),(.0690,-.070,1.5640)),.0036,.8)
    bar(lay((.0070,-.132,1.6500),(.0095,-.122,1.6700),(.0085,-.100,1.6920),(.0080,-.060,1.7080),(.0080,-.010,1.7130)),.0040);bar(lay((.0180,-.130,1.6540),(.0230,-.115,1.6740),(.0230,-.090,1.6930),(.0220,-.050,1.7050),(.0220,.000,1.7070)),.0044);bar(lay((.0390,-.118,1.6560),(.0430,-.100,1.6740),(.0430,-.070,1.6890),(.0420,-.030,1.6950)),.0048,.95);bar(lay((.0560,-.095,1.6500),(.0640,-.070,1.6640),(.0660,-.040,1.6720)),.0044,.85)
    for k in range(4):bar(lay((.0100,.020+.017*k,1.70-.016*k),(.0400,.018+.016*k,1.69-.017*k),(.0700,.010+.013*k,1.665-.019*k)),.0050,.85)
    c=mix(c,dark,ink*(.90 if m else .80))
    # each hair takes the light for itself; pads carry rows of dots, where whiskers grow
    c*=(1+.17*fur*(1-bare))[...,None]
    for a,b in((.0125,1.5745),(.0180,1.5765),(.0235,1.5760),(.0145,1.5690),(.0200,1.5705),(.0255,1.5700),(.0165,1.5640),(.0220,1.5650)):c=mix(c,dark*1.4,.75*smooth(.0013,.0007,np.hypot(x-a,z-b))*(y<-.14))
    c=mix(c,[.050,.035,.032],lid);c=mix(c,[.060,.036,.034],lip);hide_=cells(p,1500.);c=mix(c,(np.array([.120,.070,.066]) if m else np.array([.300,.150,.135]))*1.,leather);c*=(1-.25*leather*smooth(.45,.15,hide_))[...,None]
    hole=np.exp(-((x-.0072)/.0024)**2-((z-1.5862)/.0016)**2)*(y<-.166);c=mix(c,[.016,.010,.010],1.3*hole);c=mix(c,[.03,.02,.02],.8*smooth(.0011,.0005,x)*smooth(1.5585,1.5605,z)*smooth(1.5885,1.5865,z)*(y<-.15))
    s=np.clip(ao,0,1)**.9;c*=(.42+.62*s)[...,None];cav=np.clip(-cu*2.,-1,1);c*=(1+np.where(cav>0,.10,.22)*cav)[...,None]
    h=(.00030*f3+.00020*f2+.00012*f1)*(1-bare)*(.55+.45*smooth(.02,.06,far))-.0009*hole+.00016*leather*hide_
    return h,c,.74-.32*leather-.30*lid-.28*lip+.05*np.clip(fur,-1,1)*(1-bare)
def feline_teeth(P,r,sex):
    """Two teeth that show under the lip, and the whiskers."""
    i=np.argmin(((r-[.0125,-.153,1.5575])**2).sum(1));a=P[i]*[1,1,1]+[0,-.0022,.0020];b=1. if sex==0 else .75;p,q,c=tusk(P,sex,a,np.array([[0,0,0],[.0004,-.0016,-.0045],[.0004,-.0004,-.0100]])*b,.0021*b,rings=6);p=list(p);q=list(q);c=list(c)
    for s in(1,-1):
        for x_,z_,o in((.0180,1.5765,[.80,.16,.20]),(.0235,1.5760,[.82,.34,.10]),(.0200,1.5705,[.84,.22,-.06]),(.0220,1.5650,[.76,.30,-.26])):
            g=lay_cat(np.array([[x_,-.183,z_]]),float(sex==0),8)[0]*[s,1,1];d=unit(np.array(o)*[s,1,1]);l=.062 if sex==0 else .056
            for j,t in enumerate((0,.35,.7,1.)):
                w=g+d*l*t+np.array([0,.25,-.40])*l*t*t*.6;k_=.00042*(1-.80*t);u=unit(np.cross(d,[0,0,1.]));v=np.cross(u,d)
                for a_ in range(12):p.append(w+(u*math.cos(a_*math.pi/6)+v*math.sin(a_*math.pi/6))*k_);c.append(np.array([.86,.82,.74]))
            n_=len(p)-48
            for j in range(3):
                for a_ in range(12):q.append((n_+j*12+a_,n_+j*12+(a_+1)%12,n_+(j+1)*12+(a_+1)%12,n_+(j+1)*12+a_))
    return np.array(p),np.array(q),np.array(c)
FELINE_OWN=[('eyes/eye-scale-incr',.8),('eyes/eye-corner2-up',.5),('eyes/eye-height2-incr',.3)]
PEOPLES.update({3:dict(own=[FELINE_OWN,FELINE_OWN],shape=feline_shape,depth=1.,skin=feline_skin,fangs=feline_teeth,eye=lambda s:((1.28,.22),(1.42,.26))[s])})
