# The pieces themselves, read by garb.py.
notarm=lambda q:lambda c:abs(c.x)<q or c.z<1.2
trunk=lambda c:c.z<1.2 or abs(c.x)<.215
# ---------------------------------------------------------------- legs
wrinkle=lambda c:.0035*math.sin(c.z*95+6*noise.noise(c*9))*max(0,1-abs(c.z-.5)/.12)+.003*math.sin(c.z*120+8*noise.noise(c*7))*max(0,1-abs(c.z-.16)/.09)+.0025*noise.noise(c*14)
legs=P(dn(1.0),up(.09));low_=lambda c:abs(c.x)<.3
piece('LegSlim',cover(legs,.007,cloth,D,low_,rim=0,smooth=1,crease=wrinkle))
piece('LegHide',cover(legs,.008,hide,L,low_,rim=0,smooth=1,crease=wrinkle))
piece('LegBare',cover(P(dn(1.0),up(.09)),0.,flesh,S,low_,rim=0))
bag=lambda c:.010+.038*max(0,min(1,(c.z-.27)/.10))*max(0,min(1,(.95-c.z)/.35))**.6
piece('LegBaggy',cover(P(dn(1.0),up(.27)),bag,rough,B,low_,rim=.004,smooth=4,crease=lambda c:.007*math.sin(math.atan2(c.y,abs(c.x)-.108)*7+c.z*9)*min(1,max(0,(.95-c.z)/.3))),
    cover(P(dn(.32),up(.09)),.006,linen,N,low_,rim=0),[pair(limb(.10,.31,[(t,.012),(min(1,t+.10),.015),(min(1,t+.17),.011)],linen,N,'leg',thick=.003,bones=dict(calf_l=1.))) for t in(.02,.2,.38,.56,.74,.86)])
def greave():
    o=[limb(.12,.47,[(0,.016),(.1,.015),(.5,.030),(.8,.028),(1,.028)],steel,M,'leg',thick=.005,bones=dict(calf_l=1.),count=20)]
    o.append(limb(.455,.475,[(0,.027),(1,.029)],gold,TR,'leg',thick=.004,bones=dict(calf_l=1.),count=20));o.append(limb(.115,.135,[(0,.016),(1,.017)],gold,TR,'leg',thick=.004,bones=dict(calf_l=1.),count=20))
    k=loft('k',[(-.07,.03,.03,0,0),(-.05,.064,.066,0,0),(0,.076,.09,0,0),(.05,.066,.07,0,0),(.075,.034,.034,0,0)],steel,count=14,arc=(-1.7,1.7),thick=.005,bevel=0,place=T((.108,-.022,.505)));o.append(z(rigid(k,calf_l=.5,thigh_l=.5),M))
    f=loft('w',[(-.012,.044,.05,0,0),(0,.05,.056,0,0),(.012,.028,.032,0,0),(.016,.002,.002,0,0)],gold,count=8,thick=0,bevel=0,place=T((.182,.0,.505))@R(90,'Y'));o.append(z(rigid(f,calf_l=.5,thigh_l=.5),TR))
    ridge=tube([(.108,-.090-.014*math.sin(t*3.1),.14+.30*t) for t in[i/6 for i in range(7)]],[.002,.006,.007,.007,.006,.005,.002],steel,M,5);o.append(stick(ridge,calf_l=1.))
    for i in range(3):o.append(z(rigid(loft('c',[(.86-.085*i-.05,.104-.006*i,.112-.006*i,.108,-.002),(.86-.085*i+.045,.098-.006*i,.104-.006*i,.108,-.002)],steel,count=16,arc=(-1.75,1.95),thick=.005,bevel=.0015),thigh_l=.9,pelvis=.1),M))
    return [pair(x) for x in o]
piece('LegPlate',cover(legs,.006,mail,M,low_,rim=0),greave())
# ---------------------------------------------------------------- feet
old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=os.path.join(HERE,'..','assets','characters','hero.glb'))
new=[o for o in bpy.data.objects if o not in old];shoe=next(o for o in new if o.name.startswith('Shoes') or o.data and o.data.name.startswith('Shoes'))
def foot(mt,zone,grow=0.,tip=0.):
    bm=bmesh.new();bm.from_mesh(shoe.data);bm.transform(shoe.matrix_world);bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=1e-4);bm.normal_update()
    for v in bm.verts:
        v.co+=v.normal*grow
        k=max(0,(-v.co.y-.10)/.10);
        if tip:v.co.y-=tip*k*k;v.co.z+=tip*.55*k**3;v.co.x+=(math.copysign(.125,v.co.x)-v.co.x)*min(.8,k*k*.6)
        v.co.z=max(v.co.z,.003)
    me=bpy.data.meshes.new('f');bm.to_mesh(me);bm.free();me.materials.clear();me.materials.append(mt);o=link(me,'f')
    for p in me.polygons:p.use_smooth=True;p.material_index=0
    return z(near_foot(o),zone)
def near_foot(o):
    o.vertex_groups.clear();g={n:o.vertex_groups.new(name=n) for s in 'lr' for n in('foot_'+s,'ball_'+s,'calf_'+s)}
    for v in o.data.vertices:
        s='l' if v.co.x>0 else 'r';b=max(0,min(1,(-v.co.y-.075)/.035));c=max(0,min(1,(v.co.z-.09)/.08))
        for n,w in(('ball_',b*(1-c)),('calf_',c),('foot_',(1-b)*(1-c))):
            if w>.01:g[n+s].add([v.index],w,'REPLACE')
    return o
def shaft(z0,z1,rows,mt,zone,**k):return pair(limb(z0,z1,rows,mt,zone,'leg',bones=dict(calf_l=1.),count=18,**k))
sole=pair(stick(box((.088,.27,.018),(.118,-.055,.010),hide,D,R(3,'Z')),foot_l=.7,ball_l=.3))
piece('BootTall',foot(hide,L,.004),sole,shaft(.10,.44,[(0,.014),(.15,.011),(.5,.013),(1,.022)],hide,L),shaft(.37,.45,[(0,.040),(.5,.034),(1,.024)],hide,L),shaft(.15,.17,[(0,.018),(1,.018)],hide,D),shaft(.26,.28,[(0,.019),(1,.019)],hide,D),
    [pair(stick(box((.02,.008,.026),(.118,-.105+.012*i,q),gold,TR),calf_l=1.)) for i,q in enumerate((.16,.27))])
tuft=lambda z0,z1,n,lift:[(lambda a,q:(Vector((.108+(.062+lift)*math.sin(a),.012-(.066+lift)*math.cos(a),q)),Vector((math.sin(a)*.5,-math.cos(a)*.5,-1)).normalized()))(random.uniform(0,math.tau),random.uniform(z0,z1)) for _ in range(n)]
def furleg(z0,z1,n,lift=.006):
    return pair(fuzz(tuft(z0,z1,n,lift),fur,F,.075,.012,rig(calf_l=1.)))
cross=lambda s:tube([(.108+(.074+.012*t)*math.sin(s*t*9.4+s*.4),.010-(.080+.010*t)*math.cos(s*t*9.4+s*.4),.12+.26*t) for t in[i/30 for i in range(31)]],.005,hide,D,5)
piece('BootFur',foot(hide,L,.004),shaft(.10,.38,[(0,.012),(.5,.014),(1,.02)],hide,L),furleg(.17,.42,120),[pair(stick(cross(s),calf_l=1.)) for s in(1,-1)])
piece('BootPlate',foot(steel,M,.004),[pair(z(rigid(loft('sb',[(-.03,.056-.004*i,.056-.007*i,0,0),(.024,.053-.004*i,.053-.007*i,0,0)],steel,count=12,arc=(-1.55,1.55),thick=.004,bevel=.001,place=T((.113+.005*i,.018-.042*i,.040-.004*i))@R(90,'X')@R(180,'Z')),**({'foot_l':1.} if i<3 else {'foot_l':.35,'ball_l':.65})),M)) for i in range(5)],shaft(.06,.15,[(0,.03),(1,.014)],steel,M))
piece('BootSoft',foot(cloth,B,.003,.10),shaft(.09,.22,[(0,.014),(.6,.014),(1,.024)],cloth,B),shaft(.205,.228,[(0,.026),(1,.028)],gold,TR))
feet=cover(P(dn(.11)),.0,flesh,S,low_,rim=0)
piece('FootBare',feet,shaft(.075,.20,[(0,.006),(.25,.010),(.5,.006),(.75,.010),(1,.007)],linen,N))
# ---------------------------------------------------------------- hands
def hands(mt,zone,off):
    o=shell(sample,'g',lambda c,d:abs(c.x)>.66 and c.z>1.2 and c.z<1.5,off,0,mt);return z(o,zone)
piece('HandBare',hands(flesh,S,0.));piece('HandGlove',hands(hide,L,.003))
# ---------------------------------------------------------------- arms
arms=P(out(.15),inn(.70));high=lambda c:c.z>1.22
fold=lambda c:.0035*math.sin(c.x*105+7*noise.noise(c*8))*max(0,1-abs(c.x-.44)/.10)+.003*noise.noise(c*16)
def sleeve(mt,zone,off=.009,x1=.70):return cover(P(out(.14),inn(x1)),off,mt,zone,high,rim=.004,smooth=1,crease=fold,both=True)
def bracer(mt,zone,x0=.53,x1=.69,trim=True):
    o=[pair(limb(x0,x1,[(0,.018),(.4,.014),(1,.012)],mt,zone,bones=dict(lowerarm_l=1.)))]
    if trim:o+=[pair(limb(x0+a,x0+a+.014,[(0,.021-.006*i),(1,.021-.006*i)],gold,TR,bones=dict(lowerarm_l=1.),thick=.003)) for i,a in enumerate((-.004,(x1-x0)-.012))]
    return o
piece('ArmSleeve',sleeve(cloth,D),bracer(hide,L),[pair(limb(x,x+.012,[(0,.018),(1,.018)],hide,D,bones=dict(lowerarm_l=1.),thick=.003)) for x in(.57,.605,.64)])
piece('ArmCoat',sleeve(cloth,A,.012),pair(limb(.60,.705,[(0,.020),(.1,.026),(1,.034)],cloth,B,bones=dict(lowerarm_l=1.))),pair(limb(.596,.610,[(0,.027),(1,.027)],gold,TR,bones=dict(lowerarm_l=1.),thick=.003)))
bell=lambda t:.10*max(0,(t-.35)/.65)**1.4
piece('ArmBell',pair(limb(.17,.73,[(0,.020),(.15,.022),(.35,.018),(.5,.020),(.7,.034),(.88,.052),(1,.062)],cloth,A,sag=bell,count=20)),pair(limb(.17,.73,[(.955,.060),(1.004,.065)],gold,TR,sag=lambda t:bell(t)+.004,count=20)),sleeve(cloth,D,.006))
piece('ArmPuff',pair(limb(.165,.42,[(0,.012),(.12,.042),(.4,.058),(.75,.050),(.95,.020),(1,.012)],silk,A,count=24)),[pair(limb(.165,.42,[(0,.014),(.12,.046),(.4,.063),(.75,.055),(.95,.024),(1,.014)],gold,TR,arc=(a,a+.16),count=2,thick=.003)) for a in(.2,1.45,2.7,3.95,5.2)],sleeve(silk,B,.007),pair(limb(.64,.71,[(0,.012),(.3,.018),(.7,.030),(1,.038)],cloth,N,bones=dict(lowerarm_l=1.))))
bare=cover(P(out(.13),inn(.70)),0.,flesh,S,high,rim=0,both=True)
piece('ArmBare',bare,bracer(hide,L),pair(limb(.30,.33,[(0,.007),(1,.007)],gold,TR,bones=dict(upperarm_l=1.))))
piece('ArmWrap',bare.copy(),pair(limb(.50,.70,[(i/12,.006+.004*(i%2)) for i in range(13)],linen,N,bones=dict(lowerarm_l=1.))));bpy.context.scene.collection.objects.link(K['ArmWrap'][0]);K['ArmWrap'][0].data=bare.data.copy()
piece('ArmMail',cover(P(out(.14),inn(.50)),.012,mail,M,high,rim=.004,both=True),sleeve(cloth,D,.006),bracer(steel,M,.50,.69))
piece('ArmPlate',sleeve(mail,M,.007),bracer(steel,M,.50,.69),pair(z(rigid(loft('e',[(-.055,.05,.05,0,0),(-.02,.064,.066,0,0),(.012,.070,.074,0,0),(.05,.054,.054,0,0)],steel,count=14,thick=.005,bevel=0,place=T((.438,-.010,1.384))@R(90,'Y')@R(90,'Z')),upperarm_l=.5,lowerarm_l=.5),M)),pair(limb(.27,.39,[(0,.018),(.5,.024),(1,.018)],steel,M,bones=dict(upperarm_l=1.))))
# ---------------------------------------------------------------- chests
trunkp=P(dn(1.47),up(.93));neckless=P(dn(1.52),up(.93))
chestfold=lambda c:.004*noise.noise(Vector((c.x*22,c.y*22,c.z*6)))+.0025*math.sin(c.z*110+5*noise.noise(c*9))*max(0,1-abs(c.z-1.10)/.09)
skinT=lambda:cover(P(dn(1.535),up(.93),*wide(.19)),0.,flesh,S,trunk,rim=0)
shirt=lambda mt,zone,off=.008,top=1.47:cover(P(dn(top),up(.93),*wide(.20)),off,mt,zone,trunk,rim=.004,smooth=1,crease=chestfold)
# plate
chest=lambda c:.024+.016*max(0,1-abs(abs(c.x)-.06)/.10)*(1 if c.y<0 else .25)*max(0,1-abs(c.z-1.29)/.14)+.008*max(0,1-abs(c.x)/.02)*(c.y<0)
plate=cover(P(dn(1.445),up(1.085),*wide(.165)),chest,steel,M,trunk,rim=.008,smooth=3)
gorget=lambda:[hoop([(1.40,.028),(1.44,.012)],steel,M,arc=(-2.9,2.9)),z(near(loft('g',[(1.435,.115,.105,0,-.022),(1.47,.088,.086,0,-.030),(1.505,.080,.080,0,-.040),(1.515,.086,.086,0,-.040)],steel,count=24,thick=.005,bevel=.001)),M),z(near(loft('g',[(1.508,.088,.088,0,-.040),(1.519,.089,.089,0,-.040)],gold,count=24,thick=.004,bevel=0)),TR)]
faulds=[hoop([(1.085-.042*i-.026,.026+.004*i),(1.085-.042*i+.018,.019+.004*i)],steel,M) for i in range(4)]
rims=[strapping([(-1.05,1.405),(-.62,1.36),(0,1.335),(.62,1.36),(1.05,1.405)],.014,gold,TR,.050),hoop([(1.082,.031),(1.096,.031)],gold,TR,thick=.004)]
crest=[near(tube([touch(0,1.33-.016*i,.047-.0002*i*i) for i in range(12)],[.003]+[.006]*10+[.002],gold,TR,5))]
piece('TopPlate',shirt(mail,M,.006),plate,gorget(),faulds,rims,crest)
# robe: two crossed lapels over a shirt, wide sash
def lapel(s,mt,zone,off,edge=True):
    n=Vector((-s*.86,0,.0)).normalized();c=Vector((0,0,1.22));d=Vector((s*.42,0,1)).normalized();n=Vector((s*1.,0,-.42)).normalized()
    o=[cover([(c,n)]+P(dn(1.478),up(.93),*wide(.20)),off,mt,zone,lambda q:trunk(q) and q.y<.02+q.z*0+(.0),rim=.004,smooth=1,crease=chestfold)]
    if edge:o.append(cover([(c-n*.004,n),(c+n*.026,-n)]+P(dn(1.478),up(.95),*wide(.20)),off+.006,gold,TR,lambda q:trunk(q) and q.y<.02,rim=.004))
    return o
back=lambda mt,zone,off=.012:cover(P(dn(1.478),up(.93),*wide(.20)),off,mt,zone,lambda q:trunk(q) and q.y>-.02,rim=.004,smooth=1,crease=chestfold)
collar=lambda mt,zone,h=.05,add=0.,gap=.28:z(near(loft('co',[(1.44,.112+add,.105+add,0,-.018),(1.47,.092+add,.090+add,0,-.028),(1.47+h,.090+add*1.4,.092+add*1.4,0,-.034)],mt,count=24,arc=(gap,math.tau-gap),thick=.006,bevel=0)),zone)
sash=[hoop([(1.00,.020),(1.03,.026),(1.09,.026),(1.12,.018)],silk,B,thick=.004),hoop([(1.045,.030),(1.075,.030)],gold,TR,thick=.004)]
piece('TopRobe',shirt(cloth,B,.005,1.49),back(cloth,A),lapel(-1,cloth,A,.013),lapel(1,cloth,A,.020),collar(cloth,A),sash)
# leather jerkin
stud=[button(touch(s*x,q,.014),.006,gold,TR) for q in(1.36,1.30,1.24,1.18,1.12) for x in(.045,.10) for s in(1,-1)]
piece('TopJerkin',shirt(cloth,D,.006,1.49),cover(P(dn(1.46),up(.95),*wide(.168)),.014,hide,L,trunk,rim=.007,smooth=1),near(tube([touch(0,1.44-.0245*i,.018) for i in range(20)],.004,hide,D,5)),
    [near(tube([touch(-.022,q,.019),touch(0,q-.008,.023),touch(.022,q,.019)],.0035,gold,TR,5)) for q in(1.41,1.35,1.29,1.23,1.17,1.11,1.05)],stud,collar(hide,L,.055,.004),
    strapping([(-2.3,1.40),(-.9,1.38),(0,1.27),(.9,1.12),(2.2,1.05)],.034,hide,D,.022),[near(z(box((.024,.020,.052),round_(a,q,.036),hide,L,R(-math.degrees(-a),'Z')@R(-28,'Y')),L)) for a,q in((-.42,1.325),(-.12,1.29),(.18,1.245),(.48,1.20))])
# monk: one shoulder bare
gi=[(Vector((.0,0,1.29)),Vector((-.80,0,-1.)).normalized())]
piece('TopGi',skinT(),cover(gi+P(dn(1.478),up(.985),*wide(.20)),.013,cloth,A,trunk,rim=.006,smooth=1,crease=lambda c:chestfold(c)+.004*math.sin((c.x*.8+c.z)*70)),
    cover([(gi[0][0]+gi[0][1]*-.004,gi[0][1]),(gi[0][0]+gi[0][1]*.034,-gi[0][1])]+P(dn(1.478),up(.95),*wide(.20)),.019,cloth,B,trunk,rim=.005),hoop([(.985,.022),(1.00,.030),(1.06,.030),(1.075,.022)],cloth,B))
# doublet: quilted panels and buttons
quilt=lambda c:.012+.0055*(abs(math.sin((c.x+c.z)*62))**.4+abs(math.sin((c.x-c.z)*62))**.4-1.)
piece('TopDoublet',cover(P(dn(1.478),up(.95),*wide(.18)),quilt,silk,A,trunk,rim=.006,fine=1),strapping([(0,1.46),(0,1.35),(0,1.2),(0,1.0)],.036,silk,B,.021),[button(touch(0,1.44-.045*i,.025),.008) for i in range(10)],
    [strapping([(s*.62,1.45),(s*.40,1.30),(s*.24,1.12),(s*.22,.97)],.012,gold,TR,.022) for s in(1,-1)],[z(near(loft('sw',[(1.415,.0,0,0,0)] and [(-.05,.052,.062,0,0),(.0,.060,.070,0,0),(.03,.052,.062,0,0)],silk,count=16,thick=.006,bevel=0,place=T((s*.178,-.012,1.392))@R(90,'Y'))),B) for s in(1,-1)],hoop([(.955,.024),(.985,.022)],gold,TR))
# long coat, open on a waistcoat
def revers(s):
    pts=[(.155,1.462),(.05,1.30),(.022,1.12)];
    def at(u,v):
        q=1.462-.37*u;x=(.118-.095*u**.7)+v*(.075*math.sin(min(1,u*1.25+.12)*2.6)+.008);c=touch(s*min(.165,x),q,.026+.010*v);return c
    return near(sheet((12,3),at,silk,B,None,.006))
piece('TopCoat',shirt(cloth,D,.006,1.49),strapping([(0,1.44),(0,1.3),(0,1.1),(0,.96)],.10,silk,B,.013),[button(touch(0,1.40-.05*i,.020),.007) for i in range(8)],
    [cover([(Vector((s*.030,0,1.05)),Vector((s*1.,0,-.22)).normalized())]+P(dn(1.475),up(.93),*wide(.20)),.017,cloth,A,lambda q:trunk(q) and q.x*s>0,rim=.007,smooth=1,crease=chestfold) for s in(1,-1)],[revers(s) for s in(1,-1)],collar(cloth,A,.075,.012,1.0),back(cloth,A,.017),
    [near(tube([touch(-.04,q,.022),touch(0,q-.012,.028),touch(.04,q,.022)],.003,gold,TR,5)) for q in(1.16,1.10)])
# mail under a sleeveless surcoat
piece('TopMail',shirt(mail,M,.010,1.49),cover(P(dn(1.475),up(.93),*wide(.118)),.019,cloth,A,trunk,rim=.006,smooth=1,crease=chestfold),[cover(P(dn(1.475),up(.95),((s*.104,0,0),(s,0,0)),((s*.120,0,0),(-s,0,0))),.023,gold,TR,trunk,rim=.003) for s in(1,-1)],
    [near(tube([touch(0,1.40-.02*i,.026) for i in range(10)],.008,gold,TR,6)),near(tube([touch(-.055+.0137*i,1.345,.026) for i in range(9)],.008,gold,TR,6)),near(tube([(touch(0,1.345,.027)+Vector((.036*math.sin(a),0,.036*math.cos(a)))) for a in[math.tau*i/16 for i in range(17)]],.0045,gold,TR,5))],z(near(loft('cf',[(1.425,.150,.125,0,-.012),(1.455,.112,.104,0,-.022),(1.50,.086,.086,0,-.036)],mail,count=24,thick=.006,bevel=0)),M))
# bare chest with crossed straps
xs=[strapping([(-s*2.5,1.42),(-s*1.0,1.40),(0,1.255),(s*1.2,1.10),(s*2.4,1.04)],.040,hide,L,.008) for s in(1,-1)]
boss=lambda q=1.255,r=.036:[turned(button(touch(0,q,.012),r,steel,M,deep=.5),Matrix()),button(touch(0,q,.028),r*.45)]
piece('TopStrap',skinT(),xs,boss(),[button(round_(a,1.40-.0,.013),.007) for a in(-.8,.8)])
piece('TopBare',skinT())
piece('Bind',cover(P(dn(1.375),up(1.175),*wide(.19)),lambda c:.006+.0025*math.sin(c.z*190),rough,B,trunk,rim=.004,fine=1))
furp=lambda n,f:[(lambda c:(c[0],(c[1]*.35+Vector((0,0,-1))).normalized()))(f()) for _ in range(n)]
def vestp(lo=.99,hi=1.46,front=.55):
    a=random.uniform(front,math.pi*2-front);q=random.uniform(lo,hi);c=round_(a,q,.012)
    while abs(c.x)>.185:a=random.uniform(front,math.pi*2-front);q=random.uniform(lo,hi);c=round_(a,q,.012)
    return c,Vector((math.sin(a),-math.cos(a),0))
piece('TopFur',skinT(),[cover([(Vector((s*.075,0,1.2)),Vector((s*1.,0,-.12)).normalized())]+P(dn(1.475),up(.96),*wide(.182)),.012,hide,L,lambda q:trunk(q) and q.x*s>0,rim=.008,smooth=1) for s in(1,-1)],back(hide,L,.012),fuzz(furp(420,vestp),fur,F,.075,.012,near),
    [near(tube([touch(-.085,q,.02),touch(0,q-.02,.022),touch(.085,q,.02)],.005,hide,D,5)) for q in(1.33,1.25,1.17)])
def leafp(n,rows,front=0.):
    o=[]
    for j in range(rows):
        q=1.43-.41*j/(rows-1)
        for i in range(n):
            a=(i+.5*(j%2))/n*math.tau
            if min(a,math.tau-a)<front:continue
            c=round_(a,q,.012)
            if abs(c.x)>.19:continue
            e=Vector((math.sin(a),-math.cos(a),0));o.append((c,(e*.22+Vector((0,0,-1))).normalized(),e))
    return o
piece('TopLeaf',shirt(cloth,D,.006,1.49),cover(P(dn(1.46),up(.95),*wide(.172)),.012,hide,L,trunk,rim=.006,smooth=1),leaves(leafp(15,8),leaf,N,.085,.026,near),strapping([(2.3,1.40),(.9,1.38),(0,1.27),(-.9,1.12),(-2.2,1.05)],.030,hide,L,.030),button(touch(0,1.27,.036),.016))
def rib(s,q,k):
    P_=[]
    for i in range(13):
        a=s*(2.95-2.72*i/12);c=round_(a,q-.045*math.sin(i/12*2.2)+.012,.017);P_.append(c)
    return near(tube(P_,[.009*k*(1-.35*i/12)+.002 for i in range(13)],bone,N,6))
piece('TopBone',shirt(cloth,D,.007,1.49),cover(P(dn(1.46),up(.93),*wide(.17)),.010,rough,A,trunk,rim=.004,smooth=1,crease=chestfold),[rib(s,1.425-.052*i,1.1-.05*i) for i in range(6) for s in(1,-1)],
    [stick(ball(touch(0,1.42-.034*i,.020),(.016,.010,.017),bone,N,8),spine_03=1.) for i in range(8)],[near(ball(round_(math.pi,1.43-.042*i,.018),(.018,.016,.019),bone,N,8)) for i in range(12)])
def cage():
    return []
# open waistcoat on bare skin with marks that glow
mark=lambda pts,r=.0035:near(tube([touch(x,q,.0012) for x,q in pts],r,lamp,G,4,.45))
arcs=lambda x,q,r,a0,a1,n=12:[(x+r*math.sin(a0+(a1-a0)*i/n),q+r*math.cos(a0+(a1-a0)*i/n)) for i in range(n+1)]
piece('TopVest',skinT(),[cover([(Vector((s*.062,0,1.2)),Vector((s*1.,0,-.20)).normalized())]+P(dn(1.475),up(.95),*wide(.180)),.012,silk,A,lambda q:trunk(q) and q.x*s>0,rim=.007,smooth=1,crease=chestfold) for s in(1,-1)],
    [cover([(Vector((s*.062,0,1.2)),Vector((s*1.,0,-.20)).normalized()),(Vector((s*.084,0,1.2)),Vector((-s*1.,0,.20)).normalized())]+P(dn(1.475),up(.95),*wide(.180)),.017,gold,TR,lambda q:trunk(q) and q.x*s>0 and q.y<.05,rim=.004) for s in(1,-1)],
    mark(arcs(0,1.31,.030,0,math.tau)),mark([(0,1.40),(0,1.345)]),mark([(0,1.275),(0,1.06)]),[mark([(s*.012,1.245-.05*i),(s*.040,1.265-.05*i),(s*.050,1.245-.05*i)]) for i in range(4) for s in(1,-1)],mark(arcs(0,1.31,.012,0,math.tau,8)),collar(silk,A,.06,.012,.9),back(silk,A,.012),cover(P(dn(1.475),up(.95),((0,.0,0),(0,1,0)),((.012,0,0),(-1,0,0)),((-.012,0,0),(1,0,0))),.016,gold,TR,trunk,rim=.003),sash_ if (sash_:=[hoop([(.985,.018),(1.01,.024),(1.05,.024),(1.07,.018)],silk,B,thick=.004)]) else [])
# breastplate laid over any clothes when armour is found
piece('Breast',cover(P(dn(1.43),up(1.075),*wide(.150)),lambda c:chest(c)+.008,steel,M,trunk,rim=.008,smooth=3),[strapping([(-.95,1.40),(-.6,1.36),(0,1.33),(.6,1.36),(.95,1.40)],.012,gold,TR,.058),hoop([(1.072,.037),(1.088,.037)],gold,TR,thick=.004)])
# ---------------------------------------------------------------- below the belt
half=lambda **k:[p for s in(1,-1) for p in skirt(s*k.pop('gap',.10) if False else s*.09,s*(math.pi-.02),**k)]
def halves(gap,z0,z1,r0,r1,mt,zone,end=-.05,**k):
    o=[]
    for s in(1,-1):o+=skirt(s*gap,s*(math.pi-end),z0,z1,r0,r1,mt,zone,**dict(k,seed=k.get('seed',0)+s))
    return o
def panel(z0,z1,w0,w1,mt,zone,back=False,y=.20,hem=None,ragged=0,lift=0.,seed=2):
    a=lambda u,t,w:( (u-.5)*(w0+(w1-w0)*t)*2 )
    def at(u,t):
        x=a(u,t,0);r=y+.055*t+lift;q=z0+(z1-z0)*t+(ragged*(abs(noise.noise(Vector((u*4,seed,1))))*1.8-.2)*max(0,t-.75)*4 if ragged else 0);d=math.sqrt(max(0,1-(x/.34)**2));return (x,(1 if back else -1)*(r*d*.90)+.004+.006*math.sin(x*60)*t,q)
    o=[sheet((8,9),at,mt,zone,hang(z0,z1),.006)]
    if hem:
        k=hem/abs(z1-z0);sgn=1 if back else -1
        o.append(sheet((8,1),lambda u,t:Vector(at(u,1-k*(1.4-t)))+Vector((0,sgn*.005,0)),gold,TR,hang(z0,z1),.004))
        for e in(0,1):o.append(sheet((1,9),lambda u,t,e=e:Vector(at(e+(.10*u if e==0 else -.10*(1-u)),t*(1-k*.4)))+Vector((0,sgn*.005,0)),gold,TR,hang(z0,z1),.004))
    return o
piece('LowRobe',halves(.10,1.01,.075,.176,.315,cloth,A,folds=8,depth=.016,m=12,hem=(TR,.030)),skirt(-.55,.55,1.0,.085,.165,.275,cloth,B,folds=6,depth=.010,m=11,hem=(TR,.016)))
piece('LowRag',halves(.12,1.01,.10,.176,.325,rough,A,folds=8,depth=.018,m=12,ragged=.16),halves(.03,1.0,.16,.166,.290,rough,D,folds=7,depth=.012,m=9,ragged=.20,seed=5))
piece('LowKilt',halves(.12,.98,.46,.186,.285,cloth,A,folds=11,depth=.014,hem=(TR,.022)),[p for i in range(11) for p in skirt((i+.5)/11*math.tau-.17,(i+.5)/11*math.tau+.17,.975,.66,.200,.268,hide,L,folds=0,depth=0,n=3,m=4)],[turned(stick(button((0,0,0),.009),pelvis=.5,**{('thigh_l' if math.sin(a)>0 else 'thigh_r'):.5}),T((.272*math.sin(a),-.250*math.cos(a)+.004,.69))@R(math.degrees(a),'Z')) for a in[(i+.5)/11*math.tau for i in range(11)]])
piece('LowTabard',panel(.99,.30,.105,.125,cloth,A,hem=.026,lift=.012),panel(.99,.30,.115,.14,cloth,A,True,hem=.026,lift=.046),halves(.30,.98,.60,.182,.250,mail,M,folds=9,depth=.008,m=6))
piece('LowRagTab',panel(.99,.24,.10,.115,rough,A,ragged=.12),panel(.99,.24,.12,.14,rough,A,True,ragged=.12,seed=7),halves(.40,.98,.50,.180,.255,rough,D,folds=9,depth=.012,ragged=.14,seed=3))
piece('LowTail',halves(.62,1.0,.30,.184,.330,cloth,A,folds=7,depth=.016,hem=(TR,.018)))
piece('LowFur',halves(.10,.98,.56,.188,.262,hide,L,folds=8,depth=.010,m=6,ragged=.10),fuzz([(lambda a,t:(Vector(((.196+.068*t)*math.sin(a),-(.172+.066*t)*math.cos(a)+.004,.985-.40*t)),Vector((math.sin(a)*.3,-math.cos(a)*.3,-1)).normalized()))(random.uniform(0,math.tau),random.random()**.8) for _ in range(430)],fur,F,.085,.014,hang(.98,.56)))
piece('LowLeaf',halves(.10,.98,.56,.180,.240,rough,B,folds=9,depth=.008,m=6,ragged=.08),leaves([(lambda a,t:(Vector(((.190+.075*t)*math.sin(a),-(.166+.072*t)*math.cos(a)+.004,.985-.36*t)),Vector((math.sin(a)*.25,-math.cos(a)*.25,-1)).normalized(),Vector((math.sin(a),-math.cos(a),0))))((i+.5*(j%2))/15*math.tau,j/5) for j in range(6) for i in range(15)],leaf,N,.125,.034,hang(.98,.56)))
piece('LowApron',cover(P(dn(1.40),up(.96),((0,-.03,0),(0,-1,0)),((.115,0,1.2),(-1,0,-.22)),((-.115,0,1.2),(1,0,-.22))),.016,hide,L,trunk,rim=.007,smooth=1),panel(.985,.30,.150,.165,hide,L,y=.186),[near(tube([touch(s*.075,1.395,.018),touch(s*.085,1.44,.014)]+[Vector((s*x,y_,q)) for x,y_,q in((.09,-.02,1.478),(.075,.04,1.46))],.008,hide,D,6)) for s in(1,-1)],
    [z(near(o),L) for o in(box((.11,.02,.09),touch(0,1.12,.032),hide,L),)],[stick(tube([(x,-.205,.94),(x,-.215,.80)],[.006,.006],wood,N,6),pelvis=.6,thigh_r=.4) for x in(-.06,-.035)],[stick(box((.035,.02,.028),(-.048,-.213,.79),steel,M),pelvis=.6,thigh_r=.4)])
# ---------------------------------------------------------------- shoulders
AX=lambda x,y=-.012,q=1.392:T((x,y,q))@R(90,'Y')@R(90,'Z')
def lames(n,r0,dr,mt,zone,step=.036,rim=True,x0=.155,flare=1.):
    o=[]
    for i in range(n):
        x=x0+step*i;r=r0-dr*i;w=dict(clavicle_l=max(0,.75-.2*i),upperarm_l=min(1,.25+.2*i))
        o.append(z(rigid(loft('p',[(-.034,r*.78,r*.74,0,0),(-.008,r*.98,r*.94,0,0),(.026,r*1.08*flare,r*1.03*flare,0,0)],mt,count=20,arc=(math.pi*.34,math.pi*1.66),thick=.006,bevel=.001,place=AX(x,-.012,1.394-.006*i)),**w),zone))
        if rim:o.append(z(rigid(loft('p',[(.020,r*1.09*flare,r*1.05*flare,0,0),(.030,r*1.10*flare,r*1.06*flare,0,0)],gold,count=20,arc=(math.pi*.34,math.pi*1.66),thick=.005,bevel=0,place=AX(x,-.012,1.394-.006*i)),**w),TR))
    return o
piece('ShPlate',[pair(p) for p in lames(4,.112,.007,steel,M)])
def spike(x,q,l,r,mt,zone,lean=.5,y=0.):return stick(tube([(x,-.012+y,q),(x+l*lean*.4,-.012+y,q+l*.5),(x+l*lean*.7,-.012+y,q+l)],[r,r*.62,.0006],mt,zone,8),clavicle_l=.55,upperarm_l=.45)
piece('ShGreat',[pair(p) for p in lames(3,.146,.012,steel,M,.044,x0=.150,flare=1.06)],[pair(stick(tube([Vector((.165,-.012+.10*math.sin(a),1.50+.075*math.cos(a)-.02*abs(math.sin(a)))) for a in[-1.45+2.9*i/12 for i in range(13)]],[.004]+[.010]*11+[.004],gold,TR,6),clavicle_l=.7,upperarm_l=.3))],
    [pair(turned(stick(button((0,0,0),.034,gold,TR,(0,-1,0),.5),clavicle_l=.5,upperarm_l=.5),T((.185,-.150,1.425))@R(14,'Z')))],[pair(turned(stick(tube([(.036*math.sin(a),0,.036*math.cos(a)),(.062*math.sin(a),-.002,.062*math.cos(a))],[.007,.0005],gold,TR,5),clavicle_l=.5,upperarm_l=.5),T((.185,-.156,1.425))@R(14,'Z'))) for a in[math.tau*i/10 for i in range(10)]])
piece('ShLeather',[pair(p) for p in lames(3,.100,.007,hide,L,.034,False)],[pair(turned(stick(button((0,0,0),.006),upperarm_l=.6,clavicle_l=.4),T((.165+.036*i,-.012+.11*math.sin(a),1.394+.105*math.cos(a)-.008*i))@R(-math.degrees(a),'X')@R(-90,'X'))) for i in range(3) for a in(-.9,0,.9)])
def skull(c,s,m=Matrix()):
    o=[ball((0,0,0),(.040,.052,.044),bone,N,12),box((.040,.034,.036),(0,-.034,-.036),bone,N,bevel=.010),ball((.016,-.044,-.004),(.0115,.012,.012),hide,D,8),ball((-.016,-.044,-.004),(.0115,.012,.012),hide,D,8),ball((0,-.054,-.024),(.005,.006,.008),hide,D,6)]
    o+=[box((.006,.008,.012),(-.0135+.009*i,-.050,-.050),bone,N,bevel=.001) for i in range(4)]
    for p in o:p.data.transform(T(c)@m@Matrix.Scale(s,4))
    return o
piece('ShBone',[pair(stick(p,clavicle_l=.55,upperarm_l=.45)) for p in skull((.205,-.045,1.462),1.45,R(24,'Z')@R(-8,'X'))],[pair(spike(.185+.035*i,1.44-.012*i,.12-.02*i,.014,bone,N,.9,.05)) for i in range(3)],[pair(p) for p in lames(2,.098,.008,hide,D,.04,False)])
piece('ShHorn',[pair(p) for p in lames(3,.110,.010,hide,L,.036,True)],[pair(stick(tube([(.17+.14*t*(1.2-.2*t)+.0,-.012+.03*k,1.455+.035*t+.16*t*t) for t in[i/8 for i in range(9)]],[.024*(1-i/8)**.8+.0006 for i in range(9)],bone,N,9),clavicle_l=.55,upperarm_l=.45)) for k in(1,)],[pair(spike(.205,1.45,.075,.013,bone,N,.9,y)) for y in(-.075,.09)])
def shp(n,r,long,flat=False):
    o=[]
    for _ in range(n):
        a=random.uniform(-2.1,2.1);x=random.uniform(.135,.30);k=(x-.135)/.165;rr=.105-.03*k*k+r;d=Vector((.55,.55*math.sin(a),-.35+.35*math.cos(a)-.3)).normalized();e=Vector((.2,math.sin(a),math.cos(a))).normalized()
        o.append((Vector((x,-.012+rr*math.sin(a),1.388+rr*math.cos(a)-.01*k)),d,e))
    return o
shw=rig(clavicle_l=.5,upperarm_l=.5)
piece('ShLeaf',pair(leaves(sorted(shp(46,.004,.1),key=lambda p:-p[0].x),leaf,N,.12,.030,shw)),[pair(p) for p in lames(2,.098,.008,hide,L,.045,False)])
piece('ShFur',pair(fuzz([p[:2] for p in shp(190,.0,.1)],fur,F,.095,.014,shw)),[pair(p) for p in lames(2,.096,.008,hide,L,.045,False)])
def capelet(z1,mt,zone,ragged=0.,open_=.30,r=.0):
    def at(u,t):
        a=open_+(math.tau-2*open_)*u;h=1.475-(1.475-z1)*t;rx=.098+.165*min(1,t*1.5)**.7+.03*t+r;ry=.092+.080*min(1,t*1.3)**.8+.04*t+r;f=.010*math.sin(a*11)*t
        return ((rx+f)*math.sin(a),-(ry+f)*math.cos(a)-.018,h+(ragged*(abs(noise.noise(Vector((u*13,1,4))))*1.8-.3)*max(0,t-.7)*3.3 if ragged else 0)-.015*abs(math.sin(a))*t)
    def w(o):
        o.vertex_groups.clear();g={n:o.vertex_groups.new(name=n) for n in('spine_03','clavicle_l','clavicle_r','upperarm_l','upperarm_r')}
        for v in o.data.vertices:
            k=max(0,min(1,(abs(v.co.x)-.10)/.13));s='l' if v.co.x>0 else 'r';g['spine_03'].add([v.index],1-k,'REPLACE');g['clavicle_'+s].add([v.index],k*.5,'REPLACE');g['upperarm_'+s].add([v.index],k*.5,'REPLACE')
    o=[sheet((34,7),at,mt,zone,w,.005)]
    if not ragged:o.append(sheet((34,1),lambda u,t:Vector(at(u,.90+.10*t))+Vector((at(u,1)[0],at(u,1)[1],0)).normalized()*.005,gold,TR,w,.004))
    return o
piece('ShCape',capelet(1.26,cloth,B),button(touch(0,1.445,.034),.018))
piece('ShRag',capelet(1.22,rough,D,.10,.45))
piece('ShTassel',[pair(z(rigid(loft('ep',[(0,.070,.082,0,0),(.012,.074,.086,0,0),(.020,.050,.060,0,0),(.024,.001,.001,0,0)],gold,count=18,thick=0,bevel=0,place=T((.215,-.012,1.474))@R(16,'Y')),clavicle_l=.5,upperarm_l=.5),TR))],[pair(stick(tube([(.215+.070*math.cos(a),-.012+.082*math.sin(a),1.470-.020*math.cos(a)),(.225+.080*math.cos(a),-.012+.092*math.sin(a),1.41-.02*math.cos(a))],[.005,.004],gold,TR,5),clavicle_l=.4,upperarm_l=.6)) for a in[-1.9+3.8*i/15 for i in range(16)]])
def crystal(c,d,l,r,zone=G):
    q=Vector(d).to_track_quat('Z','Y').to_matrix().to_4x4();o=loft('cr',[(0,r*.7,r*.7,0,0),(l*.35,r,r,0,0),(l*.72,r*.72,r*.72,0,0),(l,.0008,.0008,0,0)],lamp,count=6,thick=0,bevel=0);o.data.transform(T(c)@q)
    for p in o.data.polygons:p.use_smooth=False
    return z(o,zone)
piece('ShCrystal',[pair(p) for p in lames(2,.104,.008,hide,B,.040,True)],[pair(stick(crystal((.175+.02*i,-.012+y,1.468-abs(y)*.35),(.55+.1*i,y*3,1),l,r),clavicle_l=.55,upperarm_l=.45)) for i,(y,l,r) in enumerate(((0,.15,.022),(.055,.11,.017),(-.055,.10,.016),(.02,.08,.013)))])
one=lames(4,.118,.007,steel,M);piece('ShOne',one)
# ---------------------------------------------------------------- waist and neck
buckle=lambda q=.985:stick(turned(z(loft('bk',[(-.004,.036,.030,0,0),(.004,.040,.034,0,0),(.008,.030,.024,0,0)],gold,count=4,thick=.006,bevel=.001),TR),T((0,-.205,q))@R(90,'X')@R(45,'Z')),pelvis=1.)
belt_=lambda mt,zone,q=.985,add=.030:hoop([(q-.026,add),(q-.018,add+.004),(q+.018,add+.004),(q+.026,add)],mt,zone,bones=dict(pelvis=1.),count=36)
pouch=lambda a,w=.055,h=.065:[stick(turned(box((w,.040,h),(0,-.0,0),hide,L,bevel=.010),T((.222*math.sin(a),-.196*math.cos(a)+.004,.945))@R(math.degrees(a),'Z')),pelvis=1.),stick(turned(box((w*1.08,.046,h*.45),(0,0,h*.32),hide,D,bevel=.008),T((.222*math.sin(a),-.196*math.cos(a)+.004,.945))@R(math.degrees(a),'Z')),pelvis=1.)]
piece('WaBelt',belt_(hide,L),buckle(),pouch(.75),pouch(1.30),pouch(-1.1,.07,.075),pouch(2.6))
piece('WaPlain',belt_(hide,L),buckle())
piece('WaRope',[stick(tube([(belt(q)[0]*1.0*0+(belt(1.0)[0]+.036)*math.sin(a),-(belt(1.0)[1]+.036)*math.cos(a)+belt(1.0)[3],q+.006*math.sin(a*2)) for a in[math.tau*i/36 for i in range(37)]],.011,linen,N,7),pelvis=.6,spine_01=.4) for q in(.995,1.017)],[(lambda o:(hang(1.0,.5)(o),z(o,N))[1])(tube([(x+.01*math.sin(t*5),-.205-.03*t,1.0-.36*t*l) for t in[i/8 for i in range(9)]],[.010]*7+[.016,.012],linen,N,7)) for x,l in((.03,1.),(.055,.78))])
piece('WaSash',[(sheet((3,8),lambda u,t,s=s,l=l:((s*.05+s*.035*t+(u-.5)*(.06+.03*t)),-.205-.045*t-.004*math.sin(u*9),1.04-l*t),silk,B,hang(1.0,.5),.005)) for s,l in((1,.46),(-1,.38))],near(ball((0,-.180,1.045),(.030,.020,.026),silk,B,10)))
piece('NeHigh',z(near(loft('hc',[(1.43,.135,.118,0,-.010),(1.48,.112,.108,0,-.018),(1.56,.128,.128,0,-.020),(1.66,.170,.160,0,-.018)],silk,count=26,arc=(1.05,math.tau-1.05),thick=.005,bevel=0)),B),stick(z(loft('hc',[(1.43,.139,.122,0,-.008),(1.48,.116,.112,0,-.016),(1.56,.132,.132,0,-.018),(1.665,.175,.165,0,-.016)],cloth,count=26,arc=(1.05,math.tau-1.05),thick=.004,bevel=0),A),spine_03=.8,neck_01=.2))
rigid(K['NeHigh'][0],spine_03=.8,neck_01=.2)
def bead():
    o=[]
    for i in range(30):
        a=math.tau*i/30;x=.100*math.sin(a)+.018*math.sin(a)*max(0,math.cos(a));f=math.cos(a);q=1.462-.185*max(0,f)**1.3 if f>0 else 1.462-.03*f*f
        c=touch(x,q,.014,f<0) if abs(f)>.25 else Vector((x*1.02,-.02-.10*f,1.478));o.append(near(ball(c,.0135,wood,N,8)))
    return o
piece('NeBeads',bead())
piece('NeRuff',z(stick(z(sheet((96,3),lambda u,t:((.082+.090*t)*math.sin(u*math.tau),-(.082+.085*t)*math.cos(u*math.tau)-.030,1.492+.016*math.sin(u*math.tau*24)*t-.012*t),cloth,N,None,.003),N),spine_03=.7,neck_01=.3),N))
# ---------------------------------------------------------------- head: worn on Head
hd=lambda *w:rig(Head=1.)
def hood(mt,zone,peak=.03,deep=.0,trim=True):
    def at(u,t):
        a=.62+(math.tau-1.24)*u;h=1.44+.44*t if t<.55 else None
        # rows go from the shoulders up over the crown
        s=t*math.pi*.5;lo=max(0,1-t/.35)
        if t<.5:
            k=t/.5;q=1.455+.215*k;rx=.150*(1-k)**1.6+.112;ry=.140*(1-k)**1.6+.128
        else:
            k=(t-.5)/.5*math.pi/2;q=1.67+.185*math.sin(k);rx=.112*max(.02,math.cos(k));ry=.128*max(.02,math.cos(k))
        aa=.62*(1-.0*t);y=-.030-ry*math.cos(a)+(peak*max(0,t-.45)*2*(1 if True else 0) if math.cos(a)<0 else -deep)
        return (rx*math.sin(a),y,q)
    def w(o):
        o.vertex_groups.clear();h,n,s=(o.vertex_groups.new(name=x) for x in('Head','neck_01','spine_03'))
        for v in o.data.vertices:
            k=max(0,min(1,(v.co.z-1.47)/.09));h.add([v.index],k,'REPLACE');s.add([v.index],1-k,'REPLACE')
    o=[sheet((30,16),at,mt,zone,w,.006)]
    if trim:o+=[sheet((1,16),lambda u,t,e=e:Vector(at(e+(.045*u if e==0 else -.045*u),t))*1.0+Vector((0,-.004,.003 if t>.6 else 0)),gold,TR,w,.005) for e in(0,1)]
    return o
piece('HdHood',hood(cloth,A));piece('HdCowl',hood(rough,D,.05,.018,False))
piece('HdBand',stick(z(loft('hb',[(1.665,.0845,.106,0,-.040),(1.70,.0855,.107,0,-.038)],cloth,count=28,thick=.005,bevel=0),B),Head=1.),[stick(sheet((2,6),lambda u,t,s=s:(s*.02+(u-.5)*.028+s*.03*t,.072+.05*t-.02*t*t,1.68-.20*t*(1 if s>0 else .8)),cloth,B,None,.004),Head=1.) for s in(1,-1)])
def beret():
    o=[stick(z(loft('be',[(1.700,.100,.122,0,-.038),(1.722,.103,.125,0,-.038)],gold,count=28,thick=.005,bevel=0),TR),Head=1.)]
    b=loft('be',[(1.715,.101,.123,0,-.038),(1.735,.150,.165,-.022,-.030),(1.765,.158,.172,-.035,-.026),(1.79,.120,.135,-.040,-.024),(1.80,.050,.06,-.040,-.022),(1.802,.002,.002,-.04,-.022)],silk,count=28,thick=0,bevel=0);o.append(stick(z(b,A),Head=1.))
    quill=[Vector((.095+.06*t+.05*t*t,-.02+.20*t,1.735+.17*t-.13*t*t)) for t in[i/12 for i in range(13)]]
    o.append(stick(tube(quill,.0025,cloth,N,4),Head=1.));o.append(leaves([(quill[i],((quill[min(12,i+1)]-quill[max(0,i-1)]).normalized()*.75+Vector((s*.3,0,-s*.75))).normalized(),Vector((.8,-.2,.5))) for i in range(1,13) for s in(1,-1)],cloth,N,.062,.009,rig(Head=1.)));o.append(stick(button((.103,-.06,1.722),.013,d=(1,-.3,0)),Head=1.));return o
piece('HdBeret',beret())
def headshell(planes,off,mt,zone,rim=.004,smooth=0):return stick(cover(planes,off,mt,zone,lambda c:abs(c.x)<.13 and c.z>1.5,rim=rim,smooth=smooth),Head=1.)
piece('HdMask',headshell(P(up(1.592),dn(1.685),((0,-.075,0),(0,-1,0)),((-.004,0,0),(1,0,0))),.012,bone,N,smooth=2),headshell(P(up(1.592),dn(1.685),((0,-.075,0),(0,-1,0)),((.004,0,0),(-1,0,0))),.0125,silk,B,smooth=2),[stick(ball((s*.036,-.150,1.640),(.017,.012,.009),hide,D,10),Head=1.) for s in(1,-1)],[stick(tube([(s*(.05+.05*t),-.13-.02*t,1.675+.10*t+.03*t*t) for t in[i/7 for i in range(8)]],[.010,.012,.012,.011,.009,.007,.005,.001],gold,TR,6),Head=1.) for s in(1,-1)])
def goggle(s):return [stick(z(loft('go',[(-.012,.028,.028,0,0),(.012,.031,.031,0,0),(.016,.024,.024,0,0)],gold,count=16,thick=.005,bevel=0,place=T((s*.036,-.146,1.705))@R(s*-14,'Z')@R(90,'X')@R(-14,'X')),TR),Head=1.),stick(z(loft('go',[(.010,.024,.024,0,0),(.016,.014,.014,0,0),(.018,.001,.001,0,0)],lamp,count=14,thick=0,bevel=0,place=T((s*.036,-.146,1.705))@R(s*-14,'Z')@R(90,'X')@R(-14,'X')),G),Head=1.)]
piece('HdGoggles',goggle(1),goggle(-1),stick(z(loft('gs',[(1.688,.087,.109,0,-.038),(1.715,.087,.109,0,-.036)],hide,count=28,thick=.005,bevel=0),L),Head=1.))
crown=lambda q=1.70:stick(z(loft('cr',[(q-.006,.0875,.109,0,-.038),(q+.008,.0885,.110,0,-.038)],gold,count=30,thick=.005,bevel=0),TR),Head=1.)
piece('HdCirclet',crown(),stick(crystal((0,-.153,1.690),(0,-.15,1),.055,.012),Head=1.),[stick(crystal((s*.037,-.139,1.700),(s*.15,-.15,1),.036,.008),Head=1.) for s in(1,-1)])
piece('HdMoon',crown(),stick(tube([(.060*math.sin(a),-.154,1.770-.060*math.cos(a)) for a in[-2.2+4.4*i/16 for i in range(17)]],[.0008]+[.004+.009*math.sin(i/16*math.pi) for i in range(1,16)]+[.0008],lamp,G,7),Head=1.),[stick(tube([(s*.090,-.05,1.70),(s*.098,-.055,1.64),(s*.095,-.06,1.585)],[.002,.002,.002],gold,TR,4),Head=1.) for s in(1,-1)],[stick(crystal((s*.095,-.06,1.585),(0,0,-1),.03,.008),Head=1.) for s in(1,-1)])
horn=lambda s:tube([(s*(.075+.085*math.sin(t*2.4)),-.075+.13*t*t+.02*t,1.725+.03*t+.17*t*t-.02*math.sin(t*3)) for t in[i/14 for i in range(15)]],[.021*(1-(i/14))**.75+.0008+.0012*(i%2) for i in range(15)],bone,N,9)
piece('HdHorns',[stick(horn(s),Head=1.) for s in(1,-1)],crown(1.695))
def cap():
    o=[stick(z(loft('ca',[(1.695,.092,.114,0,-.038),(1.735,.092,.114,0,-.037),(1.775,.080,.100,0,-.035),(1.805,.055,.070,0,-.033),(1.820,.018,.024,0,-.032),(1.822,.001,.001,0,-.032)],steel,count=30,thick=0,bevel=0),M),Head=1.)]
    o+=[stick(tube([(0.098*math.sin(a)*math.cos(b)*k,-.036-.120*math.cos(a)*math.cos(b)*k,1.70+.125*math.sin(b)) for b in[i/8*1.5 for i in range(9)]],.007,gold,TR,5,.6),Head=1.) for a,k in((0,1.),(math.pi,1.),(math.pi/2,.97),(-math.pi/2,.97))]
    o.append(stick(fuzz([(Vector((.090*math.sin(a),-.038-.112*math.cos(a),1.70+random.uniform(-.008,.018))),Vector((math.sin(a)*.8,-math.cos(a)*.8,-.75)).normalized()) for a in[random.uniform(0,math.tau) for _ in range(230)]],fur,F,.045,.009,rig(Head=1.)),Head=1.))
    for s in(1,-1):
        o.append(stick(tube([(s*(.085+.17*math.sin(t*1.5)),-.045-.05*t*t,1.735+.02*t+.17*t**2.2) for t in[i/14 for i in range(15)]],[.030*(1-i/14)**.7+.0008+.0014*(i%2) for i in range(15)],bone,N,10),Head=1.));o.append(stick(turned(z(loft('cb',[(0,.036,.036,0,0),(.012,.034,.034,0,0)],gold,count=12,thick=.004,bevel=0),TR),T((s*.088,-.045,1.735))@R(s*80,'Y')),Head=1.))
    return o
piece('HdHorned',cap())
piece('HdBone',crown(1.695),[stick(tube([(.088*math.sin(a),-.038-.110*math.cos(a),1.695),(.099*math.sin(a),-.038-.123*math.cos(a),1.735+l*.3),(.096*math.sin(a),-.038-.120*math.cos(a),1.72+l)],[.010,.008,.0008],bone,N,6),Head=1.) for a,l in[(math.tau*i/13,.13 if i%2 else .08) for i in range(13)]])
def tricorn():
    def at(u,t):
        a=u*math.tau;r=.100+.125*t;lift=.075*t**1.5*(.5-.5*math.cos(3*a+0.));k=1-.18*(.5-.5*math.cos(3*a))*t;return (r*k*math.sin(a),-(r+.022)*k*math.cos(a)-.036,1.705+lift-.012*t)
    o=[stick(sheet((42,5),at,hide,L,None,.006),Head=1.),stick(sheet((42,1),lambda u,t:Vector(at(u,.93+.09*t))+Vector((0,0,.003)),gold,TR,None,.007),Head=1.)]
    o.append(stick(z(loft('tc',[(1.70,.100,.122,0,-.038),(1.76,.094,.114,0,-.036),(1.80,.078,.096,0,-.034),(1.815,.040,.05,0,-.032),(1.817,.001,.001,0,-.032)],hide,count=28,thick=0,bevel=0),L),Head=1.));o.append(stick(z(loft('tc',[(1.708,.103,.125,0,-.038),(1.728,.102,.124,0,-.038)],silk,count=28,thick=.004,bevel=0),B),Head=1.));return o
piece('HdTricorn',tricorn())
def veil():
    def at(u,t):
        a=1.0+(math.tau-2.0)*u;q=1.775-.45*t;r=.075+.045*min(1,t*4)+.05*t*t;return ((r)*math.sin(a),-(r+.022)*math.cos(a)-.034,q+.0)
    return [stick(sheet((26,9),at,silk,B,None,.003),Head=1.),stick(z(loft('v',[(1.77,.078,.098,0,-.034),(1.795,.05,.066,0,-.032),(1.802,.001,.001,0,-.032)],silk,count=26,thick=0,bevel=0),B),Head=1.),crown(1.715),stick(crystal((0,-.170,1.722),(0,-.1,-1),.045,.011),Head=1.),stick(headshell(P(up(1.50),dn(1.600),((0,-.07,0),(0,-1,0))),.012,silk,B,smooth=2),Head=1.)]
piece('HdVeil',veil())
def wolf():
    q=lambda x:[x] ;o=[ball((0,-.045,1.765),(.112,.135,.085),fur,F,16),ball((0,-.165,1.765),(.058,.090,.040),fur,F,12),ball((0,-.250,1.772),(.020,.016,.015),hide,D,8)]
    for s in(1,-1):
        o.append(tube([(s*.070,-.030,1.82),(s*.085,-.020,1.88),(s*.092,-.012,1.935)],[.036,.026,.001],fur,F,7,.45));o.append(ball((s*.050,-.150,1.800),(.012,.010,.008),lamp,G,8))
        o+=[tube([(s*x,y,1.745),(s*x*1.02,y-.002,1.745-l)],[.0065,.0006],bone,N,6) for x,y,l in((.034,-.225,.040),(.046,-.195,.024),(.052,-.17,.02))]
    pts=[]
    for _ in range(420):
        a,b=random.uniform(0,math.tau),random.uniform(-.1,1.45);c=Vector((.112*math.sin(a)*math.cos(b),-.045-.135*math.cos(a)*math.cos(b),1.765+.085*math.sin(b)))
        if c.y<-.14 and random.random()<.6:continue
        n=(c-Vector((0,-.045,1.765))).normalized();pts.append((c,(n*.45+Vector((0,1.,-.35))).normalized()))
    for _ in range(330):
        a=random.uniform(1.05,math.tau-1.05);t=random.random();r=.100+.06*t;pts.append((Vector((r*math.sin(a),-(r+.015)*math.cos(a)-.028,1.74-.30*t)),Vector((math.sin(a)*.35,-math.cos(a)*.35,-1)).normalized()))
    o.append(fuzz(pts,fur,F,.062,.011,rig(Head=1.)));o.append(sheet((20,6),lambda u,t:((.096+.055*t)*math.sin(1.1+(math.tau-2.2)*u),-(.110+.055*t)*math.cos(1.1+(math.tau-2.2)*u)-.028,1.755-.30*t),fur,F,None,.004));return [stick(p,Head=1.) for p in o]
piece('HdWolf',wolf())
# ---------------------------------------------------------------- carried on the back
sp=dict(spine_03=1.)
def lute():
    m=T((.02,.215,1.19))@R(-38,'Y')
    body=loft('lu',[(-.155,.002,.002,0,0),(-.148,.050,.03,0,.0),(-.10,.108,.062,0,0),(-.04,.128,.075,0,0),(.03,.105,.062,0,0),(.09,.058,.038,0,0),(.13,.028,.022,0,0)],wood,count=20,arc=(math.pi*.5,math.pi*1.5),thick=0,bevel=0)
    top=loft('lt',[(-.155,.002,.001,0,0),(-.148,.050,.004,0,0),(-.10,.108,.006,0,0),(-.04,.128,.007,0,0),(.03,.105,.006,0,0),(.09,.058,.005,0,0),(.13,.028,.004,0,0)],wood,count=16,arc=(-math.pi*.5,math.pi*.5),thick=0,bevel=0)
    o=[z(body,N),z(top,N),box((.034,.018,.30),(0,0,.27),wood,N),box((.046,.014,.11),(0,.022,.455),wood,N,R(-24,'X')),z(loft('ro',[(-.004,.036,.036,0,0),(.004,.036,.036,0,0),(.005,.024,.024,0,0)],gold,count=18,thick=0,bevel=0,place=T((0,-.006,-.01))@R(90,'X')),TR),box((.075,.012,.012),(0,-.010,-.095),hide,D)]
    o+=[tube([(x,-.012,-.095),(x*.7,-.014,.40)],.0012,gold,TR,3) for x in(-.015,-.005,.005,.015)]+[tube([(-.036,.03,.43+.022*i),(.036,.03,.43+.022*i)],.004,hide,D,5) for i in range(4)]
    return [turned(p,m@R(180,'Z')) for p in o]
piece('BkLute',[stick(p,**sp) for p in lute()],strapping([(-2.4,1.40),(-1.0,1.39),(0,1.27),(1.0,1.12),(2.3,1.06)],.026,hide,L,.030))
def tubes():
    o=[]
    for i,(x,a,l) in enumerate(((-.075,-24,.50),(.005,-7,.58),(.085,13,.48))):
        m=T((x,.205+.018*(i==1),1.20))@R(a,'Y');c=[z(loft('tb',[(-l/2,.034,.034,0,0),(l/2,.034,.034,0,0)],hide if i!=1 else paper,count=14,thick=.004,bevel=0),L if i!=1 else N),z(loft('tb',[(l/2-.02,.038,.038,0,0),(l/2+.02,.038,.038,0,0),(l/2+.022,.001,.001,0,0)],gold,count=14,thick=0,bevel=0),TR),z(loft('tb',[(-l/2-.022,.001,.001,0,0),(-l/2-.02,.038,.038,0,0),(-l/2+.02,.038,.038,0,0)],gold,count=14,thick=0,bevel=0),TR)]
        o+=[turned(p,m) for p in c]
    return o
piece('BkMaps',[stick(p,**sp) for p in tubes()])
def puppet():
    o=[];C=Vector((0,.245,1.16));pt=lambda x,q,y=0:C+Vector((x,y,q))
    o+=[box((.34,.022,.026),(0,.235,1.60),wood,N,R(8,'Y')),box((.022,.20,.022),(0,.235,1.61),wood,N)]
    o+=[ball(pt(0,.13),(.040,.040,.046),paper,N,12),ball(pt(0,.02),(.042,.032,.060),silk,A,10),ball(pt(0,.075),(.030,.028,.016),cloth,N,8)]
    for s in(1,-1):
        a=[pt(s*.045,.055),pt(s*.105,.075+.03*(s>0)),pt(s*.120,.140+.05*(s>0))];o+=[tube(a[:2],.011,wood,N,6),tube(a[1:],.010,wood,N,6),ball(a[2],.014,wood,N,7)]
        b=[pt(s*.022,-.04),pt(s*.050,-.115),pt(s*.032,-.20)];o+=[tube(b[:2],.013,silk,B,6),tube(b[1:],.011,wood,N,6),ball(b[2]+Vector((0,.012,-.008)),(.014,.024,.012),hide,D,7)]
        o+=[tube([a[2],Vector((s*.150,.235,1.60))],.0012,lamp,G,3),tube([b[1],Vector((s*.08,.235,1.60))],.0012,lamp,G,3),ball(pt(s*.015,.137,.036),(.006,.005,.006),lamp,G,6)]
    o.append(tube([pt(0,.175),Vector((0,.235,1.60))],.0012,lamp,G,3));return o
piece('BkPuppet',[stick(p,**sp) for p in puppet()])
def moon():
    o=[tube([(.27*math.sin(a),.20,1.55-.27*math.cos(a)) for a in[-2.35+4.7*i/34 for i in range(35)]],[.001]+[.006+.030*math.sin(i/34*math.pi)**1.3 for i in range(1,34)]+[.001],gold,TR,8,.45),tube([(.232*math.sin(a),.198,1.565-.232*math.cos(a)) for a in[-1.9+3.8*i/28 for i in range(29)]],.0045,lamp,G,5)]
    for x,q,r in((.0,1.60,.045),(-.13,1.72,.026),(.13,1.75,.022),(.02,1.84,.018)):
        s=bmesh.new();vs=[s.verts.new((x+(r if i%2==0 else r*.36)*math.sin(i*math.pi/4),.20+(.0),q+(r if i%2==0 else r*.36)*math.cos(i*math.pi/4))) for i in range(8)];a,b=s.verts.new((x,.20-r*.25,q)),s.verts.new((x,.20+r*.25,q))
        for i in range(8):s.faces.new((vs[i],vs[(i+1)%8],a));s.faces.new((vs[(i+1)%8],vs[i],b))
        me=bpy.data.meshes.new('st');s.to_mesh(me);s.free();me.materials.append(lamp);o.append(z(link(me,'st'),G))
    return o
piece('BkMoon',[stick(p,**sp) for p in moon()])
def storm():
    o=[tube([(.30*math.sin(a),.20+.03*math.sin(3*a),1.42+.30*math.cos(a)) for a in[a0+1.35*i/14 for i in range(15)]],[.001]+[.012]*13+[.001],steel,M,6) for a0 in(.2,2.3,4.4)]
    o+=[crystal((.30*math.sin(a),.20,1.42+.30*math.cos(a)),(math.sin(a),0,math.cos(a)),.12,.022) for a in(1.95,4.05,6.15)]
    z0=[(-.02,1.63),(.035,1.50),(-.012,1.485),(.025,1.34),(-.03,1.31),(.012,1.18)];o.append(tube([(x,.215,q) for x,q in z0],[.002,.013,.012,.012,.010,.001],lamp,G,5));return o
piece('BkStorm',[stick(p,**sp) for p in storm()])
def forge():
    o=[box((.20,.10,.16),(0,.215,1.24),steel,D,bevel=.014)]+[box((.030,.012,.11),(-.055+.055*i,.268,1.24),lamp,G,bevel=.004) for i in range(3)]
    o+=[turned(z(loft('ch',[(-.10,.030,.030,0,0),(.10,.026,.026,0,0),(.105,.036,.036,0,0),(.13,.036,.036,0,0)],steel,count=12,thick=.006,bevel=0),M),T((s*.075,.215,1.41))@R(s*9,'Y')) for s in(1,-1)]
    o+=[box((.22,.108,.018),(0,.215,q),gold,TR,bevel=.004) for q in(1.165,1.315)]+[tube([(-.16,.23,1.0),(.02,.25,1.18),(.19,.24,1.42)],.011,wood,N,7),tube([(-.10,.215,.93),(.04,.24,.99)],.0,wood,N,3)];return o[:-1]
piece('BkForge',[stick(p,**sp) for p in forge()],[strapping([(s*.62,1.46),(s*.50,1.32),(s*1.1,1.12),(s*2.0,1.08)],.030,hide,D,.020) for s in(1,-1)])
vial=lambda a,q=.93:[stick(turned(p,T((.225*math.sin(a),-.198*math.cos(a)+.004,q))@R(math.degrees(a),'Z')),pelvis=1.) for p in(z(loft('vi',[(-.045,.002,.002,0,0),(-.042,.014,.014,0,0),(.012,.014,.014,0,0),(.024,.007,.007,0,0)],lamp,count=10,thick=0,bevel=0),G),z(loft('vi',[(.022,.009,.009,0,0),(.040,.009,.009,0,0),(.042,.001,.001,0,0)],gold,count=10,thick=0,bevel=0),TR))]
piece('WaVials',belt_(hide,L),buckle(),[vial(a) for a in(.45,.62,.79,.96,-.55,-.72,-.89,2.4,2.6,-2.5)],strapping([(-2.3,1.40),(-.9,1.38),(0,1.27),(.9,1.12),(2.2,1.05)],.030,hide,L,.034))
def ribcage():
    o=[]
    for s in(1,-1):
        for i in range(4):
            o.append(tube([(s*(.05+(.24-.03*i)*math.sin(t*2.1)),.19+.13*math.sin(t*1.7),1.42-.085*i+(.20-.03*i)*t) for t in[j/10 for j in range(11)]],[.017*(1-j/10)**.6+.001 for j in range(11)],bone,N,8))
    return o+[ball((0,.20,1.47-.045*i),(.026,.022,.022),bone,N,8) for i in range(10)]
piece('BkSpine',[stick(p,**sp) for p in ribcage()])
# ---------------------------------------------------------------- in the hand: along +Z here, the grip at the origin
grip=lambda a=-.13,b=.09:[tube([(0,0,a),(0,0,b)],.014,hide,L,8),ball((0,0,a-.012),.021,gold,TR,8)]
def blade(l,w,d,mt=steel,zone=M,at=.11,bend=0.,tipw=.4):
    bm=bmesh.new();rows=[]
    for i in range(15):
        t=i/14;k=w*(1-(1-tipw)*t)*(1 if t<.86 else max(.02,(1-t)/.14));c=Vector((0,bend*math.sin(t*1.9)*l,at+l*t));rows.append([bm.verts.new(c+Vector(p)) for p in((0,-k,0),(d*.5,-k*.3,0),(d*.5,k*.3,0),(0,k,0),(-d*.5,k*.3,0),(-d*.5,-k*.3,0))])
    for a,b in zip(rows,rows[1:]):
        for i in range(6):bm.faces.new((a[i],a[(i+1)%6],b[(i+1)%6],b[i]))
    bm.faces.new(rows[0]);bm.faces.new(rows[-1]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('bl');bm.to_mesh(me);bm.free();me.materials.append(mt);return z(link(me,'bl'),zone)
swirl=[tube([(.052*math.cos(a+k),.052*math.sin(a+k),.10-.13*i/14) for i,a in enumerate([2.4*i/14 for i in range(15)])],.0045,gold,TR,5) for k in(0,2.1,4.2)]
piece('WpRapier',grip(),swirl,z(loft('gu',[(.092,.055,.055,0,0),(.104,.050,.050,0,0),(.110,.02,.02,0,0)],gold,count=16,thick=.003,bevel=0),TR),tube([(0,-.09,.10),(0,.09,.10)],.006,gold,TR,6),blade(.90,.011,.012))
def claws():
    o=[box((.030,.105,.030),(0,0,.045),hide,L),box((.014,.11,.022),(0,0,.075),steel,M)]
    for y in(-.040,-.013,.013,.040):o.append(tube([(0,y,.07),(.012,y*1.06,.16),(.010,y*1.12,.25),(-.022,y*1.12,.34)],[.011,.010,.007,.0006],steel,M,6,.45))
    return o+[tube([(0,-.05,.0),(0,.05,.0)],.011,hide,D,7)]
piece('WpClaw',claws())
piece('WpSickle',grip(-.15,.16),z(loft('gu',[(.15,.022,.022,0,0),(.185,.026,.026,0,0),(.19,.01,.01,0,0)],gold,count=10,thick=0,bevel=0),TR),tube([(0,.02+.27*math.sin(t*2.75),.18+.30*t+.24*math.sin(t*2.6)*(.55)) for t in[i/18 for i in range(19)]],[.020]+[.032*(1-(i/18)**2)+.0008 for i in range(1,19)],steel,M,6,.22),tube([(0,.03+.252*math.sin(t*2.6),.165+.28*t+.115*math.sin(t*2.6)) for t in[.1+.8*i/14 for i in range(15)]],[.001]+[.0045]*13+[.001],lamp,G,5),crystal((0,-.004,-.16),(0,0,-1),.05,.014))
def compass():
    q=1.02;o=[tube([(0,0,-.80),(0,0,.88)],.015,wood,N,8),tube([(0,0,-.10),(0,0,.12)],.018,hide,L,8),z(loft('gu',[(.84,.018,.018,0,0),(.88,.030,.030,0,0),(.90,.014,.014,0,0)],gold,count=12,thick=0,bevel=0),TR)]
    o+=[tube([(0,r*math.sin(a),q+r*math.cos(a)) for a in[math.tau*i/30 for i in range(31)]],w,gold,TR,6) for r,w in((.135,.0085),(.100,.004))]+[tube([(.105*math.sin(a),.105*.4*math.cos(a),q+.105*.9*math.cos(a)) for a in[math.tau*i/24 for i in range(25)]],.004,gold,TR,5)]
    o+=[tube([(0,.135*math.sin(a),q+.135*math.cos(a)),(0,.175*math.sin(a),q+.175*math.cos(a))],[.012,.0008],gold,TR,5) for a in[math.tau*i/8 for i in range(8)]]+[crystal((0,0,q),(0,.5,1),.105,.014),crystal((0,0,q),(0,-.5,-1),.105,.014)];return o+[tube([(0,0,-.80),(0,0,-.90)],[.018,.001],steel,M,8)]
piece('WpCompass',compass())
def cross_():
    return [box((.022,.30,.022),(0,0,.14),wood,N,R(0,'X')),tube([(0,0,-.10),(0,0,.24)],.014,wood,N,8),box((.022,.16,.018),(0,0,.21),wood,N),*[tube([(0,y,.14),(0,y*1.05+.02,-.28-.1*abs(y))],.0014,lamp,G,3) for y in(-.14,-.07,.07,.14)],ball((0,0,.255),.018,gold,TR,8)]
piece('WpCross',cross_())
def needle():
    return [*grip(-.14,.10),z(loft('ne',[(.09,.030,.030,0,0),(.11,.034,.034,0,0),(.12,.012,.012,0,0)],gold,count=12,thick=0,bevel=0),TR),tube([(0,0,.11),(0,0,.80),(0,0,1.06)],[.014,.010,.0006],steel,M,8),*[tube([(.030*math.cos(9*t+k),.030*math.sin(9*t+k),.14+.55*t) for t in[i/30 for i in range(31)]],[.001]+[.0035]*29+[.001],lamp,G,4) for k in(0,math.pi)]]
piece('WpNeedle',needle())
def spear():
    return [tube([(0,0,-.85),(0,0,.92)],.015,wood,N,8),tube([(0,0,-.10),(0,0,.14)],.019,hide,L,8),blade(.34,.045,.022,at=.90,tipw=.5),*[leaves([(Vector((0,s*.014,.86-.03*i)),Vector((0,s*.5,-1)).normalized(),Vector((1,0,0))) for i in range(4)],cloth,F,.13,.016,rig(hand_r=1.)) for s in(1,-1)]]
piece('WpSpear',spear())
piece('WpMaul',grip(-.30,.16),tube([(0,0,.10),(0,0,.80)],.017,wood,N,8),box((.13,.30,.14),(0,0,.86),steel,M,bevel=.018),box((.140,.05,.150),(0,.10,.86),gold,TR,bevel=.006),box((.140,.05,.150),(0,-.10,.86),gold,TR,bevel=.006),box((.134,.09,.05),(0,0,.86),lamp,G,bevel=.006),z(loft('mc',[(.93,.03,.03,0,0),(.97,.022,.022,0,0),(.975,.001,.001,0,0)],gold,count=8,thick=0,bevel=0),TR))

# ---------------------------------------------------------------- the hunter
def bow(m,z0=0.):
    o=[];pts=[]
    for i in range(25):
        t=i/12-1;pts.append(m@Vector((.17*(1-t*t)-.05*max(0,abs(t)-.80)*-9*.35,0,.62*t+z0)))
    o.append(tube(pts,[.0045+.0125*(1-abs(i/12-1))**.6 for i in range(25)],wood,N,8,.7));o.append(tube([pts[0],pts[-1]],.0018,paper,N,4))
    o.append(tube(pts[10:15],.0185,hide,L,8))
    for k in(5,8,16,19):o.append(tube([pts[k],pts[k].lerp(pts[k+1],.7)],.0145,gold,TR,8))
    return o
def quiver():
    m=T((-.055,.200,1.20))@R(-26,'Y');o=[turned(p,m) for p in(z(loft('qu',[(-.27,.040,.034,0,0),(-.24,.052,.044,0,0),(.0,.058,.048,0,0),(.20,.068,.056,0,0)],hide,count=16,thick=.005,bevel=0),L),z(loft('qu',[(.17,.071,.059,0,0),(.205,.073,.061,0,0)],gold,count=16,thick=.004,bevel=0),TR),z(loft('qu',[(-.12,.060,.050,0,0),(-.08,.061,.051,0,0)],gold,count=16,thick=.004,bevel=0),TR))]
    for i in range(9):
        x,y=.036*math.sin(i*2.4)*(.4+.6*(i%3)/2),.028*math.cos(i*2.4)*(.4+.6*(i%3)/2);h=.33+.05*math.sin(i*1.7);o.append(turned(tube([(x,y,.0),(x*1.4,y*1.4,h)],.0042,wood,N,5),m))
        for a in(0,2.1,4.2):
            f=sheet((1,3),lambda u,t,a=a,x=x,y=y,h=h:(x*1.35+math.cos(a+i)*(.003+.019*u*math.sin(.35+t*2.5)),y*1.35+math.sin(a+i)*(.003+.019*u*math.sin(.35+t*2.5)),h-.10+.095*t),cloth,B if i%3 else N,None,.0012,False);o.append(turned(f,m))
    return o
piece('BkBow',[stick(p,**sp) for p in quiver()+bow(T((.055,.262,1.20))@R(24,'Y')@R(180,'Z'))],strapping([(2.4,1.41),(1.0,1.39),(0,1.27),(-1.0,1.12),(-2.3,1.06)],.032,hide,L,.034))
piece('LowTunic',halves(.10,.99,.60,.182,.262,cloth,A,folds=9,depth=.012,m=8,hem=(TR,.018)))
piece('WpHunter',grip(-.12,.08),z(loft('gu',[(.075,.020,.045,0,0),(.095,.018,.050,0,0)],gold,count=12,thick=0,bevel=0),TR),blade(.56,.030,.012,bend=.10,tipw=.75))
# What goes round the head without a hat lies closer to the brow.
for n_ in('HdBand','HdCirclet','HdMoon','HdHorns','HdBone','HdGoggles'):
    for p in K[n_]:p.data.transform(T((0,-.042,0))@Sc(.90,.91,1)@T((0,.042,0)))
# The band and the crowns then follow the outline of the skull, a finger away.
def hug(name,gap=.005):
    head=np.concatenate([np.load('/tmp/skull.npz')[k] for k in 'ab']);head=head[(head[:,2]>1.668)&(head[:,2]<1.70)]
    turn=lambda v:np.arctan2(v[:,0],-(v[:,1]+.045));far=lambda v:np.hypot(v[:,0],v[:,1]+.045)
    steps=np.linspace(-math.pi,math.pi,49)
    def outline(v,pick):
        a,r=turn(v),far(v);o=np.array([pick(r[abs((a-s+math.pi)%math.tau-math.pi)<.11]) for s in steps[:-1]])
        o=(np.roll(o,1)+2*o+np.roll(o,-1))/4;return np.append(o,o[0])
    own=np.concatenate([[p.co[:] for p in o.data.vertices] for o in K[name]])
    ring=own[(own[:,2]>1.655)&(own[:,2]<1.705)&(far(own)<.125)]
    shift=outline(head,np.max)+gap-outline(ring,np.min)
    for o in K[name]:
        for p in o.data.vertices:
            v=np.array([p.co[:]]);d=np.interp(turn(v)[0],steps,shift);r=far(v)[0]
            p.co.x*=(r+d)/r;p.co.y=(p.co.y+.045)*(r+d)/r-.045
for n_ in('HdBand','HdCirclet','HdMoon'):hug(n_)
