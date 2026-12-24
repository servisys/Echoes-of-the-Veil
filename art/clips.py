from pose import *
def author(r):
    r.take(UAL,{'Idle_Loop':'Idle','Walk_Loop':'Walk','Jog_Fwd_Loop':'Jog','Sprint_Loop':'Sprint'})
    r.take(MOVES,{'Death01':'Death','Jump_Start':'Jump'})
    G=dict(pel=(0,.02,-.10),prot=(4,-24,0),spine=(8,-10,0),head=(-8,30,0),R=(-.30,-.22,1.02),RE=(-.8,.5,-.5),blade=(.28,-.75,.62),L=(.24,-.34,1.18),LE=(.8,.3,-.6),lpalm=(0,-.3,-1),RF=(-.17,.24),LF=(.13,-.22),rt=-42,lt=6)
    B=dict(G,pel=(.006,.015,-.118),spine=(10,-11,1),R=(-.305,-.215,1.0),L=(.245,-.335,1.155))
    r.clip('Guard',[(0,G),(22,B),(44,G)])
    # each stroke: load, contact at 40 percent, follow through
    r.clip('Slash1',[(0,G),
        (4,dict(pel=(-.02,.06,-.12),prot=(2,-44,0),spine=(2,-34,-4),head=(-4,66,0),R=(-.52,.02,1.36),RE=(-.7,.5,-.2),blade=(-.45,.55,.75),L=(.2,-.36,1.2))),
        (7,dict(pel=(.0,-.05,-.15),prot=(6,-8,0),spine=(12,2,0),head=(-6,8,0),R=(-.34,-.52,1.22),blade=(-.75,-.65,.05),L=(.36,-.14,1.1),LF=(.13,-.34))),
        (9,dict(pel=(.02,-.10,-.17),prot=(8,18,0),spine=(14,22,3),head=(-6,-28,0),R=(.02,-.62,1.12),blade=(.35,-.93,-.1),L=(.44,.04,1.05))),
        (12,dict(pel=(.03,-.11,-.17),prot=(8,34,0),spine=(12,38,5),head=(-4,-56,0),R=(.36,-.36,1.04),RE=(-.5,-.2,-.8),blade=(.9,.1,-.2),L=(.42,.12,1.02))),
        (20,G)])
    r.clip('Slash2',[(0,dict(G,pel=(.03,-.08,-.15),prot=(6,28,0),spine=(10,32,4),head=(-4,-48,0),R=(.34,-.32,1.12),RE=(-.5,-.2,-.8),blade=(.85,.25,.35),L=(.40,.10,1.05),LF=(.13,-.32))),
        (4,dict(pel=(.03,-.06,-.14),prot=(4,36,0),spine=(6,42,4),head=(-4,-62,0),R=(.30,-.26,1.30),blade=(.6,.6,.55))),
        (7,dict(pel=(.0,-.12,-.17),prot=(8,8,0),spine=(12,8,0),head=(-6,-10,0),R=(.02,-.60,1.20),RE=(-.7,.2,-.6),blade=(.55,-.8,.1),L=(.40,-.02,1.12))),
        (9,dict(pel=(-.02,-.13,-.17),prot=(8,-16,0),spine=(12,-18,-3),head=(-6,24,0),R=(-.40,-.54,1.14),blade=(-.6,-.8,-.05),L=(.36,-.2,1.16))),
        (12,dict(pel=(-.03,-.10,-.15),prot=(6,-36,0),spine=(8,-34,-5),head=(-4,58,0),R=(-.66,-.12,1.12),blade=(-.85,.45,-.1),L=(.28,-.34,1.18))),
        (20,G)])
    r.clip('Slash3',[(0,G),
        (4,dict(pel=(0,.05,-.05),prot=(-6,-26,0),spine=(-20,-16,0),head=(14,36,0),R=(-.16,.02,1.82),RE=(-.8,-.3,.1),blade=(.1,.85,.35),L=(.14,-.06,1.72),LE=(.8,-.3,.1))),
        (7,dict(pel=(0,-.10,-.14),prot=(8,-6,0),spine=(12,-4,0),head=(-8,6,0),R=(-.12,-.52,1.50),RE=(-.8,.1,-.3),blade=(.05,-.6,.8),L=(.08,-.42,1.40),LF=(.13,-.40))),
        (9,dict(pel=(0,-.20,-.26),prot=(16,6,0),spine=(34,6,0),head=(-26,-8,0),R=(-.08,-.70,.86),RE=(-.7,.2,-.6),blade=(.05,-.93,-.35),L=(.10,-.62,.82),LE=(.8,.2,-.5))),
        (13,dict(pel=(0,-.21,-.29),prot=(18,8,0),spine=(38,8,0),head=(-30,-10,0),R=(-.05,-.62,.68),blade=(.08,-.75,-.66),L=(.12,-.56,.70))),
        (23,G)])
    r.clip('Cast',[(0,G),(5,dict(pel=(0,.04,-.16),spine=(16,-22,0),L=(.12,-.14,1.02),head=(-4,30,0),open_l=.7)),
        (9,dict(pel=(0,-.10,-.10),prot=(2,-4,0),spine=(-8,16,0),head=(4,-8,0),L=(.24,-.62,1.52),LE=(.7,.2,-.6),lpalm=(0,-1,.2),R=(-.52,.06,1.0),blade=(-.5,-.3,-.8),open_l=0,LF=(.13,-.36))),
        (16,dict(L=(.24,-.60,1.50))),(24,dict(G,open_l=.35))])
    r.clip('Parry',[(0,G),(2,dict(pel=(0,.03,-.16),prot=(2,-20,0),spine=(4,-6,0),head=(-4,22,0),R=(-.26,-.44,1.40),RE=(-.7,.2,-.7),blade=(.92,-.12,.36),L=(.30,-.40,1.46),LE=(.7,.2,-.6),lpalm=(0,-1,0),open_l=.1)),
        (8,dict(R=(-.26,-.42,1.38))),(16,G)])
    r.clip('Hit',[(0,G),(3,dict(pel=(-.02,.09,-.13),prot=(-6,-34,0),spine=(-16,-26,8),head=(12,40,6),R=(-.44,-.06,1.02),blade=(-.3,-.7,.3),L=(.36,-.24,1.22))),(11,G)])
    # forward shoulder roll: the pelvis turns once around the tucked body
    r.act('Roll');prev={}
    for f,a,z,y,tk in [(0,0,-.12,0,.1),(3,40,-.42,-.05,.8),(6,120,-.60,-.02,1.),(9,200,-.66,0,1.),(12,275,-.62,.03,1.),(15,335,-.42,.02,.7),(18,360,-.14,0,.15)]:
        r.clear();bpy.context.view_layer.update()
        m=r.rest['pelvis'].copy();t=m.translation+Vector((0,y,z));m=Matrix.Rotation(math.radians(a),4,'X')@m;m.translation=t;r.setw('pelvis',m)
        for b in('spine_01','spine_02','spine_03'):r.pb[b].rotation_quaternion=Quaternion((1,0,0),math.radians(26*tk))
        r.pb['neck_01'].rotation_quaternion=Quaternion((1,0,0),math.radians(24*tk));r.pb['Head'].rotation_quaternion=Quaternion((1,0,0),math.radians(24*tk));bpy.context.view_layer.update()
        q=Matrix.Rotation(math.radians(a),3,'X')
        for sd,sx in(('r',-1),('l',1)):
            hip=r.world('thigh_'+sd).translation;sh=r.world('upperarm_'+sd).translation
            r.two('thigh_'+sd,'calf_'+sd,'foot_'+sd,hip+q@(Vector((0,-.05,-.78))*(1-tk)+Vector((sx*.03,-.10,-.36))*tk),q@Vector((sx*.12,-1,.3)))
            r.two('upperarm_'+sd,'lowerarm_'+sd,'hand_'+sd,sh+q@(Vector((sx*.1,-.25,-.35))*(1-tk)+Vector((-sx*.04,-.34,-.30))*tk),q@Vector((sx*1.,.1,-.5)))
        r.grip('r');r.grip('l',.6)
        for b in r.pb:
            k=b.rotation_quaternion.copy();p=prev.get(b.name)
            if p and p.dot(k)<0:k.negate();b.rotation_quaternion=k
            prev[b.name]=k
        r.key(f)
