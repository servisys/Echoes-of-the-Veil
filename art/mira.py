from pose import *
import sys
V=Vector
reset();random.seed(2);fast='fast' in sys.argv
arm,body=load('long-hair.glb',['garment_sh'],wear=['garment_female'])
skn=mat('skin',(.50,.30,.215),(.56,.35,.26),.55,0,grain=170,bump=.08,wear=.1,dirt=(.20,.08,.055))
gown=mat('gown',(.022,.040,.036),(.06,.09,.08),.93,0,grain=150,weave=95,bump=.6,wear=.3)
wool=mat('shawl',(.115,.082,.052),(.22,.17,.11),1.,0,grain=130,weave=60,bump=.9,wear=.3)
leather=mat('leather',(.032,.017,.01),(.12,.07,.04),.72,0,grain=120,bump=.5)
brass=mat('brass',(.36,.22,.085),(.85,.62,.3),.4,1.,grain=70)
P=[];pel=arm.data.bones['pelvis'].head_local.z;ub=arm.data.bones['upperarm_l'].head_local;nk=arm.data.bones['neck_01'].head_local;hd=arm.data.bones['Head'].head_local
print('INFO:x',pel,ub[:],nk[:],hd[:])
hand=lambda d:any(b.startswith(('hand','index','middle','ring','pinky','thumb')) for b in d)
P.append(shell(body,'skin',lambda c,d:(d&{'Head','neck_01'}!=set() and c.z>nk.z-.03) or hand(d),0,0,skn))
P.append(shell(body,'bodice',lambda c,d:pel-.05<c.z<nk.z+.0 and not hand(d) and not any(b.startswith('lowerarm') for b in d),.012,0,gown,smooth=2))
P.append(shell(body,'fore',lambda c,d:any(b.startswith('lowerarm') for b in d),.016,0,gown,smooth=2))
P.append(shell(body,'shoe',lambda c,d:any(b.startswith(('foot','ball','calf')) for b in d) and c.z<.25,.008,0,leather,smooth=1))
def sleeve(s):
    bm=bmesh.new();rows=[]
    for j in range(7):
        t=j/6;x=ub.x+.13+.42*t;ry=.055+.035*t;rz=.055+.06*t;rows.append([bm.verts.new((s*x,ub.y+ry*math.cos(a),ub.z-.035*t*t*1.6+rz*math.sin(a)*(1 if math.sin(a)>0 else 1+.7*t))) for a in[k*math.tau/16 for k in range(16)]])
    for a,b in zip(rows,rows[1:]):
        for i in range(16):bm.faces.new((a[i],a[(i+1)%16],b[(i+1)%16],b[i]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('sl');bm.to_mesh(me);bm.free();me.materials.append(gown);o=link(me,'sl');mods(o,('SOLIDIFY',dict(thickness=.005,offset=0)))
    k='_l' if s>0 else '_r';u=o.vertex_groups.new(name='upperarm'+k);l=o.vertex_groups.new(name='lowerarm'+k);el=arm.data.bones['lowerarm_l'].head_local.x
    for v in o.data.vertices:
        w=max(0,min(1,(abs(v.co.x)-el+.05)/.1));l.add([v.index],w,'REPLACE');u.add([v.index],1-w,'REPLACE')
    for p in o.data.polygons:p.use_smooth=True
    return o
P+=[sleeve(1),sleeve(-1)]
# long skirt with deep folds
bm=bmesh.new();rows=[];n=64
for j in range(17):
    t=j/16;row=[]
    for i in range(n):
        a=i*math.tau/n;f=math.sin(a*11+math.sin(a*3)*1.4)*(.004+.022*t);r=.155+.03*math.sin(min(1,t*3)*math.pi/2)+.115*t**1.2+f
        row.append(bm.verts.new((r*math.sin(a),-.86*r*math.cos(a)+.005,pel+.10-(pel+.07)*t+(.012*noise.noise(V((a*4,1,1))) if j==16 else 0))))
    rows.append(row)
for a,b in zip(rows,rows[1:]):
    for i in range(n):bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('skirt');bm.to_mesh(me);bm.free();me.materials.append(gown);o=link(me,'skirt');mods(o,('SOLIDIFY',dict(thickness=.005,offset=0)))
g={k:o.vertex_groups.new(name=k) for k in('spine_01','pelvis','thigh_l','thigh_r')}
for v in o.data.vertices:
    t=max(0,min(1,(pel+.1-v.co.z)/(pel+.07)));w=min(.45,t*.6);sd=.5+.5*max(-1,min(1,v.co.x/.16));g['pelvis'].add([v.index],1-w,'REPLACE');g['thigh_l'].add([v.index],w*sd,'REPLACE');g['thigh_r'].add([v.index],w*(1-sd),'REPLACE')
for p in o.data.polygons:p.use_smooth=True
P.append(o)
P.append(rigid(loft('belt',[(pel+.055,.163,.142,0,.005),(pel+.075,.166,.145,0,.005),(pel+.10,.161,.14,0,.005)],leather,thick=.006),pelvis=.6,spine_01=.4))
P.append(rigid(loft('ring',[(-.004,.026,.026,0,0),(.005,.028,.028,0,0),(.009,.014,.014,0,0)],brass,count=12,place=Matrix.Translation((0,-.146,pel+.077))@Matrix.Rotation(math.pi/2,4,'X')),pelvis=.6,spine_01=.4))
P.append(rigid(loft('strap',[(pel-.36,.017,.004,.035,-.185),(pel-.1,.017,.004,.028,-.178),(pel+.07,.016,.004,.012,-.156)],leather,count=8,thick=0),pelvis=.75,thigh_l=.25))
# shawl draped over the shoulders with a fringed edge
bm=bmesh.new();rows=[];n=60;top=nk.z+.012
for j in range(12):
    t=j/11;row=[]
    for i in range(n):
        a=i*math.tau/n;f=math.sin(a*13+t*2)*.008*t;rx=.072+.155*math.sin(min(1,t*1.25)*math.pi/2)+f;ry=.068+.095*math.sin(min(1,t*1.3)*math.pi/2)+f;front=max(0,-math.cos(a)*-1)
        z=top-.03*t-.20*t**1.7-.07*t*abs(math.cos(a))**3+(random.uniform(-.018,.006) if j==11 else 0)
        row.append(bm.verts.new((rx*math.sin(a),nk.y+.012-ry*math.cos(a),z)))
    rows.append(row)
for a,b in zip(rows,rows[1:]):
    for i in range(n):bm.faces.new((a[i],b[i],b[(i+1)%n],a[(i+1)%n]))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('shawl');bm.to_mesh(me);bm.free();me.materials.append(wool);o=link(me,'shawl');mods(o,('SOLIDIFY',dict(thickness=.01,offset=0)))
g={k:o.vertex_groups.new(name=k) for k in('spine_03','upperarm_l','upperarm_r')}
for v in o.data.vertices:
    w=max(0,min(.55,(abs(v.co.x)-.13)/.12));g['spine_03'].add([v.index],1-w,'REPLACE');g['upperarm_l' if v.co.x>0 else 'upperarm_r'].add([v.index],w,'REPLACE')
for p in o.data.polygons:p.use_smooth=True
P.append(o)
P.append(rigid(loft('brooch',[(-.004,.02,.024,0,0),(.004,.022,.026,0,0),(.01,.008,.01,0,0)],brass,count=10,place=Matrix.Translation((0,nk.y-.118,nk.z-.075))@Matrix.Rotation(math.radians(70),4,'X')),spine_03=1.))
mira=join(P,'Mira');bpy.data.objects.remove(body)
nn=sum(len(p.vertices)-2 for p in mira.data.polygons);print('TRIS',nn)
if not fast:bake(mira,'/tmp/art/out/mira',2048,10)
skin(mira,arm)
arm.animation_data and setattr(arm.animation_data,'action',None)
r=Rig(arm);bpy.context.scene.render.fps=30
r.take(UAL,{'Idle_Loop':'Idle'},grip=False)
S=dict(pel=(0,.0,-.012),spine=(1,0,0),R=(-.10,-.24,1.0),RE=(-.8,.35,-.4),blade=(.9,-.2,.5),L=(.09,-.26,.985),LE=(.8,.35,-.4),lpalm=(-.5,.6,-.3),RF=(-.10,.05),LF=(.10,.03),open_l=.35)
r.clip('Wait',[(0,S),(30,dict(pel=(.008,0,-.015),spine=(2.5,3,0),head=(-2,8,2))),(62,dict(pel=(-.006,0,-.013),spine=(1,-2,0),head=(2,-7,-1))),(90,dict(S,head=(0,0,0)))])
r.clip('Greet',[(0,S),(10,dict(spine=(0,-6,0),head=(3,4,0),R=(-.34,-.30,1.42),RE=(-.7,.2,-.7),blade=(.75,.1,.4))),(16,dict(R=(-.40,-.28,1.46),head=(5,6,3))),(22,dict(R=(-.31,-.30,1.45))),(28,dict(R=(-.39,-.28,1.46))),(42,dict(S,head=(0,0,0)))])
r.clip('Talk',[(0,S),(12,dict(spine=(3,5,0),head=(3,-4,0),L=(.28,-.38,1.14),lpalm=(0,-.3,1))),(26,dict(spine=(1,-3,0),head=(-3,5,2),L=(.30,-.36,1.10),R=(-.22,-.34,1.10))),(40,dict(head=(4,0,-2),L=(.24,-.36,1.16),R=(-.26,-.36,1.13))),(60,dict(S,head=(0,0,0)))])
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/mira.blend')
