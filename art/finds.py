# Loot found in the field: weapons, helms and chest ornaments. Everything is
# baked into one texture set and exported piece by piece.
from kit import *
import mathutils
bpy.ops.wm.open_mainfile(filepath='/tmp/art/hero.blend')
core=bpy.data.objects['Hero'];tree=mathutils.bvhtree.BVHTree.FromPolygons([v.co for v in core.data.vertices],[p.vertices[:] for p in core.data.polygons])
def on(x,z,lift=.004,back=False):
    s=1 if back else -1
    h=tree.ray_cast(Vector((x,s,z)),Vector((0,-s,0)));return Vector((x,(h[0].y if h[0] else .14*s)+s*lift,z))
grid={}
for s in(0,1):
    for i in range(-24,25):
        for j in range(60):grid[(s,i,j)]=on(i*.01,1.0+j*.01,.0,bool(s))
def at(x,z,lift=.004,back=False):
    p=grid[(int(back),max(-24,min(24,round(x*100))),max(0,min(59,round((z-1)*100))))];return Vector((x,p.y+(lift if back else -lift),z))
reset();random.seed(9)
steel=mat('steel',(.13,.14,.155),(.66,.64,.6),.36,1.,grain=60,spots=(.1,.055,.03),wear=.9)
black=mat('black',(.028,.027,.032),(.34,.3,.29),.4,1.,grain=60,wear=.8)
brass=mat('brass',(.36,.22,.085),(.85,.62,.3),.4,1.,grain=70,wear=.8)
wood=mat('wood',(.07,.036,.018),(.22,.14,.08),.75,0,grain=90,bump=.8,wear=.7)
leather=mat('leather',(.045,.024,.013),(.15,.09,.05),.74,0,grain=120,bump=.5,wear=.6)
cloth=mat('cloth',(.05,.045,.038),(.13,.11,.09),.95,0,grain=140,weave=70,bump=.7,wear=.3)
bone=mat('bone',(.42,.36,.26),(.72,.66,.53),.62,0,grain=50,bump=.5,wear=.7,spots=(.2,.13,.07))
ice=mat('ice',(.10,.22,.32),(.5,.75,.9),.15,.2,grain=20,wear=.9)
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
    """A flat blade in the YZ plane: thin along the outline, thick inside."""
    bm=bmesh.new();c=Vector((0,*centre));o=[bm.verts.new((0,y,z)) for y,z in outline];F=[]
    for s in(1,-1):
        r=[bm.verts.new(c+(v.co-c)*inset+Vector((s*t,0,0))) for v in o]
        for i in range(len(o)):j=(i+1)%len(o);bm.faces.new((o[i],o[j],r[j],r[i]))
        bm.faces.new(r)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('edge');bm.to_mesh(me);bm.free();me.materials.append(mt);return link(me,'edge')
def ribbon(rows,mt):
    """rows: (y centre, half width, z, half thickness) for a two-edged blade."""
    bm=bmesh.new();q=[]
    for y,w,z,t in rows:q.append([bm.verts.new(p) for p in((0,y-w,z),(t,y-w*.3,z),(t*.55,y,z),(t,y+w*.3,z),(0,y+w,z),(-t,y+w*.3,z),(-t*.55,y,z),(-t,y-w*.3,z))])
    for a,b in zip(q,q[1:]):
        for i in range(8):bm.faces.new((a[i],a[(i+1)%8],b[(i+1)%8],b[i]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('ribbon');bm.to_mesh(me);bm.free();me.materials.append(mt);return link(me,'ribbon')
def grip(a,b,r=.0135):return loft('grip',[(a+(b-a)*i/13,r+.002*(i%2),r*1.2+.002*(i%2),0,0) for i in range(14)],leather,count=10,thick=0)
def knob(z,r,mt=brass):return loft('knob',[(z-r*1.1,.003,.003,0,0),(z-r*.8,r*.7,r*.8,0,0),(z,r,r*1.15,0,0),(z+r*.8,r*.6,r*.7,0,0)],mt,count=10,thick=0)
F={}
# --- weapons, grip at the origin and blade along +Z
F['Axe']=[loft('s',[(-.22+.05*i,.0135+.002*math.sin(i*2),.0155+.002*math.cos(i*1.7),0,.008*math.sin(i*.35)) for i in range(19)],wood,count=10,thick=0),grip(-.13,.06,.015),
 edge([(.02,.56),(.09,.53),(.20,.45),(.225,.55),(.225,.66),(.20,.77),(.09,.67),(.02,.65)],(.085,.605),.013,steel),
 edge([(-.02,.57),(-.09,.585),(-.115,.605),(-.09,.625),(-.02,.645)],(-.05,.605),.012,steel),
 loft('band',[(.54,.021,.024,0,.004),(.555,.026,.029,0,.004),(.655,.026,.029,0,.004),(.67,.021,.024,0,.004)],black,count=10,thick=0)]
m=[loft('s',[(-.16,.012,.012,0,0),(.5,.0125,.0125,0,0)],steel,count=10,thick=0),grip(-.13,.07),knob(-.165,.02,steel),loft('g',[(.07,.02,.02,0,0),(.085,.03,.03,0,0),(.1,.02,.02,0,0)],brass,count=10,thick=0),
 loft('h',[(.49,.018,.018,0,0),(.52,.035,.035,0,0),(.6,.045,.045,0,0),(.68,.035,.035,0,0),(.71,.018,.018,0,0),(.76,.002,.002,0,0)],black,count=12,thick=0)]
for k in range(7):
    o=edge([(.02,.50),(.06,.54),(.088,.6),(.06,.66),(.02,.70)],(.045,.6),.008,steel);o.data.transform(R(k*360/7,'Z'));m.append(o)
F['Mace']=m
c=[]
for i in range(17):
    t=i/16;c.append((.10*t*t*1.7-.02*t,.019+.017*math.sin(t*math.pi*.78)*(1 if t<.8 else 1) if t<.97 else .001,.06+.86*t-.05*t*t,.0048*(1-.5*t)))
F['Scimitar']=[ribbon(c,steel),grip(-.12,.045),knob(-.145,.021),tube([(0,-.085,.085),(0,-.05,.062),(0,0,.055),(0,.05,.062),(0,.09,.035)],[.006,.009,.013,.009,.006],brass),
 tube([(0,.09,.035),(0,.085,-.03),(0,.055,-.1),(0,.02,-.14)],[.006,.006,.006,.005],brass)]
s=[loft('s',[(-.72+.06*i,.0125+.002*(i%2),.0125+.002*(i%2),0,0) for i in range(28)],black,count=8,thick=0),grip(-.13,.13,.016),knob(-.74,.018),
 loft('n',[(.84,.018,.018,0,0),(.86,.03,.03,0,0),(.89,.022,.022,0,0),(.91,.012,.012,0,0)],brass,count=10,thick=0)]
s.append(tube([(0,.155*math.sin(a),1.04-.155*math.cos(a)) for a in[math.radians(-148+296*i/20) for i in range(21)]],[.004+.017*math.sin(math.pi*i/20) for i in range(21)],brass,10))
for k in(1,-1):s.append(tube([(0,.0,.93),(0,.05*k,.99),(0,.045*k,1.05)],[.008,.006,.002],black))
F['Astral']=s
F['AstralGlow']=[loft('st',[(.965,.001,.001,0,0),(1.0,.026,.026,0,0),(1.045,.032,.032,0,0),(1.09,.02,.02,0,0),(1.13,.001,.001,0,0)],glow,count=6,thick=0)]
Y=lambda z:T((0,0,z))@R(90,'X')
F['Hammer']=[loft('s',[(-.24,.014,.014,0,0),(.1,.0145,.0145,0,0),(.66,.0155,.0155,0,0)],wood,count=10,thick=0),grip(-.15,.09,.0155),knob(-.25,.024),
 loft('h',[(-.15,.052,.058,0,0),(-.14,.066,.073,0,0),(-.105,.066,.073,0,0),(-.09,.052,.058,0,0),(.09,.052,.058,0,0),(.105,.066,.073,0,0),(.14,.066,.073,0,0),(.15,.052,.058,0,0)],black,count=8,thick=0,place=Y(.62)),
 loft('c1',[(-.004,.052,.058,0,0),(0,.0005,.0005,0,0)],black,count=8,thick=0,place=Y(.62)@T((0,0,.153))),loft('c2',[(-.004,.0005,.0005,0,0),(0,.052,.058,0,0)],black,count=8,thick=0,place=Y(.62)@T((0,0,-.149))),
 loft('b1',[(-.018,.058,.064,0,0),(.018,.058,.064,0,0)],brass,count=8,thick=.004,place=Y(.62)),loft('t',[(.67,.02,.02,0,0),(.70,.026,.026,0,0),(.73,.014,.014,0,0),(.79,.001,.001,0,0)],brass,count=8,thick=0)]
F['HammerGlow']=[loft('r%d'%k,[(-.005,.053,.059,0,0),(.005,.053,.059,0,0)],glow,count=8,thick=.004,bevel=0,place=Y(.62)@T((0,0,z))) for k,z in enumerate((-.062,.062))]
c=[]
for i in range(22):
    t=i/21;c.append((.016*math.sin(t*9),.034*(1-t)**.55+.004 if t<.99 else .0006,.07+.98*t,.0075*(1-.6*t)))
h=[ribbon(c,black),grip(-.13,.05),knob(-.165,.022,black)]
for i in range(9):
    t=.1+i*.093;k=1 if i%2 else -1;y=.016*math.sin(t*9)+k*(.034*(1-t)**.55-.004);z=.07+.98*t;h.append(tube([(0,y,z-.012),(0,y+k*.022,z+.018),(0,y+k*.036,z+.058)],[.008,.006,.0006],black,6))
for k in(1,-1):h.append(tube([(0,0,.055),(0,k*.06,.05),(0,k*.11,.085),(0,k*.125,.14)],[.014,.012,.008,.0008],black,8));h.append(tube([(0,k*.05,.05),(0,k*.075,.01),(0,k*.08,-.03)],[.008,.005,.0008],black,6))
F['Thorn']=h
F['ThornGlow']=[tube([(0,.016*math.sin(t*9),.07+.98*t) for t in[.02+.86*i/20 for i in range(21)]],[.0062*(1-.7*i/20) for i in range(21)],glow,6),loft('e',[(-.01,.001,.001,0,0),(0,.016,.018,0,0),(.01,.001,.001,0,0)],glow,count=8,thick=0,place=T((.0,0,.058))@R(90,'Y')@Matrix.Scale(1.6,4,(0,0,1)))]
# --- helms, in the hero's rest pose
hy=-.035;H=lambda *r:[(z,rx,ry,0,cy) for z,rx,ry,cy in r]
liner=lambda:loft('liner',H((1.47,.07,.08,hy),(1.56,.082,.097,hy),(1.64,.088,.107,hy),(1.71,.084,.104,hy),(1.76,.05,.06,hy),(1.775,.002,.002,hy)),void,thick=0)
def eyes(z=1.625,y=-.108,x=.034,s=1.):return [loft('e%d'%k,[(-.004,.015*s,.0055*s,0,0),(.004,.013*s,.0045*s,0,0),(.005,.001,.001,0,0)],glow,count=10,thick=0,bevel=0,place=T((k*x,hy+y,z))@R(k*16,'Z')@R(90,'X')@R(-k*14,'Z')) for k in(1,-1)]
def hood(mt):
    g=.62;o=[liner(),loft('hl',H((1.425,.165,.15,hy+.012),(1.47,.132,.135,hy+.004),(1.53,.118,.13,hy),(1.61,.114,.137,hy),(1.68,.112,.14,hy),(1.725,.106,.137,hy)),mt,count=30,arc=(g,math.tau-g),thick=.008),
     loft('hu',H((1.716,.108,.139,hy),(1.75,.098,.128,hy+.002),(1.79,.075,.105,hy+.012),(1.825,.04,.066,hy+.032),(1.84,.004,.01,hy+.05)),mt,count=36,thick=.008)]
    rim=[Vector((k*r*math.sin(g),hy+c-ry*math.cos(g),z)) for k in(1,) for z,r,ry,c in[(1.425,.17,.155,.012),(1.47,.137,.14,.004),(1.53,.123,.135,0),(1.61,.119,.142,0),(1.68,.117,.145,0),(1.722,.111,.142,0)]]
    top=[Vector((.111*math.sin(a),hy-.146*math.cos(a),1.728+.012*math.cos(a/g*1.57))) for a in[g*(1-i/4) for i in range(1,5)]]
    half=rim+top;o.append(tube(half+[Vector((-p.x,p.y,p.z)) for p in reversed(half[:-1])],[.0095]*(2*len(half)-1),mt,8));return o
F['Hood']=hood(cloth);F['HoodGlow']=eyes(s=.8)
def helm(mt,trim):
    o=[liner(),loft('sk',H((1.655,.099,.122,hy),(1.70,.101,.124,hy),(1.745,.092,.114,hy),(1.785,.068,.088,hy+.004),(1.812,.036,.048,hy+.01),(1.824,.004,.005,hy+.012)),mt,count=36,thick=.006),
     loft('br',H((1.642,.103,.128,hy),(1.656,.109,.136,hy),(1.67,.105,.13,hy)),trim,count=36,thick=.006),
     loft('fc',H((1.475,.085,.10,hy-.004),(1.50,.082,.108,hy-.008),(1.54,.092,.125,hy-.006),(1.585,.099,.129,hy),(1.602,.1,.128,hy)),mt,count=36,thick=.006),
     loft('bk',H((1.59,.099,.126,hy),(1.66,.1,.124,hy)),mt,count=24,arc=(.95,math.tau-.95),thick=.006),
     loft('na',[(1.50,.005,.006,0,hy-.128),(1.56,.012,.012,0,hy-.138),(1.665,.013,.011,0,hy-.134)],trim,count=8,thick=0)];return o
o=helm(steel,brass)
for k in(1,-1):
    P=[(k*(.09+.15*math.sin(t*1.75)),hy+.02-.075*t*t,1.69+.02*math.cos(t*2)+.23*t**1.8) for t in[i/12 for i in range(13)]]
    o.append(tube(P,[.03*(1-t)**.75+.001+.0016*(i%2) for i,t in enumerate([j/12 for j in range(13)])],bone,10))
    o.append(tube([(k*(.092+.02*i),hy+.02,1.695+.0*i) for i in range(2)],[.037,.034],brass,12))
F['Horned']=o;F['HornedGlow']=eyes(z=1.624,y=-.112,s=.8)
o=hood(leather)
fz=lambda a,z,rx,ry:Vector((rx*math.sin(a),hy-.012-ry*math.cos(a),z))
o.append(loft('sk',H((1.585,.071,.112,hy-.012),(1.60,.084,.118,hy-.012),(1.625,.08,.114,hy-.01),(1.655,.088,.124,hy-.012),(1.69,.09,.127,hy-.01),(1.72,.082,.118,hy-.006)),bone,count=20,arc=(-1.1,1.1),thick=.007))
o.append(loft('mx',H((1.535,.046,.104,hy-.012),(1.56,.056,.112,hy-.012),(1.59,.066,.113,hy-.012)),bone,count=14,arc=(-.95,.95),thick=.007))
o.append(loft('jw',H((1.485,.036,.098,hy-.008),(1.505,.05,.106,hy-.01),(1.52,.054,.106,hy-.01)),bone,count=14,arc=(-1.05,1.05),thick=.007))
for k in(1,-1):
    o.append(loft('so',[(-.004,.024,.02,0,0),(.003,.022,.018,0,0),(.0035,.001,.001,0,0)],void,count=14,thick=0,bevel=0,place=T((k*.036,hy-.128,1.632))@R(k*17,'Z')@R(90,'X')))
    o.append(tube([(k*.013,hy-.136,1.628),(k*.036,hy-.134,1.660),(k*.064,hy-.112,1.65)],[.006,.0085,.005],bone))
o.append(tube([(0,hy-.128,1.60),(0,hy-.131,1.578)],[.009,.004],void,6))
for i in range(-4,5):
    for z,s in((1.531,1),(1.523,-1)):o.append(tube([fz(i*.17,z+.008*s,.05,.108),fz(i*.17,z-.006*s,.05,.109)],[.0054,.0035],bone,6))
F['Skull']=o;F['SkullGlow']=[loft('e%d'%k,[(-.002,.008,.008,0,0),(.004,.006,.006,0,0),(.0045,.001,.001,0,0)],glow,count=8,thick=0,bevel=0,place=T((k*.036,hy-.134,1.632))@R(90,'X')) for k in(1,-1)]
o=helm(black,black)
for i in range(11):
    a=i/11*math.tau;l=.12+.075*max(0,math.cos(a))+.02*(i%2);d=Vector((math.sin(a),-math.cos(a),0));b=Vector((0,hy,1.66))+Vector((d.x*.106,d.y*.131,0))
    o.append(tube([b-Vector((0,0,.02)),b+d*.018+Vector((0,0,l*.4)),b+d*.03+Vector((0,0,l*.75)),b+d*.018+Vector((0,0,l))],[.013,.0115,.007,.0006],black,7))
for s0 in(0,2.1,4.2):o.append(tube([(.112*math.sin(a),hy-.139*math.cos(a),1.662+.013*math.sin(a*3+s0)) for a in[j/40*math.tau for j in range(41)]],[.0062]*41,brass if s0==0 else black,6))
F['Crown']=o;F['CrownGlow']=eyes(z=1.622,y=-.112,s=1.05)
# --- chest ornaments that ride on the cuirass
o=[]
for s in(1,-1):
    f=[at(s*(.15-.3*i/14),1.42-.36*i/14,.012) for i in range(15)] if s>0 else [at(-(.13-.12*i/6),1.40-.10*i/6,.011) for i in range(7)]
    o.append(tube(f,[.013]*len(f),leather,8))
b=[at(-.15+.3*i/14,1.06+.36*i/14,.012,True) for i in range(15)];o.append(tube(b,[.013]*15,leather,8))
for i in(4,7,10):p=at(.15-.3*i/14,1.42-.36*i/14,.03);o.append(loft('p',[(-.032,.022,.018,0,0),(-.02,.028,.022,0,0),(.02,.027,.021,0,0),(.034,.02,.014,0,0)],leather,count=8,thick=0,place=T(p)@R(40,'Y')))
F['Strap']=o
o=[tube([at(0,1.09+.03*i,.013) for i in range(10)],[.011+.004*(i%2) for i in range(10)],bone,8)]
for j in range(5):
    z=1.35-.052*j
    for k in(1,-1):
        w=.155-.012*abs(j-1);P=[at(k*(.012+w*t),z-.035*math.sin(t*2.4)+.012*t,.014-.004*t) for t in[i/9 for i in range(10)]];o.append(tube(P,[.0105-.0045*i/9 for i in range(10)],bone,7))
for j in range(6):
    p=at(0,1.10+.055*j,.012,True);o.append(tube([p,p+Vector((0,.035,.012)),p+Vector((0,.06,.035))],[.013,.009,.001],bone,6))
F['Ribs']=o
o=[]
for i in range(15):
    k=1 if i%2 else -1;x=k*random.uniform(.02,.14);p=at(x,random.uniform(1.27,1.40),-.004,True);d=Vector((x*2.2,.62,random.uniform(.6,1.2))).normalized();l=random.uniform(.09,.2);r=random.uniform(.013,.024)
    o.append(tube([p,p+d*l*.25,p+d*l*.75,p+d*l],[r*.8,r,r*.75,.001],ice,5))
for k in(1,-1):
    for i in range(4):p=at(k*(.05+.03*i),1.40-.012*i,.0);d=Vector((k*.4,-.5,.8)).normalized();l=.06+.015*(i%2);o.append(tube([p,p+d*l*.3,p+d*l*.8,p+d*l],[.009,.012,.009,.001],ice,5))
F['Frost']=o
o=[]
for j in range(4):
    for k in(1,-1):p=at(k*(.045+.02*j),1.18+.065*j,.0,True);d=Vector((k*.35,.8,.55)).normalized();l=.11+.02*j;o.append(tube([p,p+d*l*.5,p+d*l+Vector((0,0,.03))],[.018,.012,.001],black,7))
for k in(1,-1):
    P=[at(k*(.02+.13*t),1.13+.25*t**1.4,.013) for t in[i/9 for i in range(10)]];o.append(tube(P,[.011]*10,black,6))
    P=[at(k*(.02+.11*t),1.10+.12*t**1.4,.013) for t in[i/9 for i in range(10)]];o.append(tube(P,[.009]*10,black,6))
F['Ember']=o
G=[]
for k in(1,-1):
    G.append(tube([at(k*(.016+.12*t),1.115+.19*t**1.4,.007) for t in[i/9 for i in range(10)]],[.0075*(1-.5*i/9) for i in range(10)],glow,6))
G.append(tube([at(0,1.08+.02*i,.009) for i in range(9)],[.002+.009*math.sin(math.pi*i/8) for i in range(9)],glow,6))
F['EmberGlow']=G
import json
names=[n for n in F if not n.endswith('Glow')];counts=[]
for i,n in enumerate(names):
    o=join(F[n],n);mods(o,('TRIANGULATE',{}));o.data.transform(T((i*3,0,0)));counts.append(len(o.data.polygons));F[n]=o
for n in F:
    if n.endswith('Glow'):F[n]=mods(join(F[n],n),('TRIANGULATE',{}))
al=join([F[n] for n in names],'Finds');print('INFO:x',sum(len(p.vertices)-2 for p in al.data.polygons),counts)
bake(al,'/tmp/art/out/finds',1024,10,margin=.003)
a=0
for i,(n,c) in enumerate(zip(names,counts)):
    o=al.copy();o.data=al.data.copy();o.name=n;o.data.name=n;bpy.context.scene.collection.objects.link(o)
    bm=bmesh.new();bm.from_mesh(o.data);bm.faces.ensure_lookup_table();bmesh.ops.delete(bm,geom=[f for f in bm.faces if not a<=f.index<a+c],context='FACES');bm.to_mesh(o.data);bm.free();o.data.transform(T((-i*3,0,0)));a+=c
bpy.data.objects.remove(al)
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/finds.blend')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath='/tmp/art/glb/finds.glb',use_selection=True,export_image_format='NONE',export_animations=False,export_tangents=True)
