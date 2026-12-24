# The people of the grave road. python lost.py husk|grave|herald
import sys
from forge import *
import mathutils
HIP=.943;who=sys.argv[1];FAST=len(sys.argv)>2;reset();random.seed(9);G=[];P=[]
GLOWC[who]=(.75,.88,1)
def limbs(d):return any(b.startswith(('hand','index','middle','ring','pinky','thumb')) for b in d)
wax=mat('wax',(.30,.27,.235),(.46,.43,.38),.5,0,grain=70,bump=.25,wear=.25,spots=(.20,.15,.12),dirt=(.07,.05,.04))
sack=mat('sack',(.060,.050,.040),(.17,.145,.115),1.,0,grain=140,weave=70,bump=.9,wear=.35,spots=(.03,.024,.02))
soot=mat('soot',(.022,.020,.021),(.075,.068,.066),.95,0,grain=140,weave=80,bump=.7,wear=.35)
bandage=mat('bandage',(.17,.145,.11),(.30,.27,.21),.95,0,grain=150,weave=95,bump=.8,wear=.3,spots=(.09,.05,.035))
rope=mat('rope',(.15,.11,.065),(.28,.22,.14),.95,0,grain=120,bump=.9)
rust=mat('rust',(.085,.040,.022),(.42,.36,.31),.6,1.,grain=60,wear=.8,spots=(.16,.06,.022))
iron=mat('iron',(.055,.052,.055),(.38,.36,.35),.55,1.,grain=50,wear=.8,spots=(.12,.05,.025))
wood=mat('wood',(.055,.034,.021),(.17,.12,.08),.8,0,grain=90,bump=.9,wear=.7)
stone=mat('stone',(.115,.12,.125),(.27,.275,.28),.92,0,grain=45,bump=1.,wear=.6,spots=(.05,.065,.045))
leather=mat('leather',(.032,.020,.014),(.12,.08,.055),.75,0,grain=110,bump=.6,wear=.6)
gl=flat('Glow')
def spade(l0=-.70,l1=.80,w=.115,h=.33):
    b=[tube([(0,0,l0+(l1-l0)*i/14) for i in range(15)],[.0165+.002*(i%2) for i in range(15)],wood,8),tube([(0,-.07,l0),(0,0,l0-.012),(0,.07,l0)],[.014,.017,.014],wood,8)]
    bm=bmesh.new();rows=[]
    for j in range(9):
        t=j/8;q=w*(1 if t<.55 else max(.02,(1-((t-.55)/.45)**2.2)))*(1+.04*math.sin(j*2.3));z=l1-.03+h*t
        rows.append([bm.verts.new((.028*(1-(k/3-1)**2)*(1-.5*t),q*(k/3-1),z)) for k in range(7)])
    for a,c in zip(rows,rows[1:]):
        for k in range(6):bm.faces.new((a[k],a[k+1],c[k+1],c[k]))
    o=raw('blade',bm,rust);mods(o,('SOLIDIFY',dict(thickness=.007,offset=0)));b.append(o)
    b.append(loft('so',[(l1-.13,.020,.020,0,0),(l1-.10,.026,.026,0,0),(l1+.05,.026,.022,0,0),(l1+.10,.012,.006,0,0)],rust,count=10,thick=0));return b
def faceless(cy,k=1.,z0=1.455):
    """Skin has grown over where the face was."""
    q=[(0,.018,.070,-.035),(.03,.046,.090,-.030),(.08,.068,.108,-.020),(.14,.079,.117,-.013),(.20,.083,.119,-.008),(.26,.079,.112,-.004),(.31,.060,.086,.004),(.335,.003,.005,.012)]
    o=loft('face',[(z0+z*k,rx*k,ry*k,0,cy+c*k) for z,rx,ry,c in q],wax,count=36,thick=0)
    for v in o.data.vertices:
        x,y,z=v.co.x/k,(v.co.y-cy)/k,(v.co.z-z0)/k
        if y<-.02:
            for s in(1,-1):v.co.y+=.017*k*math.exp(-((x-s*.031)**2+(z-.185)**2)/.00042) # hollows where eyes were
            v.co.y-=.013*k*math.exp(-(x*x/.00016+(z-.150)**2/.0010));v.co.y+=.006*k*math.exp(-(x*x/.0009+(z-.095)**2/.00006))
    return o
def finish(body,tops):
    o=join(P,'Body');bpy.data.objects.remove(body);slim(o,tops);g=join(G,'Glow') if len(G)>1 else G[0];g.name='Glow';slim(g,2500);return o,g
def lamp(m,k=1.):
    o=[loft('t',[(.115,.075,.075,0,0),(.13,.07,.07,0,0),(.19,.025,.025,0,0),(.21,.012,.012,0,0)],iron,count=6,thick=0),loft('d',[(-.15,.012,.012,0,0),(-.13,.03,.03,0,0),(-.115,.07,.07,0,0),(-.10,.072,.072,0,0)],iron,count=6,thick=0)]
    for i in range(6):a=(i+.5)*math.tau/6;o.append(tube([(.066*math.sin(a),.066*math.cos(a),-.11),(.066*math.sin(a),.066*math.cos(a),.12)],.006,iron,5))
    c=loft('c',[(-.10,.002,.002,0,0),(-.07,.034,.034,0,0),(0,.046,.046,0,0),(.06,.026,.026,0,0),(.11,.001,.001,0,0)],gl,count=8,thick=0)
    for q in o+[c]:q.data.transform(m@S((k,k,k,1)))
    return o,c
if who=='husk':
    arm,body=load('clothed-casual.glb',['garment_sh','hair','brows','eyes'],wear=['garment_male'])
    P.append(shell(body,'skin',lambda c,d:limbs(d) or d<={'lowerarm_l','lowerarm_r','foot_l','foot_r','ball_l','ball_r','calf_l','calf_r'} or (c.z>1.40 and c.z<1.53),-.003,0,wax))
    P.append(shell(body,'legs',lambda c,d:.30<c.z<1.02 and not limbs(d) and abs(c.x)<.3,.012,0,soot,smooth=2))
    P.append(shell(body,'shirt',lambda c,d:.98<c.z<1.46 and not limbs(d) and abs(c.x)<.46+.03*math.sin(c.z*90) and not d<={'Head','neck_01'},lambda p:.018+.006*noise.noise(p*14),0,sack,smooth=1))
    P.append(robe(1.03,.42,.168,.255,sack,folds=9,depth=.03,rag=.20,arc=(.25,math.tau-.25),seed=4))
    P.append(robe(1.02,.60,.160,.215,soot,folds=7,depth=.02,rag=.16,arc=(-1.,1.),seed=7,n=40))
    for s,k in((1,'l'),(-1,'r')):
        P.append(sleeve(s,sack,.20,.47,.078,.098,.07,rag=.09))
        P.append(rigid(tube([(s*(.50+.19*t),-.012+(.041-.006*t)*math.cos(t*44),1.384+(.041-.006*t)*math.sin(t*44)) for t in[i/70 for i in range(71)]],.0105,bandage,5),**{'lowerarm_'+k:1.}))
        P.append(rigid(tube([(s*.108+(.056-.01*t)*math.cos(t*38),.012+(.060-.01*t)*math.sin(t*38),.36-.24*t) for t in[i/60 for i in range(61)]],.0105,bandage,5),**{'calf_'+k:1.}))
    B=arm.data.bones
    for s,k in((1,'l'),(-1,'r')):
        a=B['foot_'+k].head_local;b=B['ball_'+k].head_local;print('INFO:x foot',a[:],b[:])
        q=[(-.055,.020,.020),(-.040,.036,.034),(.0,.041,.050),(.05,.043,.046),(.10,.048,.034),(.145,.048,.025),(.175,.038,.018),(.190,.012,.008)]
        o=loft('foot',[(y,rx,rz,0,0) for y,rx,rz in q],bandage,count=16,thick=0,place=T((a.x,a.y,.0))@R(90,'X'))
        for v in o.data.vertices:v.co.z=max(.004,v.co.z+.040-.10*max(0,(a.y-v.co.y)-.02)*.6)
        P.append(rigid(o,**{'foot_'+k:1.}))
    P.append(cowl(1.50,1.27,.088,.245,soot,rag=.10,folds=9,drop=.04,seed=3))
    P.append(rigid(faceless(hy),Head=1.))
    drape(P,hood(sack,g=.86,peak=.03),Head=1.)
    P.append(rigid(loft('noose',[(1.455,.098,.098,0,-.018),(1.468,.108,.107,0,-.018),(1.482,.099,.098,0,-.018)],rope,count=24,thick=0),neck_01=.6,spine_03=.4))
    P.append(rigid(tube([(.03,-.125,1.46),(.045,-.165,1.38),(.05,-.172,1.25),(.045,-.176,1.12)],[.010,.010,.010,.013],rope,7),spine_03=.7,spine_01=.3))
    for q in range(2):P.append(rigid(loft('belt%d'%q,[(1.0+.028*q,.176,.152,0,0),(1.012+.028*q,.186,.161,0,0),(1.024+.028*q,.176,.152,0,0)],rope,count=40,thick=0),pelvis=.7,spine_01=.3))
    # what is left of a name, scratched where it used to be spoken
    for i,(x,z) in enumerate(((-.040,1.655),(0,1.662),(.040,1.652))):G.append(rigid(glyph(.0135,gl,i*2+1,T((x,hy-.128+.35*x*x/.04,z))@R(x*500,'Z')),Head=1.))
    for i,(x,z) in enumerate(((-.055,1.33),(-.062,1.27),(-.052,1.21))):G.append(rigid(glyph(.021,gl,i+2,T((x,-.158-.004*i,z))),spine_03=.7,spine_01=.3))
    # sickle
    w=[tube([(0,0,-.13+.05*i) for i in range(7)],[.015,.0165,.0145,.016,.0145,.0165,.014],wood,8),loft('c',[(.15,.02,.02,0,0),(.175,.023,.023,0,0),(.2,.014,.014,0,0)],rust,count=10,thick=0)]
    bm=bmesh.new();U=[]
    for i in range(17):
        t=i/16;a=-.5+t*3.0;c=V((0,-.125,.33));r=.155;q=.027*(1-t)**.5+.001;p=c+V((0,r*math.cos(a)*.86,r*math.sin(a)));n=V((0,math.cos(a),math.sin(a)))
        if i<1:p=V((0,0,.19));n=V((0,1,0))
        U.append([bm.verts.new(p+n*q),bm.verts.new(p+n*q*.2+V((.006*(1-t),0,0))),bm.verts.new(p-n*q),bm.verts.new(p+n*q*.2-V((.006*(1-t),0,0)))])
    for a,b in zip(U,U[1:]):
        for k in range(4):bm.faces.new((a[k],a[(k+1)%4],b[(k+1)%4],b[k]))
    w.append(raw('bl',bm,rust,False))
    body,g=finish(body,15000);ship(who,arm,body,g,join(w,'Weapon'),[join(spade(),'Spade')],fast=FAST)
elif who=='herald':
    # He reads the names aloud. A brass horn has taken the place of his mouth.
    velvet=mat('velvet',(.075,.008,.010),(.24,.030,.028),.85,0,grain=140,weave=90,bump=.6,wear=.4,spots=(.03,.004,.005))
    brass=mat('brass',(.16,.085,.026),(.62,.40,.16),.38,1.,grain=55,wear=.8,spots=(.05,.05,.03))
    paper=mat('paper',(.30,.245,.16),(.50,.43,.31),.95,0,grain=100,bump=.4,wear=.35,spots=(.14,.08,.04))
    arm,body=load('clothed-casual.glb',['garment_sh','hair','brows','eyes'],wear=['garment_male']);B=arm.data.bones
    P.append(shell(body,'hands',lambda c,d:limbs(d),.004,0,leather))
    P.append(shell(body,'legs',lambda c,d:.10<c.z<1.02 and not limbs(d) and abs(c.x)<.3,.012,0,soot,smooth=2))
    P.append(shell(body,'boot',lambda c,d:any(b.startswith(('foot','ball','calf')) for b in d) and c.z<.40,.020,.005,leather,smooth=2))
    P.append(shell(body,'coat',lambda c,d:.98<c.z<1.50 and not limbs(d) and not d<={'Head','neck_01'},.024,0,soot,smooth=2))
    P.append(robe(1.04,.07,.170,.40,soot,folds=11,depth=.035,rag=.10,arc=(.32,math.tau-.32),seed=11,n=80))
    P.append(robe(1.06,.12,.184,.245,velvet,folds=5,depth=.016,rag=.06,arc=(-.62,.62),seed=8,n=40))
    for s,k in((1,'l'),(-1,'r')):
        P.append(sleeve(s,soot,.20,.64,.082,.15,.17,rag=.05))
        P.append(rigid(loft('cuff',[(-.05,.054,.054,0,0),(-.02,.062,.062,0,0),(.03,.060,.060,0,0),(.05,.050,.050,0,0)],brass,count=18,place=T((s*(abs(B['hand_'+k].head_local.x)-.05),B['hand_'+k].head_local.y,B['hand_'+k].head_local.z))@R(90,'Y')),**{'lowerarm_'+k:1.}))
    P.append(cowl(1.52,1.24,.092,.265,velvet,rag=.05,folds=10,drop=.05,seed=6))
    # tall collar standing behind the head
    o=loft('collar',[(1.46,.115,.105,0,.005),(1.56,.150,.135,0,.02),(1.68,.185,.165,0,.045),(1.71,.188,.168,0,.05)],velvet,count=40,thick=.008)
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().y<-.045],context='FACES');bm.to_mesh(o.data);P.append(rigid(o,spine_03=.7,neck_01=.3))
    P.append(rigid(faceless(hy),Head=1.))
    # half mask of brass, then the horn
    q=[(0,.040,.040),(.03,.062,.090),(.08,.078,.112),(.13,.084,.121),(.165,.084,.122)]
    o=loft('jaw',[(1.455+z,rx,ry,0,hy-.012) for z,rx,ry in q],brass,count=36,thick=.004)
    bm=bmesh.new();bm.from_mesh(o.data);bmesh.ops.delete(bm,geom=[f for f in bm.faces if f.calc_center_median().y>hy-.02],context='FACES');bm.to_mesh(o.data);P.append(rigid(o,Head=1.))
    horn=[(.0,.026),(.05,.024),(.10,.026),(.15,.034),(.19,.052),(.215,.080),(.226,.104),(.229,.107),(.222,.100),(.205,.066),(.16,.034),(.10,.012)]
    P.append(rigid(loft('horn',[(z,r,r,0,0) for z,r in horn],brass,count=30,thick=0,place=T((0,hy-.105,1.555))@R(82,'X')),Head=1.))
    G.append(rigid(loft('throat',[(.10,.013,.013,0,0),(.108,.012,.012,0,0),(.112,.001,.001,0,0)],gl,count=12,thick=0,place=T((0,hy-.105,1.555))@R(82,'X')),Head=1.))
    # crown of nails for the king's voice
    P.append(rigid(loft('ring',[(1.735,.088,.112,0,hy+.002),(1.750,.094,.118,0,hy+.002),(1.765,.088,.112,0,hy+.002)],brass,count=36,thick=0),Head=1.))
    for i in range(11):
        a=i*math.tau/11;P.append(rigid(tube([(.090*math.sin(a),hy+.114*math.cos(a),1.75),(.100*math.sin(a),hy+.126*math.cos(a),1.80+.022*(i%2)),(.104*math.sin(a),hy+.132*math.cos(a),1.845+.05*(i%2))],[.009,.007,.0012],iron,5),Head=1.))
    # the list, unrolled from the belt to the ground, line after line
    rows=[];bm=bmesh.new()
    for i in range(33):
        t=i/32;y=-.215-.05*math.sin(t*2.4)-.05*t+.016*math.sin(t*19)
        rows.append([bm.verts.new((.115+(k/6-.5)*.17+.012*math.sin(t*7),y+.010*math.sin(k*1.1+t*9),1.02-.93*t)) for k in range(7)])
    for a,c in zip(rows,rows[1:]):
        for k in range(6):bm.faces.new((a[k],a[k+1],c[k+1],c[k]))
    o=raw('list',bm,paper);mods(o,('SOLIDIFY',dict(thickness=.003,offset=0)))
    for v in o.data.vertices:v.co.y+=0
    P.append(rigid(o,pelvis=1.))
    for i in range(13):
        z=.95-.062*i;w=.05+.02*math.sin(i*2.7)
        G.append(rigid(tube([(.115-w+.012*math.sin((1.02-z)/.93*7),-.232-.05*math.sin((1.02-z)/.93*2.4)-.05*(1.02-z)/.93-.012,z),(.115+w*.8+.012*math.sin((1.02-z)/.93*7),-.232-.05*math.sin((1.02-z)/.93*2.4)-.05*(1.02-z)/.93-.012,z)],.0028,gl,4),pelvis=1.))
    P.append(rigid(tube([(-.0,-.205,1.03),(.24,-.205,1.03)],.022,wood,10),pelvis=1.))
    P.append(rigid(loft('belt',[(1.0,.180,.158,0,0),(1.012,.190,.168,0,0),(1.045,.190,.168,0,0),(1.057,.180,.158,0,0)],leather,count=40,thick=0),pelvis=.7,spine_01=.3))
    for i,(x,z) in enumerate(((-.040,1.662),(0,1.670),(.040,1.660))):G.append(rigid(glyph(.0135,gl,i*2+1,T((x,hy-.128+.35*x*x/.04,z))@R(x*500,'Z')),Head=1.))
    # staff with a bell and the king's empty shield
    w=[tube([(0,0,-.95+.14*i) for i in range(15)],[.017+.002*(i%2) for i in range(15)],wood,8)]
    for z in(-.93,.62,.98):w.append(loft('f',[(z,.021,.021,0,0),(z+.02,.029,.029,0,0),(z+.05,.021,.021,0,0)],brass,count=12,thick=0))
    w.append(tube([(0,0,1.0),(0,-.10,1.08),(0,-.24,1.10),(0,-.33,1.03),(0,-.31,.95)],[.016,.015,.013,.012,.010],brass,8))
    w.append(loft('bell',[(.69,.092,.092,0,-.31),(.70,.096,.096,0,-.31),(.74,.074,.074,0,-.31),(.82,.056,.056,0,-.31),(.885,.044,.044,0,-.31),(.91,.012,.012,0,-.31),(.955,.010,.010,0,-.31)],brass,count=22,thick=.004))
    w.append(tube([(0,0,1.02),(0,0,1.16),(0,0,1.34)],[.024,.030,.001],iron,4))
    bm=bmesh.new();rows=[]
    for i in range(15):
        t=i/14;rows.append([bm.verts.new((.018*math.sin(t*6+k*.9),.03+(.33-.05*t*abs(math.sin(k*2.1)))*k/7,.96-.56*t*(1-.10*math.sin(k*2.6)))) for k in range(8)])
    for a,c in zip(rows,rows[1:]):
        for k in range(7):bm.faces.new((a[k],a[k+1],c[k+1],c[k]))
    o=raw('flag',bm,velvet);mods(o,('SOLIDIFY',dict(thickness=.005,offset=0)));w.append(o)
    body,g=finish(body,20000);ship(who,arm,body,g,join(w,'Weapon'),fast=FAST)
else:
    arm,body=load('extreme-heavy.glb',['garment_sh','hair','brows','eyes'],wear=['garment_male'])
    k=HIP/arm.data.bones["pelvis"].head_local.z;arm.data.transform(S((k,k,k,1)));body.data.transform(S((k,k,k,1)));B=arm.data.bones;sh=B['upperarm_l'].head_local;el=B['lowerarm_l'].head_local;ha=B['hand_l'].head_local;hd=B['Head'].head_local;nk=B['neck_01'].head_local
    P.append(shell(body,'hands',lambda c,d:limbs(d),.006,0,leather))
    P.append(shell(body,'legs',lambda c,d:c.z<1.02 and not limbs(d) and abs(c.x)<.4,.014,0,soot,smooth=1))
    P.append(shell(body,'boot',lambda c,d:any(b.startswith(('foot','ball','calf')) for b in d) and c.z<.36,.026,.006,leather,smooth=2))
    P.append(shell(body,'coat',lambda c,d:c.z>.94 and c.z<nk.z+.03 and not limbs(d) and not d<={'Head','neck_01'},lambda p:.040+.03*max(0,1-abs(p.z-1.10)/.16) if abs(p.x)<.17 else .030,0,leather,smooth=2))
    P.append(robe(1.02,.16,.232,.36,leather,folds=9,depth=.028,rag=.08,arc=(.30,math.tau-.30),seed=5,flat=.95,n=70));P.append(robe(1.0,.40,.215,.29,sack,folds=7,depth=.02,rag=.09,arc=(-.9,.9),seed=3,flat=.95,n=40))
    P.append(rigid(loft('belt',[(.97,.243,.232,0,0),(.985,.252,.242,0,0),(1.04,.252,.242,0,0),(1.055,.242,.232,0,0)],rope,count=44,thick=0),pelvis=1.))
    P.append(cowl(nk.z+.05,nk.z-.23,.11,.335,soot,rag=.06,folds=9,ry=.86,cy=nk.y,drop=.03))
    for s,kk in((1,'l'),(-1,'r')):
        P.append(rigid(loft('cuff',[(-.07,.088,.088,0,0),(-.02,.098,.098,0,0),(.03,.090,.090,0,0)],sack,count=18,place=T((s*(ha.x-.06),ha.y,ha.z))@R(90,'Y')),**{'lowerarm_'+kk:1.}))
    cy=hd.y-.012;z0=nk.z+.0
    P.append(rigid(faceless(cy,1.18,z0),Head=1.))
    P.append(rigid(loft('noose',[(z0+.02,.135,.135,0,cy+.01),(z0+.04,.147,.147,0,cy+.01),(z0+.06,.135,.135,0,cy+.01)],rope,count=24,thick=0),neck_01=1.))
    # undertaker's hat
    zt=z0+.325;o=loft('brim',[(zt-.012,.255,.275,0,cy),(zt+.002,.19,.205,0,cy+.002),(zt+.010,.122,.142,0,cy+.004),(zt+.10,.116,.134,0,cy+.012),(zt+.20,.124,.140,0,cy+.022),(zt+.222,.110,.125,0,cy+.024),(zt+.215,.002,.002,0,cy+.024)],soot,count=44,thick=.008)
    for v in o.data.vertices:
        r=math.hypot(v.co.x,v.co.y-cy)
        if r>.15 and v.co.z<zt+.05:v.co.z+=.02*noise.noise(v.co*7)-(r-.15)*.18
    P.append(rigid(o,Head=1.));P.append(rigid(loft('band',[(zt+.014,.128,.148,0,cy+.005),(zt+.05,.124,.144,0,cy+.008)],bandage,count=40,thick=.004),Head=1.))
    # the unnamed stone he carries
    bk=max(v.co.y for v in body.data.vertices if .95<v.co.z<1.4 and abs(v.co.x)<.2)+.10
    out=[(-.27,-.42),(.27,-.42),(.275,.30)]+[(.27*math.cos(a),.32+.20*math.sin(a)) for a in[i/10*math.pi for i in range(1,10)]]+[(-.275,.30)]
    bm=bmesh.new();f=[bm.verts.new((x,0,z)) for x,z in out];h=[bm.verts.new((x,.105,z)) for x,z in out];bm.faces.new(f);bm.faces.new(h)
    for i in range(len(out)):j=(i+1)%len(out);bm.faces.new((f[i],f[j],h[j],h[i]))
    o=raw('slab',bm,stone,False);mods(o,('BEVEL',dict(width=.013,segments=2)),('TRIANGULATE',{}));o.data.transform(T((.02,bk,1.22))@R(5,'Y')@R(-6,'X'));P.append(rigid(o,spine_03=.8,spine_01=.2))
    for s in(1,-1):
        P.append(rigid(tube([(s*.17,bk+.12,1.34),(s*.20,bk+.02,sh.z+.10),(s*.17,sh.y-.05,sh.z+.115),(s*.15,-.20,sh.z-.02),(s*.17,-.265,1.18),(s*.24,-.20,1.06),(s*.27,-.02,1.03),(s*.2,bk+.12,1.02)],.018,rope,7),spine_03=.7,spine_01=.3))
    a,c=lamp(T((-.30,-.10,.80)),1.05);[P.append(rigid(q,pelvis=.7,thigh_r=.3)) for q in a];G.append(rigid(c,pelvis=.7,thigh_r=.3))
    for i,(x,z) in enumerate(((-.040,.245),(0,.250),(.040,.243))):G.append(rigid(glyph(.017,gl,i*2+1,T((x*1.18,cy-.153+.35*x*x/.03,z0+z*1.0))@R(x*420,'Z')),Head=1.))
    body,g=finish(body,19000);ship(who,arm,body,g,join(spade(-.72,.92,.17,.44),'Weapon'),fast=FAST)
