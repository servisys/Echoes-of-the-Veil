from kit import *
from mathutils import Quaternion, Euler
UAL='/tmp/src/tonioloewald_dramatis3d/site/static/clips/ual-starter.glb';MOVES='/tmp/chk/npm/rc/package/demo/moves.glb'
FING=['index','middle','ring','pinky']
def ren(n):
    n=n.replace('DEF-','')
    m={'hips':'pelvis','spine.001':'spine_01','spine.002':'spine_02','spine.003':'spine_03','neck':'neck_01','head':'Head'}
    if n in m:return m[n]
    if n[-2:] in('.L','.R'):
        s='_l' if n[-1]=='L' else '_r';b=n[:-2].replace('f_','')
        b={'shoulder':'clavicle','upper_arm':'upperarm','forearm':'lowerarm','thigh':'thigh','shin':'calf','foot':'foot','toe':'ball','hand':'hand'}.get(b,b.replace('.','_'));return b+s
    return n
class Rig:
    def __init__(s,arm):
        s.a=arm;s.pb=arm.pose.bones
        for b in s.pb:b.rotation_mode='QUATERNION'
        s.M=arm.matrix_world;s.acts=[]
        s.rest={b.name:(s.M@b.bone.matrix_local) for b in s.pb}
    def clear(s):
        for b in s.pb:b.matrix_basis=Matrix()
    def world(s,n):return s.M@s.pb[n].matrix
    def setw(s,n,m):s.pb[n].matrix=s.M.inverted()@m;bpy.context.view_layer.update()
    def act(s,name):
        a=bpy.data.actions.new(name);s.a.animation_data_create();s.a.animation_data.action=a;s.acts.append(a);a.use_fake_user=True;return a
    def key(s,f):
        for b in s.pb:
            b.keyframe_insert('rotation_quaternion',frame=f)
            if b.name in('pelvis','root'):b.keyframe_insert('location',frame=f)
    def grip(s,side='r',c=1.):
        for k in FING:
            for i,a in ((1,68),(2,78),(3,50)):
                b=s.pb.get(f'{k}_0{i}_{side}')
                if b:b.rotation_quaternion=Quaternion((1,0,0),math.radians(a*c))
        for i,a in((1,18),(2,30),(3,25)):
            b=s.pb.get(f'thumb_0{i}_{side}')
            if b:b.rotation_quaternion=Quaternion((1,0,0),math.radians(a*c))
    def two(s,up,lo,end,target,pole):
        a=s.world(up).translation.copy();l1=(s.rest[lo].translation-s.rest[up].translation).length;l2=(s.rest[end].translation-s.rest[lo].translation).length
        d=target-a;D=min(max(d.length,abs(l1-l2)+.02),(l1+l2)*.995);n=d.normalized();target=a+n*D
        p=(pole-n*pole.dot(n)).normalized();ca=(l1*l1+D*D-l2*l2)/(2*l1*D);k=a+n*l1*ca+p*l1*math.sqrt(max(0,1-ca*ca))
        for b,x,y in((up,a,k),(lo,k,target)):
            cur=s.world(b);r0=(cur.to_3x3()@Vector((0,1,0))).normalized();q=r0.rotation_difference((y-x).normalized())
            m=(q.to_matrix()@cur.to_3x3().normalized()).to_4x4();m.translation=x;s.setw(b,m)
        return target
    def orient(s,n,y,z):
        y=y.normalized();z=(z-y*z.dot(y)).normalized();x=y.cross(z);m=Matrix((x,y,z)).transposed().to_4x4();m.translation=s.world(n).translation;s.setw(n,m)
    def spin(s,n,p,y,r):  # degrees; pitch forward, yaw to the left, roll to the left
        m=s.world(n);q=Euler((math.radians(p),math.radians(-r),math.radians(y)),'XYZ').to_matrix().to_4x4();t=m.translation.copy();m2=q@m;m2.translation=t;s.setw(n,m2)
    def pose(s,pel=(0,0,0),prot=(0,0,0),spine=(0,0,0),head=(0,0,0),R=None,RE=(-.6,.6,-.7),blade=(0,-1,.3),L=None,LE=(.6,.6,-.7),lpalm=(0,0,-1),RF=(-.12,.05),LF=(.12,.05),rz=0,lz=0,rt=-14,lt=14,open_l=.35,rp=0,lp=0):
        s.clear();bpy.context.view_layer.update()
        m=s.rest['pelvis'].copy();q=Euler((math.radians(prot[0]),math.radians(-prot[2]),math.radians(prot[1])),'XYZ').to_matrix().to_4x4();t=m.translation+Vector(pel);m=q@m;m.translation=t;s.setw('pelvis',m)
        for b in('spine_01','spine_02','spine_03'):s.spin(b,*[v/3 for v in spine])
        s.spin('neck_01',*[v*.4 for v in head]);s.spin('Head',*[v*.6 for v in head])
        for sd,F,z,toe,pit in(('r',RF,rz,rt,rp),('l',LF,lz,lt,lp)):
            tq=Matrix.Rotation(math.radians(toe),3,'Z')
            foot=s.rest['foot_'+sd].to_3x3()
            s.two('thigh_'+sd,'calf_'+sd,'foot_'+sd,Vector((F[0],F[1],.078+z)),tq@Vector((0,-1,.1)))
            fm=(tq@Matrix.Rotation(math.radians(pit),3,'X')@foot).to_4x4();fm.translation=s.world('foot_'+sd).translation;s.setw('foot_'+sd,fm)
        if R is not None:
            R=Vector(R);s.two('upperarm_r','lowerarm_r','hand_r',R,Vector(RE));fw=(s.world('hand_r').translation-s.world('lowerarm_r').translation).normalized()
            z=Vector(blade).normalized();y=(fw-z*fw.dot(z));y=y if y.length>.15 else Vector((0,0,-1));y=y.normalized();s.orient('hand_r',y,z)
        if L is not None:
            s.two('upperarm_l','lowerarm_l','hand_l',Vector(L),Vector(LE));fw=(s.world('hand_l').translation-s.world('lowerarm_l').translation).normalized()
            z=Vector(lpalm).cross(fw);s.orient('hand_l',fw,z if z.length>.1 else Vector((0,-1,0)))
        s.grip('r');s.grip('l',open_l)
    def clip(s,name,keys):
        """keys: [(frame, pose kwargs)]; later keys inherit from the earlier ones."""
        s.act(name);cur={}
        prev={}
        for f,k in keys:
            cur={**cur,**k};s.pose(**cur)
            for b in s.pb: # shortest path
                q=b.rotation_quaternion.copy();p=prev.get(b.name)
                if p and p.dot(q)<0:q.negate();b.rotation_quaternion=q
                prev[b.name]=q
            s.key(f)
    def take(s,file,names,grip=True):
        before=set(bpy.data.objects);acts=set(bpy.data.actions);bpy.ops.import_scene.gltf(filepath=file);new=[o for o in bpy.data.objects if o not in before]
        src=[o for o in new if o.type=='ARMATURE'][0]
        got={a.name.split('.')[0]:a for a in bpy.data.actions if a not in acts}
        for n,out in names.items():
            A=got[n];src.animation_data_create();src.animation_data.action=A
            if hasattr(A,'slots') and A.slots:src.animation_data.action_slot=A.slots[0]
            for tr in src.animation_data.nla_tracks:tr.mute=True
            e=round(A.frame_range[1]);s.act(out);step=2;prev={}
            for f in list(range(0,e,step))+[e]:
                bpy.context.scene.frame_set(f);s.clear()
                for b in src.pose.bones:
                    t=s.pb.get(ren(b.name))
                    if not t:continue
                    q=b.matrix_basis.to_quaternion()
                    p=prev.get(t.name)
                    if p and p.dot(q)<0:q.negate()
                    prev[t.name]=q.copy();t.rotation_quaternion=q
                    if t.name=='pelvis':t.location=b.matrix_basis.translation
                if grip:s.grip('r');s.grip('l',.5)
                s.key(f)
        for o in new:bpy.data.objects.remove(o)
        for a in got.values():bpy.data.actions.remove(a)
