from kit import *
reset();random.seed(4)
arm,body=load('clothed-casual.glb',['garment_sh','hair','brows','eyes'],wear=['garment_male'])
steel=mat('steel',(.13,.14,.155),(.62,.6,.56),.42,1.,grain=45,spots=(.1,.055,.03),wear=.8)
dark=mat('dark',(.055,.058,.066),(.42,.38,.33),.5,1.,grain=60,wear=.7)
brass=mat('brass',(.36,.22,.085),(.85,.62,.3),.4,1.,grain=70,wear=.8)
leather=mat('leather',(.032,.017,.01),(.12,.07,.04),.72,0,grain=120,bump=.5,wear=.5)
quilt=mat('quilt',(.045,.036,.034),(.12,.09,.08),.92,0,grain=160,weave=70,bump=.6,wear=.2)
wool=mat('wool',(.075,.008,.009),(.16,.03,.025),.95,0,grain=140,weave=90,bump=.7,wear=.3)
fur=mat('fur',(.03,.022,.017),(.12,.09,.07),1.,0,grain=220,bump=1.,wear=.3)
P=[]
A={'upperarm_l','upperarm_r','lowerarm_l','lowerarm_r','hand_l','hand_r'}
arms=lambda d:any(b.startswith(('upperarm','lowerarm','hand','index','middle','ring','pinky','thumb')) for b in d)
# padded under-layer, everything below the jaw
P.append(shell(body,'under',lambda c,d:c.z<1.5 and not(d<={'Head'}) and not any(b.startswith(('foot','ball','hand','index','middle','ring','pinky','thumb')) for b in d),.007,0,quilt))
P.append(shell(body,'gloves',lambda c,d:any(b.startswith(('hand','index','middle','ring','pinky','thumb')) for b in d) ,.005,0,leather))
P.append(shell(body,'boots',lambda c,d:any(b.startswith(('foot','ball')) for b in d) or (any(b.startswith('calf') for b in d) and c.z<.3),lambda p:.012,.004,leather,smooth=3))
# cuirass
cu=shell(body,'cuirass',lambda c,d:1.06<c.z<1.43 and abs(c.x)<.165 and not (d<={'upperarm_l'} or d<={'upperarm_r'}) and not(c.z>1.36 and abs(c.x)<.075),lambda p:.026+.016*max(0,1-abs(p.x)/.11)*(1 if p.y<0 else .3),.007,steel,smooth=5)
P.append(cu)
# belly lames and belt
for i,(z,r) in enumerate([(1.075,.178),(1.035,.182),(.995,.19)]):
    P.append(rigid(loft('lame%d'%i,[(z-.035,r+.012,r*.82+.012,0,-.005),(z,r+.004,r*.82+.004,0,-.005),(z+.03,r-.008,r*.82-.006,0,-.01)],dark,thick=.005),spine_01=.6,pelvis=.4))
P.append(rigid(loft('belt',[(.955,.196,.165,0,0),(.965,.2,.169,0,0),(1.,.196,.165,0,0),(1.01,.19,.16,0,0)],leather,thick=.007),pelvis=1.))
bk=loft('buckle',[(-.004,.04,.05,0,0),(.004,.044,.055,0,0),(.010,.03,.038,0,0),(.014,.004,.004,0,0)],brass,count=6,place=Matrix.Translation((0,-.178,.982))@Matrix.Rotation(math.radians(90),4,'X'));P.append(rigid(bk,pelvis=1.))
# pleated war skirt, split at front and back
def skirt(name,a0,a1,z0,z1,r0,r1,mt,side,flare=1):
    bm=bmesh.new();rows=[];n=26;m=12
    for j in range(m+1):
        t=j/m;row=[]
        for i in range(n+1):
            u=i/n;a=a0+(a1-a0)*u;f=math.sin(u*math.pi*9+t)*.012*t
            r=r0+(r1-r0)*t+f
            z=z0+(z1-z0)*t+(t**5)*.05*noise.noise(Vector((u*9,side,3)))*1.6
            row.append(bm.verts.new((r*math.sin(a),-r*.86*math.cos(a)+.01,z)))
        rows.append(row)
    for a,b in zip(rows,rows[1:]):
        for i in range(n):bm.faces.new((a[i],b[i],b[i+1],a[i+1]))
    me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,name)
    mods(o,('SOLIDIFY',dict(thickness=.006,offset=0)))
    th='thigh_l' if side>0 else 'thigh_r';g=o.vertex_groups.new(name='pelvis');h=o.vertex_groups.new(name=th);k=o.vertex_groups.new(name='calf_l' if side>0 else 'calf_r')
    for v in o.data.vertices:
        t=max(0,min(1,(z0-v.co.z)/(z0-z1)));w=min(.86,t*1.5);kn=max(0,t-.8)*1.2
        g.add([v.index],1-w,'REPLACE');h.add([v.index],w-kn if w>kn else 0,'REPLACE');k.add([v.index],kn,'REPLACE')
    for p in o.data.polygons:p.use_smooth=True
    return o
for s in (1,-1):
    P.append(skirt('skirt%d'%s,s*.1,s*(math.pi-.03),.965,.42,.186,.262,wool,s))
    P.append(skirt('flap%d'%s,s*.2,s*1.0,.965,.66,.2,.262,leather,s))
# mirrored limbs
L=[]
def limb(o):L.append(o);return o
T=Matrix.Translation;R=lambda d,a:Matrix.Rotation(math.radians(d),4,a)
# tasset plates on the thigh
for i in range(3):
    limb(rigid(loft('tas%d'%i,[(.83-.07*i,.142+.012*i,.17+.012*i,.10,.0),(.87-.07*i,.137+.012*i,.165+.012*i,.10,.0),(.925-.07*i,.118+.012*i,.15+.012*i,.10,.0)],steel if i%2==0 else dark,count=14,arc=(.35,2.1),thick=.006),thigh_l=.7,pelvis=.3))
# greave, knee, sabaton
limb(shell(body,'greave',lambda c,d:d<={'calf_l'} and .13<c.z<.45,lambda p:.02+(.01 if p.y<-.01 else 0),.005,steel,smooth=3))
limb(rigid(loft('knee',[(.44,.07,.085,.108,.0),(.475,.082,.108,.108,.0),(.51,.085,.118,.108,.0),(.545,.078,.1,.108,.0),(.575,.066,.078,.108,.0)],steel,count=16,arc=(-1.5,1.5)),calf_l=.5,thigh_l=.5))
limb(rigid(loft('wing',[(-.05,.05,.05,0,0),(0,.058,.058,0,0),(.016,.03,.03,0,0),(.024,.003,.003,0,0)],brass,count=10,place=T((.193,0,.51))@R(90,'Y')@Matrix.Scale(.8,4)),calf_l=.5,thigh_l=.5))
for i in range(4):
    limb(rigid(loft('sab%d'%i,[(-.03,.058-.004*i,.05-.006*i,0,0),(.022,.055-.004*i,.047-.006*i,0,0)],steel,count=14,arc=(-1.55,1.55),place=T((.115+.004*i,.012-.043*i,.045-.006*i))@R(90,'X')@R(180,'Z')),foot_l=1. if i<2 else .4,**({} if i<2 else {'ball_l':.6})))
# arm harness. Arms run along +X, so lofts are turned to that axis.
AX=lambda x,y=-.012,z=1.384:T((x,y,z))@R(90,'Y')@R(90,'Z')
limb(shell(body,'rere',lambda c,d:d<={'upperarm_l'} and .27<c.x<.40,.017,.005,dark,smooth=2))
limb(shell(body,'vamb',lambda c,d:d<={'lowerarm_l'} and .47<c.x<.69,lambda p:.013+.014*max(0,1-abs(p.x-.49)/.12),.005,steel,smooth=2))
limb(rigid(loft('elbow',[(-.055,.055,.055,0,0),(-.02,.07,.07,0,0),(.01,.074,.074,0,0),(.05,.058,.058,0,0)],steel,count=16,place=AX(.438)),upperarm_l=.5,lowerarm_l=.5))
limb(rigid(loft('cuff',[(-.03,.047,.04,0,0),(.015,.062,.052,0,0),(.03,.066,.056,0,0)],brass,count=18,place=AX(.70)@R(180,'X')),lowerarm_l=1.))
# back-of-hand plates
for i in range(3):
    limb(rigid(loft('gaunt%d'%i,[(-.02,.047-.003*i,.02,0,0),(.016,.045-.003*i,.017,0,0)],steel,count=10,arc=(1.4,4.9),thick=.004,place=AX(.735+.028*i,-.012,1.386)),hand_l=1.))
# pauldron: five overlapping lames with a brass rim and a raised haute-piece
for i in range(5):
    x=.158+.036*i;r=.118-.007*i
    limb(rigid(loft('paul%d'%i,[(-.034,r*.8,r*.74,0,0),(-.01,r*.98,r*.92,0,0),(.026,r*1.06,r,0,0)],dark if i%2 else steel,count=24,arc=(math.pi*.36,math.pi*1.64),thick=.006,place=AX(x,-.012,1.388-.006*i)),clavicle_l=max(0,.75-.2*i),upperarm_l=min(1,.25+.2*i)))
limb(rigid(loft('rim',[(-.006,.09*1.12,.086*1.1,0,0),(.006,.09*1.14,.086*1.12,0,0)],brass,count=24,arc=(math.pi*.36,math.pi*1.64),thick=.007,place=AX(.334,-.012,1.364)),upperarm_l=1.))
limb(rigid(loft('haute',[(0,.12,.125,0,0),(.045,.135,.14,0,0),(.09,.13,.137,0,0)],steel,count=16,arc=(.75,2.35),thick=.006,place=T((.075,-.012,1.425))),clavicle_l=.8,spine_03=.2))
for o in L:P+= [o,mirror(o)]
# fur mantle: overlapping tufts round the shoulders
bm=bmesh.new()
for k in range(620):
    a=random.uniform(0,math.tau);t=random.random();rx=.115+.115*t;ry=.095+.075*t
    c=Vector((rx*math.sin(a),-.01-ry*math.cos(a),1.505-.075*t));out=Vector((math.sin(a),-math.cos(a),-.35-.9*t)).normalized()
    side=out.cross(Vector((0,0,1))).normalized();l=random.uniform(.045,.085);w=random.uniform(.007,.013)
    q=[c-side*w,c+side*w,c+out*l*.6+side*w*.7+Vector((0,0,.012)),c+out*l*.6-side*w*.7+Vector((0,0,.012))];tip=c+out*l
    vs=[bm.verts.new(p) for p in q]+[bm.verts.new(tip)]
    bm.faces.new(vs[:4]);bm.faces.new((vs[3],vs[2],vs[4]))
me=bpy.data.meshes.new('fur');bm.to_mesh(me);bm.free();me.materials.append(fur);P.append(rigid(link(me,'fur'),spine_03=.9,neck_01=.1))
P.append(rigid(loft('collar',[(1.40,.2,.165,0,-.01),(1.45,.19,.15,0,-.012),(1.5,.135,.12,0,-.015),(1.53,.1,.1,0,-.02)],fur,thick=0),spine_03=.9,neck_01=.1))
# helm: skull, brow, cheek plates leaving a T-shaped opening over a black liner
H=lambda *r:[(z,rx,ry,0,cy) for z,rx,ry,cy in r]
hy=-.035
P.append(rigid(loft('liner',H((1.50,.068,.08,hy),(1.56,.078,.093,hy),(1.64,.084,.103,hy),(1.7,.08,.1,hy)),mat('void',(.004,.004,.005),(.006,.006,.006),1.,0,wear=0),thick=0),Head=1.))
P.append(rigid(loft('skull',H((1.655,.098,.121,hy),(1.70,.099,.122,hy),(1.745,.09,.112,hy),(1.785,.067,.086,hy+.004),(1.812,.036,.048,hy+.01),(1.822,.004,.005,hy+.012)),steel,count=36,thick=.006),Head=1.))
P.append(rigid(loft('brow',H((1.643,.102,.127,hy),(1.655,.107,.133,hy),(1.668,.104,.129,hy)),brass,count=36,thick=.006),Head=1.))
for s in (1,-1):
    P.append(rigid(loft('cheek%d'%s,H((1.50,.076,.098,hy-.006),(1.525,.086,.116,hy-.008),(1.57,.093,.123,hy),(1.60,.096,.123,hy),(1.655,.099,.122,hy)),steel,count=20,arc=(s*.17,s*math.pi),thick=.006),Head=1.))
for s in (1,-1): # cut the eye openings by laying a dark almond over the plate gap
    o=loft('eye%d'%s,[(-.012,.03,.009,0,0),(.0,.034,.011,0,0),(.006,.028,.007,0,0),(.007,.002,.001,0,0)],bpy.data.materials['void'],count=14,thick=0,place=T((s*.038,hy-.112,1.622))@R(s*17,'Z')@R(90,'X')@R(0,'Z'),bevel=0);P.append(rigid(o,Head=1.))
P.append(rigid(loft('nasal',[(1.545,.007,.006,0,hy-.127),(1.6,.011,.01,0,hy-.133),(1.665,.014,.012,0,hy-.131)],brass,count=8,thick=0),Head=1.))
# crest ridge
bm=bmesh.new();pr=None
for i in range(15):
    a=math.radians(-28+i*14);cy=hy+.006;c=Vector((0,cy-.128*math.cos(a),1.69+.137*max(0,math.sin(a)) if a>0 else 1.69+.1*math.sin(a)));n=Vector((0,-math.cos(a),math.sin(a)))
    h=.018+.012*math.sin(math.pi*i/14);r=[bm.verts.new(c+Vector((x,0,0))+n*y) for x,y in((-.009,-.01),(-.004,h),(.004,h),(.009,-.01))]
    if pr:
        for k in range(3):bm.faces.new((pr[k],pr[k+1],r[k+1],r[k]))
    pr=r
bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
me=bpy.data.meshes.new('crest');bm.to_mesh(me);bm.free();me.materials.append(brass);P.append(rigid(link(me,'crest'),Head=1.))
SLOT=dict(greave='Boots',knee='Boots',wing='Boots',sab='Boots',tas='Boots',vamb='Arms',elbow='Arms',cuff='Arms',gaunt='Arms',rere='Arms',paul='Shoulders',rim='Shoulders',haute='Shoulders',fur='Mantle',collar='Mantle')
for o in P:
    k=next((v for n,v in SLOT.items() if o.name.startswith(n)),None)
    if k:
        for i,m in enumerate(o.data.materials):
            q=m.name+'#'+k
            if q not in bpy.data.materials:c=m.copy();c.name=q
            o.data.materials[i]=bpy.data.materials[q]
hero=join(P,'Hero')
n=sum(len(p.vertices)-2 for p in hero.data.polygons);print('TRIS full',n)
mods(hero,('DECIMATE',dict(ratio=min(1,30000/n))));bpy.data.objects.remove(body)
print('TRIS',sum(len(p.vertices)-2 for p in hero.data.polygons))
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/hero_tag.blend')
