# What tells the six classes apart from behind: gear for back, head, hip and
# hand. Everything is baked into one texture set and exported piece by piece.
# python calling.py [preview]   (preview reads the hero from assets/characters)
from kit import *
import json,os
D=os.path.join('/home/claude/Echoes-of-the-Veil/assets/characters','')
reset();random.seed(5)
steel=mat('steel',(.16,.17,.185),(.74,.72,.68),.34,1.,grain=60,spots=(.1,.055,.03),wear=.9)
black=mat('black',(.03,.028,.034),(.36,.32,.31),.4,1.,grain=60,wear=.8)
gold=mat('gold',(.62,.38,.12),(1.,.80,.42),.3,1.,grain=70,wear=.8)
wood=mat('wood',(.09,.045,.02),(.26,.16,.09),.75,0,grain=90,bump=.8,wear=.7)
bark=mat('bark',(.12,.075,.04),(.36,.27,.16),.85,0,grain=40,bump=1.,wear=.6)
leather=mat('leather',(.055,.028,.015),(.18,.105,.06),.74,0,grain=120,bump=.5,wear=.6)
red=mat('red',(.36,.03,.022),(.55,.38,.3),.6,0,grain=50,bump=.4,wear=.9)
cream=mat('cream',(.50,.42,.30),(.40,.28,.18),.6,0,grain=50,bump=.4,wear=.9)
blue=mat('blue',(.030,.075,.27),(.10,.22,.55),.85,0,grain=140,weave=70,bump=.6,wear=.4)
dusk=mat('dusk',(.075,.032,.12),(.22,.12,.32),.85,0,grain=140,weave=70,bump=.6,wear=.4)
leaf=mat('leaf',(.065,.17,.035),(.26,.42,.10),.7,0,grain=40,bump=.5,wear=.6,spots=(.22,.17,.03))
wool=mat('wool',(.30,.22,.12),(.50,.42,.28),.95,0,grain=140,weave=60,bump=.8,wear=.5)
bone=mat('bone',(.50,.43,.31),(.80,.74,.60),.6,0,grain=50,bump=.5,wear=.7,spots=(.2,.13,.07))
fur=mat('fur',(.16,.10,.06),(.40,.29,.19),.95,0,grain=160,bump=1.,wear=.8)
paper=mat('paper',(.55,.45,.28),(.75,.66,.46),.9,0,grain=90,wear=.5)
void=mat('void',(.004,.004,.005),(.006,.006,.006),1.,0,wear=0)
glow=bpy.data.materials.new('glow')
T=Matrix.Translation;R=lambda d,a:Matrix.Rotation(math.radians(d),4,a)
def tube(pts,rad,mt,n=8,name='tube'):
    pts=[Vector(p) for p in pts];bm=bmesh.new();rows=[]
    for i,p in enumerate(pts):
        d=(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)]).normalized();u=d.cross(Vector((.13,.97,.2))).normalized();v=d.cross(u);r=max(rad[i],.0006)
        rows.append([bm.verts.new(p+u*r*math.cos(k/n*math.tau)+v*r*math.sin(k/n*math.tau)) for k in range(n)])
    for a,b in zip(rows,rows[1:]):
        for k in range(n):bm.faces.new((a[k],a[(k+1)%n],b[(k+1)%n],b[k]))
    bm.faces.new(rows[0]);bm.faces.new(rows[-1]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free();me.materials.append(mt)
    for p in me.polygons:p.use_smooth=True
    return link(me,name)
def edge(outline,centre,t,mt,inset=.62):
    bm=bmesh.new();c=Vector((0,*centre));o=[bm.verts.new((0,y,z)) for y,z in outline]
    for s in(1,-1):
        r=[bm.verts.new(c+(v.co-c)*inset+Vector((s*t,0,0))) for v in o]
        for i in range(len(o)):j=(i+1)%len(o);bm.faces.new((o[i],o[j],r[j],r[i]))
        bm.faces.new(r)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('edge');bm.to_mesh(me);bm.free();me.materials.append(mt);return link(me,'edge')
def ribbon(rows,mt):
    bm=bmesh.new();q=[]
    for y,w,z,t in rows:q.append([bm.verts.new(p) for p in((0,y-w,z),(t,y-w*.3,z),(t*.55,y,z),(t,y+w*.3,z),(0,y+w,z),(-t,y+w*.3,z),(-t*.55,y,z),(-t,y-w*.3,z))])
    for a,b in zip(q,q[1:]):
        for i in range(8):bm.faces.new((a[i],a[(i+1)%8],b[(i+1)%8],b[i]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('ribbon');bm.to_mesh(me);bm.free();me.materials.append(mt);return link(me,'ribbon')
def rod(rows,mt,n=10,place=None):return loft('rod',[(z,r,r,0,0) for z,r in rows],mt,count=n,thick=0,place=place)
def ball(c,r,mt,n=12,sx=1.,sy=1.,sz=1.):
    return loft('ball',[(-math.cos(a)*r*sz,max(.0008,math.sin(a)*r*sx),max(.0008,math.sin(a)*r*sy),0,0) for a in[math.pi*i/7 for i in range(8)]],mt,count=n,thick=0,bevel=0,place=T(c))
def grip(a,b,r=.0135):return loft('grip',[(a+(b-a)*i/13,r+.002*(i%2),r*1.2+.002*(i%2),0,0) for i in range(14)],leather,count=10,thick=0)
def box(w,d,h,mt,place):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1.);me=bpy.data.meshes.new('box');bm.to_mesh(me);bm.free();me.transform(Matrix.Diagonal((w,d,h,1)));me.materials.append(mt);o=link(me,'box');mods(o,('BEVEL',dict(width=min(w,d,h)*.12,segments=1)));o.data.transform(place);return o
def blade(p,d,n,l,w,mt,curl=.25):
    """A leaf from p along d, facing n."""
    p=Vector(p);d=Vector(d).normalized();n=Vector(n).normalized();s=d.cross(n).normalized();bm=bmesh.new();L=[];Rr=[];M=[]
    for i in range(5):
        t=i/4;c=p+d*l*t+n*(.10*l*math.sin(t*3)-curl*l*t*t);h=w*math.sin(math.pi*(.12+.86*t))**.8*(1-.25*t)
        M.append(bm.verts.new(c+n*w*.16));L.append(bm.verts.new(c+s*h));Rr.append(bm.verts.new(c-s*h))
    for i in range(4):bm.faces.new((M[i],M[i+1],L[i+1],L[i]));bm.faces.new((M[i],Rr[i],Rr[i+1],M[i+1]))
    me=bpy.data.meshes.new('leaf');bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,'leaf');mods(o,('SOLIDIFY',dict(thickness=.004,offset=0)))
    return o
F={}
# --- 0 warrior: a painted round shield over the cloak, a pelt, a broad sword
S=T((0,.285,1.13))@R(7,'X')@R(-90,'X')      # shield plane, +Z of the lofts looks behind him
o=[loft('face',[(0.,.325,.325,0,0),(.022,.30,.30,0,0),(.045,.22,.22,0,0),(.058,.12,.12,0,0),(.062,.001,.001,0,0)],red,count=36,thick=0,place=S),
   loft('backing',[(-.012,.001,.001,0,0),(-.012,.325,.325,0,0),(.0,.325,.325,0,0)],wood,count=36,thick=0,place=S),
   loft('rim',[(-.018,.318,.318,0,0),(-.018,.345,.345,0,0),(.012,.350,.350,0,0),(.022,.338,.338,0,0),(.020,.316,.316,0,0)],steel,count=36,thick=0,place=S),
   loft('boss',[(.045,.105,.105,0,0),(.066,.10,.10,0,0),(.098,.072,.072,0,0),(.118,.035,.035,0,0),(.124,.001,.001,0,0)],steel,count=20,thick=0,place=S)]
for q in(0,1):o.append(loft('quarter',[(.002,.322,.322,0,0),(.0245,.30,.30,0,0),(.0475,.22,.22,0,0),(.0605,.12,.12,0,0),(.0625,.09,.09,0,0)],cream,count=12,arc=(math.pi*(.25+q),math.pi*(.75+q)),thick=0,bevel=0,place=S))
for k in range(4):
    P=[S@R(45+k*90,'Z')@Vector((r,0,h)) for r,h in((.09,.066),(.16,.058),(.23,.046),(.30,.026),(.332,.014))];o.append(tube(P,[.017,.016,.015,.014,.014],steel,6))
for k in range(12):o.append(ball(S@R(15+k*30,'Z')@Vector((.333,0,.018)),.014,gold,8))
for i in range(30):  # pelt around the shoulders
    a=-1.9+3.8*i/29;x=.235*math.sin(a);y=.045+.135*math.cos(a);j=random.uniform(-.012,.012)
    for z,l in((1.485,.10),(1.44,.12)):
        d=Vector((math.sin(a)*.8,math.cos(a)*.8+.1,-.9+random.uniform(-.2,.2)));o.append(blade((x*.86,y*.9,z+j),d,(math.sin(a),math.cos(a),.7),l,.036,fur,.1))
F['Back0']=o
c=[(0,.044-.012*t if t<.86 else .044*(1-t)/.14*.72+.0004,.09+.98*t,.0085*(1-.45*t)) for t in[i/14 for i in range(15)]]
F['Weapon0']=[ribbon(c,steel),grip(-.17,.05,.0155),ball((0,0,-.20),.033,gold),tube([(0,-.155,.10),(0,-.09,.07),(0,0,.06),(0,.09,.07),(0,.155,.10)],[.012,.016,.021,.016,.012],gold,8)]
# --- 1 mage: brimmed hat, chained book, scrolls, staff with a crystal
hy=-.03
o=[loft('brim',[(1.735,.108,.13,0,hy),(1.722,.17,.19,0,hy),(1.700,.235,.255,0,hy),(1.697,.236,.256,0,hy),(1.715,.17,.19,0,hy),(1.725,.106,.128,0,hy)],blue,count=36,thick=0),
   loft('cone',[(1.725,.112,.135,0,hy),(1.79,.100,.118,0,hy+.004),(1.86,.078,.092,0,hy+.018),(1.93,.056,.064,.004,hy+.044),(1.99,.036,.041,.012,hy+.085),(2.03,.021,.024,.022,hy+.135),(2.045,.010,.011,.03,hy+.175),(2.04,.001,.001,.034,hy+.195)],blue,count=30,thick=0),
   loft('band',[(1.732,.117,.14,0,hy),(1.765,.111,.132,0,hy)],gold,count=36,thick=.005),ball((0,hy+.137,1.75),.022,gold),ball((0,hy-.137,1.75),.022,gold)]
for k in range(5):
    a=-1.2+.6*k;o.append(tube([(.236*math.sin(a),hy+.256*math.cos(a),1.70),(.238*math.sin(a),hy+.258*math.cos(a),1.67)],[.004,.004],gold,6));o.append(ball((.238*math.sin(a),hy+.258*math.cos(a),1.655),.014,gold,8))
F['Head1']=o
B=T((.0,.27,1.10))@R(8,'X')@R(-11,'Y')
o=[box(.30,.075,.38,blue,B),box(.275,.055,.355,paper,B@T((.02,0,0)))]
for x in(-1,1):
    for z in(-1,1):o.append(box(.075,.088,.075,gold,B@T((x*.122,0,z*.162))))
o.append(loft('seal',[(0,.075,.075,0,0),(.012,.07,.07,0,0),(.016,.052,.052,0,0),(.008,.045,.045,0,0)],gold,count=24,thick=0,place=B@T((0,.036,0))@R(-90,'X')))
for z in(-.09,.09):o.append(tube([B@Vector((-.155,-.03,z)),B@Vector((-.157,.044,z)),B@Vector((.157,.044,z)),B@Vector((.158,-.03,z))],[.009]*4,leather,6))
for i,(x,a) in enumerate(((-.19,24),(.19,-24))):
    p=T((x,.215,1.12))@R(a,'Y');o+= [rod([(-.20,.034),(.20,.034)],paper,10,p),rod([(-.215,.012),(-.21,.043),(-.18,.043),(-.175,.030)],gold,10,p),rod([(.175,.030),(.18,.043),(.21,.043),(.215,.012)],gold,10,p)]
for k in(1,-1):o.append(tube([(k*.155,-.10,1.42),(k*.16,.0,1.475),(k*.12,.13,1.42),(k*.06,.20,1.30)],[.014]*4,leather,6))
F['Back1']=o
F['Back1Glow']=[loft('gem',[(0,.042,.042,0,0),(.022,.03,.03,0,0),(.032,.001,.001,0,0)],glow,count=6,thick=0,bevel=0,place=B@T((0,.044,0))@R(-90,'X'))]
sh=[(.006*math.sin(i*1.3),.008*math.cos(i*1.7),-.78+.075*i) for i in range(23)]
o=[tube(sh,[.0145+.003*(i%3==0) for i in range(23)],wood,8),grip(-.13,.13,.0175)]
for k in range(4):
    a=k*math.pi/2+.4;o.append(tube([(math.cos(a)*r,math.sin(a)*r,z) for r,z in((.008,.84),(.055,.91),(.068,.99),(.040,1.07),(.012,1.13))],[.014,.013,.011,.008,.002],wood,7))
for z in(.80,.83):o.append(rod([(z-.008,.024),(z,.028),(z+.008,.024)],gold))
F['Weapon1']=o
F['Weapon1Glow']=[loft('st',[(.885,.001,.001,0,0),(.94,.034,.034,0,0),(1.0,.043,.043,0,0),(1.06,.024,.024,0,0),(1.11,.001,.001,0,0)],glow,count=6,thick=0,bevel=0)]
# --- 2 thief: hood, crossed blades low on the back, knives, a dagger per hand
def hood(mt):
    g=.62;o=[loft('hl',[(z,a,b,0,c) for z,a,b,c in((1.43,.16,.15,hy+.012),(1.47,.134,.137,hy+.004),(1.53,.120,.132,hy),(1.61,.117,.139,hy),(1.68,.115,.142,hy),(1.725,.109,.139,hy))],mt,count=30,arc=(g,math.tau-g),thick=.008),
     loft('hu',[(z,a,b,0,c) for z,a,b,c in((1.716,.111,.141,hy),(1.755,.102,.138,hy+.006),(1.79,.085,.126,hy+.022),(1.815,.060,.108,hy+.046),(1.830,.032,.080,hy+.080),(1.828,.004,.03,hy+.135))],mt,count=36,thick=.008)]
    half=[Vector((r*math.sin(g),hy+c-ry*math.cos(g),z)) for z,r,ry,c in[(1.43,.165,.155,.012),(1.47,.139,.142,.004),(1.53,.125,.137,0),(1.61,.122,.144,0),(1.68,.120,.147,0),(1.722,.114,.144,0)]]+[Vector((.114*math.sin(a),hy-.148*math.cos(a),1.728+.012*math.cos(a/g*1.57))) for a in[g*(1-i/4) for i in range(1,5)]]
    o.append(tube(half+[Vector((-p.x,p.y,p.z)) for p in reversed(half[:-1])],[.0105]*(2*len(half)-1),mt,8))
    o.append(loft('mask',[(1.515,.070,.118,0,hy+.004),(1.55,.083,.122,0,hy+.002),(1.592,.088,.124,0,hy),(1.603,.084,.120,0,hy)],black_cloth,count=20,arc=(-.95,.95),thick=.004));return o
black_cloth=mat('black_cloth',(.02,.016,.026),(.09,.07,.11),.95,0,grain=140,weave=70,bump=.6,wear=.4)
F['Head2']=hood(dusk)
def dirk(place,l=.44,mt=steel):
    n=[]
    for i in range(12):
        t=i/11;n.append((.05*t*t,(.024+.010*math.sin(t*2.6))*(1 if t<.8 else (1-t)/.2)+.0005,.05+l*t,.0065*(1-.5*t)))
    q=[ribbon(n,mt),grip(-.13,.03,.014),ball((0,0,-.15),.022,gold,8),tube([(0,-.062,.055),(0,-.03,.04),(0,.03,.04),(0,.062,.02)],[.007,.011,.011,.007],gold,6)]
    for x in q:x.data.transform(place)
    return q
o=[]
for k in(1,-1):
    P=T((k*.17,.235+.018*k,1.42))@R(k*142,'Y')@R(k*90,'Z')
    # sheath and hilt: the hilts stand over the shoulders
    P=T((k*.20,.225+.02*(k>0),1.46))@R(180+k*38,'Y')@R(90,'Z')
    o+= [ribbon([(0,.032,.045,.016),(.005,.040,.12,.016),(.02,.040,.34,.014),(.045,.026,.50,.011),(.05,.004,.55,.006)],leather),grip(-.14,.03,.0175),ball((0,0,-.165),.027,gold,8),tube([(0,-.075,.05),(0,-.03,.035),(0,.03,.035),(0,.075,.05)],[.009,.014,.014,.009],gold,6)]
    for x in o[-4:]:x.data.transform(P)
    for z in(.13,.33):
        b=tube([(-.018,-.042,z),(.018,-.042,z),(.018,.055,z),(-.018,.055,z),(-.018,-.042,z)],[.007]*5,gold,6);b.data.transform(P);o.append(b)
F['Back2']=o
o=[]
for i in range(9):  # knives around the belt
    a=.9+i*.56;p=T((.205*math.sin(a),.02+.165*math.cos(a),.985))@R(-math.degrees(a),'Z')
    o.append(box(.030,.016,.10,leather,p@T((0,.006,-.03))));o.append(box(.012,.010,.07,steel,p@T((0,.008,.05))));o.append(ball(p@Vector((0,.008,.092)),.011,gold,6))
F['Hip2']=o
F['Weapon2']=dirk(Matrix())
# --- 3 warden: a mantle of leaves, antlers of living wood, a spear
o=[]
for row,(z,rr,l,n) in enumerate(((1.36,1.18,.19,17),(1.42,1.08,.17,16),(1.475,.92,.15,14))):
    for i in range(n):
        a=-2.1+4.2*(i+.5*(row%2))/(n-1);x=.225*rr*math.sin(a);y=.04+.145*rr*math.cos(a)
        d=Vector((math.sin(a)*.62,math.cos(a)*.62,-.8+random.uniform(-.15,.1)));o.append(blade((x,y,z+random.uniform(-.01,.01)),d,(math.sin(a),math.cos(a),.75),l*random.uniform(.9,1.12),.044,leaf,.15))
for k in(1,-1):
    P=[Vector((k*x,y,z)) for x,y,z in((.13,.10,1.46),(.22,.14,1.56),(.31,.155,1.68),(.355,.145,1.82),(.335,.12,1.96),(.36,.10,2.07))]
    o.append(tube(P,[.036,.031,.026,.021,.014,.002],bark,8))
    for i,d,l in((1,(.75,.15,.25),.17),(2,(-.45,.1,.8),.20),(2,(.9,.0,.45),.15),(3,(.75,-.1,.6),.19),(4,(-.7,0,.7),.13)):
        d=Vector((k*d[0],d[1],d[2])).normalized();p=P[i];o.append(tube([p,p+d*l*.45,p+d*l*.8+Vector((0,0,.03)),p+d*l+Vector((0,0,.07))],[.020,.014,.009,.001],bark,7))
        o.append(blade(p+d*l*.7,d+Vector((0,0,-.4)),(0,1,.3),.085,.026,leaf,.2))
F['Back3']=o
o=[tube([(.005*math.sin(i*1.1),.006*math.cos(i*.9),-.80+.08*i) for i in range(23)],[.0155+.0025*(i%4==0) for i in range(23)],bark,8),grip(-.13,.13,.0185),
   edge([(-.010,.93),(-.055,1.03),(-.048,1.11),(0,1.32),(.048,1.11),(.055,1.03),(.010,.93)],(0,1.08),.012,steel,.45)]
o.append(tube([(.022*math.cos(i*.9),.022*math.sin(i*.9),.55+.017*i) for i in range(25)],[.006]*25,leaf,5))
for i in range(5):a=i*1.35;o.append(blade((.02*math.cos(a),.02*math.sin(a),.84+.02*(i%2)),(math.cos(a),math.sin(a),-.5),(0,0,1),.11,.028,leaf,.3))
F['Weapon3']=o
# --- 4 cleric: a sun of gold behind the head, a radiant mace
S=T((0,.205,1.60))@R(-90,'X')
o=[loft('ring',[(-.012,.245,.245,0,0),(-.012,.290,.290,0,0),(.012,.290,.290,0,0),(.012,.245,.245,0,0),(-.012,.245,.245,0,0)],gold,count=48,thick=0,bevel=0,place=S)]
for k in range(16):
    l=.17 if k%2==0 else .10;p=S@R(k*22.5,'Z')@R(90,'Y')
    e=edge([(-.026,.285),(0,.285+l),(.026,.285)],(0,.285+l*.35),.010,gold,.4);e.data.transform(p);o.append(e)
for k in range(8):o.append(ball(S@R(11.25+k*45,'Z')@Vector((.267,0,.013)),.013,gold,8))
o.append(tube([(0,.19,1.355),(0,.17,1.26),(0,.165,1.12)],[.022,.024,.014],gold,8))
for k in(1,-1):o.append(tube([(k*.10,.17,1.27),(k*.05,.185,1.31),(0,.2,1.355)],[.012,.013,.014],gold,8))
F['Back4']=o
F['Back4Glow']=[loft('halo',[(-.005,.216,.216,0,0),(-.005,.232,.232,0,0),(.005,.232,.232,0,0),(.005,.216,.216,0,0),(-.005,.216,.216,0,0)],glow,count=48,thick=0,bevel=0,place=S)]
o=[rod([(-.24,.013),(.5,.0145),(.55,.0145)],wood),grip(-.17,.09,.0165),ball((0,0,-.25),.026,gold),rod([(.10,.02),(.115,.032),(.13,.02)],gold),ball((0,0,.62),.052,gold)]
for k in range(8):
    e=edge([(.02,.50),(.075,.55),(.112,.62),(.075,.69),(.02,.74)],(.05,.62),.008,gold,.6);e.data.transform(R(k*45,'Z'));o.append(e)
o.append(rod([(.73,.022),(.76,.026),(.80,.010),(.86,.001)],gold));F['Weapon4']=o
F['Weapon4Glow']=[loft('ring',[(.612,.060,.060,0,0),(.62,.066,.066,0,0),(.628,.060,.060,0,0)],glow,count=20,thick=0,bevel=0)]
# --- 5 necromancer: a spine with grasping ribs, a skull, a scythe
o=[];sp=[Vector((0,.235-.02*math.cos(i*.5)*0,1.0+.052*i)) for i in range(10)]
for i,p in enumerate(sp):
    o.append(ball(p,.027,bone,8,1.25,.9,.8));o.append(tube([p,p+Vector((0,.05,.008)),p+Vector((0,.085,-.014))],[.014,.010,.001],bone,6))
for j,(z,w,h) in enumerate(((1.44,.40,.42),(1.35,.38,.30),(1.26,.33,.17),(1.17,.26,.07))):
    for k in(1,-1):
        P=[Vector((k*x,y,z+dz)) for x,y,dz in((.015,.24,0),(w*.42,.30,.02+h*.02),(w*.85,.285,h*.22),(w*1.02,.225,h*.55),(w*.90,.165,h*.85),(w*.70,.13,h*1.02))]
        P=[sum(((P[max(0,min(5,i+j-1))]*c) for j,c in enumerate((((-t+2)*t-1)*t/2,((3*t-5)*t*t+2)/2,((-3*t+4)*t+1)*t/2,(t-1)*t*t/2))),Vector()) for i in range(5) for t in(0,.25,.5,.75)]+[P[5]]
        o.append(tube(P,[(.020-.004*abs(i/20-.25))*(1-(i/20)**5)+.001 for i in range(21)],bone,7))
s=T((0,.27,1.50))@R(8,'X')
def sk(z,rx,ry,cy):return(z,rx,ry,0,cy)
q=[loft('cr',[sk(-.02,.062,.060,.02),sk(.02,.082,.082,.01),(.06,.090,.094,0,0),(.10,.080,.086,0,-.004),(.135,.05,.055,0,-.008),(.148,.002,.002,0,-.01)],bone,count=20,thick=0),
   loft('jw',[(-.095,.030,.026,0,.052),(-.07,.043,.034,0,.050),(-.03,.052,.042,0,.040),(-.012,.058,.050,0,.03)],bone,count=14,thick=0)]
for k in(1,-1):q.append(ball((k*.036,.083,.030),.026,void,10,1.,.5,.9))
q.append(tube([(0,.094,.0),(0,.090,-.018)],[.012,.004],void,6))
for i in range(-3,4):q.append(tube([(i*.011,.078-.002*abs(i),-.048),(i*.011,.080-.002*abs(i),-.066)],[.0055,.004],void,5))
for x in q:x.data.transform(s)
o+=q;F['Back5']=o
F['Back5Glow']=[ball(s@Vector((k*.036,.092,.030)),.012,glow,8) for k in(1,-1)]
o=[tube([(.006*math.sin(i),.007*math.cos(i*1.4),-.85+.08*i) for i in range(24)],[.0145+.004*(i%5==0) for i in range(24)],black,8),grip(-.13,.13,.018)]
n=[]
for i in range(15):
    t=i/14;a=.15+1.45*t;n.append((.60*math.sin(a)-.10,1.02-.42*(1-math.cos(a))+.02,.050*(1-t)**.7+.0006))
def sickle(rows,mt):
    bm=bmesh.new();q=[]
    for i,(y,z,w) in enumerate(rows):
        a=rows[min(i+1,len(rows)-1)];b=rows[max(i-1,0)];d=Vector((0,a[0]-b[0],a[1]-b[1])).normalized();u=Vector((0,-d.z,d.y));c=Vector((0,y,z))
        q.append([bm.verts.new(p) for p in(c+u*w,c+Vector((.009,0,0))*min(1,w*30),c-u*w,c-Vector((.009,0,0))*min(1,w*30))])
    for a,b in zip(q,q[1:]):
        for i in range(4):bm.faces.new((a[i],a[(i+1)%4],b[(i+1)%4],b[i]))
    bm.faces.new(q[0]);bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('s');bm.to_mesh(me);bm.free();me.materials.append(mt);return link(me,'s')
o.append(sickle(n,steel));o.append(ball((0,0,1.03),.045,bone,10,.8,1.1,1.1));o.append(tube([(0,-.03,1.02),(0,-.09,1.05),(0,-.13,1.12)],[.018,.012,.001],bone,7))
F['Weapon5']=o
F['Weapon5Glow']=[ball((k*.030,.012,1.04),.010,glow,8) for k in(1,-1)]
# --- the human carries the road with them: a bedroll, a pan and a flask
P=T((0,.315,.86))@R(9,'Y')@R(90,'Y')
o=[rod([(-.235,.001),(-.235,.060),(-.20,.078),(.20,.078),(.235,.060),(.235,.001)],wool,14,P)]
for z in(-.12,.12):o.append(rod([(z-.014,.079),(z-.012,.085),(z+.012,.085),(z+.014,.079)],leather,14,P))
for z in(-.236,.236):o.append(loft('curl',[(-.003,.045,.045,0,0),(.003,.045,.045,0,0),(.003,.034,.034,0,0),(-.003,.034,.034,0,0),(-.003,.045,.045,0,0)],leather,count=14,thick=0,bevel=0,place=P@T((0,0,z))))
o+=[ball((.245,.20,.80),.065,leather,12,.7,1.,1.25),rod([(.0,.02),(.03,.016),(.04,.022),(.055,.022)],wood,8,T((.245,.20,.87))),tube([(.245,.13,.80),(.245,.19,.90),(.24,.10,.98)],[.007]*3,leather,6)]
F['Road']=o
names=[n for n in F if not n.endswith('Glow')];counts=[]
for i,n in enumerate(names):
    o=join(F[n],n);mods(o,('TRIANGULATE',{}));counts.append(len(o.data.polygons));F[n]=o
for n in F:
    if n.endswith('Glow'):F[n]=mods(join(F[n],n),('TRIANGULATE',{}))
print('INFO:x',list(zip(names,counts)),sum(counts))
if 'preview' in sys.argv:
    old=set(bpy.data.objects);bpy.ops.import_scene.gltf(filepath=D+'hero.glb')
    new=[o for o in bpy.data.objects if o not in old]
    grey=bpy.data.materials.new('grey');grey.diffuse_color=(.2,.2,.2,1)
    for o in new:
        if o.type=='MESH':o.data.materials.clear();o.data.materials.append(grey);o.hide_render=o.name in('Helm','Shoulders','Arms','Amulet')
    for k in range(6):
        for n in F:
            F[n].hide_render=n.replace('Glow','')[-1]!=str(k)
            if n.startswith('Weapon'):F[n].location=(-1.05,0,.8)
        shot('/tmp/art/out/c%d.png'%k,(-1.0,4.6,1.9),(0,0,1.2),(480,620),8,50)
    sys.exit()
for i,n in enumerate(names):F[n].data.transform(T((i*3,0,0)))
al=join([F[n] for n in names],'Calling')
bake(al,'/tmp/art/out/calling',1024,10,margin=.003)
a=0
for i,(n,c) in enumerate(zip(names,counts)):
    o=al.copy();o.data=al.data.copy();o.name=n;o.data.name=n;bpy.context.scene.collection.objects.link(o)
    bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table();bmesh.ops.delete(bm,geom=[f for f in bm.faces if not a<=f.index<a+c],context='FACES');bm.to_mesh(o.data);bm.free();o.data.transform(T((-i*3,0,0)));a+=c
bpy.data.objects.remove(al)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath='/tmp/art/glb/calling.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_tangents=True)
