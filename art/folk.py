# The men of the valley. python folk.py smith|ferry
import sys
from forge import *
from pose import *
who=sys.argv[1];reset();random.seed(6);P=[];G=[]
def limbs(d):return any(b.startswith(('hand','index','middle','ring','pinky','thumb')) for b in d)
skn=mat('skin',(.46,.27,.19) if who=='ferry' else (.42,.235,.16),(.54,.33,.24),.55,0,grain=150,bump=.12,wear=.12,dirt=(.18,.075,.05),spots=(.36,.18,.13) if who=='smith' else None)
linen=mat('linen',(.17,.14,.105),(.30,.26,.2),.95,0,grain=150,weave=95,bump=.6,wear=.3,spots=(.10,.08,.06));wool=mat('wool',(.034,.046,.060),(.10,.12,.14),.95,0,grain=140,weave=75,bump=.7,wear=.35)
dark=mat('dark',(.040,.032,.028),(.11,.09,.075),.95,0,grain=140,weave=80,bump=.6,wear=.3);hide=mat('hide',(.075,.038,.021),(.22,.13,.08),.76,0,grain=70,bump=.8,wear=.7,spots=(.03,.016,.01))
leather=mat('leather',(.032,.018,.011),(.13,.08,.05),.72,0,grain=120,bump=.5,wear=.6);iron=mat('iron',(.10,.10,.105),(.55,.53,.5),.45,1.,grain=60,wear=.9);brass=mat('brass',(.36,.22,.085),(.85,.62,.3),.4,1.,grain=70)
beard=mat('beard',(.055,.040,.030) if who=='ferry' else (.115,.095,.080),(.16,.12,.09) if who=='ferry' else (.32,.29,.26),.8,0,grain=240,bump=.8,wear=.6);rope=mat('rope',(.20,.15,.085),(.36,.29,.18),.95,0,grain=120,bump=.9)
arm,body=load('clothed-casual.glb',['garment_sh'],wear=['garment_male'])
big=.018 if who=='smith' else 0
P.append(shell(body,'skin',lambda c,d:(d&{'Head','neck_01'}!=set() and c.z>1.42) or limbs(d) or (who=='smith' and d<={'lowerarm_l','lowerarm_r'}),lambda p:(.010 if abs(p.x)>.42 else 0) if who=='smith' and abs(p.x)<.68 else 0,0,skn))
P.append(shell(body,'breeches',lambda c,d:c.z<1.02 and c.z>.12 and not limbs(d) and abs(c.x)<.3,.018,0,dark,smooth=3))
P.append(shell(body,'boot',lambda c,d:any(b.startswith(('foot','ball','calf')) for b in d) and c.z<.36,.022,.005,leather,smooth=3))
for s in(1,-1):P.append(rigid(loft('bc',[(.34,.072,.085,s*.108,.008),(.355,.078,.092,s*.108,.008),(.385,.072,.085,s*.108,.008)],hide,thick=.005),**{'calf_l' if s>0 else 'calf_r':1.}))
def fuzz(n,place,l,w,mt,b,name):
    bm=bmesh.new()
    for _ in range(n):
        c,out=place();out=out.normalized();side=out.cross(V((random.random()-.5,random.random()-.5,.3))).normalized();L=random.uniform(*l);W=random.uniform(*w)
        vs=[bm.verts.new(c-side*W),bm.verts.new(c+side*W),bm.verts.new(c+out*L*.55+side*W*.8+V((0,-.004,0))),bm.verts.new(c+out*L*.55-side*W*.8+V((0,-.004,0))),bm.verts.new(c+out*L)]
        bm.faces.new(vs[:4]);bm.faces.new((vs[3],vs[2],vs[4]))
    return rigid(raw(name,bm,mt),**b)
import mathutils
tr=mathutils.bvhtree.BVHTree.FromPolygons([v.co for v in body.data.vertices],[p.vertices[:] for p in body.data.polygons])
hd=[v.co for v,k in zip(body.data.vertices,dominant(body)) if k=='Head'];top=max(v.z for v in hd);front=min(v.y for v in hd);print('INFO:x head',top,front,min(v.z for v in hd))
def chin():
    while 1:
        a=random.uniform(-1.35,1.35);u=random.random();z=top-.235+.085*u*(.35+abs(a)/1.35);o=V((math.sin(a),-math.cos(a),0));h=tr.ray_cast(V((0,hy+.02,z))+o*.4,-o)
        if not h[0]:continue
        if abs(a)<.36 and z>top-.205 and z<top-.17:continue
        return h[0]-o*.004,o*.55+V((0,0,-1.25))+V((-h[0].x*2.5,0,0))
P.append(fuzz(900 if who=='smith' else 620,chin,(.05,.12) if who=='smith' else (.018,.035),(.003,.0065),beard,dict(Head=1.),'beard'))
def lip():
    x=random.uniform(-.034,.034);h=tr.ray_cast(V((x,-1,top-.166-.008*random.random())),V((0,1,0)));return h[0]+V((0,.002,0)),V((x*14,-.35,-.75))
P.append(fuzz(120,lip,(.02,.04) if who=='smith' else (.014,.024),(.003,.005),beard,dict(Head=1.),'mous'))
if who=='smith':
    P.append(shell(body,'shirt',lambda c,d:.98<c.z<1.47 and not limbs(d) and abs(c.x)<.42 and not d<={'Head','neck_01'},lambda p:.022+.018*max(0,1-abs(p.z-1.12)/.18)*(1 if p.y<.05 else .4),0,linen,smooth=2))
    for s in(1,-1):
        for i in range(3):P.append(rigid(loft('roll',[(-.018,.062+.004*i,.060+.004*i,0,0),(0,.070+.003*i,.068+.003*i,0,0),(.018,.060+.004*i,.058+.004*i,0,0)],linen,count=20,thick=.004,place=T((s*(.40+.026*i),-.012,1.384))@R(90,'Y')@R(90,'Z')),**{('upperarm_l' if s>0 else 'upperarm_r'):.6,('lowerarm_l' if s>0 else 'lowerarm_r'):.4}))
        P.append(rigid(loft('brace',[(-.05,.048,.046,0,0),(.0,.052,.050,0,0),(.05,.045,.043,0,0)],leather,count=18,thick=.005,place=T((s*.63,-.012,1.384))@R(90,'Y')@R(90,'Z')),**{'lowerarm_l' if s>0 else 'lowerarm_r':1.}))
    P.append(shell(body,'bib',lambda c,d:1.0<c.z<1.39 and c.y<.02 and abs(c.x)<.165-.12*max(0,(c.z-1.26)/.13) and not d<={'upperarm_l'} and not d<={'upperarm_r'},lambda p:.036+.02*max(0,1-abs(p.z-1.12)/.18),.006,hide,smooth=4))
    P.append(robe(1.04,.40,.200,.27,hide,folds=5,depth=.012,rag=.015,arc=(-1.35,1.35),seed=3,n=40,flat=.92))
    for s in(1,-1):P.append(rigid(tube([(s*.075,-.155,1.38),(s*.088,-.10,1.455),(s*.082,.0,1.478),(s*.03,.115,1.40)],[.011,.012,.012,.010],leather,8),spine_03=1.))
    P.append(rigid(loft('belt',[(1.0,.206,.188,0,-.005),(1.02,.214,.196,0,-.005),(1.055,.206,.188,0,-.005)],leather,thick=.007),pelvis=.7,spine_01=.3))
    P.append(rigid(loft('bk',[(-.004,.034,.03,0,0),(.004,.036,.032,0,0),(.009,.022,.018,0,0)],iron,count=8,place=T((0,-.206,1.028))@R(90,'X')),pelvis=.7,spine_01=.3))
    # hammer and tongs on the belt
    P.append(rigid(tube([(.215,-.03,1.03),(.235,-.035,.70)],.012,mat('ash',(.12,.07,.035),(.25,.16,.09),.7,0),8),pelvis=.6,thigh_l=.4))
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1.);o=raw('hh',bm,iron,False);o.data.transform(T((.216,-.03,1.055))@S((.05,.13,.052,1)));mods(o,('BEVEL',dict(width=.007,segments=1)));P.append(rigid(o,pelvis=.7,thigh_l=.3))
    for k in(1,-1):P.append(rigid(tube([(-.222,-.03+.02*k,1.05),(-.232,-.03-.004*k,.93),(-.238,-.03+.03*k,.80),(-.24,-.03+.006*k,.74)],.007,iron,6),pelvis=.7,thigh_r=.3))
else:
    P.append(shell(body,'coat',lambda c,d:.98<c.z<1.48 and not limbs(d) and not d<={'Head','neck_01'},.024,0,wool,smooth=2))
    P.append(shell(body,'cuffs',lambda c,d:d<={'lowerarm_l','lowerarm_r'},.022,0,wool,smooth=2))
    P.append(robe(1.03,.30,.182,.285,wool,folds=9,depth=.022,rag=.03,arc=(.22,math.tau-.22),seed=4,n=64))
    P.append(rigid(loft('belt',[(1.0,.190,.168,0,0),(1.02,.198,.176,0,0),(1.055,.190,.168,0,0)],leather,thick=.007),pelvis=.7,spine_01=.3));P.append(rigid(loft('bk',[(-.004,.026,.026,0,0),(.004,.028,.028,0,0),(.009,.014,.014,0,0)],brass,count=10,place=T((0,-.182,1.028))@R(90,'X')),pelvis=.7,spine_01=.3))
    P.append(cowl(1.51,1.31,.085,.245,dark,rag=.05,folds=9,drop=.03))
    for i in range(3):P.append(rigid(loft('scarf',[(1.445+.024*i,.110-.008*i,.106-.008*i,0,-.012),(1.460+.024*i,.120-.008*i,.114-.008*i,0,-.012),(1.475+.024*i,.108-.008*i,.104-.008*i,0,-.012)],linen,count=30,thick=.004,place=T((0,-.02,0))),neck_01=.6,spine_03=.4))
    # wide felt hat
    zt=top-.062;o=loft('brim',[(zt-.012,.21,.235,0,hy+.0),(zt+.002,.165,.185,0,hy+.002),(zt+.012,.108,.128,0,hy+.004),(zt+.055,.104,.124,0,hy+.006),(zt+.105,.092,.108,0,hy+.01),(zt+.128,.060,.072,0,hy+.012),(zt+.120,.002,.002,0,hy+.012)],dark,count=40,thick=.007)
    for v in o.data.vertices:
        r=math.hypot(v.co.x,v.co.y-hy);
        if r>.13:v.co.z+=(r-.13)*(.30*abs(v.co.x)/r-.08*max(0,-(v.co.y-hy)/r))+.010*noise.noise(v.co*9)
    P.append(rigid(o,Head=1.));P.append(rigid(loft('band',[(zt+.014,.110,.130,0,hy+.004),(zt+.036,.108,.128,0,hy+.005)],leather,count=40,thick=.004),Head=1.))
    # coil of rope across the chest
    for q in range(3):P.append(rigid(tube([(math.sin(a)*(.185+.006*q)*1.02-.0,-(.165+.006*q)*math.cos(a)-.002,1.22+.20*math.sin(a)-.022*q) for a in[i/40*math.tau for i in range(41)]],.0095,rope,6),spine_03=.7,spine_02=.3))
o=join(P,'Body');bpy.data.objects.remove(body);slim(o,20000);bake(o,'/tmp/art/out/'+who,2048,10)
# split so that a dyed coat never tints the face
import numpy as np
im=bpy.data.images[[i.name for i in bpy.data.images if i.name.endswith('_color')][-1]]
skin(o,arm)
for x in list(bpy.data.objects):
    n=x.name.split('.')[0]
    if n in('hair','brows','eyes'):
        for m in x.data.materials:
            for t in m.node_tree.nodes:
                if t.type=='TEX_IMAGE' and t.image and t.outputs[0].links and t.outputs[0].links[0].to_socket.name=='Base Color':t.image.filepath_raw='/tmp/art/out/%s_%s.png'%(who,n);t.image.file_format='PNG';t.image.save()
        if x.data.shape_keys:x.shape_key_clear()
        x.name=n.capitalize()
if who=='ferry':bpy.data.objects.remove(bpy.data.objects['Hair'])
bpy.context.view_layer.update()
arm.animation_data and setattr(arm.animation_data,'action',None)
for a in list(bpy.data.actions):bpy.data.actions.remove(a)
r=Rig(arm);bpy.context.scene.render.fps=30
D=dict(pel=(0,.0,-.012),spine=(1,0,0),R=(-.30,-.16,.92),RE=(-.9,.5,-.3),blade=(0,-1,.2),L=(.30,-.16,.92),LE=(.9,.5,-.3),lpalm=(-1,0,0),RF=(-.13,.04),LF=(.13,.0),open_l=.5)
if who=='smith':D.update(R=(-.255,-.10,1.04),RE=(-1,.35,.1),blade=(.3,-.9,.2),L=(.255,-.10,1.04),LE=(1,.35,.1),lpalm=(-.6,.6,.3),open_l=.8)
r.clip('Wait',[(0,D),(30,dict(pel=(.010,0,-.015),spine=(2.5,3,0),head=(-2,9,2))),(62,dict(pel=(-.008,0,-.013),spine=(1,-2,0),head=(3,-8,-1))),(90,dict(D,head=(0,0,0)))])
r.clip('Greet',[(0,D),(10,dict(spine=(0,-6,0),head=(3,4,0),R=(-.36,-.28,1.40),RE=(-.8,.2,-.7),blade=(.75,.1,.4))),(18,dict(R=(-.40,-.26,1.44),head=(6,6,3))),(28,dict(R=(-.35,-.28,1.42))),(42,dict(D,head=(0,0,0)))])
r.clip('Talk',[(0,D),(12,dict(spine=(3,5,0),head=(3,-4,0),L=(.30,-.38,1.12),LE=(.9,.3,-.5),lpalm=(0,-.3,1))),(26,dict(spine=(1,-3,0),head=(-3,5,2),L=(.32,-.36,1.08),R=(-.26,-.34,1.10),RE=(-.9,.3,-.5))),(40,dict(head=(4,0,-2),L=(.26,-.36,1.14),R=(-.28,-.36,1.13))),(60,dict(D,head=(0,0,0)))])
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/%s.blend'%who)
arm.data.pose_position='REST'
shot('/tmp/art/%s_a.png'%who,cam=(.9,-4.1,1.5),at=(0,0,1.0),res=(560,640))
arm.data.pose_position='POSE';arm.animation_data.action=bpy.data.actions['Wait'];bpy.context.scene.frame_set(0);shot('/tmp/art/%s_b.png'%who,cam=(.9,-2.6,1.6),at=(0,0,1.15),res=(560,640));shot('/tmp/art/%s_c.png'%who,cam=(.25,-1.1,1.68),at=(0,0,1.6),res=(560,640))
