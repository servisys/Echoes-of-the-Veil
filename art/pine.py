from kit import *
import sys
reset();random.seed(9);fast='fast' in sys.argv
arm,body=load('clothed-casual.glb',['garment_sh','hair','brows','eyes'],wear=['garment_male'])
bark=mat('bark',(.055,.038,.026),(.24,.18,.12),.95,0,grain=26,bump=1.,wear=.8,spots=(.03,.045,.014))
rag=mat('rag',(.024,.026,.018),(.08,.08,.055),1.,0,grain=140,weave=70,bump=.7,wear=.2,spots=(.02,.03,.01))
bone=mat('bone',(.33,.27,.18),(.62,.55,.42),.7,0,grain=50,bump=.35,wear=.6,spots=(.12,.08,.045))
moss=mat('needles',(.017,.038,.014),(.06,.10,.035),1.,0,grain=200,bump=1.,wear=.3)
iron=mat('iron',(.10,.085,.075),(.45,.4,.35),.6,1.,grain=40,wear=.8,spots=(.16,.06,.025))
void=mat('void',(.004,.004,.004),(.006,.006,.006),1.,0,wear=0)
P=[];T=Matrix.Translation;R=lambda d,a:Matrix.Rotation(math.radians(d),4,a)
hand=lambda d:any(b.startswith(('hand','index','middle','ring','pinky','thumb')) for b in d)
P.append(shell(body,'under',lambda c,d:c.z<1.5 and not(d<={'Head'}),.006,0,rag))
ridge=lambda k:(lambda p:k+.018*abs(noise.noise(Vector((p.x*34,p.y*34,p.z*7))))+.012*noise.noise(p*9))
P.append(shell(body,'trunk',lambda c,d:1.0<c.z<1.43 and abs(c.x)<.18 and not(d<={'upperarm_l'} or d<={'upperarm_r'}),ridge(.03),.012,bark,smooth=1,subd=1))
P.append(rigid(loft('belt',[(.94,.20,.17,0,0),(.98,.205,.172,0,0),(1.02,.195,.165,0,0)],iron,thick=.008),pelvis=1.))
def slab(name,c,out,up,w,h,mt,b,seed):
    """a splintered slab of bark"""
    out=out.normalized();s=out.cross(up).normalized();up=s.cross(out).normalized();bm=bmesh.new();rows=[]
    for j in range(7):
        t=j/6;ww=w*(1-.55*t**2.2);row=[]
        for i in range(6):
            u=i/5*2-1;jag=(.10*h*noise.noise(Vector((i*2.3,seed,4))) if j in(0,6) else 0)+(h*.16*(1 if i%2 else -.4) if j==6 else 0)
            row.append(bm.verts.new(c+s*u*ww+up*(h*(t-.5)+jag)+out*(.035*(1-u*u)*w/.09+.010*noise.noise(Vector((u*4,t*2,seed*3))))))
        rows.append(row)
    for a,q in zip(rows,rows[1:]):
        for i in range(5):bm.faces.new((a[i],a[i+1],q[i+1],q[i]))
    me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,name);mods(o,('SOLIDIFY',dict(thickness=.014,offset=0)))
    return rigid(o,**b)
V=Vector
for s,k in((1,'l'),(-1,'r')):
    for i in range(3): # shoulders grow upward like split stumps
        P.append(slab('sh%d%d'%(s,i),V((s*(.20+.05*i),-.01-.05*(i-1),1.47-.03*i)),V((s*.55,-.25*(i-1),.9)),V((s*.9,-.2*(i-1),.55)),.085,.24-.02*i,bark,{'clavicle_'+k:.6-.15*i,'upperarm_'+k:.4+.15*i},s*i+2))
    for i in range(2):P.append(slab('ua%d%d'%(s,i),V((s*.33,-.012+(.055 if i else -.055),1.40)),V((0,1 if i else -1,.6)),V((s,0,0)),.05,.17,bark,{'upperarm_'+k:1.},i+s*5))
    for i in range(3):
        a=i*2.1;P.append(slab('fa%d%d'%(s,i),V((s*.575,-.012-.05*math.cos(a),1.384+.05*math.sin(a))),V((0,-math.cos(a),math.sin(a))),V((-s,0,0)),.046,.26,bark,{'lowerarm_'+k:1.},i*3+s))
    for i in range(3):
        a=-1.2+i*1.2;P.append(slab('th%d%d'%(s,i),V((s*(.115+.105*math.sin(a+.35)),.01-.12*math.cos(a+.0),.74)),V((s*math.sin(a+.35),-math.cos(a),0)),V((0,0,-1)),.065,.30,bark,{'thigh_'+k:.85,'pelvis':.15},i+s*7))
        P.append(slab('ca%d%d'%(s,i),V((s*(.108+.072*math.sin(a)),.02-.085*math.cos(a),.30)),V((s*math.sin(a),-math.cos(a),0)),V((0,0,-1)),.052,.34,bark,{'calf_'+k:1.},i+s*11))
    P.append(slab('ft%d'%s,V((s*.115,-.04,.075)),V((0,-.25,1)),V((0,-1,-.15)),.055,.20,bark,{'foot_'+k:1.},s*4))
# ragged hanging moss and needles
def tufts(n,place,l,w,mt,b,name):
    bm=bmesh.new()
    for _ in range(n):
        c,out=place();out=out.normalized();side=out.cross(V((random.random()-.5,random.random()-.5,1))).normalized();L=random.uniform(*l);W=random.uniform(*w)
        vs=[bm.verts.new(c-side*W),bm.verts.new(c+side*W),bm.verts.new(c+out*L*.55+side*W+V((0,0,.01))),bm.verts.new(c+out*L*.55-side*W+V((0,0,.01))),bm.verts.new(c+out*L)]
        bm.faces.new(vs[:4]);bm.faces.new((vs[3],vs[2],vs[4]))
    me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free();me.materials.append(mt);return rigid(link(me,name),**b)
def mantle():
    a=random.uniform(0,math.tau);t=random.random();return V(((.11+.15*t)*math.sin(a),-.01-(.09+.09*t)*math.cos(a),1.53-.10*t)),V((math.sin(a),-math.cos(a),-.6-1.1*t))
P.append(tufts(520,mantle,(.09,.17),(.006,.011),moss,dict(spine_03=.9,neck_01=.1),'mantle'))
for k,s in(('l',1),('r',-1)):
    def hip():
        a=random.uniform(.05,3.05);t=random.random();return V((s*(.19+.03*t)*math.sin(a),-(.16+.03*t)*math.cos(a),.99-.08*t)),V((s*math.sin(a)*.25,-math.cos(a)*.25,-1))
    P.append(tufts(120,hip,(.22,.42),(.012,.024),rag,{'thigh_'+k:.55,'pelvis':.45},'hip'+k))
# deer skull
hy=-.05;H=lambda *r:[(z,rx,ry,0,cy) for z,rx,ry,cy in r]
P.append(rigid(loft('hood',[(1.46,.13,.12,0,-.01),(1.56,.115,.125,0,-.015),(1.68,.12,.13,0,-.01),(1.78,.09,.11,0,.0),(1.84,.03,.05,0,.02)],rag,thick=0),Head=1.))
sk=loft('skull',[(-.13,.088,.055,0,.02),(-.08,.10,.074,0,.01),(-.02,.092,.078,0,0),(.03,.066,.066,0,0),(.09,.048,.05,0,-.004),(.17,.04,.04,0,-.004),(.23,.036,.03,0,0),(.25,.02,.016,0,0)],bone,count=22,thick=0,place=T((0,-.085,1.69))@R(118,'X')@R(180,'Z'));P.append(rigid(sk,Head=1.))
for s in(1,-1):
    P.append(rigid(loft('orb',[(-.01,.034,.026,0,0),(.012,.03,.022,0,0),(.016,.004,.004,0,0)],void,count=12,thick=0,place=T((s*.066,-.137,1.665))@R(s*52,'Z')@R(82,'X')),Head=1.))
def tube(pts,r0,r1,mt,name):
    bm=bmesh.new();pr=None
    for i,p in enumerate(pts):
        d=(pts[min(i+1,len(pts)-1)]-pts[max(0,i-1)]).normalized();x=d.orthogonal().normalized();y=d.cross(x);r=r0+(r1-r0)*i/(len(pts)-1);ring=[bm.verts.new(p+(x*math.cos(a)+y*math.sin(a))*r) for a in[k*math.tau/7 for k in range(7)]]
        if pr:
            for k in range(7):bm.faces.new((pr[k],pr[(k+1)%7],ring[(k+1)%7],ring[k]))
        pr=ring
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new(name);bm.to_mesh(me);bm.free();me.materials.append(mt);o=link(me,name)
    for p in o.data.polygons:p.use_smooth=True
    return rigid(o,Head=1.)
def curve(a,b,c,n=9):return[a*(1-t)**2+b*2*t*(1-t)+c*t*t for t in[i/(n-1) for i in range(n)]]
for s in(1,-1):
    main=curve(V((s*.055,-.05,1.79)),V((s*.42,.10,1.88)),V((s*.33,-.10,2.30)));P.append(tube(main,.021,.005,bone,'ant'))
    for i,l,dx in((2,.20,.02),(4,.24,.10),(6,.17,.10)):
        p=main[i];P.append(tube(curve(p,p+V((s*dx,-.10,l*.4)),p+V((s*dx*.4,-.12,l)),6),.014,.003,bone,'tine'))
pine=join(P,'Pine');bpy.data.objects.remove(body)
n=sum(len(p.vertices)-2 for p in pine.data.polygons);mods(pine,('DECIMATE',dict(ratio=min(1,24000/n))));print('TRIS',n)
eyes=[]
for s in(1,-1):
    m=bpy.data.materials.get('Ember') or bpy.data.materials.new('Ember');m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Emission Color'].default_value=(1,.16,.03,1);b.inputs['Emission Strength'].default_value=9
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.011,location=(s*.074,-.147,1.667));o=bpy.context.object;o.data.materials.append(m);o.data.transform(o.matrix_world);o.matrix_world=Matrix();eyes.append(rigid(o,Head=1.))
ey=join(eyes,'Embers')
# axe
AX=[];haft=loft('haft',[(z,.016+.003*noise.noise(V((z*9,1,1))),.019,.012*math.sin(z*5),0) for z in[-.42+.1*i for i in range(15)]],bark,count=8,thick=0);AX.append(haft)
bm=bmesh.new();prof=[(-.02,.80),(.05,.83),(.15,.90),(.30,1.03),(.33,.86),(.31,.70),(.24,.56),(.13,.66),(.05,.70),(-.02,.71)]
f=[bm.verts.new((.004,-y,z)) for y,z in prof];g=[bm.verts.new((-.004,-y,z)) for y,z in prof];c=[bm.verts.new((sx*.022,-.04,.77)) for sx in(1,-1)]
for i in range(len(prof)):
    j=(i+1)%len(prof);bm.faces.new((f[i],f[j],g[j],g[i]));bm.faces.new((f[j],f[i],c[0]));bm.faces.new((g[i],g[j],c[1]))
bmesh.ops.recalc_face_normals(bm,faces=bm.faces);me=bpy.data.meshes.new('head');bm.to_mesh(me);bm.free();me.materials.append(iron);AX.append(link(me,'head'))
for z in(.70,.80):AX.append(loft('band',[(z-.018,.026,.028,0,0),(z+.018,.026,.028,0,0)],iron,count=8))
axe=join(AX,'Sword');axe.data.materials
if not fast:
    bake(pine,'/tmp/art/out/pine',2048,10);bake(axe,'/tmp/art/out/axe',512,12)
for o in(pine,ey):skin(o,arm)
from pose import Rig
from clips import author
bpy.context.scene.render.fps=30
r=Rig(arm);author(r);axe.name='Sword'
bpy.ops.wm.save_as_mainfile(filepath='/tmp/art/pine.blend')
